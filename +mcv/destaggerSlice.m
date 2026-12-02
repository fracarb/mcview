function [data, xCoordinate, yCoordinate, axesInfo] = destaggerSlice( ...
        data, xCoordinate, yCoordinate, axesInfo, stagger)
%DESTAGGERSLICE Average WRF face values and coordinates onto mass points.

    originalSize = size2d(data);
    if stagger.x
        data = averageDimension(data, 1);
        xCoordinate = destaggerCoordinate(xCoordinate, 1, 1, originalSize, ...
            isLongitudeAxis(axesInfo, 'x'));
        yCoordinate = destaggerCoordinate(yCoordinate, 2, 1, originalSize, ...
            isLongitudeAxis(axesInfo, 'y'));
        axesInfo = destaggerAxesInfo(axesInfo, 1, originalSize);
        originalSize = size2d(data);
    end
    if stagger.y
        data = averageDimension(data, 2);
        xCoordinate = destaggerCoordinate(xCoordinate, 1, 2, originalSize, ...
            isLongitudeAxis(axesInfo, 'x'));
        yCoordinate = destaggerCoordinate(yCoordinate, 2, 2, originalSize, ...
            isLongitudeAxis(axesInfo, 'y'));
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
        coordinate, coordinateDimension, staggerDimension, dataSize, circular)
    if nargin < 5, circular = false; end
    if isempty(coordinate), return; end
    if isvector(coordinate)
        if coordinateDimension == staggerDimension && ...
                numel(coordinate) == dataSize(staggerDimension)
            coordinate = averageCoordinate( ...
                coordinate(1:end - 1), coordinate(2:end), circular);
        end
        return;
    end
    if isequal(size(coordinate), dataSize)
        if staggerDimension == 1
            coordinate = averageCoordinate(coordinate(1:end - 1, :), ...
                coordinate(2:end, :), circular);
        else
            coordinate = averageCoordinate(coordinate(:, 1:end - 1), ...
                coordinate(:, 2:end), circular);
        end
    end
end

function result = averageCoordinate(first, second, circular)
    if circular
        delta = mod(second - first + 180, 360) - 180;
        result = first + 0.5 .* delta;
        result = mod(result + 180, 360) - 180;
    else
        result = 0.5 .* (first + second);
    end
end

function axesInfo = destaggerAxesInfo(axesInfo, dimension, dataSize)
    if isempty(axesInfo), return; end
    names = {'x', 'y'};
    for nameIndex = 1:numel(names)
        name = names{nameIndex};
        if ~isfield(axesInfo, name) || isempty(axesInfo.(name)), continue; end
        coordinateDimension = nameIndex;
        circular = isLongitudeAxis(axesInfo, name);
        if isfield(axesInfo.(name), 'values')
            axesInfo.(name).values = destaggerCoordinate( ...
                axesInfo.(name).values, coordinateDimension, dimension, ...
                dataSize, circular);
        end
        if isfield(axesInfo.(name), 'plotValues')
            axesInfo.(name).plotValues = destaggerCoordinate( ...
                axesInfo.(name).plotValues, coordinateDimension, dimension, ...
                dataSize, circular);
        end
    end
    if isfield(axesInfo, 'native') && isstruct(axesInfo.native)
        if isfield(axesInfo.native, 'x')
            axesInfo.native.x = destaggerCoordinate( ...
                axesInfo.native.x, 1, dimension, dataSize, false);
        end
        if isfield(axesInfo.native, 'y')
            axesInfo.native.y = destaggerCoordinate( ...
                axesInfo.native.y, 2, dimension, dataSize, false);
        end
        if isfield(axesInfo.native, 'axesInfo')
            axesInfo.native.axesInfo = destaggerAxesInfo( ...
                axesInfo.native.axesInfo, dimension, dataSize);
        end
    end
end

function result = isLongitudeAxis(axesInfo, name)
    result = false;
    if ~isstruct(axesInfo) || ~isfield(axesInfo, name) || ...
            isempty(axesInfo.(name))
        return;
    end
    info = axesInfo.(name);
    standardName = lower(textField(info, 'standardName'));
    units = lower(textField(info, 'units'));
    axisName = lower(textField(info, 'name'));
    result = strcmp(standardName, 'longitude') || ...
        ~isempty(strfind(units, 'degree_east')) || ... %#ok<STREMP>
        any(strcmp(axisName, {'lon', 'longitude', 'xlon', 'xlong', ...
        'xlon_u', 'xlong_u', 'xlon_v', 'xlong_v'}));
end

function value = textField(info, name)
    if isstruct(info) && isfield(info, name) && ~isempty(info.(name))
        value = info.(name);
        if isnumeric(value), value = num2str(value); end
        if iscell(value), value = value{1}; end
        value = char(value);
    else
        value = '';
    end
end

function dimensions = size2d(value)
    dimensions = [size(value, 1), size(value, 2)];
end
