# Filtering of Oversampled Data with Game Theory (NEATER, 2015)

NEATER (Almogahed & Kakadiaris, 2015) is a post-processing method for
synthetic samples from any source. It removes the synthetic samples that
more likely belong to another class. Original samples are not changed.

## Usage

``` r
NEATER(x, y, x_syn, y_syn, k_neater = 3, n_iter = 100, alpha = 1)
```

## Arguments

- x:

  feature matrix or dataframe of the original samples.

- y:

  a factor class variable. Can have more than two classes.

- x_syn:

  feature matrix of the synthetic samples.

- y_syn:

  classes of the synthetic samples.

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

**Year: 2015.**

Every sample is a player and the classes are the strategies. Original
samples always play their own class. A synthetic sample starts with
probability 0.5 for its class and plays against its `k_neater` nearest
neighbors among the original and the synthetic samples. Playing the same
class as a neighbor at distance \\d\\ pays \\1 / (1 + d^2)\\, a
different class pays nothing. The probabilities are updated `n_iter`
times with the discrete time replicator dynamics, and samples with a
final probability of at most 0.5 are removed.

The payoff function and the default values are those of the function
`neater` in the imbalance package. Distances depend on the scale of the
features, so features with very different ranges should be standardized
first.

The method is defined for two classes. With more than two classes the
synthetic samples of every class are filtered against the union of the
other classes (one-versus-rest).

## References

Almogahed, B. A., & Kakadiaris, I. A. (2015). NEATER: filtering of
over-sampled data using non-cooperative game theory. Soft Computing,
19(11), 3301-3322.

## See also

[`oversampleNEATER`](https://fatihsaglam.github.io/imbalanceKit/reference/oversampleNEATER.md)
generates the synthetic samples first,
[`DatRel`](https://fatihsaglam.github.io/imbalanceKit/reference/DatRel.md)
moves synthetic samples instead of removing them.

## Author

Fatih Saglam, saglamf89@gmail.com

## Examples

``` r

set.seed(1)
x <- rbind(matrix(rnorm(600, 3, 1), ncol = 2),
           matrix(rnorm(60, 5, 1), ncol = 2))
y <- as.factor(c(rep("negative", 300), rep("positive", 30)))

m0 <- SMOTE(x, y)                       # any method, or your own samples
m <- NEATER(x, y, x_syn = m0$x_syn, y_syn = m0$y_syn)
m$n_removed
#> negative positive 
#>        0       66 
table(m$y_new)
#> 
#> negative positive 
#>      300      234 
```
