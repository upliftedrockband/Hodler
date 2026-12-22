using Hodler.Domain.Shared.Failures;

namespace Hodler.Domain.Users.Failures;

public class UserAlreadyExistsFailure : Failure
{
    public string Email { get; }

    public UserAlreadyExistsFailure(string email)
    {
        Email = email;
    }
}
