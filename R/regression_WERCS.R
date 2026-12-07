#' @title Weighted Relevance-based Combination Strategy (WERCS, 2019)
#'
#' @description Relevance weighted random resampling for imbalanced regression.
#'
#' @inheritParams SMOTER
#' @param thresh_rel relevance threshold. Default is NULL, which means that no
#' threshold is used, as in the paper. See details.
#' @param O number of replicated samples, as a proportion of the sample size.
#' Default is 0.5. Not used if \code{thresh_rel} is given.
#' @param U number of draws for removing samples, as a proportion of the sample
#' size. Default is 0.5. Not used if \code{thresh_rel} is given.
#' @param perc_ov_lower,perc_ov_upper,perc_un amount of resampling in the groups,
#' see \code{\link{SMOTER}}. Only used if \code{thresh_rel} is given.
#'
#' @details
#' \strong{Year: 2019.}
#'
#' WERCS (Branco et al., 2019) does not divide the data into rare and not rare
#' samples. All samples can be replicated or removed. Replicated samples are
#' drawn with weights \eqn{\phi} and removed samples with weights
#' \eqn{1 - \phi}. Both are drawn with replacement, as in the \code{UBL} package of
#' the authors, so the number of removed samples is lower than
#' \eqn{U \times n}. The groups in the output are only labels. They are based on a
#' threshold of 0.5, and replicated not rare samples are called
#' \code{"notRareSyn"}.
#'
#' If \code{thresh_rel} is given, the groups of \code{\link{SMOTER}} are used:
#' rare samples are replicated with weights \eqn{\phi}, and not rare samples to
#' keep are selected with weights \eqn{\phi}. With this option the group sizes are
#' the same as in the other methods.
#'
#' @return a list with the resampled dataset.
#'  \item{x_new}{Resampled feature matrix.}
#'  \item{y_new}{Resampled target variable.}
#'  \item{groups_new}{Groups of the resampled data.}
#'  \item{x_original}{Original feature matrix, ordered by group: lower rare, not
#'  rare, upper rare.}
#'  \item{y_original}{Original target variable in the same order.}
#'  \item{groups_original}{Groups in the same order.}
#'  \item{x_syn}{Generated synthetic data.}
#'  \item{y_syn}{Target variable of the synthetic data.}
#'  \item{phi}{Relevance values in the order of \code{y}.}
#'  \item{phi_original}{Relevance values in the order of \code{y_original}.}
#'  \item{rel_model}{Method and parameters of the relevance function.}
#'
#' @author Fatih Saglam, saglamf89@gmail.com
#'
#' @references
#' Branco, P., Torgo, L., & Ribeiro, R. P. (2019). Pre-processing approaches for
#' imbalanced distributions in regression. Neurocomputing, 343, 76-99.
#'
#' @examples
#' set.seed(1)
#' x <- rnorm(200)
#' y <- 2 + x^2 + rnorm(200)
#'
#' m <- WERCS(x, y)
#' table(m$groups_new)
#'
#' plot(x, y)
#' plot(m$x_new, m$y_new, col = m$groups_new)
#'
#' @rdname WERCS
#' @export

WERCS <- function(x, y, thresh_rel = NULL, phi = NULL, O = 0.5, U = 0.5,
                  perc_ov_lower = NULL, perc_ov_upper = NULL, perc_un = NULL,
                  rel_method = "PCHIP", verbose = FALSE, ...) {
  if (!is.null(thresh_rel)) {
    s <- split_rare(x, y, phi, thresh_rel, rel_method, ...)
    return(resample_regression(s, generate_WERCS, perc_ov_lower, perc_ov_upper,
                               perc_un, verbose,
                               prob_un = pmax(s$phi_group$notRare, 1e-6)))
  }
  if (!is.numeric(O) || !is.numeric(U) || length(O) != 1 || length(U) != 1 ||
      !isTRUE(O >= 0 && U >= 0)) {
    stop("O and U must be non-negative numbers")
  }

  s <- split_rare(x, y, phi, 0.5, rel_method, ...)
  # relevance_* functions can exceed the limits by floating point noise
  if (any(s$phi > 1 + 1e-8)) {
    stop("phi must be between 0 and 1")
  }
  w <- pmin(pmax(s$phi, 0), 1)
  n <- length(s$y)
  i_ov <- i_un <- integer(0)
  if (all(w == 0)) {
    warning("All relevance values are zero, the data are not changed.", call. = FALSE)
  } else {
    i_ov <- sample.int(n, floor(O * n), replace = TRUE, prob = w)
    if (any(w < 1)) {
      i_un <- sample.int(n, floor(U * n), replace = TRUE, prob = 1 - w)
    }
  }
  i_keep <- setdiff(s$order, i_un)
  if (verbose) {
    cat("replicated:", length(i_ov), "| removed:", n - length(i_keep), "\n")
  }

  data <- cbind(s$x, y = s$y)
  data_syn <- data[i_ov, , drop = FALSE]
  labels_keep <- c(lowerRare = "lowerRare", notRare = "notRare_undersampled",
                   upperRare = "upperRare")
  labels_syn <- c(lowerRare = "lowerSyn", notRare = "notRareSyn",
                  upperRare = "upperSyn")
  group <- as.character(s$group)
  regression_result(s, rbind(data[i_keep, , drop = FALSE], data_syn), data_syn,
                    factor(unname(c(labels_keep[group[i_keep]],
                                    labels_syn[group[i_ov]]))))
}
