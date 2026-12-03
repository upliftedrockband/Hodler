using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Shared.Results;
using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Portfolios.Commands.UpdateBitcoinWallet;

/// <summary>
/// Renames a connected wallet and replaces its avatar. Addresses, imported history and the
/// investment flag are intentionally not part of this command.
/// </summary>
public record UpdateBitcoinWalletCommand(
    UserId UserId,
    BitcoinWalletId WalletId,
    WalletName WalletName,
    WalletAvatar Avatar
) : IRequest<IResult>;
