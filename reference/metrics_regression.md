# Performance Metrics for Imbalanced Regression

Metrics that give more importance to rare values of a numeric target.

## Usage

``` r
SERA(y_true, y_pred, phi)

WSSE(y_true, y_pred, phi = NULL)

WMSE(y_true, y_pred, phi = NULL)

WMAD(y_true, y_pred, phi = NULL)

WMAPE(y_true, y_pred, phi = NULL)

MU(y_true, y_pred, y_train, p = 0.5)

NMU(y_true, y_pred, y_train, p = 0.5)

precisionReg(y_true, y_pred, y_train, thresh = 0.5, p = 0.5)

recallReg(y_true, y_pred, y_train, thresh = 0.5, p = 0.5)

Fbeta(y_true, y_pred, y_train, thresh = 0.5, p = 0.5, beta = 1)
```

## Arguments

- y_true:

  true values.

- y_pred:

  predictions.

- phi:

  relevance values of `y_true`, used as weights. Default is NULL, which
  means equal weights. Required by `SERA`, where they must be between 0
  and 1.

- y_train:

  target variable of the training data. The relevance function
  ([`relevance_PCHIP`](https://fatihsaglam.github.io/imbalanceKit/reference/relevance_PCHIP.md))
  is determined from it.

- p:

  weight of the relevance of the true value, against the relevance of
  the prediction, in the cost of an error. Default is 0.5.

- thresh:

  relevance threshold of rare values. Default is 0.5.

- beta:

  weight of recall in `Fbeta`. Default is 1.

## Value

a number.

## Details

Errors weighted by relevance:

- `SERA`: squared error-relevance area (Ribeiro & Moniz, 2020). It is
  the integral, over the relevance thresholds \\t\\ from 0 to 1, of the
  sum of squared errors of the samples with \\\phi \ge t\\. This
  integral is equal to \\\sum_i \phi_i (y_i - \hat{y}\_i)^2\\, which is
  what is calculated.

- `WSSE`: weighted sum of squared errors. The weights are scaled so that
  their mean is 1, so it is `SERA` divided by the mean relevance.

- `WMSE`: weighted mean squared error.

- `WMAD`: weighted mean absolute deviation.

- `WMAPE`: weighted mean absolute percentage error, as a proportion.

Metrics based on utility (Torgo & Ribeiro, 2007, 2009):

- `MU`: mean utility, at most 1.

- `NMU`: normalized mean utility, \\(MU + 1) / 2\\.

- `precisionReg`, `recallReg`, `Fbeta`: precision, recall and F score
  for regression.

The relevance values in `phi` should come from the relevance function of
the training data, see the example.

## References

Torgo, L., & Ribeiro, R. (2007). Utility-based regression. In Knowledge
Discovery in Databases: PKDD 2007 (pp. 597-604). Springer.

Torgo, L., & Ribeiro, R. (2009). Precision and recall for regression. In
Discovery Science: DS 2009 (pp. 332-346). Springer.

Ribeiro, R. P., & Moniz, N. (2020). Imbalanced regression and extreme
value prediction. Machine Learning, 109, 1803-1835.

## Author

Fatih Saglam, saglamf89@gmail.com

## Examples

``` r
set.seed(1)
x <- rnorm(300)
y <- 2 + x^2 + rnorm(300)
train <- 1:200

# resampling is only applied to the training data
m <- SMOTER(x[train], y[train])
fit <- lm(y ~ poly(x, 2), data = data.frame(x = m$x_new[, 1], y = m$y_new))
pred <- predict(fit, data.frame(x = x[-train]))

phi <- relevance_PCHIP(y = y[train], y_new = y[-train])$rel
SERA(y[-train], pred, phi = phi)
#> [1] 20.24098
WMSE(y[-train], pred, phi = phi)
#> [1] 1.450965
Fbeta(y[-train], pred, y_train = y[train])
#> [1] 0.6182724
```
