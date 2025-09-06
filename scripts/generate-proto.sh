#!/bin/bash

# Script to generate Swift gRPC code from Protocol Buffer definitions
# This script assumes the proto files are available in the api/proto directory

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}Generating Swift gRPC code from Protocol Buffer definitions...${NC}"

# Check if protoc is installed
if ! command -v protoc &> /dev/null; then
    echo -e "${RED}Error: protoc is not installed. Please install Protocol Buffers compiler.${NC}"
    echo "On macOS: brew install protobuf"
    echo "On Ubuntu: apt-get install protobuf-compiler"
    exit 1
fi

# Check if protoc-gen-grpc-swift is installed
if ! command -v protoc-gen-grpc-swift-2 &> /dev/null; then
    echo -e "${RED}Error: protoc-gen-grpc-swift-2 is not installed.${NC}"
    echo "Install with: brew install grpc-swift"
    exit 1
fi

# Check if protoc-gen-swift is installed
if ! command -v protoc-gen-swift &> /dev/null; then
    echo -e "${RED}Error: protoc-gen-swift is not installed.${NC}"
    echo "Install with: brew install swift-protobuf"
    exit 1
fi

# Create output directory
OUTPUT_DIR="Sources/JaxSwiftClient/Generated"
mkdir -p "$OUTPUT_DIR"

# Proto files directory (relative to this script)
PROTO_DIR="../../api/proto"

# Check if proto directory exists
if [ ! -d "$PROTO_DIR" ]; then
    echo -e "${RED}Error: Proto directory not found at $PROTO_DIR${NC}"
    echo "Make sure you're running this script from the swift client directory"
    exit 1
fi

echo -e "${YELLOW}Proto directory: $PROTO_DIR${NC}"
echo -e "${YELLOW}Output directory: $OUTPUT_DIR${NC}"

# Generate Swift code for market service
echo -e "${GREEN}Generating market service code...${NC}"
protoc \
    --proto_path="$PROTO_DIR" \
    --swift_out="$OUTPUT_DIR" \
    --plugin=protoc-gen-grpc-swift=/usr/local/bin/protoc-gen-grpc-swift-2 \
    --grpc-swift_out=Client=true,Server=false,Visibility=Public:"$OUTPUT_DIR" \
    "$PROTO_DIR/market/v1/market.proto"

# Generate Swift code for option service
echo -e "${GREEN}Generating option service code...${NC}"
protoc \
    --proto_path="$PROTO_DIR" \
    --swift_out="$OUTPUT_DIR" \
    --plugin=protoc-gen-grpc-swift=/usr/local/bin/protoc-gen-grpc-swift-2 \
    --grpc-swift_out=Client=true,Server=false,Visibility=Public:"$OUTPUT_DIR" \
    "$PROTO_DIR/option/v1/option.proto"

echo -e "${GREEN}✅ Swift gRPC code generation completed successfully!${NC}"
echo -e "${YELLOW}Generated files are in: $OUTPUT_DIR${NC}"
