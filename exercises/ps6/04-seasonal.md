---
id: ex-kf-seasonal
title: "A seasonal rotation"
difficulty: Core
type: "State dynamics"
related: kf-seasonal
---

## Statement

For a monthly annual harmonic, let $\lambda=2\pi/12$ and
$$C=\begin{pmatrix}\cos\lambda&\sin\lambda\\-\sin\lambda&\cos\lambda\end{pmatrix}.$$

1. Show that $C'C=I_2$ and $C^{12}=I_2$. What happens to amplitude without shocks?
2. Explain why replacing the top-right sine by a cosine is generally incorrect.
3. How many states are needed for a full monthly seasonal component? Explain the Nyquist case.
4. With seasonal innovations, must the seasonal contributions sum to exactly zero in every realized year?
