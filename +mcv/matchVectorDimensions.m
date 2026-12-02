function [xDimension, yDimension, indices, stagger] = ...
        matchVectorDimensions(referenceVariable, targetVariable, ...
        referenceX, referenceY, referenceIndices)
%MATCHVECTORDIMENSIONS Align collocated or WRF-staggered vector dimensions.

    referenceNames = dimensionNames(referenceVariable);
    targetNames = dimensionNames(targetVariable);
    targetSizes = double(targetVariable.Size(:))';
    indices = ones(1, numel(targetNames));
    for targetIndex = 1:numel(targetNames)
        referenceIndex = find(strcmp(referenceNames, targetNames{targetIndex}), 1);
        if isempty(referenceIndex)
            referenceIndex = equivalentDimension( ...
                referenceVariable, targetNames{targetIndex});
        end
        if ~isempty(referenceIndex) && referenceIndex <= numel(referenceIndices)
            indices(targetIndex) = min( ...
                referenceIndices(referenceIndex), targetSizes(targetIndex));
        end
    end

    [xDimension, stagger.x] = matchAxis( ...
        referenceVariable, targetVariable, referenceX, targetNames, targetSizes);
    [yDimension, stagger.y] = matchAxis( ...
        referenceVariable, targetVariable, referenceY, targetNames, targetSizes);
end

function [targetDimension, staggered] = matchAxis( ...
        referenceVariable, targetVariable, referenceDimension, ...
        targetNames, targetSizes)
    targetDimension = 0;
    staggered = false;
    if referenceDimension == 0
        return;
    end
    referenceName = referenceVariable.Dimensions(referenceDimension).Name;
    referenceLength = double(referenceVariable.Size(referenceDimension));
    [massName, massLength] = massDimension(referenceName, referenceLength);
    targetDimension = find(strcmp(targetNames, massName), 1);
    if ~isempty(targetDimension)
        if targetSizes(targetDimension) ~= massLength
            error('mcview:IncompatibleVectorGrid', ...
                'Dimension %s has an incompatible length.', massName);
        end
        return;
    end

    staggeredName = [massName, '_stag'];
    targetDimension = find(strcmp(targetNames, staggeredName), 1);
    if isempty(targetDimension) && strcmp(massName, 'west_east')
        targetDimension = find(strcmp(targetNames, 'west_east_stag'), 1);
    elseif isempty(targetDimension) && strcmp(massName, 'south_north')
        targetDimension = find(strcmp(targetNames, 'south_north_stag'), 1);
    end
    if isempty(targetDimension)
        error('mcview:IncompatibleVectorGrid', ...
            'The vector variable does not have dimension %s.', massName);
    end
    if targetSizes(targetDimension) ~= massLength + 1
        error('mcview:IncompatibleVectorGrid', ...
            'Staggered dimension %s must be one element longer than %s.', ...
            targetNames{targetDimension}, massName);
    end
    staggered = true;
end

function index = equivalentDimension(referenceVariable, targetName)
    index = [];
    [targetMassName, ~] = massDimension(targetName, 1);
    for candidate = 1:numel(referenceVariable.Dimensions)
        [referenceMassName, ~] = massDimension( ...
            referenceVariable.Dimensions(candidate).Name, 1);
        if strcmp(referenceMassName, targetMassName)
            index = candidate;
            return;
        end
    end
end

function [name, lengthValue] = massDimension(name, lengthValue)
    if length(name) > 5 && strcmp(name(end - 4:end), '_stag')
        name = name(1:end - 5);
        lengthValue = max(0, lengthValue - 1);
    end
end

function names = dimensionNames(variableInfo)
    if isempty(variableInfo.Dimensions)
        names = {};
    else
        names = {variableInfo.Dimensions.Name};
    end
end
