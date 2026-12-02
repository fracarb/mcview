function field = prepareVectorField( ...
        uData, vData, xCoordinate, yCoordinate, maximumAcross)
%PREPAREVECTORFIELD Orient and decimate a vector field for QUIVER.

    if nargin < 5 || isempty(maximumAcross)
        maximumAcross = 20;
    end
    if ~isequal(size(uData), size(vData)) || ndims(uData) > 2
        error('mcview:IncompatibleVectorGrid', ...
            'The U and V components must use the same two-dimensional grid.');
    end
    [xCount, yCount] = size(uData);
    if xCount == 0 || yCount == 0
        field = emptyField();
        return;
    end
    maximumAcross = max(2, round(double(maximumAcross)));
    step = max(1, ceil(max(xCount, yCount) / maximumAcross));
    xIndices = unique([1:step:xCount, xCount]);
    yIndices = unique([1:step:yCount, yCount]);

    sampledU = double(uData(xIndices, yIndices))';
    sampledV = double(vData(xIndices, yIndices))';
    if isvector(xCoordinate) && isvector(yCoordinate)
        if numel(xCoordinate) ~= xCount || numel(yCoordinate) ~= yCount
            error('mcview:IncompatibleVectorGrid', ...
                'Vector coordinates must match the component grid size.');
        end
        sampledX = double(xCoordinate(xIndices));
        sampledY = double(yCoordinate(yIndices));
        [plotX, plotY] = meshgrid(sampledX(:)', sampledY(:));
    else
        if ~isequal(size(xCoordinate), [xCount, yCount]) || ...
                ~isequal(size(yCoordinate), [xCount, yCount])
            error('mcview:IncompatibleVectorGrid', ...
                'Curvilinear vector coordinates must match the component grid.');
        end
        plotX = double(xCoordinate(xIndices, yIndices))';
        plotY = double(yCoordinate(xIndices, yIndices))';
    end
    valid = isfinite(plotX) & isfinite(plotY) & ...
        isfinite(sampledU) & isfinite(sampledV);
    sampledU(~valid) = NaN;
    sampledV(~valid) = NaN;
    field = struct('x', plotX, 'y', plotY, ...
        'u', sampledU, 'v', sampledV, ...
        'xIndices', xIndices, 'yIndices', yIndices);
end

function field = emptyField()
    field = struct('x', [], 'y', [], 'u', [], 'v', [], ...
        'xIndices', [], 'yIndices', []);
end
