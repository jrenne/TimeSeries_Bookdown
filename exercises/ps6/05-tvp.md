---
id: ex-kf-tvp
title: "Information about a time-varying slope"
difficulty: Advanced
type: "Gaussian regression"
related: kf-tvp
---

## Statement

Consider $y_t=\beta_tx_t+\varepsilon_t$, with $\beta_t=\beta_{t-1}+\eta_t$. Condition on a strictly exogenous regressor path. Let $r=\operatorname{Var}(\varepsilon_t)>0$ and $V_t=\operatorname{Var}(\beta_t\mid\mathcal I_{t-1})>0$.

1. Derive $K_t$ and the filtered variance in precision form.
2. Interpret $x_t=0$ and a negative $x_t$. Must a Kalman gain lie in $[0,1]$?
3. Distinguish the regression slope from a correlation.
4. Explain why smoothing a fitted beta path is not a real-time trading rule.
