#!/bin/bash
set -euo pipefail

caseDir="$(cd "$(dirname "$0")/.." && pwd)"
cd "$caseDir"

if [ -z "${WM_PROJECT_DIR:-}" ]; then
    echo "Please source the OpenFOAM environment before running."
    exit 1
fi

nProcs="${1:-4}"
method="${2:-scotch}"

if [ ! -d constant/polyMesh ]; then
    echo "Mesh not found. Run ./scripts/createMesh.sh first."
    exit 1
fi

mkdir -p logs reports

"$caseDir/scripts/activateFlowSystemFiles.sh"
"$caseDir/scripts/setDecomposeParDict.sh" "$nProcs" "$method"

decomposePar -force > "logs/decomposePar.flow.${method}.${nProcs}.log" 2>&1
mpirun -np "$nProcs" partitionQuality -parallel > "logs/partitionQuality.flow.${method}.${nProcs}.log" 2>&1

if [ -f postProcessing/partitionQuality/0/summary.csv ]; then
    cp postProcessing/partitionQuality/0/summary.csv "reports/partitionQuality.flow.${method}.${nProcs}.summary.csv"
    cp postProcessing/partitionQuality/0/ranks.csv "reports/partitionQuality.flow.${method}.${nProcs}.ranks.csv"
fi

mpirun -np "$nProcs" simpleFoam -parallel > "logs/simpleFoam.${method}.${nProcs}.log" 2>&1
reconstructPar -latestTime > "logs/reconstruct.flow.${method}.${nProcs}.log" 2>&1

echo "Flow solve completed: method=${method}, nProcs=${nProcs}"
