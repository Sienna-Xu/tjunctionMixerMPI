#!/bin/bash
set -euo pipefail

caseDir="$(cd "$(dirname "$0")/.." && pwd)"
cd "$caseDir"

nProcs="${1:-4}"
method="${2:-scotch}"

tuple_for_procs() {
    case "$1" in
        2)  echo "2 1 1" ;;
        4)  echo "2 2 1" ;;
        6)  echo "3 2 1" ;;
        8)  echo "2 2 2" ;;
        12) echo "3 2 2" ;;
        16) echo "4 2 2" ;;
        24) echo "4 3 2" ;;
        32) echo "4 4 2" ;;
        *)
            echo "Unsupported nProcs for simple/hierarchical decomposition: $1" >&2
            return 1
            ;;
    esac
}

template="system/decomposeParDict.${method}"

if [ ! -f "$template" ]; then
    echo "Unknown decomposition method: $method" >&2
    exit 1
fi

cp "$template" system/decomposeParDict
sed -i "s/__NPROCS__/${nProcs}/g" system/decomposeParDict

if [ "$method" != "scotch" ]; then
    tuple="$(tuple_for_procs "$nProcs")"
    sed -i "s/__NXYZ__/${tuple}/g" system/decomposeParDict
fi
