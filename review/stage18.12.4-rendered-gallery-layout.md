# Stage 18.12.4: rendered gallery layout

## Purpose

Stage 18.12.4 repairs layout defects found by comparing the original and
parallel gallery PDFs page by page. It changes vignette sources, installed
vignette artefacts, and focused source checks only. No production code or
public API is changed.

## Float placement

The forced page break before Section 5 is removed. The two floating examples
in Section 5.1 are instead followed by a local `\FloatBarrier`, supplied by the
`placeins` package. This keeps each table after its creating code while avoiding
an unrelated break before the section heading.

## Width repairs

Both longtable examples inherit table-scoped
`\footnotesize\setlength{\tabcolsep}{4pt}` commands from `bigTable`. This
reduces font size and inter-column padding without attempting to scale a
multipage `longtable`.

The generated LaTeX example in Section 2.8 inserts display-only line breaks
after alignment separators. The accompanying prose states that renderer output
is unchanged. Final session information is captured and wrapped to 76 columns,
retaining all details while keeping long BLAS and LAPACK paths inside the text
block.

## Code and prose formatting

The crowded constructors for `money`, `fixedData`, and `widthData` are expanded
to one argument or column per line. Literal LaTeX commands in prose now use
`\textbackslash{}` so the leading backslash is typeset rather than interpreted
as a line break.

## Focused validation

`tests/test.xtra_table.gallery-layout.R` and
`tools/check-stage18-12-4-gallery-layout.R` protect the float barrier,
longtable compression, display-only wrapping, expanded constructors, literal
command markup, and synchronisation of the source and installed vignette.
Existing Stage 18.11 explanatory checks are updated to expect the repaired
float strategy and literal-command markup.
