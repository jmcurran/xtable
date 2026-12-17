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

