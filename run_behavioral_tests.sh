#!/bin/bash

# Default configuration
MAPPING="test_data/mapping.json"
RUNNER="tester/behavioral_tester.py"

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
ADAPTER_PATH=$(get_adapter_path "$KEY")

if [[ "$ADAPTER_PATH" == "unknown" ]]; then
    echo "Error: Unknown implementation key '$KEY'."
    echo "Supported: java, java3, swift, rust"
    exit 1
fi

# Ensure adapter is executable
chmod +x "$ADAPTER_PATH"

echo "🧠 Running behavioral tests for '$KEY'..."
echo "Using adapter: $ADAPTER_PATH"
echo "------------------------------------------------"

python3 "$RUNNER" \
    --adapter "$ADAPTER_PATH" \
    --key "$KEY" \
    --mapping "$MAPPING"

exit $?
