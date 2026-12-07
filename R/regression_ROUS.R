#' @title Random Over- and Undersampling for Regression (ROUS)
#'
#' @description Random resampling for imbalanced regression.
#'
#' @inheritParams SMOTER
#'
#' @details
#' Replicates rare samples and removes randomly selected not rare samples. See
#' \code{\link{SMOTER}} for the groups.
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
#' @examples
#' set.seed(1)
#' x <- rnorm(200)
#' y <- 2 + x^2 + rnorm(200)
#'
#' m <- ROUS(x, y)
#' table(m$groups_new)
#'
#' plot(x, y)
#' plot(m$x_new, m$y_new, col = m$groups_new)
#'
#' @rdname ROUS
#' @export

ROUS <- function(x, y, thresh_rel = 0.5, phi = NULL, perc_ov_lower = NULL,
                 perc_ov_upper = NULL, perc_un = NULL, rel_method = "PCHIP",
                 verbose = FALSE, ...) {
  s <- split_rare(x, y, phi, thresh_rel, rel_method, ...)
  resample_regression(s, generate_ROUS, perc_ov_lower, perc_ov_upper, perc_un,
                      verbose)
}
