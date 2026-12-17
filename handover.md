# xtable Word renderer handover

## Restore the branch

The goal is to reproduce xtable's vignette examples as editable, reproducible
Word companions. `xtraTableGallery.Rnw` is the reference for the parallel
LaTeX, HTML, and DOCX galleries: they should cover the same examples and
formatting intent, with native equivalents for output-specific features.
`xtraTableHtmlGallery.Rmd` is a parallel renderer view, not a separate Word
deliverable. The Word companion is `tools/xtraTableDocxGallery.Rmd`.
The first milestone is on the GitHub
[`docx-renderer` branch](https://github.com/jmcurran/xtable/tree/docx-renderer)
at commit `349ee2c524544a49837724fe898072888237ba23`. Its base is
`6e4d67707065c556004626a84435bac36e81ef2d` on `master`.

On the other machine, clone the feature branch from GitHub.

```sh
git clone --branch docx-renderer https://github.com/jmcurran/xtable.git
cd xtable
git log -1 --oneline
```

In an existing checkout, run `git fetch origin` and then
`git switch --track origin/docx-renderer` to create a tracking branch.
If you already have a local `docx-renderer` branch, use
`git switch docx-renderer`. The handover commit is
`349ee2c Add initial Word renderer and example gallery`.

### Restore from the Dropbox bundle

The companion `docx-renderer.bundle` contains the exact feature commit and
uses the public base commit as a prerequisite. To import it into a checkout
that already contains that base, run:

```sh
git bundle verify /path/to/docx-renderer.bundle
git fetch /path/to/docx-renderer.bundle refs/heads/docx-renderer:refs/heads/docx-renderer
git switch docx-renderer
```

If a local branch with the same name already exists, fetch to a different
local branch name to keep both copies.

## Build and verify the Word gallery

The package requires R 4.1 or newer. The renderer uses optional dependencies
`flextable` (0.10.1 or newer) and `officer`. The gallery also needs `knitr`,
`rmarkdown`, and Pandoc. RStudio normally supplies Pandoc. The DOCX regression
test uses `xml2` to inspect the Word document structure.

From the repository root, install any missing R dependencies, then build the
branch in a temporary library and generate the starter gallery.

```sh
Rscript --vanilla -e 'install.packages(c("flextable", "officer", "knitr", "rmarkdown", "xml2"), repos = "https://cloud.r-project.org")'
work_lib=$(mktemp -d)
R CMD INSTALL -l "$work_lib" .
R_LIBS="$work_lib" Rscript --vanilla tests/test.xtra_table.docx-renderer.R
R_LIBS="$work_lib" Rscript --vanilla -e 'rmarkdown::render("tools/xtraTableDocxGallery.Rmd", output_dir = getwd())'
```

Open the resulting `xtraTableDocxGallery.docx` in Word. It currently follows
reference examples E01-E20 through Flat tables and contains seventeen native
tables. The original four bespoke starter examples have been replaced by
the canonical data and models. The Word output is generated from source
and can be rebuilt on demand.

The full package check passed with `R CMD check --no-manual` on a tarball built
with `R CMD build`. Reproducing that check also requires the other suggested
packages in `DESCRIPTION` and a TeX installation for the existing PDF
vignettes. The five rendered Word gallery pages were inspected in LibreOffice.
The regression test verifies that the tables are native and editable and checks
heading order, repeated headers, spans, rotation, text, notes, and table width.
Desktop Microsoft Word layout review is still pending.

### Windows continuation

From the repository root, the portable builder now installs the checkout into
a temporary library, runs the DOCX regression test, and renders all available
Word galleries:

```sh
Rscript --vanilla tools/build-word-galleries.R
```

An optional argument selects the output directory. The default is `build/word`,
which is excluded from Git and package builds. Dependencies must already be
installed in an R library visible to the build process; the builder reports
missing packages and checks the flextable version and Pandoc availability.

`tools/OtherPackagesWordGallery.Rmd` reproduces all active examples from
`OtherPackagesGallery.Rnw`: the irregular-date zoo series, the monthly ts and
zoo series, and the stratified Cox model. It uses the original data and random
seed. Construction now uses `xtra_table()` directly, with a separate example
showing `as.xtra_table()` conversion of an existing formatted classic table.
The zoo adapter preserves the actual index, so an irregular series has only
its observed rows; the monthly zoo example has one row per observation rather
than the classic adapter's year-by-month layout.

On Windows with R 4.6.1 and flextable 0.10.5, both galleries built and the
existing DOCX regression test passed. The starter has four tables and the
other-packages companion now has five, including legacy conversion.
Microsoft Word could not expose a usable window through the desktop automation
tool, so desktop layout review of both documents remains pending.

### Unified table API

```r
tbl = xtra_table(x)                 # direct supported-source construction
tbl = as.xtra_table(xtable(x))      # preserve an existing table's formatting
result = xtable::render(tbl)        # detect the document target
result = xtable::render(tbl, format = "docx", max_width = 6)
print(tbl, format = "html")
write_xtra_table(tbl, "table.docx", format = "docx")
```

The class name remains `xtra_table`. `render()` is an S3 generic whose table
method returns `xtra_table_rendered` with `format` and `value` components.
The value is classed text for HTML/LaTeX and a flextable for Word. The existing
`render_latex()`, `render_html()`, and `render_docx()` keep their return types;
`render_table()` remains the compatibility facade returning a backend value.
Base `cat()` is unchanged. Word results reject character conversion with
guidance, and console printing explains how to save or obtain a flextable.

Explicit format selection takes precedence. In a knitr document, the active
target is detected before considering the `xtra_table.output` option. Unknown
document targets fail clearly. Outside knitting, the existing option and
LaTeX default remain. The same support applies to Quarto's knitr engine.
Bare tables and rendered results have delayed-registered `knit_print` methods;
Word output delegates to flextable's method. Explicit print calls use a
temporary knitr output hook that preserves ordinary console output and restores
the previous hook after emitting tables. No chunk options are modified.

The integration test renders the same chunks (bare table, render, print, and
printing in a loop) to HTML, LaTeX, and Word, and compiles PDF when TeX is
available. Actual Quarto HTML, Word, and PDF builds were also verified locally.
Cached Word chunks were checked with a second render. The ordinary package
build currently encounters stale `build/vignette.rds` entries for missing
prebuilt PDFs; use the existing isolated `tools/check-no-vignettes.R` workflow
for code and regression checks without changing vignette metadata.
On Windows, use a valid UTF-8 locale for the check process. The inherited
`C.UTF-8` locale was invalid on this machine, while plain `C` caused existing
Unicode-source tests to fail. The verified PowerShell invocation is:

```powershell
$env:LC_ALL = 'English_United States.utf8'
Rscript --vanilla tools/check-no-vignettes.R
```

The revised gallery outputs are in `build/word/api-review`; the original
other-packages document was locked, so it was not overwritten.
The isolated package check passed with all 52 test scripts and zero errors,
warnings, or notes under the verified UTF-8 locale. Vignettes and the manual
were excluded by the existing check workflow. Structural inspection of the
rebuilt galleries confirmed four and five native Word tables respectively,
and exactly the five original dates in the irregular zoo example.

## Implementation and remaining work

The `1.9.1.006` checkpoint corrects the cause of the flat-table spacing issue:
the constructor counted the first contingency column among the label columns.
It now derives the label-column count from the formatted matrix and original
contingency matrix, so all count columns align right across renderers. No
minimum-width workaround was retained. The new native DOCX regression checks
all four layouts, every label and count, count-column alignment, and the
maximum-width constraint. It passes the corrected constructor and fails the
previous installed renderer. The full package check passed all 53 scripts
with zero errors, warnings, or notes (manual and vignette builds excluded).
All three Word companions were rebuilt. The main gallery was inspected across
all 13 pages at 100% in desktop Word, including the corrected count grid and
rotated labels; its table of contents was refreshed and saved. The reviewed
file is `build/word/flat-tables-1.9.1.006/xtraTableDocxGallery.docx`.
Coverage remains 16 matched, 4 adapted, and 44 pending R chunks. Next: E21,
Automatic formatting, following the canonical LaTeX gallery.

The `1.9.1.005` checkpoint ports Flat tables, E15-E20. E15, E17, and E18
match the reference R expressions. E16 displays a native Word object instead
of LaTeX source, E19 uses a plain heading separator, and E20 applies native
italics, bold labels, larger text, and rotation to the formatted label cells.
Rotated cells require both a height and an exact row-height rule; the Word
example and its XML check enforce an exact 0.8-inch height.
`tools/check-docx-flat-tables.R` compares all displayed labels and counts,
layouts, formatting, and rules with the reference after normalizing the two
documented LaTeX-text substitutions. It also verifies native styling and
rejects a deliberately altered contingency count. The builder runs it after
installing the checkout. Coverage is now 16 matched, 4 adapted, and 44 pending
R chunks. The package check passed all 52 scripts with zero errors, warnings,
or notes. Visual review additionally exposed insufficient spacing between
some narrow count columns; that renderer-wide issue is the next checkpoint.

The `1.9.1.004` checkpoint ports reference chunks E01-E14 in order, including
the original tli data, model matrices, aov/lm/glm models, block experiment,
principal components, and seeded time series. Thirteen chunks have identical
parsed R expressions; E01 is explicitly adapted to detect the document target
instead of forcing LaTeX. The original seed and contrasts are preserved.
The DOCX builder now runs `tools/check-docx-gallery-reference.R` first, failing
if a copied example changes without a declared adaptation. Its negative check
confirmed that changing the data selection is rejected. Regenerate the tracked
`review/xtra-table-docx-coverage.md` with the checker's `--report` option.
At that checkpoint, the report listed 13 matched, 1 adapted, and 50 pending R chunks;
these are code-coverage counts, not visual-parity or completion percentages.
The checkpoint passed the isolated package compile-and-test check with all
52 scripts and zero errors, warnings, or notes. The gallery builds twelve
native tables within the configured page width. All eight pages were reviewed
at 100% zoom in desktop Word, including repeated headings on split tables.
Console output width is limited to 70 columns to avoid breaking labels and
numbers inside printed model summaries; the previous width is restored.
The review copy in `build/word/reference-opening-final/xtraTableDocxGallery.docx`
has its native table-of-contents field refreshed and saved in Word. Rebuilt
documents may need that field refreshed in Word (select all, then F9).
After E01-E20, the next reference section is Automatic formatting, beginning at E21.

The `1.9.1.003` checkpoint names the shared-reference Word companion
`xtraTableDocxGallery`, updates the builder, and consolidates the HTML and
LaTeX galleries into one Word coverage target. The renamed source renders
successfully with its existing four native tables. The isolated package
compile-and-test check passed all 52 scripts with zero errors, warnings,
or notes. Full source-example parity remains outstanding.

Development checkpoints use `1.9.1.00x`, starting at `1.9.1.001` for the
unified rendering API. Increment the build number after every successful
package compile-and-test cycle, update NEWS, then commit and push to
`docx-renderer`. The released `1.9.0` version remains unchanged.
The pre-existing local mode changes in `tools/check-no-vignettes.R` and
`tools/xtable_finish_stacked_branch.sh` are excluded from these commits.

The `1.9.1.002` checkpoint adds `tools/margintableWordGallery.Rmd`. It uses
the source's six normally distributed values in a three-row, two-column
matrix with a reproducible seed, caption, and label. The chosen native Word
equivalent is a right-aligned table within the normal text area, limited to
two inches; it is not a floating margin object. The source explains this
layout and that the stored label does not create a Word bookmark.
The rendered one-page document was inspected at 100% zoom in desktop Word:
caption, all rows, and following text are visible without clipping or overlap.
Outputs are in `build/word/narrow-table-review`. The builder now keeps knitting
intermediates in temporary directories and builds three companions.
The `1.9.1.002` isolated package compile-and-test check passed all 52 scripts
with zero errors, warnings, or notes. The narrow companion also passed a DOCX
structure check for one native table, three data rows, right/end alignment,
and a width below two inches.

- `R/xtra-table-docx.R` exports `render_docx(x, max_width = 6.5)` and returns a
  `flextable` object. It reuses the existing cell formatting, alignment, and
  label resolution in `R/xtra-table.R`. The gallery knits those objects directly
  into Word. For standalone exports use `write_xtra_table()` with `format = "docx"`.
- `R/xtra-table-render.R` implements unified rendering, format detection,
  rendered-result methods, and knitr integration.
- `R/xtra-table-coercion.R` implements `as.xtra_table()` plus the zoo and
  Cox model source adapters.
- `tools/xtraTableDocxGallery.Rmd` is the DOCX gallery. It currently covers
  E01-E20, not full parity with the reference. Extend it by
  following `vignettes/xtraTableGallery.Rnw` section by section. Differences
  in the HTML gallery should be tracked as cross-format parity issues rather
  than used to create a second Word gallery.
- `tests/test.xtra_table.docx-renderer.R` checks the generated DOCX structure.
  `man/render_docx.Rd` documents the public entry point.

Use these five distinct vignette families as a coverage checklist.

| Source | Remaining Word work |
| --- | --- |
| `vignettes/xtraTableGallery.Rnw` | Canonical reference for `xtraTableDocxGallery`; port all remaining examples, including portable column rules, math formatting, and wide layouts. `xtraTableHtmlGallery.Rmd` is the parallel HTML view of this same gallery. |
| `vignettes/xtableGallery.Rnw` | Adapt the classic interfaces and recreate their structured layout examples with native Word tables. |
| `vignettes/listOfTablesGallery.Rnw` | Preserve list subheadings, messages, and the examples with single or multiple column-name sets. |
| `vignettes/OtherPackagesGallery.Rnw` | All active examples ported to `tools/OtherPackagesWordGallery.Rmd`; desktop Word layout review remains. |
| `vignettes/margintable.Rnw` | Native narrow-table companion added in `tools/margintableWordGallery.Rmd` and inspected in desktop Word. |

The acceptance target is five Word companions that retain the examples, data,
labels, and formatting intent. Use native Word equivalents for format-specific
features and check pagination and placement in desktop Word.
