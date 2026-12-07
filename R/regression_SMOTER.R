#' @title SMOTE for Regression (SMOTER, 2013)
#'
#' @description Resampling with SMOTE for imbalanced regression.
#'
#' @param x feature matrix or dataframe with numeric variables. A vector is
#' used as a single feature.
#' @param y numeric target variable.
#' @param thresh_rel relevance threshold. Samples with a higher relevance are
#' rare. Default is 0.5.
#' @param phi relevance values of the samples. Default is NULL, which means that
#' they are calculated with \code{rel_method}.
#' @param perc_ov_lower size of the lower rare group after oversampling, relative
#' to its original size. Values below 1 are used as 1. If NULL, it is
#' determined so that the nonempty groups have equal sizes.
#' @param perc_ov_upper as \code{perc_ov_lower}, for the upper rare group.
#' @param perc_un proportion of the not rare samples that are kept. Values above
#' 1 are used as 1. If NULL, it is determined so that the nonempty groups have
#' equal sizes.
#' @param k number of neighbors. Default is 5.
#' @param rel_method relevance function: \code{"PCHIP"} (default),
#' \code{"density"} or \code{"sigmoid"}. See \code{\link{relevance_PCHIP}},
#' \code{\link{relevance_density}} and \code{\link{relevance_sigmoid}}. Ignored if
#' \code{phi} is given.
#' @param verbose prints details.
#' @param ... settings of the relevance function.
#'
#' @details
#' \strong{Year: 2013.}
#'
#' The samples are divided into three groups. Rare samples have a relevance above
#' \code{thresh_rel}; they are lower rare if \eqn{y} is below its median and upper
#' rare if it is above. The other samples are not rare. The not rare samples are
#' undersampled and both rare groups are oversampled.
#'
#' A synthetic sample lies between a rare sample and one of its \code{k} nearest
#' neighbors from the same group (Torgo et al., 2013). A group with a single
#' sample is replicated.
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
#' Torgo, L., Ribeiro, R. P., Pfahringer, B., & Branco, P. (2013). SMOTE for
#' regression. In Portuguese Conference on Artificial Intelligence (pp. 378-389).
#' Springer.
#'
#' @examples
#' set.seed(1)
#' x <- rnorm(200)
#' y <- 2 + x^2 + rnorm(200)
#'
#' m <- SMOTER(x, y)
#' table(m$groups_new)
#'
#' plot(x, y)
#' plot(m$x_new, m$y_new, col = m$groups_new)
#'
#' @rdname SMOTER
#' @export

SMOTER <- function(x, y, thresh_rel = 0.5, phi = NULL, perc_ov_lower = NULL,
                   perc_ov_upper = NULL, perc_un = NULL, k = 5,
                   rel_method = "PCHIP",
                   verbose = FALSE, ...) {
  check_positive_number(k, "k")
  s <- split_rare(x, y, phi, thresh_rel, rel_method, ...)
  resample_regression(s, generate_SMOTER, perc_ov_lower, perc_ov_upper, perc_un,
                      verbose, args = list(k = k))
}
