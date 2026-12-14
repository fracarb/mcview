function layout = viewerLayout()
%VIEWERLAYOUT Grouped normalized layout for the main viewer window.
%   Figure-level positions place the functional panels. Positions for the
%   controls inside each panel are normalized relative to their parent.

    leftX = 0.012;
    leftWidth = 0.278;
    mainX = 0.302;
    mainWidth = 0.686;

    % Figure-level functional groups.
    layout.datasetPanel = [leftX, 0.865, leftWidth, 0.120];
    layout.variablesPanel = [leftX, 0.590, leftWidth, 0.265];
    layout.slicePanel = [leftX, 0.320, leftWidth, 0.260];
    layout.timePanel = [leftX, 0.145, leftWidth, 0.165];
    layout.colorPanel = [leftX, 0.015, leftWidth, 0.120];
    layout.displayPanel = [mainX, 0.870, 0.390, 0.115];
    layout.actionsPanel = [mainX + 0.400, 0.870, ...
        mainWidth - 0.400, 0.115];
    layout.overlayPanel = [mainX, 0.710, mainWidth, 0.150];
    layout.plotPanel = [mainX, 0.155, mainWidth, 0.545];
    layout.detailsPanel = [mainX, 0.015, mainWidth, 0.130];
    % Retained as a hidden callback target; it no longer consumes GUI space.
    layout.statusText = [0.000, 0.000, 0.001, 0.001];

    % Dataset panel.
    layout.openButton = [0.035, 0.520, 0.520, 0.340];
    layout.attributesButton = [0.575, 0.520, 0.390, 0.340];
    layout.fileText = [0.035, 0.100, 0.930, 0.270];

    % Variable catalog panel.
    layout.variablesLabel = [0.035, 0.825, 0.930, 0.105];
    layout.variableList = [0.035, 0.065, 0.930, 0.745];

    % View and spatial-slice panel.
    layout.planeLabel = [0.035, 0.790, 0.175, 0.100];
    layout.planePopup = [0.225, 0.755, 0.740, 0.155];
    layout.xLabel = [0.035, 0.610, 0.080, 0.100];
    layout.xPopup = [0.125, 0.575, 0.365, 0.155];
    layout.yLabel = [0.515, 0.610, 0.080, 0.100];
    layout.yPopup = [0.600, 0.575, 0.365, 0.155];
    layout.fixedLabel = [0.035, 0.430, 0.175, 0.100];
    layout.fixedPopup = [0.225, 0.395, 0.740, 0.155];
    layout.cutValueLabel = [0.035, 0.255, 0.135, 0.100];
    layout.cutModePopup = [0.180, 0.220, 0.305, 0.155];
    layout.fixedEdit = [0.505, 0.220, 0.245, 0.155];
    layout.applyCutButton = [0.770, 0.220, 0.195, 0.155];
    layout.cutPreviousButton = [0.035, 0.045, 0.105, 0.145];
    layout.fixedSlider = [0.160, 0.095, 0.680, 0.075];
    layout.cutNextButton = [0.860, 0.045, 0.105, 0.145];
    layout.fixedValueText = [0.160, 0.005, 0.680, 0.075];

    % Time-navigation panel.
    layout.scanLabel = [0.035, 0.740, 0.175, 0.110];
    layout.scanPopup = [0.225, 0.685, 0.740, 0.200];
    layout.previousButton = [0.035, 0.420, 0.105, 0.180];
    layout.scanSlider = [0.160, 0.475, 0.680, 0.085];
    layout.nextButton = [0.860, 0.420, 0.105, 0.180];
    layout.scanValueText = [0.160, 0.325, 0.680, 0.105];
    layout.firstButton = [0.035, 0.060, 0.220, 0.210];
    layout.playButton = [0.275, 0.060, 0.450, 0.210];
    layout.lastButton = [0.745, 0.060, 0.220, 0.210];

    % Color-scale panel.
    layout.colormapLabel = [0.035, 0.660, 0.220, 0.130];
    layout.colormapPopup = [0.270, 0.610, 0.695, 0.230];
    layout.autoLimits = [0.035, 0.345, 0.930, 0.200];
    layout.minLabel = [0.035, 0.100, 0.095, 0.130];
    layout.minEdit = [0.135, 0.060, 0.325, 0.230];
    layout.maxLabel = [0.515, 0.100, 0.115, 0.130];
    layout.maxEdit = [0.635, 0.060, 0.330, 0.230];

    % Display panel.
    layout.transformLabel = [0.025, 0.610, 0.200, 0.160];
    layout.transformPopup = [0.025, 0.160, 0.270, 0.340];
    layout.interpolationLabel = [0.325, 0.610, 0.220, 0.160];
    layout.interpolationPopup = [0.325, 0.160, 0.220, 0.340];
    layout.invertColors = [0.580, 0.220, 0.180, 0.280];
    layout.flipHorizontal = [0.770, 0.220, 0.100, 0.280];
    layout.flipVertical = [0.880, 0.220, 0.100, 0.280];

    % Actions panel: equal-size controls with balanced margins.
    layout.profileButton = [0.025, 0.180, 0.225, 0.450];
    layout.hovmollerButton = [0.265, 0.180, 0.225, 0.450];
    layout.compareButton = [0.505, 0.180, 0.225, 0.450];
    layout.exportButton = [0.745, 0.180, 0.225, 0.450];

    % Map and overlay panel: one row per overlay type.
    layout.mapLabel = [0.020, 0.725, 0.125, 0.140];
    layout.showCoast = [0.150, 0.690, 0.155, 0.190];
    layout.coastColorLabel = [0.320, 0.725, 0.080, 0.140];
    layout.coastColorPopup = [0.405, 0.680, 0.145, 0.230];
    layout.coastWidthLabel = [0.575, 0.725, 0.060, 0.140];
    layout.coastWidthPopup = [0.640, 0.680, 0.105, 0.230];

    layout.contourLabel = [0.020, 0.425, 0.125, 0.140];
    layout.showContours = [0.150, 0.390, 0.105, 0.190];
    layout.contourLevelLabel = [0.265, 0.425, 0.060, 0.140];
    layout.contourLevelPopup = [0.330, 0.380, 0.075, 0.230];
    layout.contourColorLabel = [0.420, 0.425, 0.055, 0.140];
    layout.contourColorPopup = [0.480, 0.380, 0.110, 0.230];
    layout.contourStyleLabel = [0.605, 0.425, 0.050, 0.140];
    layout.contourStylePopup = [0.660, 0.380, 0.115, 0.230];
    layout.contourWidthLabel = [0.790, 0.425, 0.060, 0.140];
    layout.contourWidthPopup = [0.855, 0.380, 0.125, 0.230];

    layout.vectorLabel = [0.020, 0.120, 0.125, 0.140];
    layout.vectorButton = [0.150, 0.075, 0.135, 0.230];
    layout.showVectors = [0.295, 0.095, 0.135, 0.190];
    layout.vectorColorLabel = [0.440, 0.120, 0.050, 0.140];
    layout.vectorColorPopup = [0.495, 0.075, 0.110, 0.230];
    layout.vectorDensityLabel = [0.620, 0.120, 0.065, 0.140];
    layout.vectorDensityPopup = [0.690, 0.075, 0.095, 0.230];
    layout.vectorScaleLabel = [0.800, 0.120, 0.050, 0.140];
    layout.vectorScalePopup = [0.855, 0.075, 0.125, 0.230];

    % Plot-panel axes: explicit margins leave room for labels and colorbar.
    layout.axes = [0.085, 0.135, 0.760, 0.775];
    layout.colorbar = [0.870, 0.135, 0.035, 0.775];

    % Selection details: compact statistics and two independent single-line
    % cursor controls. Separate controls prevent the Value line from being
    % clipped by MATLAB/Octave text-widget vertical alignment.
    layout.detailsText = [0.015, 0.430, 0.970, 0.500];
    layout.cursorText = [0.015, 0.230, 0.970, 0.160];
    layout.cursorValueText = [0.015, 0.040, 0.970, 0.160];
end
