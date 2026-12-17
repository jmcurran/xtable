# xtra_table DOCX gallery coverage

Reference: `vignettes/xtraTableGallery.Rnw`. Word source: `tools/xtraTableDocxGallery.Rmd`.

R example chunks: **16 matched, 4 adapted, 44 pending**. Setup chunks are excluded.

Matched means the parsed R expressions are identical to the reference.
The setup random seed is checked separately. Word console summaries use a narrower line width.
It does not establish visual parity; native-table output and Word layout are checked separately.

Regenerate with `Rscript --vanilla tools/check-docx-gallery-reference.R --report`.

| Reference chunk | Section | Status | Adaptation |
| --- | --- | --- | --- |
| `e01` | Introduction | Adapted | detect the document target instead of forcing LaTeX. |
| `e02` | Gallery / Data frame | Matched |  |
| `e03` | Gallery / Matrix | Matched |  |
| `e04` | Gallery / aov | Matched |  |
| `e05` | Gallery / lm | Matched |  |
| `e06` | Gallery / lm / Anova table (one model) | Matched |  |
| `e07` | Gallery / lm / Anova table (two models) | Matched |  |
| `e08` | Gallery / lm / Anova list | Matched |  |
| `e09` | Gallery / lm / Anova list | Matched |  |
| `e10` | Gallery / glm | Matched |  |
| `e11` | Gallery / glm / Analysis of deviance | Matched |  |
| `e12` | Gallery / prcomp | Matched |  |
| `e13` | Gallery / prcomp | Matched |  |
| `e14` | Gallery / Time series | Matched |  |
| `e15` | Gallery / Flat tables | Matched |  |
| `e16` | Gallery / Flat tables | Adapted | display the native Word object instead of LaTeX source and use a plain heading separator. |
| `e17` | Gallery / Flat tables | Matched |  |
| `e18` | Gallery / Flat tables | Matched |  |
| `e19` | Gallery / Flat tables | Adapted | replace the LaTeX mathematical heading separator with a literal vertical separator. |
| `e20` | Gallery / Flat tables | Adapted | replace LaTeX label markup and sanitizers with native Word italics, emphasis, and rotation of formatted label cells. |
| `e21` | Automatic formatting / Suggest alignment, digits, and display | Pending |  |
| `e22` | Automatic formatting / Suggest alignment, digits, and display | Pending |  |
| `e23` | Automatic formatting / Shorthand notation | Pending |  |
| `e25` | Automatic formatting / Math-Style Exponents | Pending |  |
| `e25-ensuremath` | Automatic formatting / Math-Style Exponents | Pending |  |
| `e25-utf8-code` | Automatic formatting / Math-Style Exponents | Pending |  |
| `e25-utf8-output` | Automatic formatting / Math-Style Exponents | Pending |  |
| `e26` | Sanitization | Pending |  |
| `e27` | Sanitization | Pending |  |
| `e28` | Sanitization | Pending |  |
| `e29` | Sanitization | Pending |  |
| `e30` | Sanitization / Markup in tables | Pending |  |
| `e31` | Sanitization / Markup in tables | Pending |  |
| `e32a` | Format examples / Adding a centering environment | Pending |  |
| `e32b` | Format examples / Adding a centering environment | Pending |  |
| `e33` | Format examples / Column alignment | Pending |  |
| `e34` | Format examples / Column alignment / Left aligned strings with column lines | Pending |  |
| `e35` | Format examples / Column alignment / Fixed width columns | Pending |  |
| `e36` | Format examples / Number of digits | Pending |  |
| `e37` | Format examples / Number of digits | Pending |  |
| `e38` | Format examples / Number of digits | Pending |  |
| `e39` | Format examples / Suppress row/column names / Suppress row names | Pending |  |
| `e40` | Format examples / Suppress row/column names / Suppress row names | Pending |  |
| `e42` | Format examples / Suppress row/column names / Suppress column names | Pending |  |
| `e43` | Format examples / Suppress row/column names / Suppress column names | Pending |  |
| `e44` | Format examples / Suppress row/column names / Suppress row and column names | Pending |  |
| `e45` | Format examples / Rotate row/column names | Pending |  |
| `e46` | Format examples / Horizontal lines / Line locations | Pending |  |
| `e48` | Format examples / Horizontal lines / Line styles | Pending |  |
| `e49` | Format examples / Table level commands | Pending |  |
| `e50` | Format examples / Table level commands | Pending |  |
| `e51` | Format examples / Long tables | Pending |  |
| `e52` | Format examples / Long tables | Pending |  |
| `e53` | Format examples / Structured heading rows | Pending |  |
| `e54` | Format examples / Structured heading rows | Pending |  |
| `e55` | Format examples / Structured heading rows | Pending |  |
| `e56` | Format examples / Sideways tables | Pending |  |
| `e57` | Format examples / Rescaled tables | Pending |  |
| `e58` | Format examples / Aligning fixed width columns | Pending |  |
| `e59` | Format examples / Table width | Pending |  |
| `e61` | Format examples / Using \texttt{glue} to create captions | Pending |  |
| `e62` | Suppressing printing | Pending |  |
| `e63` | Suppressing printing | Pending |  |
| `e64` | Session information | Pending |  |
