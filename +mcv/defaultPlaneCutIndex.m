function index = defaultPlaneCutIndex( ...
        variableInfo, spatialMapping, cutDimension, currentIndex)
%DEFAULTPLANECUTINDEX Choose a useful first cut for a newly selected plane.
%   Horizontal cuts used by XZ/YZ views start at the domain centre instead
%   of the lateral boundary. Vertical XY levels and indices already changed
%   by the user are preserved.

    index = max(1, round(double(currentIndex)));
    if cutDimension <= 0 || cutDimension > numel(variableInfo.Size)
        return;
    end
    maximum = max(1, double(variableInfo.Size(cutDimension)));
    index = min(index, maximum);
    verticalDimension = 0;
    if isstruct(spatialMapping) && isfield(spatialMapping, 'z')
        verticalDimension = spatialMapping.z;
    end
    if cutDimension ~= verticalDimension && index == 1 && maximum > 1
        index = ceil(maximum ./ 2);
    end
end
