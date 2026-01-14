function t = hueToThicknessFast(hue_angle, calib)
%   Converts a hue angle (in degrees) to possible film thickness values
%   using a precomputed calibration table. The calibration curve (hue angle vs. thickness) may
%   interference orders are automatically separated based on hue discontinuities.
%
% Input:
%   hue_angle : scalar (double)
%   calib : from calib = load('calibrationFile260106.txt') in thickness3Dv2%
% Output:
%   t : 3×1 double vector w. thickness values (nm)
%       Hues that are not detected in the asked order are returned NaN
%--------------------------------------------------------------------------

    % Convert RGB to HSV
    RGB = calib(:,2:4);
    thickness = calib(:,1);
    HSV = rgb2hsv(RGB/255);
    hues = HSV(:,1)*360;

    % Split by jumps to define interference orders
    jumpThreshold = 0.2*360;  % in degrees of hue
    jumpIdx = find(abs(diff(hues)) > jumpThreshold);
    segmentEdges = [1; jumpIdx+1; numel(hues)+1];

    % Store segments
    segments = cell(1,3);
    for k = 1:min(3, numel(segmentEdges)-1)
        idx = segmentEdges(k):segmentEdges(k+1)-1;
        segments{k} = sortrows([hues(idx), thickness(idx)],1);
    end

    % Default empty segments
    N = NaN(3,1);
    for k = 1:min(3,length(segments))
        if ~isempty(segments{k})
            % Interpolate thickness for this segment
            N(k) = interp1(segments{k}(:,1), segments{k}(:,2), hue_angle, 'linear', NaN);
        end
    end

    t = N(:);  
end