#' @title  Deep-Missing Indicator Multiple SMOTE (DMIMSMOTE, 2027)
#'
#' @description Oversampling of data with missing values with D-MIMSMOTE.
#'
#' @param x feature matrix or dataframe. Can contain missing values (\code{NA}).
#' @param y a factor class variable. Can have more than two classes.
#' @param k number of nearest neighbors in the latent space. Default is 5.
#' Reduced automatically for classes with fewer than \code{k + 1} samples.
#' @param lr learning rate of the encoder-decoder. Default is 0.001.
#' @param batch_size mini-batch size. Default is 32.
#' @param epochs number of training epochs. Default is 100.
#' @param hidden_dim number of units in the hidden layer of the encoder and of
#' the decoder. Default is 16.
#' @param latent_dim dimension of the latent space. Default is 4.
#' @param ovRate Oversampling rate. Class \eqn{j} receives
#' \code{round(ovRate * (n_max - n_j))} synthetic samples, where \code{n_max} is
#' the size of the largest class (halves are rounded up). Default is 1 meaning
#' full balance. A vector with one value per class is also accepted.
#' @param mim whether the missing indicators are used. Default is \code{TRUE}.
#' @param relocate whether the synthetic samples are relocated to safe regions.
#' Default is \code{TRUE}.
#' @param train_on samples that train the encoder-decoder: \code{"class"} (default),
#' only the class to be oversampled as in the paper, or \code{"all"}, the samples of
#' all classes. \code{"all"} is an extension that is \strong{not} part of the
#' published method, see Details.
#' @param ... not used.
#'
#' @details
#' \strong{Year: 2027.}
#'
#' D-MIMSMOTE (Yamak, Saglam & Terzi, 2027) handles class imbalance and
#' informative missing data together:
#' \enumerate{
#'   \item Missing values are imputed by chained equations (mean of five
#'   imputations, with the class variable among the predictors) and a binary
#'   missing indicator is added for every feature.
#'   \item An encoder-decoder is trained only with the samples of the class to be
#'   oversampled. The loss is the reconstruction error plus the reconstruction
#'   error after the latent coordinates are randomly reordered.
#'   \item SMOTE is applied in the latent space and the new samples are decoded.
#'   \item Every decoded sample is moved along the line through its nearest
#'   sample of the class, to a distance smaller than the distance between that
#'   sample and its nearest sample of the other classes.
#'   \item The missing indicators are removed.
#' }
#'
#' \code{mim = FALSE} and \code{relocate = FALSE} give the reduced versions of the
#' ablation study in the paper.
#'
#' \code{train_on = "all"} was added in this package and was not evaluated in the
#' paper. It follows the idea of \code{\link{DeepSMOTE}} that a small class may not
#' have enough samples to train the network. The loss and all other steps stay the
#' same, and synthetic samples are still generated only between samples of the
#' class. Results obtained with it should not be reported as D-MIMSMOTE without
#' mentioning this change.
#'
#' The imputation needs the \pkg{mice} package, which is only used if \code{x} has
#' missing values. The encoder-decoder is part of this package; no deep learning
#' library is needed. Features are not scaled internally. Since the training loss
#' and the distances depend on the scale, features with very different ranges
#' should be standardized first.
#'
#' The method is defined for two classes. With more than two classes every class
#' is oversampled against the union of the other classes (one-versus-rest).
#'
#' @return a list with resampled dataset.
#'  \item{x_new}{Resampled feature matrix. Missing values of the original
#'  samples are imputed.}
#'  \item{y_new}{Resampled target variable.}
#'  \item{x_syn}{Generated synthetic feature data.}
#'  \item{y_syn}{Generated synthetic label data.}
#'  \item{loss}{Training loss per epoch, a list with one element per class.
#'  \code{NULL} for the classes without training.}
#'
#' @author Fatih Saglam, saglamf89@gmail.com
#'
#' @importFrom  FNN get.knnx
#' @importFrom  stats runif
#'
#' @references
#' Yamak, U., Saglam, F., & Terzi, Y. (2027). A deep learning and SMOTE-based safe
#' oversampling approach for informative missing data and class imbalance.
#' Knowledge-Based Systems, 356, 117311.
#'
#' @examples
#'
#' set.seed(1)
#' x <- rbind(matrix(rnorm(600, 0, 1), ncol = 2),
#'            matrix(rnorm(60, 2, 1), ncol = 2))
#' y <- as.factor(c(rep("negative", 300), rep("positive", 30)))
#'
#' m <- DMIMSMOTE(x = x, y = y)
#' table(m$y_new)
#' plot(m$x_new, col = m$y_new)
#'
#' # larger values of the first feature are more likely to be missing
#' if (requireNamespace("mice", quietly = TRUE)) {
#'   x_miss <- x
#'   x_miss[runif(330) < 0.4 * plogis(x[, 1]), 1] <- NA
#'   m <- DMIMSMOTE(x = x_miss, y = y)
#'   anyNA(m$x_new)
#' }
#'
#' @rdname DMIMSMOTE
#' @export

DMIMSMOTE <- function(x, y, k = 5, lr = 0.001, batch_size = 32, epochs = 100,
                      hidden_dim = 16, latent_dim = 4, ovRate = 1, mim = TRUE,
                      relocate = TRUE, train_on = c("class", "all"), ...) {
  train_on <- match.arg(train_on)
  check_autoencoder_args(k, lr, batch_size, epochs, hidden_dim, latent_dim)
  x <- check_xy(x, y, allow_na = TRUE)
  p <- ncol(x)
  var_names <- colnames(x)

  x_ind <- is.na(x) * 1
  if (anyNA(x)) {
    x <- complete_mean(x, fit_mice(x, droplevels(y)))
  }
  m <- run_oversampler(if (mim) cbind(x, x_ind) else x, y, generate_DMIMSMOTE, ovRate,
                       args = list(k = k, lr = lr, batch_size = batch_size,
                                   epochs = epochs, hidden_dim = hidden_dim,
                                   latent_dim = latent_dim, relocate = relocate,
                                   train_on = train_on),
                       extras = "loss")
  # the missing indicators are removed
  for (e in c("x_new", "x_syn")) {
    m[[e]] <- m[[e]][, seq_len(p), drop = FALSE]
    colnames(m[[e]]) <- var_names
  }
  m
}
