# SMOTE with the noise labels of the boosting weights. The number of neighbours
# of a rare sample stops at the first not rare sample, and samples and
# neighbours are selected by their relevance.
generate_RAHyRL <- function(data_rare, data_notRare, phi_rare, n_syn, k_max,
                            noise_rare, noise_notRare, label) {
  n_rare <- nrow(data_rare)
  p <- ncol(data_rare) - 1
  n_rare_clean <- sum(!noise_rare)
  # rows 1, ..., n_rare_clean are the rare samples
  data_clean <- rbind(data_rare[!noise_rare, , drop = FALSE],
                      data_notRare[!noise_notRare, , drop = FALSE])
  k_max <- min(k_max, nrow(data_clean) - 1)

  # k: number of rare neighbours before the first not rare neighbour
  k <- rep(0, n_rare)
  if (k_max >= 1) {
    nn <- FNN::knnx.index(data = data_clean[, seq_len(p), drop = FALSE],
                          query = data_rare[, seq_len(p), drop = FALSE],
                          k = k_max + 1)
    # a sample that is not noise is its own first neighbour
    nn_self <- nn[, -1, drop = FALSE]
    nn <- nn[, -(k_max + 1), drop = FALSE]
    nn[!noise_rare, ] <- nn_self[!noise_rare, ]
    k <- apply(nn, 1, function(i) sum(cumprod(i <= n_rare_clean)))
  }
  is_bad <- k == 0 & noise_rare

  if (all(is_bad)) {
    warning("All ", label, " samples are flagged as noise without rare ",
            "neighbors. They are replicated instead of interpolated.",
            call. = FALSE)
    ii <- sample.int(n_rare, n_syn, replace = TRUE, prob = pmax(phi_rare, 1e-6))
    return(data_rare[ii, , drop = FALSE])
  }

  phi_clean <- phi_rare[!noise_rare]
  prob <- pmax(ifelse(is_bad, 0, phi_rare), 1e-6)
  syn <- matrix(NA_real_, n_syn, p + 1)
  j <- 0
  while (j < n_syn) {
    i <- sample.int(n_rare, 1, prob = prob)
    if (is_bad[i]) {
      next
    }
    j <- j + 1
    syn[j, ] <- data_rare[i, ]
    if (k[i] > 0) {
      nn_i <- nn[i, seq_len(k[i])]
      target <- data_clean[nn_i[sample.int(k[i], 1, prob = phi_clean[nn_i] + 1e-5)], ]
      syn[j, ] <- syn[j, ] + (target - syn[j, ]) * stats::runif(1)
    }
  }
  syn
}
