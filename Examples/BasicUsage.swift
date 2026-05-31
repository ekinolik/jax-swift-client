import Foundation
import JaxSwiftClient

/// Basic usage examples for the JaxSwiftClient
@main
struct BasicUsageExample {
    static func main() async {
        print("🚀 JaxSwiftClient Basic Usage Examples")
        print("=====================================")
        
        // Example 1: Basic client setup without mTLS
        await basicClientExample()
        
        // Example 2: Client with mTLS certificates
        await mTLSClientExample()
        
        // Example 3: Using the simple client wrapper
        await simpleClientExample()
        
        // Example 4: Error handling
        await errorHandlingExample()
    }
    
    /// Example 1: Basic client setup without mTLS
    static func basicClientExample() async {
        print("\n📊 Example 1: Basic Client Setup")
        print("--------------------------------")
        
        let configuration = JaxClientConfiguration(
            host: "localhost",
            port: 50051,
            enableTLS: false
        )
        
        let client = JaxClient(configuration: configuration)
        
        do {
            try await client.initialize()
            print("✅ Client initialized successfully")
            
            // Get last trade for AAPL
            let lastTrade = try await client.getLastTrade(
                params: GetLastTradeParams(ticker: "AAPL")
            )
            print("📈 AAPL Last Trade:")
            print("   Price: $\(lastTrade.price)")
            print("   Size: \(lastTrade.size)")
            print("   Exchange: \(lastTrade.exchange)")
            print("   Timestamp: \(lastTrade.timestamp)")
            
            // Get daily aggregates for SPY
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
            print("📊 SPY Daily Aggregates (January 2024):")
            print("   Number of bars: \(aggregates.bars.count)")
            if let firstBar = aggregates.bars.first {
                print("   First bar - Open: $\(firstBar.open), Close: $\(firstBar.close)")
            }
            
        } catch {
            print("❌ Error: \(error)")
        }
    }
    
    /// Example 2: Client with mTLS certificates
    static func mTLSClientExample() async {
        print("\n🔐 Example 2: mTLS Client Setup")
        print("-------------------------------")
        
        let configuration = JaxClientConfiguration(
            host: "your-server.com",
            port: 443,
            clientCertificatePath: "/path/to/client.crt",
            clientKeyPath: "/path/to/client.key",
            caCertificatePath: "/path/to/ca.crt",
            enableTLS: true
        )
        
        let client = JaxClient(configuration: configuration)
        
        do {
            try await client.initialize()
            print("✅ mTLS Client initialized successfully")
            
            // Get DEX data for SPY
            let dexResponse = try await client.getDex(
                params: GetDexParams(
                    underlyingAsset: "SPY",
                    startStrikePrice: 400.0,
                    endStrikePrice: 500.0
                )
            )
            print("🎯 SPY DEX Data:")
            print("   Spot Price: $\(dexResponse.spotPrice)")
            print("   Number of strikes: \(dexResponse.strikePrices.count)")
            
        } catch {
            print("❌ mTLS Error: \(error)")
        }
    }
    
    /// Example 3: Using the simple client wrapper
    static func simpleClientExample() async {
        print("\n🎯 Example 3: Simple Client Wrapper")
        print("----------------------------------")
        
        let configuration = JaxClientConfiguration(
            host: "localhost",
            port: 50051,
            enableTLS: false
        )
        
        let simpleClient = SimpleJaxClient(configuration: configuration)
        
        do {
            try await simpleClient.initialize()
            print("✅ Simple client initialized successfully")
            
            // Get current price
            let currentPrice = try await simpleClient.getCurrentPrice(for: "AAPL")
            print("💰 AAPL Current Price: $\(currentPrice)")
            
            // Get daily bars
            let dailyBars = try await simpleClient.getDailyBars(
                for: "SPY",
                from: "2024-01-01",
                to: "2024-01-07"
            )
            print("📈 SPY Daily Bars (first week of 2024):")
            for (index, bar) in dailyBars.enumerated() {
                print("   Day \(index + 1): O=$\(bar.open) H=$\(bar.high) L=$\(bar.low) C=$\(bar.close)")
            }
            
            // Get DEX by strikes
            let dexData = try await simpleClient.getDexByStrikes(
                for: "SPY",
                numStrikes: 5
            )
            print("🎯 SPY DEX (5 strikes around spot):")
            print("   Spot Price: $\(dexData.spotPrice)")
            print("   Strikes: \(dexData.strikePrices.keys.sorted())")
            
        } catch {
            print("❌ Simple Client Error: \(error)")
        }
    }
    
    /// Example 4: Error handling
    static func errorHandlingExample() async {
        print("\n⚠️  Example 4: Error Handling")
        print("-----------------------------")
        
        let configuration = JaxClientConfiguration(
            host: "invalid-host",
            port: 9999,
            enableTLS: false
        )
        
        let client = JaxClient(configuration: configuration)
        
        do {
            try await client.initialize()
        } catch let error as JaxClientError {
            print("🔍 Caught JaxClientError:")
            print("   Description: \(error.localizedDescription)")
            print("   Failure Reason: \(error.failureReason ?? "Unknown")")
            print("   Recovery Suggestion: \(error.recoverySuggestion ?? "None")")
            
            switch error {
            case .connectionFailed(let underlyingError):
                print("   Underlying Error: \(underlyingError)")
            case .invalidURL(let url):
                print("   Invalid URL: \(url)")
            case .configurationError(let message):
                print("   Configuration Issue: \(message)")
            default:
                print("   Other error type")
            }
        } catch {
            print("❌ Unexpected error: \(error)")
        }
    }
}

