# MIMOTE: samples of the class are selected at random with their missing values,
# which are then imputed again with the imputation model m_mice.
# x_miss: list with the samples of the class before the imputation
generate_MIMOTE <- function(x_pos, x_neg = NULL, n_syn, x_miss, m_mice) {
  x_syn <- x_miss[[1]][sample.int(nrow(x_pos), n_syn, replace = TRUE), , drop = FALSE]
  if (anyNA(x_syn)) {
    m_syn <- mice::mice.mids(m_mice, newdata = mice_data(x_syn), maxit = 5,
                             printFlag = FALSE)
    x_syn <- complete_mean(x_syn, m_syn)
  }
  list(x_syn = x_syn)
}
