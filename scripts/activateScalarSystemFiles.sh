#!/bin/bash
set -euo pipefail

caseDir="$(cd "$(dirname "$0")/.." && pwd)"
cd "$caseDir"

cp system/controlDict.scalar system/controlDict
cp system/fvSchemes.scalar system/fvSchemes
cp system/fvSolution.scalar system/fvSolution
