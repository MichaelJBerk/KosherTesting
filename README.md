# KosherTesting

This project compares the results of different KosherJava implementations. 

## Components
KosherTesting has two components: 
- **adapters**: CLI programs that call methods from the KosherJava implemention to be tested
- **orchestrator**: A Python script that loads the test data and compares the output

## Supported Implementations
- `KosherJava` v2 (Stable branch)
- `KosherJava` v3 (Modernization branch)
- `KosherSwift`

## Adapters
Each implementation is wrapped in an adapter found in the `adapters/` folder:
- `adapters/java-v2/`
- `adapters/java-v3/`
- `adapters/swift/`

Each adapter requires a `run.sh` file to run, and a `build.sh` file to build.

The adapter recieves the input as command-line arguments as follows:

`run.sh` <latitude> <longitude> <elevation> <timezone> <date> <methods>
- `latitude` is the latitude of the location, as a float (i.e. `31.7719`)
- `longitude` is the latitude of the location, as a float (i.e. `35.217`)
- `elevation` is the elevation of the location, as a float (i.e. `754.0`)
- `timezone` is the timezone of the location, as a string (i.e. `"Asia/Jerusalem"`)
- `date` is the date that the Zmanim should be on, in `YYYY-MM-DD` format (i.e. `"2024-07-01"`)
- `methods` is a comma-separated list of method names to be called (i.e. `"getSunrise,getSunset"`). 

The adapter should return each value on a new line.

## Mappings
The `mapping.json` file contains the names of the methods that can be tested across each supported language.