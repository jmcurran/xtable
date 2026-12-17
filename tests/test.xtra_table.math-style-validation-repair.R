library(xtable)

captureError = function(expr) {
  tryCatch({
    force(expr)
    NULL
  }, error = function(e) conditionMessage(e))
}

exponents = xtra_table(data.frame(value = c(5e5, 8e-24)))

expectedError = paste0(
  "style must be a single non-missing logical value or supported style name."
)

stopifnot(
  identical(
    captureError(set_latex_math_style_exponents(exponents, "dollar")),
    expectedError
  ),
  identical(
    captureError(set_latex_math_style_exponents(exponents, "unsupported")),
    expectedError
  ),
  identical(
    captureError(set_latex_math_style_exponents(exponents, c("inline", "UTF-8"))),
    expectedError
  ),
  identical(
    captureError(set_latex_math_style_exponents(exponents, NA_character_)),
    expectedError
  )
)
