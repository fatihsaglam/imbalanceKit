# Weighted Relevance-based Combination Strategy (WERCS, 2019)

Relevance weighted random resampling for imbalanced regression.

## Usage

``` r
WERCS(
  x,
  y,
  thresh_rel = NULL,
  phi = NULL,
  O = 0.5,
  U = 0.5,
  perc_ov_lower = NULL,
  perc_ov_upper = NULL,
  perc_un = NULL,
  rel_method = "PCHIP",
  verbose = FALSE,
  ...
)
```

## Arguments

- x:

  feature matrix or dataframe with numeric variables. A vector is used
  as a single feature.

- y:

  numeric target variable.

- thresh_rel:

  relevance threshold. Default is NULL, which means that no threshold is
  used, as in the paper. See details.

- phi:

  relevance values of the samples. Default is NULL, which means that
  they are calculated with `rel_method`.

- O:

  number of replicated samples, as a proportion of the sample size.
  Default is 0.5. Not used if `thresh_rel` is given.

- U:

  number of draws for removing samples, as a proportion of the sample
  size. Default is 0.5. Not used if `thresh_rel` is given.

- perc_ov_lower, perc_ov_upper, perc_un:

  amount of resampling in the groups, see
  [`SMOTER`](https://fatihsaglam.github.io/imbalanceKit/reference/SMOTER.md).
  Only used if `thresh_rel` is given.

- rel_method:

  relevance function: `"PCHIP"` (default), `"density"` or `"sigmoid"`.
  See
  [`relevance_PCHIP`](https://fatihsaglam.github.io/imbalanceKit/reference/relevance_PCHIP.md),
  [`relevance_density`](https://fatihsaglam.github.io/imbalanceKit/reference/relevance_density.md)
  and
  [`relevance_sigmoid`](https://fatihsaglam.github.io/imbalanceKit/reference/relevance_sigmoid.md).
  Ignored if `phi` is given.

- verbose:

  prints details.

- ...:

  settings of the relevance function.

## Value

a list with the resampled dataset.

- x_new:

  Resampled feature matrix.

- y_new:

  Resampled target variable.

- groups_new:

  Groups of the resampled data.

- x_original:

  Original feature matrix, ordered by group: lower rare, not rare, upper
  rare.

- y_original:

  Original target variable in the same order.

- groups_original:

  Groups in the same order.

- x_syn:

  Generated synthetic data.

- y_syn:

  Target variable of the synthetic data.

- phi:

  Relevance values in the order of `y`.

- phi_original:

  Relevance values in the order of `y_original`.

- rel_model:

  Method and parameters of the relevance function.

## Details

**Year: 2019.**

WERCS (Branco et al., 2019) does not divide the data into rare and not
rare samples. All samples can be replicated or removed. Replicated
samples are drawn with weights \\\phi\\ and removed samples with weights
\\1 - \phi\\. Both are drawn with replacement, as in the `UBL` package
of the authors, so the number of removed samples is lower than \\U
\times n\\. The groups in the output are only labels. They are based on
a threshold of 0.5, and replicated not rare samples are called
`"notRareSyn"`.

If `thresh_rel` is given, the groups of
[`SMOTER`](https://fatihsaglam.github.io/imbalanceKit/reference/SMOTER.md)
are used: rare samples are replicated with weights \\\phi\\, and not
rare samples to keep are selected with weights \\\phi\\. With this
option the group sizes are the same as in the other methods.

## References

Branco, P., Torgo, L., & Ribeiro, R. P. (2019). Pre-processing
approaches for imbalanced distributions in regression. Neurocomputing,
343, 76-99.

## Author

Fatih Saglam, saglamf89@gmail.com

## Examples

``` r
set.seed(1)
x <- rnorm(200)
y <- 2 + x^2 + rnorm(200)

m <- WERCS(x, y)
table(m$groups_new)
#> 
#>            lowerRare             lowerSyn           notRareSyn 
#>                   12                   18                   39 
#> notRare_undersampled            upperRare             upperSyn 
#>                   80                   25                   43 

plot(x, y)

plot(m$x_new, m$y_new, col = m$groups_new)

```
