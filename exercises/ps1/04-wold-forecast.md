---
id: ex-wold-forecast
title: "Moving-average representations and forecasts"
difficulty: "Advanced"
type: "Analytical"
related: "IRFARMA"
---

## Statement

For each stationary process in Exercise \@ref(exr:ex-stationarity):

1. Derive the first four causal MA coefficients $\psi_0,\ldots,\psi_3$ in $y_t-\mu=\sum_{j=0}^{\infty}\psi_j\varepsilon_{t-j}$.
2. Compute the three-step-ahead conditional forecast $\mathbb E_t(y_{t+3})$.
3. Compute the corresponding forecast-error variance.

Take the innovations to be i.i.d. with variance $\sigma^2>0$ and use their full history $\mathcal F_t=\sigma(\varepsilon_t,\varepsilon_{t-1},\ldots)$. Use the causal stationary solution in each case. Explain why the supplied MA representation need not itself be the Wold representation based on the history of $y$; stable invertibility is sufficient, but not necessary, for fundamentalness.
