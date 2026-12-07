# Multiple Imputation-Based Minority Oversampling Technique (MI-MOTE, 2021)

Oversampling of data with missing values with MI-MOTE.

## Usage

``` r
MIMOTE(x, y, ovRate = 1, ...)
```

## Arguments

- x:

  feature matrix or dataframe with at least two columns. Can contain
  missing values (`NA`).

- y:

  a factor class variable. Can have more than two classes.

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

  Resampled feature matrix. Missing values of the original samples are
  imputed.

- y_new:

  Resampled target variable.

- x_syn:

  Generated synthetic feature data.

- y_syn:

  Generated synthetic label data.

## Details

**Year: 2021.**

MI-MOTE (Shin, Han & Kang, 2021) uses multiple imputation to diversify
the samples of the minority class. The implementation is the one used in
the experiments of Yamak, Saglam & Terzi (2027): missing values are
imputed by chained equations (mean of five imputations). For the
synthetic samples, samples of the class are selected at random *with*
their missing values and these are imputed again, so that copies of the
same sample get different values.

Only missing values are changed. Copies of samples without missing
values are exact duplicates, and if `x` has no missing values at all the
method is the same as random oversampling
([`ROS`](https://fatihsaglam.github.io/imbalanceKit/reference/ROS.md)),
which gives a warning.

The imputation needs the mice package. Can work with classes more than
2.

## References

Shin, K., Han, J., & Kang, S. (2021). MI-MOTE: Multiple imputation-based
minority oversampling technique for imbalanced and incomplete data
classification. Information Sciences, 575, 80-89.

Yamak, U., Saglam, F., & Terzi, Y. (2027). A deep learning and
SMOTE-based safe oversampling approach for informative missing data and
class imbalance. Knowledge-Based Systems, 356, 117311.

## See also

[`DMIMSMOTE`](https://fatihsaglam.github.io/imbalanceKit/reference/DMIMSMOTE.md),
which also accepts missing values.

## Author

Fatih Saglam, saglamf89@gmail.com

## Examples

``` r

set.seed(1)
x <- rbind(matrix(rnorm(600, 0, 1), ncol = 2),
           matrix(rnorm(60, 2, 1), ncol = 2))
y <- as.factor(c(rep("negative", 300), rep("positive", 30)))
x[runif(330) < 0.3, 1] <- NA

if (requireNamespace("mice", quietly = TRUE)) {
  m <- MIMOTE(x = x, y = y)
  table(m$y_new)
  anyNA(m$x_new)
}
#> [1] FALSE
```
