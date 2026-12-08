# The first ten samples of the class have an exact copy in the other class, the
# other ten are far away from the other class.
x_pos <- cbind(a = c(1:10, 101:110), b = 0)
x_neg <- x_pos[1:10, ]
has_copy <- rep(c(TRUE, FALSE), each = 10)

test_that("a copy of another class is counted as the nearest neighbour", {
  expect_equal(imbalanceKit:::safe_levels(x_pos, x_neg, 1), as.numeric(!has_copy))

  set.seed(1)
  expect_equal(imbalanceKit:::generate_ADASYN(x_pos, x_neg, 50, k = 1)$C,
               ifelse(has_copy, 5, 0))
  expect_equal(imbalanceKit:::generate_RSLSMOTE(x_pos, x_neg, 50, k2 = 1)$C,
               ifelse(has_copy, 0, 5))
  expect_equal(imbalanceKit:::generate_RadiusSMOTE(x_pos, x_neg, 50, k = 1)$n_safe, 10)
})

test_that("BLSMOTE finds all borderline samples with copies", {
  # pairs (i, i + 0.1) of the class, all with copies in the other class: one of the
  # three nearest neighbours is of the class, so all samples are borderline
  x <- cbind(c(1:10, 1:10 + 0.1), 0)
  for (type in c("type1", "type2")) {
    set.seed(1)
    x_syn <- imbalanceKit:::generate_BLSMOTE(x, x, 500, k1 = 1, k2 = 3, type = type)$x_syn
    expect_setequal(floor(x_syn[, 1] + 1e-8), 1:10)
  }
})

test_that("SMOTEWB stops at a copy of another class", {
  # no sample is noise
  local_mocked_bindings(boosted_weights = function(x, ...) rep(0, nrow(x)),
                        .package = "imbalanceKit")
  set.seed(1)
  m <- imbalanceKit:::generate_SMOTEWB(x_pos, x_neg, 50, k_max = 1)
  expect_equal(m$k, as.numeric(!has_copy))
  expect_equal(m$fl, ifelse(has_copy, "lonely", "good"))
})

test_that("UGO flags samples with a copy of another class as noise", {
  # the copied samples and their copies
  x <- rbind(x_pos, x_neg, cbind(201:210, 0))
  y <- factor(rep(c("pos", "neg"), each = 20))
  set.seed(1)
  m <- UGO(x, y, k_noise = 1, pen_noise = 1)
  expect_equal(unname(m$i_noise), rep(c(TRUE, FALSE, TRUE, FALSE), each = 10))
})

test_that("RAHyRL does not interpolate past a not rare copy", {
  rare <- cbind(x_pos[1:10, ], y = 11:20)
  notRare <- cbind(x_neg, y = 0)
  set.seed(1)
  syn <- imbalanceKit:::generate_RAHyRL(rare, notRare, phi_rare = rep(1, 10), n_syn = 50,
                                        k_max = 3, noise_rare = rep(FALSE, 10),
                                        noise_notRare = rep(FALSE, 10), label = "upper")
  # no rare neighbour before the copy: the samples are replicated
  expect_true(all(syn[, 3] %in% rare[, "y"]))
  expect_equal(syn[, 1], syn[, 3] - 10)
})
