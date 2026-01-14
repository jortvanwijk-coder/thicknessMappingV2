function createCalibPlot()
% Function to create the calibration plot
%   createCalibPlot()             -> plots curves only
%--------------------------------------------------------------------------

% Load original calibration data
calibFile           = load('calibrationFile260108_short.txt');
rgb1 = calibFile(:,2:4)/255; HSV1 = rgb2hsv(rgb1); H1 = HSV1(:,1); T1 = calibFile(:,1);
calibFile_interp    = load('calibrationFile260106.txt');  
rgb2 = calibFile_interp(:,2:4)/255; HSV2 = rgb2hsv(rgb2); H2 = HSV2(:,1); T2 = calibFile_interp(:,1);

% Parameters
jumpThreshold = 0.2;
colors = get(gca, 'ColorOrder'); 
myColor = colors(2, :);

% Create the figure
figure(3); hold on
set(gcf, 'Units','normalized', 'Position',[0.55 0.1 0.3 0.35]);

% Original calibration data 
jumpIdx = find(abs(diff(H1)) > jumpThreshold);
edges = [1; jumpIdx + 1; numel(H1) + 1];
numSegments = numel(edges)-1;

p1_handle = [];  % store first segment for legend
for k = 1:numSegments
    idx = edges(k):edges(k+1)-1;
    h = plot(H1(idx), T1(idx), 'LineWidth', 2, 'Color', myColor);
    if isempty(p1_handle)
        p1_handle = h;  % save handle of first segment for legend
    end
end

% Interpolated calibration data
jumpIdx = find(abs(diff(H2)) > jumpThreshold);
edges = [1; jumpIdx + 1; numel(H2) + 1];

p2_handle = [];  % store first segment for legend
for k = 1:numel(edges)-1
    idx = edges(k):edges(k+1)-1;
    h = plot(H2(idx), T2(idx), 'k--', 'LineWidth', 2);  % black dotted line
    if isempty(p2_handle)
        p2_handle = h;  % save handle of first segment for legend
    end
end

grid on
xlabel('Hue')
ylabel('Film thickness (nm)')
title('Calibration curve(s)')
legend([p1_handle, p2_handle], {'Original calibration','Interpolated calibration'}, 'Location','best')

end
