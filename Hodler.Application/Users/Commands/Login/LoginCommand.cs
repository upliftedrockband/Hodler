using System.Net.Mail;
using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Users.Commands.Login;

public class LoginCommand : IRequest<LoginResult>
{
    public MailAddress Email { get; }
    public UserPassword Password { get; }

    public LoginCommand(MailAddress email, UserPassword password)
    {
        ArgumentNullException.ThrowIfNull(email);
        ArgumentNullException.ThrowIfNull(password);

        Email = email;
        Password = password;
    }
}
