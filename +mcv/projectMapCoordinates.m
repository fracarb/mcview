function [x, y] = projectMapCoordinates(longitude, latitude, projection)
%PROJECTMAPCOORDINATES Proietta lon/lat senza Mapping Toolbox.
%   Le proiezioni coniche/cilindriche restituiscono coordinate in metri;
%   longitude/latitude e rotated longitude/latitude restituiscono gradi.

    longitude = double(longitude);
    latitude = double(latitude);
    if ~isequal(size(longitude), size(latitude)) && ...
            ~(isvector(longitude) && isvector(latitude) && ...
            numel(longitude) == numel(latitude))
        error('mcview:CoordinateSizeMismatch', ...
            'Longitude and latitude coordinates must have matching sizes.');
    end
    kind = lower(projection.kind);
    radius = double(projection.earthRadius);
    falseEasting = fieldValue(projection, 'falseEasting', 0);
    falseNorthing = fieldValue(projection, 'falseNorthing', 0);

    switch kind
        case {'none', 'latitude_longitude', 'equirectangular'}
            x = wrapDegrees(longitude);
            y = latitude;

        case 'mercator'
            longitude0 = degreeToRadian(projection.centralLongitude);
            latitude0 = degreeToRadian(fieldValue( ...
                projection, 'latitudeOfOrigin', 0));
            standardParallel = firstValue(fieldValue( ...
                projection, 'standardParallel', 0), 0);
            scale = fieldValue(projection, 'scaleFactor', NaN);
            if ~isfinite(scale)
                scale = cos(degreeToRadian(standardParallel));
            end
            if abs(scale) < 1e-12, scale = 1; end
            lambda = degreeToRadian(longitude);
            phi = degreeToRadian(max(-89.999, min(89.999, latitude)));
            phi0 = max(-pi / 2 + 1e-9, min(pi / 2 - 1e-9, latitude0));
            x = radius .* scale .* wrapRadians(lambda - longitude0) + falseEasting;
            y0 = log(tan(pi / 4 + phi0 / 2));
            y = radius .* scale .* (log(tan(pi / 4 + phi / 2)) - y0) + ...
                falseNorthing;

        case 'lambert_conformal_conic'
            parallels = fieldValue(projection, 'standardParallel', ...
                projection.latitudeOfOrigin);
            if numel(parallels) < 2
                parallels(2) = parallels(1);
            end
            phi1 = degreeToRadian(parallels(1));
            phi2 = degreeToRadian(parallels(2));
            phi0 = degreeToRadian(projection.latitudeOfOrigin);
            lambda0 = degreeToRadian(projection.centralLongitude);
            if abs(phi1 - phi2) < 1e-12
                cone = sin(phi1);
            else
                cone = log(cos(phi1) ./ cos(phi2)) ./ ...
                    log(tan(pi / 4 + phi2 / 2) ./ ...
                    tan(pi / 4 + phi1 / 2));
            end
            if abs(cone) < 1e-12
                cone = sin(phi1);
            end
            factor = cos(phi1) .* tan(pi / 4 + phi1 / 2) .^ cone ./ cone;
            phi = degreeToRadian(max(-89.999, min(89.999, latitude)));
            rho = radius .* factor ./ tan(pi / 4 + phi / 2) .^ cone;
            rho0 = radius .* factor ./ tan(pi / 4 + phi0 / 2) .^ cone;
            theta = cone .* wrapRadians( ...
                degreeToRadian(longitude) - lambda0);
            x = rho .* sin(theta) + falseEasting;
            y = rho0 - rho .* cos(theta) + falseNorthing;

        case 'polar_stereographic'
            origin = fieldValue(projection, 'latitudeOfOrigin', 90);
            if origin < 0, hemisphere = -1; else, hemisphere = 1; end
            standardParallel = abs(firstValue(fieldValue( ...
                projection, 'standardParallel', origin), origin));
            lambda0 = degreeToRadian(projection.centralLongitude);
            phi = degreeToRadian(max(-89.999999, min(89.999999, latitude)));
            scale = fieldValue(projection, 'scaleFactor', NaN);
            if ~isfinite(scale)
                scale = (1 + sin(degreeToRadian(standardParallel))) ./ 2;
            end
            rho = 2 .* radius .* scale .* ...
                tan(pi / 4 - hemisphere .* phi / 2);
            delta = wrapRadians(degreeToRadian(longitude) - lambda0);
            x = rho .* sin(delta) + falseEasting;
            y = -hemisphere .* rho .* cos(delta) + falseNorthing;

        case 'rotated_latitude_longitude'
            poleLatitude = degreeToRadian( ...
                projection.gridNorthPoleLatitude);
            poleLongitude = degreeToRadian( ...
                projection.gridNorthPoleLongitude);
            lambda = degreeToRadian(longitude);
            phi = degreeToRadian(latitude);
            delta = wrapRadians(lambda - poleLongitude);
            sinRotatedLatitude = sin(phi) .* sin(poleLatitude) + ...
                cos(phi) .* cos(poleLatitude) .* cos(delta);
            sinRotatedLatitude = max(-1, min(1, sinRotatedLatitude));
            rotatedLatitude = asin(sinRotatedLatitude);
            rotatedLongitude = atan2( ...
                -cos(phi) .* sin(delta), ...
                sin(phi) .* cos(poleLatitude) - ...
                cos(phi) .* sin(poleLatitude) .* cos(delta));
            x = wrapDegrees(radianToDegree(rotatedLongitude) + ...
                projection.northPoleGridLongitude);
            y = radianToDegree(rotatedLatitude);

        otherwise
            error('mcview:UnsupportedProjection', ...
                'Unsupported map projection: %s.', projection.kind);
    end
    invalid = ~isfinite(longitude) | ~isfinite(latitude);
    x(invalid) = NaN;
    y(invalid) = NaN;
end

function value = fieldValue(info, name, defaultValue)
    if isfield(info, name) && ~isempty(info.(name))
        value = double(info.(name));
    else
        value = defaultValue;
    end
end

function value = firstValue(value, defaultValue)
    if isempty(value) || ~isfinite(value(1))
        value = defaultValue;
    else
        value = value(1);
    end
end

function radians = degreeToRadian(degrees)
    radians = double(degrees) .* pi ./ 180;
end

function degrees = radianToDegree(radians)
    degrees = double(radians) .* 180 ./ pi;
end

function value = wrapRadians(value)
    value = mod(value + pi, 2 * pi) - pi;
end

function value = wrapDegrees(value)
    value = mod(value + 180, 360) - 180;
end
