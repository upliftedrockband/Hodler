using Hodler.Domain.Shared.Failures;

namespace Hodler.Domain.Users.Failures;

public class UserDoesNotExistFailure : Failure
{
    public string UserId { get; }

    public UserDoesNotExistFailure(string userId)
    {
        UserId = userId;
    }
}
