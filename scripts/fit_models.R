# Optional model-fitting workflow. Source prices are NOT redistributed.
# Usage: Rscript scripts/fit_models.R /path/to/nikkei_returns.csv
# Package: rugarch
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1L) stop('Supply a local licensed CSV: nikkei_returns.csv')
suppressPackageStartupMessages(library(rugarch))
dat <- read.csv(args[[1]], stringsAsFactors=FALSE)
stopifnot(all(c('TIMESTAMP','LOG_RETURN') %in% names(dat)))
dat$TIMESTAMP <- as.Date(dat$TIMESTAMP)
dat <- dat[order(dat$TIMESTAMP), ]
r <- dat$LOG_RETURN
stopifnot(all(is.finite(r)), !anyDuplicated(dat$TIMESTAMP), length(r) > 1000)

# ARMA(p,q), p,q=0..5 with ML estimates for the conditional mean.
grid <- expand.grid(p=0:5, q=0:5)
grid$AIC <- NA_real_; grid$BIC <- NA_real_
for (i in seq_len(nrow(grid))) {
  fit <- tryCatch(stats::arima(r, order=c(grid$p[i],0,grid$q[i]), method='ML'), error=function(e) NULL)
  if (!is.null(fit)) { grid$AIC[i] <- AIC(fit); grid$BIC[i] <- BIC(fit) }
}
print(grid[order(grid$AIC), ][1:min(5, nrow(grid)),])
write.csv(grid, 'arma_grid_recomputed.csv', row.names=FALSE)

# Fixed assignment specification; a new run may differ by software/version.
spec <- ugarchspec(
 variance.model=list(model='sGARCH', garchOrder=c(1,1)),
 mean.model=list(armaOrder=c(2,3), include.mean=TRUE),
 distribution.model='std')
fit <- ugarchfit(spec=spec, data=r, solver='hybrid')
show(fit)

# OOS rolling forecasts: only preceding observations are used for estimation.
oos <- which(dat$TIMESTAMP >= as.Date('2025-01-01'))
stopifnot(length(oos)>0)
roll <- ugarchroll(spec, data=r, n.start=min(oos)-1,
 refit.every=21, refit.window='moving', window.size=500,
 forecast.length=NULL, calculate.VaR=TRUE, VaR.alpha=c(.01,.05),
 keep.coef=FALSE)
print(roll)
# Exact hit-sequence analysis requires aligned forecast and realized-return dates.
# This script does not claim to reproduce the full-sample 2931-day VaR summary.
