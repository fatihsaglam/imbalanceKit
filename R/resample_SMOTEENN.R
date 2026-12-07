#' @title  SMOTE with Edited Nearest Neighbors (SMOTE-ENN, 2004)
#'
#' @description SMOTE followed by edited nearest neighbors (ENN).
#'
#' @param x feature matrix or dataframe.
#' @param y a factor class variable. Can have more than two classes.
#' @param k number of nearest neighbors of SMOTE. Default is 5.
#' @param k_enn number of nearest neighbors of ENN. Default is 3.
#' @param ovRate Oversampling rate. Before the cleaning, class \eqn{j} receives
#' \code{round(ovRate * (n_max - n_j))} synthetic samples, where \code{n_max} is
#' the size of the largest class (halves are rounded up). Default is 1. A vector
#' with one value per class is also accepted.
#' @param remove \code{"both"} (default) removes samples of all classes as in the
#' paper, \code{"majority"} only samples of the largest class.
#' @param ... not used.
#'
#' @details
#' \strong{Year: 2004.}
#'
#' The data are oversampled with \code{\link{SMOTE}}. Then every sample whose class
#' differs from more than half of its \code{k_enn} nearest neighbors is removed
#' (Wilson, 1972). SMOTE-ENN usually removes more samples than
#' \code{\link{SMOTETomek}}.
#'
#' Original samples can be removed too, so \code{x_new} does not contain all rows of
#' \code{x} and the classes are usually not exactly balanced.
#'
#' Can work with classes more than 2.
#'
#' @return a list with resampled dataset.
#'  \item{x_new}{Resampled and cleaned feature matrix.}
#'  \item{y_new}{Resampled and cleaned target variable.}
#'  \item{x_syn}{Synthetic samples that were not removed.}
#'  \item{y_syn}{Labels of these synthetic samples.}
#'  \item{n_removed}{Number of removed samples (original and synthetic) per class.}
#'
#' @author Fatih Saglam, saglamf89@gmail.com
#'
#' @importFrom  FNN get.knnx
#'
#' @references
#' Batista, G. E., Prati, R. C., & Monard, M. C. (2004). A study of the behavior of
#' several methods for balancing machine learning training data. ACM SIGKDD
#' Explorations Newsletter, 6(1), 20-29.
#'
#' Wilson, D. L. (1972). Asymptotic properties of nearest neighbor rules using edited
#' data. IEEE Transactions on Systems, Man, and Cybernetics, 2(3), 408-421.
#'
#' @examples
#'
#' set.seed(1)
#' x <- rbind(matrix(rnorm(600, 3, 1), ncol = 2),
#'            matrix(rnorm(60, 5, 1), ncol = 2))
#' y <- as.factor(c(rep("negative", 300), rep("positive", 30)))
#'
#' m <- SMOTEENN(x = x, y = y)
#' table(m$y_new)
#' m$n_removed
#'
#' @rdname SMOTEENN
#' @export

SMOTEENN <- function(x, y, k = 5, k_enn = 3, ovRate = 1, remove = c("both", "majority"), ...) {
  remove <- match.arg(remove)
  check_positive_number(k_enn, "k_enn")
  m <- SMOTE(x, y, k = k, ovRate = ovRate)
  clean_resampled(m, n = nrow(x), largest = largest_class(y), remove = remove,
                  f_flag = function(x, y) is_enn_noise(x, y, k_enn))
}
