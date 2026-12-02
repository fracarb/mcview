function [vertexX, vertexY] = diagonalTransect( ...
        mode, xLimits, yLimits, xDirection, yDirection)
%DIAGONALTRANSECT Build one of the two corner-to-corner map transects.

    if nargin < 4 || isempty(xDirection), xDirection = 'normal'; end
    if nargin < 5 || isempty(yDirection), yDirection = 'normal'; end
    mode = lower(strtrim(char(mode)));
    xLimits = double(xLimits(:));
    yLimits = double(yLimits(:));
    if numel(xLimits) ~= 2 || numel(yLimits) ~= 2 || ...
            any(~isfinite([xLimits; yLimits]))
        error('mcview:InvalidTransect', ...
            'Diagonal transects require finite two-element map limits.');
    end
    if strcmpi(xDirection, 'reverse'), xLimits = flipud(xLimits); end
    if strcmpi(yDirection, 'reverse'), yLimits = flipud(yLimits); end
    vertexX = xLimits;
    if strcmp(mode, 'diagonal-up')
        vertexY = yLimits;
    elseif strcmp(mode, 'diagonal-down')
        vertexY = flipud(yLimits);
    else
        error('mcview:InvalidTransectMode', ...
            'Diagonal mode must be diagonal-up or diagonal-down.');
    end
end
