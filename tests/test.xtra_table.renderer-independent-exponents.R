### Renderer-independent exponent formatting

library(xtable)

captureError = function(expression) {
  tryCatch(
    expression,
    error = function(condition) conditionMessage(condition)
  )
}

exponents = xtra_table(data.frame(value = c(1.2e-5, 3.4e6))) |>
  set_display("exponential") |>
  format_digits(1)

shared = set_math_style_exponents(exponents, "UTF-8")
latexSpecific = set_latex_math_style_exponents(exponents, "UTF-8")
htmlSpecific = set_html_math_style_exponents(exponents, "UTF-8")

stopifnot(identical(
  shared$renderers$latex$mathStyleExponents,
  "UTF-8"
))
stopifnot(identical(
  shared$renderers$html$mathStyleExponents,
  "UTF-8"
))
stopifnot(identical(
  unclass(render_latex(shared)),
  unclass(render_latex(latexSpecific))
))
stopifnot(identical(
  unclass(render_html(shared)),
  unclass(render_html(htmlSpecific))
))

latexFirst = unclass(render_latex(shared))
htmlSecond = unclass(render_html(shared))
htmlFirst = unclass(render_html(shared))
latexSecond = unclass(render_latex(shared))

stopifnot(identical(latexFirst, latexSecond))
stopifnot(identical(htmlFirst, htmlSecond))

sharedOff = set_math_style_exponents(shared, "off")
stopifnot(identical(sharedOff$renderers$latex$mathStyleExponents, "off"))
stopifnot(identical(sharedOff$renderers$html$mathStyleExponents, "off"))

sharedError = captureError(set_math_style_exponents(exponents, "inline"))
stopifnot(grepl("off", sharedError, fixed = TRUE))
stopifnot(grepl("UTF-8", sharedError, fixed = TRUE))

stopifnot(identical(
  set_latex_math_style_exponents(exponents, "inline")$renderers$latex$mathStyleExponents,
  "inline"
))
stopifnot(identical(
  set_latex_math_style_exponents(exponents, "ensuremath")$renderers$latex$mathStyleExponents,
  "ensuremath"
))
