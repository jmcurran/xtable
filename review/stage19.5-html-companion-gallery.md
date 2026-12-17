# Stage 19.5: HTML companion gallery

## Starting point

Stage 19.4 completed structured HTML table attributes on branch
`stage-19-html-context-characterisation`, with validation of zero errors,
zero warnings, and zero notes.

The historical HTML renderer remains unchanged throughout Stage 19. The
`xtra_table` renderer already provides semantic table sections and headings,
`scope` attributes, CSS-based alignment, escaped content, captions, labels,
and structured opening-table attributes.

## Maintenance problem

The existing `xtra_table` gallery is a LaTeX vignette. There is no compact
HTML document showing which representative examples already work, which need
HTML-specific treatment, and which are inherently tied to LaTeX.

Mathematics is especially uncertain. HTML escaping preserves MathJax
delimiters and backslashes at the string level, while characters such as `<`,
`>`, and `&` are escaped for safe HTML. Generated source alone therefore does
not establish whether MathJax successfully processes mathematical headings
and cells in the rendered document.

## Stage goal

Create a compact HTML companion gallery as a feasibility and shortcomings
audit. It is not intended to become a complete HTML equivalent of the LaTeX
gallery in one stage.

The gallery will:

- demonstrate the existing HTML renderer;
- render a representative subset of the existing gallery;
- enable MathJax;
- explicitly test mathematical headings and mathematical cell contents;
- distinguish source preservation from browser-side rendering; and
- record unsupported or intentionally LaTeX-only features.

## Change boundary

This is a documentation and characterisation stage. It adds:

- `vignettes/xtraTableHtmlGallery.Rmd`;
- `rmarkdown` to `DESCRIPTION` `Suggests`;
- a focused source-level gallery audit; and
- this review record.

No production files under `R/` are changed. The stage does not add HTML
sanitiser configuration, raw cell markup, MathJax-aware escaping, automatic
mathematical-heading conversion, new styling infrastructure, responsive
wrappers, or HTML substitutes for LaTeX-only features.

## Gallery coverage

The companion gallery includes:

- ordinary document mathematics;
- basic data-frame and matrix-like tables;
- fitted-model output;
- alignment, digits, display, and missing-value formatting;
- row- and column-name inclusion choices;
- captions, labels, and structured HTML table attributes;
- semantic structured headings before and after column names;
- escaping of ordinary HTML-sensitive text;
- mathematical column headings;
- mathematical spanning headings; and
- mathematical table-cell contents containing `<`, `>`, and `&`.

For each mathematical table category, the gallery presents both the rendered
table and generated HTML source. This allows delimiter preservation to be
assessed separately from MathJax's browser-side result.

## Feasibility classifications

### Works directly in HTML

The current renderer supports basic tables, ordinary formatting, semantic row
and column headings, captions, labels as HTML ids, CSS alignment, structured
opening-table attributes, and safe ordinary-text escaping.

### Requires HTML-specific treatment or further characterisation

Mathematical headings and cells require observation in a rendered
MathJax-enabled document. Cross-references, presentation styles, width
management, rotation, and responsive behaviour also need HTML-specific
policies rather than direct translations of LaTeX controls.

### Intentionally LaTeX-only

The audit records these as outside the current HTML interface:

- floating placement;
- longtable pagination and continuation headings;
- sideways tables;
- scaling and rescaling;
- fixed-width LaTeX column specifications;
- LaTeX environments;
- raw table-level LaTeX commands;
- rule styles such as `booktabs`;
- LaTeX-specific name rotation;
- LaTeX sanitiser overrides; and
- automatic LaTeX math-style exponent conversion.

## Testing and validation

The focused source audit protects the presence of:

- the HTML vignette engine and MathJax configuration;
- ordinary document mathematics;
- mathematical headings and cells;
- HTML-sensitive mathematical examples;
- structured HTML attributes;
- generated-source displays; and
- explicit feasibility and LaTeX-only classifications.

The stage runner additionally renders the HTML vignette, checks for the
expected table and mathematical source markers, runs the complete script-style
test suite, and requires the established no-vignettes package check to finish
with exactly zero errors, warnings, and notes.

## Possible later stages

Findings may justify separate focused stages for:

1. an explicit HTML mathematical-content policy;
2. HTML presentation of statistical headings;
3. optional gallery-only CSS; or
4. selected HTML equivalents for individual LaTeX concepts.

Stage 19.5 does not implement those improvements.
