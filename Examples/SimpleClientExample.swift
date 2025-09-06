import Foundation
import JaxSwiftClient

/// Simple client usage example
@main
struct SimpleClientExample {
    static func main() async {
        do {
            // Create a simple client
            let client = SimpleJaxClient(baseURL: "http://localhost:50051")
            
            print("🚀 JAX Simple Client Example")
            print("============================")
            
            // Example 1: Get DEX data
            print("\n📊 Getting DEX data for AAPL...")
            let dexResult = try await client.getDex(
                underlyingAsset: "AAPL",
                startStrike: 150.0,
                endStrike: 200.0
            )
            print("DEX Result: \(dexResult)")
            
            // Example 2: Get last trade data
            print("\n📈 Getting last trade data for AAPL...")
            let lastTradeResult = try await client.getLastTrade(ticker: "AAPL")
            print("Last Trade Result: \(lastTradeResult)")
            
            print("\n✅ Simple client examples completed successfully!")
            
        } catch {
            print("❌ Error: \(error)")
        }
    }
}
