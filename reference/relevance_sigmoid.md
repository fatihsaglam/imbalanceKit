# Relevance function based on sigmoid

Relevance value generation using sigmoid function

## Usage

``` r
relevance_sigmoid(
  y,
  y_new = y,
  coef = 1.5,
  adj_points = NULL,
  delta = 1e-04,
  k = 0.5
)
```

## Arguments

- y:

  target values.

- y_new:

  new target values for calculating relevance values. Default is y.

- coef:

  coefficient for IQR outlier range. Default is \\1.5\\.

- adj_points:

  a numeric vector of length 2. They are control points which represents
  the points where relevance equals \\0.5\\. First value is the lower,
  second is the upper \\0.5\\. They are in the original scale of y.
  Default is NULL and automatically decided based on IQR statistics.

- delta:

  precision value. Default is \\1e-4\\.

- k:

  decay factor. Default is \\0.5\\.

## Value

a list.

- rel:

  relevance values of `y_new`.

- rel_model:

  method and parameters.

## Details

`relevance_sigmoid` is a relevance function. It is used to determine
rare and not rare values in a regression problem. It calculates
relevance based on a modified sigmoid function (Torgo & Ribeiro, 2009).

## References

Torgo, L., & Ribeiro, R. (2009). Precision and recall for regression. In
Discovery Science: 12th International Conference, DS 2009, Porto,
Portugal, October 3-5, 2009 12 (pp. 332-346). Springer Berlin
Heidelberg.

## Author

Fatih Saglam, saglamf89@gmail.com

## Examples

``` r
### regression dataset
x <- rnorm(100)
err <- rnorm(100)
y <- 2 + x^2 + err

### relevance values
rel <- relevance_sigmoid(y)$rel
plot(y, rel)

```
