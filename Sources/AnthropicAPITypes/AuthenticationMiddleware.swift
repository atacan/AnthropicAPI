import HTTPTypes
import OpenAPIRuntime

#if os(Linux)
@preconcurrency import struct Foundation.URL
@preconcurrency import struct Foundation.Data
@preconcurrency import struct Foundation.Date
#else
import struct Foundation.URL
import struct Foundation.Data
import struct Foundation.Date
#endif

/// Injects an authorization header to every request.
public struct AuthenticationMiddleware: ClientMiddleware {
    /// x-api-key
    public var apiKey: String
    /// anthropic-version
    public var anthropicVersion: AnthropicVersion
    /// anthropic-beta-version
    public var anthropicBeta: [AnthropicBeta]?

    public init(apiKey: String, anthropicVersion: AnthropicVersion = .v2023_06_01, anthropicBeta: [AnthropicBeta]? = nil) {
        self.apiKey = apiKey
        self.anthropicVersion = anthropicVersion
        self.anthropicBeta = anthropicBeta
    }

    public func intercept(
        _ request: HTTPRequest,
        body: HTTPBody?,
        baseURL: URL,
        operationID: String,
        next: (HTTPRequest, HTTPBody?, URL) async throws -> (HTTPResponse, HTTPBody?)
    ) async throws -> (HTTPResponse, HTTPBody?) {
        var request = request
        if let httpFieldName = HTTPField.Name.init("x-api-key") {
            request.headerFields[httpFieldName] = apiKey
        }
        if let httpFieldName = HTTPField.Name.init("anthropic-version") {
            request.headerFields[httpFieldName] = anthropicVersion.rawValue
        }
        if let anthropicBeta = anthropicBeta {
            if let httpFieldName = HTTPField.Name.init("anthropic-beta") {
                request.headerFields[httpFieldName] = anthropicBeta.map({ $0.rawValue }).joined(separator: ",")
            }
        }

        return try await next(request, body, baseURL)
    }
}

public enum AnthropicVersion: String, Sendable, CaseIterable {
    case v2023_06_01 = "2023-06-01"
}

public enum AnthropicBeta: String, Sendable ,CaseIterable {
    case computerUse2024_10_22 = "computer-use-2024-10-22"
    case computerUse2025_01_24 = "computer-use-2025-01-24"
    case interleavedThinking2025_05_14 = "interleaved-thinking-2025-05-14"
    case contextManagement2025_06_27 = "context-management-2025-06-27"
}
