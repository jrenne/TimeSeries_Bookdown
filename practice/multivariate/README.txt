In practice -- Chapter 3: Multivariate models

Extract multivariate-starter.zip and open the extracted directory containing
'practice' as an RStudio project. Run each script in sections.
The same scripts also run from the full course source root.
Only base R and its standard stats/graphics packages are required.
All input data are local CSV files: no account, API key or internet is needed.

01-granger.R: predictive lag restrictions versus contemporaneous dependence.
02-ordering.R: same fitted VAR, two recursive identifications.
03-long-run.R: imposed long-run restrictions versus estimated short-run paths.
04-irf-uncertainty.R: point estimates, bootstrap bands and lag sensitivity.
helpers.R supplies estimation, identification, response and bootstrap tools.
The four activities do not require the Chapter 1 or Chapter 2 starter folders.

Data definitions, original sources and units are in data/SOURCES.txt.
The 25-basis-point impact in activities 3.2/3.4 is a fixed normalization.
The bootstrap illustration assumes a stable model with iid innovations.
