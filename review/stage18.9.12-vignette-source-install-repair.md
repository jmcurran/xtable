# Stage 18.9.12: vignette source installation repair

## Diagnosis

The parallel gallery built successfully and produced `xtraTableGallery.R` and
`xtraTableGallery.pdf` in the temporary build directory. The runner then failed
because it incorrectly expected `tools::buildVignette()` to copy the source
`xtraTableGallery.Rnw` into that directory as a build product.

## Repair

The runner now:

- copies the generated `xtraTableGallery.R` and `xtraTableGallery.pdf` from the
  temporary vignette build directory;
- copies the authoritative source `vignettes/xtraTableGallery.Rnw` directly to
  `inst/doc/xtraTableGallery.Rnw`; and
- continues to verify that all three installed vignette files exist under
  `inst/doc/`.

No package code, vignette content, tests, or renderer behaviour changed.
