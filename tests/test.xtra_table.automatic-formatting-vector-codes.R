### Focused tests for Stage 18.7.4 automatic-formatting vector codes

library(xtable)

dat = mtcars[1:3, 1:6]
base = xtra_table(dat)

explicit = base |>
  set_alignment(xalign(dat, pad = FALSE)) |>
  format_digits(xdigits(dat, pad = FALSE)) |>
  set_display(xdisplay(dat, pad = FALSE))

automatic = base |>
  set_alignment() |>
  format_digits() |>
  set_display()

stopifnot(
  identical(explicit$format$alignment, automatic$format$alignment),
  identical(explicit$format$digits, automatic$format$digits),
  identical(explicit$format$display, automatic$format$display),
  identical(
    set_alignment(base, c("l", "r", "r", "r", "r", "r"))$format$alignment,
    c("left", rep("right", 5))
  ),
  identical(
    set_display(base, c("s", "f", "f", "f", "f", "f"))$format$display,
    c("string", rep("fixed", 5))
  )
)
