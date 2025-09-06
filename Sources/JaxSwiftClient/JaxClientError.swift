import Foundation

/// Errors that can occur when using the JAX client
public enum JaxClientError: Error, LocalizedError {
    /// gRPC communication error
    case grpcError(Error)
    
    /// Invalid configuration error
    case invalidConfiguration(String)
    
    /// Network connectivity error
    case networkError(String)
    
    /// Authentication error
    case authenticationError(String)
    
    /// Invalid response error
    case invalidResponse(String)
    
    /// Timeout error
    case timeout(String)
    
    public var errorDescription: String? {
        switch self {
        case .grpcError(let error):
            return "gRPC error: \(error.localizedDescription)"
        case .invalidConfiguration(let message):
            return "Invalid configuration: \(message)"
        case .networkError(let message):
            return "Network error: \(message)"
        case .authenticationError(let message):
            return "Authentication error: \(message)"
        case .invalidResponse(let message):
            return "Invalid response: \(message)"
        case .timeout(let message):
            return "Timeout: \(message)"
        }
    }
    
    public var failureReason: String? {
        switch self {
        case .grpcError(let error):
            return "gRPC error: \(error.localizedDescription)"
        case .invalidConfiguration:
            return "The client configuration is invalid or incomplete"
        case .networkError:
            return "Network connectivity issue"
        case .authenticationError:
            return "Authentication or authorization failed"
        case .invalidResponse:
            return "The server returned an invalid response"
        case .timeout:
            return "The request timed out"
        }
    }
    
    public var recoverySuggestion: String? {
        switch self {
        case .grpcError:
            return "Check your network connection and server status. Verify the server address and port."
        case .invalidConfiguration:
            return "Review your client configuration parameters and ensure all required fields are provided."
        case .networkError:
            return "Check your network connection and ensure the server is reachable."
        case .authenticationError:
            return "Verify your credentials and certificate configuration if using mTLS."
        case .invalidResponse:
            return "The server may be experiencing issues. Try again later or contact support."
        case .timeout:
            return "The request took too long to complete. Check your network connection and try again."
        }
    }
}
