function figureHandle = createViewer(environment, initialFilename)
%CREATEVIEWER Costruisce la GUI portabile basata su figure/uicontrol.

    background = [0.94, 0.94, 0.94];
    accent = [0.12, 0.36, 0.58];
    errorColor = [0.72, 0.12, 0.12];
    layout = mcv.viewerLayout();

    figureHandle = figure( ...
        'Name', sprintf('MCVIEW - %s', environment.name), ...
        'NumberTitle', 'off', ...
        'MenuBar', 'none', ...
        'ToolBar', 'figure', ...
        'Color', background, ...
        'Units', 'normalized', ...
        'Position', [0.06, 0.08, 0.88, 0.82], ...
        'CloseRequestFcn', @onClose);

    handles.animationMenu = uimenu(figureHandle, 'Label', 'Animation');
    handles.speedItems = cell(1, 4);
    handles.speedItems{1} = uimenu(handles.animationMenu, 'Label', 'Speed 0.5x', ...
        'Callback', @(source, ~) onAnimationSpeed(source, 0.16));
    handles.speedItems{2} = uimenu(handles.animationMenu, 'Label', 'Speed 1x', ...
        'Checked', 'on', 'Callback', @(source, ~) onAnimationSpeed(source, 0.08));
    handles.speedItems{3} = uimenu(handles.animationMenu, 'Label', 'Speed 2x', ...
        'Callback', @(source, ~) onAnimationSpeed(source, 0.04));
    handles.speedItems{4} = uimenu(handles.animationMenu, 'Label', 'Speed 5x', ...
        'Callback', @(source, ~) onAnimationSpeed(source, 0.016));
    handles.reverseItem = uimenu(handles.animationMenu, 'Label', 'Reverse direction', ...
        'Separator', 'on', 'Checked', 'off', 'Callback', @onAnimationDirection);
    handles.loopItem = uimenu(handles.animationMenu, 'Label', 'Loop playback', ...
        'Checked', 'on', 'Callback', @onToggleLoop);
    handles.followItem = uimenu(handles.animationMenu, 'Label', 'Follow growing file', ...
        'Checked', 'off', 'Callback', @onToggleFollow);
    uimenu(handles.animationMenu, 'Label', 'Reload dataset now', ...
        'Separator', 'on', 'Callback', @(~, ~) refreshDataset(false));

    handles.rangeMenu = uimenu(figureHandle, 'Label', 'Range');
    handles.rangeItems = cell(1, 5);
    handles.rangeItems{1} = uimenu(handles.rangeMenu, 'Label', 'Current slice', ...
        'Checked', 'on', 'Callback', @(source, ~) onRangeMode(source, 'slice'));
    handles.rangeItems{2} = uimenu(handles.rangeMenu, 'Label', 'Fast global range', ...
        'Callback', @(source, ~) onRangeMode(source, 'global-fast'));
    handles.rangeItems{3} = uimenu(handles.rangeMenu, 'Label', 'Full global range', ...
        'Callback', @(source, ~) onRangeMode(source, 'global-all'));
    handles.rangeItems{4} = uimenu(handles.rangeMenu, 'Label', 'Percentile 2-98', ...
        'Callback', @(source, ~) onRangeMode(source, 'percentile'));
    handles.rangeItems{5} = uimenu(handles.rangeMenu, 'Label', 'Symmetric about zero', ...
        'Callback', @(source, ~) onRangeMode(source, 'symmetric'));
    uimenu(handles.rangeMenu, 'Label', 'Slice histogram', ...
        'Separator', 'on', 'Callback', @onHistogram);

    handles.plotMenu = uimenu(figureHandle, 'Label', 'Plot');
    handles.renderMenu = uimenu(handles.plotMenu, 'Label', 'Rendering');
    handles.renderItems = cell(1, 4);
    handles.renderItems{1} = uimenu(handles.renderMenu, ...
        'Label', 'Image', 'Checked', 'on', 'Tag', 'mcviewRenderImage', ...
        'Callback', @(source, ~) onRenderMode(source, 'image'));
    handles.renderItems{2} = uimenu(handles.renderMenu, ...
        'Label', 'Filled contours', 'Tag', 'mcviewRenderFilledContours', ...
        'Callback', @(source, ~) onRenderMode(source, 'filled'));
    handles.renderItems{3} = uimenu(handles.renderMenu, ...
        'Label', 'Image + contour lines', 'Tag', 'mcviewRenderImageContours', ...
        'Callback', @(source, ~) onRenderMode(source, 'image-contours'));
    handles.renderItems{4} = uimenu(handles.renderMenu, ...
        'Label', 'Contour lines only', 'Tag', 'mcviewRenderContours', ...
        'Callback', @(source, ~) onRenderMode(source, 'contours'));
    handles.contourMenu = uimenu(handles.plotMenu, 'Label', 'Contour levels');
    contourCounts = [8, 12, 20, 30];
    handles.contourLevelItems = cell(1, numel(contourCounts));
    for contourIndex = 1:numel(contourCounts)
        handles.contourLevelItems{contourIndex} = uimenu( ...
            handles.contourMenu, ...
            'Label', sprintf('%d levels', contourCounts(contourIndex)), ...
            'Checked', onOff(contourCounts(contourIndex) == 12), ...
            'Callback', @(source, ~) onContourCount( ...
                source, contourCounts(contourIndex)));
    end
    handles.contourLabelsItem = uimenu(handles.plotMenu, ...
        'Label', 'Label contour lines', 'Checked', 'off', ...
        'Callback', @onContourLabels);
    handles.vectorConfigureItem = uimenu(handles.plotMenu, ...
        'Label', 'Configure vector overlay...', 'Separator', 'on', ...
        'Tag', 'mcviewConfigureVectors', 'Callback', @onConfigureVectors);
    handles.vectorShowItem = uimenu(handles.plotMenu, ...
        'Label', 'Show vector overlay', 'Checked', 'off', 'Enable', 'off', ...
        'Tag', 'mcviewShowVectors', 'Callback', @onToggleVectors);
    handles.vectorDensityMenu = uimenu(handles.plotMenu, ...
        'Label', 'Vector density');
    vectorDensities = [12, 20, 32];
    vectorDensityLabels = {'Sparse', 'Medium', 'Dense'};
    handles.vectorDensityItems = cell(1, numel(vectorDensities));
    for densityIndex = 1:numel(vectorDensities)
        handles.vectorDensityItems{densityIndex} = uimenu( ...
            handles.vectorDensityMenu, ...
            'Label', sprintf('%s (%d)', vectorDensityLabels{densityIndex}, ...
                vectorDensities(densityIndex)), ...
            'Checked', onOff(vectorDensities(densityIndex) == 20), ...
            'Callback', @(source, ~) onVectorDensity( ...
                source, vectorDensities(densityIndex)));
    end
    handles.vectorScaleMenu = uimenu(handles.plotMenu, 'Label', 'Vector scale');
    vectorScales = [0.45, 0.9, 1.8];
    vectorScaleLabels = {'0.5x', '1x', '2x'};
    handles.vectorScaleItems = cell(1, numel(vectorScales));
    for scaleIndex = 1:numel(vectorScales)
        handles.vectorScaleItems{scaleIndex} = uimenu( ...
            handles.vectorScaleMenu, ...
            'Label', vectorScaleLabels{scaleIndex}, ...
            'Checked', onOff(vectorScales(scaleIndex) == 0.9), ...
            'Callback', @(source, ~) onVectorScale( ...
                source, vectorScales(scaleIndex)));
    end

    handles.mapMenu = uimenu(figureHandle, 'Label', 'Map');
    handles.coastItem = uimenu(handles.mapMenu, 'Label', 'Show coastlines', ...
        'Checked', 'on', 'Callback', @onToggleCoast);
    handles.wrapItem = uimenu(handles.mapMenu, 'Label', 'Longitude -180..180', ...
        'Checked', 'on', 'Callback', @onToggleLongitudeWrap);
    handles.autoProjectionItem = uimenu(handles.mapMenu, ...
        'Label', 'Automatic/native projection', 'Separator', 'on', ...
        'Checked', 'on', ...
        'Callback', @(source, ~) onProjection(source, 'auto'));
    handles.equirectangularItem = uimenu(handles.mapMenu, ...
        'Label', 'Longitude/latitude projection', 'Checked', 'off', ...
        'Callback', @(source, ~) onProjection(source, 'equirectangular'));
    handles.mercatorItem = uimenu(handles.mapMenu, 'Label', 'Mercator projection', ...
        'Checked', 'off', 'Callback', @(source, ~) onProjection(source, 'mercator'));

    handles.performanceMenu = uimenu(figureHandle, 'Label', 'Performance');
    handles.pixelItems = cell(1, 4);
    handles.pixelItems{1} = uimenu(handles.performanceMenu, 'Label', 'Display 250k pixel', ...
        'Callback', @(source, ~) onPixelLimit(source, 250000));
    handles.pixelItems{2} = uimenu(handles.performanceMenu, 'Label', 'Display 750k pixel', ...
        'Checked', 'on', 'Callback', @(source, ~) onPixelLimit(source, 750000));
    handles.pixelItems{3} = uimenu(handles.performanceMenu, 'Label', 'Display 2M pixel', ...
        'Callback', @(source, ~) onPixelLimit(source, 2000000));
    handles.pixelItems{4} = uimenu(handles.performanceMenu, 'Label', 'Full-resolution display', ...
        'Callback', @(source, ~) onPixelLimit(source, Inf));
    handles.cacheItems = cell(1, 3);
    handles.cacheItems{1} = uimenu(handles.performanceMenu, 'Label', 'Cache 64 MB', ...
        'Separator', 'on', 'Callback', @(source, ~) onCacheLimit(source, 64));
    handles.cacheItems{2} = uimenu(handles.performanceMenu, 'Label', 'Cache 256 MB', ...
        'Checked', 'on', 'Callback', @(source, ~) onCacheLimit(source, 256));
    handles.cacheItems{3} = uimenu(handles.performanceMenu, 'Label', 'Cache 512 MB', ...
        'Callback', @(source, ~) onCacheLimit(source, 512));
    uimenu(handles.performanceMenu, 'Label', 'Clear cache', ...
        'Separator', 'on', 'Callback', @onClearCache);
    uimenu(handles.performanceMenu, 'Label', 'Cancel current calculation', ...
        'Callback', @onCancelOperation);

    handles.datasetPanel = uipanel('Parent', figureHandle, ...
        'Title', 'Dataset', 'Tag', 'mcviewDatasetPanel', 'Units', 'normalized', ...
        'Position', layout.datasetPanel, 'FontWeight', 'bold', ...
        'ForegroundColor', accent, 'BackgroundColor', background);
    handles.variablesPanel = uipanel('Parent', figureHandle, ...
        'Title', 'Variables', 'Tag', 'mcviewVariablesPanel', 'Units', 'normalized', ...
        'Position', layout.variablesPanel, 'FontWeight', 'bold', ...
        'ForegroundColor', accent, 'BackgroundColor', background);
    handles.slicePanel = uipanel('Parent', figureHandle, ...
        'Title', 'View & spatial slice', 'Tag', 'mcviewSlicePanel', ...
        'Units', 'normalized', ...
        'Position', layout.slicePanel, 'FontWeight', 'bold', ...
        'ForegroundColor', accent, 'BackgroundColor', background);
    handles.timePanel = uipanel('Parent', figureHandle, ...
        'Title', 'Time navigation', 'Tag', 'mcviewTimePanel', ...
        'Units', 'normalized', ...
        'Position', layout.timePanel, 'FontWeight', 'bold', ...
        'ForegroundColor', accent, 'BackgroundColor', background);
    handles.colorPanel = uipanel('Parent', figureHandle, ...
        'Title', 'Color scale', 'Tag', 'mcviewColorPanel', 'Units', 'normalized', ...
        'Position', layout.colorPanel, 'FontWeight', 'bold', ...
        'ForegroundColor', accent, 'BackgroundColor', background);
    handles.displayPanel = uipanel('Parent', figureHandle, ...
        'Title', 'Display', 'Tag', 'mcviewDisplayPanel', ...
        'Units', 'normalized', ...
        'Position', layout.displayPanel, 'FontWeight', 'bold', ...
        'ForegroundColor', accent, 'BackgroundColor', background);
    handles.actionsPanel = uipanel('Parent', figureHandle, ...
        'Title', 'Actions', 'Tag', 'mcviewActionsPanel', ...
        'Units', 'normalized', ...
        'Position', layout.actionsPanel, 'FontWeight', 'bold', ...
        'ForegroundColor', accent, 'BackgroundColor', background);
    handles.overlayPanel = uipanel('Parent', figureHandle, ...
        'Title', 'Map & overlays', 'Tag', 'mcviewOverlayPanel', ...
        'Units', 'normalized', ...
        'Position', layout.overlayPanel, 'FontWeight', 'bold', ...
        'ForegroundColor', accent, 'BackgroundColor', background);
    handles.plotPanel = uipanel('Parent', figureHandle, ...
        'Title', 'Plot', 'Tag', 'mcviewPlotPanel', 'Units', 'normalized', ...
        'Position', layout.plotPanel, 'FontWeight', 'bold', ...
        'ForegroundColor', accent, 'BackgroundColor', background);
    handles.detailsPanel = uipanel('Parent', figureHandle, ...
        'Title', 'Selection details', 'Tag', 'mcviewDetailsPanel', ...
        'Units', 'normalized', ...
        'Position', layout.detailsPanel, 'FontWeight', 'bold', ...
        'ForegroundColor', accent, 'BackgroundColor', background);

    handles.openButton = uicontrol(handles.datasetPanel, ...
        'Style', 'pushbutton', 'String', 'Open NetCDF...', ...
        'Units', 'normalized', 'Position', layout.openButton, ...
        'FontWeight', 'bold', 'Callback', @onOpenFile);
    handles.attributesButton = uicontrol(handles.datasetPanel, ...
        'Style', 'pushbutton', 'String', 'Attributes...', 'Enable', 'off', ...
        'Units', 'normalized', 'Position', layout.attributesButton, ...
        'Callback', @onShowAttributes);
    handles.fileText = uicontrol(handles.datasetPanel, ...
        'Style', 'text', 'String', 'No file open', ...
        'Units', 'normalized', 'Position', layout.fileText, ...
        'HorizontalAlignment', 'left', 'BackgroundColor', background);

    uicontrol(handles.variablesPanel, 'Style', 'text', ...
        'String', 'Grouped alphabetically by dimension', ...
        'Units', 'normalized', 'Position', layout.variablesLabel, ...
        'HorizontalAlignment', 'left', 'FontWeight', 'bold', ...
        'ForegroundColor', accent, 'BackgroundColor', background);
    handles.variableList = uicontrol(handles.variablesPanel, ...
        'Style', 'listbox', 'String', {'(open a file)'}, ...
        'Units', 'normalized', 'Position', layout.variableList, ...
        'TooltipString', ...
        'Expand a 1D/2D/3D/4D category and select a variable', ...
        'Callback', @onVariableChanged, 'BackgroundColor', [1, 1, 1]);

    uicontrol(handles.slicePanel, 'Style', 'text', 'String', 'X axis', ...
        'Units', 'normalized', 'Position', layout.xLabel, ...
        'HorizontalAlignment', 'left', 'BackgroundColor', background);
    handles.xPopup = uicontrol(handles.slicePanel, ...
        'Style', 'popupmenu', 'String', {'(none)'}, ...
        'Units', 'normalized', 'Position', layout.xPopup, ...
        'Callback', @onAxesChanged, 'BackgroundColor', [1, 1, 1]);
    uicontrol(handles.slicePanel, 'Style', 'text', 'String', 'Y axis', ...
        'Units', 'normalized', 'Position', layout.yLabel, ...
        'HorizontalAlignment', 'left', 'BackgroundColor', background);
    handles.yPopup = uicontrol(handles.slicePanel, ...
        'Style', 'popupmenu', 'String', {'(none)'}, ...
        'Units', 'normalized', 'Position', layout.yPopup, ...
        'Callback', @onAxesChanged, 'BackgroundColor', [1, 1, 1]);

    uicontrol(handles.slicePanel, 'Style', 'text', 'String', 'Plane', ...
        'Units', 'normalized', 'Position', layout.planeLabel, ...
        'HorizontalAlignment', 'left', 'BackgroundColor', background);
    handles.planePopup = uicontrol(handles.slicePanel, ...
        'Style', 'popupmenu', 'String', {'Manual plane', 'XY plane', 'XZ plane', 'YZ plane'}, ...
        'Units', 'normalized', 'Position', layout.planePopup, ...
        'TooltipString', 'Quickly select the slice plane', ...
        'Callback', @onPlaneChanged, 'BackgroundColor', [1, 1, 1]);

    handles.fixedLabel = uicontrol(handles.slicePanel, ...
        'Style', 'text', 'String', 'Cut axis', ...
        'Units', 'normalized', 'Position', layout.fixedLabel, ...
        'HorizontalAlignment', 'left', 'BackgroundColor', background);
    handles.fixedPopup = uicontrol(handles.slicePanel, ...
        'Style', 'popupmenu', 'String', {'(none)'}, 'Tag', 'mcviewCutAxis', ...
        'Units', 'normalized', 'Position', layout.fixedPopup, ...
        'Callback', @onFixedDimensionChanged, 'BackgroundColor', [1, 1, 1]);
    handles.cutValueLabel = uicontrol(handles.slicePanel, ...
        'Style', 'text', 'String', 'Value', ...
        'Units', 'normalized', 'Position', layout.cutValueLabel, ...
        'HorizontalAlignment', 'left', 'BackgroundColor', background);
    handles.cutModePopup = uicontrol(handles.slicePanel, ...
        'Style', 'popupmenu', 'String', {'Index', 'Coordinate'}, ...
        'Value', 1, 'Tag', 'mcviewCutMode', ...
        'Units', 'normalized', 'Position', layout.cutModePopup, ...
        'TooltipString', 'Interpret the value as an index or physical coordinate', ...
        'Callback', @onCutModeChanged, 'BackgroundColor', [1, 1, 1]);
    handles.fixedEdit = uicontrol(handles.slicePanel, ...
        'Style', 'edit', 'String', '1', 'Tag', 'mcviewCutValue', ...
        'Units', 'normalized', 'Position', layout.fixedEdit, ...
        'Callback', @onIndexEdited, 'BackgroundColor', [1, 1, 1]);
    handles.applyCutButton = uicontrol(handles.slicePanel, ...
        'Style', 'pushbutton', 'String', 'Go', 'Enable', 'off', ...
        'Tag', 'mcviewApplyCut', ...
        'Units', 'normalized', 'Position', layout.applyCutButton, ...
        'TooltipString', 'Apply the slice value', ...
        'Callback', @onApplyCut);
    handles.cutPreviousButton = uicontrol(handles.slicePanel, ...
        'Style', 'pushbutton', 'String', '<', 'Enable', 'off', ...
        'Tag', 'mcviewCutPrevious', ...
        'Units', 'normalized', 'Position', layout.cutPreviousButton, ...
        'TooltipString', 'Previous slice along the orthogonal axis', ...
        'Callback', @(~, ~) stepCut(-1));
    handles.fixedSlider = uicontrol(handles.slicePanel, ...
        'Style', 'slider', 'Min', 1, 'Max', 2, 'Value', 1, ...
        'SliderStep', [1, 1], 'Enable', 'off', ...
        'Units', 'normalized', 'Position', layout.fixedSlider, ...
        'Callback', @onIndexSlid);
    handles.cutNextButton = uicontrol(handles.slicePanel, ...
        'Style', 'pushbutton', 'String', '>', 'Enable', 'off', ...
        'Tag', 'mcviewCutNext', ...
        'Units', 'normalized', 'Position', layout.cutNextButton, ...
        'TooltipString', 'Next slice along the orthogonal axis', ...
        'Callback', @(~, ~) stepCut(1));
    handles.fixedValueText = uicontrol(handles.slicePanel, ...
        'Style', 'text', 'String', '', 'Tag', 'mcviewSlicePosition', ...
        'Units', 'normalized', 'Position', layout.fixedValueText, ...
        'HorizontalAlignment', 'left', 'BackgroundColor', background, ...
        'ForegroundColor', [0.25, 0.25, 0.25]);

    handles.scanLabel = uicontrol(handles.timePanel, ...
        'Style', 'text', 'String', 'Time axis', ...
        'Units', 'normalized', 'Position', layout.scanLabel, ...
        'HorizontalAlignment', 'left', 'BackgroundColor', background);
    handles.scanPopup = uicontrol(handles.timePanel, ...
        'Style', 'popupmenu', 'String', {'(no time axis)'}, ...
        'Tag', 'mcviewScanDimension', 'Enable', 'off', ...
        'Units', 'normalized', 'Position', layout.scanPopup, ...
        'Callback', @onScanDimensionChanged, 'BackgroundColor', [1, 1, 1]);
    handles.scanSlider = uicontrol(handles.timePanel, ...
        'Style', 'slider', 'Min', 1, 'Max', 2, 'Value', 1, ...
        'SliderStep', [1, 1], 'Enable', 'off', ...
        'Tag', 'mcviewScanSlider', ...
        'Units', 'normalized', 'Position', layout.scanSlider, ...
        'Callback', @onScanSlid);
    handles.scanValueText = uicontrol(handles.timePanel, ...
        'Style', 'text', 'String', '', 'Tag', 'mcviewScanPosition', ...
        'Units', 'normalized', 'Position', layout.scanValueText, ...
        'HorizontalAlignment', 'left', 'BackgroundColor', background, ...
        'ForegroundColor', [0.25, 0.25, 0.25]);

    handles.firstButton = uicontrol(handles.timePanel, ...
        'Style', 'pushbutton', 'String', '|<', 'Enable', 'off', ...
        'Units', 'normalized', 'Position', layout.firstButton, ...
        'TooltipString', 'First position', 'Callback', @(~, ~) stepFrame('first'));
    handles.previousButton = uicontrol(handles.timePanel, ...
        'Style', 'pushbutton', 'String', '<', 'Enable', 'off', ...
        'Units', 'normalized', 'Position', layout.previousButton, ...
        'TooltipString', 'Previous position', ...
        'Callback', @(~, ~) stepFrame(-1, false));
    handles.playButton = uicontrol(handles.timePanel, ...
        'Style', 'pushbutton', 'String', 'Play', 'Enable', 'off', ...
        'Tag', 'mcviewPlay', ...
        'Units', 'normalized', 'Position', layout.playButton, ...
        'TooltipString', 'Start or stop animation', 'Callback', @onPlay);
    handles.nextButton = uicontrol(handles.timePanel, ...
        'Style', 'pushbutton', 'String', '>', 'Enable', 'off', ...
        'Units', 'normalized', 'Position', layout.nextButton, ...
        'TooltipString', 'Next position', ...
        'Callback', @(~, ~) stepFrame(1, false));
    handles.lastButton = uicontrol(handles.timePanel, ...
        'Style', 'pushbutton', 'String', '>|', 'Enable', 'off', ...
        'Units', 'normalized', 'Position', layout.lastButton, ...
        'TooltipString', 'Last position', 'Callback', @(~, ~) stepFrame('last'));

    uicontrol(handles.colorPanel, 'Style', 'text', 'String', 'Colormap', ...
        'Units', 'normalized', 'Position', layout.colormapLabel, ...
        'HorizontalAlignment', 'left', 'BackgroundColor', background);
    handles.colormapPopup = uicontrol(handles.colorPanel, ...
        'Style', 'popupmenu', ...
        'String', {'parula', 'diverging', 'jet', 'hot', 'cool', 'gray'}, ...
        'Units', 'normalized', 'Position', layout.colormapPopup, ...
        'Callback', @onDisplayChanged, 'BackgroundColor', [1, 1, 1]);
    handles.autoLimits = uicontrol(handles.colorPanel, ...
        'Style', 'checkbox', 'String', 'Automatic color limits', 'Value', 1, ...
        'Units', 'normalized', 'Position', layout.autoLimits, ...
        'Callback', @onLimitsModeChanged, 'BackgroundColor', background);
    uicontrol(handles.colorPanel, 'Style', 'text', 'String', 'Min', ...
        'Units', 'normalized', 'Position', layout.minLabel, ...
        'HorizontalAlignment', 'left', 'BackgroundColor', background);
    handles.minEdit = uicontrol(handles.colorPanel, ...
        'Style', 'edit', 'String', '', 'Enable', 'off', ...
        'Units', 'normalized', 'Position', layout.minEdit, ...
        'Callback', @onDisplayChanged, 'BackgroundColor', [1, 1, 1]);
    uicontrol(handles.colorPanel, 'Style', 'text', 'String', 'Max', ...
        'Units', 'normalized', 'Position', layout.maxLabel, ...
        'HorizontalAlignment', 'left', 'BackgroundColor', background);
    handles.maxEdit = uicontrol(handles.colorPanel, ...
        'Style', 'edit', 'String', '', 'Enable', 'off', ...
        'Units', 'normalized', 'Position', layout.maxEdit, ...
        'Callback', @onDisplayChanged, 'BackgroundColor', [1, 1, 1]);
    handles.statusText = uicontrol(figureHandle, ...
        'Style', 'text', 'String', '', 'Visible', 'off', ...
        'Units', 'normalized', 'Position', layout.statusText, ...
        'HorizontalAlignment', 'left', 'BackgroundColor', background, ...
        'ForegroundColor', [0.25, 0.25, 0.25]);

    uicontrol(handles.displayPanel, 'Style', 'text', 'String', 'Transform', ...
        'Units', 'normalized', 'Position', layout.transformLabel, ...
        'HorizontalAlignment', 'left', 'BackgroundColor', background);
    handles.transformPopup = uicontrol(handles.displayPanel, ...
        'Style', 'popupmenu', ...
        'String', {'Linear', 'Emphasize lows', 'Emphasize highs', 'Log10'}, ...
        'Units', 'normalized', 'Position', layout.transformPopup, ...
        'Callback', @onDisplayChanged, 'BackgroundColor', [1, 1, 1]);
    uicontrol(handles.displayPanel, 'Style', 'text', ...
        'String', 'Interpolation', 'Units', 'normalized', ...
        'Position', layout.interpolationLabel, ...
        'HorizontalAlignment', 'left', 'BackgroundColor', background);
    handles.interpolationPopup = uicontrol(handles.displayPanel, ...
        'Style', 'popupmenu', 'String', {'Pixel', 'Bilinear'}, ...
        'Tag', 'mcviewInterpolation', ...
        'Units', 'normalized', 'Position', layout.interpolationPopup, ...
        'Callback', @onDisplayChanged, 'BackgroundColor', [1, 1, 1]);
    handles.invertColors = uicontrol(handles.displayPanel, ...
        'Style', 'checkbox', 'String', 'Invert colors', ...
        'Units', 'normalized', 'Position', layout.invertColors, ...
        'Callback', @onDisplayChanged, 'BackgroundColor', background);
    handles.flipHorizontal = uicontrol(handles.displayPanel, ...
        'Style', 'checkbox', 'String', 'Flip X', 'Value', 0, ...
        'Tag', 'mcviewFlipX', ...
        'Units', 'normalized', 'Position', layout.flipHorizontal, ...
        'Callback', @onDisplayChanged, 'BackgroundColor', background);
    handles.flipVertical = uicontrol(handles.displayPanel, ...
        'Style', 'checkbox', 'String', 'Flip Y', 'Value', 0, ...
        'Tag', 'mcviewFlipY', ...
        'Units', 'normalized', 'Position', layout.flipVertical, ...
        'Callback', @onDisplayChanged, 'BackgroundColor', background);
    handles.profileButton = uicontrol(handles.actionsPanel, ...
        'Style', 'pushbutton', 'String', '1D profile', 'Enable', 'off', ...
        'Units', 'normalized', 'Position', layout.profileButton, ...
        'TooltipString', 'Plot the selected point along the time axis', ...
        'Callback', @onProfile);
    handles.hovmollerButton = uicontrol(handles.actionsPanel, ...
        'Style', 'pushbutton', 'String', 'Hovmoller...', 'Enable', 'off', ...
        'Tag', 'mcviewHovmoller', ...
        'Units', 'normalized', 'Position', layout.hovmollerButton, ...
        'TooltipString', ...
        ['Choose a horizontal, vertical, diagonal, or freely drawn transect ' ...
         'and plot distance against time'], ...
        'Callback', @onHovmoller);
    handles.compareButton = uicontrol(handles.actionsPanel, ...
        'Style', 'pushbutton', 'String', 'Compare', 'Enable', 'off', ...
        'Units', 'normalized', 'Position', layout.compareButton, ...
        'TooltipString', 'Place beside, subtract, or divide by a second variable', ...
        'Callback', @onCompare);
    handles.exportButton = uicontrol(handles.actionsPanel, ...
        'Style', 'pushbutton', 'String', 'Export...', 'Tag', 'mcviewExport', ...
        'Units', 'normalized', 'Position', layout.exportButton, ...
        'TooltipString', 'Export the current view or selected variable', ...
        'Callback', @onExportMenu);

    uicontrol(handles.overlayPanel, 'Style', 'text', 'String', 'Coastlines', ...
        'Units', 'normalized', 'Position', layout.mapLabel, ...
        'HorizontalAlignment', 'left', 'FontWeight', 'bold', ...
        'ForegroundColor', accent, 'BackgroundColor', background);
    handles.showCoast = uicontrol(handles.overlayPanel, ...
        'Style', 'checkbox', 'String', 'Show', 'Value', 1, ...
        'Tag', 'mcviewShowCoast', ...
        'Units', 'normalized', 'Position', layout.showCoast, ...
        'TooltipString', 'Show or hide Natural Earth coastlines', ...
        'Callback', @onCoastCheckbox, 'BackgroundColor', background);
    handles.coastColorLabel = uicontrol(handles.overlayPanel, ...
        'Style', 'text', 'String', 'Color', ...
        'Units', 'normalized', 'Position', layout.coastColorLabel, ...
        'HorizontalAlignment', 'left', 'BackgroundColor', background);
    handles.coastColorPopup = uicontrol(handles.overlayPanel, ...
        'Style', 'popupmenu', ...
        'String', {'Black', 'White', 'Red', 'Gray', 'Blue', ...
            'Green', 'Yellow', 'Magenta', 'Cyan'}, ...
        'Value', 1, 'Tag', 'mcviewCoastColor', ...
        'Units', 'normalized', 'Position', layout.coastColorPopup, ...
        'TooltipString', 'Natural Earth coastline color', ...
        'Callback', @onCoastColorChanged, 'BackgroundColor', [1, 1, 1]);
    handles.coastWidthLabel = uicontrol(handles.overlayPanel, ...
        'Style', 'text', 'String', 'Width', ...
        'Units', 'normalized', 'Position', layout.coastWidthLabel, ...
        'HorizontalAlignment', 'left', 'BackgroundColor', background);
    handles.coastWidthPopup = uicontrol(handles.overlayPanel, ...
        'Style', 'popupmenu', 'String', {'0.5', '0.75', '1.0', '1.5', '2.0'}, ...
        'Value', 2, 'Tag', 'mcviewCoastWidth', ...
        'Units', 'normalized', 'Position', layout.coastWidthPopup, ...
        'TooltipString', 'Natural Earth coastline line width', ...
        'Callback', @onCoastWidthChanged, 'BackgroundColor', [1, 1, 1]);
    uicontrol(handles.overlayPanel, 'Style', 'text', 'String', 'Contours', ...
        'Units', 'normalized', 'Position', layout.contourLabel, ...
        'HorizontalAlignment', 'left', 'FontWeight', 'bold', ...
        'ForegroundColor', accent, 'BackgroundColor', background);
    handles.showContours = uicontrol(handles.overlayPanel, ...
        'Style', 'checkbox', 'String', 'Show', 'Value', 0, ...
        'Enable', 'off', 'Tag', 'mcviewShowContours', ...
        'Units', 'normalized', 'Position', layout.showContours, ...
        'TooltipString', 'Overlay contour lines; advanced settings are in Plot', ...
        'Callback', @onContourCheckbox, 'BackgroundColor', background);
    uicontrol(handles.overlayPanel, 'Style', 'text', 'String', 'Levels', ...
        'Units', 'normalized', 'Position', layout.contourLevelLabel, ...
        'HorizontalAlignment', 'left', 'BackgroundColor', background);
    handles.contourLevelPopup = uicontrol(handles.overlayPanel, ...
        'Style', 'popupmenu', 'String', {'8', '12', '20', '30'}, ...
        'Value', 2, 'Enable', 'off', 'Tag', 'mcviewContourLevels', ...
        'Units', 'normalized', 'Position', layout.contourLevelPopup, ...
        'TooltipString', 'Number of contour levels', ...
        'Callback', @onContourLevelPopup, 'BackgroundColor', [1, 1, 1]);
    uicontrol(handles.overlayPanel, 'Style', 'text', 'String', 'Color', ...
        'Units', 'normalized', 'Position', layout.contourColorLabel, ...
        'HorizontalAlignment', 'left', 'BackgroundColor', background);
    handles.contourColorPopup = uicontrol(handles.overlayPanel, ...
        'Style', 'popupmenu', ...
        'String', {'Black', 'White', 'Red', 'Gray', 'Blue', ...
            'Green', 'Yellow', 'Magenta', 'Cyan'}, ...
        'Value', 2, 'Enable', 'off', 'Tag', 'mcviewContourColor', ...
        'Units', 'normalized', 'Position', layout.contourColorPopup, ...
        'TooltipString', 'Contour line color', ...
        'Callback', @onContourColor, 'BackgroundColor', [1, 1, 1]);
    uicontrol(handles.overlayPanel, 'Style', 'text', 'String', 'Style', ...
        'Units', 'normalized', 'Position', layout.contourStyleLabel, ...
        'HorizontalAlignment', 'left', 'BackgroundColor', background);
    handles.contourStylePopup = uicontrol(handles.overlayPanel, ...
        'Style', 'popupmenu', ...
        'String', {'Solid', 'Dashed', 'Dotted', 'Dash-dot'}, ...
        'Value', 2, 'Enable', 'off', 'Tag', 'mcviewContourStyle', ...
        'Units', 'normalized', 'Position', layout.contourStylePopup, ...
        'TooltipString', 'Contour line style', ...
        'Callback', @onContourStyle, 'BackgroundColor', [1, 1, 1]);
    uicontrol(handles.overlayPanel, 'Style', 'text', 'String', 'Width', ...
        'Units', 'normalized', 'Position', layout.contourWidthLabel, ...
        'HorizontalAlignment', 'left', 'BackgroundColor', background);
    handles.contourWidthPopup = uicontrol(handles.overlayPanel, ...
        'Style', 'popupmenu', 'String', {'0.5', '0.75', '1.0', '1.5', '2.0'}, ...
        'Value', 3, 'Enable', 'off', 'Tag', 'mcviewContourWidth', ...
        'Units', 'normalized', 'Position', layout.contourWidthPopup, ...
        'TooltipString', 'Contour line width', ...
        'Callback', @onContourWidth, 'BackgroundColor', [1, 1, 1]);
    uicontrol(handles.overlayPanel, 'Style', 'text', 'String', 'Vectors', ...
        'Units', 'normalized', 'Position', layout.vectorLabel, ...
        'HorizontalAlignment', 'left', 'FontWeight', 'bold', ...
        'ForegroundColor', accent, 'BackgroundColor', background);
    handles.vectorButton = uicontrol(handles.overlayPanel, ...
        'Style', 'pushbutton', 'String', 'Select U/V...', 'Enable', 'off', ...
        'Tag', 'mcviewConfigureVectorsButton', ...
        'Units', 'normalized', 'Position', layout.vectorButton, ...
        'TooltipString', 'Choose U/V components for a vector arrow overlay', ...
        'Callback', @onConfigureVectors);
    handles.showVectors = uicontrol(handles.overlayPanel, ...
        'Style', 'checkbox', 'String', 'Show', 'Value', 0, ...
        'Enable', 'off', 'Tag', 'mcviewShowVectorsCheckbox', ...
        'Units', 'normalized', 'Position', layout.showVectors, ...
        'TooltipString', 'Show or hide the configured vector arrows', ...
        'Callback', @onVectorCheckbox, 'BackgroundColor', background);
    handles.vectorColorLabel = uicontrol(handles.overlayPanel, ...
        'Style', 'text', 'String', 'Color', 'Enable', 'off', ...
        'Units', 'normalized', 'Position', layout.vectorColorLabel, ...
        'HorizontalAlignment', 'left', 'BackgroundColor', background);
    handles.vectorColorPopup = uicontrol(handles.overlayPanel, ...
        'Style', 'popupmenu', ...
        'String', {'Black', 'White', 'Red', 'Gray', 'Blue', ...
            'Green', 'Yellow', 'Magenta', 'Cyan'}, ...
        'Value', 1, 'Enable', 'off', 'Tag', 'mcviewVectorColor', ...
        'Units', 'normalized', 'Position', layout.vectorColorPopup, ...
        'TooltipString', 'Vector arrow color', ...
        'Callback', @onVectorColor, 'BackgroundColor', [1, 1, 1]);
    handles.vectorDensityLabel = uicontrol(handles.overlayPanel, ...
        'Style', 'text', 'String', 'Density', 'Enable', 'off', ...
        'Units', 'normalized', 'Position', layout.vectorDensityLabel, ...
        'HorizontalAlignment', 'left', 'BackgroundColor', background);
    handles.vectorDensityPopup = uicontrol(handles.overlayPanel, ...
        'Style', 'popupmenu', 'String', {'Sparse', 'Medium', 'Dense'}, ...
        'Value', 2, 'Enable', 'off', 'Tag', 'mcviewVectorDensity', ...
        'Units', 'normalized', 'Position', layout.vectorDensityPopup, ...
        'TooltipString', 'Number of arrows across the longest dimension', ...
        'Callback', @onVectorDensityPopup, 'BackgroundColor', [1, 1, 1]);
    handles.vectorScaleLabel = uicontrol(handles.overlayPanel, ...
        'Style', 'text', 'String', 'Scale', 'Enable', 'off', ...
        'Units', 'normalized', 'Position', layout.vectorScaleLabel, ...
        'HorizontalAlignment', 'left', 'BackgroundColor', background);
    handles.vectorScalePopup = uicontrol(handles.overlayPanel, ...
        'Style', 'popupmenu', 'String', {'0.5x', '1x', '2x'}, ...
        'Value', 2, 'Enable', 'off', 'Tag', 'mcviewVectorScale', ...
        'Units', 'normalized', 'Position', layout.vectorScalePopup, ...
        'TooltipString', 'Vector arrow scale', ...
        'Callback', @onVectorScalePopup, 'BackgroundColor', [1, 1, 1]);

    handles.axes = axes('Parent', handles.plotPanel, 'Units', 'normalized', ...
        'Position', layout.axes, 'Box', 'on');
    handles.detailsText = uicontrol(handles.detailsPanel, ...
        'Style', 'text', 'String', '', 'Tag', 'mcviewDetails', ...
        'Units', 'normalized', 'Position', layout.detailsText, ...
        'HorizontalAlignment', 'left', 'BackgroundColor', [1, 1, 1], ...
        'ForegroundColor', [0.25, 0.25, 0.25]);
    handles.cursorText = uicontrol(handles.detailsPanel, ...
        'Style', 'text', 'String', '', 'Tag', 'mcviewCursorReadout', ...
        'Units', 'normalized', 'Position', layout.cursorText, ...
        'HorizontalAlignment', 'left', 'BackgroundColor', [1, 1, 1], ...
        'ForegroundColor', [0.12, 0.36, 0.58], 'FontSize', 9);
    handles.cursorValueText = uicontrol(handles.detailsPanel, ...
        'Style', 'text', 'String', '', 'Tag', 'mcviewCursorValue', ...
        'Units', 'normalized', 'Position', layout.cursorValueText, ...
        'HorizontalAlignment', 'left', 'BackgroundColor', [1, 1, 1], ...
        'ForegroundColor', [0.12, 0.36, 0.58], 'FontSize', 9);

    state = struct();
    state.environment = environment;
    state.handles = handles;
    state.filename = '';
    state.info = [];
    state.variableIndex = 0;
    state.variableTreeExpanded = {};
    state.variableTreeVariableIndices = 0;
    state.variableTreeGroupPaths = {''};
    state.xDimension = 0;
    state.yDimension = 0;
    state.cutDimension = 0;
    state.activePlane = '';
    state.indices = [];
    state.fixedDimensions = [];
    state.scanDimensions = [];
    state.scanDimension = 0;
    state.isPlaying = false;
    state.renderedData = [];
    state.xCoordinate = [];
    state.yCoordinate = [];
    state.axesInfo = struct('x', [], 'y', []);
    state.clickedPoint = [];
    state.clickedPointLabel = '';
    state.profileFigure = [];
    state.profileAxes = [];
    state.profiles = {};
    state.profileAxisName = '';
    state.animationDelay = 0.08;
    state.animationDirection = 1;
    state.animationLoop = true;
    state.followGrowingFile = false;
    state.sliceCacheKeys = {};
    state.sliceCacheValues = {};
    state.sliceCacheBytes = [];
    state.sliceCacheLimit = 24;
    state.sliceCacheMaxBytes = 256 * 1024 * 1024;
    state.rangeMode = 'slice';
    state.rangeCacheKeys = {};
    state.rangeCacheValues = {};
    state.plotOptions = struct('renderMode', 'image', ...
        'contourCount', 12, 'contourLabels', false, ...
        'contourColor', mcv.coastlineColor('White'), ...
        'contourLineStyle', '--', 'contourLineWidth', 1.0);
    state.vectorOptions = struct('enabled', false, ...
        'uVariableIndex', 0, 'vVariableIndex', 0, ...
        'density', 20, 'scale', 0.9, ...
        'color', mcv.coastlineColor('Black'));
    state.geoOptions = struct('showCoast', true, ...
        'coastColor', mcv.coastlineColor('Black'), ...
        'coastLineWidth', 0.75, ...
        'wrapLongitude', true, 'projection', 'auto');
    state.geoInfo = struct('isGeographic', false);
    state.maxDisplayPixels = 750000;
    state.displaySampling = struct('xIndices', [], 'yIndices', [], ...
        'wasDownsampled', false);
    state.cancelRequested = false;
    guidata(figureHandle, state);
    set(figureHandle, 'WindowButtonMotionFcn', @onPointerMoved);
    clearVariableSelection();
    setStatus('Open a dataset and select a variable.', false);

    if ~isempty(initialFilename)
        openDataset(initialFilename);
    end

    function onOpenFile(~, ~)
        [name, folder] = uigetfile( ...
            {'*.nc;*.nc4;*.cdf', 'File NetCDF (*.nc, *.nc4, *.cdf)'; ...
             '*.*', 'All files'}, ...
            'Open one or more NetCDF datasets', 'MultiSelect', 'on');
        if isequal(name, 0)
            return;
        end
        if iscell(name)
            filenames = cell(1, numel(name));
            for fileIndex = 1:numel(name)
                filenames{fileIndex} = fullfile(folder, name{fileIndex});
            end
            openDataset(filenames);
        else
            openDataset(fullfile(folder, name));
        end
    end

    function openDataset(filename)
        setStatus('Reading metadata...', false);
        drawnow();
        try
            info = mcv.readDatasetInfo(filename);
            if numel(info.FileNames) == 1
                datasetSource = info.FileNames{1};
            else
                datasetSource = info.FileNames;
            end
            current = guidata(figureHandle);
            if ~isempty(current.profileFigure) && ishandle(current.profileFigure)
                delete(current.profileFigure);
            end
            current.filename = datasetSource;
            current.info = info;
            current.variableIndex = 0;
            [treeLabels, treeVariableIndices, treeGroupPaths, treeExpanded] = ...
                mcv.variableTreeRows(info);
            current.variableTreeExpanded = treeExpanded;
            current.variableTreeVariableIndices = treeVariableIndices;
            current.variableTreeGroupPaths = treeGroupPaths;
            current.xDimension = 0;
            current.yDimension = 0;
            current.indices = [];
            current.fixedDimensions = [];
            current.scanDimensions = [];
            current.scanDimension = 0;
            current.clickedPoint = [];
            current.clickedPointLabel = '';
            current.isPlaying = false;
            current.profileFigure = [];
            current.profileAxes = [];
            current.profiles = {};
            current.profileAxisName = '';
            current.sliceCacheKeys = {};
            current.sliceCacheValues = {};
            current.sliceCacheBytes = [];
            current.rangeCacheKeys = {};
            current.rangeCacheValues = {};
            current.vectorOptions.enabled = false;
            current.vectorOptions.uVariableIndex = 0;
            current.vectorOptions.vVariableIndex = 0;
            guidata(figureHandle, current);

            set(handles.variableList, 'String', treeLabels, 'Value', 1);
            if iscell(datasetSource)
                fileLabel = sprintf('%d file: %s', numel(datasetSource), datasetSource{1});
                fileTooltip = strjoin(datasetSource, sprintf('\n'));
            else
                fileLabel = datasetSource;
                fileTooltip = datasetSource;
            end
            set(handles.fileText, 'String', fileLabel, 'TooltipString', fileTooltip);
            datasetTitle = mcv.getAttribute(info, 'title', '');
            if isnumeric(datasetTitle), datasetTitle = num2str(datasetTitle); end
            if isempty(datasetTitle)
                windowTitle = sprintf('MCVIEW - %s', fileLabel);
            else
                windowTitle = sprintf('MCVIEW - %s - %s', char(datasetTitle), fileLabel);
            end
            set(figureHandle, 'Name', windowTitle);
            set(handles.attributesButton, 'Enable', 'on');
            set(handles.compareButton, 'Enable', 'off');
            if isempty(info.Variables)
                clearVariableSelection();
                setStatus('The dataset contains no readable variables.', true);
            else
                clearVariableSelection();
                setStatus('Dataset opened. Select a variable.', false);
            end
        catch exception
            setStatus(exception.message, true);
        end
    end

    function onVariableChanged(source, ~)
        stopPlayback();
        selectedRow = get(source, 'Value');
        current = guidata(figureHandle);
        if selectedRow < 1 || ...
                selectedRow > numel(current.variableTreeVariableIndices)
            return;
        end
        groupPath = current.variableTreeGroupPaths{selectedRow};
        if ~isempty(groupPath)
            match = find(strcmp(current.variableTreeExpanded, groupPath), 1);
            if isempty(match)
                current.variableTreeExpanded{end + 1} = groupPath;
            else
                current.variableTreeExpanded(match) = [];
            end
            guidata(figureHandle, current);
            rebuildVariableTree(current.variableIndex);
            return;
        end
        variableIndex = current.variableTreeVariableIndices(selectedRow);
        if variableIndex == 0
            clearVariableSelection();
        else
            selectVariable(variableIndex);
        end
    end

    function rebuildVariableTree(selectedVariableIndex)
        current = guidata(figureHandle);
        [labels, variableIndices, groupPaths] = mcv.variableTreeRows( ...
            current.info, current.variableTreeExpanded);
        current.variableTreeVariableIndices = variableIndices;
        current.variableTreeGroupPaths = groupPaths;
        guidata(figureHandle, current);

        selectedRow = find(variableIndices == selectedVariableIndex & ...
            variableIndices > 0, 1);
        if isempty(selectedRow)
            set(handles.variableList, 'String', labels, 'Value', 1);
            if selectedVariableIndex > 0
                clearVariableSelection();
            end
            return;
        end
        set(handles.variableList, 'String', labels, 'Value', selectedRow);
    end

    function onShowAttributes(~, ~)
        current = guidata(figureHandle);
        if current.variableIndex == 0
            mcv.showAttributes(current.info, struct([]));
        else
            mcv.showAttributes(current.info, ...
                current.info.Variables(current.variableIndex));
        end
    end

    function selectVariable(index)
        current = guidata(figureHandle);
        if isempty(current.info) || isempty(current.info.Variables)
            return;
        end
        index = max(1, min(index, numel(current.info.Variables)));
        variableInfo = current.info.Variables(index);
        [xDimension, yDimension] = ...
            mcv.chooseVariablePlotDimensions(current.info, variableInfo);

        current.variableIndex = index;
        current.xDimension = xDimension;
        current.yDimension = yDimension;
        current.cutDimension = 0;
        current.activePlane = '';
        current.scanDimensions = [];
        current.scanDimension = 0;
        current.indices = ones(1, numel(variableInfo.Dimensions));
        current.clickedPoint = [];
        guidata(figureHandle, current);
        selectedRow = find(current.variableTreeVariableIndices == index, 1);
        if ~isempty(selectedRow)
            set(handles.variableList, 'Value', selectedRow);
        end
        set(handles.compareButton, 'Enable', onOff(numel(current.info.Variables) > 1));
        set(handles.planePopup, 'Value', 1);
        updateDimensionControls();
        renderSelection();
    end

    function clearVariableSelection()
        current = guidata(figureHandle);
        current.variableIndex = 0;
        current.xDimension = 0;
        current.yDimension = 0;
        current.cutDimension = 0;
        current.activePlane = '';
        current.indices = [];
        current.fixedDimensions = [];
        current.scanDimensions = [];
        current.scanDimension = 0;
        current.renderedData = [];
        current.xCoordinate = [];
        current.yCoordinate = [];
        current.axesInfo = struct('x', [], 'y', []);
        current.clickedPoint = [];
        current.clickedPointLabel = '';
        guidata(figureHandle, current);
        set(handles.variableList, 'Value', 1);
        set(handles.xPopup, 'String', {'(none)'}, 'Value', 1, 'Enable', 'off');
        set(handles.yPopup, 'String', {'(none)'}, 'Value', 1, 'Enable', 'off');
        set(handles.planePopup, 'Value', 1, 'Enable', 'off');
        set(handles.fixedPopup, 'String', {'(none)'}, ...
            'Value', 1, 'Enable', 'off');
        set(handles.cutModePopup, 'Value', 1, 'Enable', 'off');
        set(handles.fixedEdit, 'String', '1', 'Enable', 'off');
        set(handles.applyCutButton, 'Enable', 'off');
        set(handles.cutPreviousButton, 'Enable', 'off');
        set(handles.cutNextButton, 'Enable', 'off');
        set(handles.fixedSlider, 'Enable', 'off', 'Min', 1, 'Max', 2, 'Value', 1);
        set(handles.fixedLabel, 'String', 'Spatial slice', ...
            'TooltipString', '');
        set(handles.fixedValueText, 'String', '', 'TooltipString', '');
        set(handles.scanLabel, 'String', 'Time animation', ...
            'TooltipString', '');
        set(handles.scanValueText, 'String', '', 'TooltipString', '');
        set(handles.scanPopup, 'String', {'(no time axis)'}, ...
            'Value', 1, 'Enable', 'off');
        set(handles.scanSlider, 'Enable', 'off', ...
            'Min', 1, 'Max', 2, 'Value', 1);
        setPlaybackControls('off');
        set(handles.profileButton, 'Enable', 'off');
        set(handles.hovmollerButton, 'Enable', 'off');
        set(handles.compareButton, 'Enable', 'off');
        updatePlotControlAvailability();
        set(handles.detailsText, 'String', '');
        set(handles.cursorText, 'String', '');
        set(handles.cursorValueText, 'String', '');
        updateMapControlAvailability(struct('canShowCoast', false));
        showEmptyAxes('Select a variable from the left panel.');
    end

    function showEmptyAxes(message)
        removeViewerColorbar();
        cla(handles.axes);
        set(handles.axes, 'Visible', 'on', 'Box', 'on', ...
            'XLim', [0, 1], 'YLim', [0, 1], ...
            'XScale', 'linear', 'YScale', 'linear', 'YDir', 'normal', ...
            'DataAspectRatioMode', 'auto');
        xlabel(handles.axes, '');
        ylabel(handles.axes, '');
        title(handles.axes, '');
        if nargin > 0 && ~isempty(message)
            set(handles.statusText, 'String', message, ...
                'ForegroundColor', [0.25, 0.25, 0.25]);
        end
    end

    function value = onOff(condition)
        if condition, value = 'on'; else, value = 'off'; end
    end

    function updateDimensionControls()
        current = guidata(figureHandle);
        if current.variableIndex == 0
            return;
        end
        variableInfo = current.info.Variables(current.variableIndex);
        if isempty(variableInfo.Dimensions)
            dimensionNames = {};
        else
            dimensionNames = {variableInfo.Dimensions.Name};
        end
        popupNames = [{'(none)'}, dimensionNames];
        set(handles.xPopup, 'String', popupNames, ...
            'Value', current.xDimension + 1, 'Enable', 'on');
        set(handles.yPopup, 'String', popupNames, ...
            'Value', current.yDimension + 1, 'Enable', 'on');
        set(handles.planePopup, 'Enable', 'on');

        current.fixedDimensions = setdiff( ...
            1:numel(dimensionNames), [current.xDimension, current.yDimension], 'stable');
        if current.cutDimension > 0 && ...
                ~any(current.fixedDimensions == current.cutDimension)
            current.cutDimension = 0;
            current.activePlane = '';
        end

        if current.cutDimension == 0
            set(handles.fixedPopup, 'String', {'(none)'}, 'Value', 1, 'Enable', 'off');
            set(handles.cutModePopup, 'Enable', 'off');
            set(handles.applyCutButton, 'Enable', 'off');
        else
            cutLabel = dimensionControlLabel(variableInfo, current.cutDimension);
            set(handles.fixedPopup, 'String', {cutLabel}, ...
                'Value', 1, 'Enable', 'on');
            set(handles.cutModePopup, 'Enable', 'on');
            set(handles.applyCutButton, 'Enable', 'on');
        end

        availableScanDimensions = setdiff( ...
            current.fixedDimensions, current.cutDimension, 'stable');
        temporalDimension = mcv.findTemporalDimension(current.info, variableInfo);
        if temporalDimension > 0 && ...
                any(availableScanDimensions == temporalDimension)
            current.scanDimensions = temporalDimension;
        else
            current.scanDimensions = [];
        end
        if isempty(current.scanDimensions)
            current.scanDimension = 0;
            set(handles.scanPopup, 'String', {'(no time axis)'}, ...
                'Value', 1, 'Enable', 'off');
        else
            current.scanDimension = temporalDimension;
            scanLabel = dimensionControlLabel(variableInfo, temporalDimension);
            set(handles.scanPopup, 'String', {scanLabel}, ...
                'Value', 1, 'Enable', 'off');
        end
        guidata(figureHandle, current);
        syncCutControls();
        syncScanControls();
        updatePlotControlAvailability();
    end

    function label = dimensionControlLabel(variableInfo, dimension)
        current = guidata(figureHandle);
        axisInfo = mcv.readAxis(current.filename, current.info, ...
            variableInfo.Dimensions(dimension), variableInfo.Size(dimension), variableInfo);
        if isempty(axisInfo.units)
            label = sprintf('%s (1..%d)', ...
                variableInfo.Dimensions(dimension).Name, variableInfo.Size(dimension));
        else
            label = sprintf('%s [%s] (1..%d)', ...
                variableInfo.Dimensions(dimension).Name, axisInfo.units, ...
                variableInfo.Size(dimension));
        end
    end

    function onAxesChanged(~, ~)
        stopPlayback();
        set(handles.planePopup, 'Value', 1);
        current = guidata(figureHandle);
        xDimension = get(handles.xPopup, 'Value') - 1;
        yDimension = get(handles.yPopup, 'Value') - 1;
        if xDimension == 0 && yDimension > 0
            xDimension = yDimension;
            yDimension = 0;
        elseif xDimension > 0 && yDimension == xDimension
            yDimension = 0;
        end
        current.xDimension = xDimension;
        current.yDimension = yDimension;
        current.cutDimension = 0;
        current.activePlane = '';
        guidata(figureHandle, current);
        updateDimensionControls();
        renderSelection();
    end

    function onPlaneChanged(source, ~)
        selection = get(source, 'Value');
        if selection == 1
            return;
        end
        stopPlayback();
        current = guidata(figureHandle);
        if current.variableIndex == 0
            return;
        end
        variableInfo = current.info.Variables(current.variableIndex);
        mapping = mcv.findSpatialDimensions(current.info, variableInfo);
        [dimensions, cutDimension, planeName] = ...
            mcv.planeDimensions(mapping, selection);
        if any(dimensions == 0) || dimensions(1) == dimensions(2)
            setStatus(sprintf('The %s plane is not available for this variable.', planeName), true);
            set(source, 'Value', 1);
            return;
        end
        current.xDimension = dimensions(1);
        current.yDimension = dimensions(2);
        current.cutDimension = cutDimension;
        if cutDimension > 0
            current.indices(cutDimension) = mcv.defaultPlaneCutIndex( ...
                variableInfo, mapping, cutDimension, ...
                current.indices(cutDimension));
        end
        current.activePlane = planeName;
        current.clickedPoint = [];
        guidata(figureHandle, current);
        updateDimensionControls();
        renderSelection();
    end

    function onFixedDimensionChanged(~, ~)
        stopPlayback();
        syncCutControls();
    end

    function onCutModeChanged(~, ~)
        stopPlayback();
        syncCutControls();
    end

    function onApplyCut(~, ~)
        onIndexEdited(handles.fixedEdit, []);
    end

    function stepCut(direction)
        stopPlayback();
        current = guidata(figureHandle);
        if current.cutDimension == 0, return; end
        dimension = current.cutDimension;
        maximum = double(current.info.Variables(current.variableIndex).Size(dimension));
        nextValue = max(1, min(maximum, ...
            current.indices(dimension) + direction));
        setCutIndex(nextValue);
    end

    function onScanDimensionChanged(source, ~)
        stopPlayback();
        current = guidata(figureHandle);
        if isempty(current.scanDimensions), return; end
        selected = min(get(source, 'Value'), numel(current.scanDimensions));
        current.scanDimension = current.scanDimensions(selected);
        guidata(figureHandle, current);
        syncScanControls();
        renderSelection();
    end

    function onScanSlid(source, ~)
        stopPlayback();
        setScanIndex(round(get(source, 'Value')));
    end

    function syncScanControls()
        current = guidata(figureHandle);
        if current.variableIndex == 0 || current.scanDimension == 0
            set(handles.scanLabel, 'String', 'Time animation');
            set(handles.scanValueText, 'String', '', 'TooltipString', '');
            set(handles.scanSlider, 'Enable', 'off', ...
                'Min', 1, 'Max', 2, 'Value', 1);
            setPlaybackControls('off');
            return;
        end
        variableInfo = current.info.Variables(current.variableIndex);
        dimension = current.scanDimension;
        lengthCurrent = double(variableInfo.Size(dimension));
        value = current.indices(dimension);
        axisInfo = mcv.readAxis(current.filename, current.info, ...
            variableInfo.Dimensions(dimension), lengthCurrent, variableInfo);
        [titleText, valueText, tooltipText] = mcv.sliceControllerText( ...
            'Time', axisInfo, value, lengthCurrent);
        set(handles.scanLabel, 'String', titleText, ...
            'TooltipString', tooltipText);
        set(handles.scanValueText, 'String', valueText, ...
            'TooltipString', tooltipText);
        if lengthCurrent > 1
            sliderStep = [1 / (lengthCurrent - 1), ...
                min(1, 10 / (lengthCurrent - 1))];
            set(handles.scanSlider, 'Enable', 'on', ...
                'Min', 1, 'Max', lengthCurrent, 'Value', value, ...
                'SliderStep', sliderStep);
            setPlaybackControls('on');
            set(handles.firstButton, 'Enable', onOff(value > 1));
            set(handles.previousButton, 'Enable', onOff(value > 1));
            set(handles.nextButton, 'Enable', onOff(value < lengthCurrent));
            set(handles.lastButton, 'Enable', onOff(value < lengthCurrent));
        else
            set(handles.scanSlider, 'Enable', 'off', ...
                'Min', 1, 'Max', 2, 'Value', 1);
            setPlaybackControls('off');
        end
    end

    function setScanIndex(value)
        current = guidata(figureHandle);
        if current.scanDimension == 0, return; end
        dimension = current.scanDimension;
        maximum = double(current.info.Variables(current.variableIndex).Size(dimension));
        current.indices(dimension) = max(1, min(value, maximum));
        guidata(figureHandle, current);
        syncScanControls();
        renderSelection();
    end

    function syncCutControls()
        current = guidata(figureHandle);
        if current.cutDimension == 0 || current.variableIndex == 0
            set(handles.fixedSlider, 'Enable', 'off', 'Min', 1, 'Max', 2, 'Value', 1);
            set(handles.fixedEdit, 'Enable', 'off', 'String', '1');
            set(handles.cutModePopup, 'Enable', 'off');
            set(handles.applyCutButton, 'Enable', 'off');
            set(handles.cutPreviousButton, 'Enable', 'off');
            set(handles.cutNextButton, 'Enable', 'off');
            set(handles.fixedLabel, 'String', 'Spatial slice', ...
                'TooltipString', '');
            set(handles.fixedValueText, 'String', '', 'TooltipString', '');
            set(handles.fixedEdit, 'TooltipString', '');
            return;
        end
        dimension = current.cutDimension;
        lengthCurrent = double(current.info.Variables(current.variableIndex).Size(dimension));
        value = current.indices(dimension);
        if lengthCurrent > 1
            sliderStep = [1 / (lengthCurrent - 1), min(1, 10 / (lengthCurrent - 1))];
            set(handles.fixedSlider, 'Enable', 'on', 'Min', 1, 'Max', lengthCurrent, ...
                'Value', value, 'SliderStep', sliderStep);
            set(handles.cutPreviousButton, 'Enable', onOff(value > 1));
            set(handles.cutNextButton, 'Enable', onOff(value < lengthCurrent));
        else
            set(handles.fixedSlider, 'Enable', 'off', 'Min', 1, 'Max', 2, 'Value', 1);
            set(handles.cutPreviousButton, 'Enable', 'off');
            set(handles.cutNextButton, 'Enable', 'off');
        end
        variableInfo = current.info.Variables(current.variableIndex);
        axisInfo = mcv.readAxis(current.filename, current.info, ...
            variableInfo.Dimensions(dimension), lengthCurrent, variableInfo);
        if ~isempty(current.activePlane)
            controllerName = ['Slice ', current.activePlane];
        else
            controllerName = 'Spatial slice';
        end
        [titleText, valueText, tooltipText] = mcv.sliceControllerText( ...
            controllerName, axisInfo, value, lengthCurrent);
        set(handles.fixedLabel, 'String', titleText, ...
            'TooltipString', tooltipText);
        set(handles.fixedValueText, 'String', valueText, ...
            'TooltipString', tooltipText);
        coordinateMode = get(handles.cutModePopup, 'Value') == 2;
        if coordinateMode && ~isempty(axisInfo.values) && ...
                numel(axisInfo.values) >= value && isfinite(axisInfo.values(value))
            editValue = num2str(axisInfo.values(value), 10);
        else
            editValue = num2str(value);
        end
        set(handles.fixedEdit, 'Enable', 'on', 'String', editValue, ...
            'TooltipString', tooltipText);
    end

    function onIndexSlid(source, ~)
        stopPlayback();
        setCutIndex(round(get(source, 'Value')));
    end

    function onIndexEdited(source, ~)
        stopPlayback();
        value = str2double(get(source, 'String'));
        if ~isfinite(value)
            syncCutControls();
            return;
        end
        if get(handles.cutModePopup, 'Value') == 1
            setCutIndex(round(value));
            return;
        end
        current = guidata(figureHandle);
        dimension = current.cutDimension;
        variableInfo = current.info.Variables(current.variableIndex);
        axisInfo = mcv.readAxis(current.filename, current.info, ...
            variableInfo.Dimensions(dimension), variableInfo.Size(dimension), variableInfo);
        [nearestIndex, actualValue] = mcv.nearestCoordinateIndex( ...
            axisInfo.values, value);
        if isempty(nearestIndex)
            syncCutControls();
            return;
        end
        setCutIndex(nearestIndex);
        setStatus(sprintf('Requested coordinate %.10g; using %s[%d] = %.10g %s.', ...
            value, axisInfo.name, nearestIndex, actualValue, axisInfo.units), false);
    end

    function setCutIndex(value)
        current = guidata(figureHandle);
        if current.cutDimension == 0
            return;
        end
        dimension = current.cutDimension;
        maximum = double(current.info.Variables(current.variableIndex).Size(dimension));
        current.indices(dimension) = max(1, min(value, maximum));
        guidata(figureHandle, current);
        syncCutControls();
        renderSelection();
    end

    function onLimitsModeChanged(source, ~)
        if get(source, 'Value')
            set(handles.minEdit, 'Enable', 'off');
            set(handles.maxEdit, 'Enable', 'off');
        else
            set(handles.minEdit, 'Enable', 'on');
            set(handles.maxEdit, 'Enable', 'on');
        end
        renderSelection();
    end

    function onDisplayChanged(~, ~)
        renderSelection();
    end

    function onRenderMode(source, mode)
        stopPlayback();
        for itemIndex = 1:numel(handles.renderItems)
            set(handles.renderItems{itemIndex}, 'Checked', 'off');
        end
        set(source, 'Checked', 'on');
        current = guidata(figureHandle);
        current.plotOptions.renderMode = mode;
        guidata(figureHandle, current);
        set(handles.showContours, 'Value', double(any(strcmp(mode, ...
            {'contours', 'image-contours'}))));
        renderSelection();
    end

    function onContourCheckbox(source, ~)
        stopPlayback();
        if get(source, 'Value') ~= 0
            mode = 'image-contours';
            selectedItem = 3;
        else
            mode = 'image';
            selectedItem = 1;
        end
        for itemIndex = 1:numel(handles.renderItems)
            set(handles.renderItems{itemIndex}, 'Checked', ...
                onOff(itemIndex == selectedItem));
        end
        current = guidata(figureHandle);
        current.plotOptions.renderMode = mode;
        guidata(figureHandle, current);
        renderSelection();
    end

    function onContourCount(source, count)
        for itemIndex = 1:numel(handles.contourLevelItems)
            set(handles.contourLevelItems{itemIndex}, 'Checked', 'off');
        end
        set(source, 'Checked', 'on');
        current = guidata(figureHandle);
        current.plotOptions.contourCount = count;
        guidata(figureHandle, current);
        counts = [8, 12, 20, 30];
        popupIndex = find(counts == count, 1);
        if ~isempty(popupIndex)
            set(handles.contourLevelPopup, 'Value', popupIndex);
        end
        if ~strcmp(current.plotOptions.renderMode, 'image')
            renderSelection();
        end
    end

    function onContourLevelPopup(source, ~)
        counts = [8, 12, 20, 30];
        selected = max(1, min(get(source, 'Value'), numel(counts)));
        for itemIndex = 1:numel(handles.contourLevelItems)
            set(handles.contourLevelItems{itemIndex}, 'Checked', ...
                onOff(itemIndex == selected));
        end
        current = guidata(figureHandle);
        current.plotOptions.contourCount = counts(selected);
        guidata(figureHandle, current);
        if any(strcmp(current.plotOptions.renderMode, ...
                {'filled', 'contours', 'image-contours'}))
            renderSelection();
        end
    end

    function onContourColor(source, ~)
        names = get(source, 'String');
        if ischar(names), names = cellstr(names); end
        current = guidata(figureHandle);
        current.plotOptions.contourColor = mcv.coastlineColor( ...
            names{get(source, 'Value')});
        guidata(figureHandle, current);
        redrawContourLines(current);
    end

    function onContourStyle(source, ~)
        styles = {'-', '--', ':', '-.'};
        current = guidata(figureHandle);
        current.plotOptions.contourLineStyle = ...
            styles{max(1, min(get(source, 'Value'), numel(styles)))};
        guidata(figureHandle, current);
        redrawContourLines(current);
    end

    function onContourWidth(source, ~)
        widths = [0.5, 0.75, 1.0, 1.5, 2.0];
        current = guidata(figureHandle);
        current.plotOptions.contourLineWidth = ...
            widths(max(1, min(get(source, 'Value'), numel(widths))));
        guidata(figureHandle, current);
        redrawContourLines(current);
    end

    function redrawContourLines(current)
        if any(strcmp(current.plotOptions.renderMode, ...
                {'contours', 'image-contours'}))
            renderSelection();
        end
    end

    function onContourLabels(source, ~)
        current = guidata(figureHandle);
        current.plotOptions.contourLabels = toggleChecked(source);
        guidata(figureHandle, current);
        if any(strcmp(current.plotOptions.renderMode, ...
                {'contours', 'image-contours'}))
            renderSelection();
        end
    end

    function onConfigureVectors(~, ~)
        stopPlayback();
        current = guidata(figureHandle);
        if current.variableIndex == 0 || current.yDimension == 0
            setStatus('Vector overlays require a two-dimensional view.', true);
            return;
        end
        candidateIndices = compatibleVectorVariables(current);
        if isempty(candidateIndices)
            setStatus(['No numeric variables are compatible with the ', ...
                'displayed X/Y grid.'], true);
            return;
        end
        labels = cell(1, numel(candidateIndices));
        for candidateIndex = 1:numel(candidateIndices)
            labels{candidateIndex} = vectorVariableLabel( ...
                current.info.Variables(candidateIndices(candidateIndex)));
        end
        candidates = current.info.Variables(candidateIndices);
        initialU = preferredVectorCandidate(candidates, 'u');
        initialV = preferredVectorCandidate(candidates, 'v');
        initial = unique([initialU, initialV]);
        [chosen, accepted] = listdlg('ListString', labels, ...
            'SelectionMode', 'multiple', 'InitialValue', initial, ...
            'ListSize', [460, 340], 'Name', 'Vector arrows: select U and V', ...
            'PromptString', 'Select exactly two variables: the U and V components:');
        if ~accepted, return; end
        if numel(chosen) ~= 2
            setStatus('Select exactly two variables for the U/V arrows.', true);
            return;
        end
        selected = candidates(chosen);
        normalScore = vectorCandidateScore(selected(1), 'u') + ...
            vectorCandidateScore(selected(2), 'v');
        swappedScore = vectorCandidateScore(selected(2), 'u') + ...
            vectorCandidateScore(selected(1), 'v');
        if swappedScore > normalScore
            chosen = chosen([2, 1]);
        end

        current = guidata(figureHandle);
        current.vectorOptions.uVariableIndex = candidateIndices(chosen(1));
        current.vectorOptions.vVariableIndex = candidateIndices(chosen(2));
        current.vectorOptions.enabled = true;
        guidata(figureHandle, current);
        set(handles.vectorShowItem, 'Checked', 'on', 'Enable', 'on');
        set(handles.showVectors, 'Value', 1, 'Enable', 'on');
        updatePlotControlAvailability();
        renderSelection();
    end

    function onToggleVectors(source, ~)
        current = guidata(figureHandle);
        if current.vectorOptions.uVariableIndex == 0 || ...
                current.vectorOptions.vVariableIndex == 0
            onConfigureVectors([], []);
            return;
        end
        current.vectorOptions.enabled = toggleChecked(source);
        guidata(figureHandle, current);
        set(handles.showVectors, 'Value', double(current.vectorOptions.enabled));
        renderSelection();
    end

    function onVectorCheckbox(source, ~)
        current = guidata(figureHandle);
        configured = current.vectorOptions.uVariableIndex > 0 && ...
            current.vectorOptions.vVariableIndex > 0;
        if get(source, 'Value') ~= 0 && ~configured
            onConfigureVectors([], []);
            current = guidata(figureHandle);
            set(source, 'Value', double(current.vectorOptions.enabled));
            return;
        end
        current.vectorOptions.enabled = get(source, 'Value') ~= 0;
        guidata(figureHandle, current);
        set(handles.vectorShowItem, 'Checked', ...
            onOff(current.vectorOptions.enabled));
        renderSelection();
    end

    function onVectorDensity(source, density)
        for itemIndex = 1:numel(handles.vectorDensityItems)
            set(handles.vectorDensityItems{itemIndex}, 'Checked', 'off');
        end
        set(source, 'Checked', 'on');
        densities = [12, 20, 32];
        popupIndex = find(densities == density, 1);
        if ~isempty(popupIndex)
            set(handles.vectorDensityPopup, 'Value', popupIndex);
        end
        current = guidata(figureHandle);
        current.vectorOptions.density = density;
        guidata(figureHandle, current);
        if current.vectorOptions.enabled, renderSelection(); end
    end

    function onVectorDensityPopup(source, ~)
        densities = [12, 20, 32];
        selected = max(1, min(get(source, 'Value'), numel(densities)));
        onVectorDensity(handles.vectorDensityItems{selected}, ...
            densities(selected));
    end

    function onVectorScale(source, scale)
        for itemIndex = 1:numel(handles.vectorScaleItems)
            set(handles.vectorScaleItems{itemIndex}, 'Checked', 'off');
        end
        set(source, 'Checked', 'on');
        scales = [0.45, 0.9, 1.8];
        popupIndex = find(scales == scale, 1);
        if ~isempty(popupIndex)
            set(handles.vectorScalePopup, 'Value', popupIndex);
        end
        current = guidata(figureHandle);
        current.vectorOptions.scale = scale;
        guidata(figureHandle, current);
        if current.vectorOptions.enabled, renderSelection(); end
    end

    function onVectorScalePopup(source, ~)
        scales = [0.45, 0.9, 1.8];
        selected = max(1, min(get(source, 'Value'), numel(scales)));
        onVectorScale(handles.vectorScaleItems{selected}, scales(selected));
    end

    function onVectorColor(source, ~)
        names = get(source, 'String');
        if ischar(names), names = cellstr(names); end
        current = guidata(figureHandle);
        current.vectorOptions.color = mcv.coastlineColor( ...
            names{get(source, 'Value')});
        guidata(figureHandle, current);
        if current.vectorOptions.enabled, renderSelection(); end
    end

    function updatePlotControlAvailability()
        current = guidata(figureHandle);
        isTwoDimensional = current.variableIndex > 0 && current.yDimension > 0;
        enabled = onOff(isTwoDimensional);
        canHovmoller = false;
        if isTwoDimensional && ~isempty(current.info)
            try
                reference = current.info.Variables(current.variableIndex);
                timeDimension = mcv.findTemporalDimension( ...
                    current.info, reference);
                canHovmoller = timeDimension > 0 && ...
                    ~any(timeDimension == ...
                    [current.xDimension, current.yDimension]);
            catch
                canHovmoller = false;
            end
        end
        set(handles.hovmollerButton, 'Enable', onOff(canHovmoller));
        set(handles.renderMenu, 'Enable', enabled);
        set(handles.contourMenu, 'Enable', enabled);
        set(handles.contourLabelsItem, 'Enable', enabled);
        set(handles.showContours, 'Enable', enabled, 'Value', ...
            double(isTwoDimensional && any(strcmp( ...
            current.plotOptions.renderMode, {'contours', 'image-contours'}))));
        set(handles.contourLevelPopup, 'Enable', enabled);
        set(handles.contourColorPopup, 'Enable', enabled);
        set(handles.contourStylePopup, 'Enable', enabled);
        set(handles.contourWidthPopup, 'Enable', enabled);
        set(handles.vectorConfigureItem, 'Enable', enabled);
        set(handles.vectorButton, 'Enable', enabled);
        configured = isTwoDimensional && ...
            current.vectorOptions.uVariableIndex > 0 && ...
            current.vectorOptions.vVariableIndex > 0 && ...
            current.vectorOptions.uVariableIndex <= numel(current.info.Variables) && ...
            current.vectorOptions.vVariableIndex <= numel(current.info.Variables);
        if configured
            compatible = compatibleVectorVariables(current);
            configured = any(compatible == ...
                current.vectorOptions.uVariableIndex) && ...
                any(compatible == current.vectorOptions.vVariableIndex);
        end
        if ~configured && current.vectorOptions.enabled
            current.vectorOptions.enabled = false;
            guidata(figureHandle, current);
        end
        set(handles.vectorShowItem, 'Enable', onOff(configured), ...
            'Checked', onOff(configured && current.vectorOptions.enabled));
        set(handles.showVectors, 'Enable', onOff(configured), ...
            'Value', double(configured && current.vectorOptions.enabled));
        set(handles.vectorColorLabel, 'Enable', onOff(configured));
        set(handles.vectorColorPopup, 'Enable', onOff(configured));
        set(handles.vectorDensityLabel, 'Enable', onOff(configured));
        set(handles.vectorDensityPopup, 'Enable', onOff(configured));
        set(handles.vectorScaleLabel, 'Enable', onOff(configured));
        set(handles.vectorScalePopup, 'Enable', onOff(configured));
        set(handles.vectorDensityMenu, 'Enable', onOff(configured));
        set(handles.vectorScaleMenu, 'Enable', onOff(configured));
        updateVectorMenuLabel(current);
    end

    function updateVectorMenuLabel(current)
        label = 'Show vector overlay';
        uIndex = current.vectorOptions.uVariableIndex;
        vIndex = current.vectorOptions.vVariableIndex;
        if ~isempty(current.info) && uIndex > 0 && vIndex > 0 && ...
                uIndex <= numel(current.info.Variables) && ...
                vIndex <= numel(current.info.Variables)
            label = sprintf('Show vectors: %s / %s', ...
                current.info.Variables(uIndex).Name, ...
                current.info.Variables(vIndex).Name);
        end
        set(handles.vectorShowItem, 'Label', label);
    end

    function indices = compatibleVectorVariables(current)
        indices = [];
        reference = current.info.Variables(current.variableIndex);
        for variableIndex = 1:numel(current.info.Variables)
            candidate = current.info.Variables(variableIndex);
            if ~isNumericVariable(candidate), continue; end
            try
                mcv.matchVectorDimensions( ...
                    reference, candidate, current.xDimension, ...
                    current.yDimension, current.indices);
                indices(end + 1) = variableIndex; %#ok<AGROW>
            catch
            end
        end
    end

    function result = isNumericVariable(variableInfo)
        result = true;
        if isfield(variableInfo, 'Datatype')
            datatype = lower(char(variableInfo.Datatype));
            result = isempty(strfind(datatype, 'char')) && ... %#ok<STREMP>
                isempty(strfind(datatype, 'string')); %#ok<STREMP>
        end
    end

    function label = vectorVariableLabel(variableInfo)
        if isfield(variableInfo, 'DisplayName')
            name = variableInfo.DisplayName;
        else
            name = variableInfo.Name;
        end
        units = mcv.variableUnits(variableInfo);
        if isnumeric(units), units = num2str(units); end
        if isempty(units)
            label = name;
        else
            label = sprintf('%s [%s]', name, char(units));
        end
    end

    function selected = preferredVectorCandidate(variables, component)
        selected = 1;
        bestScore = -Inf;
        for index = 1:numel(variables)
            score = vectorCandidateScore(variables(index), component);
            if score > bestScore
                bestScore = score;
                selected = index;
            end
        end
    end

    function score = vectorCandidateScore(variable, component)
        name = lower(variable.Name);
        standardName = lower(char(mcv.getAttribute( ...
            variable, 'standard_name', '')));
        score = 0;
        if component == 'u'
            exactNames = {'u', 'u10', 'ua', 'uo', 'ugrd'};
            terms = {'eastward', 'x_wind', 'zonal'};
        else
            exactNames = {'v', 'v10', 'va', 'vo', 'vgrd'};
            terms = {'northward', 'y_wind', 'meridional'};
        end
        if any(strcmp(name, exactNames)), score = score + 10; end
        for termIndex = 1:numel(terms)
            if ~isempty(strfind(standardName, terms{termIndex})) %#ok<STREMP>
                score = score + 8;
            end
            if ~isempty(strfind(name, terms{termIndex})) %#ok<STREMP>
                score = score + 4;
            end
        end
    end

    function onAnimationSpeed(source, delay)
        for itemIndex = 1:numel(handles.speedItems)
            set(handles.speedItems{itemIndex}, 'Checked', 'off');
        end
        set(source, 'Checked', 'on');
        current = guidata(figureHandle);
        current.animationDelay = delay;
        guidata(figureHandle, current);
    end

    function onAnimationDirection(source, ~)
        current = guidata(figureHandle);
        if strcmp(get(source, 'Checked'), 'on')
            set(source, 'Checked', 'off');
            current.animationDirection = 1;
        else
            set(source, 'Checked', 'on');
            current.animationDirection = -1;
        end
        guidata(figureHandle, current);
    end

    function onToggleLoop(source, ~)
        current = guidata(figureHandle);
        current.animationLoop = toggleChecked(source);
        guidata(figureHandle, current);
    end

    function onToggleFollow(source, ~)
        current = guidata(figureHandle);
        current.followGrowingFile = toggleChecked(source);
        guidata(figureHandle, current);
    end

    function onRangeMode(source, mode)
        for itemIndex = 1:numel(handles.rangeItems)
            set(handles.rangeItems{itemIndex}, 'Checked', 'off');
        end
        set(source, 'Checked', 'on');
        current = guidata(figureHandle);
        current.rangeMode = mode;
        guidata(figureHandle, current);
        set(handles.autoLimits, 'Value', 1);
        set(handles.minEdit, 'Enable', 'off');
        set(handles.maxEdit, 'Enable', 'off');
        renderSelection();
    end

    function onHistogram(~, ~)
        current = guidata(figureHandle);
        if isempty(current.renderedData) || ~isnumeric(current.renderedData)
            setStatus('No numeric data to plot.', true);
            return;
        end
        values = double(current.renderedData(isfinite(current.renderedData)));
        if isempty(values)
            setStatus('The slice contains no finite values.', true);
            return;
        end
        histogramFigure = figure('Name', 'MCVIEW - Histogram', ...
            'NumberTitle', 'off', 'Color', background, 'Units', 'normalized', ...
            'Position', [0.25, 0.22, 0.50, 0.50]);
        histogramAxes = axes('Parent', histogramFigure, 'Units', 'normalized', ...
            'Position', [0.12, 0.14, 0.82, 0.78]);
        [counts, centers] = hist(values, 50);
        bar(histogramAxes, centers, counts, 1);
        grid(histogramAxes, 'on');
        xlabel(histogramAxes, 'Value');
        ylabel(histogramAxes, 'Frequency');
        title(histogramAxes, 'Current slice distribution');
    end

    function onToggleCoast(source, ~)
        setCoastVisibility(toggleChecked(source));
    end

    function onCoastCheckbox(source, ~)
        setCoastVisibility(get(source, 'Value') ~= 0);
    end

    function setCoastVisibility(enabled)
        set(handles.showCoast, 'Value', double(enabled));
        set(handles.coastItem, 'Checked', onOff(enabled));
        current = guidata(figureHandle);
        current.geoOptions.showCoast = enabled;
        guidata(figureHandle, current);
        renderSelection();
    end

    function onCoastColorChanged(source, ~)
        names = get(source, 'String');
        selected = get(source, 'Value');
        if ischar(names)
            name = strtrim(names(selected, :));
        else
            name = names{selected};
        end
        current = guidata(figureHandle);
        current.geoOptions.coastColor = mcv.coastlineColor(name);
        guidata(figureHandle, current);
        renderSelection();
    end

    function onCoastWidthChanged(source, ~)
        widths = [0.5, 0.75, 1.0, 1.5, 2.0];
        selected = max(1, min(get(source, 'Value'), numel(widths)));
        current = guidata(figureHandle);
        current.geoOptions.coastLineWidth = widths(selected);
        guidata(figureHandle, current);
        coastHandles = findall(handles.axes, 'Tag', 'mcviewCoastline');
        if ~isempty(coastHandles)
            set(coastHandles, 'LineWidth', current.geoOptions.coastLineWidth);
        end
    end

    function onToggleLongitudeWrap(source, ~)
        current = guidata(figureHandle);
        current.geoOptions.wrapLongitude = toggleChecked(source);
        guidata(figureHandle, current);
        renderSelection();
    end

    function onProjection(source, projection)
        set(handles.autoProjectionItem, 'Checked', 'off');
        set(handles.equirectangularItem, 'Checked', 'off');
        set(handles.mercatorItem, 'Checked', 'off');
        set(source, 'Checked', 'on');
        current = guidata(figureHandle);
        current.geoOptions.projection = projection;
        guidata(figureHandle, current);
        renderSelection();
    end

    function updateMapControlAvailability(geoInfo)
        canShowCoast = isfield(geoInfo, 'canShowCoast') && ...
            geoInfo.canShowCoast;
        enabled = onOff(canShowCoast);
        set(handles.showCoast, 'Enable', enabled);
        set(handles.coastColorLabel, 'Enable', enabled);
        set(handles.coastColorPopup, 'Enable', enabled);
        set(handles.coastWidthLabel, 'Enable', enabled);
        set(handles.coastWidthPopup, 'Enable', enabled);
        set(handles.coastItem, 'Enable', enabled);
    end

    function onPixelLimit(source, maximumPixels)
        for itemIndex = 1:numel(handles.pixelItems)
            set(handles.pixelItems{itemIndex}, 'Checked', 'off');
        end
        set(source, 'Checked', 'on');
        current = guidata(figureHandle);
        current.maxDisplayPixels = maximumPixels;
        guidata(figureHandle, current);
        renderSelection();
    end

    function onCacheLimit(source, megabytes)
        for itemIndex = 1:numel(handles.cacheItems)
            set(handles.cacheItems{itemIndex}, 'Checked', 'off');
        end
        set(source, 'Checked', 'on');
        current = guidata(figureHandle);
        current.sliceCacheMaxBytes = megabytes * 1024 * 1024;
        current = trimSliceCache(current);
        guidata(figureHandle, current);
    end

    function onClearCache(~, ~)
        current = guidata(figureHandle);
        current.sliceCacheKeys = {};
        current.sliceCacheValues = {};
        current.sliceCacheBytes = [];
        current.rangeCacheKeys = {};
        current.rangeCacheValues = {};
        guidata(figureHandle, current);
        setStatus('Cache cleared.', false);
    end

    function onCancelOperation(~, ~)
        current = guidata(figureHandle);
        current.cancelRequested = true;
        guidata(figureHandle, current);
        setStatus('Cancellation requested...', false);
    end

    function current = trimSliceCache(current)
        while numel(current.sliceCacheKeys) > current.sliceCacheLimit || ...
                sum(current.sliceCacheBytes) > current.sliceCacheMaxBytes
            if isempty(current.sliceCacheKeys), break; end
            current.sliceCacheKeys(1) = [];
            current.sliceCacheValues(1) = [];
            current.sliceCacheBytes(1) = [];
        end
    end

    function enabled = toggleChecked(source)
        if strcmp(get(source, 'Checked'), 'on')
            set(source, 'Checked', 'off');
            enabled = false;
        else
            set(source, 'Checked', 'on');
            enabled = true;
        end
    end

    function setPlaybackControls(mode)
        set(handles.firstButton, 'Enable', mode);
        set(handles.previousButton, 'Enable', mode);
        set(handles.playButton, 'Enable', mode);
        set(handles.nextButton, 'Enable', mode);
        set(handles.lastButton, 'Enable', mode);
    end

    function moved = stepFrame(direction, allowWrap)
        if nargin < 2, allowWrap = true; end
        moved = false;
        current = guidata(figureHandle);
        if current.scanDimension == 0
            return;
        end
        dimension = current.scanDimension;
        maximum = double(current.info.Variables(current.variableIndex).Size(dimension));
        if ischar(direction) && strcmp(direction, 'first')
            nextValue = 1;
        elseif ischar(direction) && strcmp(direction, 'last')
            nextValue = maximum;
        else
            nextValue = current.indices(dimension) + direction;
            if nextValue > maximum
                if allowWrap, nextValue = 1; else, return; end
            end
            if nextValue < 1
                if allowWrap, nextValue = maximum; else, return; end
            end
        end
        setScanIndex(nextValue);
        moved = true;
    end

    function onPlay(~, ~)
        current = guidata(figureHandle);
        if current.isPlaying
            stopPlayback();
            return;
        end
        current.isPlaying = true;
        guidata(figureHandle, current);
        set(handles.playButton, 'String', 'Stop');
        while ishandle(figureHandle)
            current = guidata(figureHandle);
            if ~current.isPlaying
                break;
            end
            moved = stepFrame(current.animationDirection, false);
            if ~moved
                if current.followGrowingFile && current.animationDirection > 0
                    grew = refreshDataset(true);
                    if grew
                        stepFrame(1, false);
                    end
                elseif current.animationLoop
                    stepFrame(current.animationDirection, true);
                else
                    stopPlayback();
                end
            end
            drawnow();
            current = guidata(figureHandle);
            if current.followGrowingFile && ~moved
                pause(max(0.5, current.animationDelay));
            else
                pause(current.animationDelay);
            end
        end
        if ishandle(figureHandle)
            set(handles.playButton, 'String', 'Play');
        end
    end

    function stopPlayback()
        if ~ishandle(figureHandle)
            return;
        end
        current = guidata(figureHandle);
        current.isPlaying = false;
        guidata(figureHandle, current);
        set(handles.playButton, 'String', 'Play');
    end

    function grew = refreshDataset(fromFollow)
        if nargin < 1, fromFollow = false; end
        grew = false;
        current = guidata(figureHandle);
        if current.variableIndex == 0, return; end
        oldVariable = current.info.Variables(current.variableIndex);
        oldPath = mcv.variablePath(oldVariable);
        oldNames = {oldVariable.Dimensions.Name};
        oldXName = dimensionName(oldNames, current.xDimension);
        oldYName = dimensionName(oldNames, current.yDimension);
        oldCutName = dimensionName(oldNames, current.cutDimension);
        oldScanName = '';
        oldScanLength = 0;
        if current.scanDimension > 0
            oldScanDimension = current.scanDimension;
            oldScanName = oldNames{oldScanDimension};
            oldScanLength = oldVariable.Size(oldScanDimension);
        end
        try
            newInfo = mcv.readDatasetInfo(current.filename);
            newPaths = cell(1, numel(newInfo.Variables));
            for index = 1:numel(newInfo.Variables)
                newPaths{index} = mcv.variablePath(newInfo.Variables(index));
            end
            newVariableIndex = find(strcmp(newPaths, oldPath), 1);
            if isempty(newVariableIndex)
                error('mcview:VariableDisappeared', ...
                    'Variable %s is no longer present in the dataset.', oldPath);
            end
            newVariable = newInfo.Variables(newVariableIndex);
            newNames = {newVariable.Dimensions.Name};
            newIndices = ones(1, numel(newNames));
            for newDimension = 1:numel(newNames)
                oldDimension = find(strcmp(oldNames, newNames{newDimension}), 1);
                if ~isempty(oldDimension) && oldDimension <= numel(current.indices)
                    newIndices(newDimension) = min( ...
                        current.indices(oldDimension), newVariable.Size(newDimension));
                end
            end
            current.info = newInfo;
            current.variableIndex = newVariableIndex;
            current.indices = newIndices;
            current.xDimension = findDimension(newNames, oldXName);
            current.yDimension = findDimension(newNames, oldYName);
            current.cutDimension = findDimension(newNames, oldCutName);
            current.scanDimension = findDimension(newNames, oldScanName);
            current.sliceCacheKeys = {};
            current.sliceCacheValues = {};
            current.sliceCacheBytes = [];
            current.rangeCacheKeys = {};
            current.rangeCacheValues = {};
            if ~isempty(oldScanName)
                newScanDimension = findDimension(newNames, oldScanName);
                if newScanDimension > 0
                    grew = newVariable.Size(newScanDimension) > oldScanLength;
                end
            end
            guidata(figureHandle, current);
            rebuildVariableTree(newVariableIndex);
            updateDimensionControls();
            if ~fromFollow || grew
                renderSelection();
            end
            if ~fromFollow
                setStatus('Dataset reloaded.', false);
            end
        catch exception
            if ~fromFollow
                setStatus(exception.message, true);
            end
        end
    end

    function name = dimensionName(names, index)
        if index > 0 && index <= numel(names)
            name = names{index};
        else
            name = '';
        end
    end

    function index = findDimension(names, name)
        if isempty(name)
            index = 0;
            return;
        end
        index = find(strcmp(names, name), 1);
        if isempty(index), index = 0; end
    end

    function renderSelection()
        current = guidata(figureHandle);
        if current.variableIndex == 0
            return;
        end
        variableInfo = current.info.Variables(current.variableIndex);
        isAnimating = current.isPlaying;
        if ~isAnimating
            setStatus(sprintf('Reading %s...', variableInfo.Name), false);
        end
        try
            cacheKey = sliceCacheKey(variableInfo, current);
            cacheMatch = find(strcmp(current.sliceCacheKeys, cacheKey), 1);
            if isempty(cacheMatch)
                [data, xCoordinate, yCoordinate, selection, axesInfo] = ...
                    mcv.readVariableSlice(current.filename, current.info, variableInfo, ...
                    current.xDimension, current.yDimension, current.indices);
                [data, xCoordinate, yCoordinate, axesInfo] = ...
                    mcv.destaggerWRFView(data, xCoordinate, yCoordinate, ...
                    axesInfo, variableInfo, current.xDimension, ...
                    current.yDimension, current.filename, current.info, ...
                    current.indices);
                cacheValue = struct('data', data, 'x', xCoordinate, 'y', yCoordinate, ...
                    'selection', selection, 'axesInfo', axesInfo);
                current.sliceCacheKeys{end + 1} = cacheKey;
                current.sliceCacheValues{end + 1} = cacheValue;
                current.sliceCacheBytes(end + 1) = mcv.estimateBytes(cacheValue);
                current = trimSliceCache(current);
            else
                cacheValue = current.sliceCacheValues{cacheMatch};
                data = cacheValue.data;
                xCoordinate = cacheValue.x;
                yCoordinate = cacheValue.y;
                selection = cacheValue.selection;
                axesInfo = cacheValue.axesInfo;
            end
            rawData = data;
            [data, xCoordinate, yCoordinate, axesInfo, geoInfo] = ...
                mcv.prepareGeographicSlice(data, xCoordinate, yCoordinate, ...
                axesInfo, current.geoOptions, current.info, variableInfo);
            [data, xCoordinate, yCoordinate, sampling] = mcv.downsampleSlice( ...
                data, xCoordinate, yCoordinate, current.maxDisplayPixels);
            if sampling.wasDownsampled
                geoInfo.xOrder = geoInfo.xOrder(sampling.xIndices);
                geoInfo.yOrder = geoInfo.yOrder(sampling.yIndices);
                if geoInfo.axesSwapped
                    geoInfo.longitudeOrder = geoInfo.yOrder;
                    geoInfo.latitudeOrder = geoInfo.xOrder;
                else
                    geoInfo.longitudeOrder = geoInfo.xOrder;
                    geoInfo.latitudeOrder = geoInfo.yOrder;
                end
                if ~isvector(axesInfo.x.values)
                    axesInfo.x.values = axesInfo.x.values( ...
                        sampling.xIndices, sampling.yIndices);
                    axesInfo.x.plotValues = axesInfo.x.plotValues( ...
                        sampling.xIndices, sampling.yIndices);
                    axesInfo.y.values = axesInfo.y.values( ...
                        sampling.xIndices, sampling.yIndices);
                    axesInfo.y.plotValues = axesInfo.y.plotValues( ...
                        sampling.xIndices, sampling.yIndices);
                elseif current.xDimension > 0
                    axesInfo.x.values = axesInfo.x.values(sampling.xIndices);
                    axesInfo.x.plotValues = axesInfo.x.plotValues(sampling.xIndices);
                    if isfield(axesInfo.x, 'timeLabels') && ...
                            ~isempty(axesInfo.x.timeLabels)
                        axesInfo.x.timeLabels = ...
                            axesInfo.x.timeLabels(sampling.xIndices);
                    end
                    if current.yDimension > 0
                        axesInfo.y.values = axesInfo.y.values(sampling.yIndices);
                        axesInfo.y.plotValues = axesInfo.y.plotValues(sampling.yIndices);
                        if isfield(axesInfo.y, 'timeLabels') && ...
                                ~isempty(axesInfo.y.timeLabels)
                            axesInfo.y.timeLabels = ...
                                axesInfo.y.timeLabels(sampling.yIndices);
                        end
                    end
                end
            end
            updatedCacheKeys = current.sliceCacheKeys;
            updatedCacheValues = current.sliceCacheValues;
            updatedCacheBytes = current.sliceCacheBytes;
            current = guidata(figureHandle);
            current.sliceCacheKeys = updatedCacheKeys;
            current.sliceCacheValues = updatedCacheValues;
            current.sliceCacheBytes = updatedCacheBytes;
            current.renderedData = data;
            current.xCoordinate = xCoordinate;
            current.yCoordinate = yCoordinate;
            current.axesInfo = axesInfo;
            current.geoInfo = geoInfo;
            current.displaySampling = sampling;
            current.clickedPoint = [];
            current.clickedPointLabel = '';
            guidata(figureHandle, current);
            updateMapControlAvailability(geoInfo);
            set(handles.profileButton, 'Enable', 'off');
            plotWarning = drawData( ...
                variableInfo, data, xCoordinate, yCoordinate, axesInfo);
            describeSelection(variableInfo, rawData, selection);
            if ~isAnimating
                if isempty(plotWarning)
                    setStatus('Ready.', false);
                else
                    setStatus(plotWarning, true);
                end
            end
        catch exception
            removeViewerColorbar();
            cla(handles.axes);
            set(handles.detailsText, 'String', ...
                {'Plot error:'; exception.message});
            setStatus(exception.message, true);
        end
    end

    function key = sliceCacheKey(variableInfo, current)
        key = sprintf('%s|x%d|y%d|i%s', mcv.variablePath(variableInfo), ...
            current.xDimension, current.yDimension, sprintf('_%d', current.indices));
    end

    function warningMessage = drawData( ...
            variableInfo, data, xCoordinate, yCoordinate, axesInfo)
        warningMessage = '';
        current = guidata(figureHandle);
        if ~current.isPlaying
            % In MATLAB, clearing axes that still own a colorbar can re-enter
            % its listeners during an update traversal. Remove it first to
            % avoid the MarkedDirty callback warning.
            removeViewerColorbar();
        end
        if ~(isnumeric(data) || islogical(data))
            cla(handles.axes);
            text(handles.axes, 0.5, 0.5, 'Non-numeric variable', ...
                'HorizontalAlignment', 'center');
            axis(handles.axes, 'off');
            return;
        end

        numericData = double(data);
        if isempty(numericData)
            cla(handles.axes);
            text(handles.axes, 0.5, 0.5, 'Empty variable', ...
                'HorizontalAlignment', 'center');
            axis(handles.axes, 'off');
            return;
        end
        if current.xDimension == 0
            cla(handles.axes);
            text(handles.axes, 0.5, 0.5, sprintf('%g', numericData(1)), ...
                'HorizontalAlignment', 'center', 'FontSize', 24, 'FontWeight', 'bold');
            axis(handles.axes, 'off');
        elseif current.yDimension == 0
            cla(handles.axes);
            plot(handles.axes, xCoordinate, numericData(:), 'LineWidth', 1.25);
            grid(handles.axes, 'on');
            xlabel(handles.axes, mcv.axisLabel(axesInfo.x), 'Interpreter', 'none');
            ylabel(handles.axes, variableLabel(variableInfo), 'Interpreter', 'none');
            axis(handles.axes, 'tight');
            applyDateTicks(axesInfo.x, 'x');
        else
            displayData = numericData';
            useBilinear = get(handles.interpolationPopup, 'Value') == 2 && ...
                size(displayData, 1) > 1 && size(displayData, 2) > 1;
            curvilinear = ~isvector(xCoordinate) || ~isvector(yCoordinate);
            plotX = xCoordinate;
            plotY = yCoordinate;
            if curvilinear
                plotX = xCoordinate';
                plotY = yCoordinate';
            end
            if useBilinear
                [displayData, plotX, plotY] = mcv.bilinearDisplayGrid( ...
                    displayData, plotX, plotY, 4000000);
            end
            renderMode = current.plotOptions.renderMode;
            removeTaggedLayer('mcviewContourOverlay');
            removeTaggedLayer('mcviewContourLabel');
            removeTaggedLayer('mcviewVectorOverlay');
            if ~current.isPlaying
                cla(handles.axes);
            elseif any(strcmp(renderMode, {'filled', 'contours'}))
                removeTaggedLayer('mcviewDataPlot');
                removeTaggedLayer('mcviewCoastline');
            elseif strcmp(renderMode, 'image-contours') || ...
                    current.vectorOptions.enabled
                % Redraw coastlines last so they stay above plot overlays.
                removeTaggedLayer('mcviewCoastline');
            end
            applyColorLimits(numericData);
            levels = mcv.contourLevels(displayData, ...
                current.plotOptions.contourCount, caxis(handles.axes));

            if any(strcmp(renderMode, {'image', 'image-contours'}))
                plotHandle = drawImageLayer( ...
                    plotX, plotY, displayData, curvilinear);
                set(plotHandle, 'Tag', 'mcviewDataPlot', ...
                    'ButtonDownFcn', @onPlotClicked);
                if strcmp(renderMode, 'image-contours')
                    drawContourLayer(plotX, plotY, displayData, ...
                        levels, false, true);
                end
            elseif strcmp(renderMode, 'filled')
                plotHandle = drawContourLayer(plotX, plotY, ...
                    displayData, levels, true, false);
                set(plotHandle, 'Tag', 'mcviewDataPlot', ...
                    'ButtonDownFcn', @onPlotClicked);
            else
                plotHandle = drawContourLayer(plotX, plotY, ...
                    displayData, levels, false, false);
                set(plotHandle, 'Tag', 'mcviewDataPlot', ...
                    'ButtonDownFcn', @onPlotClicked);
            end
            xlabel(handles.axes, mcv.axisLabel(axesInfo.x), 'Interpreter', 'none');
            ylabel(handles.axes, mcv.axisLabel(axesInfo.y), 'Interpreter', 'none');
            applyDateTicks(axesInfo.x, 'x');
            applyDateTicks(axesInfo.y, 'y');
            warningMessage = drawVectorOverlay(variableInfo);
            try
                applyGeographicDecoration();
            catch exception
                warningMessage = appendPlotWarning(warningMessage, ...
                    ['Map overlay: ', exception.message]);
            end
        end

        applyAxisDirections();
        applyColormap();
        if current.yDimension > 0
            try
                colorbarHandle = findViewerColorbar();
                if isempty(colorbarHandle)
                    % Create the colorbar last so caxis, colormap, limits,
                    % and projection remain stable while MATLAB connects
                    % the new colorbar's MapColorSpace listeners.
                    if mcv.isOctave()
                        % Octave/gnuplot's automatic placement asks the
                        % parent uipanel for the private figure property
                        % __graphics_toolkit__. A manual position bypasses
                        % that Octave bug while keeping the colorbar inside
                        % the Plot panel.
                        colorbarHandle = colorbar(handles.axes, ...
                            'Position', layout.colorbar);
                    else
                        colorbarHandle = colorbar(handles.axes);
                    end
                end
                % Existing colorbars must follow variable and unit changes.
                mcv.setColorbarLabel(colorbarHandle, variableInfo.Name, ...
                    mcv.variableUnits(variableInfo));
            catch exception
                warningMessage = appendPlotWarning(warningMessage, ...
                    ['Colorbar: ', exception.message]);
            end
        end
    end

    function message = appendPlotWarning(message, addition)
        if isempty(message)
            message = addition;
        else
            message = [message, ' | ', addition];
        end
    end

    function plotHandle = drawImageLayer( ...
            plotX, plotY, displayData, curvilinear)
        if curvilinear
            [plotX, plotY, displayData] = mcv.curvilinearCellEdges( ...
                plotX, plotY, displayData);
            [plotHandle, plotUpdated] = updateAnimatedPlot( ...
                'surface', plotX, plotY, displayData);
            if ~plotUpdated
                removeTaggedLayer('mcviewDataPlot');
                removeTaggedLayer('mcviewCoastline');
                hold(handles.axes, 'on');
                plotHandle = surf(handles.axes, plotX, plotY, ...
                    zeros(size(displayData)), displayData, ...
                    'EdgeColor', 'none', 'FaceColor', 'flat');
                hold(handles.axes, 'off');
            else
                set(plotHandle, 'FaceColor', 'flat');
            end
            view(handles.axes, 2);
            axis(handles.axes, 'tight');
        else
            imageX = coordinateExtent(plotX);
            imageY = coordinateExtent(plotY);
            [plotHandle, plotUpdated] = updateAnimatedPlot( ...
                'image', imageX, imageY, displayData);
            if ~plotUpdated
                removeTaggedLayer('mcviewDataPlot');
                removeTaggedLayer('mcviewCoastline');
                hold(handles.axes, 'on');
                plotHandle = imagesc(handles.axes, ...
                    imageX, imageY, displayData);
                hold(handles.axes, 'off');
                axis(handles.axes, 'tight');
            end
            set(handles.axes, 'YDir', 'normal');
        end
    end

    function plotHandle = drawContourLayer( ...
            plotX, plotY, displayData, levels, filled, overlay)
        if isempty(levels)
            error('mcview:NoFiniteRange', ...
                'Unable to create contours without finite data.');
        end
        contourData = displayData;
        limits = caxis(handles.axes);
        finite = isfinite(contourData);
        contourData(finite) = min(max( ...
            contourData(finite), limits(1)), limits(2));
        current = guidata(figureHandle);
        hold(handles.axes, 'on');
        if filled
            [contourMatrix, plotHandle] = contourf(handles.axes, ...
                plotX, plotY, contourData, levels);
            try
                set(plotHandle, 'LineStyle', 'none');
            catch
            end
        else
            [contourMatrix, plotHandle] = contour(handles.axes, ...
                plotX, plotY, contourData, levels);
            set(plotHandle, 'LineWidth', ...
                current.plotOptions.contourLineWidth, ...
                'LineStyle', current.plotOptions.contourLineStyle, ...
                'LineColor', current.plotOptions.contourColor);
        end
        if overlay
            set(plotHandle, 'Tag', 'mcviewContourOverlay');
            try
                set(plotHandle, 'HitTest', 'off');
            catch
            end
        end
        if ~filled && current.plotOptions.contourLabels
            try
                labelHandles = clabel(contourMatrix, plotHandle, ...
                    'FontSize', 8);
                set(labelHandles, 'Tag', 'mcviewContourLabel');
            catch
            end
        end
        hold(handles.axes, 'off');
        view(handles.axes, 2);
        axis(handles.axes, 'tight');
        set(handles.axes, 'YDir', 'normal');
    end

    function warningMessage = drawVectorOverlay(referenceInfo)
        warningMessage = '';
        current = guidata(figureHandle);
        options = current.vectorOptions;
        if ~options.enabled
            return;
        end
        if options.uVariableIndex < 1 || options.vVariableIndex < 1 || ...
                options.uVariableIndex > numel(current.info.Variables) || ...
                options.vVariableIndex > numel(current.info.Variables)
            warningMessage = 'The configured vector variables are no longer available.';
            return;
        end
        try
            uInfo = current.info.Variables(options.uVariableIndex);
            vInfo = current.info.Variables(options.vVariableIndex);
            cacheKey = vectorCacheKey( ...
                referenceInfo, uInfo, vInfo, current);
            cacheMatch = find(strcmp(current.sliceCacheKeys, cacheKey), 1);
            if isempty(cacheMatch)
                overlay = mcv.readVectorOverlay(current.filename, current.info, ...
                    referenceInfo, uInfo, vInfo, current.xDimension, ...
                    current.yDimension, current.indices, current.geoOptions, ...
                    options.density);
                current.sliceCacheKeys{end + 1} = cacheKey;
                current.sliceCacheValues{end + 1} = overlay;
                current.sliceCacheBytes(end + 1) = mcv.estimateBytes(overlay);
                current = trimSliceCache(current);
                guidata(figureHandle, current);
            else
                overlay = current.sliceCacheValues{cacheMatch};
            end
            if isempty(overlay.u), return; end
            xLimits = xlim(handles.axes);
            yLimits = ylim(handles.axes);
            hold(handles.axes, 'on');
            vectorHandle = quiver(handles.axes, overlay.x, overlay.y, ...
                overlay.u, overlay.v, options.scale, ...
                'Color', options.color, 'LineWidth', 0.9);
            set(vectorHandle, 'Tag', 'mcviewVectorOverlay');
            try
                set(vectorHandle, 'HitTest', 'off');
            catch
            end
            hold(handles.axes, 'off');
            xlim(handles.axes, xLimits);
            ylim(handles.axes, yLimits);
        catch exception
            warningMessage = sprintf('Vector overlay: %s', exception.message);
        end
    end

    function key = vectorCacheKey(referenceInfo, uInfo, vInfo, current)
        key = sprintf('vector|%s|%s|%s|x%d|y%d|i%s|p%s|w%d|d%d', ...
            mcv.variablePath(referenceInfo), mcv.variablePath(uInfo), ...
            mcv.variablePath(vInfo), current.xDimension, current.yDimension, ...
            sprintf('_%d', current.indices), current.geoOptions.projection, ...
            current.geoOptions.wrapLongitude, current.vectorOptions.density);
    end

    function removeTaggedLayer(tag)
        layers = findall(handles.axes, 'Tag', tag);
        if ~isempty(layers)
            delete(layers);
        end
    end

    function colorbarHandle = findViewerColorbar()
        colorbarHandle = [];
        try
            candidates = findall(figureHandle, 'Type', 'ColorBar');
            if ~isempty(candidates)
                colorbarHandle = candidates(1);
                return;
            end
        catch
        end
        try
            candidates = findall(figureHandle, 'Tag', 'colorbar');
            for candidateIndex = 1:numel(candidates)
                if candidates(candidateIndex) ~= handles.axes && ...
                        ishandle(candidates(candidateIndex))
                    colorbarHandle = candidates(candidateIndex);
                    return;
                end
            end
        catch
            colorbarHandle = [];
        end
    end

    function removeViewerColorbar()
        try
            candidates = findall(figureHandle, 'Type', 'ColorBar');
            if ~isempty(candidates), delete(candidates); end
        catch
        end
        try
            candidates = findall(figureHandle, 'Tag', 'colorbar');
            for candidateIndex = 1:numel(candidates)
                if candidates(candidateIndex) ~= handles.axes && ...
                        ishandle(candidates(candidateIndex))
                    delete(candidates(candidateIndex));
                end
            end
        catch
        end
    end

    function [plotHandle, updated] = updateAnimatedPlot( ...
            expectedType, plotX, plotY, displayData)
        plotHandle = [];
        updated = false;
        current = guidata(figureHandle);
        if ~current.isPlaying
            return;
        end
        existing = findall(handles.axes, 'Tag', 'mcviewDataPlot');
        if numel(existing) ~= 1 || ~ishandle(existing(1))
            return;
        end
        plotHandle = existing(1);
        if ~strcmpi(get(plotHandle, 'Type'), expectedType)
            plotHandle = [];
            return;
        end
        try
            if strcmp(expectedType, 'image')
                set(plotHandle, 'XData', plotX, 'YData', plotY, ...
                    'CData', displayData);
            else
                set(plotHandle, 'XData', plotX, 'YData', plotY, ...
                    'ZData', zeros(size(displayData)), ...
                    'CData', displayData);
            end
            updated = true;
        catch
            plotHandle = [];
            updated = false;
        end
    end

    function extent = coordinateExtent(coordinate)
        coordinate = coordinate(:);
        if numel(coordinate) <= 1
            extent = coordinate;
        else
            extent = [coordinate(1), coordinate(end)];
        end
    end

    function applyAxisDirections()
        if get(handles.flipHorizontal, 'Value')
            set(handles.axes, 'XDir', 'reverse');
        else
            set(handles.axes, 'XDir', 'normal');
        end
        if get(handles.flipVertical, 'Value')
            set(handles.axes, 'YDir', 'reverse');
        else
            set(handles.axes, 'YDir', 'normal');
        end
    end

    function applyGeographicDecoration()
        oldCoast = findall(handles.axes, 'Tag', 'mcviewCoastline');
        current = guidata(figureHandle);
        canShowCoast = isfield(current.geoInfo, 'canShowCoast') && ...
            current.geoInfo.canShowCoast;
        keepOldCoast = current.isPlaying && current.geoOptions.showCoast && ...
            canShowCoast && numel(oldCoast) == 1 && ishandle(oldCoast(1));
        if ~keepOldCoast && ~isempty(oldCoast)
            delete(oldCoast);
            oldCoast = [];
        end
        if ~isfield(current.geoInfo, 'isGeographic') || ~current.geoInfo.isGeographic
            set(handles.axes, 'DataAspectRatioMode', 'auto');
            return;
        end
        if isfield(current.geoInfo, 'preserveAspect') && ...
                current.geoInfo.preserveAspect
            set(handles.axes, 'DataAspectRatio', [1, 1, 1], ...
                'DataAspectRatioMode', 'manual');
        else
            set(handles.axes, 'DataAspectRatioMode', 'auto');
        end
        grid(handles.axes, 'on');
        applyGeographicLimits(current.geoInfo);
        if current.geoOptions.showCoast && canShowCoast && isempty(oldCoast)
            [coastLongitude, coastLatitude] = mcv.coastlineData();
            if isfield(current.geoInfo, 'longitudeValues') && ...
                    ~isempty(current.geoInfo.longitudeValues)
                longitudeCoordinate = current.geoInfo.longitudeValues;
            elseif current.geoInfo.axesSwapped
                longitudeCoordinate = current.yCoordinate;
            else
                longitudeCoordinate = current.xCoordinate;
            end
            [coastX, coastY] = mcv.prepareCoastline( ...
                coastLongitude, coastLatitude, current.geoInfo, ...
                longitudeCoordinate, current.geoOptions.wrapLongitude);
            hold(handles.axes, 'on');
            coastHandle = plot(handles.axes, coastX, coastY, ...
                '-', 'Color', current.geoOptions.coastColor, ...
                'LineWidth', current.geoOptions.coastLineWidth, ...
                'Tag', 'mcviewCoastline');
            try
                set(coastHandle, 'HitTest', 'off');
            catch
            end
            hold(handles.axes, 'off');
        end
        applyGeographicLimits(current.geoInfo);
    end

    function applyGeographicLimits(geoInfo)
        if isfield(geoInfo, 'xLimits') && numel(geoInfo.xLimits) == 2 && ...
                all(isfinite(geoInfo.xLimits)) && ...
                geoInfo.xLimits(1) < geoInfo.xLimits(2)
            xlim(handles.axes, geoInfo.xLimits);
        end
        if isfield(geoInfo, 'yLimits') && numel(geoInfo.yLimits) == 2 && ...
                all(isfinite(geoInfo.yLimits)) && ...
                geoInfo.yLimits(1) < geoInfo.yLimits(2)
            ylim(handles.axes, geoInfo.yLimits);
        end
    end

    function label = variableLabel(variableInfo)
        longName = mcv.getAttribute(variableInfo, 'long_name', variableInfo.Name);
        units = mcv.variableUnits(variableInfo);
        if isnumeric(longName), longName = num2str(longName); end
        if isnumeric(units), units = num2str(units); end
        if isempty(units)
            label = char(longName);
        else
            label = sprintf('%s [%s]', char(longName), char(units));
        end
    end

    function applyDateTicks(axisInfo, axisName, targetAxes)
        if isempty(axisInfo) || ~axisInfo.isTime
            return;
        end
        if nargin < 3
            targetAxes = handles.axes;
        end
        if isfield(axisInfo, 'isNonGregorianTime') && ...
                axisInfo.isNonGregorianTime && ...
                isfield(axisInfo, 'timeLabels') && ...
                ~isempty(axisInfo.timeLabels)
            tickIndices = unique(round(linspace(1, ...
                numel(axisInfo.plotValues), min(7, numel(axisInfo.plotValues)))));
            tickValues = axisInfo.plotValues(tickIndices);
            tickLabels = axisInfo.timeLabels(tickIndices);
            if strcmpi(axisName, 'x')
                set(targetAxes, 'XTick', tickValues, 'XTickLabel', tickLabels);
            else
                set(targetAxes, 'YTick', tickValues, 'YTickLabel', tickLabels);
            end
            return;
        end
        try
            datetick(targetAxes, axisName, 'yyyy-mm-dd', 'keeplimits');
        catch
            % Il dato rimane correttamente posizionato in unita datenum.
        end
    end

    function applyColormap()
        maps = get(handles.colormapPopup, 'String');
        mapName = maps{get(handles.colormapPopup, 'Value')};
        if strcmp(mapName, 'diverging')
            map = mcv.divergingMap(256);
        else
            try
                map = feval(mapName, 256);
            catch
                map = jet(256);
            end
        end
        normalized = linspace(0, 1, size(map, 1));
        transform = get(handles.transformPopup, 'Value');
        if transform == 2
            lookup = normalized .^ 4;
        elseif transform == 3
            lookup = normalized .^ 0.25;
        elseif transform == 4
            limits = caxis(handles.axes);
            if limits(1) <= 0 || limits(2) <= 0
                error('mcview:InvalidLogRange', ...
                    'The Log10 transform requires a positive range.');
            end
            physical = limits(1) + diff(limits) .* normalized;
            lookup = (log10(physical) - log10(limits(1))) ./ ...
                (log10(limits(2)) - log10(limits(1)));
        else
            lookup = normalized;
        end
        indices = 1 + round((size(map, 1) - 1) .* lookup);
        map = map(indices, :);
        if get(handles.invertColors, 'Value')
            map = flipud(map);
        end
        try
            colormap(handles.axes, map);
        catch
            colormap(map);
        end
    end

    function applyColorLimits(data)
        finiteValues = data(isfinite(data));
        if isempty(finiteValues)
            return;
        end
        if get(handles.autoLimits, 'Value')
            current = guidata(figureHandle);
            referenceValues = finiteValues(:);
            if strcmp(current.rangeMode, 'slice')
                lower = min(referenceValues);
                upper = max(referenceValues);
            elseif strcmp(current.rangeMode, 'global-all')
                [limits, referenceValues] = cachedVariableRange('all');
                lower = limits(1);
                upper = limits(2);
            else
                [limits, referenceValues] = cachedVariableRange('fast');
                if strcmp(current.rangeMode, 'percentile')
                    lower = mcv.percentile(referenceValues, 2);
                    upper = mcv.percentile(referenceValues, 98);
                elseif strcmp(current.rangeMode, 'symmetric')
                    magnitude = max(abs(limits));
                    lower = -magnitude;
                    upper = magnitude;
                else
                    lower = limits(1);
                    upper = limits(2);
                end
            end
            if get(handles.transformPopup, 'Value') == 4 && lower <= 0
                positiveValues = referenceValues(referenceValues > 0);
                if isempty(positiveValues)
                    error('mcview:InvalidLogData', ...
                        'The Log10 transform requires positive values.');
                end
                lower = min(positiveValues);
            end
            if lower == upper
                padding = max(1, abs(lower) * 0.01);
                lower = lower - padding;
                upper = upper + padding;
            end
            set(handles.minEdit, 'String', num2str(lower, 8));
            set(handles.maxEdit, 'String', num2str(upper, 8));
        else
            lower = str2double(get(handles.minEdit, 'String'));
            upper = str2double(get(handles.maxEdit, 'String'));
            if ~isfinite(lower) || ~isfinite(upper) || lower >= upper
                error('mcview:InvalidColorLimits', ...
                    'Color limits must be finite numbers with min < max.');
            end
        end
        caxis(handles.axes, [lower, upper]);
    end

    function [limits, values] = cachedVariableRange(method)
        current = guidata(figureHandle);
        variableInfo = current.info.Variables(current.variableIndex);
        key = sprintf('%s|%s', mcv.variablePath(variableInfo), method);
        match = find(strcmp(current.rangeCacheKeys, key), 1);
        if isempty(match)
            setStatus(sprintf('Computing %s range...', method), false);
            drawnow();
            current.cancelRequested = false;
            guidata(figureHandle, current);
            [limits, values] = mcv.computeVariableRange( ...
                current.filename, variableInfo, method, @rangeProgress);
            current = guidata(figureHandle);
            current.cancelRequested = false;
            current.rangeCacheKeys{end + 1} = key;
            current.rangeCacheValues{end + 1} = ...
                struct('limits', limits, 'values', values);
            guidata(figureHandle, current);
        else
            cached = current.rangeCacheValues{match};
            limits = cached.limits;
            values = cached.values;
        end
        if any(~isfinite(limits))
            error('mcview:NoFiniteRange', ...
                'Unable to compute a finite range for the variable.');
        end
    end

    function keepGoing = rangeProgress(position, total)
        current = guidata(figureHandle);
        setStatus(sprintf('Scanning range: %d/%d...', position, total), false);
        drawnow();
        current = guidata(figureHandle);
        keepGoing = ~current.cancelRequested;
    end

    function describeSelection(variableInfo, data, selection)
        if isnumeric(data) || islogical(data)
            finiteValues = double(data(isfinite(data)));
            if isempty(finiteValues)
                rangeText = 'Statistics: no finite values';
            else
                rangeText = sprintf('Min: %.6g    Max: %.6g    Mean: %.6g', ...
                    min(finiteValues), max(finiteValues), mean(finiteValues));
            end
        else
            rangeText = 'Statistics: non-numeric variable';
        end
        typeText = sprintf('Type: %s', variableInfo.Datatype);
        if isempty(selection.start)
            sliceText = 'Selection: scalar';
        else
            sliceText = sprintf('Start: [%s]    Count: [%s]', ...
                num2str(selection.start), num2str(selection.count));
        end
        frameText = currentFrameDescription();
        detailLines = {typeText; rangeText; sliceText};
        if ~isempty(frameText)
            detailLines{end + 1, 1} = frameText;
        end
        set(handles.detailsText, 'String', detailLines);
    end

    function textValue = currentFrameDescription()
        textValue = '';
        current = guidata(figureHandle);
        if current.scanDimension == 0, return; end
        dimension = current.scanDimension;
        variableInfo = current.info.Variables(current.variableIndex);
        axisInfo = mcv.readAxis(current.filename, current.info, ...
            variableInfo.Dimensions(dimension), variableInfo.Size(dimension), variableInfo);
        index = current.indices(dimension);
        value = mcv.formatAxisValue(axisInfo, index, [], 8);
        textValue = sprintf('Frame: %s[%d] = %s %s', ...
            axisInfo.name, index, value, axisInfo.units);
    end

    function onPointerMoved(~, ~)
        try
            current = guidata(figureHandle);
            if current.variableIndex == 0 || current.yDimension == 0 || ...
                    isempty(current.renderedData)
                setCursorText('');
                return;
            end
            point = get(handles.axes, 'CurrentPoint');
            xLimits = get(handles.axes, 'XLim');
            yLimits = get(handles.axes, 'YLim');
            xValue = point(1, 1);
            yValue = point(1, 2);
            if xValue < min(xLimits) || xValue > max(xLimits) || ...
                    yValue < min(yLimits) || yValue > max(yLimits)
                setCursorText('');
                return;
            end
            [xIndex, yIndex] = mcv.nearestGridPoint( ...
                current.xCoordinate, current.yCoordinate, xValue, yValue);
            if isempty(xIndex) || isempty(yIndex) || ...
                    xIndex > size(current.renderedData, 1) || ...
                    yIndex > size(current.renderedData, 2)
                setCursorText('');
                return;
            end
            variableInfo = current.info.Variables(current.variableIndex);
            % Report the actual pointer position, matching Octave's native
            % coordinate bar. Only the sampled value is taken from the
            % nearest NetCDF cell.
            xText = pointerAxisText('X', current.axesInfo.x, xValue);
            yText = pointerAxisText('Y', current.axesInfo.y, yValue);
            valueText = pointerValueText(variableInfo, ...
                current.renderedData(xIndex, yIndex));
            setCursorText(sprintf('%s; %s', xText, yText), valueText);
        catch
            setCursorText('');
        end
    end

    function setCursorText(coordinates, value)
        if nargin < 2, value = ''; end
        if ishandle(handles.cursorText) && ...
                ~strcmp(get(handles.cursorText, 'String'), coordinates)
            set(handles.cursorText, 'String', coordinates);
        end
        if ishandle(handles.cursorValueText) && ...
                ~strcmp(get(handles.cursorValueText, 'String'), value)
            set(handles.cursorValueText, 'String', value);
        end
    end

    function onPlotClicked(~, ~)
        current = guidata(figureHandle);
        if isempty(current.renderedData) || current.yDimension == 0
            return;
        end
        point = get(handles.axes, 'CurrentPoint');
        [xIndex, yIndex] = mcv.nearestGridPoint( ...
            current.xCoordinate, current.yCoordinate, ...
            point(1, 1), point(1, 2));
        if isempty(xIndex) || isempty(yIndex)
            return;
        end
        sourceXIndex = xIndex;
        if isfield(current.geoInfo, 'xOrder') && ...
                numel(current.geoInfo.xOrder) >= xIndex
            sourceXIndex = current.geoInfo.xOrder(xIndex);
        end
        sourceYIndex = yIndex;
        if isfield(current.geoInfo, 'yOrder') && ...
                numel(current.geoInfo.yOrder) >= yIndex
            sourceYIndex = current.geoInfo.yOrder(yIndex);
        end
        current.clickedPoint = [sourceXIndex, sourceYIndex];
        if current.scanDimension == 0
            set(handles.profileButton, 'Enable', 'off');
        else
            set(handles.profileButton, 'Enable', 'on');
        end
        value = double(current.renderedData(xIndex, yIndex));
        xText = coordinateText(current.axesInfo.x, xIndex, yIndex);
        yText = coordinateText(current.axesInfo.y, xIndex, yIndex);
        current.clickedPointLabel = sprintf('%s; %s', xText, yText);
        guidata(figureHandle, current);
        variableInfo = current.info.Variables(current.variableIndex);
        setStatus(sprintf('%s; %s; %s', xText, yText, ...
            variableValueText(variableInfo, value)), false);
    end

    function textValue = variableValueText(variableInfo, value)
        units = mcv.variableUnits(variableInfo);
        label = mcv.variableUnitsLabel(variableInfo.Name, units);
        textValue = sprintf('%s = %s', label, num2str(double(value), 10));
    end

    function textValue = pointerAxisText(label, axisInfo, value)
        if isfield(axisInfo, 'isTime') && axisInfo.isTime
            valueText = datestr(value, 'yyyy-mm-dd HH:MM:SS');
        else
            valueText = num2str(double(value), 6);
        end
        textValue = sprintf('%s = %s', ...
            labelWithUnits(label, axisInfo.units), valueText);
    end

    function textValue = pointerValueText(variableInfo, value)
        units = mcv.variableUnits(variableInfo);
        units = cleanUnits(units);
        valueText = num2str(double(value), 6);
        if isempty(units)
            textValue = sprintf('Value: %s', valueText);
        else
            textValue = sprintf('Value [%s]: %s', units, valueText);
        end
    end

    function label = labelWithUnits(name, units)
        units = cleanUnits(units);
        if isempty(units)
            label = name;
        else
            label = sprintf('%s [%s]', name, units);
        end
    end

    function units = cleanUnits(units)
        if isnumeric(units), units = num2str(units); end
        if iscell(units) && ~isempty(units), units = units{1}; end
        units = char(units);
        if ~isempty(units)
            units(units < 32 | units == 127) = ' ';
            units = strtrim(units);
        end
    end

    function textValue = coordinateText(axisInfo, index, secondIndex)
        valueText = mcv.formatAxisValue(axisInfo, index, secondIndex, 10);
        if isempty(axisInfo.units)
            textValue = sprintf('%s = %s', axisInfo.name, valueText);
        else
            textValue = sprintf('%s = %s %s', axisInfo.name, valueText, axisInfo.units);
        end
    end

    function onHovmoller(~, ~)
        current = guidata(figureHandle);
        if current.variableIndex == 0 || current.yDimension == 0
            setStatus('Select a two-dimensional spatial view first.', true);
            return;
        end
        variableInfo = current.info.Variables(current.variableIndex);
        timeDimension = mcv.findTemporalDimension(current.info, variableInfo);
        if timeDimension == 0 || any(timeDimension == ...
                [current.xDimension, current.yDimension])
            setStatus(['A Hovmoller diagram requires two spatial axes ' ...
                'and a separate time dimension.'], true);
            return;
        end
        if current.isPlaying
            current.isPlaying = false;
            guidata(figureHandle, current);
            set(handles.playButton, 'String', 'Play');
        end

        [transectMode, accepted] = chooseHovmollerTransectMode();
        if ~accepted, return; end
        [vertexX, vertexY, accepted, overlay] = ...
            collectTransectVertices(transectMode);
        if ~accepted, return; end
        current = guidata(figureHandle);
        try
            path = mcv.transectGridPath(current.xCoordinate, ...
                current.yCoordinate, vertexX, vertexY, current.geoInfo, ...
                current.axesInfo);
            if numel(path.xIndices) < 2
                error('mcview:TransectTooShort', ...
                    'The transect must cross at least two grid cells.');
            end
            if ~isempty(overlay) && ishandle(overlay)
                set(overlay, 'XData', path.x, 'YData', path.y, ...
                    'Marker', 'none');
            end

            previousTitle = get(handles.plotPanel, 'Title');
            set(handles.plotPanel, 'Title', sprintf( ...
                'Hovmoller: reading time 0/%d', ...
                variableInfo.Size(timeDimension)));
            current.cancelRequested = false;
            guidata(figureHandle, current);
            try
                result = mcv.readHovmoller(current.filename, current.info, ...
                    variableInfo, current.xDimension, current.yDimension, ...
                    current.indices, current.geoOptions, ...
                    current.maxDisplayPixels, path, @hovmollerProgress);
            catch exception
                set(handles.plotPanel, 'Title', previousTitle);
                current = guidata(figureHandle);
                current.cancelRequested = false;
                guidata(figureHandle, current);
                rethrow(exception);
            end
            set(handles.plotPanel, 'Title', previousTitle);
            current = guidata(figureHandle);
            current.cancelRequested = false;
            guidata(figureHandle, current);
            createHovmollerWindow(result, variableInfo);
            setStatus(sprintf(['Hovmoller diagram created from %d grid ' ...
                'points and %d snapshots.'], size(result.values, 1), ...
                size(result.values, 2)), false);
        catch exception
            if strcmp(exception.identifier, 'mcview:OperationCancelled')
                setStatus('Hovmoller calculation cancelled.', false);
            else
                setStatus(exception.message, true);
            end
        end
    end

    function [mode, accepted] = chooseHovmollerTransectMode()
        labels = {'Horizontal line (constant Y)', ...
            'Vertical line (constant X)', ...
            'Diagonal: lower-left to upper-right', ...
            'Diagonal: upper-left to lower-right', ...
            'Freely drawn transect'};
        keys = {'horizontal', 'vertical', 'diagonal-up', ...
            'diagonal-down', 'free'};
        [choice, accepted] = listdlg('ListString', labels, ...
            'SelectionMode', 'single', 'InitialValue', 5, ...
            'ListSize', [390, 205], 'Name', 'Hovmoller transect', ...
            'PromptString', 'Choose the transect type:');
        if ~accepted || isempty(choice)
            mode = '';
            accepted = false;
        else
            mode = keys{choice};
            accepted = true;
        end
    end

    function [vertexX, vertexY, accepted, overlay] = ...
            collectTransectVertices(mode)
        vertexX = [];
        vertexY = [];
        accepted = false;
        overlay = [];
        oldOverlay = findobj(handles.axes, 'Tag', 'mcviewTransectOverlay');
        if ~isempty(oldOverlay), delete(oldOverlay); end
        if any(strcmp(mode, {'diagonal-up', 'diagonal-down'}))
            [vertexX, vertexY] = mcv.diagonalTransect( ...
                mode, xlim(handles.axes), ylim(handles.axes), ...
                get(handles.axes, 'XDir'), get(handles.axes, 'YDir'));
            overlay = line('Parent', handles.axes, ...
                'XData', vertexX, 'YData', vertexY, ...
                'Color', [1.0, 0.1, 0.7], 'LineWidth', 2.0, ...
                'Marker', 'o', 'MarkerSize', 5, ...
                'Tag', 'mcviewTransectOverlay');
            accepted = true;
            drawnow();
            return;
        end
        oldTitle = get(handles.plotPanel, 'Title');
        oldPointer = get(figureHandle, 'Pointer');
        if strcmp(mode, 'horizontal')
            instruction = ...
                'Horizontal transect: click the desired Y position; Esc cancels';
        elseif strcmp(mode, 'vertical')
            instruction = ...
                'Vertical transect: click the desired X position; Esc cancels';
        else
            instruction = ['Draw transect: left-click vertices; ' ...
                'Enter/right-click finishes; Esc cancels'];
        end
        set(handles.plotPanel, 'Title', instruction);
        try
            set(figureHandle, 'Pointer', 'crosshair');
        catch
        end
        cleanup = onCleanup(@() restoreTransectInteraction( ...
            oldTitle, oldPointer)); %#ok<NASGU>
        figure(figureHandle);
        axes(handles.axes);
        overlay = line('Parent', handles.axes, 'XData', NaN, 'YData', NaN, ...
            'Color', [1.0, 0.1, 0.7], 'LineWidth', 2.0, ...
            'Marker', 'o', 'MarkerSize', 5, ...
            'Tag', 'mcviewTransectOverlay');
        while ishandle(figureHandle)
            [xValue, yValue, button] = ginput(1);
            if isempty(xValue)
                if ~strcmp(mode, 'free'), break; end
                if numel(vertexX) >= 2
                    accepted = true;
                    break;
                end
                set(handles.plotPanel, 'Title', ...
                    'Draw transect: add at least two vertices; Esc cancels');
                continue;
            end
            if button == 27
                break;
            elseif button == 3
                if ~strcmp(mode, 'free'), break; end
                if numel(vertexX) >= 2
                    accepted = true;
                    break;
                end
                set(handles.plotPanel, 'Title', ...
                    'Draw transect: add at least two vertices; Esc cancels');
                continue;
            elseif button ~= 1
                continue;
            end
            xLimits = xlim(handles.axes);
            yLimits = ylim(handles.axes);
            if xValue < min(xLimits) || xValue > max(xLimits) || ...
                    yValue < min(yLimits) || yValue > max(yLimits)
                continue;
            end
            if ~strcmp(mode, 'free')
                [vertexX, vertexY] = mcv.axisAlignedTransect( ...
                    mode, xValue, yValue, xLimits, yLimits);
                accepted = true;
                if ishandle(overlay)
                    set(overlay, 'XData', vertexX, 'YData', vertexY);
                    drawnow();
                end
                break;
            end
            vertexX(end + 1, 1) = xValue; %#ok<AGROW>
            vertexY(end + 1, 1) = yValue; %#ok<AGROW>
            if ishandle(overlay)
                set(overlay, 'XData', vertexX, 'YData', vertexY);
            end
            drawnow();
        end
        if ~accepted && ~isempty(overlay) && ishandle(overlay)
            delete(overlay);
            overlay = [];
        end
    end

    function restoreTransectInteraction(oldTitle, oldPointer)
        if ishandle(handles.plotPanel)
            set(handles.plotPanel, 'Title', oldTitle);
        end
        if ishandle(figureHandle)
            try
                set(figureHandle, 'Pointer', oldPointer);
            catch
            end
        end
    end

    function keepGoing = hovmollerProgress(position, total)
        if ishandle(handles.plotPanel)
            set(handles.plotPanel, 'Title', sprintf( ...
                'Hovmoller: reading time %d/%d', position, total));
        end
        drawnow();
        current = guidata(figureHandle);
        keepGoing = ~current.cancelRequested;
    end

    function createHovmollerWindow(result, variableInfo)
        windowName = sprintf('MCVIEW - Hovmoller - %s', variableInfo.Name);
        hovmollerFigure = figure('Name', windowName, 'NumberTitle', 'off', ...
            'Tag', 'mcviewHovmollerFigure', ...
            'Color', background, 'Units', 'normalized', ...
            'Position', [0.20, 0.16, 0.62, 0.64]);
        hovmollerAxes = axes('Parent', hovmollerFigure, ...
            'Tag', 'mcviewHovmollerAxes', ...
            'Units', 'normalized', 'Position', [0.11, 0.13, 0.75, 0.80]);
        imagesc(hovmollerAxes, result.distance, result.timeValues, ...
            result.values');
        set(hovmollerAxes, 'YDir', 'normal');
        axis(hovmollerAxes, 'tight');
        grid(hovmollerAxes, 'on');
        xlabel(hovmollerAxes, sprintf('Distance along transect [%s]', ...
            result.distanceUnits), 'Interpreter', 'none');
        ylabel(hovmollerAxes, mcv.axisLabel(result.timeAxis), ...
            'Interpreter', 'none');
        applyDateTicks(result.timeAxis, 'y', hovmollerAxes);
        try
            map = colormap(handles.axes);
            colormap(hovmollerAxes, map);
        catch
            colormap(hovmollerFigure, jet(256));
        end
        colorbarHandle = colorbar(hovmollerAxes);
        mcv.setColorbarLabel(colorbarHandle, variableInfo.Name, ...
            mcv.variableUnits(variableInfo));
    end

    function onProfile(~, ~)
        current = guidata(figureHandle);
        if isempty(current.clickedPoint) || current.scanDimension == 0
            setStatus('Select a point on the map first.', true);
            return;
        end
        scanDimension = current.scanDimension;
        indices = current.indices;
        indices(current.xDimension) = current.clickedPoint(1);
        indices(current.yDimension) = current.clickedPoint(2);
        variableInfo = current.info.Variables(current.variableIndex);
        try
            [profileData, coordinate, ~, ~, profileAxesInfo] = mcv.readVariableSlice( ...
                current.filename, current.info, variableInfo, scanDimension, 0, indices);
            current = guidata(figureHandle);
            axisName = profileAxesInfo.x.name;
            if isempty(current.profileFigure) || ~ishandle(current.profileFigure)
                [current.profileFigure, current.profileAxes] = createProfileWindow();
                current.profiles = {};
                current.profileAxisName = axisName;
            elseif ~strcmp(current.profileAxisName, axisName)
                cla(current.profileAxes);
                current.profiles = {};
                current.profileAxisName = axisName;
            end

            pointLabel = current.clickedPointLabel;
            profileLabel = sprintf('%s @ %s', variableInfo.Name, pointLabel);
            hold(current.profileAxes, 'on');
            lineHandle = plot(current.profileAxes, coordinate, double(profileData(:)), ...
                'LineWidth', 1.4);
            profile = struct('axisInfo', profileAxesInfo.x, ...
                'values', double(profileData(:)), 'variable', variableInfo.Name, ...
                'label', profileLabel, 'line', lineHandle);
            current.profiles{end + 1} = profile;
            if numel(current.profiles) > 5
                oldest = current.profiles{1};
                if ishandle(oldest.line), delete(oldest.line); end
                current.profiles(1) = [];
            end
            guidata(figureHandle, current);

            grid(current.profileAxes, 'on');
            xlabel(current.profileAxes, mcv.axisLabel(profileAxesInfo.x), ...
                'Interpreter', 'none');
            ylabel(current.profileAxes, 'Value', 'Interpreter', 'none');
            title(current.profileAxes, sprintf('Profiles along %s', axisName), ...
                'Interpreter', 'none');
            labels = cellfun(@(item) item.label, current.profiles, ...
                'UniformOutput', false);
            try
                legend(current.profileAxes, labels, 'Interpreter', 'none', ...
                    'Location', 'best');
            catch
                legend(current.profileAxes, labels);
            end
            if profileAxesInfo.x.isTime
                applyDateTicks(profileAxesInfo.x, 'x', current.profileAxes);
            end
            figure(current.profileFigure);
        catch exception
            setStatus(exception.message, true);
        end
    end

    function [profileFigure, profileAxes] = createProfileWindow()
        profileFigure = figure('Name', 'MCVIEW - 1D profiles', ...
            'NumberTitle', 'off', 'Color', background, 'Units', 'normalized', ...
            'Position', [0.22, 0.20, 0.58, 0.56]);
        profileAxes = axes('Parent', profileFigure, 'Units', 'normalized', ...
            'Position', [0.11, 0.20, 0.84, 0.72]);
        uicontrol(profileFigure, 'Style', 'checkbox', 'String', 'Log X', ...
            'Units', 'normalized', 'Position', [0.05, 0.05, 0.10, 0.07], ...
            'BackgroundColor', background, ...
            'Callback', @(source, ~) setProfileScale('XScale', source));
        uicontrol(profileFigure, 'Style', 'checkbox', 'String', 'Log Y', ...
            'Units', 'normalized', 'Position', [0.16, 0.05, 0.10, 0.07], ...
            'BackgroundColor', background, ...
            'Callback', @(source, ~) setProfileScale('YScale', source));
        uicontrol(profileFigure, 'Style', 'pushbutton', 'String', 'Clear', ...
            'Units', 'normalized', 'Position', [0.58, 0.05, 0.14, 0.07], ...
            'Callback', @clearProfiles);
        uicontrol(profileFigure, 'Style', 'pushbutton', 'String', 'Export CSV...', ...
            'Units', 'normalized', 'Position', [0.76, 0.05, 0.19, 0.07], ...
            'Callback', @exportProfiles);
    end

    function setProfileScale(propertyName, source)
        current = guidata(figureHandle);
        if isempty(current.profileAxes) || ~ishandle(current.profileAxes), return; end
        if get(source, 'Value')
            value = 'log';
        else
            value = 'linear';
        end
        set(current.profileAxes, propertyName, value);
    end

    function clearProfiles(~, ~)
        current = guidata(figureHandle);
        if ~isempty(current.profileAxes) && ishandle(current.profileAxes)
            cla(current.profileAxes);
        end
        current.profiles = {};
        guidata(figureHandle, current);
    end

    function exportProfiles(~, ~)
        current = guidata(figureHandle);
        if isempty(current.profiles)
            setStatus('There are no profiles to export.', true);
            return;
        end
        [name, folder] = uiputfile('*.csv', 'Export profiles to CSV', ...
            'mcview_profiles.csv');
        if isequal(name, 0), return; end
        filename = fullfile(folder, name);
        fileId = fopen(filename, 'w');
        if fileId < 0
            setStatus(sprintf('Unable to write %s.', filename), true);
            return;
        end
        cleanup = onCleanup(@() fclose(fileId)); %#ok<NASGU>
        fprintf(fileId, 'profile,variable,axis,axis_value,value\n');
        for profileIndex = 1:numel(current.profiles)
            profile = current.profiles{profileIndex};
            safeLabel = strrep(profile.label, '"', '""');
            safeVariable = strrep(profile.variable, '"', '""');
            for row = 1:numel(profile.values)
                fprintf(fileId, '"%s","%s","%s",%.15g,%.15g\n', ...
                    safeLabel, safeVariable, profile.axisInfo.name, ...
                    profile.axisInfo.values(row), profile.values(row));
            end
        end
        setStatus(sprintf('Profiles exported to %s.', filename), false);
    end

    function onCompare(~, ~)
        current = guidata(figureHandle);
        if current.variableIndex == 0 || current.xDimension == 0
            setStatus('Comparison requires at least one displayed dimension.', true);
            return;
        end
        variables = current.info.Variables;
        primaryInfo = variables(current.variableIndex);
        candidateIndices = [];
        for variableIndex = 1:numel(variables)
            if variableIndex == current.variableIndex, continue; end
            try
                mcv.matchSliceDimensions(primaryInfo, variables(variableIndex), ...
                    current.xDimension, current.yDimension, current.indices, ...
                    current.info);
                candidateIndices(end + 1) = variableIndex; %#ok<AGROW>
            catch
            end
        end
        if isempty(candidateIndices)
            setStatus('No other variables are compatible with this view.', true);
            return;
        end
        candidateNames = cell(1, numel(candidateIndices));
        for index = 1:numel(candidateIndices)
            variable = variables(candidateIndices(index));
            if isfield(variable, 'DisplayName')
                candidateNames{index} = variable.DisplayName;
            else
                candidateNames{index} = variable.Name;
            end
        end
        [chosen, accepted] = listdlg('ListString', candidateNames, ...
            'SelectionMode', 'single', 'ListSize', [360, 300], ...
            'Name', 'Compare variables', ...
            'PromptString', 'Choose the comparison variable:');
        if ~accepted || isempty(chosen), return; end
        operations = {'Side by side', 'Difference', 'Ratio'};
        [operationIndex, accepted] = listdlg('ListString', operations, ...
            'SelectionMode', 'single', 'ListSize', [260, 130], ...
            'Name', 'Operation', 'PromptString', 'Choose the operation:');
        if ~accepted || isempty(operationIndex), return; end
        operationKeys = {'side', 'difference', 'ratio'};

        secondaryInfo = variables(candidateIndices(chosen));
        try
            [primaryRead, secondaryRead] = mcv.readComparisonSlices( ...
                current.filename, current.info, primaryInfo, secondaryInfo, ...
                current.xDimension, current.yDimension, current.indices);
            primarySlice = comparisonSlice(primaryInfo, primaryRead.data, ...
                primaryRead.x, primaryRead.y, primaryRead.axesInfo);
            secondarySlice = comparisonSlice(secondaryInfo, secondaryRead.data, ...
                secondaryRead.x, secondaryRead.y, secondaryRead.axesInfo);
            mcv.showComparison(primarySlice, secondarySlice, ...
                operationKeys{operationIndex});
        catch exception
            setStatus(exception.message, true);
        end
    end

    function slice = comparisonSlice(variableInfo, data, x, y, axesInfo)
        slice = struct();
        slice.data = data;
        slice.x = x;
        slice.y = y;
        slice.axesInfo = axesInfo;
        if isfield(variableInfo, 'DisplayName')
            slice.title = variableInfo.DisplayName;
        else
            slice.title = variableInfo.Name;
        end
        slice.variableName = variableInfo.Name;
        units = mcv.variableUnits(variableInfo);
        if isnumeric(units), units = num2str(units); end
        slice.units = char(units);
    end

    function onExportMenu(~, ~)
        options = {'Current view as PNG', 'Editable MATLAB/Octave figure', ...
            'Variable to workspace'};
        [choice, accepted] = listdlg('ListString', options, ...
            'SelectionMode', 'single', 'ListSize', [340, 125], ...
            'Name', 'Export', 'PromptString', 'Choose what to export:');
        if ~accepted || isempty(choice), return; end
        if choice == 1
            onExportImage([], []);
        elseif choice == 2
            onExportEditableFigure();
        else
            onExportWorkspace();
        end
    end

    function onExportEditableFigure()
        current = guidata(figureHandle);
        if current.variableIndex == 0
            setStatus('Select a variable to export first.', true);
            return;
        end
        variableInfo = current.info.Variables(current.variableIndex);
        units = mcv.variableUnits(variableInfo);
        if isnumeric(units), units = num2str(units); end
        try
            mcv.createEditableFigure(handles.axes, variableInfo.Name, ...
                char(units), current.yDimension > 0);
            setStatus('Editable figure created.', false);
        catch exception
            setStatus(exception.message, true);
        end
    end

    function onExportWorkspace()
        current = guidata(figureHandle);
        if current.variableIndex == 0
            setStatus('Select a variable to export first.', true);
            return;
        end
        variableInfo = current.info.Variables(current.variableIndex);
        dimensionCount = numel(variableInfo.Dimensions);
        if dimensionCount >= 3
            modeNames = { ...
                'Current slice at native resolution', ...
                'Selected snapshots along one dimension', ...
                'Complete variable'};
            modeKeys = {'slice', 'snapshots', 'full'};
        else
            modeNames = {'Current slice at native resolution', ...
                'Complete variable'};
            modeKeys = {'slice', 'full'};
        end
        [modeIndex, accepted] = listdlg('ListString', modeNames, ...
            'SelectionMode', 'single', 'ListSize', [390, 145], ...
            'Name', 'Export to workspace', ...
            'PromptString', 'Choose the data to import:');
        if ~accepted || isempty(modeIndex), return; end
        mode = modeKeys{modeIndex};

        snapshotDimension = 0;
        snapshotIndices = [];
        if strcmp(mode, 'snapshots')
            [snapshotDimension, snapshotIndices, accepted] = ...
                chooseWorkspaceSnapshots(current, variableInfo);
            if ~accepted, return; end
            elementCount = prod(double(variableInfo.Size)) / ...
                double(variableInfo.Size(snapshotDimension)) * ...
                numel(snapshotIndices);
            outputSize = double(variableInfo.Size(:))';
            outputSize(snapshotDimension) = numel(snapshotIndices);
            if ~confirmWorkspaceRead( ...
                    sprintf('%d snapshot', numel(snapshotIndices)), ...
                    outputSize, elementCount)
                return;
            end
        elseif strcmp(mode, 'full')
            outputSize = double(variableInfo.Size(:))';
            if isempty(outputSize), outputSize = 1; end
            if ~confirmWorkspaceRead('the complete variable', ...
                    outputSize, prod(outputSize))
                return;
            end
        end

        defaultName = mcv.workspaceVariableName(mcv.variablePath(variableInfo));
        [workspaceName, metadataName, accepted] = ...
            chooseWorkspaceNames(defaultName);
        if ~accepted, return; end

        setStatus(sprintf('Importing %s into the workspace...', ...
            mcv.variablePath(variableInfo)), false);
        drawnow();
        try
            metadata = workspaceMetadata(current, variableInfo, mode);
            if strcmp(mode, 'slice')
                [data, xCoordinate, yCoordinate, selection, axesInfo] = ...
                    mcv.readVariableSlice(current.filename, current.info, ...
                    variableInfo, current.xDimension, current.yDimension, ...
                    current.indices);
                selection.mode = 'slice';
                selection.xDimension = current.xDimension;
                selection.yDimension = current.yDimension;
                metadata.selection = selection;
                metadata.xCoordinate = xCoordinate;
                metadata.yCoordinate = yCoordinate;
                metadata.axesInfo = axesInfo;
            elseif strcmp(mode, 'snapshots')
                [data, selection] = mcv.readVariableSnapshots( ...
                    current.filename, variableInfo, ...
                    snapshotDimension, snapshotIndices);
                metadata.selection = selection;
                axisInfo = mcv.readAxis(current.filename, current.info, ...
                    variableInfo.Dimensions(snapshotDimension), ...
                    variableInfo.Size(snapshotDimension), variableInfo);
                metadata.snapshotAxis = axisInfo.name;
                metadata.snapshotUnits = axisInfo.units;
                metadata.snapshotCoordinates = ...
                    axisInfo.values(snapshotIndices);
                if axisInfo.isTime
                    metadata.snapshotLabels = ...
                        axisInfo.timeLabels(snapshotIndices);
                end
            else
                rawData = mcv.readVariableData( ...
                    current.filename, variableInfo, [], []);
                data = mcv.applyDataConventions(rawData, variableInfo);
                metadata.selection = struct('mode', 'full', ...
                    'originalSize', double(variableInfo.Size(:))');
            end
            metadata.exportedSize = size(data);
            assignin('base', workspaceName, data);
            assignin('base', metadataName, metadata);
            setStatus(sprintf( ...
                'Exported %s (%s) and %s to the workspace.', ...
                workspaceName, formatByteCount(mcv.estimateBytes(data)), ...
                metadataName), false);
        catch exception
            setStatus(exception.message, true);
        end
    end

    function [dimension, indices, accepted] = ...
            chooseWorkspaceSnapshots(current, variableInfo)
        dimensionCount = numel(variableInfo.Dimensions);
        labels = cell(1, dimensionCount);
        for dimensionIndex = 1:dimensionCount
            labels{dimensionIndex} = sprintf('%d: %s (%d elements)', ...
                dimensionIndex, variableInfo.Dimensions(dimensionIndex).Name, ...
                variableInfo.Size(dimensionIndex));
        end
        initialDimension = current.scanDimension;
        if initialDimension == 0
            dimensionNames = {variableInfo.Dimensions.Name};
            isTimeName = cellfun(@(name) any(strcmpi( ...
                name, {'time', 't', 'record'})), dimensionNames);
            initialDimension = find(isTimeName, 1);
        end
        if isempty(initialDimension) || initialDimension == 0
            initialDimension = dimensionCount;
        end
        [dimension, accepted] = listdlg('ListString', labels, ...
            'SelectionMode', 'single', 'InitialValue', initialDimension, ...
            'ListSize', [360, 180], 'Name', 'Snapshot dimension', ...
            'PromptString', 'Choose the snapshot dimension:');
        if ~accepted || isempty(dimension)
            dimension = 0;
            indices = [];
            accepted = false;
            return;
        end
        maximum = double(variableInfo.Size(dimension));
        currentIndex = 1;
        if numel(current.indices) >= dimension
            currentIndex = current.indices(dimension);
        end
        prompt = sprintf([ ...
            'Indices along %s (1..%d). Examples: 1, 1:10, ', ...
            '[1 5 20], all'], ...
            variableInfo.Dimensions(dimension).Name, maximum);
        answer = inputdlg(prompt, 'Snapshots to import', 1, ...
            {num2str(currentIndex)});
        if isempty(answer)
            indices = [];
            accepted = false;
            return;
        end
        try
            indices = mcv.parseIndexSelection(answer{1}, maximum);
            accepted = true;
        catch exception
            setStatus(exception.message, true);
            indices = [];
            accepted = false;
        end
    end

    function accepted = confirmWorkspaceRead(description, outputSize, elementCount)
        estimatedBytes = double(elementCount) * 8;
        question = sprintf([ ...
            'Import %s?\n\nDimensions: %s\nEstimated data memory: %s\n', ...
            'Peak memory usage may be higher while reading.'], ...
            description, formatDimensions(outputSize), ...
            formatByteCount(estimatedBytes));
        answer = questdlg(question, 'Confirm import', ...
            'Import', 'Cancel', 'Cancel');
        accepted = strcmp(answer, 'Import');
    end

    function [workspaceName, metadataName, accepted] = ...
            chooseWorkspaceNames(defaultName)
        answer = inputdlg('Workspace variable name:', ...
            'Export to workspace', 1, {defaultName});
        if isempty(answer)
            workspaceName = '';
            metadataName = '';
            accepted = false;
            return;
        end
        workspaceName = mcv.workspaceVariableName(answer{1});
        maximumLength = namelengthmax();
        metadataBase = workspaceName;
        if numel(metadataBase) > maximumLength - 5
            metadataBase = metadataBase(1:maximumLength - 5);
        end
        metadataName = [metadataBase, '_info'];
        dataExists = evalin('base', sprintf( ...
            'exist(''%s'', ''var'')', workspaceName)) ~= 0;
        metadataExists = evalin('base', sprintf( ...
            'exist(''%s'', ''var'')', metadataName)) ~= 0;
        if dataExists || metadataExists
            overwrite = questdlg(sprintf([ ...
                '%s or %s already exist in the workspace. Overwrite them?'], ...
                workspaceName, metadataName), ...
                'Existing variable', 'Overwrite', 'Cancel', 'Cancel');
            if ~strcmp(overwrite, 'Overwrite')
                accepted = false;
                return;
            end
        end
        accepted = true;
    end

    function metadata = workspaceMetadata(current, variableInfo, mode)
        metadata = struct();
        metadata.source = current.filename;
        metadata.path = mcv.variablePath(variableInfo);
        metadata.name = variableInfo.Name;
        metadata.longName = mcv.getAttribute( ...
            variableInfo, 'long_name', variableInfo.Name);
        metadata.units = mcv.variableUnits(variableInfo);
        metadata.exportMode = mode;
        metadata.originalSize = double(variableInfo.Size(:))';
        if isempty(variableInfo.Dimensions)
            metadata.dimensionNames = {};
        else
            metadata.dimensionNames = {variableInfo.Dimensions.Name};
        end
        if isfield(variableInfo, 'Attributes')
            metadata.attributes = variableInfo.Attributes;
        else
            metadata.attributes = struct([]);
        end
    end

    function textValue = formatDimensions(dimensions)
        if isempty(dimensions)
            textValue = 'scalar';
            return;
        end
        parts = arrayfun(@(value) sprintf('%d', value), ...
            dimensions, 'UniformOutput', false);
        textValue = strjoin(parts, ' x ');
    end

    function textValue = formatByteCount(bytes)
        if bytes >= 1024 ^ 3
            textValue = sprintf('%.2f GB', bytes / 1024 ^ 3);
        elseif bytes >= 1024 ^ 2
            textValue = sprintf('%.2f MB', bytes / 1024 ^ 2);
        elseif bytes >= 1024
            textValue = sprintf('%.2f kB', bytes / 1024);
        else
            textValue = sprintf('%d byte', round(bytes));
        end
    end

    function onExportImage(~, ~)
        [name, folder] = uiputfile('*.png', 'Export view as PNG', 'mcview.png');
        if isequal(name, 0), return; end
        filename = fullfile(folder, name);
        try
            print(figureHandle, filename, '-dpng', '-r150');
            setStatus(sprintf('Image exported to %s.', filename), false);
        catch exception
            setStatus(exception.message, true);
        end
    end

    function onClose(~, ~)
        stopPlayback();
        current = guidata(figureHandle);
        if ~isempty(current.profileFigure) && ishandle(current.profileFigure)
            delete(current.profileFigure);
        end
        delete(figureHandle);
    end

    function setStatus(message, isError)
        set(handles.statusText, 'String', message);
        if isError
            set(handles.statusText, 'ForegroundColor', errorColor);
            if ishandle(handles.detailsText)
                set(handles.detailsText, 'String', {'Error:'; message});
            end
        else
            set(handles.statusText, 'ForegroundColor', [0.25, 0.25, 0.25]);
        end
        % Non forzare qui un aggiornamento grafico: in MATLAB setStatus puo'
        % essere chiamata mentre colorbar/axes stanno completando il proprio
        % update, e un drawnow annidato genera un errore MarkedDirty. I punti
        % che precedono operazioni lunghe e il playback chiamano drawnow in
        % modo esplicito quando l'albero grafico e' stabile.
    end
end
