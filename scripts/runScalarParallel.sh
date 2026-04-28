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

mkdir -p logs reports

latestTime="$(foamListTimes -latestTime)"

if [ -z "$latestTime" ] || [ ! -d "$latestTime" ]; then
    echo "Could not determine the latest reconstructed flow time."
    echo "Run ./scripts/runFlowParallel.sh first."
    exit 1
fi

cp 0.orig/T "${latestTime}/T"

"$caseDir/scripts/activateScalarSystemFiles.sh"
"$caseDir/scripts/setDecomposeParDict.sh" "$nProcs" "$method"

decomposePar -force -latestTime > "logs/decomposePar.scalar.${method}.${nProcs}.log" 2>&1
mpirun -np "$nProcs" partitionQuality -parallel > "logs/partitionQuality.scalar.${method}.${nProcs}.log" 2>&1

if [ -f "postProcessing/partitionQuality/${latestTime}/summary.csv" ]; then
    cp "postProcessing/partitionQuality/${latestTime}/summary.csv" "reports/partitionQuality.scalar.${method}.${nProcs}.summary.csv"
    cp "postProcessing/partitionQuality/${latestTime}/ranks.csv" "reports/partitionQuality.scalar.${method}.${nProcs}.ranks.csv"
fi

mpirun -np "$nProcs" scalarTransportFoam -parallel > "logs/scalarTransportFoam.${method}.${nProcs}.log" 2>&1
reconstructPar -latestTime > "logs/reconstruct.scalar.${method}.${nProcs}.log" 2>&1

"$caseDir/scripts/collectRunSummary.sh" "$nProcs" "$method"

echo "Scalar transport solve completed: method=${method}, nProcs=${nProcs}"
