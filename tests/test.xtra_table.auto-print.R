### xtra_table auto-print and mathematical-heading tests

library(xtable)

data = data.frame(value = 1:2)
table = xtra_table(data)

oldOutput = getOption("xtra_table.output")
oldFloating = getOption("xtra_table.floating")
on.exit(options(
  xtra_table.output = oldOutput,
  xtra_table.floating = oldFloating
), add = TRUE)

options(xtra_table.floating = FALSE)

options(xtra_table.output = "latex")
latexOutput = capture.output(returnedLatex <- print(table))
stopifnot(
  identical(paste(latexOutput, collapse = "\n"), unclass(render_latex(table))),
  identical(returnedLatex, table)
)

options(xtra_table.output = "html")
htmlOutput = capture.output(returnedHtml <- print(table))
stopifnot(
  identical(paste(htmlOutput, collapse = "\n"), unclass(render_html(table))),
  identical(returnedHtml, table)
)

options(xtra_table.output = NULL)
defaultOutput = capture.output(returnedDefault <- print(table))
stopifnot(
  identical(paste(defaultOutput, collapse = "\n"), unclass(render_latex(table))),
  identical(returnedDefault, table)
)

overrideOutput = capture.output(returnedOverride <- print(table, format = "html"))
stopifnot(
  identical(paste(overrideOutput, collapse = "\n"), unclass(render_html(table))),
  identical(returnedOverride, table)
)

fitLm = lm(mpg ~ wt, data = mtcars)
lmLatex = unclass(render_latex(xtra_table(fitLm)))
stopifnot(grepl("\\$\\\\Pr\\(>\\|t\\|\\)\\$", lmLatex))

fitGlm = glm(am ~ wt, data = mtcars, family = binomial)
glmLatex = unclass(render_latex(xtra_table(fitGlm)))
stopifnot(grepl("\\$\\\\Pr\\(>\\|z\\|\\)\\$", glmLatex))

fitAov = aov(mpg ~ factor(cyl), data = mtcars)
aovLatex = unclass(render_latex(xtra_table(fitAov)))
stopifnot(grepl("\\$\\\\Pr\\(>F\\)\\$", aovLatex))

ordinary = xtra_table(data.frame("Pr(>F)" = 1, check.names = FALSE))
ordinaryLatex = unclass(render_latex(ordinary))
stopifnot(
  grepl("Pr($>$F)", ordinaryLatex, fixed = TRUE),
  !grepl("Pr(>F)", ordinaryLatex, fixed = TRUE),
  !grepl("$\\Pr(>F)$", ordinaryLatex, fixed = TRUE)
)

fitChi = glm(am ~ wt, data = mtcars, family = binomial)
chiTable = xtra_table(anova(fitChi, test = "Chisq"))
chiLatex = unclass(render_latex(chiTable))
stopifnot(
  grepl("$\\Pr(>\\mathrm{Chi})$", chiLatex, fixed = TRUE),
  !grepl("$\\Pr(>Chi)$", chiLatex, fixed = TRUE)
)
