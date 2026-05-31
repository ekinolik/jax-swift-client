#!/bin/bash

# Script to generate Swift code from protobuf definitions
# This script should be run from the root of the Swift client directory

set -e

echo "🔧 Generating Swift code from protobuf definitions..."

# Check if protoc is installed
if ! command -v protoc &> /dev/null; then
    echo "❌ protoc is not installed. Please install Protocol Buffers compiler."
    echo "   On macOS: brew install protobuf"
    exit 1
fi

# Check if protoc-gen-swift is available
if ! command -v protoc-gen-swift &> /dev/null; then
    echo "❌ protoc-gen-swift is not installed. Please install Swift Protobuf."
    echo "   On macOS: brew install swift-protobuf"
    exit 1
fi

# Check if protoc-gen-grpc-swift is available
if ! command -v protoc-gen-grpc-swift &> /dev/null; then
    echo "❌ protoc-gen-grpc-swift is not installed. Please install gRPC Swift."
    echo "   On macOS: brew install grpc-swift"
    exit 1
fi

# Create output directory if it doesn't exist
mkdir -p Sources/JaxSwiftClient/Generated

# Generate Swift code from protobuf files
echo "📝 Generating Swift code..."

# Find the correct path for protoc-gen-grpc-swift
GRPC_SWIFT_PLUGIN=$(find /usr/local -name "protoc-gen-grpc-swift-2" 2>/dev/null | head -1)

if [ -z "$GRPC_SWIFT_PLUGIN" ]; then
    echo "❌ Could not find protoc-gen-grpc-swift-2 plugin"
    exit 1
fi

echo "🔍 Using gRPC Swift plugin: $GRPC_SWIFT_PLUGIN"

# Generate code for market service
echo "📊 Generating market service code..."
protoc \
    --swift_out=Sources/JaxSwiftClient/Generated \
    --plugin=protoc-gen-grpc-swift="$GRPC_SWIFT_PLUGIN" \
    --grpc-swift_out=Sources/JaxSwiftClient/Generated \
    market/v1/market.proto

# Generate code for option service
echo "🎯 Generating option service code..."
protoc \
    --swift_out=Sources/JaxSwiftClient/Generated \
    --plugin=protoc-gen-grpc-swift="$GRPC_SWIFT_PLUGIN" \
    --grpc-swift_out=Sources/JaxSwiftClient/Generated \
    option/v1/option.proto

echo "✅ Swift code generation completed!"
echo "📁 Generated files:"
find Sources/JaxSwiftClient/Generated -name "*.swift" | sort

echo ""
echo "🚀 You can now build the project with: swift build"

