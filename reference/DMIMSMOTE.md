# Deep-Missing Indicator Multiple SMOTE (DMIMSMOTE, 2027)

Oversampling of data with missing values with D-MIMSMOTE.

## Usage

``` r
DMIMSMOTE(
  x,
  y,
  k = 5,
  lr = 0.001,
  batch_size = 32,
  epochs = 100,
  hidden_dim = 16,
  latent_dim = 4,
  ovRate = 1,
  mim = TRUE,
  relocate = TRUE,
  train_on = c("class", "all"),
  ...
)
```

## Arguments

- x:

  feature matrix or dataframe. Can contain missing values (`NA`).

- y:

  a factor class variable. Can have more than two classes.

- k:

  number of nearest neighbors in the latent space. Default is 5. Reduced
  automatically for classes with fewer than `k + 1` samples.

- lr:

  learning rate of the encoder-decoder. Default is 0.001.

- batch_size:

  mini-batch size. Default is 32.

- epochs:

  number of training epochs. Default is 100.

- hidden_dim:

  number of units in the hidden layer of the encoder and of the decoder.
  Default is 16.

- latent_dim:

  dimension of the latent space. Default is 4.

- ovRate:

  Oversampling rate. Class \\j\\ receives
  `round(ovRate * (n_max - n_j))` synthetic samples, where `n_max` is
  the size of the largest class (halves are rounded up). Default is 1
  meaning full balance. A vector with one value per class is also
  accepted.

- mim:

  whether the missing indicators are used. Default is `TRUE`.

- relocate:

  whether the synthetic samples are relocated to safe regions. Default
  is `TRUE`.

- train_on:

  samples that train the encoder-decoder: `"class"` (default), only the
  class to be oversampled as in the paper, or `"all"`, the samples of
  all classes. `"all"` is an extension that is **not** part of the
  published method, see Details.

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

- loss:

  Training loss per epoch, a list with one element per class. `NULL` for
  the classes without training.

## Details

**Year: 2027.**

D-MIMSMOTE (Yamak, Saglam & Terzi, 2027) handles class imbalance and
informative missing data together:

1.  Missing values are imputed by chained equations (mean of five
    imputations, with the class variable among the predictors) and a
    binary missing indicator is added for every feature.

2.  An encoder-decoder is trained only with the samples of the class to
    be oversampled. The loss is the reconstruction error plus the
    reconstruction error after the latent coordinates are randomly
    reordered.

3.  SMOTE is applied in the latent space and the new samples are
    decoded.

4.  Every decoded sample is moved along the line through its nearest
    sample of the class, to a distance smaller than the distance between
    that sample and its nearest sample of the other classes.

5.  The missing indicators are removed.

`mim = FALSE` and `relocate = FALSE` give the reduced versions of the
ablation study in the paper.

`train_on = "all"` was added in this package and was not evaluated in
the paper. It follows the idea of
[`DeepSMOTE`](https://fatihsaglam.github.io/imbalanceKit/reference/DeepSMOTE.md)
that a small class may not have enough samples to train the network. The
loss and all other steps stay the same, and synthetic samples are still
generated only between samples of the class. Results obtained with it
should not be reported as D-MIMSMOTE without mentioning this change.

The imputation needs the mice package, which is only used if `x` has
missing values. The encoder-decoder is part of this package; no deep
learning library is needed. Features are not scaled internally. Since
the training loss and the distances depend on the scale, features with
very different ranges should be standardized first.

The method is defined for two classes. With more than two classes every
class is oversampled against the union of the other classes
(one-versus-rest).

## References

Yamak, U., Saglam, F., & Terzi, Y. (2027). A deep learning and
SMOTE-based safe oversampling approach for informative missing data and
class imbalance. Knowledge-Based Systems, 356, 117311.

## Author

Fatih Saglam, saglamf89@gmail.com

## Examples

``` r

set.seed(1)
x <- rbind(matrix(rnorm(600, 0, 1), ncol = 2),
           matrix(rnorm(60, 2, 1), ncol = 2))
y <- as.factor(c(rep("negative", 300), rep("positive", 30)))

m <- DMIMSMOTE(x = x, y = y)
table(m$y_new)
#> 
#> negative positive 
#>      300      300 
plot(m$x_new, col = m$y_new)


# larger values of the first feature are more likely to be missing
if (requireNamespace("mice", quietly = TRUE)) {
  x_miss <- x
  x_miss[runif(330) < 0.4 * plogis(x[, 1]), 1] <- NA
  m <- DMIMSMOTE(x = x_miss, y = y)
  anyNA(m$x_new)
}
#> [1] FALSE
```
