[![CRAN status](https://www.r-pkg.org/badges/version/imbalanceKit)](https://CRAN.R-project.org/package=imbalanceKit)
[![CRAN Total Downloads](https://cranlogs.r-pkg.org/badges/grand-total/imbalanceKit)](https://cran.r-project.org/package=imbalanceKit)
[![CRAN Monthly Downloads](https://cranlogs.r-pkg.org/badges/imbalanceKit)](https://cran.r-project.org/package=imbalanceKit)

# imbalanceKit

Resampling methods and tools for imbalanced classification and regression in R.

`imbalanceKit` brings the resampling methods of the author together in one
package. It continues the
[SMOTEWB](https://CRAN.R-project.org/package=SMOTEWB) package and also
includes the data relocation approach of the `imbalanceDatRel` package, so
that package is not needed any more. The methods for imbalanced regression come
from the `ImbRegSamp` package. All resamplers for classification take a feature
matrix `x` and a factor class variable `y`, and return a list with the resampled data (`x_new`, `y_new`) and the
generated synthetic samples (`x_syn`, `y_syn`).

## Installation

```r
# development version
# install.packages("remotes")
remotes::install_github("fatihsaglam/imbalanceKit")

# with the vignette (takes a little longer)
remotes::install_github("fatihsaglam/imbalanceKit", build_vignettes = TRUE)
vignette("imbalanceKit")
```

The vignette is also available on the
[package website](https://fatihsaglam.github.io/imbalanceKit/).

## Methods

Every method name below is followed by the **year** of its publication.

### Oversamplers

| Year | Function | Method | Reference |
|---|---|---|---|
| 2002 | `SMOTE()` | Synthetic minority oversampling technique | Chawla et al. (2002), *JAIR* |
| 2004 | `SMOTETomek()`, `SMOTEENN()` | SMOTE followed by cleaning with Tomek links or edited nearest neighbours | Batista et al. (2004), *SIGKDD Explorations* |
| 2005 | `BLSMOTE()` | Borderline-SMOTE | Han et al. (2005), *ICIC* |
| 2008 | `ADASYN()` | Adaptive synthetic sampling | He et al. (2008), *IJCNN* |
| 2009 | `SLSMOTE()` | Safe-level SMOTE | Bunkhumpornpat et al. (2009), *PAKDD* |
| 2014 | `ROSE()` | Randomly over sampling examples | Lunardon et al. (2014), *R Journal* |
| 2014 | `RWO()` | Random walk oversampling | Zhang & Li (2014), *Information Fusion* |
| 2016 | `RSLSMOTE()` | Relocating safe-level SMOTE | Siriseriwan & Sinapiromsaran (2016), *Chiang Mai J. Sci.* |
| 2019 | `GSMOTE()` | Geometric SMOTE | Douzas & Bacao (2019), *Information Sciences* |
| 2019 | `EBSMOTE()` | Evaluation-based SMOTE | Hussein et al. (2019), *ISKE* |
| 2020 | `SyMProD()` | Synthetic minority based on probabilistic distribution | Kunakorntum et al. (2020), *IEEE Access* |
| 2021 | `RadiusSMOTE()` | Radius-SMOTE | Pradipta et al. (2021), *IEEE Access* |
| 2021 | `MIMOTE()` | Multiple imputation-based minority oversampling, for data with missing values | Shin et al. (2021), *Information Sciences* |
| 2022 | `SMOTEWB()` | SMOTE with boosting | Sağlam & Cengiz (2022), *Expert Systems with Applications* |
| 2023 | `DeepSMOTE()` | SMOTE in the latent space of an encoder-decoder | Dablain et al. (2023), *IEEE TNNLS* |
| 2025 | `MCSMOTE()` | Markov chain (transition matrix driven) SMOTE | Sağlam & Cengiz (2025), *Applied Soft Computing* |
| 2025 | `VSSMOTE()` | VS-SMOTE (high-value spaces) | Qiu et al. (2025), *Neurocomputing* |
| 2025 | `GQEO()` | Quadrilateral element oversampling | Dai et al. (2025), *Neural Networks* |
| 2025 | `LEAO()` | Local entropy-adversarial oversampling | Tao (2025), *Neurocomputing* |
| 2027 | `BiSMOTE()` | Bi-directional SMOTE | Sağlam & Yamak (2027), *Expert Systems with Applications* |
| 2027 | `DMIMSMOTE()` | Deep-missing indicator multiple SMOTE, for data with missing values | Yamak, Sağlam & Terzi (2027), *Knowledge-Based Systems* |
| 2027 | `LRDO()` | Local robust density oversampling | Sağlam (2027), *Knowledge-Based Systems* |
| – | `ROS()`, `RUS()` | Random over- and undersampling | classical |

### Methods built on top of other resamplers

These are not resamplers by themselves: they *use* a base oversampling
method.

| Year | Function | Method | What it needs |
|---|---|---|---|
| 2015 | `NEATER()` | Game theoretic filter, a post-processing step: removes synthetic samples that more likely belong to another class (Almogahed & Kakadiaris, 2015, *Soft Computing*) | `x`, `y` and any synthetic samples `x_syn`, `y_syn` (`oversampleNEATER()` runs a base oversampler first) |
| 2025 | `DatRel()` | Data relocation, a post-processing step: moves synthetic samples that fall outside the class region back into it (Sağlam, 2025, *Machine Learning*) | `x`, `y` and any synthetic samples `x_syn`, `y_syn` (`oversampleDatRel()` runs a base oversampler first) |
| 2026 | `UGO()` | Uncertainty guided oversampling (Sağlam & Cengiz, 2026, *Knowledge-Based Systems*) | a base `type` and a `classifier` |

`UGO()` has seven built-in classifiers (`"CART"`, `"RF"`, `"LogReg"`, `"KNN"`,
`"NaiveBayes"`, `"LDA"`, `"NNET"`) and accepts any function
`function(x_train, y_train, x_test, ...)` that returns class probabilities.

## Imbalanced regression

These methods are for a numeric target with rare values. A relevance function
decides which values are rare; rare samples are oversampled and the others are
undersampled. `WERCS()` uses the relevance values directly, without a threshold.

| Year | Function | Method | Reference |
|---|---|---|---|
| 2013 | `SMOTER()` | SMOTE for regression | Torgo et al. (2013), *EPIA* |
| 2017 | `SMOGN()` | SMOTER combined with Gaussian noise | Branco et al. (2017), *PMLR* |
| 2019 | `GNOR()`, `WERCS()` | Gaussian noise; relevance weighted random resampling | Branco et al. (2019), *Neurocomputing* |
| 2022 | `GSMOTER()` | Geometric SMOTE for regression | Camacho et al. (2022), *Expert Systems with Applications* |
| 2026 | `RAHyRL()` | Robust hybrid resampling with instance labeling | Sağlam & Ulubayova (2026), *Knowledge and Information Systems* |
| – | `ROUS()` | Random over- and undersampling | classical |

Relevance functions are `relevance_PCHIP()` (default), `relevance_density()` and
`relevance_sigmoid()`; `analyzeImbalance()` shows the resulting groups. Metrics are
`SERA()`, `WSSE()`, `WMSE()`, `WMAD()`, `WMAPE()`, `MU()`, `NMU()`, `precisionReg()`,
`recallReg()` and `Fbeta()`.

```r
set.seed(1)
x <- rnorm(200)
y <- 2 + x^2 + rnorm(200)

analyzeImbalance(x, y, verbose = TRUE)
m <- RAHyRL(x, y)
table(m$groups_new)
```

## Metrics

Metrics for imbalanced and multi-class classification take `y_true` and either
predicted classes (`y_pred`) or class probabilities (`y_prob`):

| Based on classes | Based on probabilities |
|---|---|
| `ACC()`, `BACC()`, `F1()`, `GMEAN()`, `ACSCORE()`, `HMNC()`, `IBA()`, `MCC()`, `P4()`, `IAM()`, `KAPPA()`, `PRECISION()`, `RECALL()`, `SPECIFICITY()` | `ROCAUC()`, `PRAUC()`, `HMEASURE()`, `Brier()`, `PBrier()`, `BBrier()`, `ECE()`, `BECE()`, `LOGLOSS()` |

Metrics defined for one class (`F1`, `P4`, `ROCAUC`, `PRAUC`, ...) have an
`average` argument (`"binary"`, `"macro"`, `"micro"`, `"weighted"`). `evaluate()`
calculates all of them, or the selected `metrics`, in one call.

```r
evaluate(y_true, y_prob = prob)                         # everything
evaluate(y_true, y_prob = prob, metrics = c("MCC", "IAM", "BECE"))
```

## Complexity measures

Measures of class imbalance, overlap and noise from the literature
(higher = more imbalanced / harder). Each is a function of its own;
`complexity()` calculates all of them or the selected ones.

| Group | Measures |
|---|---|
| Imbalance | `complexity_IR()`, `complexity_C1()`, `complexity_C2()`, `complexity_ID()` |
| Overlap (features) | `complexity_F1()`, `complexity_F1v()`, `complexity_F2()`, `complexity_F3()`, `complexity_F4()` |
| Overlap (neighbourhood) | `complexity_N1()`, `complexity_N2()`, `complexity_N3()`, `complexity_N3_bal()`, `complexity_N4()`, `complexity_LSC()` |
| Overlap + imbalance | `complexity_R()` (Oh, 2011), `complexity_R_aug()` (Borsos et al., 2018) |
| Noise (types of minority examples) | `complexity_SAFE()`, `complexity_BORDERLINE()`, `complexity_RARE()`, `complexity_OUTLIER()` |

```r
complexity(x, y)                                  # everything
complexity(x, y, measures = c("IR", "R", "R_aug", "N4"), seed = 1)
```

## Example

```r
library(imbalanceKit)

set.seed(1)
x <- rbind(matrix(rnorm(2000, 3, 1), ncol = 2),
           matrix(rnorm(100, 5, 1), ncol = 2))
y <- factor(c(rep("negative", 1000), rep("positive", 50)))

m <- MCSMOTE(x, y, thresh_qntl = 0.05)
table(m$y_new)
plot(m$x_new, col = m$y_new)

# UGO decides the number of synthetic samples itself and is
# classifier specific: use the classifier you will train afterwards
m <- UGO(x, y, type = "SMOTE", classifier = "LDA")
table(m$y_new)

# DatRel post-processes synthetic samples (any method, any number of classes)
m0 <- SMOTE(x, y, k = 7)                    # or any synthetic samples
m <- DatRel(x, y, m0$x_syn, m0$y_syn)
m$n_relocated
```

## Citation

Please cite the paper of the method you use. `citation("imbalanceKit")` lists
the package and the method references.
