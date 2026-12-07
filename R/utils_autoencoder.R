# Encoder-decoder shared by DMIMSMOTE and DeepSMOTE; trained in C++
# (src/train_autoencoder.cpp).

# Fully connected layer with uniform starting values in +-1 / sqrt(n_in)
init_layer <- function(n_in, n_out) {
  r <- 1 / sqrt(n_in)
  list(W = matrix(stats::runif(n_in * n_out, -r, r), n_out, n_in),
       b = stats::runif(n_out, -r, r))
}

# Two layers with ReLU in between. Samples are in the rows of x.
forward_layers <- function(x, layer1, layer2) {
  h <- pmax(tcrossprod(x, layer1$W) + rep(layer1$b, each = nrow(x)), 0)
  tcrossprod(h, layer2$W) + rep(layer2$b, each = nrow(x))
}

# starting values of the encoder (layers 1 and 2) and the decoder (3 and 4)
init_autoencoder <- function(p, hidden_dim, latent_dim) {
  list(init_layer(p, hidden_dim), init_layer(hidden_dim, latent_dim),
       init_layer(latent_dim, hidden_dim), init_layer(hidden_dim, p))
}

# SMOTE in the latent space: encode, interpolate, decode
smote_latent <- function(x_pos, n_syn, k, layers) {
  z_pos <- forward_layers(x_pos, layers[[1]], layers[[2]])
  z_syn <- generate_SMOTE(z_pos, n_syn = n_syn, k = k)$x_syn
  forward_layers(z_syn, layers[[3]], layers[[4]])
}

check_autoencoder_args <- function(k, lr, batch_size, epochs, hidden_dim, latent_dim) {
  check_positive_number(k, "k")
  check_positive_number(batch_size, "batch_size")
  check_positive_number(epochs, "epochs")
  check_positive_number(hidden_dim, "hidden_dim")
  check_positive_number(latent_dim, "latent_dim")
  if (!is.numeric(lr) || length(lr) != 1 || is.na(lr) || lr <= 0) {
    stop("lr must be a number greater than 0")
  }
  invisible(TRUE)
}
