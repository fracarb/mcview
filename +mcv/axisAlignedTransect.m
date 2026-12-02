function [vertexX, vertexY] = axisAlignedTransect( ...
        mode, xValue, yValue, xLimits, yLimits)
%AXISALIGNEDTRANSECT Build a full-width or full-height map transect.

    mode = lower(strtrim(char(mode)));
    xLimits = double(xLimits(:));
    yLimits = double(yLimits(:));
    if numel(xLimits) ~= 2 || numel(yLimits) ~= 2 || ...
            any(~isfinite([xLimits; yLimits])) || ...
            ~isfinite(xValue) || ~isfinite(yValue)
        error('mcview:InvalidTransect', ...
            'Axis-aligned transects require finite map limits and a point.');
    end
    if strcmp(mode, 'horizontal')
        vertexX = xLimits;
        vertexY = repmat(double(yValue), 2, 1);
    elseif strcmp(mode, 'vertical')
        vertexX = repmat(double(xValue), 2, 1);
        vertexY = yLimits;
    else
        error('mcview:InvalidTransectMode', ...
            'Transect mode must be horizontal or vertical.');
    end
end
