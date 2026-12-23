test_that("distant neighbours are left out of the local fit", {
  set.seed(1)
  x <- rbind(matrix(rnorm(16), ncol = 2), c(50, -50))
  keep <- imbalanceKit:::comedian_inliers(x)
  expect_false(keep[9])
  expect_gte(sum(keep), 5)

  m <- imbalanceKit:::fit_local_normal(x)
  expect_equal(m$center, colMeans(x[keep, ]))
  expect_equal(crossprod(m$root), cov(x[keep, ]))
})

test_that("all neighbours are used if the robust fit is not possible", {
  # most samples are the same point
  x <- rbind(matrix(1, 4, 2), c(2, 3))
  m <- imbalanceKit:::fit_local_normal(x)
  expect_true(all(is.finite(m$center)) && all(is.finite(m$root)))
  # only copies: the synthetic samples are copies too
  m <- imbalanceKit:::fit_local_normal(matrix(1, 5, 2))
  expect_equal(m$center, c(1, 1))
  expect_equal(m$root, matrix(0, 2, 2))
})

test_that("synthetic samples follow the local normal distribution", {
  # k = n - 1 leaves one sample out; with a class of 4 samples there are 4 fits
  set.seed(2)
  x <- matrix(rnorm(8), ncol = 2)
  fits <- lapply(1:4, function(i) imbalanceKit:::fit_local_normal(x[-i, ]))
  x_syn <- imbalanceKit:::generate_LRDO(x, NULL, 40000, k = 3)$x_syn
  center <- Reduce(`+`, lapply(fits, `[[`, "center")) / 4
  second <- Reduce(`+`, lapply(fits, function(m) crossprod(m$root) + tcrossprod(m$center))) / 4
  expect_equal(colMeans(x_syn), center, tolerance = 0.05)
  expect_equal(crossprod(x_syn) / nrow(x_syn), second, tolerance = 0.05)
})

test_that("LRDO works with more features than neighbours and with one feature", {
  set.seed(3)
  y <- factor(rep(c("a", "b"), c(40, 10)))
  for (p in c(1, 12)) {
    m <- LRDO(matrix(rnorm(50 * p), ncol = p), y, k = 3)
    expect_equal(as.vector(table(m$y_new)), c(40, 40))
    expect_true(all(is.finite(m$x_syn)))
  }
})

test_that("LRDO checks k and handles very small classes", {
  set.seed(4)
  x <- matrix(rnorm(40), ncol = 2)
  y <- factor(rep(c("a", "b"), c(18, 2)))
  expect_error(LRDO(x, y, k = 1), "at least 2")
  expect_warning(m <- LRDO(x, y), "fewer than three")
  expect_equal(nrow(m$x_syn), 16)
  y <- factor(rep(c("a", "b"), c(17, 3)))
  expect_silent(m <- LRDO(x, y))
  expect_equal(nrow(m$x_syn), 14)
})
