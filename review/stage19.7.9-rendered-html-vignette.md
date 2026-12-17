# Stage 19.7.9: rendered HTML vignette

## Problem

Stage 19.7.8 successfully rendered the HTML companion gallery, but the runner stopped after rendering and therefore did not complete the package check, archive, staging, or commit. The rendered gallery was also temporary rather than stored with the package documentation.

The render emitted a warning because the YAML title and `\VignetteIndexEntry{}` title differed.

## Repair

This repair:

- makes the YAML and vignette-index titles identical;
- renders `vignettes/xtraTableHtmlGallery.Rmd` into `inst/doc/xtraTableHtmlGallery.html`;
- extracts the executable R code into `inst/doc/xtraTableHtmlGallery.R`;
- validates both installed-document artefacts;
- continues through the complete test suite and no-vignettes package check;
- stages the complete pending Stage 19.7 change boundary, including the rendered documentation; and
- reports explicitly if no staged changes remain.

No additional renderer behaviour is introduced in this repair.
