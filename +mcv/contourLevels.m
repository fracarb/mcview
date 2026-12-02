function levels = contourLevels(data, levelCount, colorLimits)
%CONTOURLEVELS Build stable contour levels for the current color range.

    if nargin < 2 || isempty(levelCount)
        levelCount = 12;
    end
    finiteValues = double(data(isfinite(data)));
    if nargin < 3 || numel(colorLimits) ~= 2 || ...
            any(~isfinite(colorLimits)) || colorLimits(1) >= colorLimits(2)
        if isempty(finiteValues)
            levels = [];
            return;
        end
        lower = min(finiteValues);
        upper = max(finiteValues);
    else
        lower = double(colorLimits(1));
        upper = double(colorLimits(2));
    end
    if lower == upper
        padding = max(1, abs(lower) * 0.01);
        lower = lower - padding;
        upper = upper + padding;
    end
    levelCount = max(2, round(double(levelCount)));
    levels = linspace(lower, upper, levelCount);
end
