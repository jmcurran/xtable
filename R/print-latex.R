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

#' Prepare the LaTeX table envelope.
#'
#' This helper constructs the LaTeX fragments that surround the table content.
#' It preserves the historical handling of floating environments, nested LaTeX
#' environments, tabular widths, longtable captions, scaling, size groups,
#' captions, and labels.
#'
#' @param x An object of class `xtable`.
#' @param floating Whether a floating table environment was requested.
#' @param floating.environment The LaTeX floating environment name.
#' @param table.placement An optional LaTeX table-placement specification.
#' @param latex.environments Optional nested LaTeX environments.
#' @param tabular.environment The requested LaTeX tabular environment.
#' @param include.rownames Whether row names are included.
#' @param width An optional width for environments that support it.
#' @param caption The full table caption, or `NULL`.
#' @param short.caption The short table caption, or `NULL`.
#' @param caption.placement The requested caption position.
#' @param caption.width An optional width used to wrap the caption in a parbox.
#' @param lastcol Commands inserted at table row boundaries.
#' @param scalebox An optional LaTeX scaling factor.
#' @param size An optional LaTeX size command.
#'
#' @return A list containing the possibly adjusted `floating` value and the
#'   LaTeX fragments used to assemble the table envelope.
#'
#' @keywords internal
.xtablePrepareLatexEnvelope <- function(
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
) {
  floating <- .xtableAdjustLongtableFloating(
    tabular.environment,
    floating
  )

  if (floating == TRUE) {
    BTABLE <- paste(
      "\\begin{",
      floating.environment,
      "}",
      ifelse(
        !is.null(table.placement),
        paste("[", table.placement, "]", sep = ""),
        ""
      ),
      "\n",
      sep = ""
    )
    if (is.null(latex.environments) || length(latex.environments) == 0) {
      BENVIRONMENT <- ""
      EENVIRONMENT <- ""
    } else {
      BENVIRONMENT <- ""
      EENVIRONMENT <- ""
      if ("center" %in% latex.environments) {
        BENVIRONMENT <- paste(BENVIRONMENT, "\\centering\n", sep = "")
      }
      for (i in seq_along(latex.environments)) {
        if (latex.environments[i] == "") {
          next
        }
        if (latex.environments[i] != "center") {
          BENVIRONMENT <- paste(
            BENVIRONMENT,
            "\\begin{",
            latex.environments[i],
            "}\n",
            sep = ""
          )
          EENVIRONMENT <- paste(
            "\\end{",
            latex.environments[i],
            "}\n",
            EENVIRONMENT,
            sep = ""
          )
        }
      }
    }
    ETABLE <- paste("\\end{", floating.environment, "}\n", sep = "")
  } else {
    BTABLE <- ""
    ETABLE <- ""
    BENVIRONMENT <- ""
    EENVIRONMENT <- ""
  }

  tmp.index.start <- 1
  if (!include.rownames) {
    ## Leading vertical-rule markers are part of the tabular specification,
    ## not columns, so skip them before locating the first data alignment.
    while (attr(x, "align", exact = TRUE)[tmp.index.start] == "|") {
      tmp.index.start <- tmp.index.start + 1
    }
    tmp.index.start <- tmp.index.start + 1
  }

  if (is.null(width)) {
    WIDTH <- ""
  } else if (is.element(tabular.environment, c("tabular", "longtable"))) {
    warning(
      paste0(
        "Ignoring 'width' argument.  The 'tabular' and 'longtable' ",
        "environments do not support a width specification.  Use another ",
        "environment such as 'tabular*' or 'tabularx' to specify the width."
      )
    )
    WIDTH <- ""
  } else {
    WIDTH <- paste("{", width, "}", sep = "")
  }

  BTABULAR <- paste(
    "\\begin{",
    tabular.environment,
    "}",
    WIDTH,
    "{",
    paste(
      c(
        attr(x, "align", exact = TRUE)[
          tmp.index.start:length(attr(x, "align", exact = TRUE))
        ],
        "}\n"
      ),
      sep = "",
      collapse = ""
    ),
    sep = ""
  )

  if (tabular.environment == "longtable" && caption.placement == "top") {
    if (is.null(short.caption)) {
      BCAPTION <- "\\caption{"
    } else {
      BCAPTION <- paste("\\caption[", short.caption, "]{", sep = "")
    }
    ECAPTION <- "} \\\\ \n"
    if (!is.null(caption)) {
      BTABULAR <- paste(BTABULAR, BCAPTION, caption, ECAPTION, sep = "")
    }
  }

  BTABULAR <- paste(BTABULAR, lastcol[1], sep = "")
  ETABULAR <- paste("\\end{", tabular.environment, "}\n", sep = "")

  if (!is.null(scalebox)) {
    BTABULAR <- paste("\\scalebox{", scalebox, "}{\n", BTABULAR, sep = "")
    ETABULAR <- paste(ETABULAR, "}\n", sep = "")
  }

  if (is.null(size) || !is.character(size)) {
    BSIZE <- ""
    ESIZE <- ""
  } else {
    if (length(grep("^\\\\", size)) == 0) {
      size <- paste("\\", size, sep = "")
    }
    BSIZE <- paste("\\begingroup", size, "\n", sep = "")
    ESIZE <- "\\endgroup\n"
  }

  BLABEL <- "\\label{"
  ELABEL <- "}\n"

  if (!is.null(caption.width)) {
    BCAPTION <- paste("\\parbox{", caption.width, "}{", sep = "")
    ECAPTION <- "}"
  } else {
    BCAPTION <- NULL
    ECAPTION <- NULL
  }
  if (is.null(short.caption)) {
    BCAPTION <- paste(BCAPTION, "\\caption{", sep = "")
  } else {
    BCAPTION <- paste(
      BCAPTION,
      "\\caption[",
      short.caption,
      "]{",
      sep = ""
    )
  }
  ECAPTION <- paste(ECAPTION, "} \n", sep = "")

  ## Return
  list(
    floating = floating,
    BTABLE = BTABLE,
    ETABLE = ETABLE,
    BENVIRONMENT = BENVIRONMENT,
    EENVIRONMENT = EENVIRONMENT,
    BTABULAR = BTABULAR,
    ETABULAR = ETABULAR,
    BSIZE = BSIZE,
    ESIZE = ESIZE,
    BLABEL = BLABEL,
    ELABEL = ELABEL,
    BCAPTION = BCAPTION,
    ECAPTION = ECAPTION
  )
}

