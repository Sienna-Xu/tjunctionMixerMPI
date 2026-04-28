#!/bin/bash
set -euo pipefail

caseDir="$(cd "$(dirname "$0")/.." && pwd)"
cd "$caseDir"

shopt -s nullglob
for dir in 0 processor* [0-9]*; do
    if [ -d "$dir" ] && [ "$dir" != "0.orig" ]; then
        rm -rf "$dir"
    fi
done
shopt -u nullglob

rm -rf postProcessing
mkdir -p logs reports
cp -r 0.orig 0
rm -f system/controlDict system/fvSchemes system/fvSolution system/decomposeParDict
