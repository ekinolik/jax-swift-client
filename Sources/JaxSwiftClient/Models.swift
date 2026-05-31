import Foundation

// MARK: - Request Parameters

/// Parameters for getting the last trade
public struct GetLastTradeParams {
    public let ticker: String
    
    public init(ticker: String) {
        self.ticker = ticker
    }
}

/// Parameters for getting aggregates
public struct GetAggregatesParams {
    public let ticker: String
    public let multiplier: Int
    public let timespan: String
    public let from: String
    public let to: String
    public let adjusted: Bool
    
    public init(
        ticker: String,
        multiplier: Int,
        timespan: String,
        from: String,
        to: String,
        adjusted: Bool = true
    ) {
        self.ticker = ticker
        self.multiplier = multiplier
        self.timespan = timespan
        self.from = from
        self.to = to
        self.adjusted = adjusted
    }
}

/// Parameters for getting DEX (Delta Exposure)
public struct GetDexParams {
    public let underlyingAsset: String
    public let startStrikePrice: Double?
    public let endStrikePrice: Double?
    
    public init(
        underlyingAsset: String,
        startStrikePrice: Double? = nil,
        endStrikePrice: Double? = nil
    ) {
        self.underlyingAsset = underlyingAsset
        self.startStrikePrice = startStrikePrice
        self.endStrikePrice = endStrikePrice
    }
}

/// Parameters for getting GEX (Gamma Exposure)
public struct GetGexParams {
    public let underlyingAsset: String
    public let startStrikePrice: Double?
    public let endStrikePrice: Double?
    
    public init(
        underlyingAsset: String,
        startStrikePrice: Double? = nil,
        endStrikePrice: Double? = nil
    ) {
        self.underlyingAsset = underlyingAsset
        self.startStrikePrice = startStrikePrice
        self.endStrikePrice = endStrikePrice
    }
}

/// Parameters for getting DEX by strikes
public struct GetDexByStrikesParams {
    public let underlyingAsset: String
    public let numStrikes: Int
    
    public init(underlyingAsset: String, numStrikes: Int) {
        self.underlyingAsset = underlyingAsset
        self.numStrikes = numStrikes
    }
}

/// Parameters for getting GEX by strikes
public struct GetGexByStrikesParams {
    public let underlyingAsset: String
    public let numStrikes: Int
    
    public init(underlyingAsset: String, numStrikes: Int) {
        self.underlyingAsset = underlyingAsset
        self.numStrikes = numStrikes
    }
}

// MARK: - Response Models

/// Response for last trade data
public struct LastTradeResponse {
    public let price: Double
    public let size: Double
    public let timestamp: Int64
    public let exchange: String
    
    public init(price: Double, size: Double, timestamp: Int64, exchange: String) {
        self.price = price
        self.size = size
        self.timestamp = timestamp
        self.exchange = exchange
    }
}

/// Individual aggregate bar data
public struct AggregateBar {
    public let open: Double
    public let high: Double
    public let low: Double
    public let close: Double
    public let volume: Double
    public let vwap: Double
    public let timestamp: Int64
    public let transactions: Int64
    
    public init(
        open: Double,
        high: Double,
        low: Double,
        close: Double,
        volume: Double,
        vwap: Double,
        timestamp: Int64,
        transactions: Int64
    ) {
        self.open = open
        self.high = high
        self.low = low
        self.close = close
        self.volume = volume
        self.vwap = vwap
        self.timestamp = timestamp
        self.transactions = transactions
    }
}

/// Response for aggregates data
public struct AggregatesResponse {
    public let bars: [AggregateBar]
    
    public init(bars: [AggregateBar]) {
        self.bars = bars
    }
}

/// DEX value for a specific option
public struct DexValue {
    public let value: Double
    
    public init(value: Double) {
        self.value = value
    }
}

/// Map of option types to DEX values
public struct OptionTypeMap {
    public let optionTypes: [String: DexValue]
    
    public init(optionTypes: [String: DexValue]) {
        self.optionTypes = optionTypes
    }
}

/// Map of expiration dates to option type maps
public struct ExpirationDateMap {
    public let expirationDates: [String: OptionTypeMap]
    
    public init(expirationDates: [String: OptionTypeMap]) {
        self.expirationDates = expirationDates
    }
}

/// Response for DEX data
public struct DexResponse {
    public let spotPrice: Double
    public let strikePrices: [String: ExpirationDateMap]
    
    public init(spotPrice: Double, strikePrices: [String: ExpirationDateMap]) {
        self.spotPrice = spotPrice
        self.strikePrices = strikePrices
    }
}

/// Response for GEX data
public struct GexResponse {
    public let spotPrice: Double
    public let strikePrices: [String: ExpirationDateMap]
    
    public init(spotPrice: Double, strikePrices: [String: ExpirationDateMap]) {
        self.spotPrice = spotPrice
        self.strikePrices = strikePrices
    }
}

