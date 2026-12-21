using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Users.Commands.DeleteAccount;

/// <summary>
/// Permanently deletes the signed-in user's account and all of its data after confirming the
/// password (and a second-factor code when two-factor authentication is enabled).
/// </summary>
public sealed record DeleteAccountCommand(UserId UserId, UserPassword Password, string? TwoFactorCode)
    : IRequest<bool>;
