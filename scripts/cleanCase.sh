#!/bin/bash
set -euo pipefail

caseDir="$(cd "$(dirname "$0")/.." && pwd)"
cd "$caseDir"

"$caseDir/scripts/resetCase.sh"
rm -rf 0 postProcessing logs reports constant/polyMesh gmsh/tjunctionMixer3D.msh
