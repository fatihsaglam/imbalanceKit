# Multiple imputation by chained equations with the mice package, used by the
# methods that accept missing values.

mice_data <- function(x, y = NULL) {
  dat <- as.data.frame(x)
  names(dat) <- paste0("x", seq_len(ncol(x)))
  rownames(dat) <- NULL
  if (!is.null(y)) {
    dat$y <- y
  }
  dat
}

# y: if given, the class variable is one of the predictors
fit_mice <- function(x, y = NULL, n_imp = 5) {
  if (!requireNamespace("mice", quietly = TRUE)) {
    stop("x contains missing values: package 'mice' is needed to impute them")
  }
  if (any(colSums(!is.na(x)) == 0)) {
    stop("x has a column without any observed value")
  }
  mice::mice(mice_data(x, y), m = n_imp, printFlag = FALSE)
}

# x with its missing values replaced by the mean of the imputations in m_mice.
# Observed values are kept as they are.
complete_mean <- function(x, m_mice) {
  x_imp <- 0
  for (i in seq_len(m_mice$m)) {
    x_imp <- x_imp + as.matrix(mice::complete(m_mice, i)[, seq_len(ncol(x)), drop = FALSE])
  }
  missing <- is.na(x)
  x[missing] <- x_imp[missing] / m_mice$m
  if (anyNA(x)) {
    stop("mice could not impute all missing values (constant or collinear columns?)")
  }
  x
}
