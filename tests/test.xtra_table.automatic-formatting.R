### Focused tests for Stage 18.7 automatic formatting

library(xtable)

dat = mtcars[1:3, 1:6]
base = xtra_table(dat)
automatic = base |>
  set_alignment() |>
  format_digits() |>
  set_display()

stopifnot(
  identical(
    automatic$format$alignment,
    unname(c(l = "left", c = "center", r = "right")[xalign(dat, pad = FALSE)])
  ),
  identical(automatic$format$digits, as.integer(xdigits(dat, pad = FALSE))),
  identical(
    automatic$format$display,
    unname(c(s = "string", d = "integer", f = "fixed",
             e = "exponential", g = "general")[xdisplay(dat, pad = FALSE)])
  )
)

stopifnot(
  identical(set_alignment(base, "r")$format$alignment, rep("right", 6)),
  identical(set_alignment(base, "rrrrrr")$format$alignment, rep("right", 6)),
  identical(set_alignment(base, "*{6}{r}")$format$alignment, rep("right", 6)),
  identical(set_display(base, "f")$format$display, rep("fixed", 6)),
  identical(set_display(base, "ffffff")$format$display, rep("fixed", 6)),
  identical(set_display(base, "*{6}{f}")$format$display, rep("fixed", 6))
)

captureError = function(expr) {
  tryCatch({ force(expr); NULL }, error = function(e) conditionMessage(e))
}

stopifnot(
  grepl("one value per data column", captureError(set_alignment(base, "rr")), fixed = TRUE),
  grepl("unsupported specification", captureError(set_alignment(base, "r{6}")), fixed = TRUE),
  grepl("one value per data column", captureError(set_display(base, "ff")), fixed = TRUE)
)
