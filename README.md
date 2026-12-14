# MCVIEW

MCVIEW is a free and open-source NetCDF viewer written in code compatible with
both MATLAB and GNU Octave. It aims to combine the immediacy of `ncview` with a
progressively richer visualization model inspired by the flexibility of
psyplot, without requiring Python at runtime.

This project is an independent reimplementation. It does not contain code
copied from ncview or psyplot.

## Features

MCVIEW currently provides:

- support for `.nc`, `.nc4`, and `.cdf` files;
- multi-file collections, automatic time-coordinate sorting, concatenation
  along an existing time dimension, and stacking of repeated 2D fields along
  a virtual `file_index` dimension;
- recursive reading of variables stored in NetCDF4 groups;
- alphabetically sorted variables in collapsible 1D, 2D, 3D, and 4D
  categories, while preserving expandable NetCDF4 groups and full paths such
  as `/ocean/temp`;
- empty plot axes until a variable is explicitly selected;
- scalar, 1D series, and 2D field visualization;
- free selection of the X and Y dimensions;
- spatial slicing along the axis orthogonal to the displayed plane;
- quick XY, XZ, and YZ plane selection based on CF names and attributes;
- centred initial horizontal cuts for XZ/YZ views, avoiding empty lateral
  boundary slices while preserving manually selected indices;
- automatic selection of the axis orthogonal to the displayed plane, with cut
  positions specified either by index or physical coordinate;
- independent spatial-cut and temporal dimensions, for example an XZ slice at
  Y=32 animated over time;
- dedicated controls for moving the spatial cut forward or backward without
  changing the selected time frame;
- matching spatial-cut and temporal-scan controllers, both showing the current
  index, total positions, coordinate value, navigation arrows, and slider;
- forward, backward, and animated navigation along the detected temporal dimension;
- smooth temporal playback that updates the existing plot without clearing the axes
  between frames;
- an English-language interface, including controls, dialogs, tooltips, status
  messages, and command-line errors;
- a grouped main window that separates dataset loading, variables, spatial
  slicing, time navigation, color scaling, display actions, map overlays, and
  selection details;
- animation speed, direction, loop control, and support for growing files;
- a 24-slice cache for smooth animation, with configurable 64, 256, or 512 MB
  memory limits;
- automatic downsampling of very large slices while retaining their original
  index mapping;
- dimensional coordinate variables and auxiliary coordinates declared through
  the CF `coordinates` attribute;
- long names and units on plot axes, variables, and colorbars;
- readable CF time axes such as `days since 2000-01-01`;
- correct non-Gregorian CF calendars: `360_day`, `noleap`/`365_day`, and
  `all_leap`/`366_day`, without converting them to inaccurate Gregorian dates;
- global, variable, and coordinate attribute inspection;
- support for packing, `_FillValue`, `missing_value`, and
  `valid_min`/`valid_max`/`valid_range`;
- selectable colormaps and automatic or manual color limits;
- fast and complete global ranges, 2nd-98th percentiles, and ranges symmetric
  around zero;
- histograms, Log10 color scaling, and a diverging colormap;
- color and independent X/Y-axis inversion, low/high-value emphasis, and
  true bilinear resampling on both MATLAB and Octave;
- image, filled-contour, contour-only, and image-plus-contour rendering with
  configurable contour levels, labels, line color, style, and width;
- collocated or WRF-staggered U/V vector overlays synchronized with the current
  slice and time, with configurable arrow color, density, and scale;
- point values obtained by clicking a map cell;
- up to five overlaid 1D profiles, logarithmic axes, and CSV export;
- space-time Hovmöller diagrams sampled along horizontal, vertical, automatic
  corner-to-corner diagonal, or freely drawn multi-segment transects, with CF
  time labels and cumulative distance;
- side-by-side variable comparison, difference, and ratio, synchronized to the
  same temporal snapshot even when sequence dimensions use different names,
  with independent color limits for each side-by-side field;
- longitude/latitude maps, 2D curvilinear grids, and dateline handling;
- WRF curvilinear grids discovered automatically from `XLAT` and
  `XLON`/`XLONG`, even without a CF `coordinates` attribute;
- native WRF wind grids through `XLAT_U`/`XLONG_U` and
  `XLAT_V`/`XLONG_V`, including automatic U/V destaggering for vector
  overlays and for direct U/V plots on mass points; after destaggering,
  `XLAT`/`XLON` or `XLONG` provide the authoritative mass-grid location;
- automatic native map projections from CF `grid_mapping` metadata or WRF
  `MAP_PROJ` attributes, including Lambert conformal, Mercator, polar
  stereographic, and rotated longitude/latitude grids;
- conservative recovery of polar WRF projections when an NCO subset retains
  `XLAT`/`XLONG` but omits the global `MAP_PROJ` attributes;
- rectangular WRF-domain rendering with coastlines transformed by exactly the
  same projection as the model field, without requiring Mapping Toolbox;
- cell-centered curvilinear rendering without the half-grid offset produced by
  using center coordinates directly as flat-surface vertices;
- live pointer readout in Selection details, below the statistics, showing the
  nearest grid-cell coordinates, value, and units on rectilinear or curved maps;
- safe map fallbacks: regular longitude/latitude grids are drawn directly,
  while metric Cartesian grids with no projection metadata retain their native
  axes and disable coastlines instead of guessing a georeference; degenerate
  or out-of-range auxiliary longitude/latitude grids are rejected as well;
- automatic X=longitude and Y=latitude selection from CF metadata, including
  datasets whose dimensions are declared as `lat, lon`;
- automatic/native, longitude/latitude, and manual Mercator views with Natural
  Earth 1:10m coastlines, including small islands;
- optional coastline display with selectable coastline color and line width;
- PNG export, standalone editable MATLAB/Octave figures, and direct export of
  the current slice, selected snapshots, or a complete variable to the base
  workspace;
- display of data type, range, mean, and the current `start`/`count` selection.

## Requirements

### GNU Octave

The `netcdf` package is required:

```octave
pkg install -forge netcdf   % only once, if it is not already installed
pkg load netcdf             % MCVIEW also runs this automatically at startup
```

The project is automatically tested with GNU Octave 11.3.0 and `netcdf`
1.0.21.

### MATLAB

No `pkg load` command is needed. MCVIEW detects MATLAB and directly uses
`ncinfo` and `ncread`. The MATLAB implementation relies on classic graphics
APIs and does not require App Designer or `uifigure`.

## Getting started

Add the project directory to the MATLAB or Octave path, then run:

```matlab
mcview
```

To open a dataset directly:

```matlab
mcview('/path/to/file.nc')
```

To open every file matching a wildcard pattern:

```matlab
mcview('/path/to/experiment/run_*.nc')
```

The compact `ncview`-style syntax is also available from the Command Window:

```matlab
mcview file.nc
mcview run_*.nc
```

MCVIEW expands `*` directly in MATLAB and Octave. Matching files are initially
sorted by name and, when a recognizable time coordinate is present, reordered
in time and concatenated into a single collection. The `?` wildcard matches one
character, for example `mcview('run_??.nc')`. A pattern with no matches produces
an explicit command-line error.

An explicit file collection can also be provided:

```matlab
mcview({'run_001.nc', 'run_002.nc', 'run_003.nc'})
```

### Main window layout

The left column follows the data workflow from top to bottom: **Dataset**,
**Variables**, **View & spatial slice**, **Time navigation**, and **Color
scale**. The main area keeps **Display**, **Actions**, and **Map & overlays**
in distinct aligned panels, followed by a dedicated **Plot** panel and the
extended **Selection details** panel. The plot panel reserves margins for both
axis labels and the colorbar. Coastline, contour, and vector settings each
occupy one consistent row inside the overlay group.

### Hovmöller diagrams

For a field with two displayed spatial axes and a separate time dimension,
press **Hovmoller...** in the **Actions** panel and choose a horizontal line,
a vertical line, either corner-to-corner diagonal, or a freely drawn transect.
The two diagonals are created immediately across the complete map. For a
horizontal or vertical line, one click fixes its Y or X position and the line
spans the current map. For a free transect, left-click two or more vertices,
then press Enter or right-click to finish. Escape cancels the selection. MCVIEW
samples the nearest displayed grid cells for every temporal snapshot and opens a
distance-versus-time diagram.
Geographic transects use great-circle distance in kilometres. Projected or
Cartesian grids use their common axis units when available. The same CF/WRF
coordinate preparation, projection, destaggering, longitude wrapping, and
large-slice downsampling used by the map are also applied to the transect.

### Contours and vector overlays

The **Plot > Rendering** menu switches between the native image, filled
contours, contour lines, and an image with contour lines. Contour count and
labels are configured from the same menu.

Use **Plot > Configure vector overlay...** to choose the U and V variables.
The selector requires exactly two variables and automatically assigns the most
likely U and V roles. The components follow the displayed spatial slice and
temporal snapshot. The **Map & overlays** panel provides direct arrow color,
density, and scale selectors, while the Plot menu mirrors density and scale.
WRF components on
`west_east_stag` and `south_north_stag` dimensions are automatically averaged
onto mass points. Their final locations come directly from the mass-grid
`XLAT`/`XLON` or `XLONG` arrays, so direct U/V plots, comparisons, vector
arrows, and coastlines share exactly the same coordinates. Dedicated
`XLAT_U`/`XLONG_U` and `XLAT_V`/`XLONG_V` arrays are still recognized for the
native staggered read, but invalid or degenerate coordinate grids are ignored.

The **Map & overlays** group provides direct coastline color/width,
contour-line, and vector controls. Vector arrows use the displayed mass-grid coordinates after
destaggering, including the native WRF projection. Longitude averaging is
circular, so staggered U grids that cross the dateline remain continuous.
Comparison candidates treat WRF mass and staggered dimensions as the same
physical grid and destagger U/V before comparing them.

The **Export... > Editable MATLAB/Octave figure** command copies the complete
plot, including contours, vectors, coastlines, labels, color limits, and
colormap, into a standalone figure. The copied graphics can be edited with the
normal MATLAB or Octave figure tools and saved in any supported format.

Runtime detection is centralized in `mcv.isOctave`, while conditional
dependency loading is handled by `mcv.setupEnvironment`.

## Testing

Run the portable core test suite from MATLAB or Octave in the project folder:

```matlab
addpath('tests')
run_tests
```

The tests generate small temporary NetCDF datasets and cover runtime detection,
coordinates, classic NetCDF files, nested NetCDF4 groups, CF axis selection,
dimension ordering, 3D planes, non-Gregorian calendars, CF/WRF projections,
map fallbacks, coastlines,
multi-file time concatenation, Hovmöller transects, and virtual 3D volumes
built from 2D files.

Run the graphical smoke test when a graphics backend is available:

```matlab
addpath('tests')
run_gui_smoke_test
```

The `.github/workflows/ci.yml` workflow runs core and graphical tests with
Octave and MATLAB. MATLAB jobs in private repositories may require a MATLAB
batch licensing token.

## Architecture

- `mcview.m`: public entry point;
- `+mcv/resolveInputFiles.m`: portable file and wildcard expansion;
- `+mcv/setupEnvironment.m`: MATLAB/Octave compatibility and dependencies;
- `+mcv/createViewer.m`: portable graphical interface;
- `+mcv/readVariableSlice.m`: NetCDF selection and slice reading;
- `+mcv/readComparisonSlices.m`: synchronized temporal comparison reads;
- `+mcv/axisAlignedTransect.m`: full-width/full-height transect construction;
- `+mcv/diagonalTransect.m`: automatic corner-to-corner transects;
- `+mcv/transectGridPath.m`: regular/curvilinear transect-to-grid mapping;
- `+mcv/readHovmoller.m`: temporal sampling along a displayed transect;
- `+mcv/findTemporalDimension.m`: CF-aware temporal-axis detection;
- `+mcv/mergeDatasetInfos.m`: multi-file catalog and concatenation;
- `+mcv/flattenDatasetInfo.m`: recursive NetCDF4 group traversal;
- `+mcv/variableTreeRows.m`: portable group and variable tree;
- `+mcv/decodeCFTime.m`: Gregorian and non-Gregorian CF calendars;
- `+mcv/computeVariableRange.m`: global ranges and fast sampling;
- `+mcv/prepareGeographicSlice.m`: dateline handling and map projection;
- `+mcv/detectMapProjection.m`: CF and WRF projection discovery;
- `+mcv/projectMapCoordinates.m`: toolbox-free spherical map transforms;
- `+mcv/coastlineData.m`: Natural Earth coastline loading;
- `data/natural_earth_10m_coastline.mat`: portable 1:10m coastline data;
- `tools/import_natural_earth_coastline.m`: toolbox-free shapefile importer;
- `+mcv/readCurvilinearCoordinates.m`: 2D CF auxiliary coordinates;
- `+mcv/downsampleSlice.m`: adaptive downsampling for large datasets;
- `.github/workflows/ci.yml`: continuous MATLAB/Octave validation;
- `+mcv/prepareSlice.m`: dimension-order normalization;
- `tests/run_tests.m`: portable regression tests.

## Roadmap

Planned milestones include:

1. additional CF projections and geographic tick/grid labels;
2. animation video export and extended playback controls;
3. plot recipes and extended multi-profile workflows;
4. native asynchronous reading where supported by the runtime;
5. automated benchmarks for large NetCDF datasets.

## License

MCVIEW is distributed under the MIT License. See [LICENSE](LICENSE).
