using Hodler.Application.Portfolios.Commands.ConnectBitcoinWallet;
using Hodler.Application.Portfolios.Commands.DisconnectBitcoinWallet;
using Hodler.Application.Portfolios.Commands.SyncBitcoinWallet;
using Hodler.Application.Portfolios.Commands.UpdateBitcoinWallet;
using Hodler.Application.Portfolios.Queries.ConnectedWallets;
using Hodler.Contracts.Portfolios.Wallets;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Mapster;
using MediatR;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;

namespace Hodler.ApiService.Portfolios;

[Route("api/Portfolio/[controller]")]
public class WalletsController(IMediator mediator) : ApiController
{
    [HttpGet]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ConnectedWalletsDto), StatusCodes.Status200OK)]
    public async Task<IActionResult> RetrieveConnectedWalletsAsync(
        CancellationToken cancellationToken = default
    )
    {
        var wallets = await mediator.Send(
            new ConnectedWalletsQuery(UserId),
            cancellationToken
        );

        var dto = wallets.Adapt<ConnectedWalletsDto>();

        return Ok(dto);
    }

    [HttpPost("connect")]
    [EnableRateLimiting(ServiceConstants.RateLimitWalletConnect)]
    [RequestSizeLimit(16 * 1024)]
    [ProducesResponseType(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status429TooManyRequests)]
    public async Task<IActionResult> ConnectBitcoinWalletAsync(
        [FromBody] ConnectBitcoinWalletRequest dto,
        CancellationToken cancellationToken = default
    )
    {
        try
        {
            // A watch-only import arrives as a single descriptor/extended public key in the
            // addresses list. Plain address imports keep their existing meaning.
            var requestedAddresses = dto.Addresses ?? [];
            var singleAddress = requestedAddresses.Count == 1 ? requestedAddresses.First() : null;
            WatchOnlyDescriptor? descriptor = null;

            if (singleAddress is not null && WatchOnlyDescriptor.TryParse(singleAddress, out var parsedDescriptor))
            {
                descriptor = parsedDescriptor;
            }
            else if (singleAddress is not null && WatchOnlyDescriptor.LooksLikeWatchOnly(singleAddress))
            {
                return BadRequest(
                    "The watch-only descriptor or extended public key could not be parsed. "
                        + "Paste the complete Descriptor (wpkh) or extended public key from the BitBox app."
                );
            }

            var addresses = descriptor is null
                ? BitcoinAddresses.From(requestedAddresses)
                : BitcoinAddresses.From([descriptor.PrimaryAddress]);

            // The client sends the wallet brand separately from the avatar, so a wallet
            // connected with a custom avatar can still offer its logo later.
            WalletIcon? brand = null;
            if (!string.IsNullOrWhiteSpace(dto.Brand))
            {
                brand = new WalletIcon(dto.Brand);

                if (!brand.IsBrand)
                {
                    return BadRequest(
                        "The wallet brand must be a brand code such as \"brand:ledger\"."
                    );
                }
            }

            var command = new ConnectBitcoinWalletCommand(
                UserId,
                addresses,
                new WalletName(dto.Name),
                new WalletAvatar(new WalletIcon(dto.Icon), new WalletColor(dto.Color)),
                dto.TreatTransactionsAsInvestments,
                descriptor,
                brand
            );

            var result = await mediator.Send(command, cancellationToken);

            return result.IsSuccess
                ? Ok()
                : BadRequest(result.Failures);
        }
        catch (ArgumentException exception) when (exception.ParamName == "bitcoinAddress")
        {
            return BadRequest("Invalid Bitcoin address format.");
        }
        catch (Exception exception)
        {
            return HandleException(exception);
        }
    }

    [HttpPut("{walletId}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> UpdateWalletAsync(
        [FromRoute] Guid walletId,
        [FromBody] UpdateBitcoinWalletRequest dto,
        CancellationToken cancellationToken = default
    )
    {
        try
        {
            var command = new UpdateBitcoinWalletCommand(
                UserId,
                new BitcoinWalletId(walletId),
                new WalletName(dto.Name),
                new WalletAvatar(new WalletIcon(dto.Icon), new WalletColor(dto.Color))
            );

            var result = await mediator.Send(command, cancellationToken);

            return result.IsSuccess
                ? NoContent()
                : BadRequest(result.Failures);
        }
        catch (Exception exception)
        {
            return HandleException(exception);
        }
    }

    [HttpPost("{walletId}/sync")]
    [EnableRateLimiting(ServiceConstants.RateLimitWalletSync)]
    [ProducesResponseType(StatusCodes.Status202Accepted)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status429TooManyRequests)]
    public async Task<IActionResult> SyncWalletAsync(
        [FromRoute] Guid walletId,
        CancellationToken cancellationToken = default
    )
    {
        var command = new SyncBitcoinWalletCommand(UserId, new BitcoinWalletId(walletId));
        var result = await mediator.Send(command, cancellationToken);

        return result.IsSuccess ? Accepted() : BadRequest(result.Failures);
    }

    [HttpDelete("disconnect/{walletId}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> DisconnectWalletAsync(
        [FromRoute] Guid walletId,
        CancellationToken cancellationToken = default
    )
    {
        var command = new DisconnectBitcoinWalletCommand(UserId, new BitcoinWalletId(walletId));
        var result = await mediator.Send(command, cancellationToken);

        return result.IsSuccess
            ? NoContent()
            : BadRequest(result.Failures);
    }
}