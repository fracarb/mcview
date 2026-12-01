function projection = detectMapProjection(datasetInfo, variableInfo)
%DETECTMAPPROJECTION Riconosce una proiezione CF o gli attributi globali WRF.

    projection = defaultProjection();
    if nargin < 1 || isempty(datasetInfo)
        return;
    end
    if nargin < 2
        variableInfo = struct([]);
    end

    projection = detectCFProjection(datasetInfo, variableInfo, projection);
    if projection.canProject
        return;
    end
    projection = detectWRFProjection(datasetInfo, projection);
end

function projection = detectCFProjection(datasetInfo, variableInfo, projection)
    if isempty(variableInfo)
        return;
    end
    mappingName = asText(mcv.getAttribute(variableInfo, 'grid_mapping', ''));
    if isempty(strtrim(mappingName))
        return;
    end
    tokens = regexp(strtrim(mappingName), '\s+', 'split');
    mappingName = tokens{1};
    colon = find(mappingName == ':', 1);
    if ~isempty(colon)
        mappingName = mappingName(1:colon - 1);
    end
    mappingVariable = mcv.findNamedVariable( ...
        datasetInfo, mappingName, variableInfo);
    if isempty(mappingVariable)
        return;
    end

    kind = lower(asText(mcv.getAttribute( ...
        mappingVariable, 'grid_mapping_name', '')));
    if isempty(kind)
        return;
    end
    projection = projectionFromMappingVariable(mappingVariable, kind, projection);
    projection.source = 'cf';
    projection.mappingVariable = mappingName;
end

function projection = projectionFromMappingVariable(info, kind, projection)
    projection.kind = kind;
    projection.earthRadius = numericAttribute(info, 'earth_radius', ...
        numericAttribute(info, 'semi_major_axis', 6371000));
    projection.falseEasting = numericAttribute(info, 'false_easting', 0);
    projection.falseNorthing = numericAttribute(info, 'false_northing', 0);
    projection.scaleFactor = numericAttribute( ...
        info, 'scale_factor_at_projection_origin', NaN);

    switch kind
        case 'latitude_longitude'
            projection.name = 'Longitude/latitude';
            projection.canProject = true;
            projection.isProjected = false;
        case 'lambert_conformal_conic'
            projection.name = 'Lambert conformal conic';
            projection.centralLongitude = numericAttribute( ...
                info, 'longitude_of_central_meridian', 0);
            projection.latitudeOfOrigin = numericAttribute( ...
                info, 'latitude_of_projection_origin', 0);
            projection.standardParallel = numericVectorAttribute( ...
                info, 'standard_parallel', projection.latitudeOfOrigin);
            projection.canProject = true;
            projection.isProjected = true;
        case 'mercator'
            projection.name = 'Mercator';
            projection.centralLongitude = numericAttribute( ...
                info, 'longitude_of_projection_origin', 0);
            projection.latitudeOfOrigin = 0;
            projection.standardParallel = numericVectorAttribute( ...
                info, 'standard_parallel', 0);
            projection.canProject = true;
            projection.isProjected = true;
        case 'polar_stereographic'
            projection.name = 'Polar stereographic';
            projection.centralLongitude = numericAttribute(info, ...
                'straight_vertical_longitude_from_pole', ...
                numericAttribute(info, 'longitude_of_projection_origin', 0));
            projection.latitudeOfOrigin = numericAttribute( ...
                info, 'latitude_of_projection_origin', 90);
            projection.standardParallel = numericVectorAttribute( ...
                info, 'standard_parallel', projection.latitudeOfOrigin);
            projection.canProject = true;
            projection.isProjected = true;
        case 'rotated_latitude_longitude'
            projection.name = 'Rotated longitude/latitude';
            projection.gridNorthPoleLatitude = numericAttribute( ...
                info, 'grid_north_pole_latitude', 90);
            projection.gridNorthPoleLongitude = numericAttribute( ...
                info, 'grid_north_pole_longitude', 180);
            projection.northPoleGridLongitude = numericAttribute( ...
                info, 'north_pole_grid_longitude', 0);
            projection.canProject = true;
            projection.isProjected = true;
        otherwise
            projection.name = kind;
            projection.canProject = false;
            projection.isProjected = false;
    end
end

function projection = detectWRFProjection(datasetInfo, projection)
    mapProjection = numericAttribute(datasetInfo, 'MAP_PROJ', NaN);
    if ~isfinite(mapProjection)
        mapText = lower(asText(mcv.getAttribute( ...
            datasetInfo, 'MAP_PROJ_CHAR', '')));
        if ~isempty(strfind(mapText, 'lambert')) %#ok<STREMP>
            mapProjection = 1;
        elseif ~isempty(strfind(mapText, 'polar')) %#ok<STREMP>
            mapProjection = 2;
        elseif ~isempty(strfind(mapText, 'mercator')) %#ok<STREMP>
            mapProjection = 3;
        elseif ~isempty(strfind(mapText, 'lat')) %#ok<STREMP>
            mapProjection = 6;
        else
            return;
        end
    end

    projection = defaultProjection();
    projection.source = 'wrf';
    projection.earthRadius = 6370000;
    projection.centralLongitude = numericAttribute(datasetInfo, ...
        'STAND_LON', numericAttribute(datasetInfo, 'CEN_LON', 0));
    projection.latitudeOfOrigin = numericAttribute(datasetInfo, ...
        'MOAD_CEN_LAT', numericAttribute(datasetInfo, 'CEN_LAT', 0));
    trueLatitude1 = numericAttribute(datasetInfo, 'TRUELAT1', ...
        projection.latitudeOfOrigin);
    trueLatitude2 = numericAttribute(datasetInfo, 'TRUELAT2', trueLatitude1);
    if ~isfinite(trueLatitude2) || abs(trueLatitude2) > 90
        trueLatitude2 = trueLatitude1;
    end

    switch round(mapProjection)
        case 1
            projection.kind = 'lambert_conformal_conic';
            projection.name = 'WRF Lambert conformal conic';
            projection.standardParallel = [trueLatitude1, trueLatitude2];
            projection.canProject = true;
            projection.isProjected = true;
        case 2
            projection.kind = 'polar_stereographic';
            projection.name = 'WRF polar stereographic';
            projection.standardParallel = trueLatitude1;
            if trueLatitude1 < 0
                projection.latitudeOfOrigin = -90;
            else
                projection.latitudeOfOrigin = 90;
            end
            projection.canProject = true;
            projection.isProjected = true;
        case 3
            projection.kind = 'mercator';
            projection.name = 'WRF Mercator';
            projection.latitudeOfOrigin = 0;
            projection.standardParallel = trueLatitude1;
            projection.canProject = true;
            projection.isProjected = true;
        case {0, 6}
            poleLatitude = numericAttribute(datasetInfo, 'POLE_LAT', 90);
            poleLongitude = numericAttribute(datasetInfo, 'POLE_LON', 0);
            if abs(poleLatitude - 90) < 1e-10 && ...
                    abs(wrapDegrees(poleLongitude)) < 1e-10
                projection.kind = 'latitude_longitude';
                projection.name = 'WRF longitude/latitude';
                projection.canProject = true;
                projection.isProjected = false;
            else
                projection.kind = 'rotated_latitude_longitude';
                projection.name = 'WRF rotated longitude/latitude';
                north = true;
                if abs(poleLongitude) < 1e-10
                    north = false;
                elseif abs(abs(poleLongitude) - 180) > 1e-10 && ...
                        projection.latitudeOfOrigin < 0
                    north = false;
                end
                if north
                    projection.gridNorthPoleLatitude = poleLatitude;
                    projection.northPoleGridLongitude = ...
                        -projection.centralLongitude;
                else
                    projection.gridNorthPoleLatitude = -poleLatitude;
                    projection.northPoleGridLongitude = ...
                        180 - projection.centralLongitude;
                end
                projection.gridNorthPoleLongitude = poleLongitude;
                projection.canProject = true;
                projection.isProjected = true;
            end
        otherwise
            projection.kind = 'unknown';
            projection.name = sprintf('Unknown WRF projection %g', mapProjection);
    end
end

function projection = defaultProjection()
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

function value = numericAttribute(info, name, defaultValue)
    value = mcv.getAttribute(info, name, defaultValue);
    if iscell(value) && ~isempty(value)
        value = value{1};
    end
    if ischar(value)
        value = str2double(value);
    end
    if isempty(value) || ~isnumeric(value) || ~isfinite(double(value(1)))
        value = defaultValue;
    else
        value = double(value(1));
    end
end

function value = numericVectorAttribute(info, name, defaultValue)
    value = mcv.getAttribute(info, name, defaultValue);
    if iscell(value) && ~isempty(value)
        value = value{1};
    end
    if ischar(value)
        value = sscanf(value, '%f')';
    end
    if isempty(value) || ~isnumeric(value)
        value = defaultValue;
    else
        value = double(value(:))';
        value = value(isfinite(value));
        if isempty(value), value = defaultValue; end
    end
end

function value = asText(value)
    if isnumeric(value), value = num2str(value); end
    if iscell(value) && ~isempty(value), value = value{1}; end
    if isempty(value), value = ''; end
    value = char(value);
end

function value = wrapDegrees(value)
    value = mod(double(value) + 180, 360) - 180;
end
