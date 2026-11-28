using Hodler.Domain.Users.Models;

namespace Hodler.ApiService.Tests.Users;

public class TwoFactorStateTests
{
    [Fact]
    public void Disabled_OffersNoMethods()
    {
        var state = new TwoFactorState(false, 10);

        Assert.Empty(state.Methods);
    }

    [Fact]
    public void EnabledWithoutRecoveryCodes_OffersOnlyTotp()
    {
        var state = new TwoFactorState(true, 0);

        Assert.Equal(["totp"], state.Methods);
    }

    [Fact]
    public void EnabledWithRecoveryCodes_OffersTotpAndRecovery()
    {
        var state = new TwoFactorState(true, 4);

        Assert.Equal(["totp", "recoveryCode"], state.Methods);
    }
}
