# KosherZmanim Professional Cross-Tester

## Architecture
This project implements a "Thin Adapter" architecture for validating KosherJava ports against the original Java library.

### Folder Structure
- `adapters/`: Contains the language-specific wrappers (`java-v2`, `java-v3`, `swift`).
- `test_data/`: Contains `scenarios.json` (inputs) and `mapping.json` (method name translations).
- `tester/`: Contains the Python orchestrator.
- `run_tests.sh`: Root-level script for easy execution.

### Components
1. **Thin Adapters:** Executables that take 6 command-line arguments (lat, lon, elev, tz, date, methods) and return calculated values for each requested method on a new line.
2. **Orchestrator:** A Python script that parses the test data, iterates through all scenarios and mapped methods, and compares the outputs with a 1.0s tolerance. It utilizes thread-based parallelism to process multiple days concurrently and batches method calls for high performance. Results are output directly to the command line.

#### Mapping File Format
The `mapping.json` file is an array of objects, where each object defines a unique `id` and the specific method names for each supported language/version (e.g., `java`, `java3`, `swift`):
```json
[
  { "id": "getSunrise", "java": "getSunrise", "java3": "getSunrise", "swift": "sunrise" },
  { "id": "getAlos72", "java": "getAlos72", "java3": "getAlos72", "swift": "alos72" }
]
```

#### Scenario File Format
Scenarios can now define a single day using `date` or a range using `start_date` and `end_date`:
```json
{
  "id": "jerusalem_2024",
  "location": { ... },
  "start_date": "2024-01-01",
  "end_date": "2024-12-31"
}
```

## Usage
To run the full test suite:
```bash
./run_tests.sh
```

The results and any discrepancies found will be printed directly to the console.
