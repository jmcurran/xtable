# xtable modernisation staged workflow context

## Project

Package: `xtable`

Repository branch used for initial review:

```bash
initial-review
```

The package is mature and currently passes a baseline check when vignettes are
excluded from rebuilding. The purpose of this workflow is conservative
modernisation, not wholesale redesign.

## Overall goal

Modernise the package carefully while preserving existing public behaviour.

The work should be split into stages. Each stage should be small enough to review,
run, and commit independently. Each new chat should focus on one stage only.

The assistant should produce:

1. A stage runner shell script.
2. A set of changed or new files, preferably as a downloadable change-set zip.
3. Clear install/run instructions.
4. A suggested commit message.
5. A short explanation of what the stage changes and what it deliberately avoids.

The runner should be restartable where practical and should report elapsed time.

## Important working principle

This is not James Curran's package. Do not impose James's usual R development
style on the codebase.

In particular:

- Do not restyle the package globally.
- Do not convert to roxygen2 until the maintainers trust the process.
- Do not regenerate `NAMESPACE` or `.Rd` files unless a stage explicitly requires
  it and the change is justified.
- Do not rewrite `print.xtable()` wholesale.
- Do not alter documented defaults without tests and justification.
- Preserve existing public API and S3 method behaviour.
- Prefer small internal improvements over visible user-facing changes.

## Current baseline

A baseline check has been run with vignettes disabled because TeX was not
available at the time of the check.

```r
devtools::check(
  document = FALSE,
  build_args = "--no-build-vignettes",
  args = "--ignore-vignettes"
)
```

Baseline result:

```text
0 errors | 0 warnings | 0 notes
```

The branch also contains `review/initial-review.md`, which records the initial
review findings.

## Current review conclusion

The package is better described as a candidate for careful modernisation than as
a package needing major structural rescue.

`R/print.xtable.R` is large and central, but the specialised S3 print methods
mostly prepare specialised objects and then delegate rendering to
`print.xtable()`. That is a reasonable architecture.

The main opportunity is to improve maintainability and confidence through tests,
tooling, and behaviour-preserving helper extraction.

## Staged modernisation plan

### Stage 1: Baseline hygiene and development workflow

Goal:

Establish a safe and repeatable development workflow without changing package
behaviour.

Likely changes:

- Add or update review notes.
- Add a lightweight developer check script, for example
  `tools/check-no-vignettes.R` or `tools/check-no-vignettes.sh`.
- Ensure local build artefacts are ignored appropriately.
- Document how to run checks without rebuilding vignettes.
- Avoid any source-code changes unless they are necessary for workflow hygiene.

Validation:

```r
devtools::check(
  document = FALSE,
  build_args = "--no-build-vignettes",
  args = "--ignore-vignettes"
)
```

Expected result:

```text
0 errors | 0 warnings | 0 notes
```

Suggested commit message:

```text
Add baseline development check workflow
```

### Stage 2: Characterisation tests for core rendering

Goal:

Capture current behaviour before any refactoring.

Likely changes:

- Add test coverage around common `print.xtable()` outputs.
- Prefer tests that compare exact output for representative examples.
- Cover both LaTeX and HTML output where feasible.
- Include options such as row names, column names, captions, labels, `booktabs`,
  `sanitize.*.function`, and `only.contents`.
- Do not refactor production code in this stage.

Test approach:

The package currently uses script-style tests. Unless there is a strong reason
to migrate, add tests in the existing style first. A full migration to `testthat`
should be a later trust-building step, not the first testing change.

Validation:

Run the existing check command and confirm no behavioural regressions.

Suggested commit message:

```text
Add characterisation tests for print.xtable output
```

### Stage 3: Characterisation tests for specialised print methods

Goal:

Capture current behaviour of specialised S3 methods before touching internals.

Likely targets:

- `print.xtableList()`
- `print.xtableFtable()`
- `print.xtableMatharray()`

Likely changes:

- Add representative output tests for each specialised method.
- Confirm that specialised methods delegate correctly to `print.xtable()`.
- Include edge cases that are likely to break during refactoring, such as
  subheadings, messages, compact `ftable` methods, and math array rendering.

Validation:

Run the package check without vignettes.

Suggested commit message:

```text
Add characterisation tests for specialised print methods
```

### Stage 4: Internal helper extraction from `print.xtable()`

Goal:

Improve readability of `print.xtable()` without changing output.

Likely extraction points:

- argument and option validation;
- LaTeX environment construction;
- HTML environment construction;
- caption and label handling;
- formatting and sanitisation;
- final string assembly;
- output to file or console.

Rules:

- Extract only cohesive helpers.
- Keep helpers internal.
- Preserve the public function signature.
- Preserve existing defaults and option names.
- Use characterisation tests from Stages 2 and 3 to verify unchanged behaviour.
- Avoid broad restyling.

Validation:

Run the characterisation tests and package check.

Suggested commit message:

```text
Extract internal helpers for print.xtable rendering
```

### Stage 5: Option/default handling consolidation

Goal:

Reduce maintenance risk from repeated option/default handling while preserving
the public API.

Likely changes:

- Introduce an internal helper for resolving print options if it reduces
  duplication without changing behaviour.
- Keep all existing formal arguments unless there is explicit agreement to
  deprecate something.
- Do not change documented defaults.
- Add tests confirming that package options still affect output as before.

Validation:

Run package check and targeted option-behaviour tests.

Suggested commit message:

```text
Consolidate internal print option handling
```

### Stage 6: Documentation consistency review without roxygen2

Goal:

Improve confidence in manual documentation without converting the documentation
system.

Likely changes:

- Review `.Rd` files against exported functions.
- Fix obvious mismatches only if they are clear and behaviour-backed.
- Do not run roxygen2.
- Do not regenerate `NAMESPACE`.
- Add notes for any larger documentation migration that should be deferred.

Validation:

Run package check and ensure documentation checks remain clean.

Suggested commit message:

```text
Review manual documentation consistency
```

### Stage 7: Optional test infrastructure discussion

Goal:

Decide whether and how to modernise the test infrastructure.

Possible paths:

1. Keep script-style tests and add more coverage.
2. Add `testthat` alongside existing tests.
3. Migrate gradually to `testthat`.

This should not happen before the maintainers have seen successful small stages.

Suggested commit message if implemented:

```text
Add modern test infrastructure
```

### Stage 8: Optional roxygen2 feasibility assessment

Goal:

Assess roxygen2 migration without performing it.

Likely changes:

- Create a review note describing what a roxygen2 migration would require.
- Identify S3 methods requiring `@export` or `@exportS3Method`.
- Identify manual `.Rd` files that may need special handling.
- Do not regenerate documentation.
- Do not commit roxygen-generated files.

Suggested commit message:

```text
Assess roxygen2 migration requirements
```

## Expected assistant behaviour for each stage

For each stage, the assistant should:

1. Ask for the relevant current files if needed.
2. Inspect the supplied code before proposing changes.
3. Generate a stage runner script.
4. Generate all new or modified files.
5. Package changed files into a downloadable zip where useful.
6. Include exact installation instructions, such as:

```bash
unzip xtable_stageN_changes.zip
bash xtable_run_stageN.sh --install-files
```

7. Include validation commands.
8. Include a suggested commit message.
9. Explain what was intentionally not changed.

## Stage runner expectations

A stage runner should generally:

- be named clearly, for example `xtable_run_stage1.sh`;
- check that it is being run from the package root;
- optionally install supplied change files when called with `--install-files`;
- avoid destructive operations;
- print step numbers;
- stop on error;
- run the relevant validation command;
- report elapsed time;
- avoid committing automatically unless explicitly requested.

## Validation command to prefer initially

Until TeX is available and the vignettes can be rebuilt reliably, prefer:

```r
devtools::check(
  document = FALSE,
  build_args = "--no-build-vignettes",
  args = "--ignore-vignettes"
)
```

A full vignette build can be added later once TeX is installed and working.

## Git workflow

Use one branch per stage after the initial review branch, for example:

```bash
git checkout master
git pull
git checkout -b stage-1-baseline-workflow
```

or branch from `initial-review` if that is the agreed base.

After each successful stage:

```bash
git status --short
git add <changed-files>
git commit -m "<stage commit message>"
git push
```

Avoid `git add .` unless the status has been inspected carefully, because build
and vignette artefacts can be created or removed during checks.

## Immediate next recommended stage

Start with Stage 1.

The next chat should ask for a stage runner and change-set for:

```text
xtable Stage 1: baseline hygiene and development workflow
```

The expected output should include:

- `xtable_run_stage1.sh`;
- any support files needed for the check workflow;
- any updates to `review/initial-review.md`;
- a change-set zip;
- validation instructions;
- suggested commit message.
