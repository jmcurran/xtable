# Stage 18.9.8: isolated script-style test execution

## Diagnosis

The Stage 18.9 runner executed all files under `tests/` by sourcing them into one shared R process. The failing LaTeX renderer assertions both pass when run independently, demonstrating that the exact-output fixtures and renderer output agree.

The shared-process test loop allowed objects, options, and other session state established by earlier script-style tests to remain visible to later tests. This made failures dependent on test ordering rather than package behaviour.

## Repair

The Stage 18.9.8 runner executes each script-style test in its own fresh `Rscript --vanilla` process. The temporary package library remains available through `R_LIBS_USER`, but R session state is not shared between tests.

No package source, vignette, renderer, or expected-output fixture is changed by this repair.
