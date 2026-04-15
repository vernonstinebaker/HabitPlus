#!/bin/bash
set -e

echo "Running SwiftLint..."
if which swiftlint > /dev/null; then
    swiftlint
else
    echo "warning: SwiftLint not installed, download from https://github.com/realm/SwiftLint"
fi

echo "Running SwiftFormat..."
if which swiftformat > /dev/null; then
    swiftformat --lint .
else
    echo "warning: SwiftFormat not installed, download from https://github.com/nicklockwood/SwiftFormat"
fi

echo "Running Periphery..."
if which periphery > /dev/null; then
    periphery analyze --strict .
else
    echo "warning: Periphery not installed, download from https://github.com/kylef/Periphery"
fi