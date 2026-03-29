using Corz.Extensions.Enumeration;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;

namespace Hodler.Domain.Portfolios.Models.Transactions;

public record TransactionSource : ITransactionSource
{
    public static readonly ITransactionSource Unknown = new TransactionSource(TransactionSourceType.Unknown);

    private TransactionSource(
        TransactionSourceType type,
        string? identifier = null,
        string? name = null
    )
    {
        Type = type;
        Identifier = identifier;
        Name = name;
    }

    public TransactionSourceType Type { get; }
    public string? Identifier { get; }
    public string? Name { get; }

    public bool IsCryptoExchange(CryptoExchangeName exchangeName) =>
        Type == TransactionSourceType.CryptoExchange
        && Identifier == $"{(int)exchangeName}";

    public bool Is(ITransactionSource transactionSource) =>
        Type == transactionSource.Type
        && Identifier == transactionSource.Identifier
        && Name == transactionSource.Name;

    public static TransactionSource FromWallet(BitcoinWalletId? walletId, string? name = null) =>
        new(
            TransactionSourceType.Wallet,
            walletId?.Value.ToString(),
            name
        );

    public static TransactionSource FromExchange(CryptoExchangeName? exchangeName, string? name = null) =>
        new(
            TransactionSourceType.CryptoExchange,
            $"{(int)(exchangeName ?? CryptoExchangeName.Unknown)}",
            name ?? exchangeName?.GetDescription()
        );
}