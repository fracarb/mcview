function [labels, variableIndices, groupPaths, expandedGroups] = ...
        variableTreeRows(datasetInfo, expandedGroups)
%VARIABLETREEROWS Costruisce il browser per dimensione e gruppi NetCDF.
%   Le categorie dimensionali e i gruppi sono righe espandibili con indice
%   variabile zero. Le variabili sono ordinate alfabeticamente all'interno
%   del proprio gruppo. Al primo caricamento tutte le categorie sono chiuse.

    variables = datasetInfo.Variables;
    if nargin < 2
        expandedGroups = {};
    else
        expandedGroups = asCellText(expandedGroups);
    end

    labels = {'(no variables)'};
    variableIndices = 0;
    groupPaths = {''};
    activeVariableIndices = [];
    activeGroupPaths = {};
    activeCategoryId = '';

    categoryKeys = [0, 1, 2, 3, 4, 5];
    dimensions = arrayfun(@variableDimensionCategory, variables);
    for categoryIndex = 1:numel(categoryKeys)
        categoryKey = categoryKeys(categoryIndex);
        categoryVariables = find(dimensions == categoryKey);
        if isempty(categoryVariables)
            continue;
        end

        categoryId = sprintf('@dimension:%d', categoryKey);
        isExpanded = any(strcmp(expandedGroups, categoryId));
        labels{end + 1} = sprintf('%s %s (%d)', ...
            expansionMarker(isExpanded), categoryLabel(categoryKey), ...
            numel(categoryVariables)); %#ok<AGROW>
        variableIndices(end + 1) = 0; %#ok<AGROW>
        groupPaths{end + 1} = categoryId; %#ok<AGROW>

        if isExpanded
            activeVariableIndices = categoryVariables;
            activeGroupPaths = collectGroupPaths(variables(categoryVariables));
            activeCategoryId = categoryId;
            visitGroup('', 1);
        end
    end

    function visitGroup(parentGroupPath, depth)
        localVariables = [];
        for activeIndex = 1:numel(activeVariableIndices)
            variableIndex = activeVariableIndices(activeIndex);
            if strcmp(variableGroupPath(variables(variableIndex)), parentGroupPath)
                localVariables(end + 1) = variableIndex; %#ok<AGROW>
            end
        end
        localVariables = sortVariableIndices(variables, localVariables);
        indentation = repmat('  ', 1, depth);
        for localIndex = 1:numel(localVariables)
            variableIndex = localVariables(localIndex);
            labels{end + 1} = [indentation, variables(variableIndex).Name]; %#ok<AGROW>
            variableIndices(end + 1) = variableIndex; %#ok<AGROW>
            groupPaths{end + 1} = ''; %#ok<AGROW>
        end

        children = directChildren(activeGroupPaths, parentGroupPath);
        children = sortPaths(children);
        for childIndex = 1:numel(children)
            childPath = children{childIndex};
            nodeId = [activeCategoryId, '|group:', childPath];
            isExpanded = any(strcmp(expandedGroups, nodeId));
            labels{end + 1} = [indentation, expansionMarker(isExpanded), ...
                ' ', localName(childPath)]; %#ok<AGROW>
            variableIndices(end + 1) = 0; %#ok<AGROW>
            groupPaths{end + 1} = nodeId; %#ok<AGROW>
            if isExpanded
                visitGroup(childPath, depth + 1);
            end
        end
    end
end

function category = variableDimensionCategory(variableInfo)
    category = numel(variableInfo.Dimensions);
    if category > 4
        category = 5;
    end
end

function label = categoryLabel(category)
    if category == 0
        label = '0D scalars';
    elseif category == 1
        label = '1D variables';
    elseif category == 2
        label = '2D variables';
    elseif category == 3
        label = '3D variables';
    elseif category == 4
        label = '4D variables';
    else
        label = '5D+ variables';
    end
end

function marker = expansionMarker(isExpanded)
    if isExpanded
        marker = '[-]';
    else
        marker = '[+]';
    end
end

function indices = sortVariableIndices(variables, indices)
    if numel(indices) < 2
        return;
    end
    names = cell(1, numel(indices));
    for index = 1:numel(indices)
        names{index} = lower(variables(indices(index)).Name);
    end
    [~, order] = sort(names);
    indices = indices(order);
end

function paths = sortPaths(paths)
    if numel(paths) < 2
        return;
    end
    names = cellfun(@(path) lower(localName(path)), paths, ...
        'UniformOutput', false);
    [~, order] = sort(names);
    paths = paths(order);
end

function paths = collectGroupPaths(variables)
    paths = {};
    for variableIndex = 1:numel(variables)
        groupPath = variableGroupPath(variables(variableIndex));
        ancestors = {};
        while ~isempty(groupPath)
            ancestors = [{groupPath}, ancestors]; %#ok<AGROW>
            groupPath = parentPath(groupPath);
        end
        for ancestorIndex = 1:numel(ancestors)
            if ~any(strcmp(paths, ancestors{ancestorIndex}))
                paths{end + 1} = ancestors{ancestorIndex}; %#ok<AGROW>
            end
        end
    end
end

function children = directChildren(paths, parent)
    children = {};
    for pathIndex = 1:numel(paths)
        if strcmp(parentPath(paths{pathIndex}), parent)
            children{end + 1} = paths{pathIndex}; %#ok<AGROW>
        end
    end
end

function path = variableGroupPath(variableInfo)
    if isfield(variableInfo, 'GroupPath') && ~isempty(variableInfo.GroupPath)
        path = char(variableInfo.GroupPath);
        return;
    end
    path = mcv.variablePath(variableInfo);
    path = parentPath(path);
end

function parent = parentPath(path)
    separators = find(path == '/');
    if isempty(separators) || separators(end) == 1
        parent = '';
    else
        parent = path(1:separators(end) - 1);
    end
end

function name = localName(path)
    separators = find(path == '/');
    if isempty(separators)
        name = path;
    else
        name = path(separators(end) + 1:end);
    end
end

function values = asCellText(values)
    if isempty(values)
        values = {};
    elseif ischar(values)
        values = {values};
    elseif exist('isstring', 'builtin') ~= 0 && isstring(values)
        values = cellstr(values);
    end
end
