test_that("DeepSMOTE learns, handles small classes and checks its input", {
  d <- make_imbalanced(n_pos = 100)
  set.seed(3)
  loss <- DeepSMOTE(d$x, d$y, epochs = 100)$loss
  expect_length(loss, 100)
  expect_lt(loss[100], loss[1] / 2)
  # two samples: the class is smaller than a mini-batch
  d <- make_imbalanced(n_pos = 2)
  expect_equal(nrow(DeepSMOTE(d$x, d$y, epochs = 5, latent_dim = 1)$x_syn), 198)
  d <- make_imbalanced(n_pos = 1)
  expect_warning(DeepSMOTE(d$x, d$y, epochs = 5), "single sample")
  expect_error(DeepSMOTE(d$x, d$y, lr = -1), "lr")
  d$x[1, 1] <- NA
  expect_error(DeepSMOTE(d$x, d$y), "missing")
})

test_that("MIMOTE changes only missing values and works with three classes", {
  skip_if_not_installed("mice")
  set.seed(1)
  n <- c(90, 30, 15)
  x <- matrix(rnorm(sum(n) * 3), ncol = 3, dimnames = list(NULL, c("a", "b", "c")))
  x <- x + rep(1:3, n)
  y <- factor(rep(c("c1", "c2", "c3"), n))
  x_miss <- x
  x_miss[runif(sum(n)) < 0.4, "a"] <- NA
  set.seed(2); m <- MIMOTE(x_miss, y)
  set.seed(2); m2 <- MIMOTE(as.data.frame(x_miss), y)
  expect_equal(unname(m$x_new), unname(m2$x_new))
  expect_equal(as.vector(table(m$y_new)), c(90L, 90L, 90L))
  expect_equal(colnames(m$x_new), colnames(x))
  expect_false(anyNA(m$x_new))
  observed <- !is.na(x_miss)
  expect_identical(unname(m$x_new[seq_len(sum(n)), ][observed]), unname(x[observed]))
  # b and c have no missing values: synthetic samples are copies in these columns,
  # from the same class; imputed values of a differ between the copies
  for (cl in c("c2", "c3")) {
    x_cl <- x_miss[y == cl, ]
    i <- match(m$x_syn[m$y_syn == cl, "b"], x_cl[, "b"])
    expect_false(anyNA(i))
    expect_equal(unname(m$x_syn[m$y_syn == cl, "c"]), unname(x_cl[i, "c"]))
    a_syn <- m$x_syn[m$y_syn == cl, "a"]
    has_a <- !is.na(x_cl[i, "a"])
    expect_equal(unname(a_syn[has_a]), unname(x_cl[i, "a"][has_a]))
    expect_gt(length(unique(a_syn[!has_a])), length(unique(i[!has_a])))
  }
})

test_that("MIMOTE without missing values is random oversampling", {
  d <- make_imbalanced()
  expect_warning(m <- MIMOTE(d$x, d$y), "random oversampling")
  expect_equal(as.vector(table(m$y_new)), c(200L, 200L))
  expect_true(all(m$x_syn[, 1] %in% d$x[d$y == "positive", 1]))
  expect_error(MIMOTE(d$x[, 1, drop = FALSE], d$y), "two columns")
})
