function [coastX, coastY] = prepareCoastline( ...
        coastLongitude, coastLatitude, geoInfo, longitudeCoordinate, wrapLongitude)
%PREPARECOASTLINE Porta le coste nello stesso sistema di coordinate dei dati.

    projected = isfield(geoInfo, 'isProjected') && geoInfo.isProjected && ...
        isfield(geoInfo, 'mapProjection') && ~isempty(geoInfo.mapProjection);
    if projected
        [coastLongitude, coastLatitude] = mcv.wrapLineLongitude( ...
            coastLongitude, coastLatitude, '180');
        [projectionX, projectionY] = mcv.projectMapCoordinates( ...
            coastLongitude, coastLatitude, geoInfo.mapProjection);
        scale = 1;
        if isfield(geoInfo, 'coordinateScale') && ...
                ~isempty(geoInfo.coordinateScale)
            scale = geoInfo.coordinateScale;
        end
        projectionX = projectionX .* scale;
        projectionY = projectionY .* scale;
        if isfield(geoInfo, 'axesSwapped') && geoInfo.axesSwapped
            coastX = projectionY;
            coastY = projectionX;
        else
            coastX = projectionX;
            coastY = projectionY;
        end
        [coastX, coastY] = clipAndBreakLines( ...
            coastX, coastY, geoInfo.xLimits, geoInfo.yLimits);
        return;
    end

    finiteLongitude = double(longitudeCoordinate(:));
    finiteLongitude = finiteLongitude(isfinite(finiteLongitude));
    if ~wrapLongitude && ~isempty(finiteLongitude) && ...
            min(finiteLongitude) >= 0 && max(finiteLongitude) > 180
        domain = '360';
    else
        domain = '180';
    end
    [coastLongitude, coastLatitude] = mcv.wrapLineLongitude( ...
        coastLongitude, coastLatitude, domain);
    if isfield(geoInfo, 'axesSwapped') && geoInfo.axesSwapped
        coastX = coastLatitude;
        coastY = coastLongitude;
    else
        coastX = coastLongitude;
        coastY = coastLatitude;
    end
end

function [x, y] = clipAndBreakLines(x, y, xLimits, yLimits)
    if numel(xLimits) ~= 2 || numel(yLimits) ~= 2 || ...
            ~all(isfinite([xLimits(:); yLimits(:)]))
        return;
    end
    xSpan = max(eps, xLimits(2) - xLimits(1));
    ySpan = max(eps, yLimits(2) - yLimits(1));
    xBounds = xLimits + [-0.15, 0.15] .* xSpan;
    yBounds = yLimits + [-0.15, 0.15] .* ySpan;
    inside = isfinite(x) & isfinite(y) & ...
        x >= xBounds(1) & x <= xBounds(2) & ...
        y >= yBounds(1) & y <= yBounds(2);
    adjacent = inside;
    if numel(inside) > 1
        adjacent(1:end - 1) = adjacent(1:end - 1) | inside(2:end);
        adjacent(2:end) = adjacent(2:end) | inside(1:end - 1);
    end
    x(~adjacent) = NaN;
    y(~adjacent) = NaN;

    jumps = abs(diff(x)) > 2 .* xSpan | abs(diff(y)) > 2 .* ySpan;
    jumpIndices = find(jumps) + 1;
    x(jumpIndices) = NaN;
    y(jumpIndices) = NaN;
end
