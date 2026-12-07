methods_reg <- list(SMOTER = SMOTER, SMOGN = SMOGN, GNOR = GNOR, GSMOTER = GSMOTER,
                    ROUS = ROUS, RAHyRL = RAHyRL,
                    WERCS = function(x, y, thresh_rel = 0.5, ...) WERCS(x, y, thresh_rel, ...))

make_reg <- function(n) {
  set.seed(1)
  x <- matrix(rnorm(2 * n), n)
  list(x = x, y = x[, 1]^2 + x[, 2] + rnorm(n))
}

test_that("results are the same as in ImbRegSamp 0.2.0", {
  skip_on_cran()
  ref <- list(
    SMOTER = c(2313.888177587, 604.823624466, -8938.713096568, 3199.148576636),
    SMOGN = c(2679.072330328, 648.102558987, -6764.668367635, 3388.515966673),
    GNOR = c(2579.405104615, 657.554450745, -3344.950113813, 3711.062567948),
    GSMOTER = c(3422.244578698, 654.816629392, -8410.859323971, 3612.345767723),
    ROUS = c(2936.93108818, 662.46391755, -7552.51063441, 3753.30800197),
    RAHyRL = c(1836.891333855, 718.698182322, -4245.372506157, 4057.624297168))
  for (nm in names(ref)) {
    v <- sapply(c(150, 500), function(n) {
      d <- make_reg(n)
      set.seed(2)
      m <- suppressWarnings(methods_reg[[nm]](d$x, d$y))
      c(sum(m$x_new[, 1] * seq_along(m$y_new)), sum(m$y_syn^2))
    })
    expect_equal(c(v), ref[[nm]], tolerance = 1e-8, info = nm)
  }
})

test_that("SMOTEWB uses the same weights as 0.2.0 by default, and control", {
  # boosting of version 0.2.0. Fixed reference values cannot be used, rounding
  # differences between platforms can change the trees.
  weights_020 <- function(x, y, n_iter) {
    n <- nrow(x)
    w <- rep(1/n, n)
    k_class <- length(levels(y))
    for (i in 1:n_iter) {
      dat <- data.frame(x, y = y)
      model <- rpart::rpart(
        y~., data = dat, weights = w,
        control = rpart::rpart.control(minsplit = 3, cp = 0.01, maxdepth = 30))
      preds <- predict(model, data = x, type = "class")
      w_error <- sum(w[preds != y])
      alpha <- (k_class - 1)/(k_class) * log((1 - w_error) / w_error) + log(k_class - 1)
      w[preds != y] <- w[preds != y] * exp(alpha)
      w <- w / sum(w)
    }
    w
  }
  set.seed(1)
  x <- rbind(matrix(rnorm(200), 100), matrix(rnorm(40, 1.5), 20))
  y <- factor(rep(c("a", "b"), c(100, 20)))
  m <- SMOTEWB(x, y)
  # the generator has the minority class first
  i <- c(101:120, 1:100)
  expect_equal(m$w$b, weights_020(x[i, ], factor(y[i], levels = c("b", "a")), 100))

  m2 <- SMOTEWB(x, y, control = rpart::rpart.control(minsplit = 20, cp = 0.1))
  expect_false(isTRUE(all.equal(m$w, m2$w)))
})

test_that("RAHyRL uses control in both types", {
  d <- make_reg(150)
  tree <- rpart::rpart.control(maxdepth = 1, cp = 0)
  w <- function(...) suppressWarnings(RAHyRL(d$x, d$y, ...))$w
  expect_false(isTRUE(all.equal(w(), w(control = tree))))
  expect_false(isTRUE(all.equal(w(type = 1, regressor = "rpart"),
                                w(type = 1, regressor = "rpart", control = tree))))
})

test_that("a feature can be called y", {
  d <- make_reg(150)
  x2 <- d$x
  colnames(x2) <- c("y", "x")
  run <- function(x) {
    set.seed(1)
    suppressWarnings(RAHyRL(x, d$y))
  }
  expect_equal(run(x2)$w, run(d$x)$w)
  expect_equal(colnames(run(x2)$x_new), c("y", "x"))
})

test_that("output is consistent for all methods", {
  d <- make_reg(201)
  phi <- relevance_PCHIP(d$y)$rel
  phi[d$y == median(d$y)] <- 1 # the median itself is never rare
  for (nm in names(methods_reg)) {
    m <- suppressWarnings(methods_reg[[nm]](d$x, d$y, phi = phi))
    expect_equal(m$phi, phi, info = nm)
    i <- match(m$y_original, d$y)
    expect_equal(sort(i), 1:201, info = nm)
    expect_equal(m$x_original, d$x[i, ], info = nm)
    expect_equal(m$phi_original, phi[i], info = nm)
    expect_false(is.unsorted(as.integer(m$groups_original)), info = nm)
    expect_equal(nrow(m$x_new), length(m$y_new), info = nm)
    expect_length(m$groups_new, length(m$y_new))
    expect_equal(sum(m$groups_new %in% c("lowerSyn", "upperSyn")), length(m$y_syn))
    # groups are balanced
    n_up <- sum(m$groups_new %in% c("upperRare", "upperSyn"))
    expect_lte(abs(n_up - sum(m$groups_new == "notRare_undersampled")), 1)
  }
})

test_that("vectors, data frames, no rare and single rare samples work", {
  set.seed(1)
  x <- matrix(rnorm(200), 100)
  y_flat <- seq(-1, 1, length = 100)
  y_one <- c(seq(-1, 1, length = 99), 11)
  for (nm in names(methods_reg)) {
    f <- function(...) suppressWarnings(methods_reg[[nm]](...))
    m <- f(x, y_flat)
    expect_equal(sort(m$y_new), y_flat, info = nm)
    expect_equal(dim(m$x_syn), c(0, 2), info = nm)
    m <- f(data.frame(a = x[, 1], b = x[, 2]), y_one)
    expect_equal(sum(m$groups_new == "upperSyn"), 49, info = nm)
    expect_equal(colnames(m$x_new), c("a", "b"), info = nm)
    expect_false(anyNA(m$x_new) || anyNA(m$y_new), info = nm)
    expect_equal(ncol(f(x[, 1], y_one)$x_new), 1, info = nm)
  }
  for (a in c("minority", "majority")) {
    expect_false(anyNA(GSMOTER(x, y_one, alpha_sel = a)$x_new))
  }
})

test_that("invalid input gives an informative error", {
  d <- make_reg(100)
  x_na <- d$x
  x_na[3, 1] <- NA
  for (f in methods_reg) {
    expect_error(f(d$x, factor(d$y > 0)), "SMOTE\\(\\)")
    expect_error(f(data.frame(d$x, g = factor(rep(1:2, 50))), d$y), "numeric")
    expect_error(f(x_na, d$y), "missing")
    expect_error(f(d$x, d$y[-1]), "same number")
    expect_error(f(d$x, c(rep(0, 90), 1:10)), "interquartile")
    expect_error(f(d$x, d$y, phi = 1:3), "phi")
    expect_error(f(d$x, d$y + (1:100 > 50) * 20, phi = rep(1, 100)), "all samples are rare")
  }
  expect_error(SMOTE(d$x, d$y), "SMOTER")
  expect_error(RAHyRL(d$x, d$y, type = 3), "type")
})

test_that("RAHyRL replicates when all rare samples are noise", {
  set.seed(1)
  rare <- matrix(rnorm(60), 20)
  notRare <- matrix(rnorm(300, 3), 100)
  expect_warning(
    s <- imbalanceKit:::generate_RAHyRL(rare, notRare, rep(1, 20), 20, 5, rep(TRUE, 20),
                                        rep(FALSE, 100), "upperRare"),
    "replicated")
  expect_equal(nrow(s), 20)
})

test_that("RAHyRL selects neighbours by their own relevance", {
  # sample 1 is noise, so the rows of the clean data are shifted by one
  rare <- rbind(c(0, 0, 10), c(1, 0, 20), c(0, 2, 30))
  notRare <- cbind(100 + 1:10, 0, 0)
  set.seed(1)
  s <- imbalanceKit:::generate_RAHyRL(rare, notRare, c(1, 0, 1), 150, 2,
                                      c(TRUE, FALSE, FALSE), rep(FALSE, 10), "upperRare")
  expect_gt(sum(s[, 1] == 0 & s[, 2] > 0), 30)
  expect_equal(sum(s[, 1] > 0 & s[, 2] == 0), 0)
})

test_that("SMOGN and GSMOTER use the right neighbours", {
  # neighbours are never closer than half of the median distance: only noise
  rare <- cbind(diag(c(1, 1.1, 1.2, 1.3)), 0)
  set.seed(1)
  s <- imbalanceKit:::generate_SMOGN(rare, 20, k = 3, pert = 0.02)
  d <- apply(s[, 1:4], 1, function(m) min(sqrt(colSums((t(rare[, 1:4]) - m)^2))))
  expect_lt(max(d), 0.1)
  # with full deformation samples lie on the line to the nearest not rare sample
  s <- imbalanceKit:::generate_GSMOTER(rbind(c(0, 0, 0), c(0.1, 0, 0)),
                                       rbind(c(1, 0, 0), c(0, 2, 0), c(0, 3, 0)),
                                       20, 1, "majority", 1, 1)
  expect_equal(max(abs(s[, 2])), 0)
})

test_that("relevance functions", {
  set.seed(1)
  y <- rexp(200)
  r <- relevance_density(y, h = 0.2)$rel
  expect_equal(relevance_density(y * 100, h = 20)$rel, r)
  expect_equal(relevance_density(y, y_new = y[1:3], h = 0.2)$rel, r[1:3])
  d <- stats::density(y, bw = 0.2, n = 2^14)
  expect_equal(imbalanceKit:::gaussian_kde(y, y, 0.2), approx(d$x, d$y, y)$y,
               tolerance = 1e-3)

  y <- c(seq(0, 1, length = 100), 5)
  S <- relevance_PCHIP(y)$rel_model$pars$S_points
  expect_equal(relevance_PCHIP(y, y_new = S[[1]] - 0.01)$rel, 0)
  expect_equal(relevance_PCHIP(y, y_new = S[[3]] + 0.01)$rel, 1)
  expect_equal(relevance_PCHIP(0:10, y_new = c(0, 5, 10), S_points = c(0, 5, 10),
                               S_phi = c(1, 0, 1), S_der = c(-0.1, 0, 0.1))$rel,
               c(1, 0, 1))

  y <- 101:200
  expect_equal(relevance_sigmoid(y, y_new = c(110, 190), adj_points = c(110, 190))$rel,
               c(0.5, 0.5))
  expect_lt(relevance_sigmoid(y, y_new = median(y))$rel, 0.01)
})

test_that("metrics for regression", {
  expect_equal(WMSE(1:3, c(1, 2, 5), phi = c(1, 1, 2)), 2)
  expect_equal(WSSE(1:3, c(1, 2, 5)), 4)
  expect_equal(WMAD(1:3, c(1, 2, 5), phi = c(1, 1, 2)), 1)
  expect_equal(WMAPE(c(-10, -20), c(-5, -10)), 0.5)
  expect_error(WMSE(1:3, 1:2), "length")

  set.seed(3)
  y_train <- c(rnorm(200), 6, 7, -6, -7)
  y_true <- c(5, 6, -5, -6, 0.3)
  y_pred <- c(3, 7, -2, -7, 0.1)
  for (f in list(MU, NMU, precisionReg, recallReg, Fbeta)) {
    expect_equal(f(y_true, y_pred, y_train), f(-y_true, -y_pred, -y_train))
  }
  for (f in list(precisionReg, recallReg, Fbeta)) {
    expect_equal(f(y_true, y_true, y_train), 1)
  }
})

test_that("analyzeImbalance counts the groups", {
  y <- c(seq(-1, 1, length = 99), 11)
  m <- analyzeImbalance(1:100, y)
  expect_equal(c(m$n_lowerRare, m$n_notRare, m$n_upperRare), c(0, 99, 1))
  expect_equal(c(m$imbRate, m$imbRate_upper, m$min_y_upperRare), c(99, 99, 11))
  expect_true(is.na(m$imbRate_lower))
  expect_output(analyzeImbalance(1:100, y, verbose = TRUE), "n_upperRare: 1")
})

test_that("WERCS samples with relevance weights in the whole data", {
  n <- 20000
  phi <- rep(c(0, 0.2, 0.6, 1), n / 4)
  y <- seq_len(n) # identifies the sample
  set.seed(1)
  m <- WERCS(y, y, phi = phi, O = 0.5, U = 0.5)
  expect_length(m$y_syn, n / 2)
  share <- as.vector(table(factor(phi[m$y_syn], c(0, 0.2, 0.6, 1)))) / (n / 2)
  expect_equal(share, c(0, 0.2, 0.6, 1) / 1.8, tolerance = 0.03)

  kept <- m$y_new[seq_len(length(m$y_new) - n / 2)]
  expect_false(anyDuplicated(kept) > 0)
  # P(never drawn) = exp(-U n w_i / sum(w))
  p_kept <- as.vector(table(factor(phi[kept], c(0, 0.2, 0.6, 1)))) / (n / 4)
  w <- 1 - c(0, 0.2, 0.6, 1)
  expect_equal(p_kept, exp(-0.5 * 4 * w / sum(w)), tolerance = 0.03)

  expect_equal(m$x_new[, 1], m$y_new)
  expect_setequal(levels(m$groups_new),
                  c("lowerRare", "lowerSyn", "notRare_undersampled", "notRareSyn",
                    "upperRare", "upperSyn"))
  g <- as.character(m$groups_new)
  expect_true(all(phi[m$y_new[grepl("notRare", g)]] <= 0.5))
})

test_that("WERCS limits", {
  d <- make_reg(100)
  expect_warning(m <- WERCS(d$x, d$y, phi = rep(0, 100)), "not changed")
  expect_equal(sort(m$y_new), sort(d$y))
  expect_equal(dim(m$x_syn), c(0, 2))
  expect_length(WERCS(d$x, d$y, phi = rep(1, 100))$y_new, 150)
  expect_error(WERCS(d$x, d$y, phi = rep(2, 100)), "between 0 and 1")
  expect_error(WERCS(d$x, d$y, O = -1), "non-negative")
})

test_that("SERA is the area under the squared error-relevance curve", {
  set.seed(1)
  y <- rnorm(50)
  pred <- y + rnorm(50)
  phi <- runif(50)
  t <- (seq_len(1e5) - 0.5) / 1e5
  err <- (y - pred)^2
  area <- mean(vapply(t, function(v) sum(err[phi >= v]), 0))
  expect_equal(SERA(y, pred, phi), area, tolerance = 1e-4)
  expect_equal(SERA(y, pred, rep(1, 50)), sum(err))
  expect_equal(WSSE(y, pred, phi), SERA(y, pred, phi) / mean(phi))
  expect_error(SERA(y, pred, phi * 2), "between 0 and 1")
})
