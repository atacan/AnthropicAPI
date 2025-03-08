import CustomDump
import Foundation
import HTTPTypes
import OpenAPIRuntime
import OpenAPIURLSession
import Testing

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
        let anthropicBetaVersion = AnthropicBetaVersion.computerUse2025_01_24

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
                    model: .claude_hyphen_3_hyphen_7_hyphen_sonnet_hyphen_latest,
                    messages: [
                        // .init(role: .user, content: .case1("Hello, world!"))
                        .init(
                            role: .user,
                            content: .case2([
                                .text(.init(_type: .text, text: "Hello, world!", cache_control: .init(_type: .ephemeral)))
                            ])
                        )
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
                    model: .claude_hyphen_3_hyphen_7_hyphen_sonnet_hyphen_20250219,
                    messages: [
                        .init(
                            role: .user,
                            content: .case1(
                                // "Save a picture of a cat to my desktop by saerching the internet for a cat image and then right-clicking on it and selecting 'Save Picture As'."
                                "Turn off dark mode."
                            )
                        ),
                        .init(
                            role: .user,
                            content: .case1(
                                """
                                    <CURRENT_APP>
                                    Name: Safari
                                    Bundle ID: com.apple.Safari
                                    Browser URL: https://www.google.com
                                    </CURRENT_APP>
                                    <OCR_TEXTS>
                                    (x: 177, y: 1390) & Personal v
                                    (x: 249, y: 1388) <
                                    (x: 446, y: 1387) D
                                    (x: 853, y: 1387) • www.google.com
                                    (x: 1639, y: 1388) +
                                    (x: 45, y: 1331) About
                                    (x: 100, y: 1331) Store
                                    (x: 1450, y: 1334) Gmail
                                    (x: 1502, y: 1331) Images
                                    (x: 1636, y: 1333) Sign in
                                    (x: 851, y: 1058) Google
                                    (x: 851, y: 958) Search text field
                                    (x: 774, y: 892) Google Search
                                    (x: 921, y: 892) I'm Feeling Lucky
                                    (x: 851, y: 838) Google offered in: Deutsch
                                    (x: 61, y: 69) Germany
                                    (x: 70, y: 22) Advertising
                                    (x: 163, y: 23) Business
                                    (x: 280, y: 23) How Search works
                                    (x: 1497, y: 23) Privacy
                                    (x: 1569, y: 23) Terms
                                    (x: 1644, y: 23) Settings
                                    </OCR_TEXTS>
                                """
                            )
                        ),
                    ],
                    max_tokens: 1023,
                    system: .case1(
                        """
                        * You are utilizing a MacOS computer using {platform.machine()} architecture with internet access.
                        * You can use the bash tool to execute commands in the terminal.
                        * To open applications, you can use the `open` command in the bash tool. For example, `open -a Safari` to open the Safari browser.
                        * Instead of a screenshot, you will be given OCR text from the screen with the coordinates of each text. Use this to navigate the UI.
                        * When using your computer function calls, they may take a while to run and send back to you. Where possible and feasible, try to chain multiple of these calls into one function call request. For example, you can click on a text field and then type in the text in the same function call.
                        """
                    ),
                    tools: [
                        .ComputerUseTool_20250124(
                            .init(
                                display_height_px: 1024,
                                display_width_px: 768,
                                name: .computer,
                                _type: .computer_20250124,
                                cache_control: .init(_type: .ephemeral),
                                display_number: 1
                            )
                        ),
                        .BashTool_20250124(
                            .init(
                                name: .bash,
                                _type: .bash_20250124,
                                cache_control: .init(_type: .ephemeral)
                            )
                        ),
                        .TextEditorTool_20250124(
                            .init(
                                name: .str_replace_editor,
                                _type: .text_editor_20250124,
                                cache_control: .init(_type: .ephemeral)
                            )
                        ),
                    ]
                )
            )
        )

        let responseBody = try response.ok.body.json
        // save to /Users/atacan/Developer/Repositories/AnthropicAPI/Tests/AnthropicAPITests/Resources folder
        let fileUrl = URL(fileURLWithPath: "/Users/atacan/Developer/Repositories/AnthropicAPI/Tests/AnthropicAPITests/Resources/response.json")
        // endcode pretty json
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        let prettyJson = try encoder.encode(responseBody)
        try prettyJson.write(to: fileUrl)
    }

    @Test func testComputerUseWithResult() async throws {
        let jsonUrl = Bundle.module.url(forResource: "Resources/cat_image_messages", withExtension: "json")!
        let jsonData = try Data(contentsOf: jsonUrl)
        let messages = try JSONDecoder().decode([Components.Schemas.Message].self, from: jsonData)

        let response = try await client.messagesCreate(
            body: .json(
                .init(
                    model: .claude_hyphen_3_hyphen_7_hyphen_sonnet_hyphen_20250219,
                    messages: messages,
                    max_tokens: 1023,
                    system: .case1(
                        """
                        * You are utilizing a MacOS computer using {platform.machine()} architecture with internet access.
                        * You can use the bash tool to execute commands in the terminal.
                        * To open applications, you can use the `open` command in the bash tool. For example, `open -a Safari` to open the Safari browser.
                        * Instead of a screenshot, you will be given OCR text from the screen with the coordinates of each text. Use this to navigate the UI.
                        * When using your computer function calls, they may take a while to run and send back to you. Where possible and feasible, try to chain multiple of these calls into one function call request. For example, you can click on a text field and then type in the text in the same function call.
                        """
                    ),
                    tools: [
                        .ComputerUseTool_20250124(
                            .init(
                                display_height_px: 1024,
                                display_width_px: 768,
                                name: .computer,
                                _type: .computer_20250124,
                                cache_control: .init(_type: .ephemeral),
                                display_number: 1
                            )
                        ),
                        .BashTool_20250124(
                            .init(
                                name: .bash,
                                _type: .bash_20250124,
                                cache_control: .init(_type: .ephemeral)
                            )
                        ),
                        .TextEditorTool_20250124(
                            .init(
                                name: .str_replace_editor,
                                _type: .text_editor_20250124,
                                cache_control: .init(_type: .ephemeral)
                            )
                        ),
                    ]
                )
            )
        )
    }

}
