function [xCoordinate, yCoordinate, axesInfo, found] = ...
        readWRFMassCoordinates(source, datasetInfo, variableInfo, ...
        xDimension, yDimension, indices, data, ...
        xCoordinate, yCoordinate, axesInfo)
%READWRFMASSCOORDINATES Use XLONG/XLAT after horizontal destaggering.
%   WRF U/V coordinates describe face points. Once a component is averaged
%   onto mass points, the mass-grid XLONG/XLAT values are the authoritative
%   coordinates and avoid both projection drift and invalid auxiliary grids.

    found = false;
    if isempty(source) || isempty(datasetInfo) || xDimension <= 0 || ...
            yDimension <= 0 || isempty(variableInfo.Dimensions)
        return;
    end

    massVariable = variableInfo;
    changed = false;
    dimensions = unique([xDimension, yDimension]);
    for index = 1:numel(dimensions)
        dimension = dimensions(index);
        if dimension > numel(massVariable.Dimensions), continue; end
        name = massVariable.Dimensions(dimension).Name;
        if length(name) <= 5 || ~strcmp(name(end - 4:end), '_stag')
            continue;
        end
        massVariable.Dimensions(dimension).Name = name(1:end - 5);
        if isfield(massVariable.Dimensions, 'Length')
            massVariable.Dimensions(dimension).Length = ...
                max(0, massVariable.Dimensions(dimension).Length - 1);
        end
        if isfield(massVariable, 'Size') && ...
                dimension <= numel(massVariable.Size)
            massVariable.Size(dimension) = ...
                max(0, massVariable.Size(dimension) - 1);
        end
        changed = true;
    end
    if ~changed, return; end

    massVariable.Name = '__mcview_wrf_mass_grid__';
    massVariable.Attributes = struct('Name', {}, 'Value', {});
    [massX, massY, massAxes, found] = mcv.readCurvilinearCoordinates( ...
        source, datasetInfo, massVariable, xDimension, yDimension, indices);
    expectedSize = [size(data, 1), size(data, 2)];
    if ~found || ~isequal(size(massX), expectedSize) || ...
            ~isequal(size(massY), expectedSize)
        found = false;
        return;
    end

    native = struct([]);
    if isstruct(axesInfo) && isfield(axesInfo, 'native')
        native = axesInfo.native;
    end
    xCoordinate = massX;
    yCoordinate = massY;
    axesInfo = massAxes;
    if ~isempty(native)
        axesInfo.native = native;
    end
end
