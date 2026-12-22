#' Generate a 3D Red/Cyan Anaglyph from a Digital Elevation Model (DEM)
#'
#' Creates a 3-band RGB Red/Cyan anaglyph from a single-band elevation raster
#' by calculating shaded relief, applying elevation-based horizontal parallax
#' shifts to the green and blue channels, and retaining the unshifted red
#' channel for the left eye.
#'
#' @param dem A \code{SpatRaster} object representing a DEM, or a character
#'   string file path to a raster readable by \code{\link[terra]{rast}}.
#' @param depth Numeric. Controls the strength of the 3D parallax effect,
#'   measured in raster cell units. Default is \code{15}.
#' @param sun_angle Numeric. Sun elevation angle in degrees (0 to 90) for
#'   hillshade calculation. Default is \code{40}.
#' @param sun_dir Numeric. Sun azimuth direction in degrees (0 to 360) for
#'   hillshade calculation. Default is \code{270} (west).
#' @param center_plane Logical. If \code{TRUE} (default), sets the zero-parallax
#'   plane at the midpoint of the elevation range so peaks pop out and valleys
#'   recess. If \code{FALSE}, all relief sits behind the screen plane.
#' @param contrast Logical. If \code{TRUE} (default), applies a 2\%--98\%
#'   quantile contrast stretch to the hillshade.
#' @param colorize Logical. If \code{TRUE} (default), applies an alpine elevation
#'   color palette (valleys to snowy peaks). If \code{FALSE}, renders in grayscale.
#' @param plot_result Logical. If \code{TRUE} (default), plots the Red/Cyan
#'   anaglyph in the active graphics device.
#' @param out_file Character string or \code{NULL} (default). If a file path is
#'   provided (e.g., \code{"anaglyph.tif"}), writes an 8-bit unsigned RGB
#'   raster via \code{\link[terra]{writeRaster}}.
#'
#' @return Invisibly returns a 3-band RGB \code{SpatRaster} object with values
#'   scaled between \code{0} and \code{1}.
#' @export
#'
#' @examples
#' \dontrun{
#' r <- terra::rast(system.file("ex/elev.tif", package = "terra"))
#' anaglyph <- make_anaglyph(r, depth = 12)
#' }
make_anaglyph <- function(dem,
                          depth = 15,
                          sun_angle = 40,
                          sun_dir = 270,
                          center_plane = TRUE,
                          contrast = TRUE,
                          colorize = TRUE,
                          plot_result = TRUE,
                          out_file = NULL) {

  # 1. Load DEM if a file path is provided
  if (is.character(dem)) {
    dem <- terra::rast(dem)
  }

  # 2. Calculate slope, aspect, and base hillshade
  slope <- terra::terrain(dem, v = "slope", unit = "radians")
  aspect <- terra::terrain(dem, v = "aspect", unit = "radians")
  hs <- terra::shade(slope, aspect, angle = sun_angle, direction = sun_dir)

  if (contrast) {
    hs <- terra::stretch(hs, minv = 0, maxv = 1, minq = 0.02, maxq = 0.98)
  }

  # 3. Normalize elevation (0 to 1)
  dem_norm <- terra::stretch(dem, minv = 0, maxv = 1)

  # 4. Build the base 3-band image (either colored alpine terrain or grayscale)
  if (colorize) {
    alpine_cols <- grDevices::colorRampPalette(c(
      "#4a6b48",  # Muted valley green
      "#6e8b5e",  # Montane forest green
      "#9c9583",  # Subalpine tan/rock
      "#c4c2be",  # High alpine granite
      "#f7f9fa"   # Snowy peaks
    ))(256)

    pal <- grDevices::col2rgb(alpine_cols) / 255
    idx <- round(terra::stretch(dem_norm, minv = 1, maxv = 256))

    # Map elevation to R, G, B base colors
    r_col <- terra::classify(idx, cbind(1:256, pal["red", ]))
    g_col <- terra::classify(idx, cbind(1:256, pal["green", ]))
    b_col <- terra::classify(idx, cbind(1:256, pal["blue", ]))

    # Blend hillshade with color (multiply + slight ambient boost so shadows aren't pitch black)
    shade_factor <- (hs * 0.85) + 0.25
    base_rgb <- c(r_col * shade_factor, g_col * shade_factor, b_col * shade_factor)
  } else {
    base_rgb <- c(hs, hs, hs)
  }

  # 5. Calculate horizontal parallax shift
  max_shift <- terra::res(dem)[1] * depth
  elev_factor <- terra::values(dem_norm)[, 1]
  if (center_plane) {
    elev_factor <- elev_factor - 0.5
  }

  right_coords <- terra::crds(dem, df = TRUE, na.rm = FALSE)
  right_coords$x <- right_coords$x - (elev_factor * max_shift)

  # 6. Extract Red from unshifted Left Eye; Green & Blue from shifted Right Eye
  left_red <- base_rgb[[1]]

  right_green <- terra::rast(dem)
  terra::values(right_green) <- terra::extract(base_rgb[[2]], right_coords[, c("x", "y")], method = "bilinear")[, 1]

  right_blue <- terra::rast(dem)
  terra::values(right_blue) <- terra::extract(base_rgb[[3]], right_coords[, c("x", "y")], method = "bilinear")[, 1]

  # 7. Combine into Red-Cyan Anaglyph and clamp strictly to [0, 1]
  anaglyph <- c(left_red, right_green, right_blue)
  anaglyph <- terra::clamp(anaglyph, lower = 0, upper = 1)
  names(anaglyph) <- c("Red", "Green", "Blue")
  terra::RGB(anaglyph) <- 1:3

  # 8. Plot and optionally export
  if (plot_result) {
    terra::plotRGB(anaglyph, r = 1, g = 2, b = 3, scale = 1)
  }

  if (!is.null(out_file)) {
    anaglyph_8bit <- round(anaglyph * 255)
    terra::RGB(anaglyph_8bit) <- 1:3
    terra::writeRaster(anaglyph_8bit, out_file, datatype = "INT1U", overwrite = TRUE)
    message("Saved 8-bit RGB anaglyph to: ", out_file)
  }

  invisible(anaglyph)
}
