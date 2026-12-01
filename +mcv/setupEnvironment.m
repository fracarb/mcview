function environment = setupEnvironment()
%SETUPENVIRONMENT Prepara le dipendenze specifiche del runtime.
%   In Octave carica il pacchetto netcdf. In MATLAB non esegue pkg load,
%   perché le funzioni NetCDF fanno parte del prodotto MATLAB.

    environment = struct();
    environment.isOctave = mcv.isOctave();

    if environment.isOctave
        environment.name = 'GNU Octave';
        environment.version = version();
        try
            pkg('load', 'netcdf');
        catch exception
            error('mcview:MissingNetcdfPackage', [ ...
                'Unable to load the Octave netcdf package.\n' ...
                'Install it with: pkg install -forge netcdf\n' ...
                'Then try again with: pkg load netcdf\n\n' ...
                'Details: %s'], exception.message);
        end
    else
        environment.name = 'MATLAB';
        environment.version = version();
    end

    requiredFunctions = {'ncinfo', 'ncread'};
    for index = 1:numel(requiredFunctions)
        functionName = requiredFunctions{index};
        if exist(functionName, 'file') == 0 && exist(functionName, 'builtin') == 0
            error('mcview:MissingNetcdfSupport', ...
                'Required NetCDF function "%s" is not available.', ...
                functionName);
        end
    end
end
