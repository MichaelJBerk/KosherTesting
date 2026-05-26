#!/bin/bash
DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$DIR/../.." && pwd)"
JAR="$DIR/lib/zmanim/target/zmanim-2.6.0-SNAPSHOT.jar"

# Build the library if the JAR is missing
if [ ! -f "$JAR" ]; then
    echo "Building zmanim library..." >&2
    cd "$DIR/lib/zmanim" && ./mvnw install -DskipTests -Dmaven.javadoc.skip=true -Dgpg.skip >&2
    cd "$ROOT"
fi

# Compile the adapter if needed
if [[ ! -f "$DIR/JavaAdapter.class" || "$DIR/JavaAdapter.java" -nt "$DIR/JavaAdapter.class" ]]; then
    echo "Compiling JavaAdapter..." >&2
    javac -cp "$JAR" "$DIR/JavaAdapter.java" >&2
fi

java -cp "$DIR:$JAR" JavaAdapter "$@"
