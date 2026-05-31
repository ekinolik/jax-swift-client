import Foundation
import GRPC
import SwiftProtobuf
import NIO
import NIOSSL
import Logging

/// Configuration for the JaxSwiftClient
public struct JaxClientConfiguration {
    public let host: String
    public let port: Int
    public let clientCertificatePath: String?
    public let clientKeyPath: String?
    public let caCertificatePath: String?
    public let timeout: TimeInterval
    public let enableTLS: Bool
    
    public init(
        host: String = "localhost",
        port: Int = 50051,
        clientCertificatePath: String? = nil,
        clientKeyPath: String? = nil,
        caCertificatePath: String? = nil,
        timeout: TimeInterval = 30.0,
        enableTLS: Bool = true
    ) {
        self.host = host
        self.port = port
        self.clientCertificatePath = clientCertificatePath
        self.clientKeyPath = clientKeyPath
        self.caCertificatePath = caCertificatePath
        self.timeout = timeout
        self.enableTLS = enableTLS
    }
}

/// Main client for interacting with the JAX gRPC service
public class JaxClient {
    private let configuration: JaxClientConfiguration
    private let eventLoopGroup: EventLoopGroup
    private let logger: Logger
    private var channel: GRPCChannel?
    private var marketService: Jax_V1_MarketServiceNIOClient?
    private var optionService: Jax_V1_OptionServiceNIOClient?
    
    public init(configuration: JaxClientConfiguration) {
        self.configuration = configuration
        self.eventLoopGroup = MultiThreadedEventLoopGroup(numberOfThreads: 1)
        
        var logger = Logger(label: "jax-swift-client")
        logger.logLevel = .info
        self.logger = logger
    }
    
    deinit {
        try? eventLoopGroup.syncShutdownGracefully()
    }
    
    /// Initialize the client and establish connections
    public func initialize() async throws {
        logger.info("Initializing JaxClient with host: \(configuration.host):\(configuration.port)")
        
        let channel = try await createChannel()
        self.channel = channel
        
        self.marketService = Jax_V1_MarketServiceNIOClient(channel: channel)
        self.optionService = Jax_V1_OptionServiceNIOClient(channel: channel)
        
        logger.info("JaxClient initialized successfully")
    }
    
    private func createChannel() async throws -> GRPCChannel {
        let target = HostPort(host: configuration.host, port: configuration.port)
        
        if configuration.enableTLS {
            return try await createSecureChannel(target: target)
        } else {
            return try await createInsecureChannel(target: target)
        }
    }
    
    private func createSecureChannel(target: HostPort) async throws -> GRPCChannel {
        logger.info("Creating secure channel with mTLS")
        
        var tlsConfiguration = TLSConfiguration.makeClientDefault()
        
        // Load client certificate and key if provided
        if let certPath = configuration.clientCertificatePath,
           let keyPath = configuration.clientKeyPath {
            logger.info("Loading client certificate from: \(certPath)")
            logger.info("Loading client key from: \(keyPath)")
            
            do {
                let certificate = try NIOSSLCertificate.fromPEMFile(certPath)
                let privateKey = try NIOSSLPrivateKey.fromPEMFile(keyPath)
                
                tlsConfiguration.certificateChain = certificate
                tlsConfiguration.privateKey = privateKey
                
                logger.info("Client certificate and key loaded successfully")
            } catch {
                logger.error("Failed to load client certificate: \(error)")
                throw JaxClientError.certificateLoadFailed("Failed to load certificate: \(error.localizedDescription)")
            }
        }
        
        // Load CA certificate if provided
        if let caPath = configuration.caCertificatePath {
            logger.info("Loading CA certificate from: \(caPath)")
            
            do {
                let caCertificate = try NIOSSLCertificate.fromPEMFile(caPath)
                tlsConfiguration.trustRoots = .certificates([caCertificate])
                
                logger.info("CA certificate loaded successfully")
            } catch {
                logger.error("Failed to load CA certificate: \(error)")
                throw JaxClientError.certificateLoadFailed("Failed to load CA certificate: \(error.localizedDescription)")
            }
        }
        
        let sslContext = try NIOSSLContext(configuration: tlsConfiguration)
        
        return try await GRPCChannelPool.with(
            target: .hostAndPort(target.host, target.port),
            transportSecurity: .tls(sslContext),
            eventLoopGroup: eventLoopGroup
        )
    }
    
    private func createInsecureChannel(target: HostPort) async throws -> GRPCChannel {
        logger.info("Creating insecure channel")
        
        return try await GRPCChannelPool.with(
            target: .hostAndPort(target.host, target.port),
            transportSecurity: .plaintext,
            eventLoopGroup: eventLoopGroup
        )
    }
    
    // MARK: - Market Service Methods
    
    /// Get the last trade for a given ticker
    /// - Parameter params: Parameters containing the ticker symbol
    /// - Returns: Last trade response with price, size, timestamp, and exchange
    public func getLastTrade(params: GetLastTradeParams) async throws -> LastTradeResponse {
        guard let marketService = marketService else {
            throw JaxClientError.configurationError("Market service not initialized. Call initialize() first.")
        }
        
        logger.info("Getting last trade for ticker: \(params.ticker)")
        
        let request = Jax_V1_GetLastTradeRequest.with {
            $0.ticker = params.ticker
        }
        
        do {
            let response = try await marketService.getLastTrade(request).response
            
            return LastTradeResponse(
                price: response.price,
                size: response.size,
                timestamp: response.timestamp,
                exchange: response.exchange
            )
        } catch {
            logger.error("Failed to get last trade: \(error)")
            throw JaxClientError.networkError(error)
        }
    }
    
    /// Get aggregates (OHLCV bars) for a given ticker
    /// - Parameter params: Parameters containing ticker, multiplier, timespan, date range, and adjustment settings
    /// - Returns: Aggregates response with array of bars
    public func getAggregates(params: GetAggregatesParams) async throws -> AggregatesResponse {
        guard let marketService = marketService else {
            throw JaxClientError.configurationError("Market service not initialized. Call initialize() first.")
        }
        
        logger.info("Getting aggregates for ticker: \(params.ticker)")
        
        let request = Jax_V1_GetAggregatesRequest.with {
            $0.ticker = params.ticker
            $0.multiplier = Int32(params.multiplier)
            $0.timespan = params.timespan
            $0.from = params.from
            $0.to = params.to
            $0.adjusted = params.adjusted
        }
        
        do {
            let response = try await marketService.getAggregates(request).response
            
            let bars = response.bars.map { bar in
                AggregateBar(
                    open: bar.open,
                    high: bar.high,
                    low: bar.low,
                    close: bar.close,
                    volume: bar.volume,
                    vwap: bar.vwap,
                    timestamp: bar.timestamp,
                    transactions: bar.transactions
                )
            }
            
            return AggregatesResponse(bars: bars)
        } catch {
            logger.error("Failed to get aggregates: \(error)")
            throw JaxClientError.networkError(error)
        }
    }
    
    // MARK: - Option Service Methods
    
    /// Get delta exposure (DEX) for a given underlying asset
    /// - Parameter params: Parameters containing underlying asset and optional strike price range
    /// - Returns: DEX response with spot price and strike price data
    public func getDex(params: GetDexParams) async throws -> DexResponse {
        guard let optionService = optionService else {
            throw JaxClientError.configurationError("Option service not initialized. Call initialize() first.")
        }
        
        logger.info("Getting DEX for underlying: \(params.underlyingAsset)")
        
        let request = Jax_V1_GetDexRequest.with {
            $0.underlyingAsset = params.underlyingAsset
            if let startStrike = params.startStrikePrice {
                $0.startStrikePrice = startStrike
            }
            if let endStrike = params.endStrikePrice {
                $0.endStrikePrice = endStrike
            }
        }
        
        do {
            let response = try await optionService.getDex(request).response
            
            let strikePrices = Dictionary(uniqueKeysWithValues: response.strikePrices.map { (key, value) in
                let expirationDates = Dictionary(uniqueKeysWithValues: value.expirationDates.map { (expKey, expValue) in
                    let optionTypes = Dictionary(uniqueKeysWithValues: expValue.optionTypes.map { (optKey, optValue) in
                        (optKey, DexValue(value: optValue.value))
                    })
                    return (expKey, OptionTypeMap(optionTypes: optionTypes))
                })
                return (key, ExpirationDateMap(expirationDates: expirationDates))
            })
            
            return DexResponse(
                spotPrice: response.spotPrice,
                strikePrices: strikePrices
            )
        } catch {
            logger.error("Failed to get DEX: \(error)")
            throw JaxClientError.networkError(error)
        }
    }
    
    /// Get gamma exposure (GEX) for a given underlying asset
    /// - Parameter params: Parameters containing underlying asset and optional strike price range
    /// - Returns: GEX response with spot price and strike price data
    public func getGex(params: GetGexParams) async throws -> GexResponse {
        guard let optionService = optionService else {
            throw JaxClientError.configurationError("Option service not initialized. Call initialize() first.")
        }
        
        logger.info("Getting GEX for underlying: \(params.underlyingAsset)")
        
        let request = Jax_V1_GetDexRequest.with {
            $0.underlyingAsset = params.underlyingAsset
            if let startStrike = params.startStrikePrice {
                $0.startStrikePrice = startStrike
            }
            if let endStrike = params.endStrikePrice {
                $0.endStrikePrice = endStrike
            }
        }
        
        do {
            let response = try await optionService.getGex(request).response
            
            let strikePrices = Dictionary(uniqueKeysWithValues: response.strikePrices.map { (key, value) in
                let expirationDates = Dictionary(uniqueKeysWithValues: value.expirationDates.map { (expKey, expValue) in
                    let optionTypes = Dictionary(uniqueKeysWithValues: expValue.optionTypes.map { (optKey, optValue) in
                        (optKey, DexValue(value: optValue.value))
                    })
                    return (expKey, OptionTypeMap(optionTypes: optionTypes))
                })
                return (key, ExpirationDateMap(expirationDates: expirationDates))
            })
            
            return GexResponse(
                spotPrice: response.spotPrice,
                strikePrices: strikePrices
            )
        } catch {
            logger.error("Failed to get GEX: \(error)")
            throw JaxClientError.networkError(error)
        }
    }
    
    /// Get DEX by strikes for a given underlying asset
    /// - Parameter params: Parameters containing underlying asset and number of strikes
    /// - Returns: DEX response with spot price and strike price data
    public func getDexByStrikes(params: GetDexByStrikesParams) async throws -> DexResponse {
        guard let optionService = optionService else {
            throw JaxClientError.configurationError("Option service not initialized. Call initialize() first.")
        }
        
        logger.info("Getting DEX by strikes for underlying: \(params.underlyingAsset), strikes: \(params.numStrikes)")
        
        let request = Jax_V1_GetDexByStrikesRequest.with {
            $0.underlyingAsset = params.underlyingAsset
            $0.numStrikes = Int32(params.numStrikes)
        }
        
        do {
            let response = try await optionService.getDexByStrikes(request).response
            
            let strikePrices = Dictionary(uniqueKeysWithValues: response.strikePrices.map { (key, value) in
                let expirationDates = Dictionary(uniqueKeysWithValues: value.expirationDates.map { (expKey, expValue) in
                    let optionTypes = Dictionary(uniqueKeysWithValues: expValue.optionTypes.map { (optKey, optValue) in
                        (optKey, DexValue(value: optValue.value))
                    })
                    return (expKey, OptionTypeMap(optionTypes: optionTypes))
                })
                return (key, ExpirationDateMap(expirationDates: expirationDates))
            })
            
            return DexResponse(
                spotPrice: response.spotPrice,
                strikePrices: strikePrices
            )
        } catch {
            logger.error("Failed to get DEX by strikes: \(error)")
            throw JaxClientError.networkError(error)
        }
    }
    
    /// Get GEX by strikes for a given underlying asset
    /// - Parameter params: Parameters containing underlying asset and number of strikes
    /// - Returns: GEX response with spot price and strike price data
    public func getGexByStrikes(params: GetGexByStrikesParams) async throws -> GexResponse {
        guard let optionService = optionService else {
            throw JaxClientError.configurationError("Option service not initialized. Call initialize() first.")
        }
        
        logger.info("Getting GEX by strikes for underlying: \(params.underlyingAsset), strikes: \(params.numStrikes)")
        
        let request = Jax_V1_GetDexByStrikesRequest.with {
            $0.underlyingAsset = params.underlyingAsset
            $0.numStrikes = Int32(params.numStrikes)
        }
        
        do {
            let response = try await optionService.getGexByStrikes(request).response
            
            let strikePrices = Dictionary(uniqueKeysWithValues: response.strikePrices.map { (key, value) in
                let expirationDates = Dictionary(uniqueKeysWithValues: value.expirationDates.map { (expKey, expValue) in
                    let optionTypes = Dictionary(uniqueKeysWithValues: expValue.optionTypes.map { (optKey, optValue) in
                        (optKey, DexValue(value: optValue.value))
                    })
                    return (expKey, OptionTypeMap(optionTypes: optionTypes))
                })
                return (key, ExpirationDateMap(expirationDates: expirationDates))
            })
            
            return GexResponse(
                spotPrice: response.spotPrice,
                strikePrices: strikePrices
            )
        } catch {
            logger.error("Failed to get GEX by strikes: \(error)")
            throw JaxClientError.networkError(error)
        }
    }
}