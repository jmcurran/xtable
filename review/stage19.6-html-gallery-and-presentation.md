# Stage 19.6: HTML gallery corrections and presentation hooks

## Problem

Visual inspection of the Stage 19.5 gallery found that the matrix example was
actually another data frame, important formatting controls were not shown,
vertical rules and CSS overrides were absent, and HTML-sensitive characters
inside MathJax-delimited cells rendered as entity text.

## Change boundary

Stage 19.6 corrects and expands the HTML gallery, adds HTML-specific UTF-8
exponent conversion, and exposes stable CSS classes for non-default horizontal
rule positions and styles. It does not add raw HTML, a sanitiser bypass, or a
MathJax-aware escaping policy.

## Gallery improvements

The revised gallery now contains:

- a genuine matrix example;
- separate alignment and digit-control examples;
- automatic UTF-8 exponent formatting;
- vertical rules implemented through a table class and document CSS;
- configurable horizontal-rule thickness and style through CSS;
- a custom-CSS section using `set_html_table_attributes(class = ...)`;
- a corrected account of mathematical content; and
- an explicit demonstration of the `<`, `>`, and `&` MathJax escaping failure.

## API decision

No additional custom-CSS function is introduced. The existing structured
`class` and `style` attributes already provide the table-level hook, while CSS
rules properly remain document-level presentation.

The new `set_html_math_style_exponents()` function supports `"off"` and
`"UTF-8"`. UTF-8 superscripts avoid the confirmed MathJax/entity interaction.

## Renderer changes

For non-default horizontal-rule configurations, `render_html()` adds stable
classes:

- `xtra-rule-top`;
- `xtra-rule-heading-bottom`;
- `xtra-rule-after`; and
- `xtra-rules-booktabs` when the configured style is `"booktabs"`.

Default HTML output remains unchanged.

## Deferred issue

Safe support for raw mathematical expressions containing HTML-sensitive
characters requires a separately designed sanitisation policy. Stage 19.6
records the limitation rather than adding an unsafe bypass.
