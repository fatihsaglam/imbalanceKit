# Robust Hybrid Resampling for Imbalanced Regression (RA-HyRL, 2026)

Resampling with RA-HyRL for imbalanced regression.

## Usage

``` r
RAHyRL(
  x,
  y,
  thresh_rel = 0.5,
  phi = NULL,
  type = 2,
  perc_ov_lower = NULL,
  perc_ov_upper = NULL,
  perc_un = NULL,
  k_max = NULL,
  n_weak_learner = 50,
  rel_method = "PCHIP",
  regressor = c("lm", "rpart"),
  lr = 1,
  loss = c("linear", "square", "exponential"),
  control = NULL,
  verbose = FALSE,
  ...
)
```

## Arguments

- x:

  feature matrix or dataframe with numeric variables. A vector is used
  as a single feature.

- y:

  numeric target variable.

- thresh_rel:

  relevance threshold. Samples with a higher relevance are rare. Default
  is 0.5.

- phi:

  relevance values of the samples. Default is NULL, which means that
  they are calculated with `rel_method`.

- type:

  boosting used for noise detection: 1 is regression boosting on `y`, 2
  (default) is classification boosting on the three groups.

- perc_ov_lower:

  size of the lower rare group after oversampling, relative to its
  original size. Values below 1 are used as 1. If NULL, it is determined
  so that the nonempty groups have equal sizes.

- perc_ov_upper:

  as `perc_ov_lower`, for the upper rare group.

- perc_un:

  proportion of the not rare samples that are kept. Values above 1 are
  used as 1. If NULL, it is determined so that the nonempty groups have
  equal sizes.

- k_max:

  maximum number of neighbors, one value or one for each of the lower
  and upper rare groups. By default the number of not rare samples
  divided by the size of the rare group, rounded up.

- n_weak_learner:

  number of weak learners for boosting. Default is 50.

- rel_method:

  relevance function: `"PCHIP"` (default), `"density"` or `"sigmoid"`.
  See
  [`relevance_PCHIP`](https://fatihsaglam.github.io/imbalanceKit/reference/relevance_PCHIP.md),
  [`relevance_density`](https://fatihsaglam.github.io/imbalanceKit/reference/relevance_density.md)
  and
  [`relevance_sigmoid`](https://fatihsaglam.github.io/imbalanceKit/reference/relevance_sigmoid.md).
  Ignored if `phi` is given.

- regressor:

  weak learner if `type = 1`: `"lm"` (default) or `"rpart"`.

- lr:

  learning rate if `type = 1`. Default is 1.

- loss:

  loss function if `type = 1`: `"linear"` (default), `"square"` or
  `"exponential"`.

- control:

  settings of the trees, see
  [`rpart.control`](https://rdrr.io/pkg/rpart/man/rpart.control.html).
  By default `minsplit = 20, cp = 0.1` for up to 400 samples and
  `minsplit = 7, cp = 0.01` for more if `type = 2`, and
  `minsplit = 3, cp = 0.01` if `type = 1`. `maxdepth` is 30.

- verbose:

  prints details.

- ...:

  settings of the relevance function.

## Value

a list with the resampled dataset.

- x_new:

  Resampled feature matrix.

- y_new:

  Resampled target variable.

- groups_new:

  Groups of the resampled data.

- x_original:

  Original feature matrix, ordered by group: lower rare, not rare, upper
  rare.

- y_original:

  Original target variable in the same order.

- groups_original:

  Groups in the same order.

- x_syn:

  Generated synthetic data.

- y_syn:

  Target variable of the synthetic data.

- phi:

  Relevance values in the order of `y`.

- phi_original:

  Relevance values in the order of `y_original`.

- rel_model:

  Method and parameters of the relevance function.

- nl_original:

  Noise labels in the order of `y_original`.

- w:

  Boosting weights in the order of `y_original`.

- noise_ratio:

  Proportion of noisy samples.

The last three are NULL if there are no rare samples.

## Details

**Year: 2026.**

RA-HyRL (Saglam & Ulubayova, 2026) detects noisy samples with boosting
weights, as
[`SMOTEWB`](https://fatihsaglam.github.io/imbalanceKit/reference/SMOTEWB.md)
does for classification (Saglam & Cengiz, 2022). The neighbors of a rare
sample end at the first not rare sample. Rare samples and their
neighbors are selected with probabilities proportional to their
relevance. Noisy rare samples without a rare neighbor are not used. Not
rare samples are undersampled with their relevance as weights, and noisy
ones next to a rare sample are removed first. See
[`SMOTER`](https://fatihsaglam.github.io/imbalanceKit/reference/SMOTER.md)
for the groups.

## References

Sağlam, F., & Ulubayova, F. (2026). RA-HyRL: a robust hybrid resampling
method for imbalanced regression with instance labeling. Knowledge and
Information Systems, 68(1), 237.
[doi:10.1007/s10115-026-02846-7](https://doi.org/10.1007/s10115-026-02846-7)

Sağlam, F., & Cengiz, M. A. (2022). A novel SMOTE-based resampling
technique trough noise detection and the boosting procedure. Expert
Systems with Applications, 200, 117023.

## Author

Fatih Saglam, saglamf89@gmail.com

## Examples

``` r
set.seed(1)
x <- rnorm(200)
y <- 2 + x^2 + rnorm(200)

m <- RAHyRL(x, y)
#> Warning: All lowerRare samples are flagged as noise without rare neighbors. They are replicated instead of interpolated.
table(m$groups_new)
#> 
#>            lowerRare             lowerSyn notRare_undersampled 
#>                   15                   52                   67 
#>            upperRare             upperSyn 
#>                   29                   38 

plot(x, y)

plot(m$x_new, m$y_new, col = m$groups_new)

```
