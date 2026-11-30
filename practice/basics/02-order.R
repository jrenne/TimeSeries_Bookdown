# In practice 1.2 -- Does the order of observations matter?
# Before running: predict which summaries a permutation will preserve.
source("practice/basics/helpers.R")
d <- practice_data("swiss-growth.csv")
set.seed(1101)
original <- d$growth
shuffled <- sample(original)

old_par <- par(mfrow = c(2, 1), mar = c(4, 4, 2, 1))
plot(d$year, original, type = "l", xlab = "Year", ylab = "Growth (%)",
     main = "A", ylim = range(original))
plot(d$year, shuffled, type = "l", xlab = "Position labelled by year", ylab = "Growth (%)",
     main = "B", ylim = range(original))
par(old_par)

# Run this part after discussing the two plots.
summaries <- function(x) c(mean = mean(x), variance = var(x),
                           lag1 = as.numeric(acf(x, lag.max = 1, plot = FALSE)$acf[2]))
print(rbind(A = summaries(original), B = summaries(shuffled)))

# Explore: change the seed and repeat the permutation.
# Does the sample lag-one autocorrelation always move closer to zero?
