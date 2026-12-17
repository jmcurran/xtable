# Stage 18.6 gallery parity completion

## Maintenance problem

The rendered parallel gallery was substantially closer to the historical gallery after Stage 18.5, but three visible parity gaps remained:

- the historical `aovlist` example printed the fitted object, its class, and its summary before rendering the table, while the parallel gallery omitted that diagnostic output;
- the flat-table section omitted the displayed LaTeX source and failed to rebuild the styled example after applying the italic `six` factor label; and
- the automatically mathematical `Pr(>Chi)` heading rendered `Chi` as an italic mathematical identifier rather than an upright test label.

## Change boundary

Stage 18.6 changes only the parallel gallery, the selective statistical-heading formatter, and focused tests. It does not alter the legacy `xtable()` or `print.xtable()` interfaces, flat-table source conversion, renderer defaults, or ordinary user-supplied headings.

## Result

The parallel gallery now:

- shows the same fitted-object, class, and summary output used by the historical `aovlist` example;
- displays the LaTeX generated for the compact booktabs flat table;
- retains the basic, column-compact, compact-booktabs, and styled flat-table examples in the historical order with matching explanatory text; and
- reconstructs the styled flat table after replacing the `six` factor label with LaTeX emphasis.

Selective mathematical headings continue to use `\\Pr(...)`, with the `Chi` test label rendered upright as `\\mathrm{Chi}`. The existing selective treatment of `F`, `t`, and `z` headings remains unchanged.

## Focused protection

The Stage 18.6 checks verify the restored gallery statements and the upright `Chi` rendering. The flat-table test verifies that the styled factor label survives into rendered LaTeX. The complete existing script-style suite and strict no-vignettes development check remain required by the runner.
