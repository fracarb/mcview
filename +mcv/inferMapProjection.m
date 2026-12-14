function projection = inferMapProjection(longitude, latitude, axesInfo)
%INFERMAPPROJECTION Recover a conservative projection from a WRF lon/lat grid.
%   Some NCO workflows retain XLONG/XLAT but discard the WRF global map
%   attributes. A polar WRF grid can still be identified because its
%   longitude/latitude coordinates become a uniformly spaced rectangular
%   grid after polar-stereographic projection.

    projection = emptyProjection();
    if nargin < 3 || ~isWRFCoordinatePair(axesInfo) || ...
            ~isequal(size(longitude), size(latitude)) || ...
            ndims(longitude) ~= 2 || any(size(longitude) < 3)
        return;
    end

    longitude = double(longitude);
    latitude = double(latitude);
    valid = isfinite(longitude) & isfinite(latitude) & ...
        abs(longitude) <= 360 & abs(latitude) <= 90;
    if sum(valid(:)) < 0.9 .* numel(valid)
        return;
    end
    finiteLatitude = latitude(valid);
    finiteLongitude = longitude(valid);

    % Limit inference to unmistakably polar domains. This prevents a
    % regional curvilinear grid from being assigned a projection merely
    % because it is almost rectangular over a small area.
    if max(abs(finiteLatitude)) < 80 || ...
            finiteAngularSpan(finiteLongitude) < 120
        return;
    end

    hemisphere = sign(median(finiteLatitude));
    if hemisphere == 0
        return;
    end
    centerLatitude = gridCenterValue(latitude);
    if ~isfinite(centerLatitude) || sign(centerLatitude) ~= hemisphere
        centerLatitude = median(finiteLatitude);
    end

    candidate = emptyProjection();
    candidate.kind = 'polar_stereographic';
    candidate.name = 'Inferred WRF polar stereographic';
    candidate.source = 'inferred';
    candidate.canProject = true;
    candidate.isProjected = true;
    candidate.earthRadius = 6370000;
    candidate.latitudeOfOrigin = 90 .* hemisphere;
    candidate.standardParallel = min(89.999, max(1, abs(centerLatitude)));
    candidate.centralLongitude = 0;

    % With central longitude zero, the mean west-east grid vector gives the
    % rotation needed to align the inferred projection with the WRF axes.
    [initialX, initialY] = mcv.projectMapCoordinates( ...
        longitude, latitude, candidate);
    deltaX = diff(initialX, 1, 1);
    deltaY = diff(initialY, 1, 1);
    stepValid = isfinite(deltaX) & isfinite(deltaY);
    if sum(stepValid(:)) < 2
        return;
    end
    eastX = median(deltaX(stepValid));
    eastY = median(deltaY(stepValid));
    if hypot(eastX, eastY) <= eps
        return;
    end
    candidate.centralLongitude = wrapDegrees(hemisphere .* ...
        atan2(eastY, eastX) .* 180 ./ pi);

    [projectedX, projectedY] = mcv.projectMapCoordinates( ...
        longitude, latitude, candidate);
    if rectangularGridScore(projectedX, projectedY) <= 0.02
        projection = candidate;
    end
end

function result = isWRFCoordinatePair(axesInfo)
    result = false;
    if ~isstruct(axesInfo) || ~isfield(axesInfo, 'x') || ...
            ~isfield(axesInfo, 'y') || isempty(axesInfo.x) || ...
            isempty(axesInfo.y)
        return;
    end
    xName = lower(textField(axesInfo.x, 'name'));
    yName = lower(textField(axesInfo.y, 'name'));
    longitudeNames = {'xlong', 'xlon', 'xlong_u', 'xlon_u', ...
        'xlong_v', 'xlon_v'};
    latitudeNames = {'xlat', 'xlat_u', 'xlat_v'};
    result = any(strcmp(xName, longitudeNames)) && ...
        any(strcmp(yName, latitudeNames));
end

function score = rectangularGridScore(x, y)
    xVector = median(x, 2);
    yVector = median(y, 1);
    xModel = repmat(xVector, 1, size(x, 2));
    yModel = repmat(yVector, size(y, 1), 1);
    residual = hypot(x - xModel, y - yModel);
    residual = residual(isfinite(residual));
    xSteps = diff(xVector);
    ySteps = diff(yVector(:));
    steps = [abs(xSteps(isfinite(xSteps))); abs(ySteps(isfinite(ySteps)))];
    steps = steps(steps > eps);
    if isempty(residual) || isempty(steps)
        score = Inf;
        return;
    end
    typicalStep = median(steps);
    residualScore = sqrt(mean(residual .^ 2)) ./ typicalStep;
    spacingScore = max(relativeSpread(xSteps), relativeSpread(ySteps));
    score = max(residualScore, spacingScore);
end

function value = relativeSpread(steps)
    steps = double(steps(:));
    steps = steps(isfinite(steps));
    typical = median(abs(steps));
    if isempty(steps) || typical <= eps
        value = Inf;
    else
        value = std(steps) ./ typical;
    end
end

function value = gridCenterValue(grid)
    rowCount = size(grid, 1);
    columnCount = size(grid, 2);
    rows = unique([floor((rowCount + 1) ./ 2), ceil((rowCount + 1) ./ 2)]);
    columns = unique([floor((columnCount + 1) ./ 2), ...
        ceil((columnCount + 1) ./ 2)]);
    values = grid(rows, columns);
    values = values(isfinite(values));
    if isempty(values), value = NaN; else, value = mean(values); end
end

function span = finiteAngularSpan(longitude)
    longitude = double(longitude(:));
    longitude = longitude(isfinite(longitude));
    if isempty(longitude)
        span = 0;
        return;
    end
    wrapped = mod(longitude + 180, 360) - 180;
    span = max(wrapped) - min(wrapped);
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

function value = wrapDegrees(value)
    value = mod(value + 180, 360) - 180;
end

function projection = emptyProjection()
    projection = struct( ...
        'kind', 'none', ...
        'name', 'No map projection', ...
        'source', 'none', ...
        'mappingVariable', '', ...
        'canProject', false, ...
        'isProjected', false, ...
        'earthRadius', 6371000, ...
        'centralLongitude', 0, ...
        'latitudeOfOrigin', 0, ...
        'standardParallel', 0, ...
        'scaleFactor', NaN, ...
        'falseEasting', 0, ...
        'falseNorthing', 0, ...
        'gridNorthPoleLatitude', 90, ...
        'gridNorthPoleLongitude', 180, ...
        'northPoleGridLongitude', 0);
end
