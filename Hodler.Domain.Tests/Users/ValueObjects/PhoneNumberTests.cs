using Hodler.Domain.Users.ValueObjects;

namespace Hodler.Domain.Tests.Users.ValueObjects;

public class PhoneNumberTests
{
    [Theory]
    [InlineData("+14155552671")] // US
    [InlineData("+442071838750")] // UK
    [InlineData("+491234567890")] // Germany
    [InlineData("+33123456789")] // France
    [InlineData("+818012345678")] // Japan
    [InlineData("+8613800138000")] // China
    [InlineData("+919876543210")] // India
    [InlineData("+201234567890")] // Egypt
    public void Constructor_WithValidPhoneNumber_ShouldCreateInstance(string validPhone)
    {
        // Act
        var phoneNumber = new PhoneNumber(validPhone);

        // Assert
        Assert.NotNull(phoneNumber);
        Assert.Equal(validPhone, phoneNumber.Value);
    }

    [Theory]
    [InlineData("14155552671")] // Missing +
    [InlineData("4155552671")] // Missing country code
    [InlineData("415-555-2671")] // US format with dashes
    [InlineData("(415) 555-2671")] // US format with parentheses
    public void Constructor_WithPhoneNumberMissingPlus_ShouldNormalizeAndCreateInstance(string phoneWithoutPlus)
    {
        // Act
        var phoneNumber = new PhoneNumber(phoneWithoutPlus);

        // Assert
        Assert.NotNull(phoneNumber);
        Assert.StartsWith("+", phoneNumber.Value);
    }

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("   ")]
    public void Constructor_WithNullOrEmpty_ShouldThrowArgumentException(string? invalidPhone)
    {
        // Act & Assert
        Assert.Throws<ArgumentException>(() => new PhoneNumber(invalidPhone!));
    }

    [Theory]
    [InlineData("+123")] // Too short (only 3 digits)
    [InlineData("+12")] // Too short (only 2 digits)
    [InlineData("+1234567890123456")] // Too long (16 digits)
    public void Constructor_WithInvalidLength_ShouldThrowArgumentException(string invalidPhone)
    {
        // Act & Assert
        Assert.Throws<ArgumentException>(() => new PhoneNumber(invalidPhone));
    }

    [Theory]
    [InlineData("++1234567890")] // Double plus
    public void Constructor_WithInvalidCharacters_ShouldThrowArgumentException(string invalidPhone)
    {
        // Act & Assert
        Assert.Throws<ArgumentException>(() => new PhoneNumber(invalidPhone));
    }

    [Fact]
    public void Constructor_WithSpaces_ShouldNormalizeAndCreateInstance()
    {
        // Arrange
        var phoneWithSpaces = "+123 456 7890";

        // Act
        var phoneNumber = new PhoneNumber(phoneWithSpaces);

        // Assert
        Assert.Equal("+1234567890", phoneNumber.Value);
    }

    [Fact]
    public void Constructor_ShouldNormalizePhoneNumber()
    {
        // Arrange
        var phoneWithFormatting = "+1 (415) 555-2671";

        // Act
        var phoneNumber = new PhoneNumber(phoneWithFormatting);

        // Assert
        Assert.Equal("+14155552671", phoneNumber.Value);
    }

    [Fact]
    public void Constructor_ShouldTrimWhitespace()
    {
        // Arrange
        var phoneWithWhitespace = "  +14155552671  ";

        // Act
        var phoneNumber = new PhoneNumber(phoneWithWhitespace);

        // Assert
        Assert.Equal("+14155552671", phoneNumber.Value);
    }

    [Fact]
    public void CountryCode_ForUSNumber_ShouldReturnCorrectCountryCode()
    {
        // Arrange
        var phoneNumber = new PhoneNumber("+14155552671");

        // Act
        var countryCode = phoneNumber.CountryCode;

        // Assert
        Assert.Equal("1", countryCode);
    }

    [Fact]
    public void CountryCode_ForUKNumber_ShouldReturnCorrectCountryCode()
    {
        // Arrange
        var phoneNumber = new PhoneNumber("+442071838750");

        // Act
        var countryCode = phoneNumber.CountryCode;

        // Assert
        Assert.Equal("44", countryCode);
    }

    [Fact]
    public void CountryCode_ForEgyptNumber_ShouldReturnCorrectCountryCode()
    {
        // Arrange
        var phoneNumber = new PhoneNumber("+201234567890");

        // Act
        var countryCode = phoneNumber.CountryCode;

        // Assert
        Assert.Equal("20", countryCode);
    }

    [Fact]
    public void NationalNumber_ForUSNumber_ShouldReturnCorrectNationalNumber()
    {
        // Arrange
        var phoneNumber = new PhoneNumber("+14155552671");

        // Act
        var nationalNumber = phoneNumber.NationalNumber;

        // Assert
        Assert.Equal("4155552671", nationalNumber);
    }

    [Fact]
    public void NationalNumber_ForUKNumber_ShouldReturnCorrectNationalNumber()
    {
        // Arrange
        var phoneNumber = new PhoneNumber("+442071838750");

        // Act
        var nationalNumber = phoneNumber.NationalNumber;

        // Assert
        Assert.Equal("2071838750", nationalNumber);
    }

    [Fact]
    public void Equals_WithSameValue_ShouldReturnTrue()
    {
        // Arrange
        var phone1 = new PhoneNumber("+14155552671");
        var phone2 = new PhoneNumber("+14155552671");

        // Act & Assert
        Assert.True(phone1.Equals(phone2));
        Assert.True(phone1 == phone2);
        Assert.False(phone1 != phone2);
    }

    [Fact]
    public void Equals_WithDifferentValue_ShouldReturnFalse()
    {
        // Arrange
        var phone1 = new PhoneNumber("+14155552671");
        var phone2 = new PhoneNumber("+14155552672");

        // Act & Assert
        Assert.False(phone1.Equals(phone2));
        Assert.False(phone1 == phone2);
        Assert.True(phone1 != phone2);
    }

    [Fact]
    public void Equals_WithNull_ShouldReturnFalse()
    {
        // Arrange
        var phoneNumber = new PhoneNumber("+14155552671");

        // Act & Assert
        Assert.False(phoneNumber.Equals(null));
        Assert.False(phoneNumber == null);
        Assert.True(phoneNumber != null);
    }

    [Fact]
    public void GetHashCode_WithSameValue_ShouldReturnSameHashCode()
    {
        // Arrange
        var phone1 = new PhoneNumber("+14155552671");
        var phone2 = new PhoneNumber("+14155552671");

        // Act & Assert
        Assert.Equal(phone1.GetHashCode(), phone2.GetHashCode());
    }

    [Fact]
    public void ToString_ShouldReturnValue()
    {
        // Arrange
        var phoneNumber = new PhoneNumber("+14155552671");

        // Act
        var result = phoneNumber.ToString();

        // Assert
        Assert.Equal("+14155552671", result);
    }
}
