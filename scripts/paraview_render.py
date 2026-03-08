#!/usr/bin/env pvpython
"""Render acoustic levitation results in ParaView (batch mode)."""
import os
from paraview.simple import *

case = os.path.join(os.path.dirname(os.path.abspath(__file__)),
       '..', 'openfoam', 'acousticLevitationCase')
foam = os.path.join(case, 'case.foam')

reader = OpenFOAMReader(FileName=foam)
reader.MeshRegions = ['internalMesh']
reader.CellArrays  = ['alpha.water', 'U', 'p', 'p_rgh']

anim = GetAnimationScene()
anim.UpdateAnimationUsingDataTimeSteps()
ts = reader.TimestepValues

view = GetActiveViewOrCreate('RenderView')
view.ViewSize = [1920, 1080]
view.Background = [0.1, 0.1, 0.2]

contour = Contour(Input=reader)
contour.ContourBy = ['CELLS', 'alpha.water']
contour.Isosurfaces = [0.5]
cdisp = Show(contour, view)
cdisp.Representation = 'Surface'
cdisp.DiffuseColor = [0.2, 0.5, 1.0]
cdisp.Opacity = 0.85

view.CameraPosition = [0.05, -0.1, 0.02]
view.CameraFocalPoint = [0, 0, 0]
view.CameraViewUp = [0, 0, 1]
Render()

if len(ts):
    anim.AnimationTime = ts[-1]
    SaveScreenshot('levitation_final.png', view,
                   ImageResolution=[1920, 1080])
    print('Saved levitation_final.png')
