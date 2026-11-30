In practice -- Chapter 4: Forecasting

Extract forecasting-starter.zip. In RStudio open the extracted directory
containing 'practice' as a project. Run scripts in sections after discussing
the questions. Scripts also run from the full course source root.
Only base R and standard stats/graphics packages are needed.
All data and recorded forecasts are local; no account or internet is required.

01-optimal-forecast.R: predictive scenarios, squared loss and absolute loss.
02-forecast-interval.R: population mean versus future observation uncertainty.
03-out-of-sample.R: inspect parameter cutoffs and compare recorded protocols.
04-forecast-winner.R: scores by horizon/period and qualified DM diagnostics.
helpers.R supplies the estimators, forecast recursion, evaluation and HAC tools.
data/SOURCES.txt defines units, transformations and forecast protocol fields.
Recomputing all records with make_backtest() is optional; the saved CSV lets
you focus on the comparison without waiting for all model fits.
