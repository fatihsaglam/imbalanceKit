#' @title Imbalance of a Numeric Target
#'
#' @description Shows which samples are rare under a relevance function and how
#' imbalanced the data are.
#'
#' @inheritParams SMOTER
#'
#' @details
#' Useful to see the consequences of a relevance function before resampling. The
#' groups are explained in \code{\link{SMOTER}}.
#'
#' @return a list.
#'  \item{x_original, y_original, groups_original, phi, phi_original, rel_model}{
#'  As in \code{\link{SMOTER}}.}
#'  \item{imbRate, imbRate_lower, imbRate_upper}{Number of not rare samples divided
#'  by the number of all, lower and upper rare samples. NA if there are none.}
#'  \item{max_y_lowerRare, min_y_upperRare}{Largest lower rare and smallest upper
#'  rare target value. NA if there are none.}
#'  \item{n_notRare, n_rare, n_lowerRare, n_upperRare}{Group sizes.}
#'
#' @author Fatih Saglam, saglamf89@gmail.com
#'
#' @examples
#' set.seed(1)
#' x <- rnorm(200)
#' y <- 2 + x^2 + rnorm(200)
#'
#' m <- analyzeImbalance(x, y, verbose = TRUE)
#' m$imbRate
#'
#' @export

analyzeImbalance <- function(x, y, phi = NULL, thresh_rel = 0.5,
                             rel_method = "PCHIP", verbose = FALSE, ...) {
  s <- split_rare(x, y, phi, thresh_rel, rel_method, ...)
  n_lower <- s$n_group[["lowerRare"]]
  n_upper <- s$n_group[["upperRare"]]
  n_notRare <- s$n_group[["notRare"]]
  rate <- function(n_rare) if (n_rare > 0) n_notRare / n_rare else NA_real_
  y_lower <- s$y[s$group == "lowerRare"]
  y_upper <- s$y[s$group == "upperRare"]

  res <- list(x_original = s$x[s$order, , drop = FALSE],
              y_original = s$y[s$order],
              groups_original = s$group[s$order],
              phi = s$phi,
              phi_original = s$phi[s$order],
              rel_model = s$rel_model,
              imbRate = rate(n_lower + n_upper),
              imbRate_lower = rate(n_lower),
              imbRate_upper = rate(n_upper),
              min_y_upperRare = if (n_upper > 0) min(y_upper) else NA_real_,
              max_y_lowerRare = if (n_lower > 0) max(y_lower) else NA_real_,
              n_notRare = n_notRare,
              n_rare = n_lower + n_upper,
              n_upperRare = n_upper,
              n_lowerRare = n_lower)
  if (verbose) {
    for (nm in c("n_notRare", "n_lowerRare", "n_upperRare", "imbRate",
                 "imbRate_lower", "imbRate_upper", "max_y_lowerRare",
                 "min_y_upperRare")) {
      cat(nm, ": ", format(res[[nm]], digits = 4), "\n", sep = "")
    }
  }
  res
}
