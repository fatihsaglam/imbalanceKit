# Case weights after boosting, used to find noisy samples. The settings of the
# weak learner are chosen by the calling method.

# SAMME (Hastie et al., 2009) with classification trees.
# y: factor; control: result of rpart::rpart.control().
#' @import rpart
#' @importFrom stats predict
boosted_weights <- function(x, y, n_iter, control, lr = 1) {
  n <- nrow(x)
  w <- rep(1/n, n)
  k_class <- length(levels(y))
  colnames(x) <- NULL # a feature can be called y
  dat <- data.frame(x, y = y)

  for (i in seq_len(n_iter)) {
    model <- rpart::rpart(y ~ ., data = dat, weights = w, control = control)
    preds <- predict(model, type = "class")

    w_error <- sum(w[preds != y])
    alpha <- lr * (k_class - 1)/(k_class) * log((1 - w_error) / w_error) + log(k_class - 1)

    w[preds != y] <- w[preds != y] * exp(alpha)
    w <- w / sum(w)
  }
  w
}

# AdaBoost.R2 (Drucker, 1997) with linear models or regression trees.
# control: settings of the trees, not used by "lm".
boosted_weights_regression <- function(x, y, n_iter, regressor, control, lr, loss) {
  n <- length(y)
  w <- rep(1/n, n)
  colnames(x) <- NULL
  dat <- data.frame(x, y = y)
  weak_learner <- switch(
    regressor,
    lm = function(w) stats::lm.wfit(x = cbind(1, x), y = y, w = w)$fitted.values,
    rpart = function(w) predict(rpart::rpart(y ~ ., data = dat, weights = w,
                                             control = control)))

  for (i in seq_len(n_iter)) {
    err <- abs(weak_learner(w) - y)
    used <- w > 0
    err <- err[used]
    if (max(err) != 0) {
      err <- err / max(err)
    }
    err <- switch(loss, linear = err, square = err^2, exponential = 1 - exp(-err))

    err_mean <- sum(w[used] * err)
    if (err_mean <= 0) {
      break
    }
    if (err_mean >= 0.5 && i > 1) {
      next
    }
    beta <- err_mean / (1 - err_mean)
    w[used] <- w[used] * beta^(lr * (1 - err))
    w <- w / sum(w)
  }
  w
}
