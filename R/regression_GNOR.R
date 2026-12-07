#' @title Gaussian Noise Oversampling for Regression (GNOR, 2019)
#'
#' @description Resampling with Gaussian noise for imbalanced regression.
#'
#' @inheritParams SMOTER
#' @param pert amount of the Gaussian noise relative to the standard deviations.
#' Default is 0.02.
#'
#' @details
#' \strong{Year: 2019.}
#'
#' Synthetic samples are rare samples with added Gaussian noise (Branco et al.,
#' 2019). The standard deviation of the noise is \code{pert} times the standard
#' deviation of the variable in the rare group. See \code{\link{SMOTER}} for the
#' groups.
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
#' m <- GNOR(x, y)
#' table(m$groups_new)
#'
#' plot(x, y)
#' plot(m$x_new, m$y_new, col = m$groups_new)
#'
#' @rdname GNOR
#' @export

GNOR <- function(x, y, thresh_rel = 0.5, phi = NULL, perc_ov_lower = NULL,
                 perc_ov_upper = NULL, perc_un = NULL, pert = 0.02,
                 rel_method = "PCHIP",
                 verbose = FALSE, ...) {
  s <- split_rare(x, y, phi, thresh_rel, rel_method, ...)
  resample_regression(s, generate_GNOR, perc_ov_lower, perc_ov_upper, perc_un,
                      verbose, args = list(pert = pert))
}
