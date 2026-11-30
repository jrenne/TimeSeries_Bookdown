# In practice 2.2 -- How long does a shock last?
source("practice/univariate/helpers.R")
d <- univariate_data("swiss-growth.csv")
y <- d$growth  # Percent annual log growth: 100 * diff(log(real GDP)).
ar1 <- arima(y, order = c(1, 0, 0), method = "ML", include.mean = TRUE)
ma2 <- arima(y, order = c(0, 0, 2), method = "ML", include.mean = TRUE)
stopifnot(ar1$code == 0L, ma2$code == 0L)
a <- arma_parts(ar1); b <- arma_parts(ma2)
horizon <- 0:20

# A unit innovation increases growth by one percentage point on impact in each model.
responses <- cbind("AR(1)" = dynamic_response(a$phi, c(1, a$theta), max(horizon)),
                   "MA(2)" = dynamic_response(b$phi, c(1, b$theta), max(horizon)))
# The response of 100 * log(GDP) is the cumulative growth response.
cumulative <- apply(responses, 2, cumsum)
gdp_percent <- 100 * expm1(cumulative / 100)
compare_response_plots(horizon, responses, gdp_percent, colnames(responses),
  "Years after innovation", "Growth response (pp)", "GDP level response (%)")
response_table <- data.frame(horizon = horizon, AR1_growth = responses[, 1],
  MA2_growth = responses[, 2], AR1_GDP_pct = gdp_percent[, 1], MA2_GDP_pct = gdp_percent[, 2])
print(response_table, digits = 4, row.names = FALSE)
# Explain what is held fixed in this comparison and what a 'shock' means here.
