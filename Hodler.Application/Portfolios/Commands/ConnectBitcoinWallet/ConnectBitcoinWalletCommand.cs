using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Shared.Results;
using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Portfolios.Commands.ConnectBitcoinWallet;

public record ConnectBitcoinWalletCommand(
    UserId UserId,
    BitcoinAddresses Addresses,
    WalletName WalletName,
    WalletAvatar Avatar,
    bool TreatTransactionsAsInvestments = false,
    WatchOnlyDescriptor? Descriptor = null,
    WalletIcon? Brand = null
) : IRequest<IResult>;
