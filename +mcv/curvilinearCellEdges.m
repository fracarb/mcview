function [edgeX, edgeY, edgeData] = ...
        curvilinearCellEdges(centerX, centerY, centerData)
%CURVILINEARCELLEDGES Convert curvilinear cell centers to surface corners.
%   A flat-shaded surface treats X/Y values as vertices. NetCDF coordinates
%   normally identify cell centers, so using them directly moves every
%   colored cell by about half a grid interval and drops the last row/column.

    if ~isequal(size(centerX), size(centerY)) || ...
            ~isequal(size(centerX), size(centerData)) || ndims(centerX) > 2
        error('mcview:CoordinateSizeMismatch', ...
            'Curvilinear coordinates and data must have matching sizes.');
    end
    edgeX = centerToEdges(double(centerX));
    edgeY = centerToEdges(double(centerY));
    edgeData = zeros(size(edgeX));
    edgeData(1:size(centerData, 1), 1:size(centerData, 2)) = ...
        double(centerData);
    edgeData(end, 1:end - 1) = edgeData(end - 1, 1:end - 1);
    edgeData(1:end - 1, end) = edgeData(1:end - 1, end - 1);
    edgeData(end, end) = edgeData(end - 1, end - 1);
end

function edges = centerToEdges(centers)
    [rowCount, columnCount] = size(centers);
    padded = zeros(rowCount + 2, columnCount + 2);
    padded(2:end - 1, 2:end - 1) = centers;
    if rowCount > 1
        padded(1, 2:end - 1) = 2 .* centers(1, :) - centers(2, :);
        padded(end, 2:end - 1) = ...
            2 .* centers(end, :) - centers(end - 1, :);
    else
        padded(1, 2:end - 1) = centers;
        padded(end, 2:end - 1) = centers;
    end
    if columnCount > 1
        padded(:, 1) = 2 .* padded(:, 2) - padded(:, 3);
        padded(:, end) = 2 .* padded(:, end - 1) - padded(:, end - 2);
    else
        padded(:, 1) = padded(:, 2);
        padded(:, end) = padded(:, 2);
    end
    edges = 0.25 .* (padded(1:end - 1, 1:end - 1) + ...
        padded(2:end, 1:end - 1) + padded(1:end - 1, 2:end) + ...
        padded(2:end, 2:end));
end
