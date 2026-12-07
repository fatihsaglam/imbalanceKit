# brute force neighbours from the full distance matrix
nn_ref <- function(x, k) {
  D <- as.matrix(stats::dist(x))
  diag(D) <- Inf
  t(apply(D, 1, function(d) order(d)[seq_len(k)]))
}

make_three <- function() {
  set.seed(1)
  n <- c(100, 40, 20)
  list(x = matrix(rnorm(sum(n) * 2), ncol = 2, dimnames = list(NULL, c("a", "b"))) +
         rep(c(0, 1.5, 3), n),
       y = factor(rep(c("c1", "c2", "c3"), n)))
}

test_that("neighbours exclude the sample itself, also with duplicates", {
  set.seed(1)
  x <- matrix(rnorm(60), ncol = 2)
  expect_equal(imbalanceKit:::knn_others(x, 1:30, 4)$index, unname(nn_ref(x, 4)))
  x <- x[c(1:30, 1:30, 1:5), ]
  nn <- imbalanceKit:::knn_others(x, 1:65, 3)
  expect_false(any(nn$index == row(nn$index)))
  expect_true(all(nn$dist[, 1] == 0))
})

test_that("SMOTETomek and SMOTEENN remove the right samples", {
  d <- make_three()
  set.seed(2); m0 <- SMOTE(d$x, d$y)
  y0 <- as.character(m0$y_new)

  nn <- nn_ref(m0$x_new, 1)[1, ]
  link <- nn[nn] == seq_along(nn) & y0[nn] != y0
  nn3 <- nn_ref(m0$x_new, 3)
  noise <- sapply(seq_along(y0), function(i) sum(y0[nn3[i, ]] != y0[i]) >= 2)
  expect_gt(sum(link), 0)
  expect_gt(sum(noise), 0)

  for (remove in c("both", "majority")) {
    for (nm in c("SMOTETomek", "SMOTEENN")) {
      out <- if (nm == "SMOTETomek") link else noise
      if (remove == "majority") out <- out & y0 == "c1"
      set.seed(2); m <- get(nm)(d$x, d$y, remove = remove)
      expect_equal(m$x_new, m0$x_new[!out, ], info = nm)
      expect_equal(m$y_new, m0$y_new[!out], info = nm)
      expect_equal(m$x_syn, m0$x_syn[!out[-(1:160)], ], info = nm)
      expect_equal(length(m$y_syn), nrow(m$x_syn), info = nm)
      expect_equal(sum(m$n_removed), sum(out), info = nm)
      expect_equal(levels(m$y_new), levels(d$y), info = nm)
    }
  }
  expect_equal(nrow(SMOTETomek(as.data.frame(d$x), d$y, ovRate = 0)$x_syn), 0)
  expect_error(SMOTEENN(d$x, d$y, k_enn = 0), "k_enn")
})

test_that("a class that is removed completely gives a warning", {
  x <- rbind(matrix(rnorm(80), ncol = 2), c(0, 0))
  y <- factor(rep(c("a", "b"), c(40, 1)))
  expect_warning(m <- SMOTEENN(x, y, ovRate = 0), "removed: b")
  expect_equal(levels(m$y_new), c("a", "b"))
})

test_that("NEATER follows the replicator dynamics", {
  d <- make_three()
  set.seed(3); m0 <- SMOTE(d$x, d$y)
  m <- NEATER(d$x, d$y, m0$x_syn, m0$y_syn, k_neater = 4, n_iter = 15, alpha = 0.5)

  # reference: plain loops, class c3 against the others
  s <- m0$x_syn[m0$y_syn == "c3", ]
  x_all <- rbind(d$x, s)
  D <- as.matrix(stats::dist(x_all)); diag(D) <- Inf
  p <- c(as.numeric(d$y == "c3"), rep(0.5, nrow(s)))
  for (it in 1:15) {
    p_new <- p
    for (i in 160 + seq_len(nrow(s))) {
      nb <- order(D[i, ])[1:4]
      w <- 1 / (1 + D[i, nb]^2)
      u1 <- sum(w * p[nb]); u0 <- sum(w * (1 - p[nb]))
      p_new[i] <- p[i] * (0.5 + u1) / (0.5 + p[i] * u1 + (1 - p[i]) * u0)
    }
    p <- p_new
  }
  expect_equal(m$prob[m0$y_syn == "c3"], unname(p[-(1:160)]))
  expect_equal(m$x_syn, m0$x_syn[m$prob > 0.5, ])
  expect_equal(m$x_new, rbind(d$x, m$x_syn))
  expect_equal(sum(m$n_removed), nrow(m0$x_syn) - nrow(m$x_syn))
})

test_that("NEATER removes samples among another class and keeps safe ones", {
  set.seed(4)
  x <- rbind(matrix(rnorm(200), ncol = 2), matrix(rnorm(40, 10), ncol = 2))
  y <- factor(rep(c("neg", "pos"), c(100, 20)))
  x_syn <- rbind(c(0, 0), c(10, 10))
  m <- NEATER(x, y, x_syn, c("pos", "pos"))
  expect_equal(m$prob > 0.5, c(FALSE, TRUE))
  expect_equal(unname(m$x_syn), matrix(10, 1, 2))
  expect_equal(nrow(NEATER(x, y, x_syn[0, ], character(0))$x_new), 120)
  expect_error(NEATER(x, y, x_syn, c("pos", "other")), "not in y")
  expect_error(NEATER(x, y, x_syn, c("pos", "pos"), alpha = 0), "alpha")
})

test_that("oversampleNEATER passes k to the base method", {
  d <- make_imbalanced()
  set.seed(5); m0 <- SMOTE(d$x, d$y, k = 2)
  ref <- NEATER(d$x, d$y, m0$x_syn, m0$y_syn)
  set.seed(5); m <- oversampleNEATER(d$x, d$y, k = 2)
  expect_equal(m, ref)
  expect_error(oversampleNEATER(d$x, d$y, method = "none"), "method")
})
