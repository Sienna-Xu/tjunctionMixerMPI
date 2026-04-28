#!/bin/bash
set -euo pipefail

caseDir="$(cd "$(dirname "$0")/.." && pwd)"
cd "$caseDir"

nProcs="${1:?nProcs is required}"
method="${2:?method is required}"

flowLog="logs/simpleFoam.${method}.${nProcs}.log"
scalarLog="logs/scalarTransportFoam.${method}.${nProcs}.log"
partitionSummary="reports/partitionQuality.scalar.${method}.${nProcs}.summary.csv"

extract_time() {
    awk '/ExecutionTime =/ {t=$3} END {if (t == "") t = "NA"; print t}' "$1"
}

flowTime="$(extract_time "$flowLog")"
scalarTime="$(extract_time "$scalarLog")"

if [ ! -f "$partitionSummary" ]; then
    echo "Missing partition summary: $partitionSummary"
    exit 1
fi

metricsLine="$(tail -n 1 "$partitionSummary")"
IFS=',' read -r p totalCells minCells maxCells meanCells imbalance totalInternal totalProcOne totalProcUnique facesPerCell areaOne areaUnique <<< "$metricsLine"

summaryCsv="reports/parallelSummary.csv"
if [ ! -f "$summaryCsv" ]; then
    echo "method,nProcs,flowExecutionTime,scalarExecutionTime,totalCells,minCells,maxCells,meanCells,imbalanceRatio,totalInternalFaces,totalProcessorFacesUnique,processorFacesPerCell,processorAreaUnique" > "$summaryCsv"
fi

echo "${method},${nProcs},${flowTime},${scalarTime},${totalCells},${minCells},${maxCells},${meanCells},${imbalance},${totalInternal},${totalProcUnique},${facesPerCell},${areaUnique}" >> "$summaryCsv"

echo "Updated ${summaryCsv}"
