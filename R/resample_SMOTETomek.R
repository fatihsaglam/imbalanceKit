#' @title  SMOTE with Tomek Links (SMOTE-Tomek, 2004)
#'
#' @description SMOTE followed by the removal of Tomek links.
#'
#' @param x feature matrix or dataframe.
#' @param y a factor class variable. Can have more than two classes.
#' @param k number of nearest neighbors of SMOTE. Default is 5.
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
#' The data are oversampled with \code{\link{SMOTE}}. Then the samples that form
#' Tomek links are removed: two samples of different classes that are the nearest
#' neighbors of each other.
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
#' @examples
#'
#' set.seed(1)
#' x <- rbind(matrix(rnorm(600, 3, 1), ncol = 2),
#'            matrix(rnorm(60, 5, 1), ncol = 2))
#' y <- as.factor(c(rep("negative", 300), rep("positive", 30)))
#'
#' m <- SMOTETomek(x = x, y = y)
#' table(m$y_new)
#' m$n_removed
#'
#' @rdname SMOTETomek
#' @export

SMOTETomek <- function(x, y, k = 5, ovRate = 1, remove = c("both", "majority"), ...) {
  remove <- match.arg(remove)
  m <- SMOTE(x, y, k = k, ovRate = ovRate)
  clean_resampled(m, n = nrow(x), largest = largest_class(y), remove = remove,
                  f_flag = is_tomek_link)
}
