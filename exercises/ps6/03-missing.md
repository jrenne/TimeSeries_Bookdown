---
id: ex-kf-missing
title: "A sensor outage and observation forecasts"
difficulty: Core
type: "Missing data"
related: kf-missing
---

## Statement

A scalar signal follows $\alpha_t=0.8\alpha_{t-1}+\eta_t$, with innovation variance $q=0.36$. It is observed as $y_t=\alpha_t+\varepsilon_t$, with measurement variance $r=0.5$. Assume mutually independent zero-mean Gaussian disturbances, independent of the initial state, as in the chapter model. At date $t$, $a_{t\mid t}=1$ and $\Sigma_{t\mid t}=0.2$.

1. With no observations for the next three dates, compute their predicted means and variances.
2. Give the three-step observation forecast variance and compare it with the state forecast variance.
3. What is the limiting state variance during a long outage? Contrast a random walk.
4. If only one of two correlated sensors is absent, explain which measurement covariance to use.
