# DeepSMOTE: SMOTE in the Latent Space of an Encoder-Decoder (DeepSMOTE, 2023)

Resampling with DeepSMOTE.

## Usage

``` r
DeepSMOTE(
  x,
  y,
  k = 5,
  lr = 0.01,
  batch_size = 32,
  epochs = 100,
  hidden_dim = 16,
  latent_dim = 4,
  ovRate = 1,
  ...
)
```

## Arguments

- x:

  feature matrix or dataframe.

- y:

  a factor class variable. Can have more than two classes.

- k:

  number of nearest neighbors in the latent space. Default is 5. Reduced
  automatically for classes with fewer than `k + 1` samples.

- lr:

  learning rate of the encoder-decoder. Default is 0.01.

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

- loss:

  Training loss per epoch.

## Details

**Year: 2023.**

DeepSMOTE (Dablain, Krawczyk & Chawla, 2023) trains an encoder-decoder
with the samples of all classes. The loss is the reconstruction error
plus a penalty: samples of a randomly selected class are encoded, their
order is permuted, and the decoded samples are compared with the samples
in the original order. After the training, SMOTE is applied to the
encoded samples of every class that needs synthetic samples and the new
samples are decoded.

The method was proposed for images with convolutional networks. This is
the version for tabular data: the encoder and the decoder are fully
connected with one hidden layer and ReLU activation, trained with the
Adam optimizer. No deep learning library is needed. Features are not
scaled internally. Since the training loss depends on the scale,
features with very different ranges should be standardized first.

Can work with classes more than 2.

## References

Dablain, D., Krawczyk, B., & Chawla, N. V. (2023). DeepSMOTE: Fusing
deep learning and SMOTE for imbalanced data. IEEE Transactions on Neural
Networks and Learning Systems, 34(9), 6390-6404.

## Author

Fatih Saglam, saglamf89@gmail.com

## Examples

``` r

set.seed(1)
x <- rbind(matrix(rnorm(600, 0, 1), ncol = 2),
           matrix(rnorm(60, 2, 1), ncol = 2))
y <- as.factor(c(rep("negative", 300), rep("positive", 30)))

m <- DeepSMOTE(x = x, y = y)
table(m$y_new)
#> 
#> negative positive 
#>      300      300 
plot(m$x_new, col = m$y_new)

```
