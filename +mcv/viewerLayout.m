function layout = viewerLayout()
%VIEWERLAYOUT Coordinate normalizzate della finestra principale.
%   Un'unica griglia evita disallineamenti quando vengono aggiunti controlli.

    sidebarX = 0.015;
    sidebarWidth = 0.255;
    mainX = 0.300;
    mainWidth = 0.685;

    layout.openButton = [sidebarX, 0.935, 0.145, 0.045];
    layout.attributesButton = [0.165, 0.935, 0.105, 0.045];
    layout.fileText = [sidebarX, 0.892, sidebarWidth, 0.032];
    layout.variablesLabel = [sidebarX, 0.852, sidebarWidth, 0.028];
    layout.variableList = [sidebarX, 0.635, sidebarWidth, 0.212];

    layout.xLabel = [sidebarX, 0.596, 0.055, 0.028];
    layout.xPopup = [0.075, 0.591, 0.195, 0.038];
    layout.yLabel = [sidebarX, 0.552, 0.055, 0.028];
    layout.yPopup = [0.075, 0.547, 0.195, 0.038];
    layout.planePopup = [sidebarX, 0.504, sidebarWidth, 0.036];

    layout.fixedLabel = [sidebarX, 0.468, sidebarWidth, 0.028];
    layout.fixedPopup = [sidebarX, 0.431, sidebarWidth, 0.033];
    layout.cutValueLabel = [sidebarX, 0.398, 0.045, 0.026];
    layout.cutModePopup = [0.060, 0.394, 0.090, 0.033];
    layout.fixedEdit = [0.155, 0.394, 0.065, 0.033];
    layout.applyCutButton = [0.225, 0.394, 0.045, 0.033];
    layout.cutPreviousButton = [sidebarX, 0.365, 0.035, 0.025];
    layout.fixedSlider = [0.055, 0.367, 0.175, 0.021];
    layout.cutNextButton = [0.235, 0.365, 0.035, 0.025];
    layout.fixedValueText = [sidebarX, 0.345, sidebarWidth, 0.020];

    layout.scanLabel = [sidebarX, 0.313, sidebarWidth, 0.026];
    layout.scanPopup = [sidebarX, 0.278, sidebarWidth, 0.032];
    layout.previousButton = [sidebarX, 0.248, 0.035, 0.025];
    layout.scanSlider = [0.055, 0.250, 0.175, 0.021];
    layout.nextButton = [0.235, 0.248, 0.035, 0.025];
    layout.scanValueText = [sidebarX, 0.225, sidebarWidth, 0.020];

    layout.firstButton = [sidebarX, 0.188, 0.065, 0.033];
    layout.playButton = [0.085, 0.188, 0.100, 0.033];
    layout.lastButton = [0.190, 0.188, 0.080, 0.033];

    layout.colormapLabel = [sidebarX, 0.151, 0.095, 0.026];
    layout.colormapPopup = [0.115, 0.146, 0.155, 0.036];
    layout.autoLimits = [sidebarX, 0.109, sidebarWidth, 0.033];
    layout.minLabel = [sidebarX, 0.073, 0.030, 0.026];
    layout.minEdit = [0.045, 0.068, 0.085, 0.036];
    layout.maxLabel = [0.145, 0.073, 0.035, 0.026];
    layout.maxEdit = [0.180, 0.068, 0.090, 0.036];
    layout.statusText = [sidebarX, 0.005, sidebarWidth, 0.055];

    layout.transformLabel = [mainX, 0.946, 0.070, 0.026];
    layout.transformPopup = [0.370, 0.940, 0.110, 0.038];
    layout.interpolationPopup = [0.485, 0.940, 0.090, 0.038];
    layout.invertColors = [0.580, 0.941, 0.095, 0.035];
    layout.flipHorizontal = [0.680, 0.941, 0.060, 0.035];
    layout.flipVertical = [0.743, 0.941, 0.060, 0.035];
    layout.profileButton = [0.806, 0.940, 0.055, 0.038];
    layout.compareButton = [0.864, 0.940, 0.055, 0.038];
    layout.exportButton = [0.922, 0.940, 0.063, 0.038];

    layout.mapLabel = [mainX, 0.903, 0.050, 0.026];
    layout.showCoast = [0.355, 0.899, 0.105, 0.032];
    layout.coastColorLabel = [0.465, 0.903, 0.075, 0.026];
    layout.coastColorPopup = [0.540, 0.899, 0.095, 0.034];
    layout.vectorButton = [0.660, 0.899, 0.115, 0.034];
    layout.showVectors = [0.790, 0.899, 0.140, 0.032];

    layout.contourLabel = [mainX, 0.858, 0.065, 0.026];
    layout.showContours = [0.365, 0.854, 0.090, 0.032];
    layout.contourLevelLabel = [0.460, 0.858, 0.050, 0.026];
    layout.contourLevelPopup = [0.510, 0.854, 0.065, 0.034];
    layout.contourColorLabel = [0.585, 0.858, 0.045, 0.026];
    layout.contourColorPopup = [0.630, 0.854, 0.085, 0.034];
    layout.contourStyleLabel = [0.725, 0.858, 0.040, 0.026];
    layout.contourStylePopup = [0.765, 0.854, 0.090, 0.034];
    layout.contourWidthLabel = [0.865, 0.858, 0.050, 0.026];
    layout.contourWidthPopup = [0.915, 0.854, 0.070, 0.034];

    layout.axes = [mainX, 0.180, mainWidth, 0.655];
    layout.detailsText = [mainX, 0.015, mainWidth, 0.125];
end
