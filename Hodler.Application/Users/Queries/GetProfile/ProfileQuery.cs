using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Users.Queries.GetProfile;

public class ProfileQuery : IRequest<UserProfile>
{
    public UserId UserId { get; }

    public ProfileQuery(UserId userId)
    {
        UserId = userId;
    }
}
