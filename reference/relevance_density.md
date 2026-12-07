# Relevance function based on density

Relevance value generation using kernel density estimation

## Usage

``` r
relevance_density(
  y,
  y_new = y,
  h = NULL,
  alpha = 1,
  bw_method = "ucv",
  epsilon = 1e-10
)
```

## Arguments

- y:

  target values.

- y_new:

  new target values for calculating relevance values. Default is y.

- h:

  bandwith value for kernel density estimation. Default is NULL. If
  NULL, it is estimated based on `method`.

- alpha:

  coefficient of density. Takes value in \\(0,\infty)\\. Higher values
  mean less rare values. Lower values mean more rare values. Default is
  1.

- bw_method:

  method to be used in estimating bandwidth. Default is unbiased cross
  validation, `"ucv"`. Others are `"bcv"`, `"nrd"`, `"nrd0"` and `"SJ"`,
  see [`bw.nrd`](https://rdrr.io/r/stats/bandwidth.html).

- epsilon:

  the lowest possible relevance value. Default is \\1e-10\\.

## Value

a list.

- rel:

  relevance values of `y_new`.

- rel_model:

  method and parameters.

## Details

`relevance_density` is a relevance function. It is used to determine
rare and not rare values in a regression problem. It calculates kernel
densities and inverse of densities are considered relevance values
(Steininger et al., 2021).

## References

Steininger, M., Kobs, K., Davidson, P., Krause, A., & Hotho, A. (2021).
Density-based weighting for imbalanced regression. Machine Learning,
110, 2187-2211.

## Author

Fatih Saglam, saglamf89@gmail.com

## Examples

``` r

### regression dataset
x <- rnorm(100)
err <- rnorm(100)
y <- 2 + x^2 + err

### relevance values
rel <- relevance_density(y)$rel
plot(y, rel)

```
