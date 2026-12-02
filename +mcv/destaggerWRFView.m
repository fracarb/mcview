function [data, xCoordinate, yCoordinate, axesInfo, stagger] = ...
        destaggerWRFView(data, xCoordinate, yCoordinate, axesInfo, ...
        variableInfo, xDimension, yDimension, varargin)
%DESTAGGERWRFVIEW Move displayed WRF staggered axes onto mass points.

    stagger = struct('x', isStaggeredDimension(variableInfo, xDimension), ...
        'y', isStaggeredDimension(variableInfo, yDimension));
    if stagger.x || stagger.y
        [data, xCoordinate, yCoordinate, axesInfo] = mcv.destaggerSlice( ...
            data, xCoordinate, yCoordinate, axesInfo, stagger);
        if numel(varargin) >= 3
            [xCoordinate, yCoordinate, axesInfo] = ...
                mcv.readWRFMassCoordinates(varargin{1}, varargin{2}, ...
                variableInfo, xDimension, yDimension, varargin{3}, ...
                data, xCoordinate, yCoordinate, axesInfo);
        end
    end
end

function result = isStaggeredDimension(variableInfo, dimension)
    result = false;
    if dimension <= 0 || ~isfield(variableInfo, 'Dimensions') || ...
            dimension > numel(variableInfo.Dimensions)
        return;
    end
    name = lower(variableInfo.Dimensions(dimension).Name);
    result = length(name) > 5 && strcmp(name(end - 4:end), '_stag');
end
