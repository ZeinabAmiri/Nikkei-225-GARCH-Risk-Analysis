# Nikkei 225 | ARMA–GARCH Volatility & Value-at-Risk Backtesting

**Quantitative Risk Management · Financial Time Series · R · ARMA–GARCH · Student-t · VaR**

University **group project**, FH Wiener Neustadt — MSc Sustainable Finance & Digital Transformation, May 2026. A transparent, portfolio-ready presentation of empirical risk modelling of the **Nikkei 225 Total Return Index** from January 2014 through December 2025.

![Published VaR hit summary](figures/var_breaches.svg)

## Business / risk question

Can time-varying conditional volatility and Student-t innovations capture equity-index tail risk better than a constant-variance approach, and how well-calibrated are the resulting Value-at-Risk thresholds?

## Published results

| Item | Result |
|---|---|
| Price observations / daily returns | **2,932 / 2,931** |
| ARMA mean model selected by AIC | **ARMA(2,3)** |
| BIC-selected alternative | **ARMA(0,0)** |
| Variance model | **GARCH(1,1)**, Student-t innovations |
| Persistence (α + β) | **0.93097** |
| Shock half-life | **~9.7 trading days** |
| Unconditional daily variance | **~0.00018636** |
| Student-t shape | **~5.10** |

### Value-at-Risk breach frequency from the supplied full-sample series

| Nominal lower-tail probability | Expected violations | Observed violations | Realized rate |
|---|---:|---:|---:|
| **1%** | 29.31 | **45** | **1.54%** |
| **5%** | 146.55 | **187** | **6.38%** |

Recomputed Kupiec unconditional-coverage LR statistics are **7.291** (1%, p≈0.00693) and **10.850** (5%, p≈0.000988), calculated using n=2,931 and the published breach counts; these differ from the draft PDF's approximate LR values. These full-series exceedance counts are larger than their expected frequencies. This suggests **tail-risk undercoverage** under the reported thresholds, even though the model's standardized residual diagnostics show no strong remaining conditional heteroskedasticity at the tested lags.

**Important distinction:** the report's *rolling forecast output* spans roughly the final year, but the breach table above was computed across **all 2,931 supplied return observations**. Do not label the full-sample hit rates as a verified 2025-only out-of-sample backtest. The [methodology note](docs/methodology.md) explains the distinction and limitations.

![AIC and BIC model selection](figures/arma_model_selection.svg)

## Workflow

1. Retrieve the Nikkei Total Return series from LSEG Workspace (source held privately).
2. Compute daily log returns; inspect distributional asymmetry, stationarity and volatility clustering.
3. Grid-search ARMA(p,q) mean specifications for p,q ∈ {0,...,5}, comparing AIC/BIC.
4. Fit ARMA(2,3)-GARCH(1,1) with Student-t innovations; audit residuals.
5. Produce conditional volatility and dynamic VaR estimates and evaluate the full-sample violation statistics.
6. Compare financial interpretation against model limitations, notably fat tails and asymmetry.

## Reproducibility

This portfolio includes model-summary CSVs and a Python **validation** script that needs **no LSEG data or external packages**:

```bash
python scripts/validate_report.py
python -m unittest discover -s tests -v
```

An optional R **reimplementation** is available for researchers holding properly licensed return data:

```r
install.packages('rugarch')
```

```bash
Rscript scripts/fit_models.R /path/to/nikkei_returns.csv
```

This R script is a *reimplementation*, not the university group's original code. ARMA fitting and a rolling `rugarch` forecast can differ across versions, fit windows and solver settings. The original ZIP contained **saved `.rds` outputs and CSVs, but no runnable source `.R` file**.

## Files

```text
.
├── README.md
├── data/
│   ├── arma_model_comparison.csv
│   ├── garch_parameters.csv
│   ├── var_backtest_summary.csv
│   └── README.md
├── docs/
│   ├── methodology.md
│   └── attribution.md
├── scripts/
│   ├── validate_report.py
│   └── fit_models.R
├── tests/test_validation.py
├── figures/
│   ├── var_breaches.svg
│   └── arma_model_selection.svg
└── .github/workflows/tests.yml
```

## Interpretation and limitations

The GARCH fit is **not** a guarantee of VaR coverage. Volatility clustering can be modelled while tail-risk forecasts still fail in crises. Formal time-independence testing of violations requires the aligned daily hit sequence; it cannot be claimed from aggregate breach counts alone. The plots and headline figures are based on the submitted coursework outputs, not freshly sourced 2026 market data.

**Data & authorship:** This is a joint university assignment by Zeinab Askari Nejad Amiri, Romina Batebi Golfam, Katarzyna Borecka, Arbëreshë Boshnjaku Mehaj and Ofek Ben Gordetski. Licensed LSEG market-data series and the complete group PDF are withheld from this shareable version pending permission checks; see [attribution](docs/attribution.md).

*Academic work only — not financial advice or a live investment model.*
