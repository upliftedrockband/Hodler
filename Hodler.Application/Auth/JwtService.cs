using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Security.Cryptography;
using System.Text;
using Hodler.Application.Users.Services;
using Microsoft.Extensions.Internal;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.Tokens;

namespace Hodler.Application.Auth;

public class JwtService(IOptions<JwtSettings> options, ISystemClock systemClock) : IJwtTokenService
{
    private const int RefreshTokenBytesLength = 64;
    private const string TwoFactorPurposeClaim = "purpose";
    private const string TwoFactorPurposeValue = "2fa";
    private const string PasswordChangePurposeValue = "password-change";
    private const int PasswordChangeTokenExpiryMinutes = 10;

    private readonly JwtSettings _settings = options.Value;

    public (string Token, DateTimeOffset Expiry) GenerateAccessToken(
        string userId,
        string email,
        IEnumerable<string> roles
    )
    {
        var key = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(_settings.SecretKey));
        var credentials = new SigningCredentials(key, SecurityAlgorithms.HmacSha256);

        var claims = new List<Claim>
        {
            new(JwtRegisteredClaimNames.Sub, userId),
            new(JwtRegisteredClaimNames.Email, email),
            new(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString()),
        };

        foreach (var role in roles)
        {
            claims.Add(new Claim(ClaimTypes.Role, role));
        }

        var expiry = systemClock.UtcNow.AddMinutes(_settings.AccessTokenExpiryMinutes);

        var token = new JwtSecurityToken(
            issuer: _settings.Issuer,
            audience: _settings.Audience,
            claims: claims,
            expires: expiry.UtcDateTime,
            signingCredentials: credentials);

        return (new JwtSecurityTokenHandler().WriteToken(token), expiry);
    }

    public (string Token, DateTimeOffset Expiry) GenerateRefreshToken()
    {
        var bytes = RandomNumberGenerator.GetBytes(RefreshTokenBytesLength);
        var expiry = systemClock.UtcNow.AddDays(_settings.RefreshTokenExpiryDays);
        var token = Convert.ToBase64String(bytes);

        return (token, expiry);
    }

    public (string Token, DateTimeOffset Expiry) GenerateTwoFactorChallengeToken(string userId)
    {
        var key = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(_settings.SecretKey));
        var credentials = new SigningCredentials(key, SecurityAlgorithms.HmacSha256);

        var claims = new List<Claim>
        {
            new(JwtRegisteredClaimNames.Sub, userId),
            new(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString()),
            new(TwoFactorPurposeClaim, TwoFactorPurposeValue),
            new("amr", "pwd"),
        };

        var expiry = systemClock.UtcNow.AddMinutes(
            Math.Max(1, _settings.TwoFactorChallengeExpiryMinutes)
        );

        var token = new JwtSecurityToken(
            issuer: _settings.Issuer,
            audience: TwoFactorAudience,
            claims: claims,
            expires: expiry.UtcDateTime,
            signingCredentials: credentials);

        return (new JwtSecurityTokenHandler().WriteToken(token), expiry);
    }

    public ClaimsPrincipal? ValidateTwoFactorChallengeToken(string token)
    {
        var key = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(_settings.SecretKey));

        var validationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidIssuer = _settings.Issuer,
            ValidateAudience = true,
            ValidAudience = TwoFactorAudience,
            ValidateIssuerSigningKey = true,
            IssuerSigningKey = key,
            ValidateLifetime = true,
            ClockSkew = TimeSpan.Zero,
            NameClaimType = JwtRegisteredClaimNames.Sub
        };

        try
        {
            var handler = new JwtSecurityTokenHandler
            {
                MapInboundClaims = false
            };
            var principal = handler.ValidateToken(token, validationParameters, out _);
            var purpose = principal.FindFirst(TwoFactorPurposeClaim)?.Value;
            return purpose == TwoFactorPurposeValue ? principal : null;
        }
        catch
        {
            return null;
        }
    }

    public (string Token, DateTimeOffset Expiry) GeneratePasswordChangeToken(string userId)
    {
        var key = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(_settings.SecretKey));
        var credentials = new SigningCredentials(key, SecurityAlgorithms.HmacSha256);

        var claims = new List<Claim>
        {
            new(JwtRegisteredClaimNames.Sub, userId),
            new(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString()),
            new(TwoFactorPurposeClaim, PasswordChangePurposeValue),
            new("amr", "pwd"),
        };

        var expiry = systemClock.UtcNow.AddMinutes(PasswordChangeTokenExpiryMinutes);

        var token = new JwtSecurityToken(
            issuer: _settings.Issuer,
            audience: PasswordChangeAudience,
            claims: claims,
            expires: expiry.UtcDateTime,
            signingCredentials: credentials);

        return (new JwtSecurityTokenHandler().WriteToken(token), expiry);
    }

    public ClaimsPrincipal? ValidatePasswordChangeToken(string token) =>
        ValidatePurposeToken(token, PasswordChangeAudience, PasswordChangePurposeValue);

    private ClaimsPrincipal? ValidatePurposeToken(string token, string audience, string purposeValue)
    {
        var key = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(_settings.SecretKey));

        var validationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidIssuer = _settings.Issuer,
            ValidateAudience = true,
            ValidAudience = audience,
            ValidateIssuerSigningKey = true,
            IssuerSigningKey = key,
            ValidateLifetime = true,
            ClockSkew = TimeSpan.Zero,
            NameClaimType = JwtRegisteredClaimNames.Sub
        };

        try
        {
            var handler = new JwtSecurityTokenHandler { MapInboundClaims = false };
            var principal = handler.ValidateToken(token, validationParameters, out _);
            return principal.FindFirst(TwoFactorPurposeClaim)?.Value == purposeValue ? principal : null;
        }
        catch
        {
            return null;
        }
    }

    public ClaimsPrincipal? ValidateAccessToken(string token)
    {
        var key = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(_settings.SecretKey));

        var validationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidIssuer = _settings.Issuer,
            ValidateAudience = true,
            ValidAudience = _settings.Audience,
            ValidateIssuerSigningKey = true,
            IssuerSigningKey = key,
            ValidateLifetime = false, // Allow expired tokens for refresh flows
            ClockSkew = TimeSpan.Zero,
            NameClaimType = JwtRegisteredClaimNames.Sub
        };

        try
        {
            var handler = new JwtSecurityTokenHandler
            {
                MapInboundClaims = false
            };
            return handler.ValidateToken(token, validationParameters, out _);
        }
        catch
        {
            return null;
        }
    }

    private string TwoFactorAudience => $"{_settings.Audience}:2fa";

    private string PasswordChangeAudience => $"{_settings.Audience}:password-change";
}
