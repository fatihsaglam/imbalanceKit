#' @title Relevance function based on density
#'
#' @description Relevance value generation using kernel density estimation
#'
#' @param y target values.
#' @param y_new new target values for calculating relevance values. Default is y.
#' @param h bandwith value for kernel density estimation. Default is NULL. If
#' NULL, it is estimated based on \code{method}.
#' @param alpha coefficient of density. Takes value in \eqn{(0,\infty)}. Higher
#' values mean less rare values. Lower values mean more rare values. Default is 1.
#' @param bw_method method to be used in estimating bandwidth. Default is unbiased
#' cross validation, \code{"ucv"}. Others are \code{"bcv"}, \code{"nrd"},
#' \code{"nrd0"} and \code{"SJ"}, see \code{\link[stats]{bw.nrd}}.
#' @param epsilon the lowest possible relevance value. Default is \eqn{1e-10}.
#'
#' @details
#' \code{relevance_density} is a relevance function. It is used to determine
#' rare and not rare values in a regression problem. It calculates kernel densities
#' and inverse of densities are considered relevance values (Steininger et al., 2021).
#'
#' @return a list.
#'  \item{rel}{relevance values of \code{y_new}.}
#'  \item{rel_model}{method and parameters.}
#'
#' @author Fatih Saglam, saglamf89@gmail.com
#'
#' @references
#' Steininger, M., Kobs, K., Davidson, P., Krause, A., & Hotho, A. (2021).
#' Density-based weighting for imbalanced regression. Machine Learning, 110,
#' 2187-2211.
#'
#' @examples
#'
#' ### regression dataset
#' x <- rnorm(100)
#' err <- rnorm(100)
#' y <- 2 + x^2 + err
#'
#' ### relevance values
#' rel <- relevance_density(y)$rel
#' plot(y, rel)
#'
#' @rdname relevance_density
#' @export

relevance_density <-
  function(y,
           y_new = y,
           h = NULL,
           alpha = 1,
           bw_method = "ucv",
           epsilon = 1e-10) {
    if (is.null(h)) {
      bw_method <- match.arg(bw_method, c("ucv", "bcv", "nrd", "nrd0", "SJ"))
      f_bw <- switch(bw_method, ucv = stats::bw.ucv, bcv = stats::bw.bcv,
                     nrd = stats::bw.nrd, nrd0 = stats::bw.nrd0, SJ = stats::bw.SJ)
      h <- f_bw(y)
    }
    ### densities are scaled by training range, so relevance does not depend on
    ### the unit of y or on the other values in y_new
    dens_train <- gaussian_kde(y, y, h)
    dens <- gaussian_kde(y, y_new, h)
    if (max(dens_train) == min(dens_train)) {
      stop("the density of y is constant, relevance cannot be determined")
    }
    dens_scaled <- (dens - min(dens_train)) / (max(dens_train) - min(dens_train))
    dens_scaled <- pmin(pmax(dens_scaled, 0), 1)
    rel <- pmax(1 - alpha*dens_scaled, epsilon)

    return(list(
      rel = rel,
      rel_model = list(method = "density",
                       pars = list(h = h))
    ))
  }

# Gaussian kernel density estimate of y at the points y_new
gaussian_kde <- function(y, y_new, h) {
  vapply(y_new, function(v) mean(stats::dnorm((v - y) / h)) / h, 0)
}
