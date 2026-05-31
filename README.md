# JaxSwiftClient

A modern Swift gRPC client for the JAX trading data service, built with async/await support and mTLS authentication.

## Features

- 🚀 **Modern Swift**: Built with Swift 5.0+ and async/await patterns
- 🔐 **mTLS Support**: Full mutual TLS authentication with client certificates
- 📱 **iOS/macOS Ready**: Supports iOS 18.5+ and macOS 15.5+
- 📊 **Trading Data**: Access to market data, aggregates, and options analytics
- 🎯 **Easy to Use**: Simple client wrapper for common operations
- ⚡ **High Performance**: Built on Swift NIO for optimal performance
- 🧪 **Well Tested**: Comprehensive unit tests included

## Requirements

- **iOS**: 18.5 or later
- **macOS**: 15.5 or later
- **Swift**: 5.0 or later
- **Xcode**: 15.0 or later

## Installation

### Swift Package Manager

Add the following to your `Package.swift` file:

```swift
dependencies: [
    .package(url: "https://github.com/your-org/jax-swift-client.git", from: "1.0.0")
]
```

Or add it through Xcode:
1. File → Add Package Dependencies
2. Enter the repository URL
3. Select the version and add to your target

## Quick Start

### Basic Usage

```swift
import JaxSwiftClient

// Configure the client
let configuration = JaxClientConfiguration(
    host: "your-server.com",
    port: 443,
    enableTLS: true
)

// Create and initialize the client
let client = JaxClient(configuration: configuration)
try await client.initialize()

// Get last trade data
let lastTrade = try await client.getLastTrade(
    params: GetLastTradeParams(ticker: "AAPL")
)
print("AAPL Price: $\(lastTrade.price)")
```

### Using the Simple Client

For common operations, use the `SimpleJaxClient` wrapper:

```swift
import JaxSwiftClient

let simpleClient = SimpleJaxClient(configuration: configuration)
try await simpleClient.initialize()

// Get current price
let price = try await simpleClient.getCurrentPrice(for: "AAPL")

// Get daily bars
let dailyBars = try await simpleClient.getDailyBars(
    for: "SPY",
    from: "2024-01-01",
    to: "2024-01-31"
)

// Get options data
let dexData = try await simpleClient.getDexByStrikes(
    for: "SPY",
    numStrikes: 5
)
```

## Configuration

### Basic Configuration

```swift
let configuration = JaxClientConfiguration(
    host: "localhost",
    port: 50051,
    enableTLS: false
)
```

### mTLS Configuration

```swift
let configuration = JaxClientConfiguration(
    host: "secure-server.com",
    port: 443,
    clientCertificatePath: "/path/to/client.crt",
    clientKeyPath: "/path/to/client.key",
    caCertificatePath: "/path/to/ca.crt",
    timeout: 30.0,
    enableTLS: true
)
```

### Configuration Options

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `host` | String | "localhost" | Server hostname |
| `port` | Int | 50051 | Server port |
| `clientCertificatePath` | String? | nil | Path to client certificate |
| `clientKeyPath` | String? | nil | Path to client private key |
| `caCertificatePath` | String? | nil | Path to CA certificate |
| `timeout` | TimeInterval | 30.0 | Request timeout in seconds |
| `enableTLS` | Bool | true | Enable TLS encryption |

## API Reference

### Market Data

#### Get Last Trade

```swift
let lastTrade = try await client.getLastTrade(
    params: GetLastTradeParams(ticker: "AAPL")
)
// Returns: LastTradeResponse with price, size, timestamp, exchange
```

#### Get Aggregates

```swift
let aggregates = try await client.getAggregates(
    params: GetAggregatesParams(
        ticker: "SPY",
        multiplier: 1,
        timespan: "day",
        from: "2024-01-01",
        to: "2024-01-31",
        adjusted: true
    )
)
// Returns: AggregatesResponse with array of OHLCV bars
```

**Timespan Options:**
- `"minute"` - 1-minute bars
- `"hour"` - 1-hour bars  
- `"day"` - 1-day bars
- `"week"` - 1-week bars
- `"month"` - 1-month bars

### Options Data

#### Get Delta Exposure (DEX)

```swift
let dexData = try await client.getDex(
    params: GetDexParams(
        underlyingAsset: "SPY",
        startStrikePrice: 400.0,
        endStrikePrice: 500.0
    )
)
// Returns: DexResponse with spot price and strike data
```

#### Get Gamma Exposure (GEX)

```swift
let gexData = try await client.getGex(
    params: GetGexParams(
        underlyingAsset: "SPY",
        startStrikePrice: 400.0,
        endStrikePrice: 500.0
    )
)
// Returns: GexResponse with spot price and strike data
```

#### Get DEX/GEX by Strikes

```swift
let dexData = try await client.getDexByStrikes(
    params: GetDexByStrikesParams(
        underlyingAsset: "SPY",
        numStrikes: 5  // Must be odd number
    )
)
```

## Data Models

### LastTradeResponse

```swift
struct LastTradeResponse {
    let price: Double        // Last trade price
    let size: Double         // Trade size
    let timestamp: Int64     // Unix timestamp in milliseconds
    let exchange: String     // Exchange name
}
```

### AggregateBar

```swift
struct AggregateBar {
    let open: Double         // Opening price
    let high: Double         // High price
    let low: Double          // Low price
    let close: Double        // Closing price
    let volume: Double       // Volume
    let vwap: Double         // Volume-weighted average price
    let timestamp: Int64     // Unix timestamp in milliseconds
    let transactions: Int64  // Number of transactions
}
```

### DexResponse / GexResponse

```swift
struct DexResponse {
    let spotPrice: Double                                    // Current spot price
    let strikePrices: [String: ExpirationDateMap]           // Strike price data
}

struct ExpirationDateMap {
    let expirationDates: [String: OptionTypeMap]            // Expiration dates
}

struct OptionTypeMap {
    let optionTypes: [String: DexValue]                     // Option types (call/put)
}

struct DexValue {
    let value: Double                                        // DEX/GEX value
}
```

## Error Handling

The client provides comprehensive error handling with the `JaxClientError` enum:

```swift
do {
    let data = try await client.getLastTrade(params: params)
} catch let error as JaxClientError {
    switch error {
    case .connectionFailed(let underlyingError):
        print("Connection failed: \(underlyingError)")
    case .authenticationFailed(let underlyingError):
        print("Authentication failed: \(underlyingError)")
    case .certificateLoadFailed(let path):
        print("Failed to load certificate from: \(path)")
    case .requestTimeout:
        print("Request timed out")
    case .serverError(let message):
        print("Server error: \(message)")
    default:
        print("Other error: \(error.localizedDescription)")
    }
} catch {
    print("Unexpected error: \(error)")
}
```

### Error Types

| Error | Description |
|-------|-------------|
| `invalidURL` | Malformed or invalid URL |
| `connectionFailed` | Unable to establish connection |
| `authenticationFailed` | Client certificate authentication failed |
| `certificateLoadFailed` | Unable to load client certificate |
| `invalidCertificate` | Invalid or corrupted certificate |
| `requestTimeout` | Request exceeded timeout duration |
| `serverError` | Server returned an error response |
| `invalidResponse` | Server response could not be parsed |
| `networkError` | Network-level error occurred |
| `configurationError` | Invalid client configuration |
| `unsupportedOperation` | Requested operation not supported |

## Certificate Management

### Loading Certificates from Files

```swift
let configuration = JaxClientConfiguration(
    host: "secure-server.com",
    port: 443,
    clientCertificatePath: Bundle.main.path(forResource: "client", ofType: "crt"),
    clientKeyPath: Bundle.main.path(forResource: "client", ofType: "key"),
    caCertificatePath: Bundle.main.path(forResource: "ca", ofType: "crt"),
    enableTLS: true
)
```

### Certificate Format

The client supports PEM format certificates:

```
-----BEGIN CERTIFICATE-----
MIIDXTCCAkWgAwIBAgIJAKoK/OvM8...
-----END CERTIFICATE-----
```

## Examples

### Complete Trading App Example

```swift
import JaxSwiftClient

class TradingDataService {
    private let client: SimpleJaxClient
    
    init() {
        let config = JaxClientConfiguration(
            host: "api.your-trading-service.com",
            port: 443,
            clientCertificatePath: Bundle.main.path(forResource: "client", ofType: "crt"),
            clientKeyPath: Bundle.main.path(forResource: "client", ofType: "key"),
            enableTLS: true
        )
        self.client = SimpleJaxClient(configuration: config)
    }
    
    func initialize() async throws {
        try await client.initialize()
    }
    
    func getMarketData(for ticker: String) async throws -> MarketData {
        let price = try await client.getCurrentPrice(for: ticker)
        let dailyBars = try await client.getDailyBars(
            for: ticker,
            from: "2024-01-01",
            to: "2024-01-31"
        )
        
        return MarketData(
            currentPrice: price,
            historicalBars: dailyBars
        )
    }
    
    func getOptionsRisk(for underlying: String) async throws -> OptionsRisk {
        let dexData = try await client.getDexByStrikes(
            for: underlying,
            numStrikes: 7
        )
        let gexData = try await client.getGexByStrikes(
            for: underlying,
            numStrikes: 7
        )
        
        return OptionsRisk(
            spotPrice: dexData.spotPrice,
            deltaExposure: dexData,
            gammaExposure: gexData
        )
    }
}
```

### Error Handling Example

```swift
class RobustTradingService {
    private let client: JaxClient
    
    func getLastTradeWithRetry(ticker: String, maxRetries: Int = 3) async throws -> LastTradeResponse {
        var lastError: Error?
        
        for attempt in 1...maxRetries {
            do {
                return try await client.getLastTrade(
                    params: GetLastTradeParams(ticker: ticker)
                )
            } catch let error as JaxClientError {
                lastError = error
                
                switch error {
                case .requestTimeout, .networkError:
                    if attempt < maxRetries {
                        // Exponential backoff
                        try await Task.sleep(nanoseconds: UInt64(pow(2.0, Double(attempt)) * 1_000_000_000))
                        continue
                    }
                case .authenticationFailed, .certificateLoadFailed:
                    // Don't retry authentication errors
                    throw error
                default:
                    // Retry other errors
                    if attempt < maxRetries {
                        try await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
                        continue
                    }
                }
            }
        }
        
        throw lastError ?? JaxClientError.networkError(NSError(domain: "RetryFailed", code: -1))
    }
}
```

## Testing

Run the unit tests:

```bash
swift test
```

Run specific test:

```bash
swift test --filter JaxSwiftClientTests.testGetLastTradeParams
```

## Performance Considerations

- **Connection Pooling**: The client uses gRPC connection pooling for optimal performance
- **Async/Await**: All operations are asynchronous and won't block the main thread
- **Memory Management**: Proper cleanup of resources in the client's deinit
- **Timeout Handling**: Configurable timeouts prevent hanging requests

## Security

- **mTLS Authentication**: Full mutual TLS support with client certificates
- **Certificate Validation**: Proper certificate chain validation
- **Secure Defaults**: TLS enabled by default
- **No Hardcoded Secrets**: All credentials loaded from secure sources

## Troubleshooting

### Common Issues

1. **Connection Failed**
   - Check network connectivity
   - Verify server host and port
   - Ensure firewall allows the connection

2. **Certificate Load Failed**
   - Verify certificate file paths are correct
   - Check file permissions
   - Ensure certificates are in PEM format

3. **Authentication Failed**
   - Verify client certificate matches server expectations
   - Check certificate validity and expiration
   - Ensure private key matches the certificate

4. **Request Timeout**
   - Increase timeout value in configuration
   - Check server performance
   - Verify network latency

### Debug Logging

Enable debug logging to troubleshoot issues:

```swift
import Logging

var logger = Logger(label: "jax-client")
logger.logLevel = .debug
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions:
- Create an issue on GitHub
- Check the documentation
- Review the examples in the `Examples/` directory

## Changelog

### Version 1.0.0
- Initial release
- Full gRPC client implementation
- mTLS support
- Market data and options analytics
- Comprehensive error handling
- Unit tests and documentation