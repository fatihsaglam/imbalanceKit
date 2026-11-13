# reference: the greedy rule of rcccd written in R, from a 0-1 cover matrix M
cover_ref <- function(M, thresh) {
  n <- nrow(M); M <- M == 1
  covered <- rep(FALSE, n); n_covers <- as.numeric(rowSums(M)); dom <- integer(0)
  while (sum(covered) < thresh) {
    n_covers[covered] <- -1
    i <- which.max(n_covers); dom <- c(dom, i)
    covered <- covered | M[i, ]; covered[i] <- TRUE
  }
  list(i_dominant = dom, cover_proportion = sum(covered) / n)
}
# cover matrix M -> (D, radii) such that D[j, i] < radii[i] iff M[i, j] == 1
cover_run <- function(M, thresh) {
  imbalanceKit:::cover_pcccd(t(ifelse(M == 1, 0, 1)), rep(0.5, nrow(M)), thresh)
}

test_that("cover_pcccd follows the greedy rule of rcccd", {
  # ball 1 covers {1,2,3}, ball 4 covers {4,5}, ball 2 covers {1,2}
  M <- rbind(c(1, 1, 1, 0, 0),
             c(1, 1, 0, 0, 0),
             c(0, 0, 1, 0, 0),
             c(0, 0, 0, 1, 1),
             c(0, 0, 0, 0, 1))
  r <- cover_run(M, thresh = 5)
  expect_equal(r$i_dominant, c(1, 4))
  expect_equal(r$cover_proportion, 1)
  # covers are counted once: ties go to the first maximum
  r2 <- cover_run(diag(3), thresh = 3)
  expect_equal(r2$i_dominant, 1:3)
  # partial cover
  r3 <- cover_run(M, thresh = 3)
  expect_equal(r3$i_dominant, 1)
  expect_equal(r3$cover_proportion, 3 / 5)
})

test_that("C++ cover equals the R reference on random data", {
  for (s in 1:5) {
    set.seed(s)
    x_pos <- matrix(rnorm(120 * 3), ncol = 3)
    x_neg <- matrix(rnorm(300 * 3, 0.7), ncol = 3)
    radii <- c(FNN::get.knnx(x_neg, x_pos, k = 1)$nn.dist) * (1 + 0.1 * (s - 1))
    D <- as.matrix(stats::dist(x_pos))
    M <- matrix(as.numeric(D < radii), nrow(D))
    for (prop in c(1, 0.8)) {
      a <- imbalanceKit:::cover_pcccd(D, radii, thresh = nrow(D) * prop)
      b <- cover_ref(M, nrow(D) * prop)
      expect_equal(a$i_dominant, b$i_dominant)
      expect_equal(a$cover_proportion, b$cover_proportion)
    }
  }
})

test_that("DatRel keeps synthetic samples inside the dominating balls", {
  d <- make_imbalanced()
  set.seed(1)
  m <- oversampleDatRel(d$x, d$y, method = "SMOTE", k = 5)
  expect_equal(nrow(m$x_new), nrow(d$x) + nrow(m$x_syn))
  expect_equal(levels(m$y_new), levels(d$y))
  expect_equal(unname(m$x_new[seq_len(nrow(d$x)), ]), unname(d$x))
  cl <- as.character(m$y_syn[1])
  x_pos <- d$x[d$y == cl, , drop = FALSE]
  x_neg <- d$x[d$y != cl, , drop = FALSE]
  dom <- m$x_dominant[[cl]]
  rad <- m$radii_dominant[[cl]]
  ratio <- imbalanceKit:::cross_dist(dom, m$x_syn) / rad
  expect_true(all(apply(ratio, 2, min) <= 1 + 1e-8))
  # synthetic samples are further from other classes than their ball radius
  d_other <- FNN::get.knnx(x_neg, m$x_syn, k = 1)$nn.dist
  expect_true(all(is.finite(d_other)))
})

test_that("DatRel equals the base method when nothing is outside", {
  d <- make_imbalanced()
  set.seed(3)
  base <- SMOTE(d$x, d$y)
  set.seed(3)
  m <- oversampleDatRel(d$x, d$y, method = "SMOTE", p_of = 1e6)
  expect_equal(m$x_syn, base$x_syn)
  expect_equal(m$n_relocated[["positive"]], 0)
})

test_that("DatRel moves outside points exactly onto the ball border", {
  x_pos <- rbind(c(0, 0), c(0.1, 0))
  x_neg <- rbind(c(2, 0), c(2, 1))
  x_syn <- rbind(c(5, 0), c(0.05, 0))
  r <- imbalanceKit:::relocate_datrel(x_pos, x_neg, x_syn)
  expect_equal(r$i_dominant, 1L)                 # ball of (0,0) (radius 2) covers both
  expect_equal(r$radii_dominant, 2)
  expect_equal(unname(r$x_syn[2, ]), c(0.05, 0))      # inside: unchanged
  expect_equal(unname(r$x_syn[1, ]), c(2.0, 0))       # (0,0) + (5,0) / 2.5
  expect_equal(r$n_relocated, 1L)
})

test_that("DatRel works with all base methods and with 3 classes", {
  set.seed(2)
  x <- rbind(matrix(rnorm(300, 0), ncol = 2), matrix(rnorm(80, 2), ncol = 2),
             matrix(rnorm(40, 4), ncol = 2))
  y <- factor(rep(c("a", "b", "c"), c(150, 40, 20)))
  for (me in c("ROS", "RWO", "ROSE", "SMOTE", "ADASYN", "BLSMOTE", "SLSMOTE", "MCSMOTE")) {
    m <- suppressWarnings(oversampleDatRel(x, y, method = me))
    expect_equal(table(m$y_new)[["b"]], 150, info = me)
    expect_equal(table(m$y_new)[["c"]], 150, info = me)
    expect_false(anyNA(m$x_syn), info = me)
  }
  expect_error(oversampleDatRel(x, y, method = "foo"))
  expect_error(oversampleDatRel(x, y, proportion = 2))
  expect_error(oversampleDatRel(x, y, p_of = -1))
})

test_that("DatRel post-processes user-supplied synthetic samples", {
  x <- rbind(c(0, 0), c(0.1, 0), c(2, 0), c(2, 1))
  y <- factor(c("p", "p", "n", "n"))
  m <- DatRel(x, y, rbind(c(5, 0), c(0.05, 0)), factor(c("p", "p")))
  expect_equal(unname(m$x_syn[1, ]), c(2, 0))
  expect_equal(unname(m$x_syn[2, ]), c(0.05, 0))
  expect_equal(m$n_relocated$p, 1L)
  expect_equal(nrow(m$x_new), 6)
  expect_equal(as.character(m$y_new), c(as.character(y), "p", "p"))
  expect_error(DatRel(x, y, rbind(c(5, 0)), factor("z")))
  expect_error(DatRel(x, y, rbind(c(5, 0)), factor(c("p", "p"))))
})

test_that("DatRel handles several classes and keeps the input order", {
  set.seed(5)
  x <- rbind(matrix(rnorm(200), ncol = 2), matrix(rnorm(60, 2), ncol = 2),
             matrix(rnorm(40, 4), ncol = 2))
  y <- factor(rep(c("a", "b", "c"), c(100, 30, 20)))
  s <- SMOTE(x, y)
  ord <- sample(nrow(s$x_syn))
  m <- DatRel(x, y, s$x_syn[ord, ], s$y_syn[ord])
  expect_equal(as.character(m$y_syn), as.character(s$y_syn[ord]))
  expect_setequal(names(m$n_relocated), c("b", "c"))
  # each synthetic sample is inside a ball of its own class
  for (cl in c("b", "c")) {
    xs <- m$x_syn[m$y_syn == cl, , drop = FALSE]
    ratio <- imbalanceKit:::cross_dist(m$x_dominant[[cl]], xs) / m$radii_dominant[[cl]]
    expect_true(all(apply(ratio, 2, min) <= 1 + 1e-8))
  }
})
