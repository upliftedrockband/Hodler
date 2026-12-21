using Hodler.Domain.Users.Models;

namespace Hodler.Domain.Tests.Users.Models;

public class RegistrationStatusTests
{
    [Theory]
    [InlineData(RegistrationMode.Open, false, true)]
    [InlineData(RegistrationMode.Open, true, true)]
    [InlineData(RegistrationMode.FirstUserOnly, false, true)]
    [InlineData(RegistrationMode.FirstUserOnly, true, false)]
    [InlineData(RegistrationMode.Closed, false, false)]
    [InlineData(RegistrationMode.Closed, true, false)]
    public void For_ResolvesWhetherSignUpIsOpen(RegistrationMode mode, bool anyUserExists, bool expected)
    {
        var status = RegistrationStatus.For(mode, anyUserExists);

        Assert.Equal(mode, status.Mode);
        Assert.Equal(expected, status.IsOpen);
    }

    [Fact]
    public void For_RejectsAnUndefinedMode()
    {
        Assert.Throws<ArgumentOutOfRangeException>(() => RegistrationStatus.For((RegistrationMode)42, false));
    }
}
