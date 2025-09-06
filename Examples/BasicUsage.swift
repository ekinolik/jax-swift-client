import Foundation
import JaxSwiftClient

/// Basic usage example for the JAX Swift Client
@main
struct BasicUsageExample {
    static func main() async {
        do {
            // Create a client with basic configuration
            let client = try JaxClient(options: JaxClientOptions(host: "localhost:50051"))
            
            print("🚀 JAX Swift Client Example")
            print("==========================")
            
            // Example 1: Get delta exposure data
            print("\n📊 Getting DEX data for AAPL...")
            let dexParams = GetDexParams(
                underlyingAsset: "AAPL",
                startStrikePrice: 150.0,
                endStrikePrice: 200.0
            )
            let dexResponse = try await client.getDex(params: dexParams)
            print("DEX Response: \(dexResponse)")
            
            // Example 2: Get DEX data by number of strikes
            print("\n📊 Getting DEX data by strikes for AAPL...")
            let dexByStrikesParams = GetDexByStrikesParams(
                underlyingAsset: "AAPL",
                numStrikes: 5
            )
            let dexByStrikesResponse = try await client.getDexByStrikes(params: dexByStrikesParams)
            print("DEX By Strikes Response: \(dexByStrikesResponse)")
            
            // Example 3: Get gamma exposure data
            print("\n📊 Getting GEX data for AAPL...")
            let gexParams = GetGexParams(
                underlyingAsset: "AAPL",
                startStrikePrice: 150.0,
                endStrikePrice: 200.0
            )
            let gexResponse = try await client.getGex(params: gexParams)
            print("GEX Response: \(gexResponse)")
            
            // Example 4: Get last trade data
            print("\n📈 Getting last trade data for AAPL...")
            let lastTradeParams = GetLastTradeParams(ticker: "AAPL")
            let lastTradeResponse = try await client.getLastTrade(params: lastTradeParams)
            print("Last Trade Response: \(lastTradeResponse)")
            
            // Example 5: Get aggregate data
            print("\n📈 Getting aggregate data for AAPL...")
            let aggregatesParams = GetAggregatesParams(
                ticker: "AAPL",
                multiplier: 1,
                timespan: "day",
                from: "2024-01-01",
                to: "2024-01-31",
                adjusted: true
            )
            let aggregatesResponse = try await client.getAggregates(params: aggregatesParams)
            print("Aggregates Response: \(aggregatesResponse)")
            
            print("\n✅ All examples completed successfully!")
            
        } catch let error as JaxClientError {
            print("❌ JAX Client Error: \(error.localizedDescription)")
            if let failureReason = error.failureReason {
                print("   Reason: \(failureReason)")
            }
            if let recoverySuggestion = error.recoverySuggestion {
                print("   Suggestion: \(recoverySuggestion)")
            }
        } catch {
            print("❌ Unexpected error: \(error)")
        }
    }
}
