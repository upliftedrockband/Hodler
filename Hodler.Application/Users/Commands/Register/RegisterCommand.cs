using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Users.Commands.Register;

public class RegisterCommand : IRequest<AuthTokens>
{
    public UserEmail Email { get; }
    public UserPassword Password { get; }

    public RegisterCommand(UserEmail email, UserPassword password)
    {
        ArgumentNullException.ThrowIfNull(email);
        ArgumentNullException.ThrowIfNull(password);

        Email = email;
        Password = password;
    }
}
