In practice -- Chapter 5: Nonstationary processes

Extract nonstationarity-starter.zip. Open the extracted directory containing
'practice' as an RStudio project. Run scripts in sections after making a prediction.
Scripts also run from the complete course source directory.
All default activities use saved CSVs and base R: no account or internet is needed.

01-detrend-or-difference.R: levels, fitted detrending and first differences.
02-coefficient-below-one.R: true unit roots, estimated AR coefficients and forecasts.
03-spurious-regression.R: independent walks, regressions and Monte Carlo rates.
04-tests-disagree.R: null hypotheses, critical values and test sensitivity.
helpers.R supplies computations. data/SOURCES.txt documents all assumptions.

Optional: recompute formal tests with stationarity_grid(), requiring package urca.
It is already included in the course's recorded R environment. In a standalone
R installation, install it separately if needed: install.packages("urca").
The script never installs a package automatically.
Do not interpret a non-rejection as proof of H0, or a conventional Student
reference as a unit-root reference. Synthetic series are not observed macro data.
