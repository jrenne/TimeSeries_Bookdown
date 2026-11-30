# In practice 1.3 -- How precisely do we know average growth?
source("practice/basics/helpers.R")
d <- practice_data("us-macro.csv")
y <- d$growth

# Before running: should allowing for dependence necessarily widen the interval?
acf(y, lag.max = 20, main = "Quarterly US real-GDP growth")
intervals <- mean_intervals(y, qs = c(4L, 8L, 12L, 20L))
print(intervals, digits = 4, row.names = FALSE)
old_par <- par(mar = c(4, 10, 1, 1))
plot_intervals(intervals)
par(old_par)

# Discuss: what does this interval measure, and what does it leave out?
# Explore: use the first or second subperiod from activity 1.1.
# Do not select q to obtain a preferred conclusion.
