### Tests for the first xtra_table formatting verbs

library(xtable)

sourceData = data.frame(
  term = c("Intercept", "Slope"),
  estimate = c(1.25, 0.75)
)

original = xtra_table(sourceData)
configured = original |>
  set_alignment(c("left", "right")) |>
  format_digits(c(0, 2)) |>
  set_display(c("string", "fixed")) |>
  set_missing_value("NA")

stopifnot(
  identical(configured$format$alignment, c("left", "right")),
  identical(configured$format$digits, c(0L, 2L)),
  identical(configured$format$display, c("string", "fixed")),
  identical(configured$format$missingValue, "NA"),
  is.null(original$format$alignment),
  is.null(original$format$digits),
  is.null(original$format$display),
  identical(original$format$missingValue, "")
)

recycled = original |>
  set_alignment("center") |>
  format_digits(3) |>
  set_display("general")

stopifnot(
  identical(recycled$format$alignment, c("center", "center")),
  identical(recycled$format$digits, c(3L, 3L)),
  identical(recycled$format$display, c("general", "general"))
)

cleared = configured |>
  set_alignment(NULL) |>
  format_digits(NULL) |>
  set_display(NULL)

stopifnot(
  is.null(cleared$format$alignment),
  is.null(cleared$format$digits),
  is.null(cleared$format$display),
  identical(cleared$format$missingValue, "NA")
)

captureError = function(expr) {
  tryCatch(
    {
      force(expr)
      NULL
    },
    error = function(e) {
      conditionMessage(e)
    }
  )
}

stopifnot(
  identical(
    as.vector(
      set_alignment(original, c("left", "right", "center"))$format$alignment
    ),
    c("right", "center")
  ),
  identical(
    attr(
      set_alignment(original, c("left", "right", "center"))$format$alignment,
      "rowNameAlignment"
    ),
    "left"
  ),
  identical(
    captureError(format_digits(original, -1)),
    paste0(
      "digits must be NULL, a non-negative integer vector of length ",
      "one or the number of data columns, or a matrix matching the data."
    )
  ),
  identical(
    captureError(set_display(original, "currency")),
    paste0(
      "display must be NULL or a character vector of length one or the ",
      "number of data columns, containing only string, integer, fixed, ",
      "exponential, or general."
    )
  ),
  identical(
    captureError(set_missing_value(original, NA_character_)),
    "missingValue must be a non-missing character value."
  )
)

malformed = original
malformed$format$alignment = "left"

stopifnot(
  identical(
    captureError(set_missing_value(malformed, "NA")),
    "x is not a valid xtra_table object."
  )
)
