# Piecewise Cubic Hermite Interpolating Polynomials

Relevance function using piecewise cubic Hermite interpolating
polynomials (PCHIP)

## Usage

``` r
relevance_PCHIP(
  y,
  y_new = y,
  coef = 1.5,
  S_points = NULL,
  S_phi = NULL,
  S_der = NULL
)
```

## Arguments

- y:

  target values.

- y_new:

  new target values for calculating relevance values. Default is y.

- coef:

  coefficient for IQR outlier range. Default is 1.5.

- S_points:

  a numeric vector of length 3. They are control points in y. Lower than
  first value are lower rare, higher than third value are upper rare
  area. Middle value is median and have zero relevance. Default is NULL
  and automatically decided based on IQR statistics.

- S_phi:

  relevance values for respected points given in S_points. Default is
  NULL and automatically decided.

- S_der:

  derivative of relevance values for respected points given in S_points.
  If extreme points are given in S_points, all three values should be
  zero. Default is NULL, which means all values are zero.

## Value

a list.

- rel:

  relevance values of `y_new`.

- rel_model:

  method and parameters.

## Details

`relevance_PCHIP` is the most popular relevance function. It is used to
determine rare and not rare values in a regression problem. It
calculates interpolation values to determine weights of samples based on
given bumps (S_points).

If the interquartile range of `y` is zero, the control points cannot be
determined and `S_points` must be given.

## References

Torgo, L., & Ribeiro, R. (2007). Utility-based regression. In Knowledge
Discovery in Databases: PKDD 2007 (pp. 597-604). Springer.

## Author

Fatih Saglam, saglamf89@gmail.com

## Examples

``` r
### regression dataset
x <- rnorm(100)
err <- rnorm(100)
y <- 2 + x^2 + err

### relevance values
rel <- relevance_PCHIP(y)$rel
plot(y, rel)

```
