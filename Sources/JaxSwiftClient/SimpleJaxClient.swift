import Foundation

/// A simplified client wrapper that provides convenient methods for common operations
public class SimpleJaxClient {
    private let client: JaxClient
    
    public init(configuration: JaxClientConfiguration) {
        self.client = JaxClient(configuration: configuration)
    }
    
    /// Initialize the client
    public func initialize() async throws {
        try await client.initialize()
    }
    
    // MARK: - Convenience Methods
    
    /// Get the current price for a ticker
    /// - Parameter ticker: The ticker symbol (e.g., "AAPL", "SPY")
    /// - Returns: The current price
    public func getCurrentPrice(for ticker: String) async throws -> Double {
        let response = try await client.getLastTrade(params: GetLastTradeParams(ticker: ticker))
        return response.price
    }
    
    /// Get daily bars for a ticker for a specific date range
    /// - Parameters:
    ///   - ticker: The ticker symbol
    ///   - from: Start date in YYYY-MM-DD format
    ///   - to: End date in YYYY-MM-DD format
    /// - Returns: Array of daily bars
    public func getDailyBars(
        for ticker: String,
        from: String,
        to: String
    ) async throws -> [AggregateBar] {
        let response = try await client.getAggregates(
            params: GetAggregatesParams(
                ticker: ticker,
                multiplier: 1,
                timespan: "day",
                from: from,
                to: to,
                adjusted: true
            )
        )
        return response.bars
    }
    
    /// Get hourly bars for a ticker for a specific date range
    /// - Parameters:
    ///   - ticker: The ticker symbol
    ///   - from: Start date in YYYY-MM-DD format
    ///   - to: End date in YYYY-MM-DD format
    /// - Returns: Array of hourly bars
    public func getHourlyBars(
        for ticker: String,
        from: String,
        to: String
    ) async throws -> [AggregateBar] {
        let response = try await client.getAggregates(
            params: GetAggregatesParams(
                ticker: ticker,
                multiplier: 1,
                timespan: "hour",
                from: from,
                to: to,
                adjusted: true
            )
        )
        return response.bars
    }
    
    /// Get weekly bars for a ticker for a specific date range
    /// - Parameters:
    ///   - ticker: The ticker symbol
    ///   - from: Start date in YYYY-MM-DD format
    ///   - to: End date in YYYY-MM-DD format
    /// - Returns: Array of weekly bars
    public func getWeeklyBars(
        for ticker: String,
        from: String,
        to: String
    ) async throws -> [AggregateBar] {
        let response = try await client.getAggregates(
            params: GetAggregatesParams(
                ticker: ticker,
                multiplier: 1,
                timespan: "week",
                from: from,
                to: to,
                adjusted: true
            )
        )
        return response.bars
    }
    
    /// Get monthly bars for a ticker for a specific date range
    /// - Parameters:
    ///   - ticker: The ticker symbol
    ///   - from: Start date in YYYY-MM-DD format
    ///   - to: End date in YYYY-MM-DD format
    /// - Returns: Array of monthly bars
    public func getMonthlyBars(
        for ticker: String,
        from: String,
        to: String
    ) async throws -> [AggregateBar] {
        let response = try await client.getAggregates(
            params: GetAggregatesParams(
                ticker: ticker,
                multiplier: 1,
                timespan: "month",
                from: from,
                to: to,
                adjusted: true
            )
        )
        return response.bars
    }
    
    /// Get DEX data for an underlying asset with a specific number of strikes around the spot price
    /// - Parameters:
    ///   - underlyingAsset: The underlying asset symbol (e.g., "SPY", "QQQ")
    ///   - numStrikes: Number of strikes to return (must be odd)
    /// - Returns: DEX response with spot price and strike data
    public func getDexByStrikes(
        for underlyingAsset: String,
        numStrikes: Int
    ) async throws -> DexResponse {
        return try await client.getDexByStrikes(
            params: GetDexByStrikesParams(
                underlyingAsset: underlyingAsset,
                numStrikes: numStrikes
            )
        )
    }
    
    /// Get GEX data for an underlying asset with a specific number of strikes around the spot price
    /// - Parameters:
    ///   - underlyingAsset: The underlying asset symbol (e.g., "SPY", "QQQ")
    ///   - numStrikes: Number of strikes to return (must be odd)
    /// - Returns: GEX response with spot price and strike data
    public func getGexByStrikes(
        for underlyingAsset: String,
        numStrikes: Int
    ) async throws -> GexResponse {
        return try await client.getGexByStrikes(
            params: GetGexByStrikesParams(
                underlyingAsset: underlyingAsset,
                numStrikes: numStrikes
            )
        )
    }
    
    // MARK: - Direct Access
    
    /// Access the underlying JaxClient for advanced operations
    public var advanced: JaxClient {
        return client
    }
}

