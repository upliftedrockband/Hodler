using Hodler.Domain.Token.Models;
using Hodler.Domain.Token.Services;
using Hodler.Domain.Users.AuthenticationResult;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using MediatR;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Options;

namespace Hodler.Application.Users.Commands.RefreshToken;

public class RefreshTokenCommand : IRequest<LoginResult?>
{
    public required string RefreshToken { get; init; } 
    public string? UserId { get; init; }
}

public class RefreshTokenCommandHandler : IRequestHandler<RefreshTokenCommand, LoginResult?>
{
    private readonly IServiceProvider _serviceProvider;

    public RefreshTokenCommandHandler(IServiceProvider serviceProvider)
    {
        _serviceProvider = serviceProvider;
    }
    public async Task<LoginResult?> Handle(RefreshTokenCommand request, CancellationToken cancellationToken)
    {
        var userRepository = _serviceProvider.GetRequiredService<IUserRepository>();
        
        // If userId is not provided (cookie-based web flow), derive it from the refresh token record
        var userIdString = request.UserId;
        if (string.IsNullOrEmpty(userIdString))
        {
            userIdString = await userRepository.FindUserIdByRefreshTokenAsync(request.RefreshToken, cancellationToken);
            if (string.IsNullOrEmpty(userIdString))
                return null;
        }
        
        if (!Guid.TryParse(userIdString, out var userIdGuid))
            return null;
        
        var userId = new UserId(userIdGuid);
        var isValid = await userRepository.IsRefreshTokenValidAsync(request.RefreshToken, userId, cancellationToken);
        if(!isValid)
            return null;
        
        var tokenService = _serviceProvider.GetRequiredService<ITokenService>();
        var jwtSettings = _serviceProvider.GetRequiredService<IOptions<JwtSettings>>().Value;
        var user = await userRepository.FindByAsync(userId, cancellationToken);
        if(user == null)
            return null;
        var token =  tokenService.GenerateJwtToken(user);
        var refreshToken = tokenService.GenerateRefreshToken();
        var refreshTokenExpirationDate = DateTime.UtcNow.AddDays(jwtSettings.RefreshTokenExpirationInDays);
        var updated = await userRepository.UpdateRefreshTokenAsync(request.RefreshToken,refreshToken, userId, refreshTokenExpirationDate,
            cancellationToken);
        if(!updated)
            return null;
        return new LoginResult
        {
            Token = token,
            TokenExpiresInByMinutes = jwtSettings.ExpirationInMinutes,
            RefreshToken = refreshToken,
            RefreshTokenExpiresInByDays = jwtSettings.RefreshTokenExpirationInDays,
            UserId = user.Id.Value.ToString(),
            Email =  user.ContactInfo.Email.Value,
            UserName = user.ContactInfo.UserName.Value,
        };
    }
}