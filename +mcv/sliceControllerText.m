function [titleText, valueText, tooltipText] = sliceControllerText( ...
        controllerName, axisInfo, index, total)
%SLICECONTROLLERTEXT Formatta in modo uniforme taglio e scansione.

    displayValue = mcv.formatAxisValue(axisInfo, index, [], 10);
    titleText = sprintf('%s - %s: %d/%d', ...
        controllerName, axisInfo.name, index, total);
    if isempty(axisInfo.units)
        valueText = sprintf('Value: %s', displayValue);
    else
        valueText = sprintf('Value: %s %s', displayValue, axisInfo.units);
    end
    tooltipText = sprintf('%s[%d/%d] = %s', ...
        axisInfo.name, index, total, displayValue);
    if ~isempty(axisInfo.units)
        tooltipText = sprintf('%s %s', tooltipText, axisInfo.units);
    end
end
