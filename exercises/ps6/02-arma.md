---
id: ex-kf-arma
title: "ARMA likelihood through a latent state"
difficulty: Core
type: "State representation"
related: kf-model
---

## Statement

Let $y_t-\mu=\phi(y_{t-1}-\mu)+u_t+\theta u_{t-1}$, with $|\phi|<1$ and $u_t\overset{i.i.d.}{\sim}\mathcal N(0,\sigma^2)$.

1. For $\boldsymbol\alpha_t=(y_t-\mu,u_t)'$, derive $F,Z,Q,R,c,d$.
2. Derive its stationary covariance, including the off-diagonal entry.
3. Explain why replacing the common state innovation by independent state shocks generally changes the likelihood. Identify a parameter case where the observation likelihood is unaffected.
4. Explain why comparing with R's profiled ARMA likelihood requires matching the innovation variance and constants.
