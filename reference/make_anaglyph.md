# Generate a 3D Red/Cyan Anaglyph from a Digital Elevation Model (DEM)

Creates a 3-band RGB Red/Cyan anaglyph from a single-band elevation
raster by calculating shaded relief, applying elevation-based horizontal
parallax shifts to the green and blue channels, and retaining the
unshifted red channel for the left eye.

## Usage

``` r
make_anaglyph(
  dem,
  depth = 15,
  sun_angle = 40,
  sun_dir = 270,
  center_plane = TRUE,
  contrast = TRUE,
  colorize = TRUE,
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

- plot_result:

  Logical. If `TRUE` (default), plots the Red/Cyan anaglyph in the
  active graphics device.

- out_file:

  Character string or `NULL` (default). If a file path is provided
  (e.g., `"anaglyph.tif"`), writes an 8-bit unsigned RGB raster via
  `writeRaster`.

## Value

Invisibly returns a 3-band RGB `SpatRaster` object with values scaled
between `0` and `1`.

## Examples

``` r
if (FALSE) { # \dontrun{
r <- terra::rast(system.file("ex/elev.tif", package = "terra"))
anaglyph <- make_anaglyph(r, depth = 12)
} # }
```
