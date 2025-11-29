import AnthropicAPI
import AnthropicAPITypes
import Foundation
import OpenAPIAsyncHTTPClient
import OpenAPIRuntime
import Testing
import UsefulThings
#if os(Linux)
@preconcurrency import struct Foundation.URL
@preconcurrency import struct Foundation.Data
@preconcurrency import struct Foundation.Date
#else
import struct Foundation.URL
import struct Foundation.Data
import struct Foundation.Date
#endif

struct AnthropicAPITests {
    let client = {
            let serverURL = try! Servers.Server1.url()
            let transport = URLSessionTransport()

            let envFileUrl = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent(".env")
            let apiKey = getEnvironmentVariable("ANTHROPIC_API_KEY", from: envFileUrl)!
            let anthropicVersion = AnthropicVersion.v2023_06_01
            let anthropicBeta = AnthropicBeta.interleavedThinking2025_05_14

            let client = Client(
                serverURL: serverURL,
                transport: transport,
                middlewares: [
                    AuthenticationMiddleware(apiKey: apiKey, anthropicVersion: anthropicVersion, anthropicBeta: anthropicBeta)
                ]
            )
            return client
        }()

    @Test
    func testExample() async throws {
        let response = try await client.messages_post()
    }
}
