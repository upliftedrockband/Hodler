using System.Security.Cryptography;
using Hodler.Domain.Users.Models;

namespace Hodler.Application.Users.Services;

/// <summary>
/// Creates the one-time passwords administrators hand to users they create or reset.
/// </summary>
public static class TemporaryPasswordGenerator
{
    private const int Length = 18;
    private const string Upper = "ABCDEFGHJKLMNPQRSTUVWXYZ";
    private const string Lower = "abcdefghijkmnopqrstuvwxyz";
    private const string Digits = "23456789";
    private const string Symbols = "!@#$%*-_=+?";
    private const string All = Upper + Lower + Digits + Symbols;

    /// <summary>
    /// A random password that always satisfies <see cref="AuthConfiguration"/>'s policy
    /// (upper, lower, digit, symbol, at least <see cref="AuthConfiguration.PasswordMinLength"/>) and
    /// avoids look-alike characters so it can be read aloud or copied without mistakes.
    /// </summary>
    public static string Generate()
    {
        var chars = new char[Length];

        chars[0] = Pick(Upper);
        chars[1] = Pick(Lower);
        chars[2] = Pick(Digits);
        chars[3] = Pick(Symbols);

        for (var i = 4; i < Length; i++)
            chars[i] = Pick(All);

        // Fisher-Yates so the guaranteed characters are not in fixed positions.
        for (var i = Length - 1; i > 0; i--)
        {
            var j = RandomNumberGenerator.GetInt32(i + 1);
            (chars[i], chars[j]) = (chars[j], chars[i]);
        }

        return new string(chars);
    }

    private static char Pick(string alphabet) => alphabet[RandomNumberGenerator.GetInt32(alphabet.Length)];
}
