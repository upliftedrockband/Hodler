# Hodler 🪙

## Description

This project, developed in ASP.NET Core using C# 13.0, serves as
a Bitcoin investment tracker that simplifies portfolio management for investors, offering seamless integration with popular exchanges, tax-aware insights, and real-time profit/loss analysis. 

We aim to empower Bitcoin holders with a secure and simple tool that demystifies complex tax regulations and provides clear, actionable financial intelligence.

## Features

- Self-Hosting: Take control of your own data by self hosting hodler in your home lab
- User Authentication: create accounts and log in securely
- All your transactions in one place: Track your transactions by adding, editing and removing them
- Data Import and Synchronization: Automatic import of transaction history from connected exchanges
- **Expanded Exchange Support**: Full support for 17 cryptocurrency exchanges via CCXT integration:
  - Kraken
  - BitPanda
  - Binance
  - Coinbase
  - Bybit
  - OKX
  - Bitfinex
  - KuCoin
  - Gate.io
  - HTX (formerly Huobi)
  - Bitget
  - MEXC
  - Crypto.com
  - BingX
  - BitMart
  - WhiteBit
  - CoinEx
  - Note: Upbit will be added when supported by CryptoClients.Net library
- Portfolio Tracking: Real-time updates of BTC prices and portfolio values, total BTC holdings, overall profit/loss and much more
- Reporting: Provide transaction history and performance reports
- Beutiful and Simple: intuitive, user-friendly interface with clear visualizations of data and insights

## Prerequisites

Ensure you have the following installed:

- [.NET SDK 9.0](https://dotnet.microsoft.com/download)

## Installation

1. Clone the repository:
    ```bash
    git clone https://github.com/assemnabill/Hodler.git
    cd Hodler
    ```
2. Restore .NET dependencies:
    ```bash
    dotnet restore
    ```
3. Configure CoinDesk Api:

Update the `appsettings.json` file with your personal api key.
```json
{
   "ExternalApis": {
      "CoinDesk": {
         "ApiKey": "your_api_key_here"
      }
   }
}
```

## Usage

1. Run the application in the development mode:
    ```bash
    dotnet run
    ```

## Testing
Run unit tests using the following command:

```bash
  dotnet test
```

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository.
2. Create a new branch for your feature:
    ```bash
    git checkout -b feature-name
    ```
3. Commit your changes and push to your forked repository.
4. Open a Pull Request in this repository, describing your changes.

## License

This project is licensed under the [LICENSE NAME] license. See the `LICENSE` file for more details.

## Acknowledgments

- [List libraries, frameworks, or support resources you used in the project, e.g., ASP.NET Core, Entity Framework Core, etc.]

## Contact

For queries or collaborations, reach out at [your-email@example.com].

## Expanding Crypto Exchange Support

Hodler supports 17 cryptocurrency exchanges through the CCXT library ecosystem (CryptoClients.Net).

### Currently Supported Exchanges

All 17 exchanges have full transaction sync implementations:
- Kraken
- BitPanda
- Binance
- Coinbase
- Bybit
- OKX
- Bitfinex
- KuCoin
- Gate.io
- HTX (formerly Huobi)
- Bitget
- MEXC
- Crypto.com
- BingX
- BitMart
- WhiteBit
- CoinEx

**Note**: Upbit is in the enum but not yet implemented due to library support availability in CryptoClients.Net v3.8.0.

### Adding Support for a New Exchange

To add support for an additional exchange:

1. **Create an API Client Implementation**
   - Create a new directory in `Hodler.Integration.ExternalApis/Portfolios/SyncWithExchange/[ExchangeName]/`
   - Implement `ICryptoExchangeApiClient` interface
   - Use existing implementations as templates (e.g., Kraken, Binance, Coinbase)
   - Leverage the appropriate client from the `CryptoClients.Net` NuGet package

2. **Add the Exchange to Enums**
   - Add the exchange to `CryptoExchangeName` enum in both `Hodler.Domain` and `Hodler.Contracts`
   - Add the corresponding entry to `ApiKeyName` enum in `Hodler.Domain`

3. **Register the Service**
   - Update `Hodler.Integration.ExternalApis/ServiceCollectionExtensions.cs` to register your new API client
   - Update `Hodler.Application/ServiceCollectionExtensions.cs` to register the exchange-specific portfolio sync service

4. **Test Your Implementation**
   - Ensure transaction syncing works correctly with the exchange's API
   - Verify caching behavior
   - Test with different trading pairs and transaction types

### Technical Details

The system uses the `CryptoClients.Net` library (v3.8.0+) which provides .NET wrappers for many cryptocurrency exchange APIs. Each exchange has unique API structures and requirements, so implementations need to be tailored to the specific exchange's API format.

For detailed API documentation for each exchange, refer to the [CryptoClients.Net GitHub repository](https://github.com/JKorf/CryptoClients.Net).
