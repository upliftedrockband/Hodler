using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Shared.Results;
using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Portfolios.Commands.SyncBitcoinWallet;

public record SyncBitcoinWalletCommand(UserId UserId, BitcoinWalletId WalletId)
    : IRequest<IResult>;