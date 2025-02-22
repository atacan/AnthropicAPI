import CustomDump
import Foundation
import Testing
@testable import AnthropicAPI

@Test func decodingMessagesResponse() async throws {
    let jsonUrl = Bundle.module.url(forResource: "Resources/output_example", withExtension: "json")!
    let jsonData = try Data(contentsOf: jsonUrl)
    let messagesResponse = try JSONDecoder().decode(Operations.messagesCreate.Output.Ok.Body.jsonPayload.self, from: jsonData)
    customDump(messagesResponse)

    for content in messagesResponse.content {
        switch content {
        case .ToolUseContent(.ComputerToolUse(let computerToolUse)):
            customDump(computerToolUse.input)
            // dump(computerToolUse.input)
            // print(computerToolUse.input)
        default:
            break
        }
    }
}
