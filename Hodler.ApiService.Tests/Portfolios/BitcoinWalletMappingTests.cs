using Hodler.ApiService.Mappings.Portfolios;
using Hodler.Contracts.Portfolios.Wallets;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Mapster;

namespace Hodler.ApiService.Tests.Portfolios;

public class BitcoinWalletMappingTests
{
    private const string AddressA = "1BoatSLRHtKNngkdXEeobR76b53LETtpyT";
    private const string AddressB = "1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa";

    [Fact]
    public void Adapt_ExposesPrimaryAndAllWalletAddresses()
    {
        var config = new TypeAdapterConfig();
        new BitcoinWalletMapping().Register(config);
        var wallet = BitcoinWallet.Create(
            new PortfolioId(Guid.NewGuid()),
            BitcoinAddresses.From([AddressA, AddressB]),
            new WalletName("Wallet")
        );

        var dto = wallet.Adapt<BitcoinWalletDto>(config);

        Assert.Equal([AddressA, AddressB], dto.Addresses);
    }
}
