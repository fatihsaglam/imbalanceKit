# Generators of the resamplers for imbalanced regression, called by
# resample_regression(). The last column of the data is the target. See
# generate_RAHyRL.R for RAHyRL.

# replicates every rare sample (almost) equally often
generate_ROUS <- function(data_rare, n_syn, ...) {
  C <- even_counts(n_syn, nrow(data_rare))
  data_rare[rep(seq_len(nrow(data_rare)), C), , drop = FALSE]
}

# as generate_ROUS, the remainder goes to samples with high relevance
generate_WERCS <- function(data_rare, n_syn, phi_rare, ...) {
  n_rare <- nrow(data_rare)
  C <- rep(n_syn %/% n_rare, n_rare)
  ii <- sample.int(n_rare, n_syn %% n_rare, prob = pmax(phi_rare, 1e-6))
  C[ii] <- C[ii] + 1
  data_rare[rep(seq_len(n_rare), C), , drop = FALSE]
}

# Interpolation of features and target. The target of Torgo et al. (2013), the
# mean of both targets weighted by the inverse distances, is the same point on
# the line.
generate_SMOTER <- function(data_rare, n_syn, k, ...) {
  n_rare <- nrow(data_rare)
  p <- ncol(data_rare) - 1
  k <- min(k, n_rare - 1)
  if (k < 1) {
    return(generate_ROUS(data_rare, n_syn))
  }
  nn <- FNN::get.knn(data_rare[, seq_len(p), drop = FALSE], k = k)$nn.index
  C <- even_counts(n_syn, n_rare)
  syn <- lapply(which(C > 0), function(i) {
    center <- data_rare[rep(i, C[i]), , drop = FALSE]
    target <- data_rare[nn[i, sample.int(k, C[i], replace = TRUE)], , drop = FALSE]
    center + stats::runif(C[i]) * (target - center)
  })
  do.call(rbind, syn)
}

generate_GNOR <- function(data_rare, n_syn, pert, ...) {
  n_rare <- nrow(data_rare)
  q <- ncol(data_rare)
  C <- even_counts(n_syn, n_rare)
  sds <- col_sd(data_rare) + 1e-6 # for zero variances
  noise <- matrix(stats::rnorm(n_syn * q, sd = sds * pert), ncol = q, byrow = TRUE)
  data_rare[rep(seq_len(n_rare), C), , drop = FALSE] + noise
}

generate_SMOGN <- function(data_rare, n_syn, k, pert, ...) {
  n_rare <- nrow(data_rare)
  q <- ncol(data_rare)
  k <- min(k, n_rare - 1)
  if (k < 1) {
    return(generate_GNOR(data_rare, n_syn, pert))
  }
  x_rare <- data_rare[, -q, drop = FALSE]
  nn <- FNN::get.knn(x_rare, k = k)
  D <- Rfast::Dist(x_rare)
  # safe distance: half of the median distance in the feature space
  d_safe <- vapply(seq_len(n_rare), function(i) stats::median(D[i, -i]) / 2, 0)

  center <- rep(seq_len(n_rare), even_counts(n_syn, n_rare))
  sds <- col_sd(data_rare) + 1e-6 # for zero variances
  syn <- data_rare[center, , drop = FALSE]
  for (j in seq_len(n_syn)) {
    i <- center[j]
    i_nn <- sample.int(k, 1)
    if (nn$nn.dist[i, i_nn] < d_safe[i]) {
      target <- data_rare[nn$nn.index[i, i_nn], ]
      syn[j, ] <- syn[j, ] + stats::runif(1) * (target - syn[j, ])
    } else {
      syn[j, ] <- syn[j, ] + stats::rnorm(q, sd = sds * min(d_safe[i], pert))
    }
  }
  syn
}

# Geometric SMOTE in the joint space of features and target
generate_GSMOTER <- function(data_rare, data_notRare, n_syn, k, alpha_sel,
                             alpha_trunc, alpha_def, ...) {
  n_rare <- nrow(data_rare)
  q <- ncol(data_rare)
  k <- min(k, n_rare - 1)
  if (k < 1) {
    if (alpha_sel == "minority") {
      return(generate_ROUS(data_rare, n_syn))
    }
    alpha_sel <- "majority"
  }
  nn_notRare <- FNN::get.knnx(data = data_notRare, query = data_rare, k = 1)
  nn_rare <- FNN::get.knnx(data = data_rare, query = data_rare, k = k + 1)
  i_rare <- nn_rare$nn.index[, -1, drop = FALSE]
  d_rare <- nn_rare$nn.dist[, -1, drop = FALSE]

  center <- rep(seq_len(n_rare), even_counts(n_syn, n_rare))
  syn <- data_rare[center, , drop = FALSE]
  for (j in seq_len(n_syn)) {
    i <- center[j]
    use_rare <- alpha_sel == "minority"
    if (alpha_sel != "majority") {
      i_nn <- sample.int(k, 1)
    }
    if (alpha_sel == "combined") {
      use_rare <- d_rare[i, i_nn] < nn_notRare$nn.dist[i, 1]
    }
    if (alpha_sel != "minority") {
      sample.int(1, 1) # same random numbers as ImbRegSamp for a given seed
    }
    surface <- if (use_rare) data_rare[i_rare[i, i_nn], ] else
      data_notRare[nn_notRare$nn.index[i, 1], ]

    # random point in the unit ball
    v <- stats::rnorm(q)
    gen <- stats::runif(1)^(1 / q) * v / sqrt(sum(v^2))

    R <- sqrt(sum((surface - data_rare[i, ])^2))
    if (R == 0) {
      next
    }
    e <- (surface - data_rare[i, ]) / R
    proj <- sum(gen * e)
    parallel <- proj * e
    perpendicular <- gen - parallel
    if (abs(alpha_trunc - proj) > 1) {
      gen <- gen - 2 * parallel
    }
    syn[j, ] <- data_rare[i, ] + R * (gen - alpha_def * perpendicular)
  }
  syn
}
