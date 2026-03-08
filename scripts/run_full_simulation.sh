#!/bin/bash
set -e
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

echo "============================================="
echo "  Acoustic Levitation - Full Workflow"
echo "============================================="

echo ""
echo "Step 1: MATLAB pre-processing"
cd "$ROOT/matlab"
if command -v matlab > /dev/null 2>&1; then
    matlab -batch "main_levitation" 2>&1 | tee matlab.log
elif command -v octave > /dev/null 2>&1; then
    octave --eval "main_levitation" 2>&1 | tee matlab.log
else
    echo "  ERROR: Neither matlab nor octave found on PATH."
    echo "  Install one of them, or run main_levitation.m manually."
    exit 1
fi

echo ""
echo "Step 2: OpenFOAM CFD simulation"
cd "$ROOT/openfoam/acousticLevitationCase"
./Allclean
./Allrun 2>&1 | tee openfoam.log

echo ""
echo "Step 3: MATLAB post-processing"
cd "$ROOT/matlab"
if command -v matlab > /dev/null 2>&1; then
    matlab -batch "post_process" 2>&1 | tee postprocess.log
elif command -v octave > /dev/null 2>&1; then
    octave --eval "post_process" 2>&1 | tee postprocess.log
fi

echo ""
echo "============================================="
echo "  Complete!"
echo "  Visualize: paraview $ROOT/openfoam/acousticLevitationCase/case.foam"
echo "============================================="
