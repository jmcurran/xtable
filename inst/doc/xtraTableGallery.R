## ----setup, include=FALSE-----------------------------------------------------
library(knitr)
opts_chunk$set(fig.path = "figdir/fig", echo = TRUE)
set.seed(1234)


## ----e01, results='asis'------------------------------------------------------
library(xtable)
options(
  xtra_table.output = "latex",
  xtra_table.floating = FALSE
)


## ----e02, results='asis'------------------------------------------------------
data(tli)
xtra_table(tli[1:10, ])


## ----e03, results='asis'------------------------------------------------------
designMatrix = model.matrix(~ sex * grade, data = tli[1:10, ])
designTable = xtra_table(designMatrix) |>
  format_digits(0)
designTable


## ----e04, results='asis'------------------------------------------------------
fm1 = aov(tlimth ~ sex + ethnicty + grade + disadvg, data = tli)
xtra_table(fm1)


## ----e05, results='asis'------------------------------------------------------
fm2 = lm(tlimth ~ sex * ethnicty, data = tli)
xtra_table(fm2)


## ----e06, results='asis'------------------------------------------------------
xtra_table(anova(fm2))


## ----e07, results='asis'------------------------------------------------------
fm2b = lm(tlimth ~ ethnicty, data = tli)
xtra_table(anova(fm2b, fm2))


## ----e08----------------------------------------------------------------------
Block = gl(8, 4)
A = factor(rep(c(0, 1), 16))
B = factor(c(0,0,1,1,0,0,1,1,0,1,0,1,1,0,1,0,
             0,0,1,1,0,0,1,1,0,0,1,1,0,0,1,1))
C = factor(c(0,1,1,0,1,0,0,1,0,0,1,1,0,0,1,1,
             0,1,0,1,1,0,1,0,0,0,1,1,1,1,0,0))
Yield = c(101,373,398,291,312,106,265,450,106,306,324,449,272,89,407,338,
          87,324,279,471,323,128,423,334,131,103,445,437,324,361,302,272)
aovData = data.frame(Block, A, B, C, Yield)
oldContrasts = getOption("contrasts")
options(contrasts = c("contr.helmert", "contr.poly"))
fit = aov(Yield ~ A * B * C + Error(Block), data = aovData)
fit
class(fit)
summary(fit)
options(contrasts = oldContrasts)


## ----e09, results='asis'------------------------------------------------------
xtra_table(fit)


## ----e10, results='asis'------------------------------------------------------
fm3 = glm(disadvg ~ ethnicty * grade, data = tli, family = binomial)
xtra_table(fm3)


## ----e11, results='asis'------------------------------------------------------
xtra_table(anova(fm3))


## ----e12, results='asis'------------------------------------------------------
pr1 = prcomp(USArrests)
xtra_table(pr1)


## ----e13, results='asis'------------------------------------------------------
xtra_table(summary(pr1))


## ----e14, results='asis'------------------------------------------------------
tempTs = ts(cumsum(1 + round(rnorm(100), 0)),
            start = c(1954, 7), frequency = 12)
tempTable = xtra_table(tempTs) |>
  format_digits(0)
tempTable


## ----e15----------------------------------------------------------------------
data(mtcars)
mtcars$cyl = factor(mtcars$cyl, levels = c(4, 6, 8),
                    labels = c("four", "six", "eight"))
tbl = ftable(mtcars$cyl, mtcars$vs, mtcars$am, mtcars$gear,
             row.vars = c(2, 4),
             dnn = c("Cylinders", "V/S", "Transmission", "Gears"))
tbl


## ----e16----------------------------------------------------------------------
flatCompactSource = xtra_table(tbl, ftableMethod = "compact") |>
  set_horizontal_rules(c(-1, 0, nrow(tbl)), style = "booktabs")
flatCompactLatex = render_latex(flatCompactSource)
flatCompactDisplay = gsub(
  " & ",
  " &\n  ",
  flatCompactLatex,
  fixed = TRUE
)
cat(flatCompactDisplay, sep = "\n")


## ----e17, results='asis'------------------------------------------------------
xtra_table(tbl, ftableMethod = "non.compact")


## ----e18, results='asis'------------------------------------------------------
flatColumnCompact = xtra_table(tbl, ftableMethod = "col.compact") |>
  set_name_rotation(rowNames = TRUE)
flatColumnCompact


## ----e19, results='asis'------------------------------------------------------
flatCompact = xtra_table(tbl, ftableMethod = "compact") |>
  set_horizontal_rules(c(-1, 0, nrow(tbl)),
                       style = "booktabs")
flatCompact


## ----e20, results='asis'------------------------------------------------------
italic = function(x) {
  paste0("{\\emph{", x, "}}")
}
mtcars$cyl = factor(mtcars$cyl, levels = c("four", "six", "eight"),
                    labels = c("four", italic("six"), "eight"))
large = function(x) {
  paste0("{\\\\Large ", x, "}")
}
bold = function(x) {
  paste0("{\\\\bfseries ", x, "}")
}
tbl = ftable(mtcars$cyl, mtcars$vs, mtcars$am, mtcars$gear,
             row.vars = c(2, 4),
             dnn = c("Cylinders", "V/S", "Transmission", "Gears"))
flatStyled = xtra_table(tbl, ftableMethod = "row.compact") |>
  set_latex_sanitizers(text = identity,
                       rowNames = large,
                       columnNames = bold) |>
  set_name_rotation(rowNames = TRUE, columnNames = TRUE)
flatStyled


## ----e21, results='asis'------------------------------------------------------
data(mtcars)
dat = mtcars[1:3, 1:6]
xtra_table(dat)


## ----e22, results='asis'------------------------------------------------------
xtra_table(dat) |>
  set_alignment() |>
  format_digits() |>
  set_display()


## ----e23, results='asis'------------------------------------------------------
xtra_table(dat) |>
  set_alignment("*{6}{r}") |>
  format_digits(2) |>
  set_display("*{6}{f}")


## ----e25, results='asis'------------------------------------------------------
exponentData = data.frame(
  text = c("foo", "bar"),
  googols = c(10e10, 50e10),
  small = c(8e-24, 7e-5),
  row.names = c("A", "B")
)

xtra_table(exponentData) |>
  set_display(c("string", "general", "general")) |>
  set_latex_math_style_exponents("inline")


## ----e25-ensuremath, results='asis'-------------------------------------------
xtra_table(exponentData) |>
  set_display(c("string", "general", "general")) |>
  set_latex_math_style_exponents("ensuremath")


## ----e25-utf8-code, eval=FALSE------------------------------------------------
# xtra_table(exponentData) |>
#   set_display(c("string", "general", "general")) |>
#   set_latex_math_style_exponents("UTF-8")


## ----e25-utf8-output, echo=FALSE, results='asis'------------------------------
utf8TableSource = capture.output(
  xtra_table(exponentData) |>
    set_display(c("string", "general", "general")) |>
    set_latex_math_style_exponents("UTF-8")
)

escapeUnicode = function(x) {
  codePoints = utf8ToInt(x)
  encoded = vapply(
    codePoints,
    function(codePoint) {
      if (codePoint < 128L) {
        intToUtf8(codePoint)
      } else {
        sprintf("\\u%04X", codePoint)
      }
    },
    character(1)
  )

  ## Return
  paste(encoded, collapse = "")
}

cat("\\begin{verbatim}\n")
cat(vapply(utf8TableSource, escapeUnicode, character(1)), sep = "\n")
cat("\n\\end{verbatim}\n")


## ----e26, results='asis'------------------------------------------------------
insane = data.frame(
  Name = c("Ampersand", "Greater than", "Less than", "Underscore",
           "Per cent", "Dollar", "Backslash", "Hash", "Caret", "Tilde",
           "Left brace", "Right brace"),
  Character = I(c("&", ">", "<", "_", "%", "$", "\\", "#", "^", "~", "{", "}"))
)
colnames(insane)[2] = paste(insane[, 2], collapse = "")
xtra_table(insane)


## ----e27, results='asis'------------------------------------------------------
underscoreOnly = function(x) gsub("_", "\\_", x, fixed = TRUE)
wantTex = xtra_table(data.frame(Column = paste0("Value_is $10^{-", 1:3, "}$"))) |>
  set_latex_sanitizers(text = underscoreOnly)
wantTex


## ----e28----------------------------------------------------------------------
dat = mtcars[1:3, 1:6]
largeBold = function(x) paste0("{\\Large{\\bfseries ", x, "}}")
italicNames = function(x) paste0("{\\emph{ ", x, "}}")


## ----e29, results='asis'------------------------------------------------------
sanitizedNames = xtra_table(dat) |>
  set_latex_sanitizers(rowNames = italicNames,
                       columnNames = largeBold) |>
  set_horizontal_rules(c(-1, 0, nrow(dat)), style = "booktabs")
sanitizedNames


## ----e30, results='asis'------------------------------------------------------
markupMatrix = round(matrix(c(0.9, 0.89, 200, 0.045, 2.0), nrow = 1), 4)
rownames(markupMatrix) = "$y_{t-1}$"
colnames(markupMatrix) = c("$R^2$", "$\\bar{x}$", "F-stat", "S.E.E", "DW")
markupTable = xtra_table(markupMatrix) |>
  set_latex_sanitizers(text = identity,
                       rowNames = identity,
                       columnNames = identity)
markupTable


## ----e31, results='asis'------------------------------------------------------
money = matrix(
  c("$1,000", "$900", "$100"),
  ncol = 3,
  dimnames = list(
    "$\\alpha$",
    c(
      "Income (US$)",
      "Expenses (US$)",
      "Profit (US$)"
    )
  )
)
moneyTable = xtra_table(money) |>
  set_latex_sanitizers(rowNames = identity)
moneyTable


## ----e32a, results='asis'-----------------------------------------------------
uncentered = xtra_table(anova(fm3)) |>
  set_caption("latex environments = none") |>
  set_latex_floating(TRUE)
uncentered


## ----e32b, results='asis'-----------------------------------------------------
centered = xtra_table(anova(fm3)) |>
  set_caption("latex environments = center") |>
  set_latex_floating(TRUE) |>
  set_latex_environments("center")
centered


## ----e33, results='asis'------------------------------------------------------
tliTable = xtra_table(tli[1:10, ]) |>
  set_latex_alignment("rrrrrr")
tliTable


## ----e34, results='asis'------------------------------------------------------
ruledTable = tliTable |>
  set_latex_alignment("|rrl|l|lr|")
ruledTable


## ----e35, results='asis'------------------------------------------------------
fixedWidth = tliTable |>
  set_latex_alignment("|rr|lp{3cm}l|r|")
fixedWidth


## ----e36, results='asis'------------------------------------------------------
digitsAll = fixedWidth |>
  set_display(c("integer", "string", "string", "integer", "fixed")) |>
  format_digits(3)
digitsAll


## ----e37, results='asis'------------------------------------------------------
digitsColumns = fixedWidth |>
  format_digits(1:ncol(tli))
digitsColumns


## ----e38, results='asis'------------------------------------------------------
digitMatrix = matrix(0:4, nrow = 10, ncol = ncol(tli))
digitsCells = fixedWidth |>
  format_digits(digitMatrix)
digitsCells


## ----e39, results='asis'------------------------------------------------------
withoutRows = xtra_table(tli[1:10, ]) |>
  omit_row_names()
withoutRows


## ----e40, results='asis'------------------------------------------------------
withoutRowsRuled = withoutRows |>
  set_latex_alignment("|r|r|lp{3cm}l|r|")
withoutRowsRuled


## ----e42, results='asis'------------------------------------------------------
withoutColumns = fixedWidth |>
  omit_column_names()
withoutColumns


## ----e43, results='asis'------------------------------------------------------
withoutColumnsRules = withoutColumns |>
  set_horizontal_rules(c(0, nrow(tli[1:10, ])))
withoutColumnsRules


## ----e44, results='asis'------------------------------------------------------
withoutNames = fixedWidth |>
  omit_row_names() |>
  omit_column_names()
withoutNames


## ----e45, results='asis'------------------------------------------------------
fixedWidth |>
  set_name_rotation(rowNames = TRUE, columnNames = TRUE)


## ----e46, results='asis'------------------------------------------------------
anovaRule = xtra_table(anova(fm3)) |>
  set_horizontal_rules(1)
anovaRule


## ----e48, results='asis'------------------------------------------------------
bktbs = xtra_table(matrix(1:10, ncol = 2)) |>
  set_horizontal_rules(c(-1, 0, 1, 5), style = "booktabs")
bktbs


## ----e49, results='asis'------------------------------------------------------
xtra_table(anova(fm3)) |>
  set_latex_table_commands("\\large")


## ----e50, results='asis'------------------------------------------------------
xtra_table(anova(fm3)) |>
  set_latex_table_commands("\\setlength{\\tabcolsep}{12pt}")


## ----e51, results='asis'------------------------------------------------------
bigMatrix = matrix(rnorm(1000), ncol = 10)
bigTable = xtra_table(bigMatrix) |>
  set_caption("A longtable spanning several pages") |>
  set_latex_tabular_environment("longtable") |>
  set_latex_table_commands(
    "\\footnotesize\\setlength{\\tabcolsep}{4pt}"
  ) |>
  set_horizontal_rules(c(-1, 0))
bigTable


## ----e52, results='asis'------------------------------------------------------
continuedTable = bigTable |>
  set_latex_longtable_continuation(text = "Continued on next page") |>
  set_horizontal_rules(-1)
continuedTable


## ----e53----------------------------------------------------------------------
Grade3 = c("A","B","B","A","B","C","C","D","A","B",
           "C","C","C","D","B","B","D","C","C","D")
Grade6 = c("A","A","A","B","B","B","B","B","C","C",
           "A","C","C","C","D","D","D","D","D","D")
Cohort = table(Grade3, Grade6)
Cohort


## ----e54, results='asis'------------------------------------------------------
xtra_table(Cohort)


## ----e55, results='asis'------------------------------------------------------
cohortHeadings = xtra_table(Cohort) |>
  omit_column_names() |>
  add_heading_row(c("", "Grade 6"), c(1, 4), position = "before") |>
  add_heading_row(c("Grade 3", "A", "B", "C", "D"),
                  c(1, 1, 1, 1, 1), position = "before")
cohortHeadings


## ----e56, results='asis'------------------------------------------------------
sideTable = xtra_table(bigMatrix[1:30, ]) |>
  set_caption("A sideways table") |>
  set_latex_floating(TRUE) |>
  set_latex_floating_environment("sidewaystable")
sideTable


## ----e57, results='asis'------------------------------------------------------
xtra_table(bigMatrix[1:20, ]) |>
  set_latex_scalebox(0.7)


## ----e58, results='asis'------------------------------------------------------
fixedData = data.frame(
  name = c("A", "B"),
  right = c(1.4, 34.6),
  left = c(1.4, 34.6),
  text = c("txt1", "txt2")
)
fixedAligned = xtra_table(fixedData) |>
  omit_row_names() |>
  set_latex_alignment("|c|R{3cm}|L{3cm}|p{3cm}|")
fixedAligned


## ----e59, results='asis'------------------------------------------------------
widthData = data.frame(
  One = c("item 1", "A"),
  Two = c("item 2", "B"),
  Three = c("item 3", "C"),
  Four = c("item 4", "D")
)
widthTable = xtra_table(widthData) |>
  set_latex_alignment("|l|X|l|l|l|") |>
  set_latex_tabular_environment("tabularx") |>
  set_latex_width("\\textwidth")
widthTable


## ----e61, results='asis'------------------------------------------------------
library(glue)
now = format(as.Date(Sys.Date()), "%d %B, %Y")
computedCaption = glue("Printed on {now}")
xtra_table(Cohort) |>
  set_caption(computedCaption) |>
  set_latex_floating(TRUE) |>
  set_latex_environments("center")


## ----e62----------------------------------------------------------------------
xOut = print_xtra_table(fixedWidth, printResults = FALSE)
length(xOut)


## ----e63----------------------------------------------------------------------
xLtx = as_latex(fixedWidth)
class(xLtx)
xLtx


## ----e64----------------------------------------------------------------------
sessionLines = capture.output(sessionInfo())
cat(strwrap(sessionLines, width = 76, exdent = 2), sep = "\n")

