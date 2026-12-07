#' @title  Multiple Imputation-Based Minority Oversampling Technique (MI-MOTE, 2021)
#'
#' @description Oversampling of data with missing values with MI-MOTE.
#'
#' @param x feature matrix or dataframe with at least two columns. Can contain
#' missing values (\code{NA}).
#' @param y a factor class variable. Can have more than two classes.
#' @param ovRate Oversampling rate. Class \eqn{j} receives
#' \code{round(ovRate * (n_max - n_j))} synthetic samples, where \code{n_max} is
#' the size of the largest class (halves are rounded up). Default is 1 meaning
#' full balance. A vector with one value per class is also accepted.
#' @param ... not used.
#'
#' @details
#' \strong{Year: 2021.}
#'
#' MI-MOTE (Shin, Han & Kang, 2021) uses multiple imputation to diversify the
#' samples of the minority class. The implementation is the one used in the
#' experiments of Yamak, Saglam & Terzi (2027): missing values are imputed by
#' chained equations (mean of five imputations). For the synthetic samples, samples
#' of the class are selected at random \emph{with} their missing values and these
#' are imputed again, so that copies of the same sample get different values.
#'
#' Only missing values are changed. Copies of samples without missing values are
#' exact duplicates, and if \code{x} has no missing values at all the method is the
#' same as random oversampling (\code{\link{ROS}}), which gives a warning.
#'
#' The imputation needs the \pkg{mice} package. Can work with classes more than 2.
#'
#' @return a list with resampled dataset.
#'  \item{x_new}{Resampled feature matrix. Missing values of the original
#'  samples are imputed.}
#'  \item{y_new}{Resampled target variable.}
#'  \item{x_syn}{Generated synthetic feature data.}
#'  \item{y_syn}{Generated synthetic label data.}
#'
#' @author Fatih Saglam, saglamf89@gmail.com
#'
#' @references
#' Shin, K., Han, J., & Kang, S. (2021). MI-MOTE: Multiple imputation-based minority
#' oversampling technique for imbalanced and incomplete data classification.
#' Information Sciences, 575, 80-89.
#'
#' Yamak, U., Saglam, F., & Terzi, Y. (2027). A deep learning and SMOTE-based safe
#' oversampling approach for informative missing data and class imbalance.
#' Knowledge-Based Systems, 356, 117311.
#'
#' @seealso \code{\link{DMIMSMOTE}}, which also accepts missing values.
#'
#' @examples
#'
#' set.seed(1)
#' x <- rbind(matrix(rnorm(600, 0, 1), ncol = 2),
#'            matrix(rnorm(60, 2, 1), ncol = 2))
#' y <- as.factor(c(rep("negative", 300), rep("positive", 30)))
#' x[runif(330) < 0.3, 1] <- NA
#'
#' if (requireNamespace("mice", quietly = TRUE)) {
#'   m <- MIMOTE(x = x, y = y)
#'   table(m$y_new)
#'   anyNA(m$x_new)
#' }
#'
#' @rdname MIMOTE
#' @export

MIMOTE <- function(x, y, ovRate = 1, ...) {
  x <- check_xy(x, y, allow_na = TRUE)
  y <- droplevels(y)
  if (ncol(x) < 2) {
    stop("x must have at least two columns")
  }
  x_miss <- lapply(levels(y), function(cl) x[y == cl, , drop = FALSE])
  m_mice <- NULL
  if (anyNA(x)) {
    m_mice <- fit_mice(x)
    x <- complete_mean(x, m_mice)
  } else {
    warning("x has no missing values: MIMOTE is the same as random oversampling.",
            call. = FALSE)
  }
  run_oversampler(x, y, generate_MIMOTE, ovRate, args = list(m_mice = m_mice),
                  per_class = list(x_miss = x_miss))
}
