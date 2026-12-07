# SMOTE with Edited Nearest Neighbors (SMOTE-ENN, 2004)

SMOTE followed by edited nearest neighbors (ENN).

## Usage

``` r
SMOTEENN(
  x,
  y,
  k = 5,
  k_enn = 3,
  ovRate = 1,
  remove = c("both", "majority"),
  ...
)
```

## Arguments

- x:

  feature matrix or dataframe.

- y:

  a factor class variable. Can have more than two classes.

- k:

  number of nearest neighbors of SMOTE. Default is 5.

- k_enn:

  number of nearest neighbors of ENN. Default is 3.

- ovRate:

  Oversampling rate. Before the cleaning, class \\j\\ receives
  `round(ovRate * (n_max - n_j))` synthetic samples, where `n_max` is
  the size of the largest class (halves are rounded up). Default is 1. A
  vector with one value per class is also accepted.

- remove:

  `"both"` (default) removes samples of all classes as in the paper,
  `"majority"` only samples of the largest class.

- ...:

  not used.

## Value

a list with resampled dataset.

- x_new:

  Resampled and cleaned feature matrix.

- y_new:

  Resampled and cleaned target variable.

- x_syn:

  Synthetic samples that were not removed.

- y_syn:

  Labels of these synthetic samples.

- n_removed:

  Number of removed samples (original and synthetic) per class.

## Details

**Year: 2004.**

The data are oversampled with
[`SMOTE`](https://fatihsaglam.github.io/imbalanceKit/reference/SMOTE.md).
Then every sample whose class differs from more than half of its `k_enn`
nearest neighbors is removed (Wilson, 1972). SMOTE-ENN usually removes
more samples than
[`SMOTETomek`](https://fatihsaglam.github.io/imbalanceKit/reference/SMOTETomek.md).

Original samples can be removed too, so `x_new` does not contain all
rows of `x` and the classes are usually not exactly balanced.

Can work with classes more than 2.

## References

Batista, G. E., Prati, R. C., & Monard, M. C. (2004). A study of the
behavior of several methods for balancing machine learning training
data. ACM SIGKDD Explorations Newsletter, 6(1), 20-29.

Wilson, D. L. (1972). Asymptotic properties of nearest neighbor rules
using edited data. IEEE Transactions on Systems, Man, and Cybernetics,
2(3), 408-421.

## Author

Fatih Saglam, saglamf89@gmail.com

## Examples

``` r

set.seed(1)
x <- rbind(matrix(rnorm(600, 3, 1), ncol = 2),
           matrix(rnorm(60, 5, 1), ncol = 2))
y <- as.factor(c(rep("negative", 300), rep("positive", 30)))

m <- SMOTEENN(x = x, y = y)
table(m$y_new)
#> 
#> negative positive 
#>      269      282 
m$n_removed
#> negative positive 
#>       31       18 
```
