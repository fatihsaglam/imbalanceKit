# Changelog

## imbalanceKit (development version)

- New oversampler
  [`DMIMSMOTE()`](https://fatihsaglam.github.io/imbalanceKit/reference/DMIMSMOTE.md)
  (Yamak, Sağlam & Terzi, 2027) for imbalanced data with missing values.
  It accepts `NA` in `x`, imputes with `mice` (suggested package, only
  needed if there are missing values) and oversamples in the latent
  space of an encoder-decoder. The network is compiled C++ code, so no
  Python or deep learning library is needed. `train_on = "all"` trains
  the network with all classes; this option is not part of the published
  method.
- New oversampler
  [`LRDO()`](https://fatihsaglam.github.io/imbalanceKit/reference/LRDO.md)
  (Local Robust Density Oversampling, Sağlam, 2027), which draws
  synthetic samples from normal distributions fitted robustly to the
  neighbours of the samples. It gives the same samples as the code of
  the paper for the same seed, but is faster and needs no other package.
- New oversampler
  [`DeepSMOTE()`](https://fatihsaglam.github.io/imbalanceKit/reference/DeepSMOTE.md)
  (Dablain et al., 2023), the version for tabular data with fully
  connected layers.
- New oversampler
  [`MIMOTE()`](https://fatihsaglam.github.io/imbalanceKit/reference/MIMOTE.md)
  (MI-MOTE, Shin et al., 2021). It accepts `NA` in `x`.
- New methods
  [`SMOTETomek()`](https://fatihsaglam.github.io/imbalanceKit/reference/SMOTETomek.md)
  and
  [`SMOTEENN()`](https://fatihsaglam.github.io/imbalanceKit/reference/SMOTEENN.md)
  (Batista et al., 2004), which remove samples after SMOTE.
- New post-processing method
  [`NEATER()`](https://fatihsaglam.github.io/imbalanceKit/reference/NEATER.md)
  (Almogahed & Kakadiaris, 2015), which filters synthetic samples from
  any source, and
  [`oversampleNEATER()`](https://fatihsaglam.github.io/imbalanceKit/reference/oversampleNEATER.md).
- [`SMOTEWB()`](https://fatihsaglam.github.io/imbalanceKit/reference/SMOTEWB.md)
  has a `control` argument for the settings of the weak classifiers. The
  default gives the same results as before.
- New metrics
  [`ACSCORE()`](https://fatihsaglam.github.io/imbalanceKit/reference/metrics.md)
  (AC-score),
  [`HMNC()`](https://fatihsaglam.github.io/imbalanceKit/reference/metrics.md),
  [`IBA()`](https://fatihsaglam.github.io/imbalanceKit/reference/metrics.md)
  (index of balanced accuracy) and
  [`HMEASURE()`](https://fatihsaglam.github.io/imbalanceKit/reference/metrics.md)
  (H-measure).
  [`evaluate()`](https://fatihsaglam.github.io/imbalanceKit/reference/evaluate.md)
  calculates them too, so its default result has four more values.
- Fixed: with duplicated rows, a sample could be counted as its own
  neighbour in the complexity measures `N3`, `N3_bal`, `R`, `R_aug`,
  `SAFE`, `BORDERLINE`, `RARE` and `OUTLIER`. Results without duplicated
  rows do not change.
- The same error is fixed in
  [`ADASYN()`](https://fatihsaglam.github.io/imbalanceKit/reference/ADASYN.md),
  [`BLSMOTE()`](https://fatihsaglam.github.io/imbalanceKit/reference/BLSMOTE.md),
  [`SLSMOTE()`](https://fatihsaglam.github.io/imbalanceKit/reference/SLSMOTE.md),
  [`RSLSMOTE()`](https://fatihsaglam.github.io/imbalanceKit/reference/RSLSMOTE.md),
  [`RadiusSMOTE()`](https://fatihsaglam.github.io/imbalanceKit/reference/RadiusSMOTE.md),
  [`SMOTEWB()`](https://fatihsaglam.github.io/imbalanceKit/reference/SMOTEWB.md),
  [`RAHyRL()`](https://fatihsaglam.github.io/imbalanceKit/reference/RAHyRL.md)
  and the noise detection of
  [`UGO()`](https://fatihsaglam.github.io/imbalanceKit/reference/UGO.md).
  If samples of different classes (or, in
  [`RAHyRL()`](https://fatihsaglam.github.io/imbalanceKit/reference/RAHyRL.md),
  with different target values) have the same feature values, these
  methods can give other samples than before for the same seed, so
  results published with earlier versions may differ slightly.

### Imbalanced regression

The `ImbRegSamp` package is now part of `imbalanceKit`.

- Resamplers for a numeric target:
  [`RAHyRL()`](https://fatihsaglam.github.io/imbalanceKit/reference/RAHyRL.md)
  (Sağlam & Ulubayova, 2026),
  [`SMOTER()`](https://fatihsaglam.github.io/imbalanceKit/reference/SMOTER.md),
  [`SMOGN()`](https://fatihsaglam.github.io/imbalanceKit/reference/SMOGN.md),
  [`GSMOTER()`](https://fatihsaglam.github.io/imbalanceKit/reference/GSMOTER.md),
  [`GNOR()`](https://fatihsaglam.github.io/imbalanceKit/reference/GNOR.md),
  [`WERCS()`](https://fatihsaglam.github.io/imbalanceKit/reference/WERCS.md)
  and
  [`ROUS()`](https://fatihsaglam.github.io/imbalanceKit/reference/ROUS.md).
- Relevance functions
  [`relevance_PCHIP()`](https://fatihsaglam.github.io/imbalanceKit/reference/relevance_PCHIP.md),
  [`relevance_density()`](https://fatihsaglam.github.io/imbalanceKit/reference/relevance_density.md)
  and
  [`relevance_sigmoid()`](https://fatihsaglam.github.io/imbalanceKit/reference/relevance_sigmoid.md),
  and
  [`analyzeImbalance()`](https://fatihsaglam.github.io/imbalanceKit/reference/analyzeImbalance.md).
- Metrics
  [`SERA()`](https://fatihsaglam.github.io/imbalanceKit/reference/metrics_regression.md),
  [`WSSE()`](https://fatihsaglam.github.io/imbalanceKit/reference/metrics_regression.md),
  [`WMSE()`](https://fatihsaglam.github.io/imbalanceKit/reference/metrics_regression.md),
  [`WMAD()`](https://fatihsaglam.github.io/imbalanceKit/reference/metrics_regression.md),
  [`WMAPE()`](https://fatihsaglam.github.io/imbalanceKit/reference/metrics_regression.md),
  [`MU()`](https://fatihsaglam.github.io/imbalanceKit/reference/metrics_regression.md),
  [`NMU()`](https://fatihsaglam.github.io/imbalanceKit/reference/metrics_regression.md),
  [`precisionReg()`](https://fatihsaglam.github.io/imbalanceKit/reference/metrics_regression.md),
  [`recallReg()`](https://fatihsaglam.github.io/imbalanceKit/reference/metrics_regression.md)
  and
  [`Fbeta()`](https://fatihsaglam.github.io/imbalanceKit/reference/metrics_regression.md).

Differences from `ImbRegSamp` 0.2.0:

- The resamplers other than
  [`WERCS()`](https://fatihsaglam.github.io/imbalanceKit/reference/WERCS.md)
  give the same samples for the same seed, except with
  `rel_method = "density"`: densities are now calculated exactly instead
  of on a grid, and the `ks` package is not needed.
- [`WERCS()`](https://fatihsaglam.github.io/imbalanceKit/reference/WERCS.md)
  follows the algorithm of the paper: samples are replicated and removed
  with their relevance as weights, without a threshold. With
  `thresh_rel` it works on the groups of the other methods, and
  replications are fully weighted.
- [`SERA()`](https://fatihsaglam.github.io/imbalanceKit/reference/metrics_regression.md)
  is new.
- Metrics take `y_true` and `y_pred` instead of `truth` and `pred`.
- Features are always returned as a matrix, and `x_original` is ordered
  as lower rare, not rare, upper rare by all functions. `phi` of
  [`RAHyRL()`](https://fatihsaglam.github.io/imbalanceKit/reference/RAHyRL.md)
  is in the order of `y`, as in the other methods.
- [`RAHyRL()`](https://fatihsaglam.github.io/imbalanceKit/reference/RAHyRL.md)
  has a `control` argument for the settings of the trees.
- Missing values, non-numeric features and a target whose interquartile
  range is zero give an informative error.

## imbalanceKit 0.2.0

CRAN release: 2026-11-14

- New vignette “Getting started with imbalanceKit” and the `banana` data
  set.
- The package has a website:
  <https://fatihsaglam.github.io/imbalanceKit/>.
- The `imbalanceDatRel` package (DatRel) is now part of `imbalanceKit`;
  it is not needed any more. The class cover algorithm of the `rcccd`
  package is included as compiled C++ code (needs `Rcpp`) that does not
  build the cover matrix, so
  [`DatRel()`](https://fatihsaglam.github.io/imbalanceKit/reference/DatRel.md)
  and
  [`oversampleDatRel()`](https://fatihsaglam.github.io/imbalanceKit/reference/oversampleDatRel.md)
  are much faster and need less memory than the former R implementation.
- Complexity measures for imbalance, overlap and noise: `IR`, `C1`,
  `C2`, `ID`, `F1`, `F1v`, `F2`, `F3`, `F4`, `N1`-`N4`, `LSC`, `R`,
  `R_aug` and the types of minority examples (`SAFE`, `BORDERLINE`,
  `RARE`, `OUTLIER`), each as `complexity_<NAME>()`, and
  [`complexity()`](https://fatihsaglam.github.io/imbalanceKit/reference/complexity.md)
  for all or selected ones.
- New oversamplers
  [`RadiusSMOTE()`](https://fatihsaglam.github.io/imbalanceKit/reference/RadiusSMOTE.md)
  (Pradipta et al., 2021) and
  [`VSSMOTE()`](https://fatihsaglam.github.io/imbalanceKit/reference/VSSMOTE.md)
  (Qiu et al., 2025). Both work with more than two classes
  (one-versus-rest) and can be used as `method` in
  [`oversampleDatRel()`](https://fatihsaglam.github.io/imbalanceKit/reference/oversampleDatRel.md).

## imbalanceKit 0.1.0

CRAN release: 2026-11-13

First release. `imbalanceKit` collects the resampling methods of the
former `SMOTEWB` package (version 1.2.5) and extends them.

### New methods

- [`BiSMOTE()`](https://fatihsaglam.github.io/imbalanceKit/reference/BiSMOTE.md):
  bi-directional SMOTE (Sağlam & Yamak).

- [`MCSMOTE()`](https://fatihsaglam.github.io/imbalanceKit/reference/MCSMOTE.md):
  transition matrix driven oversampling (Sağlam & Cengiz, 2025). Works
  with more than two classes.

- [`UGO()`](https://fatihsaglam.github.io/imbalanceKit/reference/UGO.md):
  uncertainty guided oversampling (Sağlam & Cengiz, 2026), with `"RWO"`,
  `"SMOTE"`, `"ROS"` and `"MCSMOTE"` as base methods. UGO is not a
  resampler by itself but a procedure that uses a base method and a
  classifier. The classifier is chosen with the `classifier` argument:
  one of the seven built-in classifiers (`"CART"`, `"RF"`, `"LogReg"`,
  `"KNN"`, `"NaiveBayes"`, `"LDA"`, `"NNET"`) or any function that
  returns class probabilities. The old names `"rpart"` and
  `"randomForest"` still work.

- [`DatRel()`](https://fatihsaglam.github.io/imbalanceKit/reference/DatRel.md)
  (Sağlam, 2025) is a post-processing method:
  `DatRel(x, y, x_syn, y_syn)` moves synthetic samples from any source
  that fall outside their class region back into it (pure and proper
  class cover; works with more than two classes). The cover algorithm of
  the `rcccd` package is included, so `rcccd` is not needed.
  [`oversampleDatRel()`](https://fatihsaglam.github.io/imbalanceKit/reference/oversampleDatRel.md)
  generates the samples with a base method first.

- [`EBSMOTE()`](https://fatihsaglam.github.io/imbalanceKit/reference/EBSMOTE.md),
  [`GQEO()`](https://fatihsaglam.github.io/imbalanceKit/reference/GQEO.md),
  [`LEAO()`](https://fatihsaglam.github.io/imbalanceKit/reference/LEAO.md)
  and
  [`SyMProD()`](https://fatihsaglam.github.io/imbalanceKit/reference/SyMProD.md):
  further oversamplers that need no deep learning libraries. The first,
  third and fourth are defined for two classes; with more classes every
  class is oversampled against the union of the others.
  [`LEAO()`](https://fatihsaglam.github.io/imbalanceKit/reference/LEAO.md)
  estimates class probabilities with bagged `rpart` trees, logistic
  regression, k-nearest neighbours or naive Bayes (`prob_type`).

### Documentation

- The year of publication of every method is part of its help page title
  and is listed in the README.
- References were added for
  [`EBSMOTE()`](https://fatihsaglam.github.io/imbalanceKit/reference/EBSMOTE.md),
  [`GQEO()`](https://fatihsaglam.github.io/imbalanceKit/reference/GQEO.md),
  [`LEAO()`](https://fatihsaglam.github.io/imbalanceKit/reference/LEAO.md)
  and
  [`SyMProD()`](https://fatihsaglam.github.io/imbalanceKit/reference/SyMProD.md)
  (also in [`citation()`](https://rdrr.io/r/utils/citation.html)).

### Metrics

- [`evaluate()`](https://fatihsaglam.github.io/imbalanceKit/reference/evaluate.md)
  calculates `ACC`, `BACC`, `F1`, `GMEAN`, `MCC`, `ROCAUC`, `PRAUC`,
  `Brier`, `PBrier` (penalized), `BBrier` (balanced), `ECE`, `BECE`
  (balanced), `P4` and `IAM` plus `PRECISION`, `RECALL`, `SPECIFICITY`,
  `KAPPA` and `LOGLOSS`, or the selected ones. Each metric is also a
  function of its own.
- Metrics are defined for two or more classes; class-wise metrics have
  an `average` argument (`"binary"`, `"macro"`, `"micro"`,
  `"weighted"`).

### Methods carried over from SMOTEWB 1.2.5

[`ADASYN()`](https://fatihsaglam.github.io/imbalanceKit/reference/ADASYN.md),
[`BLSMOTE()`](https://fatihsaglam.github.io/imbalanceKit/reference/BLSMOTE.md),
[`GSMOTE()`](https://fatihsaglam.github.io/imbalanceKit/reference/GSMOTE.md),
[`ROS()`](https://fatihsaglam.github.io/imbalanceKit/reference/ROS.md),
[`ROSE()`](https://fatihsaglam.github.io/imbalanceKit/reference/ROSE.md),
[`RSLSMOTE()`](https://fatihsaglam.github.io/imbalanceKit/reference/RSLSMOTE.md),
[`RUS()`](https://fatihsaglam.github.io/imbalanceKit/reference/RUS.md),
[`RWO()`](https://fatihsaglam.github.io/imbalanceKit/reference/RWO.md),
[`SLSMOTE()`](https://fatihsaglam.github.io/imbalanceKit/reference/SLSMOTE.md),
[`SMOTE()`](https://fatihsaglam.github.io/imbalanceKit/reference/SMOTE.md)
and
[`SMOTEWB()`](https://fatihsaglam.github.io/imbalanceKit/reference/SMOTEWB.md).

### Changes compared with SMOTEWB 1.2.5

- Every resampler is built from a `generate_<METHOD>()` function (one
  class at a time) and a shared driver. Generation is vectorised, so the
  methods are several times faster on large data. Because the random
  numbers are now drawn in bulk, a seed no longer reproduces the output
  of SMOTEWB 1.2.5
  ([`ROS()`](https://fatihsaglam.github.io/imbalanceKit/reference/ROS.md)
  and
  [`ROSE()`](https://fatihsaglam.github.io/imbalanceKit/reference/ROSE.md)
  still do); the distribution of the synthetic samples is unchanged.
- All resamplers work with more than two classes.
- `ovRate`: the number of synthetic samples is `ovRate * (n_max - n_j)`
  rounded half up for every method (before:
  [`round()`](https://rdrr.io/r/base/Round.html) for most,
  [`ceiling()`](https://rdrr.io/r/base/Round.html) for BiSMOTE and UGO).
  `ovRate` may also be a vector with one value per class and is
  validated.
- [`RUS()`](https://fatihsaglam.github.io/imbalanceKit/reference/RUS.md)
  keeps the original row order and validates `n_neededToRemove`.

### Fixes

- `SMOTE(k = 1)` and `ADASYN(k = 1)` no longer fail; `k` larger than the
  class size is reduced. Classes with a single sample are duplicated
  with a warning.
- [`ADASYN()`](https://fatihsaglam.github.io/imbalanceKit/reference/ADASYN.md)
  returns exactly the required number of samples (it was off by a few
  because of rounding) and its `C` is reported for every class.
- [`RSLSMOTE()`](https://fatihsaglam.github.io/imbalanceKit/reference/RSLSMOTE.md)
  used the neighbours of the first sample instead of those of the
  current sample when relocating; fixed.
- [`BLSMOTE()`](https://fatihsaglam.github.io/imbalanceKit/reference/BLSMOTE.md)
  no longer modifies `k2` across classes and no longer loops forever
  when too few borderline samples exist.
- [`GSMOTE()`](https://fatihsaglam.github.io/imbalanceKit/reference/GSMOTE.md)
  now returns `y_syn` as documented.
