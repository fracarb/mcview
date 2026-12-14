function run_tests()
%RUN_TESTS Test portabili dell'infrastruttura principale di MCVIEW.

    testsFolder = fileparts(mfilename('fullpath'));
    projectFolder = fileparts(testsFolder);
    addpath(projectFolder);

    environment = mcv.setupEnvironment();
    assert(isfield(environment, 'isOctave'));
    assert(environment.isOctave == mcv.isOctave());

    testInputFileResolution();
    testWorkspaceExportHelpers();
    testDimensionSelection();
    testVariableTreeGrouping();
    testViewerLayout();
    testCFAxisSelection();
    testSlicePreparation();
    testBilinearDisplayGrid();
    testNearestGridPoint();
    testContoursAndVectors();
    testHovmollerTransect();
    testCFTime();
    testRangeAndGeography();
    testNetcdfRead();
    testClassicRootVariables();
    testNetcdfGroups();
    testCurvilinearCoordinates();
    testWRFCoordinates();
    testWRFStaggeredVectors();
    testMapProjectionsAndFallbacks();
    testMultiFileConcatenation();
    testMultiFile2DStack();
    testTemporalComparison();

    fprintf('MCVIEW: all tests passed on %s %s.\n', ...
        environment.name, environment.version);
end

function testWorkspaceExportHelpers()
    assert(isequal(mcv.parseIndexSelection('1:3', 8), 1:3));
    assert(isequal(mcv.parseIndexSelection('[1 5 3 5]', 8), [1, 5, 3]));
    assert(isequal(mcv.parseIndexSelection('1:2:7, 8', 8), [1, 3, 5, 7, 8]));
    assert(isequal(mcv.parseIndexSelection('all', 4), 1:4));
    assert(isequal(mcv.parseIndexSelection('4:2', 4), 4:-1:2));

    invalidSelectionRaised = false;
    try
        mcv.parseIndexSelection('1, 9', 8);
    catch exception
        invalidSelectionRaised = strcmp( ...
            exception.identifier, 'mcview:InvalidIndexSelection');
    end
    assert(invalidSelectionRaised);
    assert(strcmp(mcv.workspaceVariableName('/ocean/air-temp'), ...
        'ocean_air_temp'));
    assert(strcmp(mcv.workspaceVariableName('1temperature'), ...
        'nc_1temperature'));
    assert(strcmp(mcv.workspaceVariableName('for'), 'nc_for'));
end

function testInputFileResolution()
    temporaryFolder = tempname();
    mkdir(temporaryFolder);
    cleanup = onCleanup(@() removeFolderIfPresent(temporaryFolder)); %#ok<NASGU>

    firstFile = fullfile(temporaryFolder, 'run_001.nc');
    secondFile = fullfile(temporaryFolder, 'run_002.nc');
    otherFile = fullfile(temporaryFolder, 'notes.txt');
    createEmptyFile(firstFile);
    createEmptyFile(secondFile);
    createEmptyFile(otherFile);

    resolved = mcv.resolveInputFiles(firstFile);
    assert(numel(resolved) == 1);
    canonicalFirst = resolved{1};
    canonicalSecond = mcv.resolveInputFiles(secondFile);
    canonicalSecond = canonicalSecond{1};

    resolved = mcv.resolveInputFiles(fullfile(temporaryFolder, 'run_*.nc'));
    assert(isequal(resolved, {canonicalFirst, canonicalSecond}));

    resolved = mcv.resolveInputFiles( ...
        {secondFile, fullfile(temporaryFolder, 'run_*.nc')});
    assert(isequal(resolved, {canonicalSecond, canonicalFirst}));

    noMatchRaised = false;
    try
        mcv.resolveInputFiles(fullfile(temporaryFolder, 'missing_*.nc'));
    catch exception
        noMatchRaised = strcmp(exception.identifier, 'mcview:NoFilesMatched');
    end
    assert(noMatchRaised);
end

function testViewerLayout()
    layout = mcv.viewerLayout();
    fields = fieldnames(layout);
    for fieldIndex = 1:numel(fields)
        position = layout.(fields{fieldIndex});
        assert(numel(position) == 4);
        assert(all(position >= 0));
        assert(position(1) + position(3) <= 1);
        assert(position(2) + position(4) <= 1);
    end
    leftPanels = {'datasetPanel', 'variablesPanel', 'slicePanel', ...
        'timePanel', 'colorPanel'};
    for panelIndex = 2:numel(leftPanels)
        assert(layout.(leftPanels{panelIndex})(1) == ...
            layout.datasetPanel(1));
        assert(layout.(leftPanels{panelIndex})(3) == ...
            layout.datasetPanel(3));
    end
    mainRegions = {'overlayPanel', 'plotPanel', 'detailsPanel'};
    for regionIndex = 2:numel(mainRegions)
        assert(layout.(mainRegions{regionIndex})(1) == ...
            layout.overlayPanel(1));
        assert(layout.(mainRegions{regionIndex})(3) == ...
            layout.overlayPanel(3));
    end
    assert(layout.displayPanel(1) == layout.overlayPanel(1));
    assert(layout.displayPanel(2) == layout.actionsPanel(2));
    assert(layout.displayPanel(4) == layout.actionsPanel(4));
    assert(layout.actionsPanel(1) > ...
        layout.displayPanel(1) + layout.displayPanel(3));
    assert(abs(layout.actionsPanel(1) + layout.actionsPanel(3) - ...
        (layout.overlayPanel(1) + layout.overlayPanel(3))) < 1e-12);
    assert(layout.displayPanel(2) > layout.overlayPanel(2));
    assert(layout.overlayPanel(2) > layout.plotPanel(2));
    assert(layout.plotPanel(2) > layout.detailsPanel(2));
    assert(layout.detailsPanel(2) == layout.colorPanel(2));
    assert(layout.statusText(3) <= 0.001 && layout.statusText(4) <= 0.001);
    assert(layout.axes(1) >= 0.05 && layout.axes(2) >= 0.10);
    assert(layout.axes(1) + layout.axes(3) <= 0.90);
    assert(layout.axes(2) + layout.axes(4) <= 0.95);
    assert(layout.colorbar(1) > layout.axes(1) + layout.axes(3));
    assert(layout.colorbar(1) + layout.colorbar(3) <= 0.95);
    assert(layout.colorbar(2) == layout.axes(2));
    assert(layout.colorbar(4) == layout.axes(4));
    assert(layout.cursorText(1) == layout.detailsText(1));
    assert(layout.cursorText(3) == layout.detailsText(3));
    assert(layout.cursorText(2) + layout.cursorText(4) < ...
        layout.detailsText(2));
    assert(layout.cursorValueText(1) == layout.cursorText(1));
    assert(layout.cursorValueText(3) == layout.cursorText(3));
    assert(layout.cursorValueText(2) + layout.cursorValueText(4) < ...
        layout.cursorText(2));
    assert(layout.cutPreviousButton(1) == layout.previousButton(1));
    assert(layout.cutPreviousButton(3) == layout.previousButton(3));
    assert(layout.fixedSlider(1) == layout.scanSlider(1));
    assert(layout.fixedSlider(3) == layout.scanSlider(3));
    assert(layout.cutNextButton(1) == layout.nextButton(1));
    assert(layout.fixedValueText(1) == layout.scanValueText(1));
    assert(layout.fixedValueText(3) == layout.scanValueText(3));
    assert(layout.flipHorizontal(1) < layout.flipVertical(1));
    assert(layout.showContours(1) < layout.contourLevelPopup(1));
    assert(layout.vectorButton(1) < layout.showVectors(1));
    assert(layout.showVectors(1) < layout.vectorColorPopup(1));
    assert(layout.vectorColorPopup(1) < layout.vectorDensityPopup(1));
    assert(layout.vectorDensityPopup(1) < layout.vectorScalePopup(1));

    groups = { ...
        {'openButton', 'attributesButton', 'fileText'}, ...
        {'variablesLabel', 'variableList'}, ...
        {'planeLabel', 'planePopup', 'xLabel', 'xPopup', 'yLabel', ...
         'yPopup', 'fixedLabel', 'fixedPopup', 'cutValueLabel', ...
         'cutModePopup', 'fixedEdit', 'applyCutButton', ...
         'cutPreviousButton', 'fixedSlider', 'cutNextButton', ...
         'fixedValueText'}, ...
        {'scanLabel', 'scanPopup', 'previousButton', 'scanSlider', ...
         'nextButton', 'scanValueText', 'firstButton', 'playButton', ...
         'lastButton'}, ...
        {'colormapLabel', 'colormapPopup', 'autoLimits', 'minLabel', ...
         'minEdit', 'maxLabel', 'maxEdit'}, ...
        {'transformLabel', 'transformPopup', 'interpolationLabel', ...
         'interpolationPopup', 'invertColors', 'flipHorizontal', ...
         'flipVertical'}, ...
        {'profileButton', 'hovmollerButton', 'compareButton', ...
         'exportButton'}, ...
        {'mapLabel', 'showCoast', 'coastColorLabel', 'coastColorPopup', ...
         'coastWidthLabel', 'coastWidthPopup', ...
         'contourLabel', 'showContours', 'contourLevelLabel', ...
         'contourLevelPopup', 'contourColorLabel', 'contourColorPopup', ...
         'contourStyleLabel', 'contourStylePopup', 'contourWidthLabel', ...
         'contourWidthPopup', 'vectorLabel', 'vectorButton', ...
         'showVectors', 'vectorColorLabel', 'vectorColorPopup', ...
         'vectorDensityLabel', 'vectorDensityPopup', 'vectorScaleLabel', ...
         'vectorScalePopup'}};
    for groupIndex = 1:numel(groups)
        assertNoLayoutOverlap(layout, groups{groupIndex});
    end
end

function testHovmollerTransect()
    filename = [tempname(), '.nc'];
    cleanup = onCleanup(@() deleteIfPresent(filename)); %#ok<NASGU>
    createHovmollerDataset(filename);

    info = mcv.readDatasetInfo(filename);
    variableInfo = info.Variables(strcmp( ...
        {info.Variables.Name}, 'temperature'));
    [xDimension, yDimension] = ...
        mcv.chooseVariablePlotDimensions(info, variableInfo);
    indices = ones(1, numel(variableInfo.Dimensions));
    [data, xCoordinate, yCoordinate, ~, axesInfo] = ...
        mcv.readVariableSlice(filename, info, variableInfo, ...
        xDimension, yDimension, indices);
    geoOptions = struct('projection', 'auto', 'wrapLongitude', false);
    [data, xCoordinate, yCoordinate, axesInfo, geoInfo] = ...
        mcv.prepareGeographicSlice(data, xCoordinate, yCoordinate, ...
        axesInfo, geoOptions, info, variableInfo);
    [data, xCoordinate, yCoordinate] = mcv.downsampleSlice( ...
        data, xCoordinate, yCoordinate, 100000);

    [horizontalX, horizontalY] = mcv.axisAlignedTransect( ...
        'horizontal', 11.5, 45, [10, 13], [44, 46]);
    assert(isequal(horizontalX, [10; 13]));
    assert(isequal(horizontalY, [45; 45]));
    path = mcv.transectGridPath(xCoordinate, yCoordinate, ...
        horizontalX, horizontalY, geoInfo, axesInfo);
    assert(isequal(path.xIndices(:)', 1:4));
    assert(all(path.yIndices == 2));
    assert(strcmp(path.distanceUnits, 'km'));
    assert(all(diff(path.distance) > 0));

    [verticalX, verticalY] = mcv.axisAlignedTransect( ...
        'vertical', 12, 45, [10, 13], [44, 46]);
    assert(isequal(verticalX, [12; 12]));
    assert(isequal(verticalY, [44; 46]));
    verticalPath = mcv.transectGridPath(xCoordinate, yCoordinate, ...
        verticalX, verticalY, geoInfo, axesInfo);
    assert(all(verticalPath.xIndices == 3));
    assert(isequal(verticalPath.yIndices(:)', 1:3));

    [diagonalUpX, diagonalUpY] = mcv.diagonalTransect( ...
        'diagonal-up', [10, 13], [44, 46]);
    assert(isequal(diagonalUpX, [10; 13]));
    assert(isequal(diagonalUpY, [44; 46]));
    diagonalUpPath = mcv.transectGridPath(xCoordinate, yCoordinate, ...
        diagonalUpX, diagonalUpY, geoInfo, axesInfo);
    assert(diagonalUpPath.xIndices(1) == 1);
    assert(diagonalUpPath.yIndices(1) == 1);
    assert(diagonalUpPath.xIndices(end) == 4);
    assert(diagonalUpPath.yIndices(end) == 3);

    [diagonalDownX, diagonalDownY] = mcv.diagonalTransect( ...
        'diagonal-down', [10, 13], [44, 46]);
    assert(isequal(diagonalDownX, [10; 13]));
    assert(isequal(diagonalDownY, [46; 44]));
    diagonalDownPath = mcv.transectGridPath(xCoordinate, yCoordinate, ...
        diagonalDownX, diagonalDownY, geoInfo, axesInfo);
    assert(diagonalDownPath.xIndices(1) == 1);
    assert(diagonalDownPath.yIndices(1) == 3);
    assert(diagonalDownPath.xIndices(end) == 4);
    assert(diagonalDownPath.yIndices(end) == 1);
    [flippedX, flippedY] = mcv.diagonalTransect( ...
        'diagonal-up', [10, 13], [44, 46], 'reverse', 'normal');
    assert(isequal(flippedX, [13; 10]));
    assert(isequal(flippedY, [44; 46]));

    result = mcv.readHovmoller(filename, info, variableInfo, ...
        xDimension, yDimension, indices, geoOptions, 100000, path, ...
        @(position, total) position <= total);
    expected = repmat((5:8)', 1, 3) + repmat([0, 100, 200], 4, 1);
    assert(isequal(result.values, expected));
    assert(isequal(size(result.values), [4, 3]));
    assert(result.timeAxis.isTime);
    assert(numel(result.timeValues) == 3);

    cancellationRaised = false;
    try
        mcv.readHovmoller(filename, info, variableInfo, ...
            xDimension, yDimension, indices, geoOptions, 100000, path, ...
            @(~, ~) false);
    catch exception
        cancellationRaised = strcmp( ...
            exception.identifier, 'mcview:OperationCancelled');
    end
    assert(cancellationRaised);

    curvilinearX = [0, 0.1, 0.2; 1, 1.1, 1.2; 2, 2.1, 2.2];
    curvilinearY = [40, 41, 42; 40.1, 41.1, 42.1; 40.2, 41.2, 42.2];
    curvedPath = mcv.transectGridPath(curvilinearX, curvilinearY, ...
        [0; 2.2], [40; 42.2], geoInfo, axesInfo);
    assert(numel(curvedPath.xIndices) >= 2);
    assert(all(diff(curvedPath.distance) > 0));
end

function assertNoLayoutOverlap(layout, names)
    for firstIndex = 1:numel(names)
        first = layout.(names{firstIndex});
        for secondIndex = firstIndex + 1:numel(names)
            second = layout.(names{secondIndex});
            overlapWidth = min(first(1) + first(3), ...
                second(1) + second(3)) - max(first(1), second(1));
            overlapHeight = min(first(2) + first(4), ...
                second(2) + second(4)) - max(first(2), second(2));
            assert(overlapWidth <= 1e-12 || overlapHeight <= 1e-12);
        end
    end
end

function testBilinearDisplayGrid()
    data = [0, 1; 1, 2];
    [interpolated, xCoordinate, yCoordinate, applied] = ...
        mcv.bilinearDisplayGrid(data, [0, 10], [-1, 1], 100);
    assert(applied);
    assert(isequal(size(interpolated), [5, 5]));
    assert(abs(interpolated(3, 3) - 1) < 1e-12);
    assert(isequal(xCoordinate, [0, 2.5, 5, 7.5, 10]));
    assert(isequal(yCoordinate, [-1, -0.5, 0, 0.5, 1]));

    xGrid = [0, 1; 0.1, 1.1];
    yGrid = [0, 0.2; 1, 1.2];
    [curvilinearData, curvilinearX, curvilinearY, applied] = ...
        mcv.bilinearDisplayGrid(data, xGrid, yGrid, 100);
    assert(applied);
    assert(isequal(size(curvilinearData), [5, 5]));
    assert(isequal(size(curvilinearX), [5, 5]));
    assert(isequal(size(curvilinearY), [5, 5]));

    [unchanged, ~, ~, applied] = ...
        mcv.bilinearDisplayGrid(data, [0, 10], [-1, 1], 4);
    assert(~applied);
    assert(isequal(unchanged, data));
end

function testNearestGridPoint()
    [xIndex, yIndex] = mcv.nearestGridPoint( ...
        [0, 10, 20], [30, 40], 12, 38);
    assert(xIndex == 2 && yIndex == 2);

    xGrid = [0, 0.2; 1, 1.2; 2, 2.2];
    yGrid = [40, 41; 40.1, 41.1; 40.2, 41.2];
    [xIndex, yIndex] = mcv.nearestGridPoint(xGrid, yGrid, 1.15, 41.05);
    assert(xIndex == 2 && yIndex == 2);

    [largeX, largeY] = ndgrid(1:310, 1:205);
    largeX = largeX + 0.02 .* largeY;
    largeY = largeY + 0.01 .* largeX;
    [xIndex, yIndex] = mcv.nearestGridPoint( ...
        largeX, largeY, largeX(257, 173), largeY(257, 173));
    assert(xIndex == 257 && yIndex == 173);

    [xIndex, yIndex] = mcv.nearestGridPoint( ...
        [NaN, NaN], [NaN, NaN], 0, 0);
    assert(isempty(xIndex) && isempty(yIndex));
end

function testContoursAndVectors()
    levels = mcv.contourLevels([0, 1; 2, NaN], 5, [0, 2]);
    assert(isequal(levels, [0, 0.5, 1, 1.5, 2]));
    automaticLevels = mcv.contourLevels([3, 5; 7, 9], 4, []);
    assert(isequal(automaticLevels, [3, 5, 7, 9]));

    uData = reshape(1:24, [6, 4]);
    vData = ones(6, 4) .* 2;
    vectorField = mcv.prepareVectorField( ...
        uData, vData, 10:10:60, -3:0, 3);
    assert(size(vectorField.u, 2) <= 4);
    assert(size(vectorField.u, 1) <= 4);
    assert(isequal(size(vectorField.x), size(vectorField.u)));
    assert(isequal(size(vectorField.y), size(vectorField.v)));

    centerX = repmat(0:2, 2, 1);
    centerY = repmat([10; 20], 1, 3);
    centerData = reshape(1:6, [2, 3]);
    [edgeX, edgeY, edgeData] = mcv.curvilinearCellEdges( ...
        centerX, centerY, centerData);
    assert(isequal(size(edgeX), [3, 4]));
    assert(max(abs(edgeX(1, :) - [-0.5, 0.5, 1.5, 2.5])) < 1e-12);
    assert(max(abs(edgeY(:, 1)' - [5, 15, 25])) < 1e-12);
    assert(isequal(edgeData(1:2, 1:3), double(centerData)));

    filename = [tempname(), '.nc'];
    cleanup = onCleanup(@() deleteIfPresent(filename)); %#ok<NASGU>
    nccreate(filename, 'lon', 'Dimensions', {'lon', 4});
    ncwrite(filename, 'lon', [0; 90; 180; 270]);
    ncwriteatt(filename, 'lon', 'axis', 'X');
    ncwriteatt(filename, 'lon', 'units', 'degrees_east');
    nccreate(filename, 'lat', 'Dimensions', {'lat', 3});
    ncwrite(filename, 'lat', [-45; 0; 45]);
    ncwriteatt(filename, 'lat', 'axis', 'Y');
    ncwriteatt(filename, 'lat', 'units', 'degrees_north');
    nccreate(filename, 'time', 'Dimensions', {'time', 2});
    ncwrite(filename, 'time', [0; 1]);
    ncwriteatt(filename, 'time', 'axis', 'T');
    ncwriteatt(filename, 'time', 'units', 'hours since 2000-01-01');
    dimensions = {'lon', 4, 'lat', 3, 'time', 2};
    referenceValues = reshape(1:24, [4, 3, 2]);
    nccreate(filename, 'field', 'Dimensions', dimensions);
    ncwrite(filename, 'field', referenceValues);
    nccreate(filename, 'u', 'Dimensions', dimensions);
    ncwrite(filename, 'u', referenceValues + 100);
    nccreate(filename, 'v', 'Dimensions', dimensions);
    ncwrite(filename, 'v', referenceValues + 200);

    info = mcv.readDatasetInfo(filename);
    referenceInfo = info.Variables(find(strcmp( ...
        {info.Variables.Name}, 'field'), 1));
    uInfo = info.Variables(find(strcmp({info.Variables.Name}, 'u'), 1));
    vInfo = info.Variables(find(strcmp({info.Variables.Name}, 'v'), 1));
    [xDimension, yDimension] = ...
        mcv.chooseVariablePlotDimensions(info, referenceInfo);
    options = struct('projection', 'auto', 'wrapLongitude', true);
    overlay = mcv.readVectorOverlay(filename, info, referenceInfo, ...
        uInfo, vInfo, xDimension, yDimension, [1, 1, 2], options, 20);
    assert(isequal(size(overlay.u), [3, 4]));
    assert(all(isfinite(overlay.u(:))));
    assert(overlay.uSelection.start(3) == 2);
    assert(overlay.vSelection.start(3) == 2);
end

function testVariableTreeGrouping()
    variables = [treeVariable('zeta', 1), ...
        treeVariable('Alpha', 1), ...
        treeVariable('beta', 2), ...
        treeVariable('Gamma', 3), ...
        treeVariable('delta', 4), ...
        treeVariable('scalar', 0), ...
        treeVariable('high', 5)];
    info = struct('Variables', variables);

    [labels, variableIndices, nodes, expanded] = mcv.variableTreeRows(info);
    assert(isempty(expanded));
    assert(~any(variableIndices > 0));
    assert(numel(labels) == 7);
    assert(~isempty(strfind(labels{2}, '0D scalars'))); %#ok<STREMP>
    assert(~isempty(strfind(labels{3}, '1D variables'))); %#ok<STREMP>
    assert(~isempty(strfind(labels{4}, '2D variables'))); %#ok<STREMP>
    assert(~isempty(strfind(labels{5}, '3D variables'))); %#ok<STREMP>
    assert(~isempty(strfind(labels{6}, '4D variables'))); %#ok<STREMP>
    assert(~isempty(strfind(labels{7}, '5D+ variables'))); %#ok<STREMP>

    expanded = nodes(2:end);
    [labels, variableIndices] = mcv.variableTreeRows(info, expanded);
    assert(all(ismember(1:numel(variables), variableIndices)));
    alphaRow = find(variableIndices == 2, 1);
    zetaRow = find(variableIndices == 1, 1);
    assert(alphaRow < zetaRow);
    assert(strcmp(strtrim(labels{alphaRow}), 'Alpha'));
end

function testCFAxisSelection()
    longitude = struct('Name', 'lon', 'Size', 4, ...
        'Dimensions', struct('Name', 'lon', 'Length', 4), ...
        'Attributes', struct('Name', {'standard_name', 'units'}, ...
            'Value', {'longitude', 'degrees_east'}));
    latitude = struct('Name', 'lat', 'Size', 3, ...
        'Dimensions', struct('Name', 'lat', 'Length', 3), ...
        'Attributes', struct('Name', {'standard_name', 'units'}, ...
            'Value', {'latitude', 'degrees_north'}));
    fieldDimensions = [struct('Name', 'lat', 'Length', 3), ...
        struct('Name', 'lon', 'Length', 4)];
    field = struct('Name', 'field', 'Size', [3, 4], ...
        'Dimensions', fieldDimensions, 'Attributes', struct([]));
    datasetInfo = struct('Variables', [longitude, latitude, field]);

    [xDimension, yDimension] = ...
        mcv.chooseVariablePlotDimensions(datasetInfo, field);
    assert(xDimension == 2);
    assert(yDimension == 1);
end

function testClassicRootVariables()
    filename = [tempname(), '.nc'];
    cleanup = onCleanup(@() deleteIfPresent(filename)); %#ok<NASGU>
    if mcv.isOctave()
        ncid = netcdf_create(filename, 'CLOBBER');
        xId = netcdf_defDim(ncid, 'x', 3);
        yId = netcdf_defDim(ncid, 'y', 2);
        variableId = netcdf_defVar(ncid, 'mask', 'NC_DOUBLE', [xId, yId]);
        netcdf_endDef(ncid);
        netcdf_putVar(ncid, variableId, reshape(1:6, [3, 2]));
        netcdf_close(ncid);
    else
        ncid = netcdf.create(filename, 'CLOBBER');
        xId = netcdf.defDim(ncid, 'x', 3);
        yId = netcdf.defDim(ncid, 'y', 2);
        variableId = netcdf.defVar(ncid, 'mask', 'NC_DOUBLE', [xId, yId]);
        netcdf.endDef(ncid);
        netcdf.putVar(ncid, variableId, reshape(1:6, [3, 2]));
        netcdf.close(ncid);
    end

    info = mcv.readDatasetInfo(filename);
    variableInfo = info.Variables(strcmp({info.Variables.Name}, 'mask'));
    data = mcv.readVariableData(filename, variableInfo, [], []);
    assert(isequal(sort(double(data(:))), (1:6)'));
    assert(strcmp(mcv.netcdfReadPath('/mask'), 'mask'));
    assert(strcmp(mcv.netcdfReadPath('/group/mask'), '/group/mask'));
end

function testCurvilinearCoordinates()
    filename = [tempname(), '.nc'];
    cleanup = onCleanup(@() deleteIfPresent(filename)); %#ok<NASGU>
    longitude = [350, 351; 0, 1; 10, 11];
    latitude = [40, 41; 40.5, 41.5; 41, 42];
    field = reshape(1:6, [3, 2]);
    nccreate(filename, 'lon', 'Dimensions', {'x', 3, 'y', 2});
    ncwrite(filename, 'lon', longitude);
    ncwriteatt(filename, 'lon', 'standard_name', 'longitude');
    ncwriteatt(filename, 'lon', 'units', 'degrees_east');
    nccreate(filename, 'lat', 'Dimensions', {'x', 3, 'y', 2});
    ncwrite(filename, 'lat', latitude);
    ncwriteatt(filename, 'lat', 'standard_name', 'latitude');
    ncwriteatt(filename, 'lat', 'units', 'degrees_north');
    nccreate(filename, 'field', 'Dimensions', {'x', 3, 'y', 2});
    ncwrite(filename, 'field', field);
    ncwriteatt(filename, 'field', 'coordinates', 'lon lat');

    info = mcv.readDatasetInfo(filename);
    paths = variablePaths(info.Variables);
    variableInfo = info.Variables(strcmp(paths, '/field'));
    [data, xGrid, yGrid, ~, axesInfo] = mcv.readVariableSlice( ...
        filename, info, variableInfo, 1, 2, [1, 1]);
    assert(isequal(data, field));
    assert(isequal(xGrid, longitude));
    assert(isequal(yGrid, latitude));
    assert(mcv.isGeographicAxes(axesInfo));
    options = struct('wrapLongitude', true, ...
        'projection', 'equirectangular', 'showCoast', false);
    [wrappedData, wrappedGrid] = mcv.prepareGeographicSlice( ...
        data, xGrid, yGrid, axesInfo, options);
    assert(isequal(wrappedData, field));
    assert(isequal(wrappedGrid, [-10, -9; 0, 1; 10, 11]));

    nccreate(filename, 'bad_lon', 'Dimensions', {'x', 3, 'y', 2});
    ncwrite(filename, 'bad_lon', zeros(3, 2));
    ncwriteatt(filename, 'bad_lon', 'standard_name', 'longitude');
    ncwriteatt(filename, 'bad_lon', 'units', 'degrees_east');
    nccreate(filename, 'bad_lat', 'Dimensions', {'x', 3, 'y', 2});
    ncwrite(filename, 'bad_lat', zeros(3, 2));
    ncwriteatt(filename, 'bad_lat', 'standard_name', 'latitude');
    ncwriteatt(filename, 'bad_lat', 'units', 'degrees_north');
    nccreate(filename, 'bad_field', 'Dimensions', {'x', 3, 'y', 2});
    ncwrite(filename, 'bad_field', field);
    ncwriteatt(filename, 'bad_field', 'coordinates', 'bad_lon bad_lat');
    invalidInfo = mcv.readDatasetInfo(filename);
    invalidVariable = invalidInfo.Variables(strcmp( ...
        {invalidInfo.Variables.Name}, 'bad_field'));
    [~, invalidX, invalidY, ~, invalidAxes] = mcv.readVariableSlice( ...
        filename, invalidInfo, invalidVariable, 1, 2, [1, 1]);
    assert(isvector(invalidX) && isvector(invalidY));
    assert(~mcv.isGeographicAxes(invalidAxes));
end

function testWRFCoordinates()
    filename = [tempname(), '.nc'];
    cleanup = onCleanup(@() deleteIfPresent(filename)); %#ok<NASGU>

    longitude1 = [-123.0, -122.7; -122.5, -122.2; -122.0, -121.7];
    longitude2 = longitude1 + 0.1;
    latitude1 = [44.0, 44.5; 44.2, 44.7; 44.4, 44.9];
    latitude2 = latitude1 + 0.05;
    field1 = reshape(1:6, [3, 2]);
    field2 = field1 + 10;

    longitude = zeros(2, 2, 3);
    latitude = zeros(2, 2, 3);
    field = zeros(2, 2, 3);
    longitude(1, :, :) = permute(longitude1, [3, 2, 1]);
    longitude(2, :, :) = permute(longitude2, [3, 2, 1]);
    latitude(1, :, :) = permute(latitude1, [3, 2, 1]);
    latitude(2, :, :) = permute(latitude2, [3, 2, 1]);
    field(1, :, :) = permute(field1, [3, 2, 1]);
    field(2, :, :) = permute(field2, [3, 2, 1]);

    dimensions = {'Time', 2, 'south_north', 2, 'west_east', 3};
    nccreate(filename, 'XLON', 'Dimensions', dimensions);
    ncwrite(filename, 'XLON', longitude);
    ncwriteatt(filename, 'XLON', 'units', 'degree_east');
    nccreate(filename, 'XLAT', 'Dimensions', dimensions);
    ncwrite(filename, 'XLAT', latitude);
    ncwriteatt(filename, 'XLAT', 'units', 'degree_north');
    nccreate(filename, 'T2', 'Dimensions', dimensions);
    ncwrite(filename, 'T2', field);

    info = mcv.readDatasetInfo(filename);
    variableInfo = info.Variables(strcmp({info.Variables.Name}, 'T2'));
    [xDimension, yDimension] = ...
        mcv.chooseVariablePlotDimensions(info, variableInfo);
    assert(xDimension == 3 && yDimension == 2);

    [data, xGrid, yGrid, selection, axesInfo] = mcv.readVariableSlice( ...
        filename, info, variableInfo, xDimension, yDimension, [2, 1, 1]);
    assert(isequal(data, field2));
    assert(isequal(xGrid, longitude2));
    assert(isequal(yGrid, latitude2));
    assert(isequal(selection.start, [2, 1, 1]));
    assert(mcv.isGeographicAxes(axesInfo));

    options = struct('wrapLongitude', true, ...
        'projection', 'equirectangular', 'showCoast', true);
    [~, ~, ~, ~, geoInfo] = mcv.prepareGeographicSlice( ...
        data, xGrid, yGrid, axesInfo, options);
    assert(geoInfo.isGeographic);
end

function testWRFStaggeredVectors()
    filename = [tempname(), '.nc'];
    cleanup = onCleanup(@() deleteIfPresent(filename)); %#ok<NASGU>

    massDimensions = {'Time', 1, 'south_north', 2, 'west_east', 3};
    uDimensions = {'Time', 1, 'south_north', 2, 'west_east_stag', 4};
    vDimensions = {'Time', 1, 'south_north_stag', 3, 'west_east', 3};
    massField = reshape(1:6, [3, 2]);
    uField = repmat([0; 2; 4; 6], 1, 2);
    vField = repmat([10, 12, 14], 3, 1);
    uLongitude = repmat([178.5; 179.5; -179.5; -178.5], 1, 2);
    uLatitude = repmat([40, 41], 4, 1);
    vLongitude = repmat([179; -180; -179], 1, 3);
    vLatitude = repmat([39.5, 40.5, 41.5], 3, 1);
    massLongitude = repmat([0; 1; 2], 1, 2);
    massLatitude = repmat([40, 41], 3, 1);

    nccreate(filename, 'T2', 'Dimensions', massDimensions);
    ncwrite(filename, 'T2', permute(massField, [3, 2, 1]));
    nccreate(filename, 'XLONG', 'Dimensions', massDimensions);
    ncwrite(filename, 'XLONG', permute(massLongitude, [3, 2, 1]));
    ncwriteatt(filename, 'XLONG', 'units', 'degree_east');
    nccreate(filename, 'XLAT', 'Dimensions', massDimensions);
    ncwrite(filename, 'XLAT', permute(massLatitude, [3, 2, 1]));
    ncwriteatt(filename, 'XLAT', 'units', 'degree_north');
    nccreate(filename, 'U', 'Dimensions', uDimensions);
    ncwrite(filename, 'U', permute(uField, [3, 2, 1]));
    ncwriteatt(filename, 'U', 'units', 'm s-1');
    nccreate(filename, 'V', 'Dimensions', vDimensions);
    ncwrite(filename, 'V', permute(vField, [3, 2, 1]));
    ncwriteatt(filename, 'V', 'units', 'm s-1');
    nccreate(filename, 'XLONG_U', 'Dimensions', uDimensions);
    ncwrite(filename, 'XLONG_U', permute(uLongitude, [3, 2, 1]));
    ncwriteatt(filename, 'XLONG_U', 'units', 'degree_east');
    nccreate(filename, 'XLAT_U', 'Dimensions', uDimensions);
    ncwrite(filename, 'XLAT_U', permute(uLatitude, [3, 2, 1]));
    ncwriteatt(filename, 'XLAT_U', 'units', 'degree_north');
    nccreate(filename, 'XLONG_V', 'Dimensions', vDimensions);
    ncwrite(filename, 'XLONG_V', permute(vLongitude, [3, 2, 1]));
    ncwriteatt(filename, 'XLONG_V', 'units', 'degree_east');
    nccreate(filename, 'XLAT_V', 'Dimensions', vDimensions);
    ncwrite(filename, 'XLAT_V', permute(vLatitude, [3, 2, 1]));
    ncwriteatt(filename, 'XLAT_V', 'units', 'degree_north');

    info = mcv.readDatasetInfo(filename);
    tInfo = info.Variables(find(strcmp({info.Variables.Name}, 'T2'), 1));
    uInfo = info.Variables(find(strcmp({info.Variables.Name}, 'U'), 1));
    vInfo = info.Variables(find(strcmp({info.Variables.Name}, 'V'), 1));
    [massX, massY] = mcv.chooseVariablePlotDimensions(info, tInfo);
    [uX, uY] = mcv.chooseVariablePlotDimensions(info, uInfo);
    [vX, vY] = mcv.chooseVariablePlotDimensions(info, vInfo);

    [uDataRead, uLongitudeRead, uLatitudeRead, ~, uAxes] = ...
        mcv.readVariableSlice(filename, info, uInfo, uX, uY, [1, 1, 1]);
    assert(isequal(uLongitudeRead, uLongitude));
    assert(isequal(uLatitudeRead, uLatitude));
    assert(strcmp(uAxes.x.name, 'XLONG_U'));
    assert(strcmp(uAxes.y.name, 'XLAT_U'));
    [vDataRead, vLongitudeRead, vLatitudeRead, ~, vAxes] = ...
        mcv.readVariableSlice(filename, info, vInfo, vX, vY, [1, 1, 1]);
    assert(isequal(vLongitudeRead, vLongitude));
    assert(isequal(vLatitudeRead, vLatitude));
    assert(strcmp(vAxes.x.name, 'XLONG_V'));
    assert(strcmp(vAxes.y.name, 'XLAT_V'));

    [uMass, uMassLongitude, uMassLatitude] = mcv.destaggerWRFView( ...
        uDataRead, uLongitudeRead, uLatitudeRead, uAxes, uInfo, uX, uY);
    [vMass, vMassLongitude, vMassLatitude] = mcv.destaggerWRFView( ...
        vDataRead, vLongitudeRead, vLatitudeRead, vAxes, vInfo, vX, vY);
    assert(isequal(size(uMass), [3, 2]));
    assert(isequal(size(vMass), [3, 2]));
    assert(max(abs(uMass(:, 1)' - [1, 3, 5])) < 1e-12);
    assert(max(abs(vMass(1, :) - [11, 13])) < 1e-12);
    assert(isequal(uMassLongitude, vMassLongitude));
    assert(isequal(uMassLatitude, vMassLatitude));
    assert(max(abs(uMassLongitude(:, 1)' - [179, -180, -179])) < 1e-12);
    assert(~any(abs(uMassLongitude(:)) < 1));

    [uAligned, uAlignedLongitude, uAlignedLatitude] = ...
        mcv.destaggerWRFView(uDataRead, uLongitudeRead, uLatitudeRead, ...
        uAxes, uInfo, uX, uY, filename, info, [1, 1, 1]);
    [vAligned, vAlignedLongitude, vAlignedLatitude] = ...
        mcv.destaggerWRFView(vDataRead, vLongitudeRead, vLatitudeRead, ...
        vAxes, vInfo, vX, vY, filename, info, [1, 1, 1]);
    assert(isequal(uAligned, uMass) && isequal(vAligned, vMass));
    assert(isequal(uAlignedLongitude, massLongitude));
    assert(isequal(uAlignedLatitude, massLatitude));
    assert(isequal(vAlignedLongitude, massLongitude));
    assert(isequal(vAlignedLatitude, massLatitude));

    wrappedOptions = struct('projection', 'auto', 'wrapLongitude', true);
    [~, continuousLongitude] = mcv.prepareGeographicSlice( ...
        uMass, uMassLongitude, uMassLatitude, uAxes, wrappedOptions, ...
        info, uInfo);
    assert(max(continuousLongitude(:)) - min(continuousLongitude(:)) < 3);

    [comparisonX, comparisonY] = mcv.matchSliceDimensions( ...
        uInfo, vInfo, uX, uY, [1, 1, 1], info);
    assert(comparisonX == vX && comparisonY == vY);
    [uComparison, vComparison] = mcv.readComparisonSlices( ...
        filename, info, uInfo, vInfo, uX, uY, [1, 1, 1]);
    assert(isequal(size(uComparison.data), [3, 2]));
    assert(isequal(size(vComparison.data), [3, 2]));
    assert(isequal(uComparison.x, vComparison.x));
    assert(isequal(uComparison.y, vComparison.y));

    options = struct('projection', 'auto', 'wrapLongitude', false);
    overlay = mcv.readVectorOverlay(filename, info, tInfo, uInfo, vInfo, ...
        massX, massY, [1, 1, 1], options, 20);
    assert(isequal(size(overlay.u), [2, 3]));
    assert(max(abs(overlay.u(1, :) - [1, 3, 5])) < 1e-12);
    assert(max(abs(overlay.v(:, 1) - [11; 13])) < 1e-12);
    assert(max(abs(overlay.x(1, :) - [0, 1, 2])) < 1e-12);
    assert(max(abs(overlay.y(:, 1) - [40; 41])) < 1e-12);
    overlayFromU = mcv.readVectorOverlay(filename, info, uInfo, uInfo, ...
        vInfo, uX, uY, [1, 1, 1], options, 20);
    assert(isequal(size(overlayFromU.u), [2, 3]));
    assert(isequal(size(overlayFromU.v), [2, 3]));
    assert(max(abs(overlayFromU.x(1, :) - [0, 1, 2])) < 1e-12);
end

function testMapProjectionsAndFallbacks()
    wrfAttributes = struct('Name', ...
        {'MAP_PROJ', 'TRUELAT1', 'TRUELAT2', 'STAND_LON', ...
        'MOAD_CEN_LAT', 'POLE_LAT', 'POLE_LON'}, ...
        'Value', {1, 30, 60, 10, 40, 90, 0});
    wrfInfo = struct('Attributes', wrfAttributes, 'Variables', struct([]));
    lambert = mcv.detectMapProjection(wrfInfo, struct([]));
    lambertInfo = wrfInfo;
    assert(strcmp(lambert.kind, 'lambert_conformal_conic'));
    assert(strcmp(lambert.source, 'wrf'));
    [originX, originY] = mcv.projectMapCoordinates(10, 40, lambert);
    assert(abs(originX) < 1e-8 && abs(originY) < 1e-8);

    nativeProjectionX = [-200000, 0, 200000];
    nativeProjectionY = [-100000, 100000];
    [projectionXGrid, projectionYGrid] = ndgrid( ...
        nativeProjectionX, nativeProjectionY);
    [wrfLongitude, wrfLatitude] = inverseLambertForTest( ...
        projectionXGrid, projectionYGrid, lambert);
    wrfAxes.x = syntheticAxis('XLONG', 'Longitude', 'degrees_east', ...
        'longitude', 'X', wrfLongitude);
    wrfAxes.y = syntheticAxis('XLAT', 'Latitude', 'degrees_north', ...
        'latitude', 'Y', wrfLatitude);
    autoOptions = struct('projection', 'auto', ...
        'wrapLongitude', true, 'showCoast', true);
    [~, rectangularX, rectangularY, ~, rectangularGeo] = ...
        mcv.prepareGeographicSlice(zeros(3, 2), wrfLongitude, wrfLatitude, ...
        wrfAxes, autoOptions, lambertInfo, struct('Attributes', struct([])));
    assert(isvector(rectangularX) && isvector(rectangularY));
    assert(max(abs(rectangularX(:)' - nativeProjectionX ./ 1000)) < 1e-8);
    assert(max(abs(rectangularY(:)' - nativeProjectionY ./ 1000)) < 1e-8);
    assert(rectangularGeo.preserveAspect && rectangularGeo.canShowCoast);

    wrfInfo.Attributes(1).Value = 3;
    mercator = mcv.detectMapProjection(wrfInfo, struct([]));
    assert(strcmp(mercator.kind, 'mercator'));
    [originX, originY] = mcv.projectMapCoordinates(10, 0, mercator);
    assert(abs(originX) < 1e-8 && abs(originY) < 1e-8);

    wrfInfo.Attributes(1).Value = 2;
    polar = mcv.detectMapProjection(wrfInfo, struct([]));
    assert(strcmp(polar.kind, 'polar_stereographic'));
    [poleX, poleY] = mcv.projectMapCoordinates(10, 90, polar);
    assert(abs(poleX) < 1 && abs(poleY) < 1);

    wrfInfo.Attributes(1).Value = 6;
    regularWRF = mcv.detectMapProjection(wrfInfo, struct([]));
    assert(strcmp(regularWRF.kind, 'latitude_longitude'));
    wrfInfo.Attributes(1).Value = 0;
    regularWRF = mcv.detectMapProjection(wrfInfo, struct([]));
    assert(strcmp(regularWRF.kind, 'latitude_longitude'));

    mappingAttributes = struct('Name', ...
        {'grid_mapping_name', 'standard_parallel', ...
        'longitude_of_central_meridian', ...
        'latitude_of_projection_origin', 'earth_radius'}, ...
        'Value', {'lambert_conformal_conic', [30, 60], 10, 40, 6370000});
    mappingVariable = projectionTestVariable('crs', struct([]), mappingAttributes);
    fieldAttributes = struct('Name', 'grid_mapping', 'Value', 'crs');
    fieldVariable = projectionTestVariable('field', struct([]), fieldAttributes);
    cfInfo = struct('Attributes', struct([]), ...
        'Variables', [mappingVariable, fieldVariable]);
    cfProjection = mcv.detectMapProjection(cfInfo, fieldVariable);
    assert(strcmp(cfProjection.source, 'cf'));
    assert(strcmp(cfProjection.kind, 'lambert_conformal_conic'));

    rotatedAttributes = struct('Name', ...
        {'grid_mapping_name', 'grid_north_pole_latitude', ...
        'grid_north_pole_longitude', 'north_pole_grid_longitude'}, ...
        'Value', {'rotated_latitude_longitude', 90, 180, 0});
    rotatedVariable = projectionTestVariable( ...
        'rotated_crs', struct([]), rotatedAttributes);
    rotatedField = projectionTestVariable('rotated_field', struct([]), ...
        struct('Name', 'grid_mapping', 'Value', 'rotated_crs'));
    rotatedInfo = struct('Attributes', struct([]), ...
        'Variables', [rotatedVariable, rotatedField]);
    rotatedProjection = mcv.detectMapProjection(rotatedInfo, rotatedField);
    [rotatedLongitude, rotatedLatitude] = mcv.projectMapCoordinates( ...
        [0, 20], [10, -30], rotatedProjection);
    assert(max(abs(rotatedLongitude - [0, 20])) < 1e-10);
    assert(max(abs(rotatedLatitude - [10, -30])) < 1e-10);
    rotatedAxes.x = syntheticAxis('rlon', 'Rotated longitude', 'degrees', ...
        'grid_longitude', '', [-10, 0, 10]);
    rotatedAxes.y = syntheticAxis('rlat', 'Rotated latitude', 'degrees', ...
        'grid_latitude', '', [-5, 5]);
    [~, directRotatedX, directRotatedY, ~, directRotatedGeo] = ...
        mcv.prepareGeographicSlice(zeros(3, 2), [-10, 0, 10], [-5, 5], ...
        rotatedAxes, autoOptions, rotatedInfo, rotatedField);
    assert(isequal(directRotatedX, [-10, 0, 10]));
    assert(isequal(directRotatedY, [-5, 5]));
    assert(directRotatedGeo.canShowCoast && directRotatedGeo.isProjected);

    longitude = [8, 9, 10];
    latitude = [42, 43];
    data = reshape(1:6, [3, 2]);
    geographicAxes.x = syntheticAxis('lon', 'Longitude', 'degrees_east', ...
        'longitude', 'X', longitude);
    geographicAxes.y = syntheticAxis('lat', 'Latitude', 'degrees_north', ...
        'latitude', 'Y', latitude);
    nativeAxes.x = syntheticAxis('x', 'Easting', 'm', ...
        'projection_x_coordinate', 'X', [0, 1000, 2000]);
    nativeAxes.y = syntheticAxis('y', 'Northing', 'm', ...
        'projection_y_coordinate', 'Y', [0, 1000]);
    geographicAxes.native = struct('x', [0, 1000, 2000], ...
        'y', [0, 1000], 'axesInfo', nativeAxes);
    [~, nativeX, nativeY, ~, metricFallback] = ...
        mcv.prepareGeographicSlice(data, longitude, latitude, ...
        geographicAxes, autoOptions);
    assert(metricFallback.isCartesian && ~metricFallback.canShowCoast);
    assert(isequal(nativeX, [0, 1000, 2000]));
    assert(isequal(nativeY, [0, 1000]));

    [~, regularX, regularY, ~, regularGeo] = ...
        mcv.prepareGeographicSlice(data, longitude, latitude, ...
        rmfield(geographicAxes, 'native'), autoOptions);
    assert(regularGeo.isGeographic && regularGeo.canShowCoast);
    assert(strcmp(regularGeo.projection, 'equirectangular'));
    assert(isequal(regularX, longitude) && isequal(regularY, latitude));

    % NCO can retain WRF XLONG/XLAT while dropping MAP_PROJ. An unmistakable
    % polar grid must still recover a rectangular projected domain.
    inferredPolar = polar;
    inferredPolar.centralLongitude = 12;
    inferredPolar.standardParallel = 75;
    [polarX, polarY] = ndgrid((-3:3) .* 45000, (-4:4) .* 45000);
    [polarLongitude, polarLatitude] = inversePolarForTest( ...
        polarX, polarY, inferredPolar);
    polarAxes.x = syntheticAxis('XLONG', 'Longitude', 'degrees_east', ...
        'longitude', 'X', polarLongitude);
    polarAxes.y = syntheticAxis('XLAT', 'Latitude', 'degrees_north', ...
        'latitude', 'Y', polarLatitude);
    [~, inferredX, inferredY, ~, inferredGeo] = ...
        mcv.prepareGeographicSlice(zeros(size(polarX)), ...
        polarLongitude, polarLatitude, polarAxes, autoOptions);
    assert(inferredGeo.isProjected && inferredGeo.canShowCoast);
    assert(strcmp(inferredGeo.projection, 'polar_stereographic'));
    assert(strcmp(inferredGeo.mapProjection.source, 'inferred'));
    assert(isvector(inferredX) && isvector(inferredY));
    assert(max(abs(diff(inferredX) - median(diff(inferredX)))) < 1e-6);
    assert(max(abs(diff(inferredY) - median(diff(inferredY)))) < 1e-6);

    southernPolar = inferredPolar;
    southernPolar.latitudeOfOrigin = -90;
    southernPolar.standardParallel = -71;
    southernPolar.centralLongitude = -30;
    [southLongitude, southLatitude] = inversePolarForTest( ...
        polarX, polarY, southernPolar);
    southAxes.x = syntheticAxis('XLONG', 'Longitude', 'degrees_east', ...
        'longitude', 'X', southLongitude);
    southAxes.y = syntheticAxis('XLAT', 'Latitude', 'degrees_north', ...
        'latitude', 'Y', southLatitude);
    southProjection = mcv.inferMapProjection( ...
        southLongitude, southLatitude, southAxes);
    assert(southProjection.canProject);
    assert(southProjection.latitudeOfOrigin == -90);
    assert(abs(southProjection.centralLongitude + 30) < 1e-8);

    [~, projectedX, projectedY, projectedAxes, projectedGeo] = ...
        mcv.prepareGeographicSlice(data, longitude, latitude, ...
        geographicAxes, autoOptions, cfInfo, fieldVariable);
    assert(projectedGeo.isProjected && projectedGeo.canShowCoast);
    assert(strcmp(projectedGeo.projection, 'lambert_conformal_conic'));
    assert(strcmp(projectedAxes.x.units, 'm'));
    assert(isequal(projectedX, [0, 1000, 2000]));
    assert(isequal(projectedY, [0, 1000]));

    [coastX, coastY] = mcv.prepareCoastline( ...
        [9.5; 10; 10.5], [39.5; 40; 40.5], projectedGeo, longitude, true);
    assert(any(isfinite(coastX)) && any(isfinite(coastY)));
end

function variableInfo = projectionTestVariable(name, dimensions, attributes)
    variableInfo = struct('Name', name, 'Size', 1, ...
        'Dimensions', dimensions, 'Attributes', attributes, ...
        'Path', ['/', name], 'GroupPath', '');
end

function [longitude, latitude] = inverseLambertForTest(x, y, projection)
    parallels = projection.standardParallel;
    if numel(parallels) < 2, parallels(2) = parallels(1); end
    phi1 = parallels(1) .* pi ./ 180;
    phi2 = parallels(2) .* pi ./ 180;
    phi0 = projection.latitudeOfOrigin .* pi ./ 180;
    lambda0 = projection.centralLongitude .* pi ./ 180;
    if abs(phi1 - phi2) < 1e-12
        cone = sin(phi1);
    else
        cone = log(cos(phi1) ./ cos(phi2)) ./ ...
            log(tan(pi / 4 + phi2 / 2) ./ tan(pi / 4 + phi1 / 2));
    end
    factor = cos(phi1) .* tan(pi / 4 + phi1 / 2) .^ cone ./ cone;
    rho0 = projection.earthRadius .* factor ./ ...
        tan(pi / 4 + phi0 / 2) .^ cone;
    rho = sqrt(x .^ 2 + (rho0 - y) .^ 2);
    theta = atan2(x, rho0 - y);
    latitude = (2 .* atan((projection.earthRadius .* factor ./ rho) ...
        .^ (1 ./ cone)) - pi / 2) .* 180 ./ pi;
    longitude = (lambda0 + theta ./ cone) .* 180 ./ pi;
end

function [longitude, latitude] = inversePolarForTest(x, y, projection)
    hemisphere = sign(projection.latitudeOfOrigin);
    if hemisphere == 0, hemisphere = 1; end
    scale = (1 + sin(abs(projection.standardParallel) .* pi ./ 180)) ./ 2;
    rho = hypot(x, y);
    latitude = hemisphere .* (pi ./ 2 - ...
        2 .* atan(rho ./ (2 .* projection.earthRadius .* scale)));
    delta = atan2(x, -hemisphere .* y);
    longitude = projection.centralLongitude + delta .* 180 ./ pi;
    longitude = mod(longitude + 180, 360) - 180;
    latitude = latitude .* 180 ./ pi;
end

function testRangeAndGeography()
    assert(abs(mcv.percentile([1, 2, 3, 4], 25) - 1.75) < 1e-12);
    assert(abs(mcv.percentile([1, 2, 3, 4], 98) - 3.94) < 1e-12);
    assert(strcmp(mcv.variableUnitsLabel('temperature', 'K'), 'temperature [K]'));
    assert(strcmp(mcv.variableUnitsLabel('mask', ''), 'mask'));
    unitVariable = struct('Name', 'temperature', 'Attributes', ...
        struct('Name', 'units', 'Value', 'K'));
    assert(strcmp(mcv.variableUnits(unitVariable), 'K'));
    acetVariable = struct('Name', 'acet', 'Attributes', ...
        struct('Name', 'units', 'Value', char(0)));
    assert(strcmp(mcv.variableUnits(acetVariable), 'ppmv'));
    unknownVariable = struct('Name', 'unknown', 'Attributes', ...
        struct('Name', 'units', 'Value', char(0)));
    assert(isempty(mcv.variableUnits(unknownVariable)));
    assert(isequal(mcv.coastlineColor('Black'), [0, 0, 0]));
    assert(isequal(mcv.coastlineColor('White'), [1, 1, 1]));
    assert(isequal(mcv.coastlineColor('Red'), [0.90, 0.10, 0.10]));
    assert(isequal(mcv.coastlineColor('Gray'), [0.45, 0.45, 0.45]));
    assert(isequal(mcv.coastlineColor('Cyan'), [0.05, 0.80, 0.85]));
    map = mcv.divergingMap(5);
    assert(isequal(size(map), [5, 3]));
    assert(all(abs(map(3, :) - 1) < 1e-12));

    longitude = [0, 90, 180, 270];
    latitude = [-45, 45];
    data = reshape(1:8, [4, 2]);
    axesInfo.x = syntheticAxis('lon', 'Longitude', 'degrees_east', ...
        'longitude', 'X', longitude);
    axesInfo.y = syntheticAxis('lat', 'Latitude', 'degrees_north', ...
        'latitude', 'Y', latitude);
    options = struct('wrapLongitude', true, ...
        'projection', 'equirectangular', 'showCoast', true);
    [wrappedData, wrappedLongitude, projectedLatitude, ~, geoInfo] = ...
        mcv.prepareGeographicSlice(data, longitude, latitude, axesInfo, options);
    assert(geoInfo.isGeographic);
    assert(isequal(wrappedLongitude, [-180, -90, 0, 90]));
    assert(isequal(wrappedData, data([3, 4, 1, 2], :)));
    assert(isequal(projectedLatitude, latitude));
    assert(isequal(geoInfo.xLimits, [-180, 90]));
    assert(isequal(geoInfo.yLimits, [-45, 45]));

    swappedAxes.x = axesInfo.y;
    swappedAxes.y = axesInfo.x;
    swappedData = data';
    [swappedData, swappedLatitude, swappedLongitude, ~, swappedGeo] = ...
        mcv.prepareGeographicSlice(swappedData, latitude, longitude, ...
        swappedAxes, options);
    assert(swappedGeo.isGeographic && swappedGeo.axesSwapped);
    assert(isequal(swappedLatitude, latitude));
    assert(isequal(swappedLongitude, [-180, -90, 0, 90]));
    assert(isequal(swappedData, data([3, 4, 1, 2], :)'));
    assert(isequal(swappedGeo.xOrder, 1:2));
    assert(isequal(swappedGeo.yOrder, [3, 4, 1, 2]));
    assert(isequal(swappedGeo.xLimits, [-45, 45]));
    assert(isequal(swappedGeo.yLimits, [-180, 90]));

    [coastX, coastY] = mcv.prepareCoastline( ...
        [10; 20], [30; 40], swappedGeo, swappedLongitude, true);
    assert(isequal(coastX, [30; 40]));
    assert(isequal(coastY, [10; 20]));

    options.projection = 'mercator';
    [~, ~, mercatorLatitude, ~, geoInfo] = ...
        mcv.prepareGeographicSlice(data, longitude, latitude, axesInfo, options);
    assert(strcmp(geoInfo.projection, 'mercator'));
    assert(abs(mercatorLatitude(1) + mercatorLatitude(2)) < 1e-10);
    assert(max(abs(geoInfo.yLimits - ...
        [mercatorLatitude(1), mercatorLatitude(2)])) < 1e-10);
    [~, swappedMercatorLatitude, ~, ~, swappedMercatorGeo] = ...
        mcv.prepareGeographicSlice(data', latitude, longitude, ...
        swappedAxes, options);
    assert(swappedMercatorGeo.axesSwapped);
    assert(abs(swappedMercatorLatitude(1) + swappedMercatorLatitude(2)) < 1e-10);
    [coastLongitude, coastLatitude] = mcv.coastlineData('mercator');
    assert(numel(coastLongitude) == numel(coastLatitude));
    assert(numel(coastLongitude) > 400000);
    assert(any(isnan(coastLongitude)));
    assert(all(isfinite(coastLatitude(~isnan(coastLatitude)))));
    [wrappedLine, wrappedLatitude] = mcv.wrapLineLongitude( ...
        [-2; 2; NaN; 170; -170], [1; 1; NaN; 2; 2], '360');
    assert(any(isnan(wrappedLine(1:3))));
    finiteJumps = abs(diff(wrappedLine));
    finiteJumps = finiteJumps(isfinite(finiteJumps));
    assert(all(finiteJumps <= 180));
    assert(numel(wrappedLine) == numel(wrappedLatitude));

    largeData = reshape(1:10000, [100, 100]);
    [reduced, reducedX, reducedY, sampling] = mcv.downsampleSlice( ...
        largeData, 1:100, 1:100, 1000);
    assert(sampling.wasDownsampled);
    assert(numel(reduced) <= 1200);
    assert(reducedX(1) == 1 && reducedX(end) == 100);
    assert(reducedY(1) == 1 && reducedY(end) == 100);
    assert(reduced(1, 1) == largeData(1, 1));
    assert(reduced(end, end) == largeData(end, end));
    assert(mcv.estimateBytes(reduced) > 0);
end

function info = syntheticAxis(name, longName, units, standardName, axisName, values)
    info = struct('name', name, 'longName', longName, 'units', units, ...
        'standardName', standardName, 'axis', axisName, ...
        'calendar', 'standard', 'values', values, 'plotValues', values, ...
        'isCoordinate', true, 'isTime', false);
end

function testNetcdfGroups()
    filename = [tempname(), '.nc'];
    cleanup = onCleanup(@() deleteIfPresent(filename)); %#ok<NASGU>
    createGroupedDataset(filename);

    info = mcv.readDatasetInfo(filename);
    paths = variablePaths(info.Variables);
    assert(any(strcmp(paths, '/ocean/x')));
    assert(any(strcmp(paths, '/ocean/nested/salt')));
    temperatureIndex = find(strcmp(paths, '/ocean/temperature'), 1);
    assert(~isempty(temperatureIndex));
    variableInfo = info.Variables(temperatureIndex);
    [data, coordinate, ~, selection, axesInfo] = mcv.readVariableSlice( ...
        filename, info, variableInfo, 1, 0, 1);
    assert(isequal(data(:), [4; 5; 6]));
    assert(isequal(coordinate, [10, 20, 30]));
    assert(strcmp(axesInfo.x.units, 'km'));
    assert(isequal(selection.count, 3));

    sampleInfo = info.Variables(strcmp(paths, '/ocean/sample'));
    [sampleData, auxiliaryCoordinate, ~, ~, sampleAxes] = ...
        mcv.readVariableSlice(filename, info, sampleInfo, 1, 0, 1);
    assert(isequal(sampleData(:), [7; 8; 9]));
    assert(isequal(auxiliaryCoordinate, [42, 43, 44]));
    assert(strcmp(sampleAxes.x.units, 'degrees_east'));

    [treeLabels, treeVariables, treeGroups, expandedGroups] = ...
        mcv.variableTreeRows(info);
    assert(isempty(expandedGroups));
    dimensionRow = find(cellfun(@(label) ...
        ~isempty(strfind(label, '1D variables')), treeLabels), 1); %#ok<STREMP>
    assert(~isempty(dimensionRow));
    dimensionNode = treeGroups{dimensionRow};
    [treeLabels, treeVariables, treeGroups] = ...
        mcv.variableTreeRows(info, {dimensionNode});
    oceanRow = find(cellfun(@(label) ...
        ~isempty(strfind(label, '[+] ocean')), treeLabels), 1); %#ok<STREMP>
    assert(~isempty(oceanRow));
    oceanNode = treeGroups{oceanRow};
    [treeLabels, treeVariables, treeGroups] = ...
        mcv.variableTreeRows(info, {dimensionNode, oceanNode});
    nestedRow = find(cellfun(@(label) ...
        ~isempty(strfind(label, '[+] nested')), treeLabels), 1); %#ok<STREMP>
    saltIndex = find(strcmp(paths, '/ocean/nested/salt'), 1);
    assert(~isempty(nestedRow));
    nestedNode = treeGroups{nestedRow};
    directNames = {'longitude', 'sample', 'temperature', 'x'};
    directRows = zeros(1, numel(directNames));
    for nameIndex = 1:numel(directNames)
        variableIndex = find(strcmp(paths, ...
            ['/ocean/', directNames{nameIndex}]), 1);
        directRows(nameIndex) = find(treeVariables == variableIndex, 1);
    end
    assert(all(diff(directRows) > 0));

    expandedNodes = {dimensionNode, oceanNode, nestedNode};
    [expandedLabels, expandedVariables, expandedPaths] = ...
        mcv.variableTreeRows(info, expandedNodes);
    nestedRow = find(strcmp(expandedPaths, nestedNode), 1);
    assert(~isempty(strfind(expandedLabels{nestedRow}, '[-] nested'))); %#ok<STREMP>
    assert(any(expandedVariables == saltIndex));

    [collapsedLabels, collapsedVariables, collapsedPaths] = ...
        mcv.variableTreeRows(info, {dimensionNode, oceanNode});
    nestedRow = find(strcmp(collapsedPaths, nestedNode), 1);
    assert(~isempty(strfind(collapsedLabels{nestedRow}, '[+] nested'))); %#ok<STREMP>
    assert(~any(collapsedVariables == saltIndex));
end

function testMultiFileConcatenation()
    firstFile = [tempname(), '.nc'];
    secondFile = [tempname(), '.nc'];
    cleanupFirst = onCleanup(@() deleteIfPresent(firstFile)); %#ok<NASGU>
    cleanupSecond = onCleanup(@() deleteIfPresent(secondFile)); %#ok<NASGU>
    createTimeDataset(firstFile, [0, 1], reshape(1:4, [2, 2]));
    createTimeDataset(secondFile, [2, 3], reshape(5:8, [2, 2]));

    % L'ordine inverso verifica il riordinamento dalla coordinata temporale.
    info = mcv.readDatasetInfo({secondFile, firstFile});
    paths = variablePaths(info.Variables);
    variableInfo = info.Variables(strcmp(paths, '/temperature'));
    assert(isequal(double(variableInfo.Size(:))', [2, 4]));
    assert(variableInfo.ConcatDimension == 2);

    [data, xCoordinate, timeCoordinate, selection, axesInfo] = ...
        mcv.readVariableSlice({secondFile, firstFile}, info, ...
        variableInfo, 1, 2, [1, 1]);
    assert(isequal(data, reshape(1:8, [2, 4])));
    assert(isequal(xCoordinate, [10, 20]));
    assert(isequal(timeCoordinate, ...
        datenum(2000, 1, 1) + [0, 1, 2, 3]));
    assert(axesInfo.y.isTime);
    assert(isequal(selection.count, [2, 4]));

    [lastFrame, ~, ~, lastSelection] = mcv.readVariableSlice( ...
        {secondFile, firstFile}, info, variableInfo, 1, 0, [1, 4]);
    assert(isequal(lastFrame(:), [7; 8]));
    assert(isequal(lastSelection.start, [1, 4]));

    [fastLimits, fastValues] = mcv.computeVariableRange( ...
        {secondFile, firstFile}, variableInfo, 'fast');
    [allLimits, allValues] = mcv.computeVariableRange( ...
        {secondFile, firstFile}, variableInfo, 'all');
    assert(isequal(fastLimits, [1, 8]));
    assert(isequal(allLimits, [1, 8]));
    assert(numel(fastValues) < numel(allValues));

    cancelled = false;
    try
        mcv.computeVariableRange({secondFile, firstFile}, variableInfo, ...
            'all', @(position, ~) position < 2);
    catch exception
        cancelled = strcmp(exception.identifier, 'mcview:Cancelled');
    end
    assert(cancelled);
end

function testMultiFile2DStack()
    files = cell(1, 3);
    cleanups = cell(1, 3);
    for fileIndex = 1:3
        files{fileIndex} = [tempname(), '.nc'];
        cleanups{fileIndex} = onCleanup( ...
            @() deleteIfPresent(files{fileIndex})); %#ok<NASGU>
        values = reshape(1:6, [2, 3]) + (fileIndex - 1) * 10;
        create2DFieldDataset(files{fileIndex}, values);
    end

    info = mcv.readDatasetInfo(files);
    paths = variablePaths(info.Variables);
    variableInfo = info.Variables(strcmp(paths, '/temperature'));
    assert(isequal(double(variableInfo.Size(:))', [2, 3, 3]));
    assert(variableInfo.ConcatDimension == 3);
    assert(variableInfo.SyntheticConcatDimension);
    assert(strcmp(variableInfo.Dimensions(3).Name, 'file_index'));

    xInfo = info.Variables(strcmp(paths, '/x'));
    yInfo = info.Variables(strcmp(paths, '/y'));
    assert(isequal(double(xInfo.Size(:))', 2));
    assert(isequal(double(yInfo.Size(:))', 3));
    assert(xInfo.ConcatDimension == 0 && yInfo.ConcatDimension == 0);

    [secondField, xCoordinate, yCoordinate, selection] = ...
        mcv.readVariableSlice(files, info, variableInfo, 1, 2, [1, 1, 2]);
    assert(isequal(secondField, reshape(11:16, [2, 3])));
    assert(isequal(xCoordinate, [10, 20]));
    assert(isequal(yCoordinate, [40, 50, 60]));
    assert(isequal(selection.start, [1, 1, 2]));

    [xzSlice, ~, fileCoordinate] = mcv.readVariableSlice( ...
        files, info, variableInfo, 1, 3, [1, 2, 1]);
    expected = [3, 13, 23; 4, 14, 24];
    assert(isequal(xzSlice, expected));
    assert(isequal(fileCoordinate, 1:3));

    fullData = mcv.readVariableData(files, variableInfo, [], []);
    assert(isequal(size(fullData), [2, 3, 3]));
    assert(isequal(fullData(:, :, 3), reshape(21:26, [2, 3])));

    secondaryInfo = info.Variables(strcmp(paths, '/humidity'));
    [primaryComparison, secondaryComparison] = ...
        mcv.readComparisonSlices(files, info, variableInfo, secondaryInfo, ...
        1, 2, [1, 1, 3]);
    assert(primaryComparison.selection.start(3) == 3);
    assert(secondaryComparison.selection.start(3) == 3);
    assert(isequal(primaryComparison.data, reshape(21:26, [2, 3])));
    assert(isequal(secondaryComparison.data, reshape(121:126, [2, 3])));
end

function testTemporalComparison()
    filename = [tempname(), '.nc'];
    cleanup = onCleanup(@() deleteIfPresent(filename)); %#ok<NASGU>
    createTemporalComparisonDataset(filename);

    info = mcv.readDatasetInfo(filename);
    names = {info.Variables.Name};
    primaryInfo = info.Variables(strcmp(names, 'primary'));
    secondaryInfo = info.Variables(strcmp(names, 'secondary'));
    [primary, secondary] = mcv.readComparisonSlices( ...
        filename, info, primaryInfo, secondaryInfo, 1, 2, [1, 1, 2]);

    assert(primary.selection.start(3) == 2);
    assert(secondary.selection.start(3) == 3);
    assert(isequal(primary.data, reshape(5:8, [2, 2])));
    assert(isequal(secondary.data, reshape(109:112, [2, 2])));
end

function testCFTime()
    [dates, isTime, labels, isNonGregorian] = mcv.decodeCFTime( ...
        [0, 1.5], 'days since 2000-01-01 00:00:00', 'standard');
    assert(isTime);
    assert(~isNonGregorian);
    assert(abs(dates(1) - datenum(2000, 1, 1)) < 1e-10);
    assert(abs((dates(2) - dates(1)) - 1.5) < 1e-10);
    assert(strcmp(labels{2}, '2000-01-02 12:00:00'));

    [calendar360, isTime, labels360, isNonGregorian] = mcv.decodeCFTime( ...
        [0, 1, 2, 31, 360], 'days since 2000-01-30', '360_day');
    assert(isTime && isNonGregorian);
    assert(isequal(diff(calendar360), [1, 1, 29, 329]));
    assert(strcmp(labels360{1}, '2000-01-30 00:00:00'));
    assert(strcmp(labels360{2}, '2000-02-01 00:00:00'));
    assert(strcmp(labels360{4}, '2000-03-01 00:00:00'));
    assert(strcmp(labels360{5}, '2001-01-30 00:00:00'));

    [~, isTime, noLeapLabels, isNonGregorian] = mcv.decodeCFTime( ...
        [0, 1, 2, 365], 'days since 2000-02-28', 'noleap');
    assert(isTime && isNonGregorian);
    assert(strcmp(noLeapLabels{2}, '2000-03-01 00:00:00'));
    assert(strcmp(noLeapLabels{4}, '2001-02-28 00:00:00'));

    [~, isTime, allLeapLabels, isNonGregorian] = mcv.decodeCFTime( ...
        [0, 1, 2, 366], 'days since 2001-02-28', 'all_leap');
    assert(isTime && isNonGregorian);
    assert(strcmp(allLeapLabels{2}, '2001-02-29 00:00:00'));
    assert(strcmp(allLeapLabels{3}, '2001-03-01 00:00:00'));
    assert(strcmp(allLeapLabels{4}, '2002-02-28 00:00:00'));

    [~, invalidTime] = mcv.decodeCFTime( ...
        0, 'days since 2000-01-31', '360_day');
    assert(~invalidTime);
end

function testDimensionSelection()
    [nearestIndex, actualValue] = mcv.nearestCoordinateIndex( ...
        [-10, 0, 10, 20], 7);
    assert(nearestIndex == 3 && actualValue == 10);

    mapping = struct('x', 1, 'y', 2, 'z', 3);
    [dimensions, cutDimension, planeName] = mcv.planeDimensions(mapping, 2);
    assert(isequal(dimensions, [1, 2]) && cutDimension == 3 && strcmp(planeName, 'XY'));
    [dimensions, cutDimension] = mcv.planeDimensions(mapping, 3);
    assert(isequal(dimensions, [1, 3]) && cutDimension == 2);
    fourDimensionalVariable = struct('Size', [150, 150, 44, 1]);
    assert(mcv.defaultPlaneCutIndex( ...
        fourDimensionalVariable, mapping, 2, 1) == 75);
    assert(mcv.defaultPlaneCutIndex( ...
        fourDimensionalVariable, mapping, 1, 1) == 75);
    assert(mcv.defaultPlaneCutIndex( ...
        fourDimensionalVariable, mapping, 3, 1) == 1);
    assert(mcv.defaultPlaneCutIndex( ...
        fourDimensionalVariable, mapping, 2, 27) == 27);
    fixedDimensions = setdiff(1:4, dimensions, 'stable');
    temporalVariable = struct( ...
        'Dimensions', struct('Name', {'x', 'y', 'z', 'time'}));
    temporalDimension = mcv.findTemporalDimension([], temporalVariable);
    availableScanDimensions = setdiff(fixedDimensions, cutDimension, 'stable');
    scanDimensions = intersect( ...
        temporalDimension, availableScanDimensions, 'stable');
    assert(isequal(fixedDimensions, [2, 4]));
    assert(isequal(scanDimensions, 4));
    spatialVariable = struct( ...
        'Dimensions', struct('Name', {'x', 'y', 'z', 'member'}));
    assert(mcv.findTemporalDimension([], spatialVariable) == 0);
    [dimensions, cutDimension] = mcv.planeDimensions(mapping, 4);
    assert(isequal(dimensions, [2, 3]) && cutDimension == 1);

    [x, y] = mcv.choosePlotDimensions([1, 4, 5]);
    assert(x == 2);
    assert(y == 3);

    [x, y] = mcv.choosePlotDimensions([1, 7, 1]);
    assert(x == 2);
    assert(y == 0);

    [x, y] = mcv.choosePlotDimensions([1, 1]);
    assert(x == 0);
    assert(y == 0);

    reference = comparisonVariable( ...
        {'x', 'y', 'time'}, [2, 3, 5], 3);
    target = comparisonVariable( ...
        {'y', 'x', 'record'}, [3, 2, 5], 3);
    [comparisonX, comparisonY, comparisonIndices] = ...
        mcv.matchSliceDimensions(reference, target, 1, 2, [1, 1, 4]);
    assert(comparisonX == 2 && comparisonY == 1);
    assert(isequal(comparisonIndices, [1, 1, 4]));

    axisInfo = syntheticAxis('time', 'Time', 'hours', 'time', 'T', 0:4);
    [titleText, valueText, tooltipText] = ...
        mcv.sliceControllerText('Time', axisInfo, 3, 5);
    assert(strcmp(titleText, 'Time - time: 3/5'));
    assert(~isempty(strfind(valueText, 'Value: 2 hours'))); %#ok<STREMP>
    assert(~isempty(strfind(tooltipText, '3/5'))); %#ok<STREMP>
end

function testSlicePreparation()
    raw = reshape(1:8, [2, 1, 4]);
    data = mcv.prepareSlice(raw, [2, 1, 4], 3, 1);
    assert(isequal(size(data), [4, 2]));
    assert(isequal(data, [1, 2; 3, 4; 5, 6; 7, 8]));

    vector = mcv.prepareSlice((1:5)', 5, 1, 0);
    assert(isequal(vector, (1:5)'));
end

function testNetcdfRead()
    filename = [tempname(), '.nc'];
    cleanup = onCleanup(@() deleteIfPresent(filename)); %#ok<NASGU>

    nccreate(filename, 'longitude', 'Dimensions', {'longitude', 4});
    ncwrite(filename, 'longitude', [10; 20; 30; 40]);
    ncwriteatt(filename, 'longitude', 'units', 'degrees_east');
    ncwriteatt(filename, 'longitude', 'long_name', 'Longitude');
    ncwriteatt(filename, 'longitude', 'axis', 'X');

    nccreate(filename, 'latitude', 'Dimensions', {'latitude', 3});
    ncwrite(filename, 'latitude', [-1; 0; 1]);
    ncwriteatt(filename, 'latitude', 'units', 'degrees_north');
    ncwriteatt(filename, 'latitude', 'axis', 'Y');

    nccreate(filename, 'time', 'Dimensions', {'time', 2});
    ncwrite(filename, 'time', [0; 1]);
    ncwriteatt(filename, 'time', 'units', 'days since 2000-01-01 00:00:00');
    ncwriteatt(filename, 'time', 'standard_name', 'time');
    ncwriteatt(filename, 'time', 'axis', 'T');

    nccreate(filename, 'model_time', 'Dimensions', {'model_time', 3});
    ncwrite(filename, 'model_time', [0; 1; 31]);
    ncwriteatt(filename, 'model_time', 'units', 'days since 2000-01-30');
    ncwriteatt(filename, 'model_time', 'calendar', '360_day');
    ncwriteatt(filename, 'model_time', 'axis', 'T');

    nccreate(filename, 'depth', 'Dimensions', {'depth', 2});
    ncwrite(filename, 'depth', [0; 100]);
    ncwriteatt(filename, 'depth', 'units', 'm');
    ncwriteatt(filename, 'depth', 'positive', 'down');
    ncwriteatt(filename, 'depth', 'axis', 'Z');

    nccreate(filename, 'temperature', ...
        'Dimensions', {'longitude', 4, 'latitude', 3, 'time', 2});
    expected = reshape(1:24, [4, 3, 2]);
    ncwrite(filename, 'temperature', expected);
    ncwriteatt(filename, 'temperature', 'long_name', 'Air temperature');
    ncwriteatt(filename, 'temperature', 'units', 'K');
    ncwriteatt(filename, 'temperature', 'missing_value', 24);

    nccreate(filename, 'volume', ...
        'Dimensions', {'longitude', 4, 'latitude', 3, 'depth', 2});
    volumeExpected = reshape(1:24, [4, 3, 2]);
    ncwrite(filename, 'volume', volumeExpected);

    nccreate(filename, 'volume4d', ...
        'Dimensions', {'longitude', 4, 'latitude', 3, 'depth', 2, 'time', 2});
    volume4dExpected = reshape(1:48, [4, 3, 2, 2]);
    ncwrite(filename, 'volume4d', volume4dExpected);

    info = mcv.readDatasetInfo(filename);
    names = {info.Variables.Name};
    variableInfo = info.Variables(strcmp(names, 'temperature'));
    [data, xCoordinate, yCoordinate, selection, axesInfo] = mcv.readVariableSlice( ...
        filename, info, variableInfo, 1, 2, [1, 1, 2]);

    expectedSlice = expected(:, :, 2);
    expectedSlice(end) = NaN;
    assert(isequaln(data, expectedSlice));
    assert(isequal(xCoordinate, [10, 20, 30, 40]));
    assert(isequal(yCoordinate, [-1, 0, 1]));
    assert(isequal(selection.start, [1, 1, 2]));
    assert(isequal(selection.count, [4, 3, 1]));
    assert(strcmp(mcv.getAttribute(variableInfo, 'units', ''), 'K'));
    assert(strcmp(axesInfo.x.units, 'degrees_east'));
    assert(strcmp(mcv.axisLabel(axesInfo.y), 'latitude [degrees_north]'));
    assert(strcmp(mcv.formatAttributeValue([1, 2, 3]), '[1 2 3]'));
    assert(~isempty(strfind( ...
        mcv.formatAttributeValue(1:21), '21 values'))); %#ok<STREMP>

    temperatureMapping = mcv.findSpatialDimensions(info, variableInfo);
    assert(temperatureMapping.x == 1);
    assert(temperatureMapping.y == 2);
    assert(temperatureMapping.z == 0);

    timeInfo = info.Variables(strcmp(names, 'time'));
    decodedTime = mcv.readAxis(filename, info, timeInfo.Dimensions(1), 2);
    assert(decodedTime.isTime);
    assert(abs(diff(decodedTime.plotValues) - 1) < 1e-10);

    modelTimeInfo = info.Variables(strcmp(names, 'model_time'));
    modelTime = mcv.readAxis( ...
        filename, info, modelTimeInfo.Dimensions(1), 3, modelTimeInfo);
    assert(modelTime.isTime && modelTime.isNonGregorianTime);
    assert(strcmp(modelTime.timeLabels{2}, '2000-02-01 00:00:00'));
    assert(strcmp(modelTime.timeLabels{3}, '2000-03-01 00:00:00'));
    assert(strcmp(mcv.formatAxisValue(modelTime, 3), ...
        '2000-03-01 00:00:00'));

    volumeInfo = info.Variables(strcmp(names, 'volume'));
    mapping = mcv.findSpatialDimensions(info, volumeInfo);
    assert(mapping.x == 1);
    assert(mapping.y == 2);
    assert(mapping.z == 3);

    [xzSlice, xzX, xzZ, xzSelection] = mcv.readVariableSlice( ...
        filename, info, volumeInfo, mapping.x, mapping.z, [1, 2, 1]);
    assert(isequal(xzSlice, reshape(volumeExpected(:, 2, :), [4, 2])));
    assert(isequal(xzX, [10, 20, 30, 40]));
    assert(isequal(xzZ, [0, 100]));
    assert(isequal(xzSelection.count, [4, 1, 2]));

    volume4dInfo = info.Variables(strcmp(names, 'volume4d'));
    volume4dMapping = mcv.findSpatialDimensions(info, volume4dInfo);
    [xzAtY2T2, ~, ~, selection4d] = mcv.readVariableSlice( ...
        filename, info, volume4dInfo, volume4dMapping.x, volume4dMapping.z, ...
        [1, 2, 1, 2]);
    assert(isequal(xzAtY2T2, ...
        reshape(volume4dExpected(:, 2, :, 2), [4, 2])));
    assert(isequal(selection4d.start, [1, 2, 1, 2]));
    assert(isequal(selection4d.count, [4, 1, 2, 1]));

    [snapshots, snapshotSelection] = mcv.readVariableSnapshots( ...
        filename, volume4dInfo, 4, [2, 1]);
    assert(isequal(snapshots, volume4dExpected(:, :, :, [2, 1])));
    assert(snapshotSelection.snapshotDimension == 4);
    assert(isequal(snapshotSelection.snapshotIndices, [2, 1]));
    assert(isequal(snapshotSelection.exportedSize, [4, 3, 2, 2]));

    [comparisonX, comparisonY, comparisonIndices] = mcv.matchSliceDimensions( ...
        volumeInfo, variableInfo, 1, 2, [1, 2, 1]);
    assert(comparisonX == 1);
    assert(comparisonY == 2);
    assert(isequal(comparisonIndices, [1, 2, 1]));
end

function deleteIfPresent(filename)
    if exist(filename, 'file') == 2
        delete(filename);
    end
end

function createEmptyFile(filename)
    fileId = fopen(filename, 'w');
    assert(fileId >= 0);
    fclose(fileId);
end

function variableInfo = treeVariable(name, dimensionCount)
    if dimensionCount == 0
        dimensions = struct([]);
        sizes = [];
    else
        dimensions = repmat(struct('Name', '', 'Length', 2), ...
            1, dimensionCount);
        sizes = 2 * ones(1, dimensionCount);
        for dimensionIndex = 1:dimensionCount
            dimensions(dimensionIndex).Name = sprintf('d%d', dimensionIndex);
        end
    end
    variableInfo = struct('Name', name, 'Size', sizes, ...
        'Dimensions', dimensions, 'Attributes', struct([]), ...
        'Path', ['/', name], 'GroupPath', '');
end

function removeFolderIfPresent(folder)
    if exist(folder, 'dir') == 7
        rmdir(folder, 's');
    end
end

function paths = variablePaths(variables)
    paths = cell(1, numel(variables));
    for index = 1:numel(variables)
        paths{index} = mcv.variablePath(variables(index));
    end
end

function createGroupedDataset(filename)
    if mcv.isOctave()
        ncid = netcdf_create(filename, 'NETCDF4');
        groupId = netcdf_defGrp(ncid, 'ocean');
        dimensionId = netcdf_defDim(groupId, 'x', 3);
        coordinateId = netcdf_defVar(groupId, 'x', 'NC_DOUBLE', dimensionId);
        temperatureId = netcdf_defVar( ...
            groupId, 'temperature', 'NC_DOUBLE', dimensionId);
        auxiliaryDimensionId = netcdf_defDim(groupId, 'i', 3);
        longitudeId = netcdf_defVar( ...
            groupId, 'longitude', 'NC_DOUBLE', auxiliaryDimensionId);
        sampleId = netcdf_defVar( ...
            groupId, 'sample', 'NC_DOUBLE', auxiliaryDimensionId);
        nestedGroupId = netcdf_defGrp(groupId, 'nested');
        nestedDimensionId = netcdf_defDim(nestedGroupId, 'z', 2);
        saltId = netcdf_defVar( ...
            nestedGroupId, 'salt', 'NC_DOUBLE', nestedDimensionId);
        netcdf_putAtt(groupId, coordinateId, 'units', 'km');
        netcdf_putAtt(groupId, coordinateId, 'axis', 'X');
        netcdf_putAtt(groupId, longitudeId, 'units', 'degrees_east');
        netcdf_putAtt(groupId, longitudeId, 'standard_name', 'longitude');
        netcdf_putAtt(groupId, sampleId, 'coordinates', 'longitude');
        netcdf_endDef(ncid);
        netcdf_putVar(groupId, coordinateId, [10, 20, 30]);
        netcdf_putVar(groupId, temperatureId, [4, 5, 6]);
        netcdf_putVar(groupId, longitudeId, [42, 43, 44]);
        netcdf_putVar(groupId, sampleId, [7, 8, 9]);
        netcdf_putVar(nestedGroupId, saltId, [30, 31]);
        netcdf_close(ncid);
    else
        nccreate(filename, '/ocean/x', 'Dimensions', {'x', 3});
        ncwrite(filename, '/ocean/x', [10; 20; 30]);
        ncwriteatt(filename, '/ocean/x', 'units', 'km');
        ncwriteatt(filename, '/ocean/x', 'axis', 'X');
        nccreate(filename, '/ocean/temperature', 'Dimensions', {'x', 3});
        ncwrite(filename, '/ocean/temperature', [4; 5; 6]);
        nccreate(filename, '/ocean/longitude', 'Dimensions', {'i', 3});
        ncwrite(filename, '/ocean/longitude', [42; 43; 44]);
        ncwriteatt(filename, '/ocean/longitude', 'units', 'degrees_east');
        ncwriteatt(filename, '/ocean/longitude', 'standard_name', 'longitude');
        nccreate(filename, '/ocean/sample', 'Dimensions', {'i', 3});
        ncwrite(filename, '/ocean/sample', [7; 8; 9]);
        ncwriteatt(filename, '/ocean/sample', 'coordinates', 'longitude');
        nccreate(filename, '/ocean/nested/salt', 'Dimensions', {'z', 2});
        ncwrite(filename, '/ocean/nested/salt', [30; 31]);
    end
end

function createHovmollerDataset(filename)
    nccreate(filename, 'longitude', 'Dimensions', {'longitude', 4});
    ncwrite(filename, 'longitude', [10; 11; 12; 13]);
    ncwriteatt(filename, 'longitude', 'axis', 'X');
    ncwriteatt(filename, 'longitude', 'standard_name', 'longitude');
    ncwriteatt(filename, 'longitude', 'units', 'degrees_east');
    nccreate(filename, 'latitude', 'Dimensions', {'latitude', 3});
    ncwrite(filename, 'latitude', [44; 45; 46]);
    ncwriteatt(filename, 'latitude', 'axis', 'Y');
    ncwriteatt(filename, 'latitude', 'standard_name', 'latitude');
    ncwriteatt(filename, 'latitude', 'units', 'degrees_north');
    nccreate(filename, 'time', 'Dimensions', {'time', 3});
    ncwrite(filename, 'time', [0; 1; 2]);
    ncwriteatt(filename, 'time', 'axis', 'T');
    ncwriteatt(filename, 'time', 'standard_name', 'time');
    ncwriteatt(filename, 'time', 'units', 'hours since 2020-01-01');
    nccreate(filename, 'temperature', 'Dimensions', ...
        {'longitude', 4, 'latitude', 3, 'time', 3});
    base = reshape(1:12, [4, 3]);
    values = zeros(4, 3, 3);
    for timeIndex = 1:3
        values(:, :, timeIndex) = base + 100 .* (timeIndex - 1);
    end
    ncwrite(filename, 'temperature', values);
    ncwriteatt(filename, 'temperature', 'units', 'K');
end

function createTimeDataset(filename, timeValues, temperatureValues)
    nccreate(filename, 'x', 'Dimensions', {'x', 2});
    ncwrite(filename, 'x', [10; 20]);
    ncwriteatt(filename, 'x', 'axis', 'X');
    nccreate(filename, 'time', 'Dimensions', {'time', 2});
    ncwrite(filename, 'time', timeValues(:));
    ncwriteatt(filename, 'time', 'axis', 'T');
    ncwriteatt(filename, 'time', 'standard_name', 'time');
    ncwriteatt(filename, 'time', 'units', 'days since 2000-01-01');
    nccreate(filename, 'temperature', 'Dimensions', {'x', 2, 'time', 2});
    ncwrite(filename, 'temperature', temperatureValues);
    ncwriteatt(filename, 'temperature', 'units', 'K');
end

function create2DFieldDataset(filename, temperatureValues)
    nccreate(filename, 'x', 'Dimensions', {'x', 2});
    ncwrite(filename, 'x', [10; 20]);
    ncwriteatt(filename, 'x', 'axis', 'X');
    nccreate(filename, 'y', 'Dimensions', {'y', 3});
    ncwrite(filename, 'y', [40; 50; 60]);
    ncwriteatt(filename, 'y', 'axis', 'Y');
    nccreate(filename, 'temperature', ...
        'Dimensions', {'x', 2, 'y', 3});
    ncwrite(filename, 'temperature', temperatureValues);
    ncwriteatt(filename, 'temperature', 'units', 'K');
    nccreate(filename, 'humidity', ...
        'Dimensions', {'x', 2, 'y', 3});
    ncwrite(filename, 'humidity', temperatureValues + 100);
    ncwriteatt(filename, 'humidity', 'units', 'kg kg-1');
end

function variableInfo = comparisonVariable(names, sizes, concatDimension)
    dimensions = repmat( ...
        struct('Name', '', 'Length', 0, 'Unlimited', false), ...
        1, numel(names));
    for dimensionIndex = 1:numel(names)
        dimensions(dimensionIndex).Name = names{dimensionIndex};
        dimensions(dimensionIndex).Length = sizes(dimensionIndex);
    end
    variableInfo = struct( ...
        'Dimensions', dimensions, ...
        'Size', sizes, ...
        'ConcatDimension', concatDimension);
end

function createTemporalComparisonDataset(filename)
    nccreate(filename, 'x', 'Dimensions', {'x', 2});
    ncwrite(filename, 'x', [1; 2]);
    ncwriteatt(filename, 'x', 'axis', 'X');
    nccreate(filename, 'y', 'Dimensions', {'y', 2});
    ncwrite(filename, 'y', [1; 2]);
    ncwriteatt(filename, 'y', 'axis', 'Y');

    nccreate(filename, 'time_primary', 'Dimensions', {'time_primary', 3});
    ncwrite(filename, 'time_primary', [0; 1; 2]);
    ncwriteatt(filename, 'time_primary', 'axis', 'T');
    ncwriteatt(filename, 'time_primary', 'units', 'days since 2000-01-01');
    nccreate(filename, 'time_secondary', 'Dimensions', {'time_secondary', 3});
    ncwrite(filename, 'time_secondary', [2; 0; 1]);
    ncwriteatt(filename, 'time_secondary', 'axis', 'T');
    ncwriteatt(filename, 'time_secondary', 'units', 'days since 2000-01-01');

    nccreate(filename, 'primary', ...
        'Dimensions', {'x', 2, 'y', 2, 'time_primary', 3});
    ncwrite(filename, 'primary', reshape(1:12, [2, 2, 3]));
    nccreate(filename, 'secondary', ...
        'Dimensions', {'x', 2, 'y', 2, 'time_secondary', 3});
    ncwrite(filename, 'secondary', reshape(101:112, [2, 2, 3]));
end
