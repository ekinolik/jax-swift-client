import Foundation

/// Errors that can occur when using the JaxSwiftClient
public enum JaxClientError: Error, LocalizedError {
    case invalidURL(String)
    case connectionFailed(Error)
    case authenticationFailed(Error)
    case certificateLoadFailed(String)
    case invalidCertificate(String)
    case requestTimeout
    case serverError(String)
    case invalidResponse
    case networkError(Error)
    case configurationError(String)
    case unsupportedOperation(String)
    
    public var errorDescription: String? {
        switch self {
        case .invalidURL(let url):
            return "Invalid URL: \(url)"
        case .connectionFailed(let error):
            return "Connection failed: \(error.localizedDescription)"
        case .authenticationFailed(let error):
            return "Authentication failed: \(error.localizedDescription)"
        case .certificateLoadFailed(let path):
            return "Failed to load certificate from path: \(path)"
        case .invalidCertificate(let reason):
            return "Invalid certificate: \(reason)"
        case .requestTimeout:
            return "Request timed out"
        case .serverError(let message):
            return "Server error: \(message)"
        case .invalidResponse:
            return "Invalid response from server"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .configurationError(let message):
            return "Configuration error: \(message)"
        case .unsupportedOperation(let operation):
            return "Unsupported operation: \(operation)"
        }
    }
    
    public var failureReason: String? {
        switch self {
        case .invalidURL:
            return "The provided URL is malformed or invalid"
        case .connectionFailed:
            return "Unable to establish connection to the server"
        case .authenticationFailed:
            return "Client certificate authentication failed"
        case .certificateLoadFailed:
            return "Unable to load client certificate from the specified path"
        case .invalidCertificate:
            return "The provided certificate is invalid or corrupted"
        case .requestTimeout:
            return "The request exceeded the timeout duration"
        case .serverError:
            return "The server returned an error response"
        case .invalidResponse:
            return "The server response could not be parsed"
        case .networkError:
            return "A network-level error occurred"
        case .configurationError:
            return "The client configuration is invalid"
        case .unsupportedOperation:
            return "The requested operation is not supported"
        }
    }
    
    public var recoverySuggestion: String? {
        switch self {
        case .invalidURL:
            return "Please check the URL format and ensure it's valid"
        case .connectionFailed:
            return "Check your network connection and server availability"
        case .authenticationFailed:
            return "Verify your client certificate and server configuration"
        case .certificateLoadFailed:
            return "Ensure the certificate file exists and is accessible"
        case .invalidCertificate:
            return "Verify the certificate format and validity"
        case .requestTimeout:
            return "Try increasing the timeout value or check server performance"
        case .serverError:
            return "Contact the server administrator or check server logs"
        case .invalidResponse:
            return "The server may be returning unexpected data format"
        case .networkError:
            return "Check your network connection and firewall settings"
        case .configurationError:
            return "Review and correct the client configuration parameters"
        case .unsupportedOperation:
            return "Check the API documentation for supported operations"
        }
    }
}

