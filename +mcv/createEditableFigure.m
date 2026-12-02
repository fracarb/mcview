function [figureHandle, axesHandle] = createEditableFigure( ...
        sourceAxes, variableName, units, showColorbar)
%CREATEEDITABLEFIGURE Copy the current plot into a standalone figure.

    if nargin < 2, variableName = ''; end
    if nargin < 3, units = ''; end
    if nargin < 4, showColorbar = true; end
    if isempty(sourceAxes) || ~ishandle(sourceAxes)
        error('mcview:InvalidAxes', 'The source plot is no longer available.');
    end

    figureHandle = figure('Name', 'MCVIEW - Editable figure', ...
        'NumberTitle', 'off', 'Color', [1, 1, 1], ...
        'MenuBar', 'figure', 'ToolBar', 'figure', ...
        'Units', 'normalized', 'Position', [0.18, 0.16, 0.66, 0.68], ...
        'Tag', 'mcviewEditableFigure');
    try
        axesHandle = copyobj(sourceAxes, figureHandle);
        set(axesHandle, 'Units', 'normalized', ...
            'Position', [0.10, 0.12, 0.76, 0.82]);
        copiedObjects = findall(axesHandle);
        for objectIndex = 1:numel(copiedObjects)
            try
                set(copiedObjects(objectIndex), 'ButtonDownFcn', []);
            catch
            end
        end
        sourceFigure = get(sourceAxes, 'Parent');
        try
            colorMap = colormap(sourceAxes);
        catch
            colorMap = get(sourceFigure, 'Colormap');
        end
        try
            colormap(axesHandle, colorMap);
        catch
            colormap(figureHandle, colorMap);
        end
        caxis(axesHandle, caxis(sourceAxes));
        if showColorbar
            colorbarHandle = colorbar(axesHandle);
            mcv.setColorbarLabel(colorbarHandle, variableName, units);
        end
    catch exception
        if ishandle(figureHandle), delete(figureHandle); end
        rethrow(exception);
    end
end
