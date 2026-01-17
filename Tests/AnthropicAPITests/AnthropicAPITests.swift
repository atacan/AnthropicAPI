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
            let transport = AsyncHTTPClientTransport()

            let envFileUrl = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent(".env")
            let apiKey = getEnvironmentVariable("ANTHROPIC_API_KEY", from: envFileUrl)!
            let anthropicVersion = AnthropicVersion.v2023_06_01
            let anthropicBeta = AnthropicBeta.interleavedThinking2025_05_14

            let client = Client(
                serverURL: serverURL,
                transport: transport,
                middlewares: [
                    AuthenticationMiddleware(apiKey: apiKey, anthropicVersion: anthropicVersion, anthropicBeta: [anthropicBeta])
                ]
            )
            return client
        }()

    @Test
    func testExample() async throws {
        // Docs: https://platform.claude.com/docs/en/api/messages/create
        let response = try await client.messages_post(
            Operations.messages_post.Input.init(
                headers: Operations.messages_post.Input.Headers.init(),
                body: Operations.messages_post.Input.Body.json(
                    Components.Schemas.CreateMessageParams.init(
                        model: Components.Schemas.Model.case10(Components.Schemas.Model.Case10Payload.claude_hyphen_sonnet_hyphen_4_hyphen_20250514),
                        messages: [Components.Schemas.InputMessage.init(
                            content: Components.Schemas.InputMessage.contentPayload.case1("Hello world!"),
                            role: Components.Schemas.InputMessage.rolePayload.user
                        )],
                        max_tokens: 230,
                        metadata: Components.Schemas.Metadata.init(user_id: nil),
                        service_tier: Components.Schemas.CreateMessageParams.service_tierPayload.auto,
                        stop_sequences: [String]?.none,
                        stream: false,
                        system: .case1("You talk about healthy life."),
                        temperature: Double?.none,
                        thinking: Components.Schemas.ThinkingConfigParam.enabled(
                            Components.Schemas.ThinkingConfigEnabled.init(
                                // thinking.enabled.budget_tokens: Input should be greater than or equal to 1024
                                budget_tokens: 1024,
                                _type: Components.Schemas.ThinkingConfigEnabled._typePayload.enabled
                            )
                        ),
                        tool_choice: Components.Schemas.ToolChoice?.none,
                        tools: Components.Schemas.CreateMessageParams.toolsPayload?.some(
                            Components.Schemas.CreateMessageParams.toolsPayload.init()
                        ),
                        top_k: Int?.none,
                        top_p: Double?.none
                    )
                )
            )
        )
        
        dump(response)
    }
    
    @Test
    func decodeExampleResponseText() async throws {
        let response: String = #"""
                {
                  "text": "Hello! It's nice to meet you! How are you doing today? Is there anything I can help you with or would you like to chat about something specific?",
                  "type": "text"
                }
            """#
        let data = response.data(using: .utf8)!
        let decoder = JSONDecoder()
        let result = try decoder.decode(Components.Schemas.ResponseTextBlock.self, from: data)
        dump(result)
    }
    
    @Test
    func decodeExampleResponse() async throws {
        let response: String = #"""
            {
              "content": [
                {
                  "signature": "EqMECkYIChgCKkC+3Ibm22mYgPSGoyO5+buTvhl0mERMy2sZrm3MFhAubP+3VZNO7rZAth25Pfy3oi7Iqte3zb7n1F25a5Gc0sGUEgyHWKxhKXEw8DH3SekaDPJUf/FUuzmLDoN8KCIwjiAKIg1UkHHzLY56XNTT1M7YpyV5LHJdY66kdmIO6kAnQTvpuIVAI/nzgDt3H1KrKooDQS++kRTVn1E8EdX8Nt05Qpa/g/7OEoYPSwTHCHLUAKHsh/vtRegc3wCvnU9sWhawQ9/W/Ea3imXnYoVteWgXgOxUM36jch8kyAKrgxU4qR6KqWQZf444JzMREzQKKpnWS+999WLKNCxvdCVYAysZk7vHkktQA1OjNsd5BpweJiKbUDn5azLvYQzWnMqXdUCPmDETdG8QWX5SrlMqYHhpXiQl+eytPyz4lgOiMtCEViD4GR4GkkUcgaw/yQqSC0sj63REq7KDq9NvNoBr7akX+FYJaM6nv/IZVZcSN7SqBx4e1y9RPjgFrEnP7Y/7xeOf75uLi1wWvsidb0HNGqzS7QKD0X8HYiPwtcSlzM7W4Mub8KbE7O8AkvnJGXrRU1XpwOHp1EMQMv/ilL9E6WDn+j0OCmkwWEP2k6tt5E1KHELisXVN8HfbbxHjkZWI21e1f2ihTyZLq7FS7z1MEpZTBEbji0YncuSQmL+rgO9xwih6J9TaMKetRw9eCnHUK43GOorsKCycr0hhhRgB",
                  "thinking": "The user has given me a simple greeting of \"Hello world!\" This is a classic phrase often used in programming as the first program someone writes when learning a new language. It's also just a friendly, universal greeting.\n\nI should respond in a warm, friendly manner. Since this seems to be an opening greeting, I can respond naturally and perhaps ask how I can help them today.",
                  "type": "thinking"
                },
                {
                  "text": "Hello! It's nice to meet you! How are you doing today? Is there anything I can help you with or would you like to chat about something specific?",
                  "type": "text"
                }
              ],
              "id": "msg_01CGuSdUpA48UARqTeyPX1H1",
              "model": "claude-sonnet-4-20250514",
              "role": "assistant",
              "stop_reason": "end_turn",
              "stop_sequence": null,
              "type": "message",
              "usage": {
                "cache_creation": {
                  "ephemeral_1h_input_tokens": 0,
                  "ephemeral_5m_input_tokens": 0
                },
                "cache_creation_input_tokens": 0,
                "cache_read_input_tokens": 0,
                "input_tokens": 46,
                "output_tokens": 122,
                "service_tier": "standard"
              }
            }
            """#
        let data = response.data(using: .utf8)!
        let decoder = JSONDecoder()
        let result = try decoder.decode(Components.Schemas.Message.self, from: data)
        dump(result)
    }
}
