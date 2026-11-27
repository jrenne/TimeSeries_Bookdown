---
id: ex-rs-filter-smoother
title: "Filtering versus smoothing"
difficulty: "Core"
type: "Bayesian inference"
related: "rs-smoothing"
---

## Statement

Consider $y_t=c_{s_t}+z_t$, where $c=(-1,1)'$, $z_t\overset{i.i.d.}{\sim}\mathcal N(0,1)$, and
$$P=\begin{pmatrix}.9&.1\\.2&.8\end{pmatrix}.$$
At the first date the predicted probabilities are $(.5,.5)'$, and the observed values are $y_1=1$ and $y_2=-1$. The Gaussian innovations are independent of the Markov chain. Treat parameters as known.

1. Compute $\xi_{1\mid1}$, $\xi_{2\mid1}$ and $\xi_{2\mid2}$.
2. Apply the backward recursion to compute $\xi_{1\mid2}$.
3. Explain the direction of the revision to the probability of regime 2 at date 1.
4. Does smoothing guarantee a correct state classification at each date? Does it use information available at date 1?
