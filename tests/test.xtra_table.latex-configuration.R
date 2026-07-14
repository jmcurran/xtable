library(xtable)

rowEnd = " \\\\"
data = data.frame(name = c("A", "B"), value = c(1, 2))
base = xtra_table(data) |> format_digits(c(0, 0))

stopifnot(identical(render_html(base), render_html(base |> set_latex_floating(FALSE))))
stopifnot(identical(base$renderers$latex, list()))

nonFloating = base |>
  set_latex_floating(FALSE) |>
  set_latex_alignment("|l|r|r|") |>
  set_latex_table_commands("\\small")
expectedNonFloating = paste(c(
  "\\begingroup",
  "\\small",
  "\\begin{tabular}{|l|r|r|}",
  "  \\hline",
  paste0("   & name & value", rowEnd),
  "  \\hline",
  paste0("  1 & A & 1", rowEnd),
  paste0("  2 & B & 2", rowEnd),
  "  \\hline",
  "\\end{tabular}",
  "\\endgroup"
), collapse = "\n")
stopifnot(identical(unclass(render_latex(nonFloating)), expectedNonFloating))

floating = base |>
  set_caption("Example") |>
  set_label("tab:example") |>
  set_latex_floating_environment("table") |>
  set_latex_placement("ht") |>
  set_latex_environments(c("center", "small")) |>
  set_latex_caption_position("top")

stopifnot(
  identical(floating$table$caption, "Example"),
  identical(floating$table$label, "tab:example"),
  identical(floating$renderers$latex$floatingEnvironment, "table"),
  identical(floating$renderers$latex$tablePlacement, "ht"),
  identical(floating$renderers$latex$environments, c("center", "small")),
  identical(floating$renderers$latex$captionPosition, "top")
)


captureError = function(expr) tryCatch({force(expr); NULL}, error=function(e) conditionMessage(e))
captionPositionError = captureError(set_latex_caption_position(base, "middle"))
stopifnot(
  identical(captureError(set_latex_floating(base, NA)), "floating must be a single non-missing logical value."),
  identical(captureError(set_latex_placement(base, "x")), "placement must be NULL or contain only h, t, b, p, and !."),
  grepl("should be one of", captionPositionError, fixed = TRUE),
  grepl("bottom", captionPositionError, fixed = TRUE),
  grepl("top", captionPositionError, fixed = TRUE)
)


scopedFloating = base |>
  set_caption("Scoped command") |>
  set_latex_table_commands("\\setlength{\\tabcolsep}{12pt}")
scopedFloatingLines = strsplit(
  unclass(render_latex(scopedFloating)),
  "\n",
  fixed = TRUE
)[[1L]]
commandIndex = match("\\setlength{\\tabcolsep}{12pt}", scopedFloatingLines)
beginGroupIndex = match("\\begingroup", scopedFloatingLines)
endGroupIndex = match("\\endgroup", scopedFloatingLines)
endFloatIndex = match("\\end{table}", scopedFloatingLines)
stopifnot(
  identical(beginGroupIndex, commandIndex - 1L),
  endGroupIndex > commandIndex,
  endGroupIndex < endFloatIndex
)
