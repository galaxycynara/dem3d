# Generate a 3D Stereopair from a Digital Elevation Model (DEM)

Creates a side-by-side 3D stereopair (either parallel-view or
cross-eyed) from a single-band elevation raster by calculating shaded
relief and applying elevation-based horizontal parallax shifts.

## Usage

``` r
make_stereopair(
  dem,
  depth = 15,
  sun_angle = 40,
  sun_dir = 270,
  center_plane = TRUE,
  contrast = TRUE,
  colorize = TRUE,
  cross_eyed = FALSE,
  plot_result = TRUE,
  out_file = NULL
)
```

## Arguments

- dem:

  A `SpatRaster` object representing a DEM, or a character string file
  path to a raster readable by `rast`.

- depth:

  Numeric. Controls the strength of the 3D parallax effect, measured in
  raster cell units. Default is `15`.

- sun_angle:

  Numeric. Sun elevation angle in degrees (0 to 90) for hillshade
  calculation. Default is `40`.

- sun_dir:

  Numeric. Sun azimuth direction in degrees (0 to 360) for hillshade
  calculation. Default is `270` (west).

- center_plane:

  Logical. If `TRUE` (default), sets the zero-parallax plane at the
  midpoint of the elevation range so peaks pop out and valleys recess.
  If `FALSE`, all relief sits behind the screen plane.

- contrast:

  Logical. If `TRUE` (default), applies a 2\\ quantile contrast stretch
  to the hillshade.

- colorize:

  Logical. If `TRUE` (default), applies an alpine elevation color
  palette (valleys to snowy peaks). If `FALSE`, renders in grayscale.

- cross_eyed:

  Logical. If `FALSE` (default), orders panels as Left \| Right for
  parallel viewing. If `TRUE`, orders panels as Right \| Left for
  cross-eyed viewing.

- plot_result:

  Logical. If `TRUE` (default), plots the side-by-side stereopair in the
  active graphics device.

- out_file:

  Character string or `NULL` (default). If a file path is provided
  (e.g., `"stereo.png"`), saves a 3200x1600 PNG of the stereopair.

## Value

Invisibly returns a named list containing two 3-band RGB `SpatRaster`
objects: `left` and `right`.

## Examples

``` r
if (FALSE) { # \dontrun{
r <- terra::rast(system.file("ex/elev.tif", package = "terra"))
stereo <- make_stereopair(r, depth = 12, cross_eyed = FALSE)
} # }
```
