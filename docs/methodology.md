# Methodology, reproducibility and audit caveats

## Assignment
The original study examined the Nikkei 225 Total Return Index (`.N225TR`) from 6 Jan 2014 through 30 Dec 2025 (2,932 price observations and 2,931 daily log returns). It used LSEG Workspace/eikonapir, R and the `rugarch` package.

## Model
- Descriptive evidence: heavy tails, volatility clustering, negative skew and non-normality. The Jarque–Bera statistic reported was 9,121.74; ADF test statistic -14.80.
- Mean equation selected by AIC: ARMA(2,3), compared to BIC ARMA(0,0), from a grid p,q = 0,...,5.
- Variance equation: symmetric GARCH(1,1) with standardized Student-t innovations.
- Point estimates from the submitted model: omega = 1.2863676e-5, alpha1 = 0.1655992, beta1 = 0.7653732 and shape = 5.097613. Persistence alpha+beta ~ 0.93097; implied half-life ~ 9.69 trading days and unconditional variance ~ 1.86e-4 under stationary specification.

## Forecasting versus VaR summary — scope distinction
The submitted `forecast_plot_data.csv` has **252 rows, from 18 Dec 2024 to 30 Dec 2025**, while the `df_var.csv` file has **2,931 daily rows, 7 Jan 2014 to 30 Dec 2025**. The report describes a rolling forecast design using a moving 500-day fit window and refitting every 21 days in its forecasting section; it also reports VaR exceedances for the **full 2,931-day sample**.

Thus, the 45 and 187 exceedances, and empirical 1.54%/6.38% rates, are **full-sample provided-series results, not independently validated one-year out-of-sample results**. A correct OOS-only validation needs the daily rolling VaR thresholds aligned with their forecast dates and realized returns.

The report's wording near the VaR figure is somewhat inconsistent about what portion is strictly out of sample. Accordingly, no claim of strict OOS calibration for 2014–2025 is made in this portfolio.

The full-sample daily VaR export marks 45 violations at 1% and 187 at 5%, both above the nominal unconditional expectations of 29.31 and 146.55; the supplementary Python validation script re-checks the exceedance rate and Kupiec frequency statistic from the published summary counts.

The exact Kupiec statistics recomputed from **2,931** days are **7.291** (1%, p≈0.00693) and **10.850** (5%, p≈0.000988); these differ from approximate LR values printed in the draft PDF (8.73 and 11.41), so this repository reports reproducible values with clear inputs rather than silently copying those approximations. This count-only test cannot assess violation clustering (Christoffersen independence), which needs the ordered daily hit sequence.

## Limitations
- The Student-t distribution and symmetric GARCH may still underestimate asymmetric crashes, regime changes and jumps.
- AIC winning in-sample is not proof of superior genuine out-of-sample forecasting.
- The report discusses Christoffersen independence, but the transition matrix / conclusive p-value was not made available in the summary results. Do not claim a computed formal independence-test rejection.
- No raw LSEG data are redistributed in this repository. Licensing and five-person group attribution must be checked before publishing the private repository.
- The original compressed folder contains many PNGs/RDS/CSVs but **no source `.R` script**. The new `scripts/fit_models.R` is a transparent reimplementation based on the described assignment method, not the original script.
