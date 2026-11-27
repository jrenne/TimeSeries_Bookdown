---
id: ex-kf-scalar
title: "A filter and a backward smoother"
difficulty: Core
type: "Gaussian conditioning"
related: kf-smoothing
---

## Statement

Consider $y_t=\alpha_t+\varepsilon_t$, $\alpha_t=\alpha_{t-1}+\eta_t$, with independent zero-mean, unit-variance Gaussian innovations and $\alpha_0\sim\mathcal N(0,1)$ independent of all future innovations. Observe $y_1=2$, $y_2=0$; parameters are known.

1. Compute the two predicted and filtered state means and variances.
2. Compute $J_1$, $a_{1\mid2}$ and $\Sigma_{1\mid2}$.
3. Explain why a lower conditional variance does not imply a smaller realized error for every possible true state.
4. Give the pointwise 95\% smoothed interval for $\alpha_1$ and state what uncertainty it includes.
