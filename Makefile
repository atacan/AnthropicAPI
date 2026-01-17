check_uncommitted:
	@if git diff-index --quiet HEAD --; then \
		echo '\033[32mNo uncommitted changes found.\033[0m'; \
	else \
		echo '\033[31mUncommitted changes detected. Aborting.\033[0m'; \
		exit 1; \
	fi

# merge the current branch to main and push
merge_main: check_uncommitted
	# get the name of the current branch
	$(eval BRANCH := $(shell git branch --show-current))
	# merge the current branch to main
	git checkout main
	git merge $(BRANCH)
	git push

# Run the formatters manually
# Define a variable for swift-format options
SWIFT_FORMAT_OPTIONS = -i -p --ignore-unparsable-files --configuration .swift-format
# Define a variable for target directories. This makes it easy to add more directories later if needed
SWIFT_FORMAT_TARGETS = ./Sources ./Tests
# Placeholders to be replaced by the setup script:
# - AnthropicAPI
# - AnthropicAPIUrlSessionClient
# - AnthropicAPITypes
format: check_uncommitted
	# find can take multiple starting directories
	# xargs -r (or --no-run-if-empty for GNU xargs) ensures swift-format isn't run if no files are found
	find $(SWIFT_FORMAT_TARGETS) -name "*.swift" -not -path "*/GeneratedSources/*" | xargs -r swift-format $(SWIFT_FORMAT_OPTIONS)
	git add .
	# git commit -m "Format code"

test-on-linux:
	docker run -v "$PWD:/code" -w /code swift:latest swift test

install-scripts:
	# Install npm dependencies for the OpenAPI processing scripts
	cd scripts && npm install

DOWNLOAD_OPENAPI_URL=https://storage.googleapis.com/stainless-sdk-openapi-specs/anthropic%2Fanthropic-a49e89deec4e00d1da490808099d66e2001531b12d8666a7f5d0b496f760440d.yml
download-openapi:
	# Download the openapi.json file from remote repo as original.json file
	curl -o original.json $(DOWNLOAD_OPENAPI_URL)
	# Create a copy of original.json as openapi.json
	cp original.json openapi.json
	# Replace 9223372036854776000 with 922337203685477600
	sed -i '' 's/9223372036854776000/922337203685477600/g' ./openapi.json

cleanup-anyof-nulls:
	# Run the cleanup script to remove null types from anyOf arrays
	cd scripts && node cleanup-anyof-nulls.js ../openapi.json ../openapi.json

const-to-enum:
	# Convert const values to enum format
	cd scripts && node const-to-enum.js ../openapi.json ../openapi.json

format-byte-to-content-encoding:
	# Format byte to contentEncoding where applicable
	cd scripts && node format-byte-to-content-encoding.js ../openapi.json ../openapi.json

replace-anyof-with-oneof:
	# Replace `anyOf:` with `oneOf:`
	sed -i '' 's/anyOf:/oneOf:/g' ./openapi.json

fix-nullable-from-v310:
	# Fix nullable properties for OpenAPI 3.1.0 compatibility
	cd scripts && node fix-nullable-from-v310.js ../openapi.json ../openapi.json

removed-nonexistent-required-properties:
	# Remove required properties that don't exist in the schema
	cd scripts && node removed-nonexistent-required-properties.js ../openapi.json ../openapi.json

overlay-openapi:
	# Generate overlay for multipart required fields
	node scripts/generate_overlay_for_multipart_required.js ../openapi.json
	# Apply base overlay (user-customizable)
	openapi-format --no-sort ./openapi.json --overlayFile overlay.json -o ./openapi.json
	# Apply generated multipart overlay
	openapi-format --no-sort ./openapi.json --overlayFile scripts/overlay_generated_for_multipart_required.yaml -o ./openapi.json

generate-openapi:
	swift run swift-openapi-generator generate \
	  --output-directory Sources/AnthropicAPITypes/GeneratedSources \
	  --config ./openapi-generator-config-types.yaml \
	  ./openapi.json

	swift run swift-openapi-generator generate \
	  --output-directory Sources/AnthropicAPI/GeneratedSources \
	  --config ./openapi-generator-config-client.yaml \
	  ./openapi.json

	swift run swift-openapi-generator generate \
	  --output-directory Sources/AnthropicAPIUrlSessionClient/GeneratedSources \
	  --config ./openapi-generator-config-client.yaml \
	  ./openapi.json

prepare-openapi:
	make download-openapi
	make cleanup-anyof-nulls
	make replace-anyof-with-oneof
	make const-to-enum
	make format-byte-to-content-encoding
	make fix-nullable-from-v310
	make removed-nonexistent-required-properties
	make overlay-openapi
	make generate-openapi
