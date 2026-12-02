function [interpolatedData, interpolatedX, interpolatedY, applied] = ...
        bilinearDisplayGrid(data, xCoordinate, yCoordinate, maximumPixels)
%BILINEARDISPLAYGRID Resample a 2D grid for bilinear rendering.
%   Resampling is performed in index space, so it supports both rectilinear
%   axes and 2D curvilinear coordinates without Image Processing Toolbox.

    if nargin < 4 || isempty(maximumPixels)
        maximumPixels = 2000000;
    end
    interpolatedData = double(data);
    interpolatedX = double(xCoordinate);
    interpolatedY = double(yCoordinate);
    applied = false;

    [rowCount, columnCount] = size(interpolatedData);
    if rowCount < 2 || columnCount < 2
        return;
    end
    factor = min(4, sqrt(double(maximumPixels) ./ ...
        double(numel(interpolatedData))));
    if ~isfinite(factor) || factor <= 1.05
        return;
    end

    queryColumns = linspace(1, columnCount, ...
        round((columnCount - 1) * factor) + 1);
    queryRows = linspace(1, rowCount, ...
        round((rowCount - 1) * factor) + 1);
    [queryX, queryY] = meshgrid(queryColumns, queryRows);
    interpolatedData = interp2(1:columnCount, 1:rowCount, ...
        interpolatedData, queryX, queryY, 'linear');

    if isvector(xCoordinate) && isvector(yCoordinate)
        if numel(xCoordinate) ~= columnCount || numel(yCoordinate) ~= rowCount
            error('mcview:CoordinateSizeMismatch', ...
                'Coordinate vectors must match the displayed data size.');
        end
        interpolatedX = interp1(1:columnCount, ...
            double(xCoordinate(:))', queryColumns, 'linear');
        interpolatedY = interp1(1:rowCount, ...
            double(yCoordinate(:))', queryRows, 'linear');
    else
        if ~isequal(size(xCoordinate), [rowCount, columnCount]) || ...
                ~isequal(size(yCoordinate), [rowCount, columnCount])
            error('mcview:CoordinateSizeMismatch', ...
                'Curvilinear coordinates must match the displayed data size.');
        end
        interpolatedX = interp2(1:columnCount, 1:rowCount, ...
            double(xCoordinate), queryX, queryY, 'linear');
        interpolatedY = interp2(1:columnCount, 1:rowCount, ...
            double(yCoordinate), queryX, queryY, 'linear');
    end
    applied = true;
end
