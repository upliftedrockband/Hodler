using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Users.Commands.Register;

public class RegisterCommand : IRequest<AuthTokens>
{
    public string Email { get; }
    public string Password { get; }

    public RegisterCommand(string email, string password)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(email);
        ArgumentException.ThrowIfNullOrWhiteSpace(password);

        Email = email;
        Password = password;
    }
}
