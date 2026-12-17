library(xtable)

fitLm = lm(mpg ~ wt + hp, data = mtcars)
lmTable = xtra_table(fitLm)
lmSummaryTable = xtra_table(summary(fitLm))
stopifnot(identical(lmTable$data, lmSummaryTable$data))
stopifnot(identical(names(lmTable$data), c("Estimate", "Std. Error", "t value", "Pr(>|t|)")))
stopifnot(identical(lmTable$format$digits, c(4L, 4L, 2L, 4L)))
stopifnot(identical(lmTable$format$display, rep("fixed", 4L)))
stopifnot(identical(lmTable$format$alignment, rep("right", 4L)))

fitGlm = glm(am ~ wt + hp, data = mtcars, family = binomial)
glmTable = xtra_table(fitGlm)
stopifnot(identical(names(glmTable$data), c("Estimate", "Std. Error", "z value", "Pr(>|z|)")))
stopifnot(identical(glmTable$format$digits, c(4L, 4L, 2L, 4L)))

fitAov = aov(mpg ~ factor(cyl), data = mtcars)
aovTable = xtra_table(fitAov)
anovaTable = xtra_table(anova(fitAov))
stopifnot(identical(aovTable$data, anovaTable$data))
stopifnot(identical(aovTable$format$digits, c(0L, 2L, 2L, 2L, 4L)))

fitPca = prcomp(USArrests, scale. = TRUE)
pcaTable = xtra_table(fitPca)
pcaSummaryTable = xtra_table(summary(fitPca))
stopifnot(identical(dim(pcaTable$data), dim(fitPca$rotation)))
stopifnot(identical(dim(pcaSummaryTable$data), dim(summary(fitPca)$importance)))
stopifnot(identical(pcaTable$format$digits, rep(4L, ncol(pcaTable$data))))

Block = gl(4, 4)
A = factor(rep(c(0, 1), 8))
B = factor(rep(c(0, 0, 1, 1), 4))
Yield = seq_len(16)
fitList = aov(Yield ~ A * B + Error(Block), data = data.frame(Block, A, B, Yield))
aovListTable = xtra_table(fitList)
stopifnot(inherits(aovListTable, "xtra_table"))
stopifnot(is.data.frame(aovListTable$data))

expectedLatex = paste(
  "\\begin{table}",
  "\\centering",
  "\\begin{tabular}{lrrrr}",
  "  \\hline",
  "   & Estimate & Std. Error & t value & $\\Pr(>|t|)$ \\\\",
  "  \\hline",
  sep = "\n"
)
stopifnot(startsWith(render_latex(lmTable), expectedLatex))
stopifnot(grepl('<th scope="col" style="text-align: right;">Estimate</th>', render_html(lmTable), fixed = TRUE))
