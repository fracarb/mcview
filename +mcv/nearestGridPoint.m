function [xIndex, yIndex] = nearestGridPoint( ...
        xCoordinate, yCoordinate, xValue, yValue)
%NEARESTGRIDPOINT Find the nearest displayed cell on regular or curved grids.
%   For large curvilinear grids a coarse search followed by a local exact
%   search keeps pointer-motion callbacks responsive.

    xIndex = [];
    yIndex = [];
    if ~isfinite(xValue) || ~isfinite(yValue) || ...
            isempty(xCoordinate) || isempty(yCoordinate)
        return;
    end

    if isvector(xCoordinate) && isvector(yCoordinate)
        xDistance = abs(double(xCoordinate(:)) - double(xValue));
        yDistance = abs(double(yCoordinate(:)) - double(yValue));
        xDistance(~isfinite(xDistance)) = Inf;
        yDistance(~isfinite(yDistance)) = Inf;
        [minimumX, xIndex] = min(xDistance);
        [minimumY, yIndex] = min(yDistance);
        if ~isfinite(minimumX) || ~isfinite(minimumY)
            xIndex = [];
            yIndex = [];
        end
        return;
    end

    if ~isequal(size(xCoordinate), size(yCoordinate)) || ...
            ndims(xCoordinate) ~= 2
        error('mcview:CoordinateSizeMismatch', ...
            'Curvilinear X and Y coordinates must have matching 2D sizes.');
    end

    rowCount = size(xCoordinate, 1);
    columnCount = size(xCoordinate, 2);
    rowStep = max(1, ceil(rowCount ./ 100));
    columnStep = max(1, ceil(columnCount ./ 100));
    coarseRows = unique([1:rowStep:rowCount, rowCount]);
    coarseColumns = unique([1:columnStep:columnCount, columnCount]);
    coarseX = double(xCoordinate(coarseRows, coarseColumns));
    coarseY = double(yCoordinate(coarseRows, coarseColumns));
    coarseDistance = (coarseX - double(xValue)) .^ 2 + ...
        (coarseY - double(yValue)) .^ 2;
    coarseDistance(~isfinite(coarseDistance)) = Inf;
    [minimumDistance, linearIndex] = min(coarseDistance(:));
    if ~isfinite(minimumDistance)
        return;
    end
    [coarseRow, coarseColumn] = ind2sub(size(coarseDistance), linearIndex);
    centerRow = coarseRows(coarseRow);
    centerColumn = coarseColumns(coarseColumn);
    localRows = max(1, centerRow - rowStep): ...
        min(rowCount, centerRow + rowStep);
    localColumns = max(1, centerColumn - columnStep): ...
        min(columnCount, centerColumn + columnStep);
    localX = double(xCoordinate(localRows, localColumns));
    localY = double(yCoordinate(localRows, localColumns));
    localDistance = (localX - double(xValue)) .^ 2 + ...
        (localY - double(yValue)) .^ 2;
    localDistance(~isfinite(localDistance)) = Inf;
    [minimumDistance, linearIndex] = min(localDistance(:));
    if ~isfinite(minimumDistance)
        return;
    end
    [localRow, localColumn] = ind2sub(size(localDistance), linearIndex);
    xIndex = localRows(localRow);
    yIndex = localColumns(localColumn);
end
