#' @title  DeepSMOTE: SMOTE in the Latent Space of an Encoder-Decoder (DeepSMOTE, 2023)
#'
#' @description Resampling with DeepSMOTE.
#'
#' @param x feature matrix or dataframe.
#' @param y a factor class variable. Can have more than two classes.
#' @param k number of nearest neighbors in the latent space. Default is 5.
#' Reduced automatically for classes with fewer than \code{k + 1} samples.
#' @param lr learning rate of the encoder-decoder. Default is 0.01.
#' @param batch_size mini-batch size. Default is 32.
#' @param epochs number of training epochs. Default is 100.
#' @param hidden_dim number of units in the hidden layer of the encoder and of
#' the decoder. Default is 16.
#' @param latent_dim dimension of the latent space. Default is 4.
#' @param ovRate Oversampling rate. Class \eqn{j} receives
#' \code{round(ovRate * (n_max - n_j))} synthetic samples, where \code{n_max} is
#' the size of the largest class (halves are rounded up). Default is 1 meaning
#' full balance. A vector with one value per class is also accepted.
#' @param ... not used.
#'
#' @details
#' \strong{Year: 2023.}
#'
#' DeepSMOTE (Dablain, Krawczyk & Chawla, 2023) trains an encoder-decoder with the
#' samples of all classes. The loss is the reconstruction error plus a penalty:
#' samples of a randomly selected class are encoded, their order is permuted, and
#' the decoded samples are compared with the samples in the original order. After
#' the training, SMOTE is applied to the encoded samples of every class that needs
#' synthetic samples and the new samples are decoded.
#'
#' The method was proposed for images with convolutional networks. This is the
#' version for tabular data: the encoder and the decoder are fully connected with
#' one hidden layer and ReLU activation, trained with the Adam optimizer. No deep
#' learning library is needed. Features are not scaled internally. Since the
#' training loss depends on the scale, features with very different ranges should
#' be standardized first.
#'
#' Can work with classes more than 2.
#'
#' @return a list with resampled dataset.
#'  \item{x_new}{Resampled feature matrix.}
#'  \item{y_new}{Resampled target variable.}
#'  \item{x_syn}{Generated synthetic feature data.}
#'  \item{y_syn}{Generated synthetic label data.}
#'  \item{loss}{Training loss per epoch.}
#'
#' @author Fatih Saglam, saglamf89@gmail.com
#'
#' @references
#' Dablain, D., Krawczyk, B., & Chawla, N. V. (2023). DeepSMOTE: Fusing deep
#' learning and SMOTE for imbalanced data. IEEE Transactions on Neural Networks and
#' Learning Systems, 34(9), 6390-6404.
#'
#' @examples
#'
#' set.seed(1)
#' x <- rbind(matrix(rnorm(600, 0, 1), ncol = 2),
#'            matrix(rnorm(60, 2, 1), ncol = 2))
#' y <- as.factor(c(rep("negative", 300), rep("positive", 30)))
#'
#' m <- DeepSMOTE(x = x, y = y)
#' table(m$y_new)
#' plot(m$x_new, col = m$y_new)
#'
#' @rdname DeepSMOTE
#' @export

DeepSMOTE <- function(x, y, k = 5, lr = 0.01, batch_size = 32, epochs = 100,
                      hidden_dim = 16, latent_dim = 4, ovRate = 1, ...) {
  check_autoencoder_args(k, lr, batch_size, epochs, hidden_dim, latent_dim)
  x <- check_xy(x, y)
  y <- droplevels(y)
  check_ovRate(ovRate, nlevels(y))

  # one network for all classes
  fit <- train_deepsmote_cpp(t(x), as.integer(y) - 1L, nlevels(y),
                             init_autoencoder(ncol(x), hidden_dim, latent_dim),
                             batch_size, epochs, lr)
  m <- run_oversampler(x, y, generate_DeepSMOTE, ovRate,
                       args = list(k = k, layers = fit$layers))
  m$loss <- fit$loss
  m
}
