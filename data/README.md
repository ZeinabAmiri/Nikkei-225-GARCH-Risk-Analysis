# Data provenance

Only aggregated model outputs are committed: the published GARCH coefficients, ARMA model comparison and VaR hit summaries. Raw Nikkei index prices/returns, user-specific LSEG downloads, fitted RDS objects and daily forecasts are excluded pending redistribution review.

The `fit_models.R` script accepts a separately held `nikkei_returns.csv` with `TIMESTAMP` and `LOG_RETURN` columns. Model refits depend on package versions, solver choices and the training window. Output is **not** guaranteed to numerically match the original submission.
