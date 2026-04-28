#!/bin/bash
set -euo pipefail

caseDir="$(cd "$(dirname "$0")/.." && pwd)"
cd "$caseDir"

level="${1:-medium}"
methods="${METHODS:-scotch hierarchical simple}"
procs="${PROCS:-4 8 16}"

"$caseDir/scripts/createMesh.sh" "$level"
"$caseDir/scripts/compilePartitionQuality.sh"

for method in $methods; do
    for nProcs in $procs; do
        "$caseDir/scripts/resetCase.sh"
        "$caseDir/scripts/runFlowParallel.sh" "$nProcs" "$method"
        "$caseDir/scripts/runScalarParallel.sh" "$nProcs" "$method"
    done
done

echo "Scaling study completed. See reports/parallelSummary.csv"
