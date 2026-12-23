# LRDO: a synthetic sample is drawn from the normal distribution fitted to the
# k nearest neighbours of a random sample of the class. Distant neighbours are
# left out of the fit with the COMEDIAN estimator.
generate_LRDO <- function(x_pos, x_neg = NULL, n_syn, k = 5) {
  n_pos <- nrow(x_pos)
  p <- ncol(x_pos)
  if (min(k, n_pos - 1) < 2) {
    return(list(x_syn = generate_fallback_ros(
      x_pos, n_syn, "The class has fewer than three samples, no local distribution can be fitted.")))
  }
  nn <- knn_self(x_pos, k)

  # the center is selected and the sample is drawn one by one: same random
  # numbers as the code of the paper for a given seed
  fits <- vector("list", n_pos)   # local fits, calculated when first needed
  x_syn <- matrix(NA_real_, n_syn, p)
  for (j in seq_len(n_syn)) {
    i <- sample.int(n_pos, 1)
    if (is.null(fits[[i]])) {
      fits[[i]] <- fit_local_normal(x_pos[nn[i, ], , drop = FALSE])
    }
    x_syn[j, ] <- fits[[i]]$center + drop(stats::rnorm(p) %*% fits[[i]]$root)
  }
  list(x_syn = x_syn)
}

# center and symmetric square root of the covariance matrix of the samples that
# are not outliers; all samples are used if the robust fit is not possible
fit_local_normal <- function(x) {
  m <- tryCatch({
    keep <- comedian_inliers(x)
    list(center = colMeans(x[keep, , drop = FALSE]),
         cov = stats::cov(x[keep, , drop = FALSE]))
  }, error = function(e) NULL)
  if (is.null(m) || !all(is.finite(m$cov))) {
    m <- list(center = colMeans(x), cov = stats::cov(x))
  }
  ev <- eigen(m$cov, symmetric = TRUE)
  list(center = m$center,
       root = ev$vectors %*% (t(ev$vectors) * sqrt(pmax(ev$values, 0))))
}

# TRUE for the rows of x that are not outliers according to the COMEDIAN
# estimator (Sajesh & Srinivasan, 2012), as in robustbase::covComed(). Small
# constants and a generalized inverse are used because the number of rows can be
# smaller than the number of columns. In that case the result depends on rounding
# errors, so the order of the operations is the same as in the code of the paper.
comedian_inliers <- function(x, n_iter = 2) {
  p <- ncol(x)
  col_mad <- function(z) apply(z, 2, stats::mad)
  mad_x <- col_mad(x) + 1e-10
  inv_mad <- 1 / mad_x

  # comedian matrix
  x_c <- x - rep(apply(x, 2, stats::median), each = nrow(x))
  mad_c <- col_mad(x_c) + 1e-5
  com <- matrix(0, p, p)
  for (i in seq_len(p)) {
    for (j in seq_len(i)) {
      com[i, j] <- com[j, i] <- stats::median(x_c[, i] * x_c[, j]) / (mad_c[i] * mad_c[j])
    }
  }
  S <- inv_mad * (1.4826^2 * com) * rep(inv_mad, each = p)

  # orthogonalization, repeated n_iter times
  for (it in seq_len(n_iter + 1)) {
    U <- svd(S, nv = 0)$u
    Q <- mad_x * U
    z <- x %*% (inv_mad * U)
    S <- tcrossprod(Q * rep(col_mad(z), each = p))
  }
  center <- drop(Q %*% apply(z, 2, stats::median))

  # robust distances, with the generalized inverse of S
  s <- svd(S)
  pos <- s$d > max(1e-14 * s$d[1], 0)
  S_inv <- s$v[, pos, drop = FALSE] %*% (1 / s$d[pos] * t(s$u[, pos, drop = FALSE]))
  x_c <- x - rep(center, each = nrow(x))
  d <- rowSums(x_c %*% S_inv * x_c)
  keep <- d < stats::median(d) * (1.4826 * stats::qchisq(0.95, p) / stats::qchisq(0.5, p))
  if (!any(keep)) {
    stop("no inliers")
  }
  keep
}
