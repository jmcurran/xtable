# Stage 19.7.2: Math command escaping repair

## Failure

The Stage 19.7.1 script test failed because the HTML math sanitiser used
`gsub()` replacement strings to insert `\\lt{}`, `\\gt{}`, and `\\&`.
Replacement-string processing interpreted the inserted backslashes again, so
the intended TeX commands were not reliably preserved in the rendered HTML.

## Repair

The sanitiser now processes complete inline-math fragments character by
character. It converts:

- `<` to `\\lt{}`;
- `>` to `\\gt{}`; and
- an unescaped `&` to `\\&`.

An already escaped `\\&` remains unchanged. Ordinary non-mathematical text
continues through the existing HTML escaper.

## Scope

This repair changes only the internal math sanitisation implementation and its
packaging. The public Stage 19.7 API and intended HTML output are unchanged.
