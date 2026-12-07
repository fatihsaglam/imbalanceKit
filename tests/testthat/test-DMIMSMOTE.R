make_missing <- function(d, seed = 1) {
  set.seed(seed)
  x <- d$x
  x[runif(nrow(x)) < 0.25, 1] <- NA
  x[runif(nrow(x)) < 0.10, 2] <- NA
  x
}

test_that("DMIMSMOTE imputes missing values and balances the classes", {
  skip_if_not_installed("mice")
  d <- make_imbalanced()
  x_miss <- make_missing(d)
  set.seed(1); m <- DMIMSMOTE(x_miss, d$y)
  set.seed(1); m2 <- DMIMSMOTE(as.data.frame(x_miss), d$y)
  expect_equal(as.vector(table(m$y_new)), c(200L, 200L))
  expect_false(anyNA(m$x_new))
  expect_equal(dim(m$x_syn), c(180L, 2L))
  expect_equal(colnames(m$x_new), colnames(d$x))
  expect_equal(unname(m$x_new), unname(m2$x_new))
  # observed values are not changed
  observed <- !is.na(x_miss)
  expect_identical(unname(m$x_new[1:220, ][observed]), unname(d$x[observed]))
})

test_that("DMIMSMOTE reduced versions and input checks work", {
  d <- make_imbalanced()
  for (mim in c(TRUE, FALSE)) for (relocate in c(TRUE, FALSE)) {
    m <- DMIMSMOTE(d$x, d$y, mim = mim, relocate = relocate, epochs = 5)
    expect_equal(dim(m$x_syn), c(180L, 2L))
    expect_length(m$loss$positive, 5)
    expect_null(m$loss$negative)
  }
  expect_error(DMIMSMOTE(d$x, d$y, lr = 0), "lr")
  expect_error(DMIMSMOTE(d$x, d$y, epochs = 0), "epochs")
  y_na <- d$y; y_na[1] <- NA
  expect_error(DMIMSMOTE(d$x, y_na), "missing")
  # the other resamplers still reject missing values
  x_na <- d$x; x_na[1, 1] <- NA
  expect_error(SMOTE(x_na, d$y), "missing")
  x_na[, 1] <- NA
  skip_if_not_installed("mice")
  expect_error(DMIMSMOTE(x_na, d$y), "observed")
})

test_that("DMIMSMOTE samples stay within the safe radius", {
  d <- make_imbalanced()
  set.seed(2)
  m <- DMIMSMOTE(d$x, d$y)
  x_pos <- d$x[d$y == "positive", ]; x_neg <- d$x[d$y == "negative", ]
  r <- FNN::get.knnx(x_neg, x_pos, k = 1)$nn.dist[, 1]
  ratio <- sweep(imbalanceKit:::cross_dist(x_pos, m$x_syn), 1, r, "/")
  expect_true(all(apply(ratio, 2, min) <= 1 + 1e-8))
  # samples that coincide with a class sample do not give NaN
  expect_equal(imbalanceKit:::relocate_safe(x_pos, x_neg, x_pos), x_pos)
})

test_that("the encoder-decoder learns and handles small classes", {
  d <- make_imbalanced(n_pos = 100)
  set.seed(3)
  loss <- DMIMSMOTE(d$x, d$y, epochs = 300, lr = 0.01)$loss$positive
  expect_lt(loss[300], loss[1] / 5)
  d <- make_imbalanced(n_pos = 2)
  expect_equal(nrow(DMIMSMOTE(d$x, d$y, latent_dim = 1)$x_syn), 198)
  d <- make_imbalanced(n_pos = 1)
  expect_warning(DMIMSMOTE(d$x, d$y), "single sample")
})

test_that("train_on: the default is the published method, 'all' uses the other classes", {
  d <- make_imbalanced()
  # other classes far away: with relocate = FALSE they only matter for "all"
  x2 <- d$x
  x2[d$y == "negative", ] <- x2[d$y == "negative", ] - 3
  run <- function(x, ...) {
    set.seed(4)
    DMIMSMOTE(x, d$y, relocate = FALSE, epochs = 10, ...)$x_syn
  }
  expect_identical(run(d$x), run(d$x, train_on = "class"))
  expect_identical(run(d$x), run(x2))
  expect_false(identical(run(d$x, train_on = "all"), run(x2, train_on = "all")))
  m <- DMIMSMOTE(d$x, d$y, train_on = "all")
  expect_equal(as.vector(table(m$y_new)), c(200L, 200L))
  expect_error(DMIMSMOTE(d$x, d$y, train_on = "minority"))
})
