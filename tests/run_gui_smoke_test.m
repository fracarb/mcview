function run_gui_smoke_test()
%RUN_GUI_SMOKE_TEST Verifica creazione e rendering base della GUI.

    testsFolder = fileparts(mfilename('fullpath'));
    projectFolder = fileparts(testsFolder);
    addpath(projectFolder);
    mcv.setupEnvironment();

    previousVisibility = get(0, 'DefaultFigureVisible');
    visibilityCleanup = onCleanup( ...
        @() set(0, 'DefaultFigureVisible', previousVisibility)); %#ok<NASGU>
    set(0, 'DefaultFigureVisible', 'off');

    filename = [tempname(), '.nc'];
    fileCleanup = onCleanup(@() deleteIfPresent(filename)); %#ok<NASGU>
    nccreate(filename, 'lon', 'Dimensions', {'lon', 4});
    ncwrite(filename, 'lon', [0; 90; 180; 270]);
    ncwriteatt(filename, 'lon', 'units', 'degrees_east');
    ncwriteatt(filename, 'lon', 'axis', 'X');
    nccreate(filename, 'lat', 'Dimensions', {'lat', 3});
    ncwrite(filename, 'lat', [-45; 0; 45]);
    ncwriteatt(filename, 'lat', 'units', 'degrees_north');
    ncwriteatt(filename, 'lat', 'axis', 'Y');
    nccreate(filename, 'field', 'Dimensions', {'lon', 4, 'lat', 3, 'time', 2});
    ncwrite(filename, 'field', reshape(1:24, [4, 3, 2]));
    nccreate(filename, 'u', 'Dimensions', {'lon', 4, 'lat', 3, 'time', 2});
    ncwrite(filename, 'u', reshape(101:124, [4, 3, 2]));
    nccreate(filename, 'v', 'Dimensions', {'lon', 4, 'lat', 3, 'time', 2});
    ncwrite(filename, 'v', reshape(201:224, [4, 3, 2]));

    viewer = mcview(filename);
    viewerCleanup = onCleanup(@() closeIfPresent(viewer)); %#ok<NASGU>
    assert(ishandle(viewer));
    drawnow();
    viewerAxes = findobj(viewer, 'Type', 'axes');
    assert(~isempty(viewerAxes));
    assert(isempty(get(viewerAxes(1), 'Children')));
    viewerState = guidata(viewer);
    assert(viewerState.variableIndex == 0);
    panelTags = {'mcviewDatasetPanel', 'mcviewVariablesPanel', ...
        'mcviewSlicePanel', 'mcviewTimePanel', 'mcviewColorPanel', ...
        'mcviewDisplayPanel', 'mcviewActionsPanel', ...
        'mcviewOverlayPanel', 'mcviewPlotPanel', 'mcviewDetailsPanel'};
    for panelIndex = 1:numel(panelTags)
        assert(isscalar(findobj(viewer, 'Tag', panelTags{panelIndex})));
    end
    assert(strcmp(get(viewerState.handles.statusText, 'Visible'), 'off'));
    cursorReadout = findobj(viewer, 'Tag', 'mcviewCursorReadout');
    assert(isscalar(cursorReadout));
    cursorValue = findobj(viewer, 'Tag', 'mcviewCursorValue');
    assert(isscalar(cursorValue));
    assert(~isempty(get(viewer, 'WindowButtonMotionFcn')));
    plotPanel = findobj(viewer, 'Tag', 'mcviewPlotPanel');
    assert(get(viewerAxes(1), 'Parent') == plotPanel);

    coastCheckbox = findobj(viewer, 'Tag', 'mcviewShowCoast');
    assert(isscalar(coastCheckbox));
    assert(get(coastCheckbox, 'Value') == 1);
    set(coastCheckbox, 'Value', 0);
    coastCallback = get(coastCheckbox, 'Callback');
    feval(coastCallback, coastCheckbox, []);
    viewerState = guidata(viewer);
    assert(~viewerState.geoOptions.showCoast);
    set(coastCheckbox, 'Value', 1);
    feval(coastCallback, coastCheckbox, []);
    viewerState = guidata(viewer);
    assert(viewerState.geoOptions.showCoast);
    coastColorPopup = findobj(viewer, 'Tag', 'mcviewCoastColor');
    assert(isscalar(coastColorPopup));
    set(coastColorPopup, 'Value', 3);
    coastColorCallback = get(coastColorPopup, 'Callback');
    feval(coastColorCallback, coastColorPopup, []);
    viewerState = guidata(viewer);
    assert(isequal(viewerState.geoOptions.coastColor, [0.90, 0.10, 0.10]));
    coastWidthPopup = findobj(viewer, 'Tag', 'mcviewCoastWidth');
    assert(isscalar(coastWidthPopup));
    set(coastWidthPopup, 'Value', 4);
    feval(get(coastWidthPopup, 'Callback'), coastWidthPopup, []);
    viewerState = guidata(viewer);
    assert(viewerState.geoOptions.coastLineWidth == 1.5);

    variableList = findobj(viewer, 'Style', 'listbox');
    callback = get(variableList, 'Callback');
    treeLabels = get(variableList, 'String');
    categoryRow = find(cellfun(@(label) ...
        ~isempty(strfind(label, '3D variables')), treeLabels), 1); %#ok<STREMP>
    assert(~isempty(categoryRow));
    set(variableList, 'Value', categoryRow);
    feval(callback, variableList, []);
    viewerState = guidata(viewer);
    fieldIndex = find(strcmp({viewerState.info.Variables.Name}, 'field'), 1);
    fieldRow = find(viewerState.variableTreeVariableIndices == fieldIndex, 1);
    assert(~isempty(fieldRow));
    set(variableList, 'Value', fieldRow);
    feval(callback, variableList, []);
    drawnow();
    viewerState = guidata(viewer);
    assert(viewerState.variableIndex == fieldIndex);
    assert(~isempty(get(viewerAxes(1), 'Children')));
    assert(strcmp(get(viewerAxes(1), 'YDir'), 'normal'));
    assert(isempty(get(get(viewerAxes(1), 'Title'), 'String')));
    assert(viewerState.geoOptions.showCoast);
    coastline = findobj(viewerAxes(1), 'Tag', 'mcviewCoastline');
    assert(isscalar(coastline));
    assert(get(coastline, 'LineWidth') == 1.5);
    assert(max(abs(xlim(viewerAxes(1)) - [-180, 90])) < 1e-10);
    assert(max(abs(ylim(viewerAxes(1)) - [-45, 45])) < 1e-10);

    % A second static rebuild exercises the cla/colorbar cycle that caused
    % MATLAB to enter the MapColorSpace/MarkedDirty callback.
    lastwarn('');
    set(variableList, 'Value', fieldRow);
    feval(callback, variableList, []);
    drawnow();
    graphicsWarning = lastwarn();
    assert(isempty(strfind(graphicsWarning, ...
        'Attempt to modify the tree during an update traversal'))); %#ok<STREMP>

    flipX = findobj(viewer, 'Tag', 'mcviewFlipX');
    flipY = findobj(viewer, 'Tag', 'mcviewFlipY');
    assert(isscalar(flipX) && isscalar(flipY));
    flipXCallback = get(flipX, 'Callback');
    set(flipX, 'Value', 1);
    feval(flipXCallback, flipX, []);
    drawnow();
    assert(strcmp(get(viewerAxes(1), 'XDir'), 'reverse'));
    set(flipX, 'Value', 0);
    feval(flipXCallback, flipX, []);
    drawnow();
    assert(strcmp(get(viewerAxes(1), 'XDir'), 'normal'));

    interpolationPopup = findobj(viewer, 'Tag', 'mcviewInterpolation');
    assert(isscalar(interpolationPopup));
    interpolationCallback = get(interpolationPopup, 'Callback');
    set(interpolationPopup, 'Value', 2);
    feval(interpolationCallback, interpolationPopup, []);
    drawnow();
    bilinearPlot = findobj(viewerAxes(1), 'Tag', 'mcviewDataPlot');
    assert(numel(get(bilinearPlot, 'CData')) > 12);
    set(interpolationPopup, 'Value', 1);
    feval(interpolationCallback, interpolationPopup, []);
    drawnow();

    imageContoursItem = findobj(viewer, 'Tag', 'mcviewRenderImageContours');
    imageItem = findobj(viewer, 'Tag', 'mcviewRenderImage');
    assert(isscalar(imageContoursItem) && isscalar(imageItem));
    contourCheckbox = findobj(viewer, 'Tag', 'mcviewShowContours');
    contourLevels = findobj(viewer, 'Tag', 'mcviewContourLevels');
    contourColor = findobj(viewer, 'Tag', 'mcviewContourColor');
    contourStyle = findobj(viewer, 'Tag', 'mcviewContourStyle');
    contourWidth = findobj(viewer, 'Tag', 'mcviewContourWidth');
    assert(isscalar(contourCheckbox));
    assert(isscalar(contourLevels) && isscalar(contourColor));
    assert(isscalar(contourStyle) && isscalar(contourWidth));
    set(contourCheckbox, 'Value', 1);
    feval(get(contourCheckbox, 'Callback'), contourCheckbox, []);
    drawnow();
    assert(isscalar(findobj(viewerAxes(1), ...
        'Tag', 'mcviewContourOverlay')));
    viewerState = guidata(viewer);
    assert(strcmp(viewerState.plotOptions.renderMode, 'image-contours'));
    set(contourLevels, 'Value', 3);
    feval(get(contourLevels, 'Callback'), contourLevels, []);
    set(contourColor, 'Value', 3);
    feval(get(contourColor, 'Callback'), contourColor, []);
    set(contourStyle, 'Value', 3);
    feval(get(contourStyle, 'Callback'), contourStyle, []);
    set(contourWidth, 'Value', 4);
    feval(get(contourWidth, 'Callback'), contourWidth, []);
    viewerState = guidata(viewer);
    assert(viewerState.plotOptions.contourCount == 20);
    assert(isequal(viewerState.plotOptions.contourColor, [0.90, 0.10, 0.10]));
    assert(strcmp(viewerState.plotOptions.contourLineStyle, ':'));
    assert(viewerState.plotOptions.contourLineWidth == 1.5);
    set(contourCheckbox, 'Value', 0);
    feval(get(contourCheckbox, 'Callback'), contourCheckbox, []);
    drawnow();

    viewerState = guidata(viewer);
    viewerState.vectorOptions.uVariableIndex = find(strcmp( ...
        {viewerState.info.Variables.Name}, 'u'), 1);
    viewerState.vectorOptions.vVariableIndex = find(strcmp( ...
        {viewerState.info.Variables.Name}, 'v'), 1);
    guidata(viewer, viewerState);
    vectorButton = findobj(viewer, 'Tag', 'mcviewConfigureVectorsButton');
    vectorCheckbox = findobj(viewer, 'Tag', 'mcviewShowVectorsCheckbox');
    vectorColor = findobj(viewer, 'Tag', 'mcviewVectorColor');
    vectorDensity = findobj(viewer, 'Tag', 'mcviewVectorDensity');
    vectorScale = findobj(viewer, 'Tag', 'mcviewVectorScale');
    assert(isscalar(vectorButton) && isscalar(vectorCheckbox));
    assert(isscalar(vectorColor) && isscalar(vectorDensity));
    assert(isscalar(vectorScale));
    overlayPanel = findobj(viewer, 'Tag', 'mcviewOverlayPanel');
    assert(get(vectorColor, 'Parent') == overlayPanel);
    vectorItem = findobj(viewer, 'Tag', 'mcviewShowVectors');
    assert(isscalar(vectorItem));
    feval(get(vectorItem, 'Callback'), vectorItem, []);
    drawnow();
    assert(isscalar(findobj(viewerAxes(1), 'Tag', 'mcviewVectorOverlay')));
    set(vectorColor, 'Value', 3);
    feval(get(vectorColor, 'Callback'), vectorColor, []);
    set(vectorDensity, 'Value', 3);
    feval(get(vectorDensity, 'Callback'), vectorDensity, []);
    set(vectorScale, 'Value', 3);
    feval(get(vectorScale, 'Callback'), vectorScale, []);
    viewerState = guidata(viewer);
    assert(isequal(viewerState.vectorOptions.color, [0.90, 0.10, 0.10]));
    assert(viewerState.vectorOptions.density == 32);
    assert(viewerState.vectorOptions.scale == 1.8);
    feval(get(vectorItem, 'Callback'), vectorItem, []);
    drawnow();

    [editableFigure, editableAxes] = mcv.createEditableFigure( ...
        viewerAxes(1), 'field', '', true);
    assert(ishandle(editableFigure) && ishandle(editableAxes));
    assert(~isempty(get(editableAxes, 'Children')));
    assert(strcmp(get(editableFigure, 'Tag'), 'mcviewEditableFigure'));
    close(editableFigure);

    dataPlot = findobj(viewerAxes(1), 'Tag', 'mcviewDataPlot');
    assert(isscalar(dataPlot));
    viewerState.animationLoop = false;
    viewerState.animationDelay = 0;
    guidata(viewer, viewerState);
    playButton = findobj(viewer, 'Tag', 'mcviewPlay');
    assert(isscalar(playButton));
    playCallback = get(playButton, 'Callback');
    feval(playCallback, playButton, []);
    viewerState = guidata(viewer);
    assert(viewerState.indices(viewerState.scanDimension) == 2);
    assert(isequal(findobj(viewerAxes(1), 'Tag', 'mcviewDataPlot'), dataPlot));
    assert(max(abs(xlim(viewerAxes(1)) - [-180, 90])) < 1e-10);
    assert(max(abs(ylim(viewerAxes(1)) - [-45, 45])) < 1e-10);
    detailsText = findobj(viewer, 'Tag', 'mcviewDetails');
    detailLines = get(detailsText, 'String');
    assert(iscell(detailLines));
    assert(numel(detailLines) >= 3);
    slicePosition = findobj(viewer, 'Tag', 'mcviewSlicePosition');
    assert(isscalar(slicePosition));
    cutModePopup = findobj(viewer, 'Tag', 'mcviewCutMode');
    assert(isscalar(cutModePopup));
    assert(isscalar(findobj(viewer, 'Tag', 'mcviewCutAxis')));
    assert(isscalar(findobj(viewer, 'Tag', 'mcviewCutValue')));
    assert(isscalar(findobj(viewer, 'Tag', 'mcviewApplyCut')));
    assert(isscalar(findobj(viewer, 'Tag', 'mcviewCutPrevious')));
    assert(isscalar(findobj(viewer, 'Tag', 'mcviewCutNext')));
    assert(isscalar(findobj(viewer, 'Tag', 'mcviewScanDimension')));
    assert(isscalar(findobj(viewer, 'Tag', 'mcviewScanSlider')));
    exportButton = findobj(viewer, 'Tag', 'mcviewExport');
    assert(isscalar(exportButton));
    assert(strcmp(get(exportButton, 'String'), 'Export...'));
    hovmollerButton = findobj(viewer, 'Tag', 'mcviewHovmoller');
    assert(isscalar(hovmollerButton));
    assert(strcmp(get(hovmollerButton, 'String'), 'Hovmoller...'));
    assert(strcmp(get(hovmollerButton, 'Enable'), 'on'));
    assert(strcmp(get(get(hovmollerButton, 'Parent'), 'Tag'), ...
        'mcviewActionsPanel'));
    close(viewer);
    fprintf('MCVIEW: graphical smoke test completed.\n');
end

function closeIfPresent(handle)
    if ~isempty(handle) && ishandle(handle)
        close(handle);
    end
end

function deleteIfPresent(filename)
    if exist(filename, 'file') == 2
        delete(filename);
    end
end
