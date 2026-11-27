using System.ComponentModel.DataAnnotations;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Shared.Failures;

namespace Hodler.Domain.Portfolios.Failures;

/// <summary>
/// The complete on-chain history of a wallet does not add up to its balance.
/// This is deterministic, so callers must not retry it.
/// </summary>
public class BitcoinWalletHistoryMismatchFailure : Failure
{
    public BitcoinWalletId WalletId { get; }

    [DisplayFormat(DataFormatString = "0.########")]
    public decimal Balance { get; }

    [DisplayFormat(DataFormatString = "0.########")]
    public decimal Flows { get; }

    public BitcoinWalletHistoryMismatchFailure(
        BitcoinWalletId walletId,
        decimal balance,
        decimal flows
    )
    {
        WalletId = walletId;
        Balance = balance;
        Flows = flows;
    }
}
