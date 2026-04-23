using Hodler.ApiService.Hubs;
using Hodler.Domain.Portfolios.Models;

namespace Hodler.ApiService.Tests.Hubs;

public class ConnectedPortfolioTrackerTests
{
    private static PortfolioId NewPortfolioId() => new(Guid.NewGuid());

    [Fact]
    public void Add_WithNewConnection_StoresPortfolioId()
    {
        // Arrange
        var sut = new ConnectedPortfolioTracker();
        var portfolioId = NewPortfolioId();

        // Act
        sut.Add("conn-1", portfolioId);

        // Assert
        var connections = sut.GetConnections().ToList();
        Assert.Single(connections);
        Assert.Equal("conn-1", connections[0].Key);
        Assert.Equal(portfolioId, connections[0].Value);
    }

    [Fact]
    public void Add_WithExistingConnectionId_OverwritesPortfolioId()
    {
        // Arrange
        var sut = new ConnectedPortfolioTracker();
        var first = NewPortfolioId();
        var second = NewPortfolioId();

        // Act
        sut.Add("conn-1", first);
        sut.Add("conn-1", second);

        // Assert
        var connections = sut.GetConnections().ToList();
        Assert.Single(connections);
        Assert.Equal(second, connections[0].Value);
    }

    [Fact]
    public void Remove_WithExistingConnection_RemovesIt()
    {
        // Arrange
        var sut = new ConnectedPortfolioTracker();
        sut.Add("conn-1", NewPortfolioId());

        // Act
        sut.Remove("conn-1");

        // Assert
        Assert.Empty(sut.GetConnections());
    }

    [Fact]
    public void Remove_WithNonExistentConnectionId_DoesNotThrow()
    {
        // Arrange
        var sut = new ConnectedPortfolioTracker();

        // Act
        var ex = Record.Exception(() => sut.Remove("non-existent"));

        // Assert
        Assert.Null(ex);
    }

    [Fact]
    public void GetConnections_WithMultipleConnections_ReturnsAll()
    {
        // Arrange
        var sut = new ConnectedPortfolioTracker();
        var id1 = NewPortfolioId();
        var id2 = NewPortfolioId();
        sut.Add("conn-1", id1);
        sut.Add("conn-2", id2);

        // Act
        var connections = sut.GetConnections().ToList();

        // Assert
        Assert.Equal(2, connections.Count);
        Assert.Contains(connections, c => c.Key == "conn-1" && c.Value.Equals(id1));
        Assert.Contains(connections, c => c.Key == "conn-2" && c.Value.Equals(id2));
    }

    [Fact]
    public void GetConnections_AfterRemovingOne_ReturnsRemainingConnections()
    {
        // Arrange
        var sut = new ConnectedPortfolioTracker();
        var id1 = NewPortfolioId();
        var id2 = NewPortfolioId();
        sut.Add("conn-1", id1);
        sut.Add("conn-2", id2);

        // Act
        sut.Remove("conn-1");

        // Assert
        var connections = sut.GetConnections().ToList();
        Assert.Single(connections);
        Assert.Equal("conn-2", connections[0].Key);
    }
}
