function targetIndices = matchTemporalSelection( ...
        source, datasetInfo, referenceInfo, targetInfo, ...
        referenceIndices, targetIndices)
%MATCHTEMPORALSELECTION Inherit the reference snapshot by time coordinate.

    referenceTime = mcv.findTemporalDimension(datasetInfo, referenceInfo);
    targetTime = mcv.findTemporalDimension(datasetInfo, targetInfo);
    if referenceTime == 0 || targetTime == 0 || ...
            referenceTime > numel(referenceIndices)
        return;
    end

    referenceIndex = referenceIndices(referenceTime);
    targetIndex = min(referenceIndex, targetInfo.Size(targetTime));
    try
        referenceAxis = mcv.readAxis(source, datasetInfo, ...
            referenceInfo.Dimensions(referenceTime), ...
            referenceInfo.Size(referenceTime), referenceInfo);
        targetAxis = mcv.readAxis(source, datasetInfo, ...
            targetInfo.Dimensions(targetTime), ...
            targetInfo.Size(targetTime), targetInfo);
        if referenceAxis.isTime && targetAxis.isTime && ...
                referenceIndex <= numel(referenceAxis.plotValues)
            requestedTime = double(referenceAxis.plotValues(referenceIndex));
            candidates = double(targetAxis.plotValues(:));
            finiteCandidates = find(isfinite(candidates));
            if isfinite(requestedTime) && ~isempty(finiteCandidates)
                [~, nearest] = min(abs( ...
                    candidates(finiteCandidates) - requestedTime));
                targetIndex = finiteCandidates(nearest);
            end
        end
    catch
        % Fall back to the same positional snapshot when coordinates fail.
    end
    targetIndices(targetTime) = targetIndex;
end
