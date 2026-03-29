using Hodler.Domain.Shared.Models;
using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Users.Queries.UserAccountSettings;

public class UserAccountSettingsQuery : IRequest<AppConfiguration>
{
    public UserId UserId { get; }

    public UserAccountSettingsQuery(UserId userId)
    {
        UserId = userId;
    }
}