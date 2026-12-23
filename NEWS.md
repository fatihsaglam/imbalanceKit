# imbalanceKit (development version)

* New oversampler `DMIMSMOTE()` (Yamak, Sağlam & Terzi, 2027) for imbalanced data
  with missing values. It accepts `NA` in `x`, imputes with `mice` (suggested
  package, only needed if there are missing values) and oversamples in the
  latent space of an encoder-decoder. The network is compiled C++ code, so no
  Python or deep learning library is needed. `train_on = "all"` trains the
  network with all classes; this option is not part of the published method.
* New oversampler `LRDO()` (Local Robust Density Oversampling, Sağlam, 2027), which
  draws synthetic samples from normal distributions fitted robustly to the
  neighbours of the samples. It gives the same samples as the code of the paper
  for the same seed, but is faster and needs no other package.
* New oversampler `DeepSMOTE()` (Dablain et al., 2023), the version for tabular
  data with fully connected layers.
* New oversampler `MIMOTE()` (MI-MOTE, Shin et al., 2021). It accepts `NA` in `x`.
* New methods `SMOTETomek()` and `SMOTEENN()` (Batista et al., 2004), which remove
  samples after SMOTE.
* New post-processing method `NEATER()` (Almogahed & Kakadiaris, 2015), which
  filters synthetic samples from any source, and `oversampleNEATER()`.
* `SMOTEWB()` has a `control` argument for the settings of the weak classifiers.
  The default gives the same results as before.
* New metrics `ACSCORE()` (AC-score), `HMNC()`, `IBA()` (index of balanced
  accuracy) and `HMEASURE()` (H-measure). `evaluate()` calculates them too, so its
  default result has four more values.
* Fixed: with duplicated rows, a sample could be counted as its own neighbour in the
  complexity measures `N3`, `N3_bal`, `R`, `R_aug`, `SAFE`, `BORDERLINE`, `RARE` and
  `OUTLIER`. Results without duplicated rows do not change.
* The same error is fixed in `ADASYN()`, `BLSMOTE()`, `SLSMOTE()`, `RSLSMOTE()`,
  `RadiusSMOTE()`, `SMOTEWB()`, `RAHyRL()` and the noise detection of `UGO()`. If samples
  of different classes (or, in `RAHyRL()`, with different target values) have the same
  feature values, these methods can give other samples than before for the same
  seed, so results published with earlier versions may differ slightly.

## Imbalanced regression

The `ImbRegSamp` package is now part of `imbalanceKit`.

* Resamplers for a numeric target: `RAHyRL()` (Sağlam & Ulubayova, 2026),
  `SMOTER()`, `SMOGN()`, `GSMOTER()`, `GNOR()`, `WERCS()` and `ROUS()`.
* Relevance functions `relevance_PCHIP()`, `relevance_density()` and
  `relevance_sigmoid()`, and `analyzeImbalance()`.
* Metrics `SERA()`, `WSSE()`, `WMSE()`, `WMAD()`, `WMAPE()`, `MU()`, `NMU()`, `precisionReg()`,
  `recallReg()` and `Fbeta()`.

Differences from `ImbRegSamp` 0.2.0:

* The resamplers other than `WERCS()` give the same samples for the same seed,
  except with `rel_method = "density"`: densities are now calculated exactly instead of on a
  grid, and the `ks` package is not needed.
* `WERCS()` follows the algorithm of the paper: samples are replicated and removed
  with their relevance as weights, without a threshold. With `thresh_rel` it
  works on the groups of the other methods, and replications are fully weighted.
* `SERA()` is new.
* Metrics take `y_true` and `y_pred` instead of `truth` and `pred`.
* Features are always returned as a matrix, and `x_original` is ordered as lower
  rare, not rare, upper rare by all functions. `phi` of `RAHyRL()` is in the order
  of `y`, as in the other methods.
* `RAHyRL()` has a `control` argument for the settings of the trees.
* Missing values, non-numeric features and a target whose interquartile range is
  zero give an informative error.

# imbalanceKit 0.2.0

* New vignette "Getting started with imbalanceKit" and the `banana` data set.
* The package has a website: <https://fatihsaglam.github.io/imbalanceKit/>.
* The `imbalanceDatRel` package (DatRel) is now part of `imbalanceKit`; it is
  not needed any more. The class cover algorithm of
  the `rcccd` package is included as compiled C++ code (needs `Rcpp`) that does
  not build the cover matrix, so `DatRel()` and `oversampleDatRel()` are much
  faster and need less memory than the former R implementation.
* Complexity measures for imbalance, overlap and noise: `IR`, `C1`, `C2`, `ID`, `F1`, `F1v`, `F2`, `F3`, `F4`, `N1`-`N4`, `LSC`, `R`, `R_aug` and the types of minority examples (`SAFE`, `BORDERLINE`, `RARE`, `OUTLIER`), each as `complexity_<NAME>()`, and `complexity()` for all or selected ones.
* New oversamplers `RadiusSMOTE()` (Pradipta et al., 2021) and `VSSMOTE()` (Qiu et al., 2025). Both work with more than two classes (one-versus-rest) and can be used as `method` in `oversampleDatRel()`.

# imbalanceKit 0.1.0

First release. `imbalanceKit` collects the resampling methods of the former
`SMOTEWB` package (version 1.2.5) and extends them.

## New methods

* `BiSMOTE()`: bi-directional SMOTE (Sağlam & Yamak).
* `MCSMOTE()`: transition matrix driven oversampling (Sağlam & Cengiz, 2025).
  Works with more than two classes.
* `UGO()`: uncertainty guided oversampling (Sağlam & Cengiz, 2026), with
  `"RWO"`, `"SMOTE"`, `"ROS"` and `"MCSMOTE"` as base methods. UGO is not a
  resampler by itself but a procedure that uses a base method and a
  classifier. The classifier is chosen with the `classifier` argument: one of
  the seven built-in classifiers (`"CART"`, `"RF"`, `"LogReg"`, `"KNN"`,
  `"NaiveBayes"`, `"LDA"`, `"NNET"`) or any function that returns class
  probabilities. The old names `"rpart"` and `"randomForest"` still work.
* `DatRel()` (Sağlam, 2025) is a post-processing method: `DatRel(x, y, x_syn, y_syn)`
  moves synthetic samples from any source that fall outside their class
  region back into it (pure and proper class cover; works with more than two
  classes). The cover algorithm of the `rcccd` package is included, so `rcccd`
  is not needed. `oversampleDatRel()` generates the samples with a base method
  first.

* `EBSMOTE()`, `GQEO()`, `LEAO()` and `SyMProD()`: further oversamplers that need
  no deep learning libraries. The first, third and fourth are defined for two
  classes; with more classes every class is oversampled against the union of
  the others. `LEAO()` estimates class probabilities with bagged `rpart` trees,
  logistic regression, k-nearest neighbours or naive Bayes (`prob_type`).

## Documentation

* The year of publication of every method is part of its help page title and is
  listed in the README.
* References were added for `EBSMOTE()`, `GQEO()`, `LEAO()` and `SyMProD()`
  (also in `citation()`).

## Metrics

* `evaluate()` calculates `ACC`, `BACC`, `F1`, `GMEAN`, `MCC`, `ROCAUC`,
  `PRAUC`, `Brier`, `PBrier` (penalized), `BBrier` (balanced), `ECE`, `BECE`
  (balanced), `P4` and `IAM` plus `PRECISION`, `RECALL`, `SPECIFICITY`, `KAPPA`
  and `LOGLOSS`, or the selected ones. Each metric is also a function of its own.
* Metrics are defined for two or more classes; class-wise metrics have an
  `average` argument (`"binary"`, `"macro"`, `"micro"`, `"weighted"`).

## Methods carried over from SMOTEWB 1.2.5

`ADASYN()`, `BLSMOTE()`, `GSMOTE()`, `ROS()`, `ROSE()`, `RSLSMOTE()`, `RUS()`,
`RWO()`, `SLSMOTE()`, `SMOTE()` and `SMOTEWB()`.

## Changes compared with SMOTEWB 1.2.5

* Every resampler is built from a `generate_<METHOD>()` function (one class at
  a time) and a shared driver. Generation is vectorised, so the methods are
  several times faster on large data. Because the random numbers are now drawn
  in bulk, a seed no longer reproduces the output of SMOTEWB 1.2.5 (`ROS()` and
  `ROSE()` still do); the distribution of the synthetic samples is unchanged.
* All resamplers work with more than two classes.
* `ovRate`: the number of synthetic samples is `ovRate * (n_max - n_j)` rounded
  half up for every method (before: `round()` for most, `ceiling()` for BiSMOTE
  and UGO). `ovRate` may also be a vector with one value per class and is
  validated.
* `RUS()` keeps the original row order and validates `n_neededToRemove`.

## Fixes

* `SMOTE(k = 1)` and `ADASYN(k = 1)` no longer fail; `k` larger than the class
  size is reduced. Classes with a single sample are duplicated with a warning.
* `ADASYN()` returns exactly the required number of samples (it was off by a
  few because of rounding) and its `C` is reported for every class.
* `RSLSMOTE()` used the neighbours of the first sample instead of those of the
  current sample when relocating; fixed.
* `BLSMOTE()` no longer modifies `k2` across classes and no longer loops forever
  when too few borderline samples exist.
* `GSMOTE()` now returns `y_syn` as documented.
