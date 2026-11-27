---
id: ex-stationarity
title: "Stationarity of ARMA processes"
difficulty: "Core"
type: "Analytical"
related: "ARsection"
---

## Statement

For each process below, determine whether it admits a causal covariance-stationary solution. Use that stationary solution whenever it exists; noncausal solutions depending on future shocks are excluded. When it is, identify an ARMA representation and justify your answer using the roots of the autoregressive polynomial.

1. $y_t=y_{t-1}+\varepsilon_t$.
2. $y_t=0.9y_{t-1}+\varepsilon_t+\varepsilon_{t-1}$.
3. $y_t=\varepsilon_t+\varepsilon_{t-1}+2\varepsilon_{t-2}$.
4. $y_t=0.9y_{t-1}+0.2y_{t-2}+\varepsilon_t$.
5. $y_t=0.9y_{t-1}-0.2y_{t-2}+\varepsilon_t$.

Assume throughout that $\{\varepsilon_t\}$ is i.i.d. with zero mean and finite positive variance.
