import XCTest
@testable import JaxSwiftClient

final class JaxSwiftClientTests: XCTestCase {
    
    // MARK: - Configuration Tests
    
    func testJaxClientConfigurationDefaultValues() {
        let config = JaxClientConfiguration()
        
        XCTAssertEqual(config.host, "localhost")
        XCTAssertEqual(config.port, 50051)
        XCTAssertNil(config.clientCertificatePath)
        XCTAssertNil(config.clientKeyPath)
        XCTAssertNil(config.caCertificatePath)
        XCTAssertEqual(config.timeout, 30.0)
        XCTAssertTrue(config.enableTLS)
    }
    
    func testJaxClientConfigurationCustomValues() {
        let config = JaxClientConfiguration(
            host: "example.com",
            port: 443,
            clientCertificatePath: "/path/to/cert.pem",
            clientKeyPath: "/path/to/key.pem",
            caCertificatePath: "/path/to/ca.pem",
            timeout: 60.0,
            enableTLS: false
        )
        
        XCTAssertEqual(config.host, "example.com")
        XCTAssertEqual(config.port, 443)
        XCTAssertEqual(config.clientCertificatePath, "/path/to/cert.pem")
        XCTAssertEqual(config.clientKeyPath, "/path/to/key.pem")
        XCTAssertEqual(config.caCertificatePath, "/path/to/ca.pem")
        XCTAssertEqual(config.timeout, 60.0)
        XCTAssertFalse(config.enableTLS)
    }
    
    // MARK: - Parameter Tests
    
    func testGetLastTradeParams() {
        let params = GetLastTradeParams(ticker: "AAPL")
        XCTAssertEqual(params.ticker, "AAPL")
    }
    
    func testGetAggregatesParams() {
        let params = GetAggregatesParams(
            ticker: "SPY",
            multiplier: 1,
            timespan: "day",
            from: "2024-01-01",
            to: "2024-01-31",
            adjusted: true
        )
        
        XCTAssertEqual(params.ticker, "SPY")
        XCTAssertEqual(params.multiplier, 1)
        XCTAssertEqual(params.timespan, "day")
        XCTAssertEqual(params.from, "2024-01-01")
        XCTAssertEqual(params.to, "2024-01-31")
        XCTAssertTrue(params.adjusted)
    }
    
    func testGetAggregatesParamsDefaultAdjusted() {
        let params = GetAggregatesParams(
            ticker: "QQQ",
            multiplier: 1,
            timespan: "hour",
            from: "2024-01-01",
            to: "2024-01-02"
        )
        
        XCTAssertTrue(params.adjusted) // Should default to true
    }
    
    func testGetDexParams() {
        let params = GetDexParams(
            underlyingAsset: "SPY",
            startStrikePrice: 400.0,
            endStrikePrice: 500.0
        )
        
        XCTAssertEqual(params.underlyingAsset, "SPY")
        XCTAssertEqual(params.startStrikePrice, 400.0)
        XCTAssertEqual(params.endStrikePrice, 500.0)
    }
    
    func testGetDexParamsOptionalStrikes() {
        let params = GetDexParams(underlyingAsset: "QQQ")
        
        XCTAssertEqual(params.underlyingAsset, "QQQ")
        XCTAssertNil(params.startStrikePrice)
        XCTAssertNil(params.endStrikePrice)
    }
    
    func testGetDexByStrikesParams() {
        let params = GetDexByStrikesParams(
            underlyingAsset: "SPY",
            numStrikes: 5
        )
        
        XCTAssertEqual(params.underlyingAsset, "SPY")
        XCTAssertEqual(params.numStrikes, 5)
    }
    
    // MARK: - Response Model Tests
    
    func testLastTradeResponse() {
        let response = LastTradeResponse(
            price: 150.25,
            size: 100.0,
            timestamp: 1640995200000,
            exchange: "NASDAQ"
        )
        
        XCTAssertEqual(response.price, 150.25)
        XCTAssertEqual(response.size, 100.0)
        XCTAssertEqual(response.timestamp, 1640995200000)
        XCTAssertEqual(response.exchange, "NASDAQ")
    }
    
    func testAggregateBar() {
        let bar = AggregateBar(
            open: 150.0,
            high: 155.0,
            low: 149.0,
            close: 154.0,
            volume: 1000000.0,
            vwap: 152.0,
            timestamp: 1640995200000,
            transactions: 5000
        )
        
        XCTAssertEqual(bar.open, 150.0)
        XCTAssertEqual(bar.high, 155.0)
        XCTAssertEqual(bar.low, 149.0)
        XCTAssertEqual(bar.close, 154.0)
        XCTAssertEqual(bar.volume, 1000000.0)
        XCTAssertEqual(bar.vwap, 152.0)
        XCTAssertEqual(bar.timestamp, 1640995200000)
        XCTAssertEqual(bar.transactions, 5000)
    }
    
    func testAggregatesResponse() {
        let bar1 = AggregateBar(
            open: 150.0, high: 155.0, low: 149.0, close: 154.0,
            volume: 1000000.0, vwap: 152.0, timestamp: 1640995200000, transactions: 5000
        )
        let bar2 = AggregateBar(
            open: 154.0, high: 158.0, low: 153.0, close: 157.0,
            volume: 1200000.0, vwap: 155.0, timestamp: 1641081600000, transactions: 6000
        )
        
        let response = AggregatesResponse(bars: [bar1, bar2])
        
        XCTAssertEqual(response.bars.count, 2)
        XCTAssertEqual(response.bars[0].close, 154.0)
        XCTAssertEqual(response.bars[1].close, 157.0)
    }
    
    func testDexValue() {
        let dexValue = DexValue(value: 0.5)
        XCTAssertEqual(dexValue.value, 0.5)
    }
    
    func testOptionTypeMap() {
        let callValue = DexValue(value: 0.6)
        let putValue = DexValue(value: -0.4)
        let optionTypeMap = OptionTypeMap(optionTypes: ["call": callValue, "put": putValue])
        
        XCTAssertEqual(optionTypeMap.optionTypes.count, 2)
        XCTAssertEqual(optionTypeMap.optionTypes["call"]?.value, 0.6)
        XCTAssertEqual(optionTypeMap.optionTypes["put"]?.value, -0.4)
    }
    
    func testExpirationDateMap() {
        let callValue = DexValue(value: 0.6)
        let putValue = DexValue(value: -0.4)
        let optionTypeMap = OptionTypeMap(optionTypes: ["call": callValue, "put": putValue])
        
        let expirationDateMap = ExpirationDateMap(expirationDates: ["2024-01-19": optionTypeMap])
        
        XCTAssertEqual(expirationDateMap.expirationDates.count, 1)
        XCTAssertNotNil(expirationDateMap.expirationDates["2024-01-19"])
    }
    
    func testDexResponse() {
        let callValue = DexValue(value: 0.6)
        let putValue = DexValue(value: -0.4)
        let optionTypeMap = OptionTypeMap(optionTypes: ["call": callValue, "put": putValue])
        let expirationDateMap = ExpirationDateMap(expirationDates: ["2024-01-19": optionTypeMap])
        
        let response = DexResponse(
            spotPrice: 450.0,
            strikePrices: ["450": expirationDateMap]
        )
        
        XCTAssertEqual(response.spotPrice, 450.0)
        XCTAssertEqual(response.strikePrices.count, 1)
        XCTAssertNotNil(response.strikePrices["450"])
    }
    
    // MARK: - Error Handling Tests
    
    func testJaxClientErrorDescriptions() {
        let invalidURLError = JaxClientError.invalidURL("invalid://url")
        XCTAssertEqual(invalidURLError.localizedDescription, "Invalid URL: invalid://url")
        
        let connectionError = JaxClientError.connectionFailed(NSError(domain: "test", code: 1, userInfo: [NSLocalizedDescriptionKey: "Connection failed"]))
        XCTAssertTrue(connectionError.localizedDescription.contains("Connection failed"))
        
        let certError = JaxClientError.certificateLoadFailed("/path/to/cert.pem")
        XCTAssertEqual(certError.localizedDescription, "Failed to load certificate from path: /path/to/cert.pem")
        
        let timeoutError = JaxClientError.requestTimeout
        XCTAssertEqual(timeoutError.localizedDescription, "Request timed out")
        
        let serverError = JaxClientError.serverError("Internal server error")
        XCTAssertEqual(serverError.localizedDescription, "Server error: Internal server error")
    }
    
    func testJaxClientErrorFailureReasons() {
        let invalidURLError = JaxClientError.invalidURL("invalid://url")
        XCTAssertEqual(invalidURLError.failureReason, "The provided URL is malformed or invalid")
        
        let connectionError = JaxClientError.connectionFailed(NSError(domain: "test", code: 1))
        XCTAssertEqual(connectionError.failureReason, "Unable to establish connection to the server")
        
        let certError = JaxClientError.certificateLoadFailed("/path/to/cert.pem")
        XCTAssertEqual(certError.failureReason, "Unable to load client certificate from the specified path")
        
        let timeoutError = JaxClientError.requestTimeout
        XCTAssertEqual(timeoutError.failureReason, "The request exceeded the timeout duration")
    }
    
    func testJaxClientErrorRecoverySuggestions() {
        let invalidURLError = JaxClientError.invalidURL("invalid://url")
        XCTAssertEqual(invalidURLError.recoverySuggestion, "Please check the URL format and ensure it's valid")
        
        let connectionError = JaxClientError.connectionFailed(NSError(domain: "test", code: 1))
        XCTAssertEqual(connectionError.recoverySuggestion, "Check your network connection and server availability")
        
        let certError = JaxClientError.certificateLoadFailed("/path/to/cert.pem")
        XCTAssertEqual(certError.recoverySuggestion, "Ensure the certificate file exists and is accessible")
        
        let timeoutError = JaxClientError.requestTimeout
        XCTAssertEqual(timeoutError.recoverySuggestion, "Try increasing the timeout value or check server performance")
    }
    
    // MARK: - Simple Client Tests
    
    func testSimpleJaxClientInitialization() {
        let configuration = JaxClientConfiguration(host: "test.com", port: 8080)
        let simpleClient = SimpleJaxClient(configuration: configuration)
        
        // Test that the simple client can be created
        XCTAssertNotNil(simpleClient)
        
        // Test that we can access the advanced client
        let advancedClient = simpleClient.advanced
        XCTAssertNotNil(advancedClient)
    }
    
    // MARK: - Integration Tests (These would require a running server)
    
    func testClientInitializationWithoutServer() async {
        let configuration = JaxClientConfiguration(
            host: "localhost",
            port: 9999, // Non-existent port
            enableTLS: false
        )
        
        let client = JaxClient(configuration: configuration)
        
        do {
            try await client.initialize()
            XCTFail("Expected initialization to fail")
        } catch {
            // Expected to fail since no server is running
            XCTAssertTrue(error is JaxClientError || error is NSError)
        }
    }
}

