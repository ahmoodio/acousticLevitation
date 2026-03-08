# Acoustic Levitation Simulation

Simulate a water droplet levitated by ultrasonic standing waves.

## Requirements
Step 1: Install the required software
```# ========================================
# INSTALL OPENFOAM (Ubuntu/Debian)
# ========================================
curl -s https://dl.openfoam.com/add-debian-repo.sh | sudo bash
sudo apt-get update
sudo apt-get install -y openfoam2312

# ========================================
# INSTALL OCTAVE (free MATLAB alternative)
# ========================================
sudo apt-get install -y octave

# ========================================
# INSTALL PARAVIEW (3D visualization)
# ========================================
sudo apt-get install -y paraview

# ========================================
# INSTALL ZIP (if you don't have it)
# ========================================
sudo apt-get install -y zip
```
- MATLAB R2020a+ (or GNU Octave)
- OpenFOAM v2012+ (ESI) or OpenFOAM 9+ (Foundation)
- ParaView 5.x (visualization)
  

## Quick Start

### Step by step

    # 1. Pre-processing (compute acoustic field)
    cd matlab
    matlab -batch "main_levitation"    # or: octave --eval "main_levitation"
    cd ..

    # 2. CFD simulation
    cd openfoam/acousticLevitationCase
    source /usr/lib/openfoam/openfoam2312/etc/bashrc
    ./Allrun
    cd ../..

    # 3. Post-processing
    cd matlab
    matlab -batch "post_process"

    # 4. Visualize
    paraview openfoam/acousticLevitationCase/case.foam

### All at once

    bash scripts/run_full_simulation.sh

## Physics

- Frequency: 40 kHz  (wavelength 8.575 mm)
- Droplet: 1 mm radius water sphere
- Array: 6x6 opposing transducers, 50 mm gap
- Pressure amplitude: 3000 Pa (~163 dB SPL)
- Solver: interFoam (VOF) + coded fvOptions body force

The Gorkov potential determines equilibrium:

  U = V * [ f1/(2*rho0*c0^2) * <p^2> - 3*f2*rho0/4 * <v^2> ]
  F = -grad(U)

The droplet levitates at a pressure node where F balances gravity.

## Tuning

- Droplet falls? Increase P0 in system/fvOptions (try 5000-10000)
- Unstable? Reduce maxCo/maxAlphaCo in system/controlDict
- Slow? Coarsen mesh: change (80 80 80) to (40 40 40) in blockMeshDict

## File Structure

    acousticLevitation/
    +-- matlab/
    |   +-- main_levitation.m      Pre-processing (run first)
    |   +-- post_process.m         Post-processing (run after OF)
    |   +-- transducer_array.m     Array geometry and phases
    |   +-- acoustic_field.m       Pressure/velocity computation
    |   +-- gorkov.m               Gorkov potential and force
    |   +-- write_of_vector.m      OpenFOAM export helper
    |   +-- write_of_scalar.m      OpenFOAM export helper
    +-- openfoam/acousticLevitationCase/
    |   +-- 0/                     Initial/boundary conditions
    |   +-- constant/              Material properties
    |   +-- system/                Mesh, numerics, acoustic force
    |   +-- Allrun                 Run script
    |   +-- Allclean               Clean script
    |   +-- case.foam              ParaView loader
    +-- scripts/
    |   +-- run_full_simulation.sh Full pipeline
    |   +-- paraview_render.py     Batch visualization
    +-- README.md
