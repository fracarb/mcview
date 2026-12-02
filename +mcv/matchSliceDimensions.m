function [xDimension, yDimension, indices] = matchSliceDimensions( ...
        referenceVariable, targetVariable, referenceX, referenceY, ...
        referenceIndices, datasetInfo)
%MATCHSLICEDIMENSIONS Allinea una variabile alle dimensioni della vista.

    if nargin < 6
        datasetInfo = [];
    end

    referenceNames = dimensionNames(referenceVariable);
    targetNames = dimensionNames(targetVariable);
    indices = ones(1, numel(targetNames));

    for targetIndex = 1:numel(targetNames)
        referenceIndex = find(strcmp(referenceNames, targetNames{targetIndex}), 1);
        if isempty(referenceIndex)
            referenceIndex = equivalentDimension( ...
                referenceVariable, targetNames{targetIndex});
        end
        if ~isempty(referenceIndex) && referenceIndex <= numel(referenceIndices)
            indices(targetIndex) = min( ...
                referenceIndices(referenceIndex), targetVariable.Size(targetIndex));
        end
    end

    % Le dimensioni temporali concatenate possono avere nomi diversi
    % (time, record, t oppure file_index). In quel caso il semplice match
    % per nome lascerebbe la variabile secondaria sul primo snapshot.
    referenceSequence = mcv.findTemporalDimension(datasetInfo, referenceVariable);
    targetSequence = mcv.findTemporalDimension(datasetInfo, targetVariable);
    if referenceSequence > 0 && targetSequence > 0 && ...
            referenceSequence <= numel(referenceIndices)
        indices(targetSequence) = min( ...
            referenceIndices(referenceSequence), ...
            targetVariable.Size(targetSequence));
    end

    xDimension = matchingDimension( ...
        referenceVariable, targetVariable, referenceX);
    yDimension = matchingDimension( ...
        referenceVariable, targetVariable, referenceY);
    if referenceX > 0 && xDimension == 0
        error('mcview:IncompatibleComparison', ...
            'The comparison variable does not have dimension %s.', ...
            referenceNames{referenceX});
    end
    if referenceY > 0 && yDimension == 0
        error('mcview:IncompatibleComparison', ...
            'The comparison variable does not have dimension %s.', ...
            referenceNames{referenceY});
    end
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

function index = matchingDimension( ...
        referenceVariable, targetVariable, referenceIndex)
    if referenceIndex == 0
        index = 0;
        return;
    end
    referenceName = referenceVariable.Dimensions(referenceIndex).Name;
    referenceLength = double(referenceVariable.Size(referenceIndex));
    [referenceName, referenceLength] = ...
        massDimension(referenceName, referenceLength);
    index = 0;
    for candidate = 1:numel(targetVariable.Dimensions)
        targetName = targetVariable.Dimensions(candidate).Name;
        targetLength = double(targetVariable.Size(candidate));
        [targetName, targetLength] = massDimension(targetName, targetLength);
        if strcmp(targetName, referenceName) && targetLength == referenceLength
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
