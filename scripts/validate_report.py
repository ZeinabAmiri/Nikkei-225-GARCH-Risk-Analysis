#!/usr/bin/env python3
"""Validate published QRM aggregate results; no raw LSEG prices required."""
from pathlib import Path
import csv
import math

ROOT = Path(__file__).resolve().parents[1]

def read(name):
    with (ROOT / 'data' / name).open(newline='', encoding='utf-8-sig') as f:
        return list(csv.DictReader(f))

def kupiec_lr(n, hits, p):
    if n <= 0 or not 0 < p < 1 or not 0 <= hits <= n:
        raise ValueError('Invalid count or probability')
    q = hits / n
    def term(k, x):
        return 0 if k == 0 else k * math.log(x)
    observed = term(hits, q) + term(n-hits, 1-q)
    null = term(hits, p) + term(n-hits, 1-p)
    return 2 * (observed - null)

def check():
    xs = read('var_backtest_summary.csv')
    for r in xs:
        n, h, p = int(r['observations']), int(r['exceedances']), float(r['nominal_probability'])
        assert n == 2931
        rate = 100 * h/n
        lr = kupiec_lr(n, h, p)
        pv = math.erfc(math.sqrt(lr/2))
        assert abs(rate-float(r['observed_percent'])) < 0.01
        print(f"VaR {p:.0%}: {h}/{n} exceedances = {rate:.3f}%; Kupiec LR={lr:.3f}; p={pv:.5g}")
    ps = {r['parameter']:float(r['estimate']) for r in read('garch_parameters.csv')}
    persistence = ps['alpha1'] + ps['beta1']
    longrun = ps['omega'] / (1-persistence)
    halflife = math.log(0.5) / math.log(persistence)
    assert abs(persistence - .93097243265) < .00001
    print(f"GARCH persistence={persistence:.6f}; long-run variance={longrun:.8f}; half-life={halflife:.2f} trading days")
    return True

if __name__ == '__main__':
    check()
