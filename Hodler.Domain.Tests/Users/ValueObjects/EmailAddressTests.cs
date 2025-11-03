using Hodler.Domain.Users.ValueObjects;

namespace Hodler.Domain.Tests.Users.ValueObjects;

public class EmailAddressTests
{
    [Theory]
    [InlineData("user@example.com")]
    [InlineData("test.user@example.com")]
    [InlineData("user+tag@example.com")]
    [InlineData("user_name@example.co.uk")]
    [InlineData("user123@subdomain.example.com")]
    [InlineData("a@b.com")]
    public void Constructor_WithValidEmail_ShouldCreateInstance(string validEmail)
    {
        // Act
        var emailAddress = new EmailAddress(validEmail);

        // Assert
        Assert.NotNull(emailAddress);
        Assert.Equal(validEmail.ToLowerInvariant(), emailAddress.Value);
    }

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("   ")]
    public void Constructor_WithNullOrEmpty_ShouldThrowArgumentException(string? invalidEmail)
    {
        // Act & Assert
        Assert.Throws<ArgumentException>(() => new EmailAddress(invalidEmail!));
    }

    [Theory]
    [InlineData("invalid.email")]
    [InlineData("@example.com")]
    [InlineData("user@")]
    [InlineData("user @example.com")]
    [InlineData("user@exam ple.com")]
    [InlineData("user@@example.com")]
    public void Constructor_WithInvalidFormat_ShouldThrowArgumentException(string invalidEmail)
    {
        // Act & Assert
        Assert.Throws<ArgumentException>(() => new EmailAddress(invalidEmail));
    }

    [Fact]
    public void Constructor_WithEmailTooLong_ShouldThrowArgumentException()
    {
        // Arrange
        var localPart = new string('a', 64);
        var domain = new string('b', 191) + ".com"; // Total > 254
        var tooLongEmail = $"{localPart}@{domain}";

        // Act & Assert
        Assert.Throws<ArgumentException>(() => new EmailAddress(tooLongEmail));
    }

    [Fact]
    public void Constructor_ShouldConvertToLowerCase()
    {
        // Arrange
        var mixedCaseEmail = "User@Example.COM";

        // Act
        var emailAddress = new EmailAddress(mixedCaseEmail);

        // Assert
        Assert.Equal("user@example.com", emailAddress.Value);
    }

    [Fact]
    public void Constructor_ShouldTrimWhitespace()
    {
        // Arrange
        var emailWithWhitespace = "  user@example.com  ";

        // Act
        var emailAddress = new EmailAddress(emailWithWhitespace);

        // Assert
        Assert.Equal("user@example.com", emailAddress.Value);
    }

    [Fact]
    public void GetDomain_ShouldReturnCorrectDomain()
    {
        // Arrange
        var emailAddress = new EmailAddress("user@example.com");

        // Act
        var domain = emailAddress.GetDomain();

        // Assert
        Assert.Equal("example.com", domain);
    }

    [Fact]
    public void GetDomain_WithSubdomain_ShouldReturnFullDomain()
    {
        // Arrange
        var emailAddress = new EmailAddress("user@mail.example.com");

        // Act
        var domain = emailAddress.GetDomain();

        // Assert
        Assert.Equal("mail.example.com", domain);
    }

    [Fact]
    public void GetLocalPart_ShouldReturnCorrectLocalPart()
    {
        // Arrange
        var emailAddress = new EmailAddress("user@example.com");

        // Act
        var localPart = emailAddress.GetLocalPart();

        // Assert
        Assert.Equal("user", localPart);
    }

    [Fact]
    public void GetLocalPart_WithComplexLocalPart_ShouldReturnFullLocalPart()
    {
        // Arrange
        var emailAddress = new EmailAddress("test.user+tag@example.com");

        // Act
        var localPart = emailAddress.GetLocalPart();

        // Assert
        Assert.Equal("test.user+tag", localPart);
    }

    [Fact]
    public void Equals_WithSameValue_ShouldReturnTrue()
    {
        // Arrange
        var email1 = new EmailAddress("user@example.com");
        var email2 = new EmailAddress("user@example.com");

        // Act & Assert
        Assert.True(email1.Equals(email2));
        Assert.True(email1 == email2);
        Assert.False(email1 != email2);
    }

    [Fact]
    public void Equals_WithDifferentValue_ShouldReturnFalse()
    {
        // Arrange
        var email1 = new EmailAddress("user1@example.com");
        var email2 = new EmailAddress("user2@example.com");

        // Act & Assert
        Assert.False(email1.Equals(email2));
        Assert.False(email1 == email2);
        Assert.True(email1 != email2);
    }

    [Fact]
    public void Equals_WithNull_ShouldReturnFalse()
    {
        // Arrange
        var emailAddress = new EmailAddress("user@example.com");

        // Act & Assert
        Assert.False(emailAddress.Equals(null));
        Assert.False(emailAddress == null);
        Assert.True(emailAddress != null);
    }

    [Fact]
    public void GetHashCode_WithSameValue_ShouldReturnSameHashCode()
    {
        // Arrange
        var email1 = new EmailAddress("user@example.com");
        var email2 = new EmailAddress("user@example.com");

        // Act & Assert
        Assert.Equal(email1.GetHashCode(), email2.GetHashCode());
    }

    [Fact]
    public void ToString_ShouldReturnValue()
    {
        // Arrange
        var emailAddress = new EmailAddress("user@example.com");

        // Act
        var result = emailAddress.ToString();

        // Assert
        Assert.Equal("user@example.com", result);
    }

    [Fact]
    public void ImplicitOperator_ShouldConvertToString()
    {
        // Arrange
        var emailAddress = new EmailAddress("user@example.com");

        // Act
        string result = emailAddress;

        // Assert
        Assert.Equal("user@example.com", result);
    }

    [Fact]
    public void Create_WithValidEmail_ShouldReturnInstance()
    {
        // Act
        var emailAddress = EmailAddress.Create("user@example.com");

        // Assert
        Assert.NotNull(emailAddress);
        Assert.Equal("user@example.com", emailAddress.Value);
    }

    [Fact]
    public void TryCreate_WithValidEmail_ShouldReturnTrue()
    {
        // Act
        var success = EmailAddress.TryCreate("user@example.com", out var emailAddress);

        // Assert
        Assert.True(success);
        Assert.NotNull(emailAddress);
        Assert.Equal("user@example.com", emailAddress!.Value);
    }

    [Fact]
    public void TryCreate_WithInvalidEmail_ShouldReturnFalse()
    {
        // Act
        var success = EmailAddress.TryCreate("invalid.email", out var emailAddress);

        // Assert
        Assert.False(success);
        Assert.Null(emailAddress);
    }
}
