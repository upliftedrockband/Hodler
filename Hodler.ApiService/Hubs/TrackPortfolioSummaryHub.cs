using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Users.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.SignalR;

namespace Hodler.ApiService.Hubs;

/// <summary>
/// Pushes portfolio summaries over SignalR. The subscription is derived from the authenticated
/// user, so a connection can never observe another account's portfolio: the optional
/// <c>portfolioId</c> query parameter is only accepted when it matches the caller's portfolio.
/// </summary>
[Authorize]
public class TrackPortfolioSummaryHub : Hub
{
    private readonly IConnectedPortfolioTracker _connectedPortfolioTracker;
    private readonly IPortfolioQueryService _portfolioQueryService;

    public TrackPortfolioSummaryHub(
        IConnectedPortfolioTracker connectedPortfolioTracker,
        IPortfolioQueryService portfolioQueryService
    )
    {
        _connectedPortfolioTracker = connectedPortfolioTracker;
        _portfolioQueryService = portfolioQueryService;
    }

    public override async Task OnConnectedAsync()
    {
        var userId = TryGetUserId(Context.User);

        if (userId is null)
        {
            Context.Abort();
            return;
        }

        var portfolio = await _portfolioQueryService.FindPortfolioAsync(
            userId,
            Context.ConnectionAborted
        );

        if (portfolio is null || !IsRequestedPortfolioOwnedByCaller(portfolio.Id))
        {
            Context.Abort();
            return;
        }

        _connectedPortfolioTracker.Add(Context.ConnectionId, portfolio.Id);

        await base.OnConnectedAsync();
    }

    public override Task OnDisconnectedAsync(Exception? exception)
    {
        _connectedPortfolioTracker.Remove(Context.ConnectionId);

        return base.OnDisconnectedAsync(exception);
    }

    /// <summary>
    /// Older clients still send the portfolio id they loaded. Accept it only when it is the
    /// caller's own portfolio; a missing parameter is fine and a foreign one is rejected.
    /// </summary>
    private bool IsRequestedPortfolioOwnedByCaller(PortfolioId ownedPortfolioId)
    {
        var requested = Context.GetHttpContext()?.Request.Query["portfolioId"].ToString();

        if (string.IsNullOrEmpty(requested))
            return true;

        return Guid.TryParse(requested, out var requestedId)
               && requestedId == ownedPortfolioId.Value;
    }

    private static UserId? TryGetUserId(ClaimsPrincipal? principal)
    {
        var subject = principal?.FindFirst(JwtRegisteredClaimNames.Sub)?.Value;

        return Guid.TryParse(subject, out var userId) ? new UserId(userId) : null;
    }
}
