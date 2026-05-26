#!/bin/bash

# Default configuration
SCENARIOS="test_data/scenarios.json"
MAPPING="test_data/mapping.json"
RUNNER="tester/kosher-tester.py"

# Resolve paths based on keys
get_adapter_path() {
    case $1 in
        java)  echo "adapters/java-v2/run.sh" ;;
        java3) echo "adapters/java-v3/run.sh" ;;
        swift) echo "adapters/swift/run.sh" ;;
        rust)  echo "adapters/rust/run.sh" ;;
        *)     echo "unknown" ;;
    esac
}

KEY=${1:-"swift"}
OUTPUT="${2:-${KEY}_results.csv}"
ADAPTER_PATH=$(get_adapter_path "$KEY")

if [[ "$ADAPTER_PATH" == "unknown" ]]; then
    echo "Error: Unknown implementation key '$KEY'."
    echo "Supported: java, java3, swift, rust"
    exit 1
fi

# Ensure adapter is executable
chmod +x "$ADAPTER_PATH"

echo "🚀 Generating CSV dump for '$KEY'..."
echo "Using adapter: $ADAPTER_PATH"
echo "Output file:   $OUTPUT"
echo "------------------------------------------------"

python3 "$RUNNER" \
    --scenarios "$SCENARIOS" \
    --mapping "$MAPPING" \
    --adapter-a "$ADAPTER_PATH" \
    --key-a "$KEY" \
    --dump-only \
    --output "$OUTPUT"

if [ $? -eq 0 ]; then
    echo "------------------------------------------------"
    echo "✅ Success! Results saved to: $OUTPUT"
else
    echo "------------------------------------------------"
    echo "❌ Error generating results."
    exit 1
fi
