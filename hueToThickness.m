function [thickness_N1, thickness_N2, thickness_N3] = hueToThickness(hue_angle)
% Input:
%   hue_angle - Hue angle in degrees (0 to 360)
% Output:
%   thickness_N1, thickness_N2, thickness_N3 - interpolated thicknesses
%--------------------------------------------------------------------------

    % Load calibration file
    calibFile = load('calibrationFile260106.txt');
    RGB       = calibFile(:,2:4);
    thickness = calibFile(:,1);

    % Convert RGB to HSV
    rgb = RGB / 255;
    HSV = rgb2hsv(rgb);

    % Convert normalized hue [0-1] to degrees [0-360]
    hue = HSV(:,1) * 360;

    % Detect jumps in hue to separate interference orders
    jumpThreshold = 72;  % 0.2 normalized hue * 360 degrees
    jumpIdx = find(abs(diff(hue)) > jumpThreshold);
    segmentEdges = [1; jumpIdx + 1; numel(hue) + 1];

    % Store segments as [hue, thickness]
    segments = cell(1,3);  % preallocate

    for k = 1:min(3, numel(segmentEdges)-1)
        idx = segmentEdges(k):segmentEdges(k+1)-1;
        % Sort each segment by hue
        segments{k} = sortrows([hue(idx), thickness(idx)],1);
    end

    % Unpack segments safely
    N1 = [];
    N2 = [];
    N3 = [];

    if numel(segments) >= 1, N1 = segments{1}; end
    if numel(segments) >= 2, N2 = segments{2}; end
    if numel(segments) >= 3, N3 = segments{3}; end

    % Interpolate thickness at requested hue_angle
    hue_angle = mod(hue_angle,360);

    % Interpolate to get thickness at requested hue angle
    thickness_N1 = interp1(N1(:,1), N1(:,2), hue_angle, 'linear', NaN);
    thickness_N2 = interp1(N2(:,1), N2(:,2), hue_angle, 'linear', NaN);
    thickness_N3 = interp1(N3(:,1), N3(:,2), hue_angle, 'linear', NaN);
  
end

