# Stage 18.3: parallel gallery build and validation

## Goal

Complete the parallel gallery sequence by building
`vignettes/xtraTableGallery.Rnw`, reviewing the LaTeX log, visually inspecting
the generated PDF, and recording whether the Stage 17--18 sequence is ready to
finish.

## Change boundary

Stage 18.3 is a validation and completion stage. It does not add public API or
change production R code. The Stage 18.2 vignette remains the implementation
under review.

The stage runner:

1. runs the complete script-style test suite against the working package;
2. runs the Stage 18.2 coverage check;
3. runs the Stage 18.3 completion check;
4. runs the strict no-vignettes package check;
5. builds both `xtableGallery.Rnw` and `xtraTableGallery.Rnw` in an isolated
   temporary directory;
6. rejects LaTeX errors, undefined controls, fatal stops, and unresolved
   references in either build;
7. copies both PDFs, both LaTeX logs, both TeX sources, a comparison README,
   and a build summary to `~/Downloads/xtable-stage18.3-visual-review`;
8. requires side-by-side visual comparison of the original and parallel
   galleries;
9. requires explicit `--visual-review-passed` confirmation before archive
   creation and commit; and
10. removes generated package-tree output before completion.

## Visual review checklist

Open `xtableGallery.pdf` and `xtraTableGallery.pdf` side by side. Review corresponding sections and confirm that:

- the parallel title page and table of contents are readable and correspond sensibly to the original;
- all headings appear in the same intended order as the original;
- ordinary, model, flat-table, and time-series examples preserve the original explanatory purpose and render legibly;
- sanitisation and raw-markup examples show their intended characters;
- rotated names, booktabs rules, and grouped headings are positioned correctly;
- longtable continuation material appears on the expected pages;
- the sideways table is rotated and not clipped;
- scaled and fixed-width tables remain readable;
- the tabularx example fits the text width;
- captions and labels do not collide with table content;
- every audited original example has either a visible parallel rendering or an explicit historical-only explanation;
- no table is silently missing; and
- the final session information is present.

The confirmation flag records only that this manual review was performed. It
does not bypass automated checks: the runner rebuilds and revalidates the
vignette before committing.

## Completion assessment

The Stage 17 API and Stage 18 gallery documentation are complete once the
runner passes with explicit visual-review confirmation. No further xtra-table
gallery stage is planned. The next action should be the separate stacked-branch
finish, tag, and merge workflow rather than another implementation stage.

## Commit message

```text
Validate parallel xtra table gallery
```
