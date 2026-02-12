# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Swift package for the Anthropic API, generated using `swift-openapi-generator`. The code is auto-generated from an OpenAPI specification with transformations applied via OpenAPI Overlay.

## Code Generation Architecture

### Source Files

- **`original_openapi.json`** - The original OpenAPI spec from Anthropic API
- **`openapi-overlay.json`** - Overlay transformations to fix issues in the spec (required fields that API returns as null)
- **`openapi.json`** - The final spec after overlay is applied (this is what swift-openapi-generator uses)

### Generation Process

1. Apply overlay transformations to `original_openapi.json` → generates `openapi.json`
2. Run `make generate` to generate Swift code from `openapi.json`

**CRITICAL**: The overlay file (`openapi-overlay.json`) is essential for fixing mismatches between the OpenAPI spec and actual API behavior. When the API returns properties as `null` but the spec marks them as `required`, add overlay actions to remove them from required arrays.

### Package Structure

The package has two separate targets to avoid circular dependencies:

- **AnthropicAPITypes** - Generated types only (schemas, components)
- **AnthropicAPI** - Generated client code + custom middleware
  - Imports AnthropicAPITypes
  - Contains `AuthenticationMiddleware.swift` for API key injection

Generated code lives in `*/GeneratedSources/` subdirectories. Never edit generated files directly.

## Development Commands

### Build and Test
```bash
make build              # Build the package
make test               # Run all tests
swift test              # Run tests directly
```

### Code Generation
```bash
make generate           # Regenerate Swift code from openapi.json
```

This runs swift-openapi-generator twice:
1. For types target (using `openapi-generator-config-types.yaml`)
2. For client target (using `openapi-generator-config-client.yaml`)

### Code Quality
```bash
make format             # Format Swift files (excludes GeneratedSources)
make test-on-linux      # Run tests in Docker container
```

### Git Operations
```bash
make check-clean        # Verify no uncommitted changes
make merge-main         # Merge current branch to main and push
```

## Working with OpenAPI Overlays

When encountering decoding errors like:
```
DecodingError: keyNotFound ... No value associated with key
```

This means a property is marked `required` in the spec but the API doesn't return it. Fix by:

1. Find the schema in `original_openapi.json`
2. Add overlay actions to `openapi-overlay.json`:
   ```json
   {
     "target": "$.components.schemas.SchemaName.required",
     "description": "Remove fieldName - API returns null",
     "remove": true
   },
   {
     "target": "$.components.schemas.SchemaName",
     "description": "Re-add required without fieldName",
     "update": {
       "required": ["field1", "field2"]  // exclude the problematic field
     }
   }
   ```
3. Regenerate the processed spec and Swift code

**Pattern**: Always remove the old `required` array first, then add it back without the problematic field. This is the two-step delete-then-recreate pattern for overlay modifications.

## Testing Setup

Tests require a `.env` file in the project root with:
```
API_KEY=your-anthropic-api-key
```

The test helper `getEnvironmentVariable()` from the `UsefulThings` package reads this file.

Client initialization pattern:
```swift
let client = Client(
    serverURL: URL(string: "https://api.anthropic.com")!,
    transport: AsyncHTTPClientTransport(),
    middlewares: [
        AuthenticationMiddleware(apiKey: apiKey)
    ]
)
```

## Authentication

The `AuthenticationMiddleware` handles:
- `x-api-key` header (required)
- `anthropic-version` header (defaults to `2023-06-01`)
- `anthropic-beta` header (optional, for beta features)

Available beta features in `AnthropicBeta` enum:
- `computerUse2024_10_22`, `computerUse2025_01_24`
- `interleavedThinking2025_05_14`
- `contextManagement2025_06_27`

## Swift Package Dependencies

Dependencies are checked out to `.build/checkouts/` during build. Refer to that directory to understand how to use APIs from:
- `swift-openapi-runtime` - Core OpenAPI types
- `swift-openapi-async-http-client` - HTTP transport
- `UsefulThings` - Helper utilities (e.g., `getEnvironmentVariable`)

## Important Notes

- **Never edit files in `GeneratedSources/`** - they'll be overwritten on next generation
- **Custom code** goes in the target root (e.g., `AuthenticationMiddleware.swift`)
- **Overlay is critical** - the spec has bugs where required fields are actually nullable
- **Two-target architecture** prevents circular dependencies between types and client
