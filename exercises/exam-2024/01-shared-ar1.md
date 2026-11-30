---
id: ex-exam2024-shared-ar1
title: "Two AR(1) processes driven by a common shock"
difficulty: "Exam"
type: "True/false"
related: "ARsection"
---

## Statement

Let $x_t=\rho_xx_{t-1}+\varepsilon_t$ and $y_t=\rho_yy_{t-1}+\varepsilon_t$, where $\varepsilon_t\overset{i.i.d.}{\sim}\mathcal N(0,\sigma^2)$, $\sigma^2>0$, and $0<\rho_x<\rho_y<1$. Conditional moments at date $t$ use the history of both processes.

Use causal stationary solutions for stable components and initial values independent of future innovations. Take innovation variances as positive.

State whether each assertion is true or false and justify your answer.

1. The contemporaneous correlation between $x_t$ and $y_t$ is zero.
2. $\operatorname{Var}(y_t)=\operatorname{Var}(x_t)$.
3. $\mathbb E_t(y_{t+1})=\mathbb E_t(x_{t+1})$.
4. $\mathbb E_t(y_{t+h})=\rho_y^hy_t$ for every $h\ge1$.
5. $\operatorname{Cov}_t(x_{t+1},y_{t+1})=\sigma^2$.
