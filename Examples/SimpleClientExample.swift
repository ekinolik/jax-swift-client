import Foundation
import JaxSwiftClient

/// Simple client example showing common trading data operations
@main
struct SimpleClientExample {
    static func main() async {
        print("📱 Simple JaxSwiftClient Example")
        print("===============================")
        
        // Configure the client
        let configuration = JaxClientConfiguration(
            host: "localhost",
            port: 50051,
            enableTLS: false
        )
        
        let client = SimpleJaxClient(configuration: configuration)
        
        do {
            // Initialize the client
            try await client.initialize()
            print("✅ Client connected successfully!")
            
            // Example 1: Get current market prices
            await getCurrentPrices(client: client)
            
            // Example 2: Get historical data
            await getHistoricalData(client: client)
            
            // Example 3: Get options data
            await getOptionsData(client: client)
            
        } catch {
            print("❌ Failed to initialize client: \(error)")
        }
    }
    
    /// Get current prices for popular tickers
    static func getCurrentPrices(client: SimpleJaxClient) async {
        print("\n💰 Current Market Prices")
        print("------------------------")
        
        let tickers = ["AAPL", "GOOGL", "MSFT", "SPY", "QQQ"]
        
        for ticker in tickers {
            do {
                let price = try await client.getCurrentPrice(for: ticker)
                print("📈 \(ticker): $\(String(format: "%.2f", price))")
            } catch {
                print("❌ Failed to get price for \(ticker): \(error)")
            }
        }
    }
    
    /// Get historical data for analysis
    static func getHistoricalData(client: SimpleJaxClient) async {
        print("\n📊 Historical Data Analysis")
        print("---------------------------")
        
        let ticker = "SPY"
        let fromDate = "2024-01-01"
        let toDate = "2024-01-31"
        
        do {
            // Get daily bars
            let dailyBars = try await client.getDailyBars(
                for: ticker,
                from: fromDate,
                to: toDate
            )
            
            print("📈 \(ticker) Daily Data (\(fromDate) to \(toDate)):")
            print("   Total trading days: \(dailyBars.count)")
            
            if let firstBar = dailyBars.first, let lastBar = dailyBars.last {
                let totalReturn = ((lastBar.close - firstBar.open) / firstBar.open) * 100
                print("   First day open: $\(String(format: "%.2f", firstBar.open))")
                print("   Last day close: $\(String(format: "%.2f", lastBar.close))")
                print("   Total return: \(String(format: "%.2f", totalReturn))%")
            }
            
            // Calculate some basic statistics
            let closes = dailyBars.map { $0.close }
            let volumes = dailyBars.map { $0.volume }
            
            if let maxClose = closes.max(), let minClose = closes.min() {
                print("   Highest close: $\(String(format: "%.2f", maxClose))")
                print("   Lowest close: $\(String(format: "%.2f", minClose))")
            }
            
            if let avgVolume = volumes.isEmpty ? nil : volumes.reduce(0, +) / Double(volumes.count) {
                print("   Average volume: \(String(format: "%.0f", avgVolume))")
            }
            
        } catch {
            print("❌ Failed to get historical data: \(error)")
        }
    }
    
    /// Get options data for risk analysis
    static func getOptionsData(client: SimpleJaxClient) async {
        print("\n🎯 Options Risk Analysis")
        print("------------------------")
        
        let underlyingAsset = "SPY"
        let numStrikes = 7 // Get 7 strikes around the spot price
        
        do {
            // Get DEX (Delta Exposure) data
            let dexData = try await client.getDexByStrikes(
                for: underlyingAsset,
                numStrikes: numStrikes
            )
            
            print("📊 \(underlyingAsset) Delta Exposure (DEX):")
            print("   Spot Price: $\(String(format: "%.2f", dexData.spotPrice))")
            print("   Number of strikes analyzed: \(dexData.strikePrices.count)")
            
            // Get GEX (Gamma Exposure) data
            let gexData = try await client.getGexByStrikes(
                for: underlyingAsset,
                numStrikes: numStrikes
            )
            
            print("📊 \(underlyingAsset) Gamma Exposure (GEX):")
            print("   Spot Price: $\(String(format: "%.2f", gexData.spotPrice))")
            print("   Number of strikes analyzed: \(gexData.strikePrices.count)")
            
            // Display strike information
            let sortedStrikes = dexData.strikePrices.keys.sorted { strike1, strike2 in
                guard let price1 = Double(strike1), let price2 = Double(strike2) else { return false }
                return price1 < price2
            }
            
            print("   Strike prices: \(sortedStrikes.joined(separator: ", "))")
            
        } catch {
            print("❌ Failed to get options data: \(error)")
        }
    }
}

