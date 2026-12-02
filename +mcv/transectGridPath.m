function path = transectGridPath( ...
        xCoordinate, yCoordinate, vertexX, vertexY, geoInfo, axesInfo)
%TRANSECTGRIDPATH Map a freely drawn polyline onto displayed grid cells.

    vertexX = double(vertexX(:));
    vertexY = double(vertexY(:));
    if numel(vertexX) < 2 || numel(vertexX) ~= numel(vertexY) || ...
            any(~isfinite(vertexX)) || any(~isfinite(vertexY))
        error('mcview:InvalidTransect', ...
            'A transect requires at least two finite vertices.');
    end

    vectorGrid = isvector(xCoordinate) && isvector(yCoordinate);
    if vectorGrid
        xCoordinate = double(xCoordinate(:));
        yCoordinate = double(yCoordinate(:));
        gridSize = [numel(xCoordinate), numel(yCoordinate)];
    else
        if ~isequal(size(xCoordinate), size(yCoordinate)) || ...
                ndims(xCoordinate) > 2
            error('mcview:CoordinateSizeMismatch', ...
                'Transect coordinates must describe one two-dimensional grid.');
        end
        xCoordinate = double(xCoordinate);
        yCoordinate = double(yCoordinate);
        gridSize = size(xCoordinate);
    end

    gridSpacing = characteristicSpacing(xCoordinate, yCoordinate, vectorGrid);
    [sampleX, sampleY] = samplePolyline( ...
        vertexX, vertexY, gridSpacing, 5000);
    if vectorGrid
        [xIndices, yIndices] = nearestVectorCells( ...
            xCoordinate, yCoordinate, sampleX, sampleY);
        selectedX = xCoordinate(xIndices);
        selectedY = yCoordinate(yIndices);
    else
        [xIndices, yIndices] = nearestCurvilinearCells( ...
            xCoordinate, yCoordinate, sampleX, sampleY);
        linear = sub2ind(gridSize, xIndices, yIndices);
        selectedX = xCoordinate(linear);
        selectedY = yCoordinate(linear);
    end

    keep = [true; diff(xIndices) ~= 0 | diff(yIndices) ~= 0];
    xIndices = xIndices(keep);
    yIndices = yIndices(keep);
    selectedX = selectedX(keep);
    selectedY = selectedY(keep);
    if numel(xIndices) < 2
        error('mcview:TransectTooShort', ...
            'The transect must cross at least two grid cells.');
    end
    [distance, distanceUnits] = pathDistance( ...
        selectedX, selectedY, geoInfo, axesInfo);

    path = struct('xIndices', xIndices(:), 'yIndices', yIndices(:), ...
        'x', selectedX(:), 'y', selectedY(:), ...
        'distance', distance(:), 'distanceUnits', distanceUnits, ...
        'vertexX', vertexX, 'vertexY', vertexY, 'gridSize', gridSize);
end

function spacing = characteristicSpacing(xCoordinate, yCoordinate, vectorGrid)
    if vectorGrid
        candidates = [positiveDifferences(xCoordinate); ...
            positiveDifferences(yCoordinate)];
    else
        first = hypot(diff(xCoordinate, 1, 1), diff(yCoordinate, 1, 1));
        second = hypot(diff(xCoordinate, 1, 2), diff(yCoordinate, 1, 2));
        candidates = [first(:); second(:)];
        candidates = candidates(isfinite(candidates) & candidates > 0);
    end
    if isempty(candidates)
        spacing = 1;
    else
        spacing = median(candidates);
    end
end

function values = positiveDifferences(values)
    values = abs(diff(double(values(:))));
    values = values(isfinite(values) & values > 0);
end

function [sampleX, sampleY] = samplePolyline(vertexX, vertexY, spacing, maximum)
    segmentLength = hypot(diff(vertexX), diff(vertexY));
    totalLength = sum(segmentLength);
    if ~isfinite(spacing) || spacing <= 0
        spacing = max(totalLength ./ 100, eps);
    end
    targetStep = max(spacing .* 0.45, eps);
    requested = max(2, sum(max(1, ceil(segmentLength ./ targetStep))) + 1);
    scale = max(1, requested ./ maximum);
    sampleX = [];
    sampleY = [];
    for segment = 1:numel(segmentLength)
        count = max(1, ceil(segmentLength(segment) ./ (targetStep .* scale)));
        fraction = linspace(0, 1, count + 1)';
        if segment > 1, fraction(1) = []; end
        sampleX = [sampleX; vertexX(segment) + ... %#ok<AGROW>
            fraction .* (vertexX(segment + 1) - vertexX(segment))];
        sampleY = [sampleY; vertexY(segment) + ... %#ok<AGROW>
            fraction .* (vertexY(segment + 1) - vertexY(segment))];
    end
end

function [xIndices, yIndices] = nearestVectorCells(x, y, sampleX, sampleY)
    xIndices = zeros(numel(sampleX), 1);
    yIndices = zeros(numel(sampleY), 1);
    for index = 1:numel(sampleX)
        [~, xIndices(index)] = min(abs(x - sampleX(index)));
        [~, yIndices(index)] = min(abs(y - sampleY(index)));
    end
end

function [xIndices, yIndices] = nearestCurvilinearCells( ...
        xGrid, yGrid, sampleX, sampleY)
    [xCount, yCount] = size(xGrid);
    maximumCandidates = 40000;
    stride = max(1, ceil(sqrt(numel(xGrid) ./ maximumCandidates)));
    coarseX = unique([1:stride:xCount, xCount]);
    coarseY = unique([1:stride:yCount, yCount]);
    coarseGridX = xGrid(coarseX, coarseY);
    coarseGridY = yGrid(coarseX, coarseY);
    xIndices = zeros(numel(sampleX), 1);
    yIndices = zeros(numel(sampleY), 1);
    for index = 1:numel(sampleX)
        distance = (coarseGridX - sampleX(index)) .^ 2 + ...
            (coarseGridY - sampleY(index)) .^ 2;
        distance(~isfinite(distance)) = Inf;
        [~, coarseLinear] = min(distance(:));
        [coarseRow, coarseColumn] = ind2sub(size(distance), coarseLinear);
        centerX = coarseX(coarseRow);
        centerY = coarseY(coarseColumn);
        rows = max(1, centerX - stride):min(xCount, centerX + stride);
        columns = max(1, centerY - stride):min(yCount, centerY + stride);
        localX = xGrid(rows, columns);
        localY = yGrid(rows, columns);
        localDistance = (localX - sampleX(index)) .^ 2 + ...
            (localY - sampleY(index)) .^ 2;
        localDistance(~isfinite(localDistance)) = Inf;
        [~, localLinear] = min(localDistance(:));
        [localRow, localColumn] = ind2sub(size(localDistance), localLinear);
        xIndices(index) = rows(localRow);
        yIndices(index) = columns(localColumn);
    end
end

function [distance, units] = pathDistance(x, y, geoInfo, axesInfo)
    geographic = isstruct(geoInfo) && isfield(geoInfo, 'isGeographic') && ...
        geoInfo.isGeographic;
    projected = geographic && isfield(geoInfo, 'isProjected') && ...
        geoInfo.isProjected;
    projectionName = '';
    if isstruct(geoInfo) && isfield(geoInfo, 'projection')
        projectionName = geoInfo.projection;
    end
    if geographic && ~projected
        swapped = isfield(geoInfo, 'axesSwapped') && geoInfo.axesSwapped;
        if swapped
            longitude = y;
            latitude = x;
        else
            longitude = x;
            latitude = y;
        end
        segment = greatCircleDistance(longitude, latitude);
        units = 'km';
    else
        segment = hypot(diff(x), diff(y));
        units = commonAxisUnits(axesInfo);
        if isempty(units)
            if projected && ~strcmp(projectionName, 'rotated_latitude_longitude')
                units = 'km';
            else
                units = 'grid units';
            end
        end
    end
    distance = [0; cumsum(segment(:))];
end

function distance = greatCircleDistance(longitude, latitude)
    radius = 6371.0;
    longitude = double(longitude(:)) .* pi ./ 180;
    latitude = double(latitude(:)) .* pi ./ 180;
    deltaLongitude = mod(diff(longitude) + pi, 2 .* pi) - pi;
    deltaLatitude = diff(latitude);
    a = sin(deltaLatitude ./ 2) .^ 2 + cos(latitude(1:end - 1)) .* ...
        cos(latitude(2:end)) .* sin(deltaLongitude ./ 2) .^ 2;
    a = max(0, min(1, a));
    distance = 2 .* radius .* atan2(sqrt(a), sqrt(1 - a));
end

function units = commonAxisUnits(axesInfo)
    units = '';
    if ~isstruct(axesInfo) || ~isfield(axesInfo, 'x') || ...
            ~isfield(axesInfo, 'y') || isempty(axesInfo.x) || isempty(axesInfo.y)
        return;
    end
    xUnits = textField(axesInfo.x, 'units');
    yUnits = textField(axesInfo.y, 'units');
    if strcmpi(strtrim(xUnits), strtrim(yUnits)), units = xUnits; end
end

function value = textField(info, name)
    value = '';
    if isstruct(info) && isfield(info, name) && ~isempty(info.(name))
        value = info.(name);
        if isnumeric(value), value = num2str(value); end
        if iscell(value), value = value{1}; end
        value = char(value);
    end
end
