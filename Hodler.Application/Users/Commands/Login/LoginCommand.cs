using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Users.Commands.Login;

public class LoginCommand : IRequest<AuthTokens>
{
    public UserEmail Email { get; }
    public UserPassword Password { get; }

    public LoginCommand(UserEmail email, UserPassword password)
    {
        ArgumentNullException.ThrowIfNull(email);
        ArgumentNullException.ThrowIfNull(password);

        Email = email;
        Password = password;
    }
}
