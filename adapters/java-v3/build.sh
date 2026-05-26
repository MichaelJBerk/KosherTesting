#!/bin/bash
DIR="$(cd "$(dirname "$0")" && pwd)"
JAR="$DIR/lib/zmanim/target/zmanim-2.6.0-SNAPSHOT.jar"

echo "Cleaning Java adapter..."
rm -f "$DIR/JavaAdapter.class"

echo "Cleaning and building zmanim library..."
cd "$DIR/lib/zmanim" && ./mvnw clean install -DskipTests -Dmaven.javadoc.skip=true -Dgpg.skip

echo "Compiling JavaAdapter..."
javac -cp "$JAR" "$DIR/JavaAdapter.java"
