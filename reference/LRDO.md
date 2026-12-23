# Local Robust Density Oversampling (LRDO, 2027)

Resampling with LRDO.

## Usage

``` r
LRDO(x, y, k = 5, ovRate = 1, ...)
```

## Arguments

- x:

  feature matrix or data.frame. The features should be standardized, see
  Details.

- y:

  a factor class variable. Can have more than two classes.

- k:

  number of neighbors, at least 2. Default is 5.

- ovRate:

  Oversampling rate. Class \\j\\ receives
  `round(ovRate * (n_max - n_j))` synthetic samples, where `n_max` is
  the size of the largest class (halves are rounded up). Default is 1
  meaning full balance. A vector with one value per class is also
  accepted.

- ...:

  not used.

## Value

a list with resampled dataset.

- x_new:

  Resampled feature matrix.

- y_new:

  Resampled target variable.

- x_syn:

  Generated synthetic feature data.

- y_syn:

  Generated synthetic label data.

## Details

**Year: 2027.**

For each synthetic sample, LRDO (Saglam, 2027)

1.  selects a random sample of the class and finds its `k` nearest
    neighbors in the class,

2.  leaves out the distant neighbors with the COMEDIAN robust estimator
    (Sajesh & Srinivasan, 2012),

3.  draws the synthetic sample from the normal distribution with the
    mean and the covariance matrix of the remaining neighbors.

Unlike SMOTE, synthetic samples are not restricted to the lines between
samples.

Neighbors are found with Euclidean distances, so the features should be
standardized, with the means and standard deviations of the training
data only.

If a class has fewer than three samples, random oversampling is used
with a warning.

Can work with classes more than 2.

## References

Saglam, F. (2027). LRDO: Local Robust Density Oversampling for
imbalanced classification. Knowledge-Based Systems, 358, 117546.
[doi:10.1016/j.knosys.2026.117546](https://doi.org/10.1016/j.knosys.2026.117546)

Sajesh, T. A., & Srinivasan, M. R. (2012). Outlier detection for high
dimensional data using the Comedian approach. Journal of Statistical
Computation and Simulation, 82(5), 745-757.

## Author

Fatih Saglam, saglamf89@gmail.com

## Examples

``` r

set.seed(1)
x <- rbind(matrix(rnorm(2000, 3, 1), ncol = 2, nrow = 1000),
           matrix(rnorm(100, 5, 1), ncol = 2, nrow = 50))
x <- scale(x)
y <- as.factor(c(rep("negative", 1000), rep("positive", 50)))

m <- LRDO(x = x, y = y, k = 5)
table(m$y_new)
#> 
#> negative positive 
#>     1000     1000 
plot(m$x_new, col = m$y_new)

```
