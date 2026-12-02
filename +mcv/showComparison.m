function figureHandle = showComparison(primary, secondary, operation)
%SHOWCOMPARISON Visualizza due slice oppure differenza/rapporto.

    if ~strcmp(operation, 'side')
        validateCoordinates(primary, secondary);
    end
    figureHandle = figure('Name', 'MCVIEW - Comparison', ...
        'NumberTitle', 'off', 'Color', [0.94, 0.94, 0.94], ...
        'Units', 'normalized', 'Position', [0.10, 0.12, 0.80, 0.72]);

    if strcmp(operation, 'side')
        firstAxes = subplot(1, 2, 1, 'Parent', figureHandle);
        secondAxes = subplot(1, 2, 2, 'Parent', figureHandle);
        drawSlice(firstAxes, primary);
        drawSlice(secondAxes, secondary);
    else
        if ~isequal(size(primary.data), size(secondary.data))
            error('mcview:IncompatibleComparison', ...
                'Slices must have the same shape for difference or ratio.');
        end
        result = primary;
        if strcmp(operation, 'difference')
            result.data = double(primary.data) - double(secondary.data);
            result.title = sprintf('%s - %s', primary.title, secondary.title);
            result.variableName = sprintf('%s - %s', ...
                primary.variableName, secondary.variableName);
        else
            denominator = double(secondary.data);
            denominator(denominator == 0) = NaN;
            result.data = double(primary.data) ./ denominator;
            result.title = sprintf('%s / %s', primary.title, secondary.title);
            result.variableName = sprintf('%s / %s', ...
                primary.variableName, secondary.variableName);
            result.units = '1';
        end
        comparisonAxes = axes('Parent', figureHandle, 'Units', 'normalized', ...
            'Position', [0.10, 0.12, 0.82, 0.80]);
        drawSlice(comparisonAxes, result);
    end
end

function drawSlice(targetAxes, slice)
    data = double(slice.data);
    if isvector(data)
        plot(targetAxes, slice.x, data(:), 'LineWidth', 1.3);
        grid(targetAxes, 'on');
    else
        imagesc(targetAxes, slice.x, slice.y, data');
        set(targetAxes, 'YDir', 'normal');
        colorbarHandle = colorbar(targetAxes);
        mcv.setColorbarLabel(colorbarHandle, slice.variableName, slice.units);
        limits = dataLimits(data);
        if ~isempty(limits)
            caxis(targetAxes, limits);
        end
    end
    xlabel(targetAxes, mcv.axisLabel(slice.axesInfo.x), 'Interpreter', 'none');
    if ~isempty(slice.axesInfo.y)
        ylabel(targetAxes, mcv.axisLabel(slice.axesInfo.y), 'Interpreter', 'none');
    elseif isfield(slice, 'units') && ~isempty(slice.units)
        ylabel(targetAxes, slice.units, 'Interpreter', 'none');
    end
    title(targetAxes, slice.title, 'Interpreter', 'none');
    try
        map = parula(256);
    catch
        map = jet(256);
    end
    try
        colormap(targetAxes, map);
    catch
        colormap(map);
    end
end

function validateCoordinates(primary, secondary)
    if ~sameCoordinate(primary.x, secondary.x) || ...
            ~sameCoordinate(primary.y, secondary.y)
        error('mcview:IncompatibleComparison', ...
            'The coordinates of the two slices do not match.');
    end
end

function result = sameCoordinate(first, second)
    if isempty(first) && isempty(second)
        result = true;
        return;
    end
    if numel(first) ~= numel(second)
        result = false;
        return;
    end
    firstValues = double(first(:));
    secondValues = double(second(:));
    scale = max(1, max(abs(firstValues)));
    spacing = coordinateSpacing(first);
    tolerance = max(1e-10 * scale, 0.01 * spacing);
    result = all(abs(firstValues - secondValues) <= tolerance);
end

function spacing = coordinateSpacing(values)
    values = double(values);
    differences = [];
    if size(values, 1) > 1
        delta = abs(diff(values, 1, 1));
        differences = [differences; delta(:)]; %#ok<AGROW>
    end
    if size(values, 2) > 1
        delta = abs(diff(values, 1, 2));
        differences = [differences; delta(:)]; %#ok<AGROW>
    end
    differences = differences(isfinite(differences) & differences > 0);
    if isempty(differences)
        spacing = 0;
    else
        spacing = median(differences);
    end
end

function limits = dataLimits(data)
    values = double(data(isfinite(data)));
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
