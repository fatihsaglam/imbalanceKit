#' @title Geometric SMOTE for Regression (GSMOTER, 2022)
#'
#' @description Resampling with geometric SMOTE for imbalanced regression.
#'
#' @inheritParams SMOTER
#' @param alpha_sel selection of the surface sample: \code{"combined"} (default),
#' \code{"minority"} (a rare neighbor) or \code{"majority"} (the nearest not rare
#' sample).
#' @param alpha_trunc truncation factor in \eqn{[-1, 1]}. Default is 0.5.
#' @param alpha_def deformation factor in \eqn{[0, 1]}. Default is 0.5.
#'
#' @details
#' \strong{Year: 2022.}
#'
#' Generates samples in a truncated and deformed ball around a rare sample, as
#' \code{\link{GSMOTE}}. Camacho et al. (2022) do not give a complete algorithm and
#' refer to Douzas & Bacao (2019), so details can differ from their
#' implementation. Neighbors and synthetic samples are determined in the joint
#' space of the features and the target, so the results depend on the scale of
#' \code{y}. See \code{\link{SMOTER}} for the groups.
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
#' Camacho, L., Douzas, G., & Bacao, F. (2022). Geometric SMOTE for regression.
#' Expert Systems with Applications, 193, 116387.
#'
#' Douzas, G., & Bacao, F. (2019). Geometric SMOTE a geometrically enhanced
#' drop-in replacement for SMOTE. Information Sciences, 501, 118-135.
#'
#' @examples
#' set.seed(1)
#' x <- rnorm(200)
#' y <- 2 + x^2 + rnorm(200)
#'
#' m <- GSMOTER(x, y)
#' table(m$groups_new)
#'
#' plot(x, y)
#' plot(m$x_new, m$y_new, col = m$groups_new)
#'
#' @rdname GSMOTER
#' @export

GSMOTER <- function(x, y, thresh_rel = 0.5, phi = NULL, perc_ov_lower = NULL,
                    perc_ov_upper = NULL, perc_un = NULL, k = 5,
                    alpha_sel = c("combined", "minority", "majority"),
                    alpha_trunc = 0.5, alpha_def = 0.5,
                    rel_method = "PCHIP",
                    verbose = FALSE, ...) {
  check_positive_number(k, "k")
  alpha_sel <- match.arg(alpha_sel)
  if (alpha_trunc < -1 || alpha_trunc > 1) {
    stop("alpha_trunc must be between -1 and 1")
  }
  if (alpha_def < 0 || alpha_def > 1) {
    stop("alpha_def must be between 0 and 1")
  }
  s <- split_rare(x, y, phi, thresh_rel, rel_method, ...)
  resample_regression(s, generate_GSMOTER, perc_ov_lower, perc_ov_upper, perc_un,
                      verbose,
                      args = list(k = k, alpha_sel = alpha_sel,
                                  alpha_trunc = alpha_trunc,
                                  alpha_def = alpha_def))
}
