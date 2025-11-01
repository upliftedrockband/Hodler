using Hodler.Domain.Users.ValueObjects;

namespace Hodler.Domain.Tests.Users.ValueObjects;

public class UserNameTests
{
    [Theory]
    [InlineData("john_doe")]
    [InlineData("user123")]
    [InlineData("test.user")]
    [InlineData("user-name")]
    [InlineData("abc")]
    [InlineData("a1b2c3d4e5f6g7h8i9j0k1l2m3")]
    public void Constructor_WithValidUserName_ShouldCreateInstance(string validUserName)
    {
        // Act
        var userName = new UserName(validUserName);

        // Assert
        Assert.NotNull(userName);
        Assert.Equal(validUserName.ToLowerInvariant(), userName.Value);
    }

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("   ")]
    public void Constructor_WithNullOrEmpty_ShouldThrowArgumentException(string? invalidUserName)
    {
        // Act & Assert
        Assert.Throws<ArgumentException>(() => new UserName(invalidUserName!));
    }

    [Theory]
    [InlineData("ab")] // Too short
    [InlineData("a")] // Too short
    [InlineData("abcdefghijklmnopqrstuvwxyz12345")] // Too long (31 chars)
    public void Constructor_WithInvalidLength_ShouldThrowArgumentException(string invalidUserName)
    {
        // Act & Assert
        Assert.Throws<ArgumentException>(() => new UserName(invalidUserName));
    }

    [Theory]
    [InlineData(".username")] // Starts with dot
    [InlineData("username.")] // Ends with dot
    [InlineData("_username")] // Starts with underscore
    [InlineData("username_")] // Ends with underscore
    [InlineData("-username")] // Starts with dash
    [InlineData("username-")] // Ends with dash
    [InlineData("user name")] // Contains space
    [InlineData("user@name")] // Contains special char
    [InlineData("user#name")] // Contains special char
    public void Constructor_WithInvalidFormat_ShouldThrowArgumentException(string invalidUserName)
    {
        // Act & Assert
        Assert.Throws<ArgumentException>(() => new UserName(invalidUserName));
    }

    [Theory]
    [InlineData("admin")]
    [InlineData("administrator")]
    [InlineData("root")]
    [InlineData("system")]
    [InlineData("test")]
    [InlineData("support")]
    public void Constructor_WithReservedName_ShouldThrowArgumentException(string reservedName)
    {
        // Act & Assert
        Assert.Throws<ArgumentException>(() => new UserName(reservedName));
    }

    [Fact]
    public void Constructor_ShouldConvertToLowerCase()
    {
        // Arrange
        var mixedCaseUserName = "JohnDoe123";

        // Act
        var userName = new UserName(mixedCaseUserName);

        // Assert
        Assert.Equal("johndoe123", userName.Value);
    }

    [Fact]
    public void Constructor_ShouldTrimWhitespace()
    {
        // Arrange
        var userNameWithWhitespace = "  john_doe  ";

        // Act
        var userName = new UserName(userNameWithWhitespace);

        // Assert
        Assert.Equal("john_doe", userName.Value);
    }

    [Fact]
    public void Length_ShouldReturnCorrectValue()
    {
        // Arrange
        var userName = new UserName("john_doe");

        // Act
        var length = userName.Length;

        // Assert
        Assert.Equal(8, length);
    }

    [Fact]
    public void Equals_WithSameValue_ShouldReturnTrue()
    {
        // Arrange
        var userName1 = new UserName("john_doe");
        var userName2 = new UserName("john_doe");

        // Act & Assert
        Assert.True(userName1.Equals(userName2));
        Assert.True(userName1 == userName2);
        Assert.False(userName1 != userName2);
    }

    [Fact]
    public void Equals_WithDifferentValue_ShouldReturnFalse()
    {
        // Arrange
        var userName1 = new UserName("john_doe");
        var userName2 = new UserName("jane_doe");

        // Act & Assert
        Assert.False(userName1.Equals(userName2));
        Assert.False(userName1 == userName2);
        Assert.True(userName1 != userName2);
    }

    [Fact]
    public void Equals_WithNull_ShouldReturnFalse()
    {
        // Arrange
        var userName = new UserName("john_doe");

        // Act & Assert
        Assert.False(userName.Equals(null));
        Assert.False(userName == null);
        Assert.True(userName != null);
    }

    [Fact]
    public void GetHashCode_WithSameValue_ShouldReturnSameHashCode()
    {
        // Arrange
        var userName1 = new UserName("john_doe");
        var userName2 = new UserName("john_doe");

        // Act & Assert
        Assert.Equal(userName1.GetHashCode(), userName2.GetHashCode());
    }

    [Fact]
    public void ToString_ShouldReturnValue()
    {
        // Arrange
        var userName = new UserName("john_doe");

        // Act
        var result = userName.ToString();

        // Assert
        Assert.Equal("john_doe", result);
    }

    [Fact]
    public void ImplicitOperator_ShouldConvertToString()
    {
        // Arrange
        var userName = new UserName("john_doe");

        // Act
        string result = userName;

        // Assert
        Assert.Equal("john_doe", result);
    }

    [Fact]
    public void Create_WithValidUserName_ShouldReturnInstance()
    {
        // Act
        var userName = UserName.Create("john_doe");

        // Assert
        Assert.NotNull(userName);
        Assert.Equal("john_doe", userName.Value);
    }

    [Fact]
    public void TryCreate_WithValidUserName_ShouldReturnTrue()
    {
        // Act
        var success = UserName.TryCreate("john_doe", out var userName);

        // Assert
        Assert.True(success);
        Assert.NotNull(userName);
        Assert.Equal("john_doe", userName!.Value);
    }

    [Fact]
    public void TryCreate_WithInvalidUserName_ShouldReturnFalse()
    {
        // Act
        var success = UserName.TryCreate("ab", out var userName);

        // Assert
        Assert.False(success);
        Assert.Null(userName);
    }
}
