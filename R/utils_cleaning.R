# Cleaning steps that remove samples after oversampling (Tomek links, edited
# nearest neighbours, NEATER).

# k nearest neighbours in x of the samples in `rows` of x, the sample itself
# excluded (also if it has duplicates). Returns the indices and the distances.
knn_others <- function(x, rows, k) {
  k <- min(k, nrow(x) - 1)
  nn <- FNN::get.knnx(data = x, query = x[rows, , drop = FALSE], k = k + 1)
  is_self <- nn$nn.index == rows
  i_drop <- ifelse(rowSums(is_self) > 0, max.col(is_self, ties.method = "first"), k + 1)
  keep <- t(col(is_self) != i_drop)
  drop_self <- function(m) matrix(t(m)[keep], ncol = k, byrow = TRUE)
  list(index = drop_self(nn$nn.index), dist = drop_self(nn$nn.dist))
}

# samples that form a Tomek link: two samples of different classes that are the
# nearest neighbours of each other
is_tomek_link <- function(x, y) {
  nn <- knn_others(x, seq_len(nrow(x)), 1)$index[, 1]
  nn[nn] == seq_along(nn) & y[nn] != y
}

# samples whose class differs from more than half of their k nearest neighbours
is_enn_noise <- function(x, y, k = 3) {
  nn <- knn_others(x, seq_len(nrow(x)), k)$index
  y <- as.integer(y)
  rowSums(matrix(y[nn] != y[row(nn)], nrow(nn))) > ncol(nn) / 2
}

# Removes the samples flagged by f_flag(x, y) from the output m of an oversampler.
# n: number of original samples, largest: name of the largest original class
clean_resampled <- function(m, n, largest, f_flag, remove) {
  flagged <- f_flag(m$x_new, m$y_new)
  if (remove == "majority") {
    flagged <- flagged & m$y_new == largest
  }
  n_removed <- table(m$y_new[flagged])
  empty <- names(n_removed)[n_removed == table(m$y_new)]
  if (length(empty) > 0) {
    warning("All samples of these classes were removed: ", paste(empty, collapse = ", "),
            call. = FALSE)
  }
  keep_syn <- !flagged[-seq_len(n)]
  list(x_new = m$x_new[!flagged, , drop = FALSE],
       y_new = m$y_new[!flagged],
       x_syn = m$x_syn[keep_syn, , drop = FALSE],
       y_syn = m$y_syn[keep_syn],
       n_removed = stats::setNames(as.vector(n_removed), names(n_removed)))
}

largest_class <- function(y) names(which.max(table(y)))

# NEATER game for one class. Returns the probability that each synthetic sample
# belongs to the class. The original samples always play their own class; every
# synthetic sample starts with probability 0.5 and plays against its k nearest
# neighbours. Playing the same class as a neighbour at distance d pays
# 1 / (1 + d^2), playing a different class pays nothing. The probabilities follow
# the discrete time replicator dynamics.
neater_prob <- function(x_pos, x_neg, x_syn, k, n_iter, alpha) {
  n <- nrow(x_pos) + nrow(x_neg)
  i_syn <- n + seq_len(nrow(x_syn))
  nn <- knn_others(rbind(x_pos, x_neg, x_syn), i_syn, k)
  payoff <- 1 / (1 + nn$dist^2)
  payoff_sum <- rowSums(payoff)

  prob <- rep(c(1, 0, 0.5), c(nrow(x_pos), nrow(x_neg), nrow(x_syn)))
  for (i in seq_len(n_iter)) {
    p <- prob[i_syn]
    u_pos <- rowSums(payoff * matrix(prob[nn$index], nrow(payoff)))
    u_mean <- p * u_pos + (1 - p) * (payoff_sum - u_pos)
    prob[i_syn] <- p * (alpha + u_pos) / (alpha + u_mean)
  }
  prob[i_syn]
}
