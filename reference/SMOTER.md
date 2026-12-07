# SMOTE for Regression (SMOTER, 2013)

Resampling with SMOTE for imbalanced regression.

## Usage

``` r
SMOTER(
  x,
  y,
  thresh_rel = 0.5,
  phi = NULL,
  perc_ov_lower = NULL,
  perc_ov_upper = NULL,
  perc_un = NULL,
  k = 5,
  rel_method = "PCHIP",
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

- k:

  number of neighbors. Default is 5.

- rel_method:

  relevance function: `"PCHIP"` (default), `"density"` or `"sigmoid"`.
  See
  [`relevance_PCHIP`](https://fatihsaglam.github.io/imbalanceKit/reference/relevance_PCHIP.md),
  [`relevance_density`](https://fatihsaglam.github.io/imbalanceKit/reference/relevance_density.md)
  and
  [`relevance_sigmoid`](https://fatihsaglam.github.io/imbalanceKit/reference/relevance_sigmoid.md).
  Ignored if `phi` is given.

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

## Details

**Year: 2013.**

The samples are divided into three groups. Rare samples have a relevance
above `thresh_rel`; they are lower rare if \\y\\ is below its median and
upper rare if it is above. The other samples are not rare. The not rare
samples are undersampled and both rare groups are oversampled.

A synthetic sample lies between a rare sample and one of its `k` nearest
neighbors from the same group (Torgo et al., 2013). A group with a
single sample is replicated.

## References

Torgo, L., Ribeiro, R. P., Pfahringer, B., & Branco, P. (2013). SMOTE
for regression. In Portuguese Conference on Artificial Intelligence (pp.
378-389). Springer.

## Author

Fatih Saglam, saglamf89@gmail.com

## Examples

``` r
set.seed(1)
x <- rnorm(200)
y <- 2 + x^2 + rnorm(200)

m <- SMOTER(x, y)
table(m$groups_new)
#> 
#>            lowerRare             lowerSyn notRare_undersampled 
#>                   15                   52                   67 
#>            upperRare             upperSyn 
#>                   29                   38 

plot(x, y)

plot(m$x_new, m$y_new, col = m$groups_new)

```
