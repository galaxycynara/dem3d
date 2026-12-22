#' Generate a 3D Stereopair from a Digital Elevation Model (DEM)
#'
#' Creates a side-by-side 3D stereopair (either parallel-view or cross-eyed)
#' from a single-band elevation raster by calculating shaded relief and
#' applying elevation-based horizontal parallax shifts.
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
#' @param cross_eyed Logical. If \code{FALSE} (default), orders panels as
#'   Left | Right for parallel viewing. If \code{TRUE}, orders panels as
#'   Right | Left for cross-eyed viewing.
#' @param plot_result Logical. If \code{TRUE} (default), plots the side-by-side
#'   stereopair in the active graphics device.
#' @param out_file Character string or \code{NULL} (default). If a file path is
#'   provided (e.g., \code{"stereo.png"}), saves a 3200x1600 PNG of the stereopair.
#'
#' @return Invisibly returns a named list containing two 3-band RGB
#'   \code{SpatRaster} objects: \code{left} and \code{right}.
#' @export
#'
#' @examples
#' \dontrun{
#' r <- terra::rast(system.file("ex/elev.tif", package = "terra"))
#' stereo <- make_stereopair(r, depth = 12, cross_eyed = FALSE)
#' }
make_stereopair <- function(dem,
                            depth = 15,
                            sun_angle = 40,
                            sun_dir = 270,
                            center_plane = TRUE,
                            contrast = TRUE,
                            colorize = TRUE,
                            cross_eyed = FALSE,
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

  # 4. Build the full-color base image (green valleys to snowy peaks)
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

    r_col <- terra::classify(idx, cbind(1:256, pal["red", ]))
    g_col <- terra::classify(idx, cbind(1:256, pal["green", ]))
    b_col <- terra::classify(idx, cbind(1:256, pal["blue", ]))

    shade_factor <- (hs * 0.85) + 0.25
    left_img <- c(r_col * shade_factor, g_col * shade_factor, b_col * shade_factor)
  } else {
    left_img <- c(hs, hs, hs)
  }

  left_img <- terra::clamp(left_img, lower = 0, upper = 1)

  # 5. Calculate horizontal parallax shift for the right eye
  max_shift <- terra::res(dem)[1] * depth
  elev_factor <- terra::values(dem_norm)[, 1]
  if (center_plane) {
    elev_factor <- elev_factor - 0.5
  }

  right_coords <- terra::crds(dem, df = TRUE, na.rm = FALSE)
  right_coords$x <- right_coords$x - (elev_factor * max_shift)

  # 6. Extract ALL 3 RGB channels at the shifted coordinates
  extracted_vals <- terra::extract(left_img, right_coords[, c("x", "y")], method = "bilinear", ID = FALSE)

  right_img <- terra::rast(left_img)
  terra::values(right_img) <- as.matrix(extracted_vals)
  right_img <- terra::clamp(right_img, lower = 0, upper = 1)

  # 7. Order panels: Parallel (Left | Right) vs. Cross-Eyed (Right | Left)
  if (cross_eyed) {
    panel_1 <- right_img
    panel_2 <- left_img
  } else {
    panel_1 <- left_img
    panel_2 <- right_img
  }

  # 8. Plot side-by-side stereopair
  if (plot_result) {
    op <- graphics::par(mfrow = c(1, 2), mar = c(1, 1, 1, 1), bg = "black")
    on.exit(graphics::par(op), add = TRUE)
    terra::plotRGB(panel_1, r = 1, g = 2, b = 3, scale = 1)
    terra::plotRGB(panel_2, r = 1, g = 2, b = 3, scale = 1)
  }

  # 9. Export side-by-side PNG if an output filename is provided
  if (!is.null(out_file)) {
    grDevices::png(out_file, width = 3200, height = 1600, res = 300, bg = "black")
    op_png <- graphics::par(mfrow = c(1, 2), mar = c(1, 1, 1, 1), bg = "black")
    terra::plotRGB(panel_1, r = 1, g = 2, b = 3, scale = 1)
    terra::plotRGB(panel_2, r = 1, g = 2, b = 3, scale = 1)
    graphics::par(op_png)
    grDevices::dev.off()
    message("Saved side-by-side stereopair to: ", out_file)
  }

  invisible(list(left = left_img, right = right_img))
}
