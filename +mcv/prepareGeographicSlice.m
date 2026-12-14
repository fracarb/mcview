function [data, xCoordinate, yCoordinate, axesInfo, geoInfo] = ...
        prepareGeographicSlice(data, xCoordinate, yCoordinate, axesInfo, ...
        options, datasetInfo, variableInfo)
%PREPAREGEOGRAPHICSLICE Prepara una slice geografica nel sistema richiesto.
%   In modalita' auto usa prima grid_mapping CF, poi gli attributi WRF. Se
%   non trova una proiezione conserva una griglia metrica nativa oppure usa
%   direttamente le coordinate longitude/latitude.

    if nargin < 5 || isempty(options), options = struct(); end
    if nargin < 6, datasetInfo = struct([]); end
    if nargin < 7, variableInfo = struct([]); end
    if ~isfield(options, 'projection'), options.projection = 'auto'; end
    if ~isfield(options, 'wrapLongitude'), options.wrapLongitude = true; end

    geoInfo = defaultGeoInfo(data, xCoordinate, yCoordinate);
    requestedProjection = lower(char(options.projection));
    detectedProjection = mcv.detectMapProjection(datasetInfo, variableInfo);
    [hasGeographicCoordinates, geographicAxesSwapped] = ...
        mcv.isGeographicAxes(axesInfo);
    [hasNativeCoordinates, native] = nativeCoordinates(axesInfo);
    nativeMetric = hasNativeCoordinates && ...
        isMetricPair(native.axesInfo.x, native.axesInfo.y);

    % Una variabile CF puo' avere assi x/y proiettati senza lon/lat 2D.
    [projectedAxes, projectedAxesSwapped] = projectedCoordinatePair(axesInfo);
    if ~hasGeographicCoordinates
        if strcmp(requestedProjection, 'auto') && ...
                detectedProjection.canProject && ...
                detectedProjection.isProjected && projectedAxes
            [xCoordinate, yCoordinate, axesInfo, geoInfo] = ...
                useExistingProjectedAxes(xCoordinate, yCoordinate, axesInfo, ...
                detectedProjection, projectedAxesSwapped, geoInfo);
        else
            geoInfo.isCartesian = true;
            geoInfo.projection = 'cartesian';
            geoInfo.projectionName = 'Cartesian grid';
            geoInfo.xLimits = finiteCoordinateLimits(xCoordinate);
            geoInfo.yLimits = finiteCoordinateLimits(yCoordinate);
        end
        return;
    end

    geoInfo.hasGeographicCoordinates = true;
    geoInfo.axesSwapped = geographicAxesSwapped;
    if geographicAxesSwapped
        longitude = double(yCoordinate);
        latitude = double(xCoordinate);
    else
        longitude = double(xCoordinate);
        latitude = double(yCoordinate);
    end
    geoInfo.longitudeValues = longitude;
    geoInfo.latitudeValues = latitude;

    % NCO subsets of WRF output often keep XLONG/XLAT but omit every global
    % MAP_PROJ attribute. Infer only an unmistakably rectangular polar WRF
    % grid; all other metadata-free grids retain the lon/lat fallback.
    if strcmp(requestedProjection, 'auto') && ...
            ~detectedProjection.canProject
        inferredProjection = mcv.inferMapProjection( ...
            longitude, latitude, axesInfo);
        if inferredProjection.canProject
            detectedProjection = inferredProjection;
        end
    end

    if strcmp(requestedProjection, 'auto') && ...
            nativeMetric && ~detectedProjection.canProject
        xCoordinate = native.x;
        yCoordinate = native.y;
        axesInfo = native.axesInfo;
        geoInfo.isCartesian = true;
        geoInfo.projection = 'cartesian';
        geoInfo.projectionName = 'Native metric grid (projection unknown)';
        geoInfo.xLimits = finiteCoordinateLimits(xCoordinate);
        geoInfo.yLimits = finiteCoordinateLimits(yCoordinate);
        return;
    end

    if strcmp(requestedProjection, 'auto') && detectedProjection.canProject && ...
            detectedProjection.isProjected
        if nativeMetric
            [nativeProjected, nativeSwapped] = ...
                projectedCoordinatePair(native.axesInfo);
        else
            nativeProjected = false;
            nativeSwapped = false;
        end
        if nativeProjected && ...
                ~strcmp(detectedProjection.kind, 'rotated_latitude_longitude')
            [xCoordinate, yCoordinate, axesInfo, geoInfo] = ...
                useExistingProjectedAxes(native.x, native.y, ...
                native.axesInfo, detectedProjection, nativeSwapped, geoInfo);
            geoInfo.hasGeographicCoordinates = true;
            geoInfo.longitudeValues = longitude;
            geoInfo.latitudeValues = latitude;
        else
            [xCoordinate, yCoordinate, axesInfo, geoInfo] = ...
                projectGeographicCoordinates(longitude, latitude, axesInfo, ...
                geographicAxesSwapped, detectedProjection, geoInfo);
        end
        return;
    end

    if strcmp(requestedProjection, 'mercator')
        projection = manualMercatorProjection(longitude, latitude);
        [xCoordinate, yCoordinate, axesInfo, geoInfo] = ...
            projectGeographicCoordinates(longitude, latitude, axesInfo, ...
            geographicAxesSwapped, projection, geoInfo);
        return;
    end

    % Auto senza proiezione, CF latitude_longitude o scelta manuale lon/lat.
    geoInfo.isGeographic = true;
    geoInfo.canShowCoast = true;
    geoInfo.projection = 'equirectangular';
    geoInfo.projectionName = 'Longitude/latitude';
    geoInfo.mapProjection = longitudeLatitudeProjection();
    if options.wrapLongitude
        standardWrapped = mod(longitude + 180, 360) - 180;
        continuousWrapped = continuousLongitude(longitude);
        preserveOrder = finiteSpan(continuousWrapped) + 1e-10 < ...
            0.75 .* finiteSpan(standardWrapped);
        if preserveOrder
            wrapped = continuousWrapped;
        else
            wrapped = standardWrapped;
        end
        if isvector(wrapped)
            if preserveOrder
                order = 1:numel(wrapped);
            else
                [wrapped, order] = sort(wrapped);
            end
            if geographicAxesSwapped
                yCoordinate = wrapped;
                data = data(:, order);
                axesInfo.y.values = yCoordinate;
                axesInfo.y.plotValues = yCoordinate;
                geoInfo.yOrder = order;
            else
                xCoordinate = wrapped;
                data = data(order, :);
                axesInfo.x.values = xCoordinate;
                axesInfo.x.plotValues = xCoordinate;
                geoInfo.xOrder = order;
            end
            geoInfo.longitudeValues = wrapped;
        else
            if geographicAxesSwapped
                yCoordinate = wrapped;
                axesInfo.y.values = wrapped;
                axesInfo.y.plotValues = wrapped;
            else
                xCoordinate = wrapped;
                axesInfo.x.values = wrapped;
                axesInfo.x.plotValues = wrapped;
            end
            geoInfo.longitudeValues = wrapped;
        end
    end
    geoInfo.projectedLatitude = latitude;
    if geographicAxesSwapped
        geoInfo.longitudeOrder = geoInfo.yOrder;
        geoInfo.latitudeOrder = geoInfo.xOrder;
    else
        geoInfo.longitudeOrder = geoInfo.xOrder;
        geoInfo.latitudeOrder = geoInfo.yOrder;
    end
    geoInfo.xLimits = finiteCoordinateLimits(xCoordinate);
    geoInfo.yLimits = finiteCoordinateLimits(yCoordinate);
end

function wrapped = continuousLongitude(longitude)
    wrapped = double(longitude);
    finiteValues = wrapped(isfinite(wrapped));
    if isempty(finiteValues), return; end
    angles = finiteValues .* pi ./ 180;
    center = atan2(mean(sin(angles)), mean(cos(angles))) .* 180 ./ pi;
    wrapped = center + mod(wrapped - center + 180, 360) - 180;
    finiteValues = wrapped(isfinite(wrapped));
    if ~isempty(finiteValues) && min(finiteValues) < -180
        wrapped = wrapped + 360;
    elseif ~isempty(finiteValues) && max(finiteValues) > 360
        wrapped = wrapped - 360;
    end
end

function geoInfo = defaultGeoInfo(data, xCoordinate, yCoordinate)
    geoInfo = struct( ...
        'isGeographic', false, ...
        'hasGeographicCoordinates', false, ...
        'canShowCoast', false, ...
        'isProjected', false, ...
        'isCartesian', false, ...
        'preserveAspect', false, ...
        'projection', 'none', ...
        'projectionName', 'No map projection', ...
        'mapProjection', struct([]), ...
        'coordinateScale', 1, ...
        'axesSwapped', false, ...
        'longitudeValues', [], ...
        'latitudeValues', [], ...
        'projectedLatitude', [], ...
        'xLimits', finiteCoordinateLimits(xCoordinate), ...
        'yLimits', finiteCoordinateLimits(yCoordinate), ...
        'xOrder', 1:max(1, size(data, 1)), ...
        'yOrder', 1:max(1, size(data, 2)), ...
        'longitudeOrder', 1:max(1, size(data, 1)), ...
        'latitudeOrder', 1:max(1, size(data, 2)));
end

function [present, native] = nativeCoordinates(axesInfo)
    present = isstruct(axesInfo) && isfield(axesInfo, 'native') && ...
        isstruct(axesInfo.native) && isfield(axesInfo.native, 'x') && ...
        isfield(axesInfo.native, 'y') && isfield(axesInfo.native, 'axesInfo');
    if present
        native = axesInfo.native;
    else
        native = struct('x', [], 'y', [], ...
            'axesInfo', struct('x', [], 'y', []));
    end
end

function [result, swapped] = projectedCoordinatePair(axesInfo)
    result = false;
    swapped = false;
    if isempty(axesInfo) || ~isfield(axesInfo, 'x') || ...
            ~isfield(axesInfo, 'y') || isempty(axesInfo.x) || isempty(axesInfo.y)
        return;
    end
    xIsX = isProjectionAxis(axesInfo.x, 'x');
    yIsY = isProjectionAxis(axesInfo.y, 'y');
    xIsY = isProjectionAxis(axesInfo.x, 'y');
    yIsX = isProjectionAxis(axesInfo.y, 'x');
    normal = xIsX && yIsY;
    swapped = xIsY && yIsX;
    result = normal || swapped || isMetricPair(axesInfo.x, axesInfo.y);
end

function result = isProjectionAxis(axisInfo, direction)
    standardName = lower(textField(axisInfo, 'standardName'));
    axisName = lower(textField(axisInfo, 'axis'));
    name = lower(textField(axisInfo, 'name'));
    if direction == 'x'
        result = any(strcmp(standardName, ...
            {'projection_x_coordinate', 'grid_longitude'})) || ...
            strcmp(axisName, 'x') || any(strcmp(name, {'x', 'easting'}));
    else
        result = any(strcmp(standardName, ...
            {'projection_y_coordinate', 'grid_latitude'})) || ...
            strcmp(axisName, 'y') || any(strcmp(name, {'y', 'northing'}));
    end
end

function result = isMetricPair(xInfo, yInfo)
    result = isMetricAxis(xInfo) && isMetricAxis(yInfo);
end

function result = isMetricAxis(axisInfo)
    if isempty(axisInfo), result = false; return; end
    units = lower(strtrim(textField(axisInfo, 'units')));
    standardName = lower(textField(axisInfo, 'standardName'));
    metricUnits = {'m', 'meter', 'meters', 'metre', 'metres', ...
        'km', 'kilometer', 'kilometers', 'kilometre', 'kilometres'};
    result = any(strcmp(units, metricUnits)) || ...
        any(strcmp(standardName, ...
        {'projection_x_coordinate', 'projection_y_coordinate'}));
end

function [xCoordinate, yCoordinate, axesInfo, geoInfo] = ...
        useExistingProjectedAxes(xCoordinate, yCoordinate, axesInfo, ...
        projection, axesSwapped, geoInfo)
    geoInfo.isGeographic = true;
    geoInfo.canShowCoast = true;
    geoInfo.isProjected = true;
    geoInfo.preserveAspect = true;
    geoInfo.projection = projection.kind;
    geoInfo.projectionName = projection.name;
    geoInfo.mapProjection = projection;
    geoInfo.axesSwapped = axesSwapped;
    geoInfo.coordinateScale = projectedAxisScale(axesInfo.x, axesInfo.y);
    geoInfo.xLimits = finiteCoordinateLimits(xCoordinate);
    geoInfo.yLimits = finiteCoordinateLimits(yCoordinate);
end

function scale = projectedAxisScale(xInfo, yInfo)
    xUnits = lower(strtrim(textField(xInfo, 'units')));
    yUnits = lower(strtrim(textField(yInfo, 'units')));
    kilometreUnits = {'km', 'kilometer', 'kilometers', ...
        'kilometre', 'kilometres'};
    if any(strcmp(xUnits, kilometreUnits)) && any(strcmp(yUnits, kilometreUnits))
        scale = 0.001;
    else
        scale = 1;
    end
end

function [xCoordinate, yCoordinate, axesInfo, geoInfo] = ...
        projectGeographicCoordinates(longitude, latitude, axesInfo, ...
        axesSwapped, projection, geoInfo)
    if isvector(longitude) && isvector(latitude)
        if axesSwapped
            [latitude, longitude] = ndgrid(latitude(:), longitude(:));
        else
            [longitude, latitude] = ndgrid(longitude(:), latitude(:));
        end
    end
    [projectionX, projectionY] = mcv.projectMapCoordinates( ...
        longitude, latitude, projection);
    if strcmp(projection.kind, 'rotated_latitude_longitude')
        scale = 1;
        units = 'degrees';
        xName = 'Rotated longitude';
        yName = 'Rotated latitude';
    else
        scale = 0.001;
        units = 'km';
        xName = 'Projection X';
        yName = 'Projection Y';
    end
    projectionX = projectionX .* scale;
    projectionY = projectionY .* scale;
    if axesSwapped
        xCoordinate = projectionY;
        yCoordinate = projectionX;
        axesInfo.x = projectedAxis('projection_y', yName, units, ...
            'projection_y_coordinate', 'Y', xCoordinate);
        axesInfo.y = projectedAxis('projection_x', xName, units, ...
            'projection_x_coordinate', 'X', yCoordinate);
    else
        xCoordinate = projectionX;
        yCoordinate = projectionY;
        axesInfo.x = projectedAxis('projection_x', xName, units, ...
            'projection_x_coordinate', 'X', xCoordinate);
        axesInfo.y = projectedAxis('projection_y', yName, units, ...
            'projection_y_coordinate', 'Y', yCoordinate);
    end

    [vectorX, vectorY, rectilinear] = ...
        rectilinearCoordinates(xCoordinate, yCoordinate);
    if rectilinear
        xCoordinate = vectorX;
        yCoordinate = vectorY;
        axesInfo.x.values = vectorX;
        axesInfo.x.plotValues = vectorX;
        axesInfo.y.values = vectorY;
        axesInfo.y.plotValues = vectorY;
    end

    geoInfo.isGeographic = true;
    geoInfo.canShowCoast = true;
    geoInfo.isProjected = true;
    geoInfo.preserveAspect = true;
    geoInfo.projection = projection.kind;
    geoInfo.projectionName = projection.name;
    geoInfo.mapProjection = projection;
    geoInfo.coordinateScale = scale;
    geoInfo.axesSwapped = axesSwapped;
    geoInfo.projectedLatitude = projectionY;
    geoInfo.xLimits = finiteCoordinateLimits(xCoordinate);
    geoInfo.yLimits = finiteCoordinateLimits(yCoordinate);
    if axesSwapped
        geoInfo.longitudeOrder = geoInfo.yOrder;
        geoInfo.latitudeOrder = geoInfo.xOrder;
    else
        geoInfo.longitudeOrder = geoInfo.xOrder;
        geoInfo.latitudeOrder = geoInfo.yOrder;
    end
end

function info = projectedAxis(name, longName, units, standardName, axisName, values)
    info = struct('name', name, 'longName', longName, 'units', units, ...
        'standardName', standardName, 'axis', axisName, ...
        'calendar', 'standard', 'values', values, 'plotValues', values, ...
        'timeLabels', {{}}, 'isCoordinate', true, 'isTime', false, ...
        'isNonGregorianTime', false);
end

function [xVector, yVector, result] = rectilinearCoordinates(xGrid, yGrid)
    xVector = xGrid;
    yVector = yGrid;
    result = isvector(xGrid) && isvector(yGrid);
    if result || ~isequal(size(xGrid), size(yGrid)) || ndims(xGrid) ~= 2
        return;
    end
    xVector = median(xGrid, 2);
    yVector = median(yGrid, 1);
    xModel = repmat(xVector, 1, size(xGrid, 2));
    yModel = repmat(yVector, size(yGrid, 1), 1);
    span = max([finiteSpan(xGrid), finiteSpan(yGrid), 1]);
    tolerance = max(1e-6, span .* 0.005);
    xError = abs(xGrid - xModel);
    yError = abs(yGrid - yModel);
    errors = [xError(isfinite(xError)); yError(isfinite(yError))];
    result = isempty(errors) || max(errors) <= tolerance;
    if ~result
        xVector = xGrid;
        yVector = yGrid;
    end
end

function span = finiteSpan(values)
    values = double(values(:));
    values = values(isfinite(values));
    if isempty(values), span = 0; else, span = max(values) - min(values); end
end

function projection = manualMercatorProjection(longitude, latitude)
    finiteLongitude = longitude(isfinite(longitude));
    finiteLatitude = latitude(isfinite(latitude));
    if isempty(finiteLongitude), centralLongitude = 0;
    else, centralLongitude = median(finiteLongitude(:)); end
    if isempty(finiteLatitude), originLatitude = 0;
    else, originLatitude = median(finiteLatitude(:)); end
    projection = longitudeLatitudeProjection();
    projection.kind = 'mercator';
    projection.name = 'Mercator';
    projection.source = 'manual';
    projection.isProjected = true;
    projection.centralLongitude = centralLongitude;
    projection.latitudeOfOrigin = originLatitude;
    projection.standardParallel = 0;
end

function projection = longitudeLatitudeProjection()
    projection = struct('kind', 'latitude_longitude', ...
        'name', 'Longitude/latitude', 'source', 'manual', ...
        'mappingVariable', '', 'canProject', true, 'isProjected', false, ...
        'earthRadius', 6371000, 'centralLongitude', 0, ...
        'latitudeOfOrigin', 0, 'standardParallel', 0, 'scaleFactor', NaN, ...
        'falseEasting', 0, 'falseNorthing', 0, ...
        'gridNorthPoleLatitude', 90, ...
        'gridNorthPoleLongitude', 180, ...
        'northPoleGridLongitude', 0);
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

function limits = finiteCoordinateLimits(coordinate)
    values = double(coordinate(:));
    values = values(isfinite(values));
    if isempty(values)
        limits = [];
        return;
    end
    limits = [min(values), max(values)];
    if limits(1) == limits(2)
        padding = max(1, abs(limits(1)) * 0.01);
        limits = limits + [-padding, padding];
    end
end
