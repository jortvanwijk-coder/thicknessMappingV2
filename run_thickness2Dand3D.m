% 13-Jan-2026 3D mapping of EHL contact image
% Jort van Wijk, j.vanwijk@student.utwente.nl, jort.vanwijk@gmail.com
%
% Version 2.0, introduction of local calibration
%
%
%
%% thickness2D %%
% The function thickness 2D returns the thickness along a centerline chosen
% by the user. Based on an anchor point the user selects and the
% calibration value form the calibration matrix. 
% 
% This script makes use of the following funtions:
% thickness2D
    % hueToThickness
        % getCalibrationMatrix
    % assignThickness
% opt: createCalibPlot
%
% Figure 2 can also include the spacer layer thickness (p1) and the selected
% reference point (p3) as a check. 

clc, clear, close all
[leftThickness, midAnchorX, midAnchorThickness] = thickness2D();


%% thickness3D %%
% The function thickness 3D returns the thickness along a chosen circle of 
% interest based on a selected central thickness.
% 
% This script makes use of the following funtions:
% thickness3D
    % hueToThicknessFast
% opt: createCalibPlot
%

clc, clear, close all
thicknessMap3D = thickness3Dv2();

%% Return calibration plot
% Optional: Return calibration plot
createCalibPlot()            
