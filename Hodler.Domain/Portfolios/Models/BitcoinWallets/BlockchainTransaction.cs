using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Models;

namespace Hodler.Domain.Portfolios.Models.BitcoinWallets;

/// <summary>
/// A blockchain transaction is a <see cref="Transaction"/> that also carries the on-chain
/// details needed to present it in a wallet view.
/// </summary>
public record BlockchainTransaction(
    TransactionHash TransactionHash,
    BlockchainTransactionStatus Status,
    BitcoinAddress FromAddress,
    BitcoinAddress ToAddress,
    FiatAmount FiatFee,
    BitcoinWalletId BitcoinWalletId,
    PortfolioId PortfolioId,
    TransactionId TransactionId,
    TransactionType Type,
    FiatAmount FiatAmountInUsd,
    BitcoinAmount BtcAmount,
    DateTimeOffset Timestamp,
    FiatAmount MarketPriceInUsd,
    ITransactionSource TransactionSource,
    FiatAmount FiatAmountInDisplayCurrency,
    BitcoinAmount? TransactionFee = null,
    string? Note = null
) : Transaction(
    PortfolioId,
    TransactionId,
    Type,
    FiatAmountInUsd,
    BtcAmount,
    Timestamp,
    MarketPriceInUsd,
    TransactionSource,
    FiatAmountInDisplayCurrency,
    TransactionFee,
    Note
);
