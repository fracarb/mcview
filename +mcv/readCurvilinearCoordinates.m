function [xGrid, yGrid, axesInfo, found] = readCurvilinearCoordinates( ...
        source, datasetInfo, variableInfo, xDimension, yDimension, indices)
%READCURVILINEARCOORDINATES Legge lon/lat ausiliarie 2D secondo CF.

    xGrid = [];
    yGrid = [];
    axesInfo = struct('x', [], 'y', []);
    found = false;
    if xDimension == 0 || yDimension == 0, return; end
    xName = variableInfo.Dimensions(xDimension).Name;
    yName = variableInfo.Dimensions(yDimension).Name;
    coordinatesAttribute = mcv.getAttribute(variableInfo, 'coordinates', '');
    if ischar(coordinatesAttribute) && ~isempty(strtrim(coordinatesAttribute))
        tokens = regexp(strtrim(coordinatesAttribute), '\s+', 'split');
    else
        tokens = {};
    end
    longitudeInfo = struct([]);
    latitudeInfo = struct([]);
    for tokenIndex = 1:numel(tokens)
        candidate = mcv.findNamedVariable( ...
            datasetInfo, tokens{tokenIndex}, variableInfo);
        if isempty(candidate) || ~coversGrid(candidate, xName, yName)
            continue;
        end
        if isLongitude(candidate)
            longitudeInfo = candidate;
        elseif isLatitude(candidate)
            latitudeInfo = candidate;
        end
    end
    [longitudeNames, latitudeNames] = preferredGridNames( ...
        variableInfo, xName, yName);
    if isempty(longitudeInfo)
        longitudeInfo = findGridByName(datasetInfo, ...
            longitudeNames, ...
            variableInfo, xName, yName);
    end
    if isempty(latitudeInfo)
        latitudeInfo = findGridByName(datasetInfo, ...
            latitudeNames, ...
            variableInfo, xName, yName);
    end
    if isempty(longitudeInfo) || isempty(latitudeInfo), return; end

    [xGrid, validX] = readGrid(source, longitudeInfo, ...
        variableInfo, xName, yName, indices);
    [yGrid, validY] = readGrid(source, latitudeInfo, ...
        variableInfo, xName, yName, indices);
    if ~validX || ~validY || ~isequal(size(xGrid), size(yGrid)) || ...
            ~validGeographicGrid(xGrid, yGrid)
        xGrid = [];
        yGrid = [];
        return;
    end
    axesInfo.x = coordinateAxisInfo(longitudeInfo, xGrid, 'longitude');
    axesInfo.y = coordinateAxisInfo(latitudeInfo, yGrid, 'latitude');
    found = true;
end

function result = validGeographicGrid(longitude, latitude)
    valid = isfinite(longitude) & isfinite(latitude) & ...
        abs(longitude) <= 360 & abs(latitude) <= 90;
    minimumPoints = min(2, numel(longitude));
    if sum(valid(:)) < minimumPoints
        result = false;
        return;
    end
    longitude = double(longitude(valid));
    latitude = double(latitude(valid));
    longitudeSpan = max(longitude) - min(longitude);
    latitudeSpan = max(latitude) - min(latitude);
    tolerance = 1e-10;
    if size(valid, 1) > 1 && size(valid, 2) > 1
        result = longitudeSpan > tolerance && latitudeSpan > tolerance;
    else
        result = longitudeSpan > tolerance || latitudeSpan > tolerance;
    end
end

function [longitudeNames, latitudeNames] = ...
        preferredGridNames(variableInfo, xName, yName)
    variableName = lower(variableInfo.Name);
    usesUGrid = strcmpi(xName, 'west_east_stag') || ...
        any(strcmp(variableName, {'u', 'u10'}));
    usesVGrid = strcmpi(yName, 'south_north_stag') || ...
        any(strcmp(variableName, {'v', 'v10'}));
    if usesUGrid
        longitudeNames = {'xlong_u', 'xlon_u', ...
            'xlong', 'xlon', 'lon', 'longitude'};
        latitudeNames = {'xlat_u', 'xlat', 'lat', 'latitude'};
    elseif usesVGrid
        longitudeNames = {'xlong_v', 'xlon_v', ...
            'xlong', 'xlon', 'lon', 'longitude'};
        latitudeNames = {'xlat_v', 'xlat', 'lat', 'latitude'};
    else
        longitudeNames = {'lon', 'longitude', 'xlon', 'xlong'};
        latitudeNames = {'lat', 'latitude', 'xlat'};
    end
end

function variableInfo = findGridByName( ...
        datasetInfo, names, contextVariable, xName, yName)
    variableInfo = struct([]);
    if isempty(datasetInfo.Variables)
        return;
    end
    contextPath = '';
    if isfield(contextVariable, 'GroupPath')
        contextPath = contextVariable.GroupPath;
    end
    variables = datasetInfo.Variables;
    for pass = 1:2
        for nameIndex = 1:numel(names)
            for variableIndex = 1:numel(variables)
                candidate = variables(variableIndex);
                if ~strcmpi(candidate.Name, names{nameIndex}) || ...
                        ~coversGrid(candidate, xName, yName)
                    continue;
                end
                sameGroup = isempty(contextPath);
                if isfield(candidate, 'GroupPath')
                    sameGroup = strcmp(candidate.GroupPath, contextPath);
                end
                if (pass == 1 && sameGroup) || (pass == 2 && ~sameGroup)
                    variableInfo = candidate;
                    return;
                end
            end
        end
    end
end

function result = coversGrid(variableInfo, xName, yName)
    result = false;
    if ~isfield(variableInfo, 'Dimensions') || isempty(variableInfo.Dimensions)
        return;
    end
    names = {variableInfo.Dimensions.Name};
    result = any(strcmp(names, xName)) && any(strcmp(names, yName));
end

function [grid, valid] = readGrid(source, coordinateInfo, ...
        dataVariable, xName, yName, dataIndices)
    coordinateNames = {coordinateInfo.Dimensions.Name};
    xPosition = find(strcmp(coordinateNames, xName), 1);
    yPosition = find(strcmp(coordinateNames, yName), 1);
    valid = ~isempty(xPosition) && ~isempty(yPosition);
    grid = [];
    if ~valid, return; end

    sizes = double(coordinateInfo.Size(:))';
    start = ones(1, numel(sizes));
    count = sizes;
    dataNames = {dataVariable.Dimensions.Name};
    for dimension = 1:numel(sizes)
        if dimension == xPosition || dimension == yPosition, continue; end
        dataDimension = find(strcmp(dataNames, coordinateNames{dimension}), 1);
        count(dimension) = 1;
        if ~isempty(dataDimension) && dataDimension <= numel(dataIndices)
            start(dimension) = min(dataIndices(dataDimension), sizes(dimension));
        end
    end
    raw = mcv.readVariableData(source, coordinateInfo, start, count);
    grid = mcv.prepareSlice(raw, count, xPosition, yPosition);
    grid = double(grid);
end

function info = coordinateAxisInfo(variableInfo, values, defaultName)
    info = struct();
    info.name = variableInfo.Name;
    info.longName = asText(mcv.getAttribute(variableInfo, 'long_name', defaultName));
    info.units = asText(mcv.getAttribute(variableInfo, 'units', ''));
    info.standardName = asText(mcv.getAttribute( ...
        variableInfo, 'standard_name', defaultName));
    info.axis = asText(mcv.getAttribute(variableInfo, 'axis', ''));
    info.calendar = 'standard';
    info.values = values;
    info.plotValues = values;
    info.isCoordinate = true;
    info.isTime = false;
end

function result = isLongitude(info)
    standardName = asText(mcv.getAttribute(info, 'standard_name', ''));
    units = asText(mcv.getAttribute(info, 'units', ''));
    result = strcmpi(standardName, 'longitude') || ...
        ~isempty(strfind(lower(units), 'degrees_east')) || ... %#ok<STREMP>
        any(strcmpi(info.Name, {'lon', 'longitude', 'xlon', 'xlong', ...
            'xlon_u', 'xlong_u', 'xlon_v', 'xlong_v'}));
end

function result = isLatitude(info)
    standardName = asText(mcv.getAttribute(info, 'standard_name', ''));
    units = asText(mcv.getAttribute(info, 'units', ''));
    result = strcmpi(standardName, 'latitude') || ...
        ~isempty(strfind(lower(units), 'degrees_north')) || ... %#ok<STREMP>
        any(strcmpi(info.Name, {'lat', 'latitude', 'xlat', ...
            'xlat_u', 'xlat_v'}));
end

function value = asText(value)
    if isnumeric(value), value = num2str(value); end
    if iscell(value), value = value{1}; end
    value = char(value);
end
