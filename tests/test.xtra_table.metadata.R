### Tests for the first xtra_table metadata verbs

library(xtable)

sourceData = data.frame(
  term = c("Intercept", "Slope"),
  estimate = c(1.25, 0.75)
)

original = xtra_table(sourceData)
configured = original |>
  set_caption("Regression results") |>
  set_label("regression-results")

stopifnot(
  identical(class(configured), "xtra_table"),
  identical(configured$table$caption, "Regression results"),
  identical(configured$table$label, "regression-results"),
  identical(configured$data, original$data),
  identical(configured$format, original$format),
  identical(configured$renderers, original$renderers)
)

stopifnot(
  is.null(original$table$caption),
  is.null(original$table$label)
)

reconfigured = configured |>
  set_caption("Updated results") |>
  set_label("updated-results")

stopifnot(
  identical(reconfigured$table$caption, "Updated results"),
  identical(reconfigured$table$label, "updated-results"),
  identical(configured$table$caption, "Regression results"),
  identical(configured$table$label, "regression-results")
)

cleared = reconfigured |>
  set_caption(NULL) |>
  set_label(NULL)

stopifnot(
  is.null(cleared$table$caption),
  is.null(cleared$table$label),
  identical(class(cleared), "xtra_table")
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

invalidCaptionValues = list(1, TRUE, character(), c("a", "b"), NA_character_)
captionErrors = vapply(
  invalidCaptionValues,
  function(value) {
    captureError(set_caption(original, value))
  },
  character(1)
)

stopifnot(
  all(
    captionErrors ==
      "caption must be NULL or a non-missing character value."
  )
)

invalidLabelValues = list(1, TRUE, character(), c("a", "b"), NA_character_)
labelErrors = vapply(
  invalidLabelValues,
  function(value) {
    captureError(set_label(original, value))
  },
  character(1)
)

stopifnot(
  all(
    labelErrors ==
      "label must be NULL or a non-missing character value."
  )
)

stopifnot(
  identical(
    captureError(set_caption(data.frame(a = 1), "caption")),
    "x must be an xtra_table object."
  ),
  identical(
    captureError(set_label(list(), "label")),
    "x must be an xtra_table object."
  )
)

malformed = original
malformed$table$includeRowNames = NA

stopifnot(
  identical(
    captureError(set_caption(malformed, "caption")),
    "x is not a valid xtra_table object."
  ),
  identical(
    captureError(set_label(malformed, "label")),
    "x is not a valid xtra_table object."
  )
)
