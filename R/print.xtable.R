### xtable package
###
### Produce LaTeX and HTML tables from R objects.
###
### Copyright 2000-2013 David B. Dahl <dahl@stat.byu.edu>
###
### Maintained by David Scott <d.scott@auckland.ac.nz>
###
### This file is part of the `xtable' library for R and related languages.
### It is made available under the terms of the GNU General Public
### License, version 2, or at your option, any later version,
### incorporated herein by reference.
###
### This program is distributed in the hope that it will be
### useful, but WITHOUT ANY WARRANTY; without even the implied
### warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR
### PURPOSE.  See the GNU General Public License for more
### details.
###
### You should have received a copy of the GNU General Public
### License along with this program; if not, write to the Free
### Software Foundation, Inc., 59 Temple Place - Suite 330, Boston,
### MA 02111-1307, USA

print.xtable <- function(
  x,
  type = getOption("xtable.type", "latex"),
  file = getOption("xtable.file", ""),
  append = getOption("xtable.append", FALSE),
  floating = getOption("xtable.floating", TRUE),
  floating.environment = getOption("xtable.floating.environment", "table"),
  table.placement = getOption("xtable.table.placement", "ht"),
  caption.placement = getOption("xtable.caption.placement", "bottom"),
  caption.width = getOption("xtable.caption.width", NULL),
  latex.environments = getOption("xtable.latex.environments", c("center")),
  tabular.environment = getOption("xtable.tabular.environment", "tabular"),
  size = getOption("xtable.size", NULL),
  hline.after = getOption("xtable.hline.after", c(-1, 0, nrow(x))),
  NA.string = getOption("xtable.NA.string", ""),
  include.rownames = getOption("xtable.include.rownames", TRUE),
  include.colnames = getOption("xtable.include.colnames", TRUE),
  only.contents = getOption("xtable.only.contents", FALSE),
  add.to.row = getOption("xtable.add.to.row", NULL),
  sanitize.text.function = getOption("xtable.sanitize.text.function", NULL),
  sanitize.rownames.function = getOption(
    "xtable.sanitize.rownames.function",
    sanitize.text.function
  ),
  sanitize.colnames.function = getOption(
    "xtable.sanitize.colnames.function",
    sanitize.text.function
  ),
  math.style.negative = getOption("xtable.math.style.negative", FALSE),
  math.style.exponents = getOption("xtable.math.style.exponents", FALSE),
  html.table.attributes = getOption("xtable.html.table.attributes", "border=1"),
  print.results = getOption("xtable.print.results", TRUE),
  format.args = getOption("xtable.format.args", NULL),
  rotate.rownames = getOption("xtable.rotate.rownames", FALSE),
  rotate.colnames = getOption("xtable.rotate.colnames", FALSE),
  booktabs = getOption("xtable.booktabs", FALSE),
  scalebox = getOption("xtable.scalebox", NULL),
  width = getOption("xtable.width", NULL),
  comment = getOption("xtable.comment", TRUE),
  timestamp = getOption("xtable.timestamp", date()),
  ...
) {
  ## If caption is length 2, treat the second value as the "short caption"
  caption.parts <- .xtableCaption(x)
  caption <- caption.parts$caption
  short.caption <- caption.parts$short.caption

  ## Claudio Agostinelli <claudio@unive.it> dated 2006-07-28 hline.after
  ## By default it print an \hline before and after the columns names
  ## independently they are printed or not and at the end of the table
  ## Old code that set hline.after should include c(-1, 0, nrow(x)) in the
  ## hline.after vector
  ## If you do not want any \hline inside the data, set hline.after to NULL
  ## PHEADER instead the string '\\hline\n' is used in the code
  ## Now hline.after counts how many time a position appear
  ## I left an automatic PHEADER in the longtable is this correct?

  ## Claudio Agostinelli <claudio@unive.it> dated 2006-07-28 include.rownames,
  ## include.colnames
  pos <- 0
  if (include.rownames) {
    pos <- 1
  }

  ## Claudio Agostinelli <claudio@unive.it> dated 2006-07-28
  ## hline.after checks
  if (any(hline.after < -1) | any(hline.after > nrow(x))) {
    stop("'hline.after' must be inside [-1, ", nrow(x), "]")
  }

  ## Claudio Agostinelli <claudio@unive.it> dated 2006-07-28
  ## add.to.row checks
  add.to.row.parts <- .xtableValidateAddToRow(add.to.row, nrow(x))
  add.to.row <- add.to.row.parts$add.to.row
  npos <- add.to.row.parts$npos

  ## Claudio Agostinelli <claudio@unive.it> dated 2006-07-28 add.to.row
  ## Add further commands at the end of rows
  row.commands <- .xtablePrepareRowCommands(
    add.to.row,
    npos,
    hline.after,
    nrow(x),
    type,
    booktabs
  )
  PHEADER <- row.commands$PHEADER
  lastcol <- row.commands$lastcol
  hline.after <- row.commands$hline.after

  print.arguments <- .xtableValidatePrintArguments(
    type,
    floating.environment,
    table.placement,
    caption.placement
  )
  type <- print.arguments$type
  table.placement <- print.arguments$table.placement
  caption.placement <- print.arguments$caption.placement

  ## Disabling the check on known floating environments as many users
  ## want to use additional environments.
  ##    if (!all(!is.na(match(floating.environment,
  ##                          c("table","table*","sidewaystable",
  ##                            "margintable"))))) {
  ##        stop("\"type\" must be in {\"table\", \"table*\", \"sidewaystable\", \"margintable\"}")
  ##    }

  if (type == "latex") {
    BCOMMENT <- "% "
    ECOMMENT <- "\n"
    latex.envelope <- .xtablePrepareLatexEnvelope(
      x,
      floating,
      floating.environment,
      table.placement,
      latex.environments,
      tabular.environment,
      include.rownames,
      width,
      caption,
      short.caption,
      caption.placement,
      caption.width,
      lastcol,
      scalebox,
      size
    )
    floating <- latex.envelope$floating
    BTABLE <- latex.envelope$BTABLE
    ETABLE <- latex.envelope$ETABLE
    BENVIRONMENT <- latex.envelope$BENVIRONMENT
    EENVIRONMENT <- latex.envelope$EENVIRONMENT
    BTABULAR <- latex.envelope$BTABULAR
    ETABULAR <- latex.envelope$ETABULAR
    BSIZE <- latex.envelope$BSIZE
    ESIZE <- latex.envelope$ESIZE
    BLABEL <- latex.envelope$BLABEL
    ELABEL <- latex.envelope$ELABEL
    BCAPTION <- latex.envelope$BCAPTION
    ECAPTION <- latex.envelope$ECAPTION
    BROW <- ""
    EROW <- " \\\\ \n"
    BTH <- ""
    ETH <- ""
    STH <- " & "
    BTD1 <- " & "
    BTD2 <- ""
    BTD3 <- ""
    ETD <- ""
  } else {
    html.renderer <- .xtablePrepareHtmlRenderer(
      x,
      html.table.attributes,
      caption.placement,
      include.rownames
    )
    BCOMMENT <- html.renderer$BCOMMENT
    ECOMMENT <- html.renderer$ECOMMENT
    BTABLE <- html.renderer$BTABLE
    ETABLE <- html.renderer$ETABLE
    BENVIRONMENT <- html.renderer$BENVIRONMENT
    EENVIRONMENT <- html.renderer$EENVIRONMENT
    BTABULAR <- html.renderer$BTABULAR
    ETABULAR <- html.renderer$ETABULAR
    BSIZE <- html.renderer$BSIZE
    ESIZE <- html.renderer$ESIZE
    BLABEL <- html.renderer$BLABEL
    ELABEL <- html.renderer$ELABEL
    BCAPTION <- html.renderer$BCAPTION
    ECAPTION <- html.renderer$ECAPTION
    BROW <- html.renderer$BROW
    EROW <- html.renderer$EROW
    BTH <- html.renderer$BTH
    ETH <- html.renderer$ETH
    STH <- html.renderer$STH
    BTD1 <- html.renderer$BTD1
    BTD2 <- html.renderer$BTD2
    BTD3 <- html.renderer$BTD3
    ETD <- html.renderer$ETD
  }

  result <- string("", file = file, append = append)
  info <- R.Version()
  ## modified Claudio Agostinelli <claudio@unive.it> dated 2006-07-28
  ## to set automatically the package version
  if (comment) {
    result <- result + BCOMMENT + type + " table generated in " +
      info$language + " " + info$major + "." + info$minor +
      " by xtable " + packageDescription("xtable")$Version +
      " package" + ECOMMENT
    if (!is.null(timestamp)) {
      result <- result + BCOMMENT + timestamp + ECOMMENT
    }
  }
  ## Claudio Agostinelli <claudio@unive.it> dated 2006-07-28 only.contents
  if (!only.contents) {
    result <- result + BTABLE
    result <- result + BENVIRONMENT
    if (floating == TRUE) {
      if ((!is.null(caption)) &&
          (type == "html" || caption.placement == "top")) {
        result <- result + BCAPTION + as.string(caption) + ECAPTION
      }
      if (!is.null(attr(x, "label", exact = TRUE)) &&
          (type == "latex" && caption.placement == "top")) {
        result <- result + BLABEL +
          attr(x, "label", exact = TRUE) + ELABEL
      }
    }
    result <- result + BSIZE
    result <- result + BTABULAR
  }
  column.heading <- .xtableAssembleColumnHeading(
    x,
    include.colnames,
    include.rownames,
    type,
    sanitize.colnames.function,
    rotate.colnames,
    BROW,
    BTH,
    STH,
    ETH,
    EROW
  )
  result <- result + column.heading

  cols <- .xtableFormatTableCells(
    x,
    pos,
    type,
    NA.string,
    sanitize.text.function,
    sanitize.rownames.function,
    math.style.negative,
    math.style.exponents,
    format.args,
    rotate.rownames
  )

  table.rows <- .xtableAssembleTableRows(
    cols,
    BROW,
    BTD1,
    BTD2,
    BTD3,
    ETD,
    EROW,
    lastcol,
    type
  )
  result <- result + lastcol[2] + table.rows
  if (!only.contents) {
    if (tabular.environment == "longtable") {
      ## booktabs change added the if() - 1 Feb 2012
      if (!booktabs) {
        result <- result + PHEADER
      }

      ## fix 10-27-09 Liviu Andronic (landronimirc@gmail.com) the
      ## following 'if' condition is inserted in order to avoid
      ## that bottom caption interferes with a top caption of a longtable
      if (caption.placement == "bottom") {
        if ((!is.null(caption)) && (type == "latex")) {
          result <- result + BCAPTION + as.string(caption) + ECAPTION
        }
      }
      if (!is.null(attr(x, "label", exact = TRUE))) {
        result <- result + BLABEL + attr(x, "label", exact = TRUE) +
          ELABEL
      }
      ETABULAR <- "\\end{longtable}\n"
    }
    result <- result + ETABULAR
    result <- result + ESIZE
    if (floating == TRUE) {
      if ((!is.null(caption)) &&
          (type == "latex" && caption.placement == "bottom")) {
        result <- result + BCAPTION + as.string(caption) + ECAPTION
      }
      if (!is.null(attr(x, "label", exact = TRUE)) &&
          caption.placement == "bottom") {
        result <- result + BLABEL + attr(x, "label", exact = TRUE) +
          ELABEL
      }
    }
    result <- result + EENVIRONMENT
    result <- result + ETABLE
  }
  result <- sanitize.final(result, type = type)

  if (print.results) {
    print(result)
  }

  return(invisible(result$text))
}
