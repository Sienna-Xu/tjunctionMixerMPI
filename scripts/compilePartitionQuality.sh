#!/bin/bash
set -euo pipefail

caseDir="$(cd "$(dirname "$0")/.." && pwd)"
cd "$caseDir"

if [ -z "${WM_PROJECT_DIR:-}" ]; then
    echo "Please source the OpenFOAM environment before compiling."
    exit 1
fi

mkdir -p logs
wmake applications/utilities/parallel/partitionQuality > logs/wmake.partitionQuality.log 2>&1

if command -v partitionQuality >/dev/null 2>&1; then
    echo "partitionQuality compiled successfully."
else
    echo "Compilation finished, but partitionQuality is not visible in PATH."
    echo "Check your FOAM_USER_APPBIN setting and logs/wmake.partitionQuality.log."
fi
