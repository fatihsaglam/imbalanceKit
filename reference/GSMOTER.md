# Geometric SMOTE for Regression (GSMOTER, 2022)

Resampling with geometric SMOTE for imbalanced regression.

## Usage

``` r
GSMOTER(
  x,
  y,
  thresh_rel = 0.5,
  phi = NULL,
  perc_ov_lower = NULL,
  perc_ov_upper = NULL,
  perc_un = NULL,
  k = 5,
  alpha_sel = c("combined", "minority", "majority"),
  alpha_trunc = 0.5,
  alpha_def = 0.5,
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

- alpha_sel:

  selection of the surface sample: `"combined"` (default), `"minority"`
  (a rare neighbor) or `"majority"` (the nearest not rare sample).

- alpha_trunc:

  truncation factor in \\\[-1, 1\]\\. Default is 0.5.

- alpha_def:

  deformation factor in \\\[0, 1\]\\. Default is 0.5.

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

**Year: 2022.**

Generates samples in a truncated and deformed ball around a rare sample,
as
[`GSMOTE`](https://fatihsaglam.github.io/imbalanceKit/reference/GSMOTE.md).
Camacho et al. (2022) do not give a complete algorithm and refer to
Douzas & Bacao (2019), so details can differ from their implementation.
Neighbors and synthetic samples are determined in the joint space of the
features and the target, so the results depend on the scale of `y`. See
[`SMOTER`](https://fatihsaglam.github.io/imbalanceKit/reference/SMOTER.md)
for the groups.

## References

Camacho, L., Douzas, G., & Bacao, F. (2022). Geometric SMOTE for
regression. Expert Systems with Applications, 193, 116387.

Douzas, G., & Bacao, F. (2019). Geometric SMOTE a geometrically enhanced
drop-in replacement for SMOTE. Information Sciences, 501, 118-135.

## Author

Fatih Saglam, saglamf89@gmail.com

## Examples

``` r
set.seed(1)
x <- rnorm(200)
y <- 2 + x^2 + rnorm(200)

m <- GSMOTER(x, y)
table(m$groups_new)
#> 
#>            lowerRare             lowerSyn notRare_undersampled 
#>                   15                   52                   67 
#>            upperRare             upperSyn 
#>                   29                   38 

plot(x, y)

plot(m$x_new, m$y_new, col = m$groups_new)

```
