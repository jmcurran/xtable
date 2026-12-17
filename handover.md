# xtable Word renderer handover

## Restore the branch

The goal is to produce an editable, reproducible Word companion for each of
xtable's six existing vignettes. The first milestone is on the GitHub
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
R_LIBS="$work_lib" Rscript --vanilla -e 'rmarkdown::render("tools/xtraTableWordGallery.Rmd", output_dir = getwd())'
```

Open the resulting `xtraTableWordGallery.docx` in Word. It contains four
examples covering car data, a linear model, a cohort table with merged headings
and notes, and a long table with repeating headings. The Word output is
generated from source and can be rebuilt on demand.

The full package check passed with `R CMD check --no-manual` on a tarball built
with `R CMD build`. Reproducing that check also requires the other suggested
packages in `DESCRIPTION` and a TeX installation for the existing PDF
vignettes. The five rendered Word gallery pages were inspected in LibreOffice.
The regression test verifies that the tables are native and editable and checks
heading order, repeated headers, spans, rotation, text, notes, and table width.
Desktop Microsoft Word layout review is still pending.

## Implementation and remaining work

- `R/xtra-table-docx.R` exports `render_docx(x, max_width = 6.5)` and returns a
  `flextable` object. It reuses the existing cell formatting, alignment, and
  label resolution in `R/xtra-table.R`. The gallery knits those objects directly
  into Word. For standalone exports use `flextable::save_as_docx()`.
- `tools/xtraTableWordGallery.Rmd` is the starter gallery. Use it as the first
  Word document to run when extending the backend.
- `tests/test.xtra_table.docx-renderer.R` checks the generated DOCX structure.
  `man/render_docx.Rd` documents the public entry point.

Use these six source vignettes as a coverage checklist.

| Source | Remaining Word work |
| --- | --- |
| `vignettes/xtraTableGallery.Rnw` | Port the rest of the examples, including portable column rules, math formatting, and wide layouts. |
| `vignettes/xtraTableHtmlGallery.Rmd` | Reproduce the remaining examples and express the CSS demonstrations as Word styling. |
| `vignettes/xtableGallery.Rnw` | Adapt the classic interfaces and recreate their structured layout examples with native Word tables. |
| `vignettes/listOfTablesGallery.Rnw` | Preserve list subheadings, messages, and the examples with single or multiple column-name sets. |
| `vignettes/OtherPackagesGallery.Rnw` | Reproduce the `zoo` and `survival` examples. |
| `vignettes/margintable.Rnw` | Choose and verify a Word layout for a narrow margin table. |

The acceptance target is six Word companions that retain the examples, data,
labels, and formatting intent. Use native Word equivalents for format-specific
features and check pagination and placement in desktop Word.
