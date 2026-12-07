# DeepSMOTE: SMOTE in the latent space of an encoder-decoder that was trained
# with all classes (layers).
generate_DeepSMOTE <- function(x_pos, x_neg = NULL, n_syn, k = 5, layers) {
  if (nrow(x_pos) < 2) {
    return(list(x_syn = generate_fallback_ros(
      x_pos, n_syn, "The class has a single sample, no neighbour exists.")))
  }
  list(x_syn = smote_latent(x_pos, n_syn, k, layers))
}
