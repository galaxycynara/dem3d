# dem3d

**dem3d** creates stereoscopic 3D visualizations from Digital Elevation
Models (DEMs) in R. Using hillshading and parallax displacement, it
turns `terra` elevation rasters into red-cyan anaglyphs and side-by-side
stereopairs.

## Installation

You can install the development version of `dem3d` from
[GitHub](https://github.com) with:

``` r

# install.packages("pak")
pak::pak("galaxycynara/dem3d")
```

## Overview

`dem3d` provides two core functions for generating 3D terrain views
directly from `SpatRaster` objects:

- **[`make_anaglyph()`](https://galaxycynara.github.io/dem3d/reference/make_anaglyph.md)**:
  Generates a red-cyan 3D anaglyph image viewable with standard red-cyan
  3D glasses.
- **[`make_stereopair()`](https://galaxycynara.github.io/dem3d/reference/make_stereopair.md)**:
  Generates side-by-side left/right stereoscopic image pairs supporting
  both parallel (`cross_eyed = FALSE`) and cross-eyed
  (`cross_eyed = TRUE`) free-viewing.

Both functions let you customize apparent relief (`depth`), illumination
(`sun_angle`, `sun_dir`), zero-parallax plane placement
(`center_plane`), contrast enhancement (`contrast`), hypsometric
colorization (`colorize`), plotting (`plot_result`), and direct image
export (`out_file`).

## Quick Start

``` r

library(dem3d)
library(terra)

# Load a Digital Elevation Model
dem <- rast("path/to/elevation_model.tif")

# 1. Create and display a red-cyan 3D anaglyph
make_anaglyph(
  dem,
  depth = 15,
  sun_angle = 40,
  sun_dir = 270,
  center_plane = TRUE,
  contrast = TRUE,
  colorize = TRUE,
  plot_result = TRUE,
  out_file = "terrain_anaglyph.png"
)

# 2. Create a parallel-view stereopair
make_stereopair(
  dem,
  depth = 15,
  cross_eyed = FALSE,
  out_file = "terrain_stereopair.png"
)
```

## Key Parameters

| Parameter | Default | Description |
|:---|:---|:---|
| `dem` | *(required)* | Input Digital Elevation Model (`terra::SpatRaster`). |
| `depth` | `15` | Controls horizontal parallax shift (apparent 3D depth). |
| `sun_angle` | `40` | Elevation angle of the illumination source in degrees. |
| `sun_dir` | `270` | Azimuth direction of the illumination source in degrees. |
| `center_plane` | `TRUE` | Centers the zero-parallax plane at mid-elevation so peaks pop out and valleys recede. |
| `contrast` | `TRUE` | Applies contrast stretching to enhance terrain detail. |
| `colorize` | `TRUE` | Applies elevation-based color shading rather than grayscale hillshading. |
| `cross_eyed` | `FALSE` | *(Stereopair only)* Swaps left/right views for cross-eyed free-viewing when `TRUE`. |
| `plot_result` | `TRUE` | Displays the generated 3D image in the active graphics device. |
| `out_file` | `NULL` | Optional file path to save the rendered output image. |
