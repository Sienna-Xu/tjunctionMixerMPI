#!/bin/bash
set -euo pipefail

caseDir="$(cd "$(dirname "$0")/.." && pwd)"
cd "$caseDir"

if [ -z "${WM_PROJECT_DIR:-}" ]; then
    echo "Please source the OpenFOAM environment before running this script."
    exit 1
fi

if ! command -v gmsh >/dev/null 2>&1; then
    echo "gmsh was not found in PATH."
    echo "Install Gmsh first, or replace this step with a pre-generated mesh."
    exit 1
fi

level="${1:-medium}"

case "$level" in
    small)
        lcBase="0.010"
        lcJunction="0.0040"
        ;;
    medium)
        lcBase="0.007"
        lcJunction="0.0025"
        ;;
    large)
        lcBase="0.0045"
        lcJunction="0.0015"
        ;;
    *)
        echo "Unknown mesh level: $level"
        echo "Usage: $0 [small|medium|large]"
        exit 1
        ;;
esac

"$caseDir/scripts/resetCase.sh"
rm -rf constant/polyMesh

gmsh -3 -format msh2 \
    -setnumber lcBase "$lcBase" \
    -setnumber lcJunction "$lcJunction" \
    gmsh/tjunctionMixer3D.geo \
    -o gmsh/tjunctionMixer3D.msh \
    > "logs/gmsh.${level}.log" 2>&1

gmshToFoam gmsh/tjunctionMixer3D.msh > "logs/gmshToFoam.${level}.log" 2>&1
renumberMesh -overwrite > "logs/renumberMesh.${level}.log" 2>&1
checkMesh > "logs/checkMesh.${level}.log" 2>&1

echo "Mesh generation completed for level: $level"
