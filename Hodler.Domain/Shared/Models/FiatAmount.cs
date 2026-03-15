namespace Hodler.Domain.Shared.Models;

public record FiatAmount
{
    public decimal Amount { get; }
    public FiatCurrency FiatCurrency { get; }

    public static FiatAmount ZeroUsDollars => new(0, FiatCurrency.UsDollar);

    public FiatAmount(decimal Amount, FiatCurrency FiatCurrency)
    {
        this.Amount = System.Math.Abs(Amount);
        this.FiatCurrency = FiatCurrency;
    }

    public static implicit operator decimal(FiatAmount fiatAmount) => fiatAmount.Amount;
    public static implicit operator FiatAmount(decimal amount) => new(amount, FiatCurrency.UsDollar);

    public static FiatAmount operator +(FiatAmount left, FiatAmount right)
    {
        if (left.FiatCurrency.Id != right.FiatCurrency.Id)
            throw new InvalidOperationException("Cannot add amounts in different currencies.");

        return new FiatAmount(left.Amount + right.Amount, left.FiatCurrency);
    }

    public static FiatAmount operator -(FiatAmount left, FiatAmount right)
    {
        if (left.FiatCurrency.Id != right.FiatCurrency.Id)
            throw new InvalidOperationException("Cannot subtract amounts in different currencies.");

        return new FiatAmount(left.Amount - right.Amount, left.FiatCurrency);
    }

    public static FiatAmount operator *(FiatAmount left, FiatAmount right)
    {
        if (left.FiatCurrency.Id != right.FiatCurrency.Id)
            throw new InvalidOperationException("Cannot multiply amounts in different currencies.");

        return new FiatAmount(left.Amount * right.Amount, left.FiatCurrency);
    }

    public static FiatAmount operator /(FiatAmount left, FiatAmount right)
    {
        if (left.FiatCurrency.Id != right.FiatCurrency.Id)
            throw new InvalidOperationException("Cannot multiply amounts in different currencies.");

        if (right == 0)
            throw new DivideByZeroException("Cannot divide by zero.");

        return new FiatAmount(left.Amount / right.Amount, left.FiatCurrency);
    }

    public static FiatAmount operator +(FiatAmount left, decimal right) => new(left.Amount * right, left.FiatCurrency);
    public static FiatAmount operator +(decimal left, FiatAmount right) => new(left * right.Amount, right.FiatCurrency);

    public static FiatAmount operator -(FiatAmount left, decimal right) => new(left.Amount * right, left.FiatCurrency);
    public static FiatAmount operator -(decimal left, FiatAmount right) => new(left * right.Amount, right.FiatCurrency);

    public static FiatAmount operator *(FiatAmount left, decimal right) => new(left.Amount * right, left.FiatCurrency);
    public static FiatAmount operator *(decimal left, FiatAmount right) => new(left * right.Amount, right.FiatCurrency);

    public static FiatAmount operator /(FiatAmount left, decimal right)
    {
        if (right == 0)
        {
            throw new DivideByZeroException("Cannot divide by zero.");
        }

        return new FiatAmount(left.Amount / right, left.FiatCurrency);
    }

    public static FiatAmount operator /(decimal left, FiatAmount right)
    {
        if (right == 0)
        {
            throw new DivideByZeroException("Cannot divide by zero.");
        }

        return new FiatAmount(left / right.Amount, right.FiatCurrency);
    }


    public override string ToString() => $"{Amount} {FiatCurrency.Symbol}";

    public bool IsInCurrency(FiatCurrency fiatCurrency) => FiatCurrency.Id == fiatCurrency.Id;

    public static FiatAmount Zero(FiatCurrency fiatCurrency) => new(0, fiatCurrency);
};