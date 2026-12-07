#' @title Performance Metrics for Imbalanced Regression
#'
#' @description Metrics that give more importance to rare values of a numeric
#' target.
#'
#' @param y_true true values.
#' @param y_pred predictions.
#' @param phi relevance values of \code{y_true}, used as weights. Default is NULL,
#' which means equal weights. Required by \code{SERA}, where they must be between 0
#' and 1.
#' @param y_train target variable of the training data. The relevance function
#' (\code{\link{relevance_PCHIP}}) is determined from it.
#' @param thresh relevance threshold of rare values. Default is 0.5.
#' @param p weight of the relevance of the true value, against the relevance of
#' the prediction, in the cost of an error. Default is 0.5.
#' @param beta weight of recall in \code{Fbeta}. Default is 1.
#'
#' @details
#' Errors weighted by relevance:
#' \itemize{
#'   \item \code{SERA}: squared error-relevance area (Ribeiro & Moniz, 2020). It is
#'   the integral, over the relevance thresholds \eqn{t} from 0 to 1, of the sum of
#'   squared errors of the samples with \eqn{\phi \ge t}. This integral is equal to
#'   \eqn{\sum_i \phi_i (y_i - \hat{y}_i)^2}, which is what is calculated.
#'   \item \code{WSSE}: weighted sum of squared errors. The weights are scaled so
#'   that their mean is 1, so it is \code{SERA} divided by the mean relevance.
#'   \item \code{WMSE}: weighted mean squared error.
#'   \item \code{WMAD}: weighted mean absolute deviation.
#'   \item \code{WMAPE}: weighted mean absolute percentage error, as a proportion.
#' }
#' Metrics based on utility (Torgo & Ribeiro, 2007, 2009):
#' \itemize{
#'   \item \code{MU}: mean utility, at most 1.
#'   \item \code{NMU}: normalized mean utility, \eqn{(MU + 1) / 2}.
#'   \item \code{precisionReg}, \code{recallReg}, \code{Fbeta}: precision, recall and
#'   F score for regression.
#' }
#' The relevance values in \code{phi} should come from the relevance function of
#' the training data, see the example.
#'
#' @return a number.
#'
#' @author Fatih Saglam, saglamf89@gmail.com
#'
#' @references
#' Torgo, L., & Ribeiro, R. (2007). Utility-based regression. In Knowledge
#' Discovery in Databases: PKDD 2007 (pp. 597-604). Springer.
#'
#' Torgo, L., & Ribeiro, R. (2009). Precision and recall for regression. In
#' Discovery Science: DS 2009 (pp. 332-346). Springer.
#'
#' Ribeiro, R. P., & Moniz, N. (2020). Imbalanced regression and extreme value
#' prediction. Machine Learning, 109, 1803-1835.
#'
#' @examples
#' set.seed(1)
#' x <- rnorm(300)
#' y <- 2 + x^2 + rnorm(300)
#' train <- 1:200
#'
#' # resampling is only applied to the training data
#' m <- SMOTER(x[train], y[train])
#' fit <- lm(y ~ poly(x, 2), data = data.frame(x = m$x_new[, 1], y = m$y_new))
#' pred <- predict(fit, data.frame(x = x[-train]))
#'
#' phi <- relevance_PCHIP(y = y[train], y_new = y[-train])$rel
#' SERA(y[-train], pred, phi = phi)
#' WMSE(y[-train], pred, phi = phi)
#' Fbeta(y[-train], pred, y_train = y[train])
#'
#' @name metrics_regression
NULL

# checks the input and returns weights with mean 1
regression_weights <- function(y_true, y_pred, phi) {
  check_regression_pred(y_true, y_pred)
  if (is.null(phi)) {
    phi <- rep(1, length(y_true))
  }
  if (!is.numeric(phi) || length(phi) != length(y_true) || anyNA(phi) || any(phi < 0)) {
    stop("phi must have one non-negative value per observation")
  }
  phi / mean(phi)
}

check_regression_pred <- function(y_true, y_pred) {
  if (!is.numeric(y_true) || !is.numeric(y_pred)) {
    stop("y_true and y_pred must be numeric")
  }
  if (length(y_true) != length(y_pred)) {
    stop("y_true and y_pred must have the same length")
  }
  invisible(TRUE)
}

#' @rdname metrics_regression
#' @export
SERA <- function(y_true, y_pred, phi) {
  check_regression_pred(y_true, y_pred)
  if (!is.numeric(phi) || length(phi) != length(y_true) || anyNA(phi) ||
      any(phi < -1e-8 | phi > 1 + 1e-8)) {
    stop("phi must have one value between 0 and 1 per observation")
  }
  sum(phi * (y_true - y_pred)^2)
}

#' @rdname metrics_regression
#' @export
WSSE <- function(y_true, y_pred, phi = NULL) {
  w <- regression_weights(y_true, y_pred, phi)
  sum(w * (y_true - y_pred)^2)
}

#' @rdname metrics_regression
#' @export
WMSE <- function(y_true, y_pred, phi = NULL) {
  w <- regression_weights(y_true, y_pred, phi)
  mean(w * (y_true - y_pred)^2)
}

#' @rdname metrics_regression
#' @export
WMAD <- function(y_true, y_pred, phi = NULL) {
  w <- regression_weights(y_true, y_pred, phi)
  mean(w * abs(y_true - y_pred))
}

#' @rdname metrics_regression
#' @export
WMAPE <- function(y_true, y_pred, phi = NULL) {
  w <- regression_weights(y_true, y_pred, phi)
  mean(w * abs((y_true - y_pred) / y_true))
}

# Relevance of the true and predicted values and the utility of the predictions
utility_scores <- function(y_true, y_pred, y_train, p) {
  check_regression_pred(y_true, y_pred)
  m_true <- relevance_PCHIP(y = y_train, y_new = y_true)
  phi_true <- m_true$rel
  phi_pred <- relevance_PCHIP(y = y_train, y_new = y_pred)$rel
  bumps <- m_true$rel_model$pars$S_points
  loss <- abs(y_true - y_pred)

  # the benefit is bounded only if the prediction moves towards the median
  to_median <- (y_true >= bumps[2] & y_pred < y_true) |
    (y_true < bumps[2] & y_pred > y_true)
  max_benefit <- ifelse(to_median, abs(y_true - bumps[2]), Inf)
  max_cost <- abs(y_true - ifelse(y_pred < y_true, bumps[1], bumps[3]))

  gamma_benefit <- ifelse(loss < max_benefit, loss / max_benefit, 1)
  gamma_cost <- ifelse(loss < max_cost, loss / max_cost, 1)
  phi_joint <- (1 - p) * phi_pred + p * phi_true
  list(u = phi_true * (1 - gamma_benefit) - phi_joint * gamma_cost,
       phi_true = phi_true, phi_pred = phi_pred)
}

#' @rdname metrics_regression
#' @export
MU <- function(y_true, y_pred, y_train, p = 0.5) {
  mean(utility_scores(y_true, y_pred, y_train, p)$u)
}

#' @rdname metrics_regression
#' @export
NMU <- function(y_true, y_pred, y_train, p = 0.5) {
  (MU(y_true, y_pred, y_train, p) + 1) / 2
}

#' @rdname metrics_regression
#' @export
precisionReg <- function(y_true, y_pred, y_train, thresh = 0.5, p = 0.5) {
  s <- utility_scores(y_true, y_pred, y_train, p)
  hit <- s$phi_true > thresh & s$phi_pred > thresh
  false_alarm <- s$phi_true <= thresh & s$phi_pred > thresh
  gain <- sum(1 + s$u[hit])
  if (gain == 0) {
    return(0)
  }
  gain / (sum(1 + s$phi_true[hit]) + sum(2 - p * (1 - s$phi_true[false_alarm])))
}

#' @rdname metrics_regression
#' @export
recallReg <- function(y_true, y_pred, y_train, thresh = 0.5, p = 0.5) {
  s <- utility_scores(y_true, y_pred, y_train, p)
  gain <- sum(1 + s$u[s$phi_true > thresh & s$phi_pred > thresh])
  if (gain == 0) {
    return(0)
  }
  gain / sum(1 + s$phi_true[s$phi_true > thresh])
}

#' @rdname metrics_regression
#' @export
Fbeta <- function(y_true, y_pred, y_train, thresh = 0.5, p = 0.5, beta = 1) {
  prec <- precisionReg(y_true, y_pred, y_train, thresh, p)
  rec <- recallReg(y_true, y_pred, y_train, thresh, p)
  if (prec == 0 || rec == 0) {
    return(0)
  }
  (beta^2 + 1) * prec * rec / (beta^2 * prec + rec)
}
