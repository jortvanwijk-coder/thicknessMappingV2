function thicknessMap3D = thickness3Dv2()
% Load image
[filename, pathname] = uigetfile({'*.bmp;*.png;*.jpg;*.tif','Image Files'}, 'Select an image file');
img = imread(fullfile(pathname, filename));
hsvImg = rgb2hsv(img);
[rows, cols, ~] = size(img);

% Check image size
imCrit = 500;
if rows < imCrit || cols < imCrit
    warning('One or more image dimensions are smaller than %d pixels. The image may be too small for reliable processing.', imCrit);
end

% Load calibration
calib = load('calibrationFile260106.txt');  % [thickness r g b]

% Select central thickness point
figure(1);
set(gcf, 'Units','normalized', 'Position',[0.1 0.1 0.4 0.8]); imshow(img); hold on;
title('Select central thickness point');
[xc, yc] = ginput(1); xc = round(xc); yc = round(yc); plot(xc, yc, 'ro', 'MarkerFaceColor','r','MarkerEdgeColor','w','MarkerSize', 10, 'LineWidth', 2);

% Select three points to define circle 
title('Select three points to define circle boundary');
[x1,y1] = ginput(1); plot(x1,y1,'go','MarkerFaceColor','g','MarkerEdgeColor','w','MarkerSize', 10, 'LineWidth', 2);
[x2,y2] = ginput(1); plot(x2,y2,'go','MarkerFaceColor','g','MarkerEdgeColor','w','MarkerSize', 10, 'LineWidth', 2);
[x3,y3] = ginput(1); plot(x3,y3,'go','MarkerFaceColor','g','MarkerEdgeColor','w','MarkerSize', 10, 'LineWidth', 2);

% Fit circle
A = [x1 y1 1; x2 y2 1; x3 y3 1];
D = -[x1^2+y1^2; x2^2+y2^2; x3^2+y3^2];
params = A\D;
x_center = -params(1)/2;
y_center = -params(2)/2;
radius = sqrt((params(1)^2+params(2)^2)/4 - params(3));

theta = linspace(0,2*pi,200);
plot(x_center + radius*cos(theta), y_center + radius*sin(theta), 'g-', 'LineWidth',2);
hold off;

% Determine central pixel hue 
centralHue = hsvImg(yc, xc, 1) * 360;
t = hueToThicknessFast(centralHue, calib);  % 3x1: [order1; order2; order3]

% Order choice menu
orderStr = cell(1,3);
for k = 1:3, orderStr{k} = sprintf('%.1f nm (Order %d)', t(k), k); end
choice = menu('Select the correct central thickness order', orderStr);
centralThickness = t(choice);  

% Start timing
tic;

% Prepare thickness map 
thicknessMap3D = NaN(rows, cols);

[X,Y] = meshgrid(1:cols, 1:rows);
insideMask = (X - x_center).^2 + (Y - y_center).^2 <= radius^2;
maxJump = 10;  % nm per pixel

% Process circle
prevRowThickness = NaN(1, cols); 

for y = 1:rows
    colsInRow = find(insideMask(y,:));
    if isempty(colsInRow)
        continue;
    end

    thicknessRow = NaN(1, numel(colsInRow));
    hues = squeeze(hsvImg(y, colsInRow, 1)) * 360;

    % Central row 
    if y == yc
        midIdx = find(colsInRow == xc);
        thicknessRow(midIdx) = centralThickness;

        % Left propagation
        prevThickness = centralThickness;
        for idx = midIdx-1:-1:1
            tCandidates = hueToThicknessFast(hues(idx), calib); tCandidates = tCandidates(:);
            validIdx = ~isnan(tCandidates); 
            if ~any(validIdx)
                thicknessRow(idx) = NaN; continue; 
            end
            tValid = tCandidates(validIdx);
            diffH = abs(tValid - prevThickness);
            colGlobal = colsInRow(idx);
            if y > 1
                diffV = abs(tValid - prevRowThickness(colGlobal));
            else
                diffV = zeros(size(tValid));
            end

            % Only candidates within maxJump in both directions
            okIdx = find(diffH <= maxJump & diffV <= maxJump);
            if isempty(okIdx)
                % Pick candidate minimizing max(diffH,diffV)
                [~, minIdx] = min(max([diffH, diffV],[],2));
                chosenIdx = minIdx;
            else
                % Pick closest horizontally
                [~, minIdx] = min(diffH(okIdx));
                chosenIdx = okIdx(minIdx);
            end
            origIdx = find(validIdx);
            thicknessRow(idx) = tCandidates(origIdx(chosenIdx));
            prevThickness = thicknessRow(idx);
        end

        % Right propagation 
        prevThickness = centralThickness;
        for idx = midIdx+1:numel(colsInRow)
            tCandidates = hueToThicknessFast(hues(idx), calib); tCandidates = tCandidates(:);
            validIdx = ~isnan(tCandidates); 
            if ~any(validIdx)
                thicknessRow(idx) = NaN; continue; 
            end
            tValid = tCandidates(validIdx);
            diffH = abs(tValid - prevThickness);
            colGlobal = colsInRow(idx);
            if y > 1
                diffV = abs(tValid - prevRowThickness(colGlobal));
            else
                diffV = zeros(size(tValid));
            end

            okIdx = find(diffH <= maxJump & diffV <= maxJump);
            if isempty(okIdx)
                [~, minIdx] = min(max([diffH, diffV],[],2));
                chosenIdx = minIdx;
            else
                [~, minIdx] = min(diffH(okIdx));
                chosenIdx = okIdx(minIdx);
            end
            origIdx = find(validIdx);
            thicknessRow(idx) = tCandidates(origIdx(chosenIdx));
            prevThickness = thicknessRow(idx);
        end
    else
        % Rows above/below central row 
        prevThickness = centralThickness;
        for idx = 1:numel(colsInRow)
            tCandidates = hueToThicknessFast(hues(idx), calib); tCandidates = tCandidates(:);
            validIdx = ~isnan(tCandidates);
            if ~any(validIdx)
                thicknessRow(idx) = NaN; continue; 
            end
            tValid = tCandidates(validIdx);
            diffH = abs(tValid - prevThickness);
            colGlobal = colsInRow(idx);
            if y > 1
                diffV = abs(tValid - prevRowThickness(colGlobal));
            else
                diffV = zeros(size(tValid));
            end
            okIdx = find(diffH <= maxJump & diffV <= maxJump);
            if isempty(okIdx)
                [~, minIdx] = min(max([diffH, diffV],[],2));
                chosenIdx = minIdx;
            else
                [~, minIdx] = min(diffH(okIdx));
                chosenIdx = okIdx(minIdx);
            end
            origIdx = find(validIdx);
            thicknessRow(idx) = tCandidates(origIdx(chosenIdx));
            prevThickness = thicknessRow(idx);
        end
    end

    % Assign row to thicknessMap3D
    thicknessMap3D(y, colsInRow) = thicknessRow;
    prevRowThickness(colsInRow) = thicknessRow; % store for next row
end

% fill NaNs by averaging neighbors
thicknessMap3D_filled = thicknessMap3D;  % make a copy
[nRows, nCols] = size(thicknessMap3D);

for y = 1:nRows
    for x = 1:nCols
        if isnan(thicknessMap3D(y,x)) && insideMask(y,x)
            % Collect 8 neighbors inside circle
            yRange = max(y-1,1):min(y+1,nRows);
            xRange = max(x-1,1):min(x+1,nCols);
            neighbors = thicknessMap3D(yRange, xRange);
            neighbors = neighbors(~isnan(neighbors)); % only valid neighbors
            if ~isempty(neighbors)
                thicknessMap3D_filled(y,x) = mean(neighbors);
            end
        end
    end
end

% Cap inside-circle values
capValue = centralThickness + 100;
thicknessMap3D(insideMask) = min(thicknessMap3D(insideMask), capValue);

%% Plot 3D map 

%%% PLot 3D map w. original turbo colormap
% figure;
% surf(thicknessMap3D_filled, 'EdgeColor','none'); colormap(flipud(turbo)); colorbar;
% axis equal; view(135,25);
% xlabel('X'); ylabel('Y'); zlabel('Thickness (nm)');
% set(gca,'ZDir','reverse'); set(gca,'XDir','reverse'); 
% title('3D thickness map');

% Overlay original colors on thicknessMap_3D_filled
if size(img,1) ~= size(thicknessMap3D_filled,1) || size(img,2) ~= size(thicknessMap3D_filled,2)
    imgResized = imresize(img, [size(thicknessMap3D_filled,1), size(thicknessMap3D_filled,2)]);
else
    imgResized = img;
end

imgRGB = double(imgResized) / 255;

% Plot 3D thickness map with original image colors
figure(2);
set(gcf, 'Units','normalized', 'Position',[0.55 0.55 0.3 0.3]);
surf(thicknessMap3D_filled, 'CData', imgRGB, ...        
             'FaceColor', 'texturemap', 'EdgeColor', 'none');
axis equal;
view(135,25);
xlabel('X'); ylabel('Y'); zlabel('Thickness (nm)');
set(gca,'ZDir','reverse'); 
set(gca,'XDir','reverse'); 
title('3D thickness map with image colors');
colorbar off;  % Optional, since color comes from the image

% Timing
elapsedTime = toc;  
fprintf('thickness3Dv5 finished in %.2f seconds (%.2f minutes)\n', ...
        elapsedTime, elapsedTime/60);
end
