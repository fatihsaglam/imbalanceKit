# Imbalance of a Numeric Target

Shows which samples are rare under a relevance function and how
imbalanced the data are.

## Usage

``` r
analyzeImbalance(
  x,
  y,
  phi = NULL,
  thresh_rel = 0.5,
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

- phi:

  relevance values of the samples. Default is NULL, which means that
  they are calculated with `rel_method`.

- thresh_rel:

  relevance threshold. Samples with a higher relevance are rare. Default
  is 0.5.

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

a list.

- x_original, y_original, groups_original, phi, phi_original, rel_model:

  As in
  [`SMOTER`](https://fatihsaglam.github.io/imbalanceKit/reference/SMOTER.md).

- imbRate, imbRate_lower, imbRate_upper:

  Number of not rare samples divided by the number of all, lower and
  upper rare samples. NA if there are none.

- max_y_lowerRare, min_y_upperRare:

  Largest lower rare and smallest upper rare target value. NA if there
  are none.

- n_notRare, n_rare, n_lowerRare, n_upperRare:

  Group sizes.

## Details

Useful to see the consequences of a relevance function before
resampling. The groups are explained in
[`SMOTER`](https://fatihsaglam.github.io/imbalanceKit/reference/SMOTER.md).

## Author

Fatih Saglam, saglamf89@gmail.com

## Examples

``` r
set.seed(1)
x <- rnorm(200)
y <- 2 + x^2 + rnorm(200)

m <- analyzeImbalance(x, y, verbose = TRUE)
#> n_notRare: 156
#> n_lowerRare: 15
#> n_upperRare: 29
#> imbRate: 3.545
#> imbRate_lower: 10.4
#> imbRate_upper: 5.379
#> max_y_lowerRare: 0.9545
#> min_y_upperRare: 4.597
m$imbRate
#> [1] 3.545455
```
