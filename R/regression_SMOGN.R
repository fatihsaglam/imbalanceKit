#' @title SMOTE for Regression with Gaussian Noise (SMOGN, 2017)
#'
#' @description Resampling with SMOGN for imbalanced regression.
#'
#' @inheritParams SMOTER
#' @param pert amount of the Gaussian noise relative to the standard deviations.
#' Default is 0.02.
#'
#' @details
#' \strong{Year: 2017.}
#'
#' SMOGN (Branco et al., 2017) combines \code{\link{SMOTER}} and
#' \code{\link{GNOR}}. A selected neighbor is safe if its distance is less than
#' half of the median distance to the other samples of the rare group. If it is
#' safe, the synthetic sample is interpolated, otherwise Gaussian noise is added
#' to the rare sample. See \code{\link{SMOTER}} for the groups.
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
#' Branco, P., Torgo, L., & Ribeiro, R. P. (2017). SMOGN: a pre-processing
#' approach for imbalanced regression. In First International Workshop on
#' Learning with Imbalanced Domains: Theory and Applications (pp. 36-50). PMLR.
#'
#' @examples
#' set.seed(1)
#' x <- rnorm(200)
#' y <- 2 + x^2 + rnorm(200)
#'
#' m <- SMOGN(x, y)
#' table(m$groups_new)
#'
#' plot(x, y)
#' plot(m$x_new, m$y_new, col = m$groups_new)
#'
#' @rdname SMOGN
#' @export

SMOGN <- function(x, y, thresh_rel = 0.5, phi = NULL, perc_ov_lower = NULL,
                  perc_ov_upper = NULL, perc_un = NULL, k = 5, pert = 0.02,
                  rel_method = "PCHIP",
                  verbose = FALSE, ...) {
  check_positive_number(k, "k")
  s <- split_rare(x, y, phi, thresh_rel, rel_method, ...)
  resample_regression(s, generate_SMOGN, perc_ov_lower, perc_ov_upper, perc_un,
                      verbose, args = list(k = k, pert = pert))
}
