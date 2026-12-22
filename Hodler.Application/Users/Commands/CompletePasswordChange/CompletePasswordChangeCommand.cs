using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Users.Commands.CompletePasswordChange;

/// <summary>Sets the user's own new password using the token issued for a forced password change.</summary>
public sealed record CompletePasswordChangeCommand(string PasswordChangeToken, UserPassword NewPassword)
    : IRequest<LoginResult>;
