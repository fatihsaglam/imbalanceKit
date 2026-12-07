# Moves every synthetic sample to a uniformly selected position on the line
# through it and its nearest sample x_nn of the class, at most as far from x_nn
# as the nearest sample of the other classes. This is
#   x_syn + delta * (x_nn - x_syn),  delta ~ U((d - r) / d, (d + r) / d)
# with 1 - delta = u * r / d and u ~ U(-1, 1).
relocate_safe <- function(x_pos, x_neg, x_syn) {
  r <- FNN::get.knnx(data = x_neg, query = x_pos, k = 1)$nn.dist[, 1]
  nn <- FNN::get.knnx(data = x_pos, query = x_syn, k = 1)
  i_nn <- nn$nn.index[, 1]
  d <- nn$nn.dist[, 1]
  x_nn <- x_pos[i_nn, , drop = FALSE]
  # a synthetic sample that coincides with x_nn has no direction and stays
  step <- ifelse(d > 0, stats::runif(nrow(x_syn), -1, 1) * r[i_nn] / d, 0)
  x_nn + step * (x_syn - x_nn)
}

# DMIMSMOTE: SMOTE in the latent space of an encoder-decoder that is trained
# with the samples of the class, followed by relocation to safe regions. x_pos
# and x_neg are imputed and contain the missing indicators.
# train_on = "all" (not part of the paper) trains with x_neg as well.
generate_DMIMSMOTE <- function(x_pos, x_neg, n_syn, k = 5, lr = 0.001,
                               batch_size = 32, epochs = 100, hidden_dim = 16,
                               latent_dim = 4, relocate = TRUE,
                               train_on = "class") {
  if (nrow(x_pos) < 2) {
    return(list(x_syn = generate_fallback_ros(
      x_pos, n_syn, "The class has a single sample, no neighbour exists.")))
  }
  layers <- init_autoencoder(ncol(x_pos), hidden_dim, latent_dim)
  x_train <- if (train_on == "all") rbind(x_pos, x_neg) else x_pos
  fit <- train_autoencoder_cpp(t(x_train[sample.int(nrow(x_train)), , drop = FALSE]),
                               layers, batch_size, epochs, lr)
  x_syn <- smote_latent(x_pos, n_syn, k, fit$layers)
  if (relocate) {
    x_syn <- relocate_safe(x_pos, x_neg, x_syn)
  }
  list(x_syn = x_syn, loss = fit$loss)
}
