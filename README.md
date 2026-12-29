# Coimbra • Breast cancer classification in R

**[Try the live demo](https://coimbra-model-lab.cheekyraven16.chatgpt.site)** · Explore precomputed scores by model and threshold in your browser. The demo is in Turkish.

[ Türkçe rehber ](README.tr.md) · [Dataset](https://doi.org/10.24432/C52P59) · [Contributing](CONTRIBUTING.md)

Explore how a decision threshold changes false positives and missed cases in a small public dataset. Compare five classifiers on exactly the same held-out records. The Shiny app runs locally, uses the bundled data and accepts no patient uploads.

**Teaching and reproducibility only.** This small case-control study has no external validation. A model score is not a diagnosis or an individual's probability of cancer.

## Run locally

From the repository root with R 4.5 and a working internet connection for the initial package installation:

```sh
Rscript install.R
Rscript tests/check.R
Rscript breast-cancer-classification.R
Rscript -e "shiny::runApp('.', launch.browser = TRUE)"
```

In RStudio, open the project directory, run `source("install.R")` once, then `shiny::runApp(".")`. Stop the app with Esc or Ctrl+C.

Choose a model for the confusion matrix. Move the slider from 0.50 to 0.80 and compare sensitivity and specificity across the table. The ROC curves stay fixed because they use every possible threshold. PDF captures the selected matrix and all five models. CSV exports the table. The command-line run writes a PDF, metrics, one held-out score per record and model, and session details under `results/`.

## Reference run

Seed 123, threshold 0.50, R 4.5.0, rpart 4.1.24, randomForest 4.7-1.2, class 7.3-23 and e1071 1.7-16. Results can vary with package versions.

| Model | Accuracy | Sensitivity | Specificity | Precision | F1 | ROC-AUC |
|---|---:|---:|---:|---:|---:|---:|
| CART | .629 | .641 | .615 | .672 | .656 | .706 |
| Random Forest | .716 | .766 | .654 | .731 | .748 | .804 |
| KNN | .733 | .734 | .731 | .770 | .752 | .800 |
| Naive Bayes | .603 | .391 | .865 | .781 | .521 | .731 |
| Radial SVM | .741 | .766 | .712 | .766 | .766 | .834 |

At this threshold the SVM identified 49 of 64 cases and correctly classified 37 of 52 controls. It missed 15 cases and flagged 15 controls. The difference in accuracy between SVM and KNN is just one record. Model rankings may change across splits. Exploring thresholds on these data is not an independent evaluation of a selected threshold.

## Protocol

1. Use the nine numeric predictors in the bundled CSV. Class **2** is the positive group, class **1** the controls. The 116 rows contain no missing values.
2. Assign five stratified folds. Fit medians (if needed), means and standard deviations only on training rows. Apply the same transform to held-out rows. Never impute the outcome.
3. Use fixed settings for CART, random forest (500 trees, mtry 4), KNN (k = 5), Gaussian naive Bayes and radial SVM (cost 1, gamma 1/9). Forest and KNN scores use vote fractions. The other models use estimated class scores.
4. Pool out-of-fold scores in original row order. Scores at or above the threshold count as positive. Undefined precision appears as NA. ROC-AUC integrates the pooled curve with tied scores grouped. Forest importance averages unscaled permutation importance over training folds.
5. To reproduce the original synthetic example, run `Rscript example.R`. This separate demonstration fits all records and contributes no observations to the performance estimates.

The former single-split results used a different positive class. Do not compare them directly with this table. No external cohort or clinical deployment has been evaluated.

## Attribution

M. Patrício, J. Pereira, J. Crisóstomo, P. Matafome, R. Seiça & F. Caramelo (2018). [Breast Cancer Coimbra](https://doi.org/10.24432/C52P59). UCI Machine Learning Repository. The bundled dataR2.csv is retained unchanged from this repository under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The [MIT license](LICENSE) applies to project code only. Third-party packages retain their own licenses.
