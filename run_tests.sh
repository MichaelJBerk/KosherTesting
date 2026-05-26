#!/bin/bash
# Professional Cross-Tester Runner

# Default configuration
SCENARIOS="test_data/scenarios.json"
MAPPING="test_data/mapping.json"
RUNNER="tester/kosher-tester.py"

# Choose which implementations to compare via positional arguments or defaults
# Supported keys: java, java3, swift
KEY_A=${1:-"java"}
KEY_B=${2:-"java3"}

# Resolve paths based on keys
get_adapter_path() {
    case $1 in
        java)  echo "adapters/java-v2/run.sh" ;;
        java3) echo "adapters/java-v3/run.sh" ;;
        swift) echo "adapters/swift/run.sh" ;;
        *)     echo "unknown" ;;
    esac
}

ADAPTER_A_PATH=$(get_adapter_path "$KEY_A")
ADAPTER_B_PATH=$(get_adapter_path "$KEY_B")

if [[ "$ADAPTER_A_PATH" == "unknown" || "$ADAPTER_B_PATH" == "unknown" ]]; then
    echo "Error: Unknown implementation key. Supported: java, java3, swift"
    exit 1
fi

# Ensure adapters are executable
chmod +x "$ADAPTER_A_PATH"
chmod +x "$ADAPTER_B_PATH"

echo "Comparing $KEY_A vs $KEY_B..."
echo "------------------------------------------------"

python3 "$RUNNER" \
    --scenarios "$SCENARIOS" \
    --mapping "$MAPPING" \
    --adapter-a "$ADAPTER_A_PATH" \
    --key-a "$KEY_A" \
    --adapter-b "$ADAPTER_B_PATH" \
    --key-b "$KEY_B"

exit $?
