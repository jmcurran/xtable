# Stage 21.1: structured table-level notes

## Goal

Add a narrow renderer-independent interface for ordered table-level notes beneath an `xtra_table` without introducing cell references, automatic markers, raw renderer content, or page-aware longtable footers.

## Change boundary

Stage 21.1 adds:

- semantic note records in `x$table$notes`;
- `add_table_note(x, text, marker = NULL)`;
- ordered, optional user-supplied markers;
- safely sanitised LaTeX note output beneath ordinary tables and once beneath `longtable`;
- structured HTML note output associated with the table through a wrapper; and
- focused object, validation, exact-output, escaping, and longtable tests.

Above-table notes, cell-linked footnotes, automatic marker allocation, repeated references, raw LaTeX or HTML, styling verbs, and page-aware longtable notes remain outside this stage.

## Compatibility

Objects without notes render exactly as before. Existing renderer settings, captions, labels, headings, rules, formatting, sanitisation, escaping, and printing behaviour remain unchanged.

## Representation

Each note is stored as an ordered record containing `text`, `marker`, and the reserved semantic position `"below"`. The position is stored now so that a later stage can investigate above-table notes without changing the representation introduced here.
