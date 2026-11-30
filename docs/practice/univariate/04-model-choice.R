# In practice 2.4 -- Which model would you keep?
source("practice/univariate/helpers.R")
d <- univariate_data("swiss-growth.csv")
grid <- fit_arma_grid(d$growth, max_order = 3L)
model_table <- grid$table
print(model_table, digits = 4, row.names = FALSE)

# Look at convergence diagnostics before comparing information criteria.
model_aic <- model_table$model[which.min(model_table$AIC)]
model_bic <- model_table$model[which.min(model_table$BIC)]
selected <- unique(c(model_aic, model_bic))
print(c(AIC = model_aic, BIC = model_bic))
checks <- residual_checks(grid, selected)
print(checks, digits = 4, row.names = FALSE)
for (model in selected) {
  acf(residuals(grid$fits[[model]]), lag.max = 20,
      main = paste("Residual ACF --", model), ci.col = "grey50")
}
# Propose a model, one reason for your choice, and a limitation.
# A residual test alone does not validate all the assumptions or forecast performance.
