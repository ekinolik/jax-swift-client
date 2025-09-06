import XCTest
@testable import JaxSwiftClient

final class JaxSwiftClientTests: XCTestCase {
    func testSimpleJaxClientInitialization() throws {
        let client = SimpleJaxClient()
        XCTAssertNotNil(client)
    }
    
    func testSimpleJaxClientWithCustomURL() throws {
        let customURL = "http://example.com:8080"
        let client = SimpleJaxClient(baseURL: customURL)
        XCTAssertNotNil(client)
    }
    
    @MainActor
    func testGetDexPlaceholder() async throws {
        let client = SimpleJaxClient()
        let result = try await client.getDex(underlyingAsset: "AAPL", startStrike: 150.0, endStrike: 200.0)
        
        XCTAssertEqual(result["underlyingAsset"] as? String, "AAPL")
        XCTAssertEqual(result["startStrike"] as? Double, 150.0)
        XCTAssertEqual(result["endStrike"] as? Double, 200.0)
        XCTAssertTrue(result["message"] as? String != nil)
    }
    
    @MainActor
    func testGetLastTradePlaceholder() async throws {
        let client = SimpleJaxClient()
        let result = try await client.getLastTrade(ticker: "AAPL")
        
        XCTAssertEqual(result["ticker"] as? String, "AAPL")
        XCTAssertTrue(result["message"] as? String != nil)
    }
}
