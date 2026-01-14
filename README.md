2026-01-14

The script in this file allow the user to go from a coloured image of an electrohydrodynamic contact image (SLIM analysis) to thickness by the use of calibration files. The output of thickness can be retrieved in 2D or 3D, as the user prefers. 



**Main files**
thickness2D.m

&nbsp;	Determines film thickness along a single image row using a selected anchor thickness.

&nbsp;	An anchor pixel with known thickness is used as a starting point. For each neighbouring pixel, all possible thickness candidates are computed from the hue. The 	candidate closest to the expected thickness from nearby pixels is selected, while enforcing a maximum allowed thickness jump. This prevents unphysical fringe jumps.

thickness3D.m

&nbsp;	Computes thicknesses based on colour inside a user-defined circular region and visualizes it as a 3D surface.

&nbsp;	The user selects a central anchor pixel and a circular region of interest. Thickness is propagated from the selected central point according to thickness2D. Enforcing 	both horizontal and vertical continuity to prevent fringe jumps. For each pixel, the algorithm selects the thickness candidate that minimizes deviation from 	neighbouring pixels while staying within a maximum jump constraint. Pixels without valid candidates are temporarily set to NaN and later filled by neighbour averaging.

Calibration files

&nbsp;	Text files containing thickness and RGB calibration data. In the form of: thickness (nm), R, G, B



**Requirements**

\- MATLAB R2020b or newer

\- Image Processing Toolbox



**Bear in mind**

\- Preferably, the calibration ranges the full hue range of the image.

\- Specular highlights and reduced saturated pixels may lead to invalid hue values.

\- Very noisy images may require preprocessing.

\- The code is experimental and mainly a functional tool (For calibration in 3D space is not chosen for the sake of simplicity). Feedback is much appreciated (jort.vanwij@gmail.com).


