function units = variableUnits(variableInfo)
%VARIABLEUNITS Return cleaned metadata units with narrow model fallbacks.
%   Some WRF-Chem builds write ACET's units attribute as a single NUL byte,
%   although the WRF Registry defines acetone mixing ratio in ppmv.

    units = mcv.getAttribute(variableInfo, 'units', '');
    if isnumeric(units), units = num2str(units); end
    if iscell(units) && ~isempty(units), units = units{1}; end
    units = char(units);
    if ~isempty(units)
        units(units < 32 | units == 127) = ' ';
        units = strtrim(units);
    end

    if isempty(units) && isfield(variableInfo, 'Name') && ...
            strcmpi(strtrim(char(variableInfo.Name)), 'acet')
        units = 'ppmv';
    end
end
