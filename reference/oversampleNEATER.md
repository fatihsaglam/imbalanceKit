# Oversampling followed by NEATER (2015)

Generates synthetic samples with a base method and filters them with
[`NEATER`](https://fatihsaglam.github.io/imbalanceKit/reference/NEATER.md).

## Usage

``` r
oversampleNEATER(
  x,
  y,
  method = "SMOTE",
  ovRate = 1,
  ...,
  k_neater = 3,
  n_iter = 100,
  alpha = 1
)
```

## Arguments

- x:

  feature matrix or dataframe.

- y:

  a factor class variable. Can have more than two classes.

- method:

  base oversampling method that generates the synthetic samples, one of
  the methods of
  [`oversampleDatRel`](https://fatihsaglam.github.io/imbalanceKit/reference/oversampleDatRel.md).
  Default is `"SMOTE"`.

- ovRate:

  Oversampling rate of the base method: before the filtering, class
  \\j\\ receives `round(ovRate * (n_max - n_j))` synthetic samples.
  Default is 1.

- ...:

  arguments of the base method, for example `k = 7` for
  `method = "SMOTE"`.

- k_neater:

  number of nearest neighbors each synthetic sample plays against.
  Default is 3.

- n_iter:

  number of iterations of the game. Default is 100.

- alpha:

  positive smoothing factor of the replicator dynamics. Larger values
  slow the changes down. Default is 1.

## Value

a list with resampled dataset.

- x_new:

  Original samples and the synthetic samples that were kept.

- y_new:

  Target variable of `x_new`.

- x_syn:

  Synthetic samples that were kept.

- y_syn:

  Labels of these synthetic samples.

- prob:

  For every synthetic sample before the filtering, the final probability
  of belonging to its class.

- n_removed:

  Number of removed synthetic samples per class.

## Details

**Year: 2015.** See
[`NEATER`](https://fatihsaglam.github.io/imbalanceKit/reference/NEATER.md)
for the filter. Because synthetic samples are removed, the classes are
usually not exactly balanced.

## References

Almogahed, B. A., & Kakadiaris, I. A. (2015). NEATER: filtering of
over-sampled data using non-cooperative game theory. Soft Computing,
19(11), 3301-3322.

## Author

Fatih Saglam, saglamf89@gmail.com

## Examples

``` r

set.seed(1)
x <- rbind(matrix(rnorm(600, 3, 1), ncol = 2),
           matrix(rnorm(60, 5, 1), ncol = 2))
y <- as.factor(c(rep("negative", 300), rep("positive", 30)))

m <- oversampleNEATER(x, y, method = "SMOTE", k = 7)
m$n_removed
#> negative positive 
#>        0       61 
table(m$y_new)
#> 
#> negative positive 
#>      300      239 
```
