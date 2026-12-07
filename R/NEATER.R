#' @title  Filtering of Oversampled Data with Game Theory (NEATER, 2015)
#'
#' @description NEATER (Almogahed & Kakadiaris, 2015) is a post-processing method for
#' synthetic samples from any source. It removes the synthetic samples that more
#' likely belong to another class. Original samples are not changed.
#'
#' @param x feature matrix or dataframe of the original samples.
#' @param y a factor class variable. Can have more than two classes.
#' @param x_syn feature matrix of the synthetic samples.
#' @param y_syn classes of the synthetic samples.
#' @param k_neater number of nearest neighbors each synthetic sample plays against.
#' Default is 3.
#' @param n_iter number of iterations of the game. Default is 100.
#' @param alpha positive smoothing factor of the replicator dynamics. Larger values
#' slow the changes down. Default is 1.
#'
#' @details
#' \strong{Year: 2015.}
#'
#' Every sample is a player and the classes are the strategies. Original samples
#' always play their own class. A synthetic sample starts with probability 0.5 for
#' its class and plays against its \code{k_neater} nearest neighbors among the
#' original and the synthetic samples. Playing the same class as a neighbor at
#' distance \eqn{d} pays \eqn{1 / (1 + d^2)}, a different class pays nothing. The
#' probabilities are updated \code{n_iter} times with the discrete time replicator
#' dynamics, and samples with a final probability of at most 0.5 are removed.
#'
#' The payoff function and the default values are those of the function
#' \code{neater} in the \pkg{imbalance} package. Distances depend on the scale of the
#' features, so features with very different ranges should be standardized first.
#'
#' The method is defined for two classes. With more than two classes the synthetic
#' samples of every class are filtered against the union of the other classes
#' (one-versus-rest).
#'
#' @return a list with resampled dataset.
#'  \item{x_new}{Original samples and the synthetic samples that were kept.}
#'  \item{y_new}{Target variable of \code{x_new}.}
#'  \item{x_syn}{Synthetic samples that were kept.}
#'  \item{y_syn}{Labels of these synthetic samples.}
#'  \item{prob}{For every synthetic sample before the filtering, the final
#'  probability of belonging to its class.}
#'  \item{n_removed}{Number of removed synthetic samples per class.}
#'
#' @author Fatih Saglam, saglamf89@gmail.com
#'
#' @seealso \code{\link{oversampleNEATER}} generates the synthetic samples first,
#' \code{\link{DatRel}} moves synthetic samples instead of removing them.
#'
#' @importFrom  FNN get.knnx
#'
#' @references
#' Almogahed, B. A., & Kakadiaris, I. A. (2015). NEATER: filtering of over-sampled
#' data using non-cooperative game theory. Soft Computing, 19(11), 3301-3322.
#'
#' @examples
#'
#' set.seed(1)
#' x <- rbind(matrix(rnorm(600, 3, 1), ncol = 2),
#'            matrix(rnorm(60, 5, 1), ncol = 2))
#' y <- as.factor(c(rep("negative", 300), rep("positive", 30)))
#'
#' m0 <- SMOTE(x, y)                       # any method, or your own samples
#' m <- NEATER(x, y, x_syn = m0$x_syn, y_syn = m0$y_syn)
#' m$n_removed
#' table(m$y_new)
#'
#' @rdname NEATER
#' @export
NEATER <- function(x, y, x_syn, y_syn, k_neater = 3, n_iter = 100, alpha = 1) {
  x <- check_xy(x, y)
  y <- droplevels(y)
  class_names <- levels(y)
  check_neater_args(k_neater, n_iter, alpha)
  x_syn <- as.matrix(x_syn)
  if (ncol(x_syn) != ncol(x)) {
    stop("x_syn must have the same number of columns as x")
  }
  if (length(y_syn) != nrow(x_syn)) {
    stop("y_syn must have one element per row of x_syn")
  }
  y_syn <- factor(as.character(y_syn), levels = class_names)
  if (anyNA(y_syn)) {
    stop("y_syn has classes that are not in y")
  }
  dimnames(x_syn) <- list(NULL, colnames(x))

  prob <- numeric(nrow(x_syn))
  for (cl in unique(as.character(y_syn))) {
    in_syn <- which(y_syn == cl)
    prob[in_syn] <- neater_prob(x[y == cl, , drop = FALSE], x[y != cl, , drop = FALSE],
                                x_syn[in_syn, , drop = FALSE], k_neater, n_iter, alpha)
  }
  keep <- prob > 0.5
  x_keep <- x_syn[keep, , drop = FALSE]
  y_keep <- y_syn[keep]
  n_removed <- table(y_syn[!keep])
  list(x_new = rbind(x, x_keep),
       y_new = factor(c(as.character(y), as.character(y_keep)), levels = class_names),
       x_syn = x_keep,
       y_syn = y_keep,
       prob = prob,
       n_removed = stats::setNames(as.vector(n_removed), names(n_removed)))
}

check_neater_args <- function(k_neater, n_iter, alpha) {
  check_positive_number(k_neater, "k_neater")
  check_positive_number(n_iter, "n_iter")
  if (!is.numeric(alpha) || length(alpha) != 1 || is.na(alpha) || alpha <= 0) {
    stop("alpha must be a number greater than 0")
  }
  invisible(TRUE)
}

#' @title  Oversampling followed by NEATER (2015)
#'
#' @description Generates synthetic samples with a base method and filters them with
#' \code{\link{NEATER}}.
#'
#' @param x feature matrix or dataframe.
#' @param y a factor class variable. Can have more than two classes.
#' @param method base oversampling method that generates the synthetic samples, one
#' of the methods of \code{\link{oversampleDatRel}}. Default is \code{"SMOTE"}.
#' @param ovRate Oversampling rate of the base method: before the filtering, class
#' \eqn{j} receives \code{round(ovRate * (n_max - n_j))} synthetic samples. Default
#' is 1.
#' @param ... arguments of the base method, for example \code{k = 7} for
#' \code{method = "SMOTE"}.
#' @param k_neater number of nearest neighbors each synthetic sample plays against.
#' Default is 3.
#' @param n_iter number of iterations of the game. Default is 100.
#' @param alpha positive smoothing factor of the replicator dynamics. Larger values
#' slow the changes down. Default is 1.
#'
#' @details
#' \strong{Year: 2015.} See \code{\link{NEATER}} for the filter. Because synthetic
#' samples are removed, the classes are usually not exactly balanced.
#'
#' @return a list with resampled dataset.
#'  \item{x_new}{Original samples and the synthetic samples that were kept.}
#'  \item{y_new}{Target variable of \code{x_new}.}
#'  \item{x_syn}{Synthetic samples that were kept.}
#'  \item{y_syn}{Labels of these synthetic samples.}
#'  \item{prob}{For every synthetic sample before the filtering, the final
#'  probability of belonging to its class.}
#'  \item{n_removed}{Number of removed synthetic samples per class.}
#'
#' @author Fatih Saglam, saglamf89@gmail.com
#'
#' @references
#' Almogahed, B. A., & Kakadiaris, I. A. (2015). NEATER: filtering of over-sampled
#' data using non-cooperative game theory. Soft Computing, 19(11), 3301-3322.
#'
#' @examples
#'
#' set.seed(1)
#' x <- rbind(matrix(rnorm(600, 3, 1), ncol = 2),
#'            matrix(rnorm(60, 5, 1), ncol = 2))
#' y <- as.factor(c(rep("negative", 300), rep("positive", 30)))
#'
#' m <- oversampleNEATER(x, y, method = "SMOTE", k = 7)
#' m$n_removed
#' table(m$y_new)
#'
#' @rdname oversampleNEATER
#' @export
oversampleNEATER <- function(x, y, method = "SMOTE", ovRate = 1, ..., k_neater = 3,
                             n_iter = 100, alpha = 1) {
  check_neater_args(k_neater, n_iter, alpha)
  m <- run_oversampler(x, y, get_generator(method), ovRate, args = list(...))
  NEATER(x, y, m$x_syn, m$y_syn, k_neater = k_neater, n_iter = n_iter, alpha = alpha)
}
