# Stage 19.8.11: HTML vignette runner repair

## Diagnosis

All script-style tests passed after the Stage 19.8.10 fixture repair. The runner then called `devtools::build_vignettes()`, which rebuilt every package vignette. The unrelated legacy `OtherPackagesGallery.Rnw` vignette crashed while loading `survival` in a callr subprocess.

## Repair

The stage runner now renders only `vignettes/xtraTableHtmlGallery.Rmd`, the HTML vignette required by the Stage 19.8 workflow, and installs the rendered HTML into `inst/doc/`.

No renderer or package behaviour is changed.
