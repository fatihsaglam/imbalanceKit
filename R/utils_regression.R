# Building blocks shared by the resamplers for imbalanced regression. A
# resampler calls split_rare() and then resample_regression(); in between it
# can calculate what its generator needs.

# Input validation. Returns x as a numeric matrix; a vector is one feature.
check_xy_regression <- function(x, y) {
  if (is.factor(y) || !is.numeric(y)) {
    stop("y must be numeric. For a class variable use the resamplers for ",
         "classification, for example SMOTE()")
  }
  if (is.atomic(x) && is.null(dim(x))) {
    x <- matrix(x, ncol = 1, dimnames = list(NULL, "x"))
  }
  if (!is.data.frame(x) && !is.matrix(x)) {
    stop("x must be a vector, matrix or dataframe")
  }
  x <- as.matrix(x)
  if (!is.numeric(x)) {
    stop("x must be numeric")
  }
  if (nrow(x) != length(y)) {
    stop("x and y must have the same number of observations")
  }
  if (anyNA(x) || anyNA(y)) {
    stop("x and y must not contain missing values")
  }
  rownames(x) <- NULL
  x
}

# Relevance of y, either given by the user or calculated with rel_method.
get_relevance <- function(y, phi, rel_method, ...) {
  if (is.null(phi)) {
    rel_method <- match.arg(rel_method, c("PCHIP", "density", "sigmoid"))
    f_rel <- switch(rel_method,
                    PCHIP = relevance_PCHIP,
                    density = relevance_density,
                    sigmoid = relevance_sigmoid)
    return(f_rel(y = y, ...))
  }
  if (!is.numeric(phi) || !is.null(dim(phi)) || length(phi) != length(y)) {
    stop("phi must be a numeric vector with one value per observation")
  }
  if (anyNA(phi) || any(phi < 0)) {
    stop("phi must not be negative or missing")
  }
  list(rel = phi, rel_model = list(method = "manual"))
}

# Splits the data into lower rare, not rare and upper rare samples. `data` has
# the target in its last column.
split_rare <- function(x, y, phi, thresh_rel, rel_method, ...) {
  x <- check_xy_regression(x, y)
  y <- as.numeric(y)
  m_rel <- get_relevance(y, phi, rel_method, ...)
  phi <- unname(m_rel$rel)

  is_rare <- phi > thresh_rel
  y_med <- stats::median(y)
  group <- rep("notRare", length(y))
  group[is_rare & y < y_med] <- "lowerRare"
  group[is_rare & y > y_med] <- "upperRare"
  group <- factor(group, levels = c("lowerRare", "notRare", "upperRare"))

  data <- cbind(x, y)
  rows <- split(seq_along(y), group)
  list(data = lapply(rows, function(i) data[i, , drop = FALSE]),
       phi_group = lapply(rows, function(i) phi[i]),
       n_group = lengths(rows),
       order = unlist(rows, use.names = FALSE),
       x = x, y = y, phi = phi, group = group,
       rel_model = m_rel$rel_model)
}

# Undersamples the not rare samples, calls
#   generator(data_rare = , data_notRare = , phi_rare = , n_syn = , ...)
# for both tails and assembles the results. The generator returns a matrix with
# n_syn rows and the target in the last column; it is only called if n_syn > 0.
#
# prob_un: sampling weights of the not rare samples (NULL: equal).
# args: further generator arguments; per_tail: list(lowerRare = list(),
#   upperRare = list()) with generator arguments that differ between the tails.
resample_regression <- function(s, generator, perc_ov_lower, perc_ov_upper,
                                perc_un, verbose, prob_un = NULL,
                                args = list(), per_tail = list()) {
  n <- length(s$y)
  p <- ncol(s$x)
  n_group <- s$n_group
  n_notRare <- n_group[["notRare"]]
  if (n_notRare == 0) {
    stop("all samples are rare, use a higher thresh_rel")
  }
  # size of a group when all nonempty groups are equally large
  n_target <- n / sum(n_group > 0)
  perc_ov <- c(
    lowerRare = max(1, if (is.null(perc_ov_lower))
      n_target / n_group[["lowerRare"]] else perc_ov_lower),
    upperRare = max(1, if (is.null(perc_ov_upper))
      n_target / n_group[["upperRare"]] else perc_ov_upper))
  perc_un <- min(1, if (is.null(perc_un)) n_target / n_notRare else perc_un)

  if (verbose) {
    cat("perc_ov_lower:", perc_ov[["lowerRare"]],
        "| perc_ov_upper:", perc_ov[["upperRare"]],
        "| perc_un:", perc_un, "\n")
    cat("n_lowerRare:", n_group[["lowerRare"]],
        "| n_upperRare:", n_group[["upperRare"]],
        "| n_notRare:", n_notRare, "\n")
  }

  i_un <- sample.int(n_notRare, round(n_notRare * perc_un), prob = prob_un)
  data_un <- s$data$notRare[i_un, , drop = FALSE]

  syn <- lapply(c(lowerRare = "lowerRare", upperRare = "upperRare"), function(g) {
    n_rare <- n_group[[g]]
    n_syn <- if (n_rare == 0) 0 else round((perc_ov[[g]] - 1) * n_rare)
    if (n_syn == 0) {
      return(empty_syn(p + 1))
    }
    do.call(generator, c(list(data_rare = s$data[[g]],
                              data_notRare = s$data$notRare,
                              phi_rare = s$phi_group[[g]],
                              n_syn = n_syn),
                         args, per_tail[[g]]))
  })

  data_syn <- rbind(syn$lowerRare, syn$upperRare)
  data_new <- rbind(data_un, data_syn, s$data$lowerRare, s$data$upperRare)
  groups_new <- factor(rep(
    c("notRare_undersampled", "lowerSyn", "upperSyn", "lowerRare", "upperRare"),
    c(nrow(data_un), nrow(syn$lowerRare), nrow(syn$upperRare),
      n_group[["lowerRare"]], n_group[["upperRare"]])))

  regression_result(s, data_new, data_syn, groups_new)
}

# list returned by all resamplers for regression
regression_result <- function(s, data_new, data_syn, groups_new) {
  p <- ncol(s$x)
  features <- function(data) {
    matrix(data[, seq_len(p)], ncol = p, dimnames = list(NULL, colnames(s$x)))
  }
  list(x_new = features(data_new),
       y_new = unname(data_new[, p + 1]),
       groups_new = groups_new,
       x_original = s$x[s$order, , drop = FALSE],
       y_original = s$y[s$order],
       groups_original = s$group[s$order],
       x_syn = features(data_syn),
       y_syn = unname(data_syn[, p + 1]),
       phi = s$phi,
       phi_original = s$phi[s$order],
       rel_model = s$rel_model)
}
