function [data, xCoordinate, yCoordinate, axesInfo] = destaggerSlice( ...
        data, xCoordinate, yCoordinate, axesInfo, stagger)
%DESTAGGERSLICE Average WRF face values and coordinates onto mass points.

    originalSize = size2d(data);
    if stagger.x
        data = averageDimension(data, 1);
        xCoordinate = destaggerCoordinate(xCoordinate, 1, 1, originalSize);
        yCoordinate = destaggerCoordinate(yCoordinate, 2, 1, originalSize);
        axesInfo = destaggerAxesInfo(axesInfo, 1, originalSize);
        originalSize = size2d(data);
    end
    if stagger.y
        data = averageDimension(data, 2);
        xCoordinate = destaggerCoordinate(xCoordinate, 1, 2, originalSize);
        yCoordinate = destaggerCoordinate(yCoordinate, 2, 2, originalSize);
        axesInfo = destaggerAxesInfo(axesInfo, 2, originalSize);
    end
end

function result = averageDimension(value, dimension)
    if dimension == 1
        if size(value, 1) < 2
            error('mcview:IncompatibleVectorGrid', ...
                'Cannot destagger a one-element X dimension.');
        end
        result = 0.5 .* (value(1:end - 1, :) + value(2:end, :));
    else
        if size(value, 2) < 2
            error('mcview:IncompatibleVectorGrid', ...
                'Cannot destagger a one-element Y dimension.');
        end
        result = 0.5 .* (value(:, 1:end - 1) + value(:, 2:end));
    end
end

function coordinate = destaggerCoordinate( ...
        coordinate, coordinateDimension, staggerDimension, dataSize)
    if isempty(coordinate), return; end
    if isvector(coordinate)
        if coordinateDimension == staggerDimension && ...
                numel(coordinate) == dataSize(staggerDimension)
            coordinate = 0.5 .* ( ...
                coordinate(1:end - 1) + coordinate(2:end));
        end
        return;
    end
    if isequal(size(coordinate), dataSize)
        coordinate = averageDimension(coordinate, staggerDimension);
    end
end

function axesInfo = destaggerAxesInfo(axesInfo, dimension, dataSize)
    if isempty(axesInfo), return; end
    names = {'x', 'y'};
    for nameIndex = 1:numel(names)
        name = names{nameIndex};
        if ~isfield(axesInfo, name) || isempty(axesInfo.(name)), continue; end
        coordinateDimension = nameIndex;
        if isfield(axesInfo.(name), 'values')
            axesInfo.(name).values = destaggerCoordinate( ...
                axesInfo.(name).values, coordinateDimension, dimension, dataSize);
        end
        if isfield(axesInfo.(name), 'plotValues')
            axesInfo.(name).plotValues = destaggerCoordinate( ...
                axesInfo.(name).plotValues, coordinateDimension, dimension, dataSize);
        end
    end
    if isfield(axesInfo, 'native') && isstruct(axesInfo.native)
        if isfield(axesInfo.native, 'x')
            axesInfo.native.x = destaggerCoordinate( ...
                axesInfo.native.x, 1, dimension, dataSize);
        end
        if isfield(axesInfo.native, 'y')
            axesInfo.native.y = destaggerCoordinate( ...
                axesInfo.native.y, 2, dimension, dataSize);
        end
        if isfield(axesInfo.native, 'axesInfo')
            axesInfo.native.axesInfo = destaggerAxesInfo( ...
                axesInfo.native.axesInfo, dimension, dataSize);
        end
    end
end

function dimensions = size2d(value)
    dimensions = [size(value, 1), size(value, 2)];
end
