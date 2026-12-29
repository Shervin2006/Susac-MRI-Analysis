# Brain MRI in Susac syndrome

**What changes when an MRI criterion becomes more specific?** This worked example compares two rules in the same fictional cohort. A second exercise explores how missing MRI comparisons affect the interpretation of clinical recurrence.

All counts are invented for teaching. This project uses no patient scans, patient records, unpublished estimates or source PDFs. The examples cannot guide diagnosis or treatment.

![Sensitivity falls from 90% to 75% while specificity rises from 40% to 90% in the simulated example](results/tradeoff.svg)

## Run locally

From the project directory with base R 4.x installed, run the following commands in a terminal. No extra R packages are required.

```sh
Rscript tests/check.R
Rscript run.R
```

The first command checks the fixed example and edge cases. The second writes two CSV tables and a PDF chart under results/. An optional independent check runs with Python 3.10 or later using `python3 tests/verify.py`. It checks the input example and compares numeric results when R output is present.

## 1. Compare nested MRI criteria

[Diagnostic counts](data/diagnostic.csv) divide each group into three mutually exclusive categories. A central lesion qualifies under both rules. A lesion elsewhere in the corpus callosum qualifies only under the broader rule. The remaining scans have neither finding.

| Rule | TP | FN | FP | TN | Sensitivity | Specificity | LR+ |
|---|---:|---:|---:|---:|---:|---:|---:|
| Any callosal lesion | 18 | 2 | 24 | 16 | 90% | 40% | 1.5 |
| Central lesion | 15 | 5 | 4 | 36 | 75% | 90% | 7.5 |

Requiring a central lesion eliminates 20 false positives and misses 3 more simulated cases. The 20 cases and 40 comparators stay fixed. Both rules use the same people, so the two rows are paired.

[The R functions](R/metrics.R) calculate sensitivity as TP / (TP + FN), specificity as TN / (TN + FP), and the positive likelihood ratio as sensitivity divided by the false-positive rate. Each proportion gets an exact 95% binomial interval. These intervals describe individual estimates. They do not test the difference between rules. With no false positives, LR+ is infinite for positive sensitivity and undefined for zero sensitivity.

## 2. Select the first clinical event

[The event table](data/events.csv) uses fictional IDs, visit order, change from prior MRI and an uncertainty flag (1 means uncertain). Select each person’s earliest event **before** removing missing comparisons. For example, B has an unknown first comparison followed by a stable scan. Substituting the second visit would change the question.

| Analysis | Stable or improved / evaluable | Unknown | Range including unknowns |
|---|---:|---:|---:|
| First event | 4/10 (40%) | 2 | 33.3–50.0% |
| Exclude uncertain first events | 3/8 (37.5%) | 1 | 33.3–44.4% |

The range assigns every unknown first to worse and then to stable or improved. It describes missing-data assumptions. The narrower analysis discards uncertain first events without replacing them with later visits.

## Explore the design

Change B’s second visit to worse and run the analysis again. The first-event results should stay identical. Now change B’s first visit to stable. The main proportion becomes 5/11. Restore the original data before running the fixed tests.

## Project scope

This standalone demonstration draws on questions from Shervin Shoureshi’s undergraduate work screening literature and synthesizing MRI findings in Susac syndrome. It uses newly constructed examples, separate from the systematic review’s analysis pipeline. The SVG is a static preview of the worked example. The R-generated PDF shows confidence intervals for the current inputs.
