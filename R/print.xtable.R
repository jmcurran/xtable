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

#' Separate the full and short captions stored on an xtable object.
#'
#' A caption with more than one element is historically interpreted as a full
#' caption followed by a short caption. This helper preserves that behaviour
#' for later LaTeX caption construction.
#'
#' @param x An object of class `xtable`.
#'
#' @return A list containing `caption` and `short.caption`.
#'
#' @keywords internal
.xtableCaption <- function(x) {
  caption <- attr(x, "caption", exact = TRUE)
  short.caption <- NULL

  if (!is.null(caption) && length(caption) > 1) {
    short.caption <- caption[2]
    caption <- caption[1]
  }

  ## Return
  list(caption = caption, short.caption = short.caption)
}

#' Validate and normalise additional row commands.
#'
#' This helper preserves the accepted forms, validation order, and error
#' messages historically used by [print.xtable()]. A missing specification is
#' replaced by an empty structure for subsequent row-command preparation.
#'
#' @param add.to.row An optional list containing `pos` and `command` elements.
#' @param nrows The number of data rows in the table.
#'
#' @return A list containing the normalised `add.to.row` specification and the
#'   number of supplied command positions.
#'
#' @keywords internal
.xtableValidateAddToRow <- function(add.to.row, nrows) {
  if (!is.null(add.to.row)) {
    if (is.list(add.to.row) && length(add.to.row) == 2) {
      if (is.null(names(add.to.row))) {
        names(add.to.row) <- c('pos', 'command')
      } else if (any(sort(names(add.to.row)) != c('command', 'pos'))) {
        stop(
          "the names of the elements of 'add.to.row' must be 'pos' and 'command'"
        )
      }

      if (
        is.list(add.to.row$pos) &&
          is.vector(add.to.row$command, mode = 'character')
      ) {
        if ((npos <- length(add.to.row$pos)) != length(add.to.row$command)) {
          stop(
            "the length of 'add.to.row$pos' must be equal to the length of 'add.to.row$command'"
          )
        }
        if (
          any(unlist(add.to.row$pos) < -1) |
            any(unlist(add.to.row$pos) > nrows)
        ) {
          stop(
            "the values in add.to.row$pos must be inside the interval [-1, ",
            nrows,
            "]"
          )
        }
      } else {
        stop(
          "the first argument ('pos') of 'add.to.row' must be a list, the second argument ('command') must be a vector of mode character"
        )
      }
    } else {
      stop("'add.to.row' argument must be a list of length 2")
    }
  } else {
    add.to.row <- list(
      pos = list(),
      command = vector(length = 0, mode = "character")
    )
    npos <- 0
  }

  ## Return
  list(add.to.row = add.to.row, npos = npos)
}

#' Prepare commands inserted at table row boundaries.
#'
#' This helper combines `add.to.row` commands with the rules requested through
#' `hline.after`. It preserves the historical handling of repeated positions,
#' ordinary LaTeX rules, and `booktabs` rules.
#'
#' @param add.to.row A validated additional-row-command specification.
#' @param npos The number of command-position elements originally supplied.
#' @param hline.after Row positions after which horizontal rules are inserted.
#' @param nrows The number of data rows in the table.
#' @param type The output type, either `"latex"` or `"html"`.
#' @param booktabs Whether LaTeX `booktabs` rules are requested.
#'
#' @return A list containing the LaTeX header rule, commands associated with
#'   each row boundary, and the possibly sorted `hline.after` positions.
#'
#' @keywords internal
.xtablePrepareRowCommands <- function(
  add.to.row,
  npos,
  hline.after,
  nrows,
  type,
  booktabs
) {
  if (type == "latex") {
    if (!booktabs) {
      PHEADER <- "\\hline\n"
    } else {
      if (is.null(hline.after)) {
        PHEADER <- ""
      } else {
        hline.after <- sort(hline.after)
        PHEADER <- rep("\\midrule\n", length(hline.after))
        if (hline.after[1] == -1) {
          PHEADER[1] <- "\\toprule\n"
        }
        if (hline.after[length(hline.after)] == nrows) {
          PHEADER[length(hline.after)] <- "\\bottomrule\n"
        }
      }
    }
  } else {
    PHEADER <- ""
  }

  lastcol <- rep(" ", nrows + 2)
  if (!is.null(hline.after)) {
    if (!booktabs) {
      add.to.row$pos[[npos + 1]] <- hline.after
    } else {
      for (i in 1:length(hline.after)) {
        add.to.row$pos[[npos + i]] <- hline.after[i]
      }
    }
    add.to.row$command <- c(add.to.row$command, PHEADER)
  }

  if (length(add.to.row$command) > 0) {
    for (i in 1:length(add.to.row$command)) {
      addpos <- add.to.row$pos[[i]]
      freq <- table(addpos)
      addpos <- unique(addpos)
      for (j in 1:length(addpos)) {
        lastcol[addpos[j] + 2] <- paste(
          lastcol[addpos[j] + 2],
          paste(
            rep(add.to.row$command[i], freq[j]),
            sep = "",
            collapse = ""
          ),
          sep = " "
        )
      }
    }
  }

  ## Return
  list(
    PHEADER = PHEADER,
    lastcol = lastcol,
    hline.after = hline.after
  )
}

#' Validate print arguments that affect table construction.
#'
#' Validation deliberately remains at its historical point in
#' [print.xtable()] so that earlier failures retain precedence. The helper also
#' preserves the existing `margintable` warning and placement adjustment.
#'
#' @param type The requested output type.
#' @param floating.environment The LaTeX floating environment name.
#' @param table.placement An optional LaTeX table-placement specification.
#' @param caption.placement The requested caption position.
#'
#' @return A list containing the normalised output type, table placement, and
#'   caption placement.
#'
#' @keywords internal
.xtableValidatePrintArguments <- function(
  type,
  floating.environment,
  table.placement,
  caption.placement
) {
  if (length(type) > 1) {
    stop("\"type\" must have length 1")
  }
  type <- tolower(type)
  if (!all(!is.na(match(type, c("latex", "html"))))) {
    stop("\"type\" must be in {\"latex\", \"html\"}")
  }
  if (
    ("margintable" %in% floating.environment) &
      (!is.null(table.placement))
  ) {
    warning(
      "margintable does not allow for table placement; setting table.placement to NULL"
    )
    table.placement <- NULL
  }
  if (
    !is.null(table.placement) &&
      !all(
        !is.na(
          match(
            unlist(strsplit(table.placement, split = "")),
            c("H", "h", "t", "b", "p", "!")
          )
        )
      )
  ) {
    stop(
      "\"table.placement\" must contain only elements of {\"h\",\"t\",\"b\",\"p\",\"!\"}"
    )
  }
  if (!all(!is.na(match(caption.placement, c("bottom", "top"))))) {
    stop("\"caption.placement\" must be either {\"bottom\",\"top\"}")
  }

  ## Return
  list(
    type = type,
    table.placement = table.placement,
    caption.placement = caption.placement
  )
}

#' Disable floating when a LaTeX longtable is requested.
#'
#' A `longtable` cannot be nested in a floating table environment. This helper
#' preserves the historical warning and adjustment performed inside the LaTeX
#' rendering branch.
#'
#' @param tabular.environment The requested LaTeX tabular environment.
#' @param floating Whether a floating table environment was requested.
#'
#' @return The possibly adjusted logical value of `floating`.
#'
#' @keywords internal
.xtableAdjustLongtableFloating <- function(tabular.environment, floating) {
  if (tabular.environment == "longtable" & floating == TRUE) {
    warning(
      "Attempt to use \"longtable\" with floating = TRUE. Changing to FALSE."
    )
    floating <- FALSE
  }

  ## Return
  floating
}

#' Format and sanitise the table body cells.
#'
#' This helper prepares row names and data columns for final LaTeX or HTML
#' assembly. It preserves the existing factor and list conversion, scalar or
#' matrix-valued digit handling, missing-value replacement, and separate
#' sanitisation paths for numeric and text columns.
#'
#' @param x An object of class `xtable`.
#' @param pos The column offset used when row names are included.
#' @param type The output type, either `"latex"` or `"html"`.
#' @param NA.string The string used for missing values.
#' @param sanitize.text.function An optional function used to sanitise text
#'   cells.
#' @param sanitize.rownames.function An optional function used to sanitise row
#'   names.
#' @param math.style.negative Whether negative numbers use the requested LaTeX
#'   mathematical style.
#' @param math.style.exponents Whether exponents use the requested LaTeX
#'   mathematical style.
#' @param format.args Additional arguments passed to `formatC()`.
#' @param rotate.rownames Whether row names are wrapped in a LaTeX sideways
#'   environment.
#'
#' @return A character matrix containing formatted and sanitised row names and
#'   data cells.
#'
#' @keywords internal
.xtableFormatTableCells <- function(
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
) {
  cols <- matrix("", nrow = nrow(x), ncol = ncol(x) + pos)
  if (pos == 1) {
    if (is.null(sanitize.rownames.function)) {
      RNAMES <- sanitize(row.names(x), type = type)
    } else {
      RNAMES <- sanitize.rownames.function(row.names(x))
    }
    if (rotate.rownames) {
      RNAMES <- paste("\\begin{sideways}", RNAMES, "\\end{sideways}")
    }
    cols[, 1] <- RNAMES
  }

  varying.digits <- is.matrix(attr(x, "digits", exact = TRUE))
  for (i in 1:ncol(x)) {
    xcol <- x[, i]
    if (is.factor(xcol)) {
      xcol <- as.character(xcol)
    }
    if (is.list(xcol)) {
      xcol <- sapply(xcol, unlist)
    }
    ina <- is.na(xcol)
    is.numeric.column <- is.numeric(xcol)

    if (is.character(xcol)) {
      cols[, i + pos] <- xcol
    } else {
      if (is.null(format.args)) {
        format.args <- list()
      }
      if (is.null(format.args$decimal.mark)) {
        format.args$decimal.mark <- options()$OutDec
      }
      if (!varying.digits) {
        curFormatArgs <- c(
          list(
            x = xcol,
            format = ifelse(
              attr(x, "digits", exact = TRUE)[i + 1] < 0,
              "E",
              attr(x, "display", exact = TRUE)[i + 1]
            ),
            digits = abs(attr(x, "digits", exact = TRUE)[i + 1])
          ),
          format.args
        )
        cols[, i + pos] <- do.call("formatC", curFormatArgs)
      } else {
        # Matrix-valued digits permit a different precision for every cell.
        for (j in 1:nrow(cols)) {
          curFormatArgs <- c(
            list(
              x = xcol[j],
              format = ifelse(
                attr(x, "digits", exact = TRUE)[j, i + 1] < 0,
                "E",
                attr(x, "display", exact = TRUE)[i + 1]
              ),
              digits = abs(attr(x, "digits", exact = TRUE)[j, i + 1])
            ),
            format.args
          )
          cols[j, i + pos] <- do.call("formatC", curFormatArgs)
        }
      }
    }

    # Missing values are replaced after formatting but before sanitisation.
    if (any(ina)) {
      cols[ina, i + pos] <- NA.string
    }
    if (is.numeric.column) {
      cols[, i + pos] <- sanitize.numbers(
        cols[, i + pos],
        type = type,
        math.style.negative = math.style.negative,
        math.style.exponents = math.style.exponents
      )
    } else {
      if (is.null(sanitize.text.function)) {
        cols[, i + pos] <- sanitize(cols[, i + pos], type = type)
      } else {
        cols[, i + pos] <- sanitize.text.function(cols[, i + pos])
      }
    }
  }

  ## Return
  cols
}

#' Assemble formatted cells into complete table rows.
#'
#' This helper combines already formatted row names and data cells with the
#' renderer-specific row and cell delimiters prepared by [print.xtable()]. It
#' preserves the historical ordering of cell prefixes, contents, suffixes, and
#' commands inserted after each row.
#'
#' @param cols A character matrix containing formatted row names and data cells.
#' @param BROW Text emitted at the beginning of each row.
#' @param BTD1 First text fragment emitted before each cell.
#' @param BTD2 Second text fragment emitted before each cell. This may be a
#'   scalar or a matrix with the same dimensions as `cols`.
#' @param BTD3 Third text fragment emitted before each cell.
#' @param ETD Text emitted after each cell.
#' @param EROW Text emitted at the end of each row.
#' @param lastcol Character vector containing commands inserted at row
#'   boundaries.
#' @param type The output type, either `"latex"` or `"html"`.
#'
#' @return A character string containing all assembled table rows.
#'
#' @keywords internal
.xtableAssembleTableRows <- function(
  cols,
  BROW,
  BTD1,
  BTD2,
  BTD3,
  ETD,
  EROW,
  lastcol,
  type
) {
  multiplier <- 5
  full <- matrix(
    "",
    nrow = nrow(cols),
    ncol = multiplier * ncol(cols) + 2
  )
  full[, 1] <- BROW
  full[, multiplier * (0:(ncol(cols) - 1)) + 2] <- BTD1
  full[, multiplier * (0:(ncol(cols) - 1)) + 3] <- BTD2
  full[, multiplier * (0:(ncol(cols) - 1)) + 4] <- BTD3
  full[, multiplier * (0:(ncol(cols) - 1)) + 5] <- cols
  full[, multiplier * (0:(ncol(cols) - 1)) + 6] <- ETD
  full[, multiplier * ncol(cols) + 2] <- paste(
    EROW,
    lastcol[-(1:2)],
    sep = " "
  )

  if (type == "latex") {
    full[, 2] <- ""
  }

  ## Return
  paste(t(full), collapse = "")
}

#' Assemble the optional table column heading.
#'
#' This helper sanitises and optionally rotates column names before combining
#' them with the renderer-specific row and heading delimiters prepared by
#' [print.xtable()]. It preserves the historical blank corner cell when row
#' names are included.
#'
#' @param x An object of class `xtable`.
#' @param include.colnames Whether column names are included.
#' @param include.rownames Whether row names are included.
#' @param type The output type, either `"latex"` or `"html"`.
#' @param sanitize.colnames.function An optional function used to sanitise
#'   column names.
#' @param rotate.colnames Whether column names are wrapped in a LaTeX sideways
#'   environment.
#' @param BROW Text emitted at the beginning of the heading row.
#' @param BTH Text emitted before the first heading cell.
#' @param STH Text emitted between heading cells.
#' @param ETH Text emitted after the final heading cell.
#' @param EROW Text emitted at the end of the heading row.
#'
#' @return A character string containing the complete column-heading row, or an
#'   empty string when column names are excluded.
#'
#' @keywords internal
.xtableAssembleColumnHeading <- function(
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
) {
  heading <- ""
  if (include.colnames) {
    if (is.null(sanitize.colnames.function)) {
      CNAMES <- sanitize(names(x), type = type)
    } else {
      CNAMES <- sanitize.colnames.function(names(x))
    }
    if (rotate.colnames) {
      CNAMES <- paste("\\begin{sideways}", CNAMES, "\\end{sideways}")
    }

    corner <- ""
    if (include.rownames) {
      corner <- STH
    }
    heading <- paste(
      BROW,
      BTH,
      corner,
      paste(CNAMES, collapse = STH),
      ETH,
      EROW,
      sep = ""
    )
  }

  ## Return
  heading
}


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


#' Prepare HTML renderer fragments and cell alignments.
#'
#' This helper prepares the HTML-specific table wrapper, caption, heading, row,
#' and cell fragments used by [print.xtable()]. It also converts xtable column
#' alignments to the HTML alignment values used when assembling table cells,
#' including paragraph columns, omitted row names, and zero-row tables.
#'
#' @param x An object of class `xtable`.
#' @param html.table.attributes HTML attributes inserted in the opening table
#'   tag.
#' @param caption.placement The requested caption position.
#' @param include.rownames Whether row names are included in the table.
#'
#' @return A list containing the HTML fragments and cell-alignment matrix used
#'   to assemble the rendered table.
#'
#' @keywords internal
.xtablePrepareHtmlRenderer <- function(
  x,
  html.table.attributes,
  caption.placement,
  include.rownames
) {
  pos <- 0
  if (include.rownames) {
    pos <- 1
  }

  BCOMMENT <- "<!-- "
  ECOMMENT <- " -->\n"
  BTABLE <- paste("<table ", html.table.attributes, ">\n", sep = "")
  ETABLE <- "</table>\n"
  BENVIRONMENT <- ""
  EENVIRONMENT <- ""
  BTABULAR <- ""
  ETABULAR <- ""
  BSIZE <- ""
  ESIZE <- ""
  BLABEL <- "<a name="
  ELABEL <- "></a>\n"
  BCAPTION <- paste(
    "<caption align=\"",
    caption.placement,
    "\"> ",
    sep = ""
  )
  ECAPTION <- " </caption>\n"
  BROW <- "<tr>"
  EROW <- " </tr>\n"
  BTH <- " <th> "
  ETH <- " </th> "
  STH <- " </th> <th> "
  BTD1 <- " <td align=\""

  align.tmp <- attr(x, "align", exact = TRUE)
  align.tmp <- align.tmp[align.tmp != "|"]
  if (nrow(x) == 0) {
    BTD2 <- matrix(nrow = 0, ncol = ncol(x) + pos)
  } else {
    BTD2 <- matrix(
      align.tmp[(2 - pos):(ncol(x) + 1)],
      nrow = nrow(x),
      ncol = ncol(x) + pos,
      byrow = TRUE
    )
  }

  ## Based on contribution from Jonathan Swinton <jonathan@swintons.net>
  ## in e-mail dated Wednesday, January 17, 2007
  BTD2[regexpr("^p", BTD2) > 0] <- "left"
  BTD2[BTD2 == "r"] <- "right"
  BTD2[BTD2 == "l"] <- "left"
  BTD2[BTD2 == "c"] <- "center"

  BTD3 <- "\"> "
  ETD <- " </td>"

  ## Return
  list(
    BCOMMENT = BCOMMENT,
    ECOMMENT = ECOMMENT,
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
    ECAPTION = ECAPTION,
    BROW = BROW,
    EROW = EROW,
    BTH = BTH,
    ETH = ETH,
    STH = STH,
    BTD1 = BTD1,
    BTD2 = BTD2,
    BTD3 = BTD3,
    ETD = ETD
  )
}

print.xtable <- function(x,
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
  hline.after = getOption("xtable.hline.after", c(-1,0,nrow(x))),
  NA.string = getOption("xtable.NA.string", ""),
  include.rownames = getOption("xtable.include.rownames", TRUE),
  include.colnames = getOption("xtable.include.colnames", TRUE),
  only.contents = getOption("xtable.only.contents", FALSE),
  add.to.row = getOption("xtable.add.to.row", NULL),
  sanitize.text.function = getOption("xtable.sanitize.text.function", NULL),
  sanitize.rownames.function = getOption("xtable.sanitize.rownames.function",
                                         sanitize.text.function),
  sanitize.colnames.function = getOption("xtable.sanitize.colnames.function",
                                         sanitize.text.function),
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
  ...)
{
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
  if (include.rownames) pos <- 1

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
    add.to.row, npos, hline.after, nrow(x), type, booktabs)
  PHEADER <- row.commands$PHEADER
  lastcol <- row.commands$lastcol
  hline.after <- row.commands$hline.after

  print.arguments <- .xtableValidatePrintArguments(
    type, floating.environment, table.placement, caption.placement)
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
    ETD  <- ""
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
  if (comment){
    result <- result + BCOMMENT + type + " table generated in " +
      info$language + " " + info$major + "." + info$minor +
      " by xtable " +  packageDescription('xtable')$Version +
                                                  " package" + ECOMMENT
    if (!is.null(timestamp)){
      result <- result + BCOMMENT + timestamp + ECOMMENT
    }
  }
  ## Claudio Agostinelli <claudio@unive.it> dated 2006-07-28 only.contents
  if (!only.contents) {
    result <- result + BTABLE
    result <- result + BENVIRONMENT
    if ( floating == TRUE ) {
      if ((!is.null(caption)) &&
          (type == "html" ||caption.placement == "top")) {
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
    x, include.colnames, include.rownames, type,
    sanitize.colnames.function, rotate.colnames,
    BROW, BTH, STH, ETH, EROW)
  result <- result + column.heading

  cols <- .xtableFormatTableCells(
    x, pos, type, NA.string, sanitize.text.function,
    sanitize.rownames.function, math.style.negative,
    math.style.exponents, format.args, rotate.rownames)

  table.rows <- .xtableAssembleTableRows(
    cols, BROW, BTD1, BTD2, BTD3, ETD, EROW, lastcol, type)
  result <- result + lastcol[2] + table.rows
  if (!only.contents) {
    if (tabular.environment == "longtable") {
      ## booktabs change added the if() - 1 Feb 2012
      if(!booktabs) {
        result <- result + PHEADER
      }

      ## fix 10-27-09 Liviu Andronic (landronimirc@gmail.com) the
      ## following 'if' condition is inserted in order to avoid
      ## that bottom caption interferes with a top caption of a longtable
      if(caption.placement == "bottom"){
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
    if ( floating == TRUE ) {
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

  if (print.results){
    print(result)
  }

  return(invisible(result$text))
}

"+.string" <- function(x, y) {
  x$text <- paste(x$text, as.string(y)$text, sep = "")
  return(x)
}

print.string <- function(x, ...) {
  cat(x$text, file = x$file, append = x$append)
  return(invisible())
}

string <- function(text, file = "", append = FALSE) {
  x <- list(text = text, file = file, append = append)
  class(x) <- "string"
  return(x)
}

as.string <- function(x, file = "", append = FALSE) {
  if (is.string(x)) {
    return(x)
  } else if (is.character(x)) {
    return(string(x, file, append))
  } else if (data.class(x) == "numeric") {
    return(string(as.character(x), file, append))
  } else {
    stop("Cannot coerce argument to a string")
  }
}


is.string <- function(x) {
  return(is(x, "string"))
}

