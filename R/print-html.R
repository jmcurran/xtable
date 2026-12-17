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
  ## Row-name suppression shifts the alignment lookup by one table column.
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

