#' @title Robust Hybrid Resampling for Imbalanced Regression (RA-HyRL, 2026)
#'
#' @description Resampling with RA-HyRL for imbalanced regression.
#'
#' @inheritParams SMOTER
#' @param type boosting used for noise detection: 1 is regression boosting on
#' \code{y}, 2 (default) is classification boosting on the three groups.
#' @param k_max maximum number of neighbors, one value or one for each of the
#' lower and upper rare groups. By default the number of not rare samples
#' divided by the size of the rare group, rounded up.
#' @param n_weak_learner number of weak learners for boosting. Default is 50.
#' @param control settings of the trees, see \code{\link[rpart]{rpart.control}}.
#' By default \code{minsplit = 20, cp = 0.1} for up to 400 samples and
#' \code{minsplit = 7, cp = 0.01} for more if \code{type = 2}, and
#' \code{minsplit = 3, cp = 0.01} if \code{type = 1}. \code{maxdepth} is 30.
#' @param regressor weak learner if \code{type = 1}: \code{"lm"} (default) or
#' \code{"rpart"}.
#' @param lr learning rate if \code{type = 1}. Default is 1.
#' @param loss loss function if \code{type = 1}: \code{"linear"} (default),
#' \code{"square"} or \code{"exponential"}.
#'
#' @details
#' \strong{Year: 2026.}
#'
#' RA-HyRL (Saglam & Ulubayova, 2026) detects noisy samples with boosting weights, as \code{\link{SMOTEWB}}
#' does for classification (Saglam & Cengiz, 2022). The neighbors of a rare sample
#' end at the first not rare sample. Rare samples and their neighbors are
#' selected with probabilities proportional to their relevance. Noisy rare
#' samples without a rare neighbor are not used. Not rare samples are
#' undersampled with their relevance as weights, and noisy ones next to a rare
#' sample are removed first. See \code{\link{SMOTER}} for the groups.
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
#'  \item{nl_original}{Noise labels in the order of \code{y_original}.}
#'  \item{w}{Boosting weights in the order of \code{y_original}.}
#'  \item{noise_ratio}{Proportion of noisy samples.}
#'  The last three are NULL if there are no rare samples.
#'
#' @author Fatih Saglam, saglamf89@gmail.com
#'
#' @references
#' Sağlam, F., & Ulubayova, F. (2026). RA-HyRL: a robust hybrid resampling method
#' for imbalanced regression with instance labeling. Knowledge and Information
#' Systems, 68(1), 237. \doi{10.1007/s10115-026-02846-7}
#'
#' Sağlam, F., & Cengiz, M. A. (2022). A novel SMOTE-based resampling technique
#' trough noise detection and the boosting procedure. Expert Systems with
#' Applications, 200, 117023.
#'
#' @examples
#' set.seed(1)
#' x <- rnorm(200)
#' y <- 2 + x^2 + rnorm(200)
#'
#' m <- RAHyRL(x, y)
#' table(m$groups_new)
#'
#' plot(x, y)
#' plot(m$x_new, m$y_new, col = m$groups_new)
#'
#' @rdname RAHyRL
#' @export

RAHyRL <- function(x, y, thresh_rel = 0.5, phi = NULL, type = 2,
                   perc_ov_lower = NULL, perc_ov_upper = NULL, perc_un = NULL,
                   k_max = NULL, n_weak_learner = 50, rel_method = "PCHIP",
                   regressor = c("lm", "rpart"), lr = 1,
                   loss = c("linear", "square", "exponential"),
                   control = NULL, verbose = FALSE, ...) {
  regressor <- match.arg(regressor)
  loss <- match.arg(loss)
  if (!(length(type) == 1 && type %in% 1:2)) {
    stop("type must be 1 or 2")
  }
  s <- split_rare(x, y, phi, thresh_rel, rel_method, ...)
  n <- length(s$y)
  n_group <- s$n_group
  n_notRare <- n_group[["notRare"]]
  if (n_notRare == n) {
    return(c(resample_regression(s, generate_RAHyRL, 1, 1, 1, verbose),
             list(nl_original = NULL, w = NULL, noise_ratio = NULL)))
  }

  if (is.null(control)) {
    control <- if (type == 1) {
      rpart::rpart.control(minsplit = 3, cp = 0.01, maxdepth = 30)
    } else if (n <= 400) {
      rpart::rpart.control(minsplit = 20, cp = 0.1, maxdepth = 30)
    } else {
      rpart::rpart.control(minsplit = 7, cp = 0.01, maxdepth = 30)
    }
  }
  x_ord <- s$x[s$order, , drop = FALSE]
  group <- s$group[s$order]
  w <- if (type == 1) {
    boosted_weights_regression(x_ord, s$y[s$order], n_iter = n_weak_learner,
                               regressor = regressor, control = control,
                               lr = lr, loss = loss)
  } else {
    boosted_weights(x_ord, group, n_iter = n_weak_learner, control = control)
  }
  w <- w / sum(w)
  is_noise <- w > 1 / (3 * n_group[as.character(group)])
  noise <- split(unname(is_noise), group)

  # noisy not rare samples whose nearest clean sample is rare
  prob_un <- s$phi_group$notRare
  if (sum(!is_noise) > 0) {
    nn <- FNN::knnx.index(data = x_ord[!is_noise, , drop = FALSE],
                          query = s$x[s$group == "notRare", , drop = FALSE], k = 1)
    prob_un[noise$notRare & group[!is_noise][nn[, 1]] != "notRare"] <- 0
  }

  if (is.null(k_max)) {
    k_max <- ceiling(n_notRare / n_group[c("lowerRare", "upperRare")])
  }
  k_max <- pmin(rep_len(unname(k_max), 2),
                n_group[c("lowerRare", "upperRare")] - 1)
  res <- resample_regression(
    s, generate_RAHyRL, perc_ov_lower, perc_ov_upper, perc_un, verbose,
    prob_un = pmax(prob_un, 1e-6),
    args = list(noise_notRare = noise$notRare),
    per_tail = list(
      lowerRare = list(noise_rare = noise$lowerRare, k_max = k_max[[1]],
                       label = "lowerRare"),
      upperRare = list(noise_rare = noise$upperRare, k_max = k_max[[2]],
                       label = "upperRare")))
  c(res, list(nl_original = factor(ifelse(unname(is_noise), "noise", "notNoise"),
                                   levels = c("noise", "notNoise")),
              w = w, noise_ratio = mean(is_noise)))
}
