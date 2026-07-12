library(xtable)

data = data.frame(A = 1:2, B = 3:4)

longtable = xtra_table(data) |>
  set_caption("Long table") |>
  set_latex_tabular_environment("longtable") |>
  set_latex_longtable_continuation()
longtableOutput = render_latex(longtable)
expectedLongtable = paste(
  "\\begin{longtable}{lrr}",
  "  \\hline",
  paste0("   & A & B ", "\\\\"),
  "  \\hline",
  "\\endhead",
  "  \\hline",
  paste0(
    "  \\multicolumn{3}{l}{\\footnotesize Continued on next page} ",
    "\\\\"
  ),
  "\\endfoot",
  "\\endlastfoot",
  paste0("  1 & 1 & 3 ", "\\\\"),
  paste0("  2 & 2 & 4 ", "\\\\"),
  "  \\hline",
  paste0("\\caption{Long table} ", "\\\\"),
  "\\end{longtable}",
  sep = "\n"
)
stopifnot(
  inherits(longtableOutput, "xtra_table_latex"),
  identical(unclass(longtableOutput), expectedLongtable)
)

topLongtable = longtable |>
  set_latex_caption_position("top") |>
  set_label("tab:long")
topLongtableOutput = render_latex(topLongtable)
stopifnot(
  grepl(
    paste0(
      "\\begin{longtable}{lrr}\n\\caption{Long table} ",
      "\\\\",
      "\n\\label{tab:long}"
    ),
    topLongtableOutput,
    fixed = TRUE
  ),
  endsWith(topLongtableOutput, "\\end{longtable}")
)

sideways = xtra_table(data) |>
  set_caption("Sideways") |>
  set_latex_floating_environment("sidewaystable")
stopifnot(
  startsWith(render_latex(sideways), "\\begin{sidewaystable}")
)

scaled = xtra_table(data) |>
  set_latex_floating(FALSE) |>
  set_latex_scalebox(0.7)
scaledOutput = render_latex(scaled)
stopifnot(
  startsWith(scaledOutput, "\\scalebox{0.7}{"),
  endsWith(scaledOutput, "}")
)

widthTable = xtra_table(data) |>
  set_latex_alignment("|l|X|X|") |>
  set_latex_tabular_environment("tabularx") |>
  set_latex_width("\\textwidth")
stopifnot(
  grepl("\\begin{tabularx}{\\textwidth}{|l|X|X|}", render_latex(widthTable), fixed = TRUE)
)

captured = print_xtra_table(xtra_table(data), printResults = FALSE)
stopifnot(identical(captured, render_latex(xtra_table(data))))

file = tempfile(fileext = ".tex")
written = write_xtra_table(xtra_table(data), file)
stopifnot(file.exists(written), identical(readLines(file, warn = FALSE), strsplit(render_latex(xtra_table(data)), "\n", fixed = TRUE)[[1]]))

latexObject = as_latex(xtra_table(data))
stopifnot(inherits(latexObject, "Latex"), is.character(latexObject))

captureError = function(expr) tryCatch({ force(expr); NULL }, error = function(e) conditionMessage(e))
stopifnot(
  identical(captureError(set_latex_scalebox(xtra_table(data), 0)), "scale must be NULL or a single positive finite number."),
  identical(captureError(set_latex_width(xtra_table(data), "")), "width must be NULL or a single non-empty character value."),
  identical(captureError(print_xtra_table(xtra_table(data), printResults = NA)), "printResults must be a single non-missing logical value.")
)
