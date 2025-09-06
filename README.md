# JAX Swift Client

A Swift client library for the JAX (Options Delta and Gamma Exposure) service. This client provides a simple interface to interact with the JAX gRPC service from Swift applications.

## Features

- **Option Service Support**: Get delta exposure (DEX) and gamma exposure (GEX) calculations
- **Market Service Support**: Get last trade data and aggregate market data
- **TLS/mTLS Support**: Secure connections with optional mutual TLS authentication
- **Async/Await**: Modern Swift concurrency support
- **Error Handling**: Comprehensive error handling with detailed error messages
- **Type Safety**: Strongly typed parameters and responses

## Installation

### Swift Package Manager

Add the following to your `Package.swift` file:

```swift
dependencies: [
    .package(url: "https://github.com/ekinolik/jax-swift-client.git", from: "1.0.0")
]
```

Or add it through Xcode:
1. File → Add Package Dependencies
2. Enter the repository URL: `https://github.com/ekinolik/jax-swift-client.git`
3. Select the version and add to your target

## Requirements

- Swift 5.9+
- macOS 10.15+ / iOS 13+ / watchOS 6+ / tvOS 13+
- A running JAX gRPC service

## Usage

### Basic Usage

```swift
import JaxSwiftClient

// Create a client
let client = try JaxClient(options: JaxClientOptions(host: "localhost:50051"))

// Get delta exposure data
let dexParams = GetDexParams(
    underlyingAsset: "AAPL",
    startStrikePrice: 150.0,
    endStrikePrice: 200.0
)
let dexResponse = try await client.getDex(params: dexParams)
print("DEX Response: \(dexResponse)")

// Get last trade data
let lastTradeParams = GetLastTradeParams(ticker: "AAPL")
let lastTradeResponse = try await client.getLastTrade(params: lastTradeParams)
print("Last Trade: \(lastTradeResponse)")
```

### Using mTLS Authentication

```swift
let certPaths = CertPaths(
    ca: "/path/to/ca.crt",
    cert: "/path/to/client.crt",
    key: "/path/to/client.key"
)

let options = JaxClientOptions(
    host: "your-server:50051",
    useTLS: true,
    certPaths: certPaths
)

let client = try JaxClient(options: options)
```

### Available Methods

#### Option Service

- `getDex(params:)` - Get delta exposure calculations for a range of strikes
- `getDexByStrikes(params:)` - Get delta exposure for a specific number of strikes around spot
- `getGex(params:)` - Get gamma exposure calculations for a range of strikes  
- `getGexByStrikes(params:)` - Get gamma exposure for a specific number of strikes around spot

#### Market Service

- `getLastTrade(params:)` - Get the last trade data for a ticker
- `getAggregates(params:)` - Get aggregate market data for a ticker

### Parameter Types

```swift
// DEX/GEX parameters
struct GetDexParams {
    let underlyingAsset: String
    let startStrikePrice: Double?
    let endStrikePrice: Double?
}

struct GetDexByStrikesParams {
    let underlyingAsset: String
    let numStrikes: Int32
}

// Market data parameters
struct GetLastTradeParams {
    let ticker: String
}

struct GetAggregatesParams {
    let ticker: String
    let multiplier: Int32
    let timespan: String
    let from: String
    let to: String
    let adjusted: Bool
}
```

## Error Handling

The client provides comprehensive error handling through the `JaxClientError` enum:

```swift
do {
    let response = try await client.getDex(params: dexParams)
    // Handle successful response
} catch let error as JaxClientError {
    switch error {
    case .grpcError(let underlyingError):
        print("gRPC error: \(underlyingError)")
    case .networkError(let message):
        print("Network error: \(message)")
    case .authenticationError(let message):
        print("Authentication error: \(message)")
    // ... other error cases
    }
} catch {
    print("Unexpected error: \(error)")
}
```

## Development Status

⚠️ **Note**: This is currently a placeholder implementation. The full gRPC integration is being developed and will be available in future releases.

### Current Status
- ✅ Basic client structure and API design
- ✅ Parameter types and error handling
- ✅ Unit tests
- ✅ Documentation
- 🚧 gRPC integration (in progress)
- 🚧 Protocol Buffer code generation (in progress)

### Roadmap
- Complete gRPC integration with proper Protocol Buffer support
- Add comprehensive integration tests
- Add caching support
- Add retry logic and connection pooling
- Add more detailed response type definitions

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

For questions, issues, or contributions, please visit the [GitHub repository](https://github.com/ekinolik/jax-swift-client).
