function viewer = mcview(filename)
%MCVIEW Interactively explore NetCDF files in MATLAB and GNU Octave.
%   MCVIEW opens an empty viewer and lets you choose a file.
%   MCVIEW(FILENAME) opens the specified NetCDF file directly.
%   MCVIEW(PATTERN) opens every file matching a wildcard pattern, for
%   example MCVIEW('run_*.nc').
%   MCVIEW({FILE1, FILE2, ...}) concatenates compatible files over time.
%   Command syntax such as MCVIEW file.nc and MCVIEW run_*.nc is also
%   supported.
%
%   H = MCVIEW(...) returns the viewer figure handle.

    if nargin < 1
        filename = '';
    elseif ~isempty(filename)
        filenames = mcv.resolveInputFiles(filename);
        if numel(filenames) == 1
            filename = filenames{1};
        else
            filename = filenames;
        end
    end

    environment = mcv.setupEnvironment();
    figureHandle = mcv.createViewer(environment, filename);

    if nargout > 0
        viewer = figureHandle;
    end
end
