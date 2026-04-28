#!/bin/bash
set -euo pipefail

caseDir="$(cd "$(dirname "$0")/.." && pwd)"
cd "$caseDir"

cp system/controlDict.flow system/controlDict
cp system/fvSchemes.flow system/fvSchemes
cp system/fvSolution.flow system/fvSolution
