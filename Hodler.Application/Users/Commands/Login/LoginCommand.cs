using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Users.Commands.Login;

public class LoginCommand : IRequest<AuthTokens>
{
    public string Email { get; }
    public string Password { get; }

    public LoginCommand(string email, string password)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(email);
        ArgumentException.ThrowIfNullOrWhiteSpace(password);

        Email = email;
        Password = password;
    }
}
