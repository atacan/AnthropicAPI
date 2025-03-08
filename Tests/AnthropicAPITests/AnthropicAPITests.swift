import CustomDump
import Foundation
import Testing
import Foundation
import HTTPTypes
import OpenAPIURLSession
import OpenAPIRuntime


@testable import AnthropicAPI

@Test func decodingMessagesResponse() async throws {
    let jsonUrl = Bundle.module.url(forResource: "Resources/output_example", withExtension: "json")!
    let jsonData = try Data(contentsOf: jsonUrl)
    let messagesResponse = try JSONDecoder().decode(Components.Schemas.MessagesResponse.self, from: jsonData)
    customDump(messagesResponse)

    for content in messagesResponse.content {
        switch content {
        case .tool_use(.ComputerToolUse(let computerToolUse)):
//        case .ToolUseContent(.ComputerToolUse(let computerToolUse)):
            customDump(computerToolUse.input)
        // dump(computerToolUse.input)
        // print(computerToolUse.input)
        default:
            break
        }
    }
}

struct ComputerToolUseInput {
    let client = {
        let serverURL = try! Servers.Server1.url()
        let transport = URLSessionTransport()

        let apiKey = getEnvironmentVariable("ANTHROPIC_API_KEY")!
        let anthropicVersion = AnthropicVersion.v2023_06_01
        let anthropicBetaVersion = AnthropicBetaVersion.computerUse2024_10_22

        let client = Client(
            serverURL: serverURL,
            transport: transport,
            middlewares: [
                AuthenticationMiddleware(apiKey: apiKey, anthropicVersion: anthropicVersion, anthropicBetaVersion: anthropicBetaVersion)
            ]
        )
        return client
    }()

    @Test func testHello() async throws {
        let response = try await client.messagesCreate(
            body: .json(
                .init(
                    model: .claude_hyphen_3_hyphen_5_hyphen_sonnet_hyphen_20241022,
                    messages: [
                        .init(role: .user, content: .case1("Hello, world!"))
                    ],
                    max_tokens: 1023
                )
            )
        )
        
        customDump(response)
    }

    @Test func testComputerUse() async throws {
        let response = try await client.messagesCreate(
            body: .json(
                .init(
                    model: .claude_hyphen_3_hyphen_5_hyphen_sonnet_hyphen_20241022,
                    messages: [
                        .init(role: .user, content: .case1("Save a picture of a cat to my desktop by saerching the internet for a cat image and then right-clicking on it and selecting 'Save Picture As'."))
                    ],
                    max_tokens: 1023,
                    tools: [
                        .ComputerUseTool_20241022(
                            .init(
                                display_height_px: 1024,
                                display_width_px: 768,
                                name: .computer,
                                _type: .computer_20241022,
                                cache_control: .init(_type: .ephemeral),
                                display_number: 1
                            )
                        )
                    ]
                )
            )
        )
        
        customDump(response)
    }
    
    @Test func testComputerUseWithResult() async throws {}
        
}
