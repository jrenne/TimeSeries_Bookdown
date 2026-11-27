---
id: ex-rs-mixture-forecast
title: "Forecast uncertainty from latent regimes"
difficulty: "Advanced"
type: "Analytical"
related: "rs-forecasting"
---

## Statement

Let $y_t=c_{s_t}+0.5z_t$, where $c=(-1,1)'$ and $z_t\overset{i.i.d.}{\sim}\mathcal N(0,1)$. The transition matrix is
$$P=\begin{pmatrix}.9&.1\\.05&.95\end{pmatrix}.$$
At forecast origin $t$, the predicted probabilities for date $t+1$ are $(.25,.75)'$. The Gaussian innovations are independent of the Markov chain. Treat parameters as known.

1. Write the one-step predictive density and compute its mean and variance.
2. What part of the variance would be omitted by averaging only the within-regime variances?
3. Compute the regime probabilities, mean and variance for date $t+2$.
4. Explain how to obtain a 90% prediction interval without assuming that the predictive distribution is Gaussian.
