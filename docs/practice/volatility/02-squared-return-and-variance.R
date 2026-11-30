# In practice 7.2 -- Does a large return reveal the day's volatility?
source("practice/volatility/helpers.R")
d <- volatility_data("arch-simulation.csv")
# h[t] is determined BEFORE u[t] is observed. It uses past returns, not u[t].
plot_squared_proxy(d)
proxy_summary <- data.frame(mean_h=mean(d$h),mean_u_squared=mean(d$u_squared),
                           mean_u_squared_over_h=mean(d$u_squared/d$h))
print(proxy_summary,digits=4,row.names=FALSE)
print(d[101:108,],digits=4,row.names=FALSE)
# E[u[t]^2 | past] = h[t] does not imply u[t]^2 = h[t] on a given day.
# Can u[t]^2 be used to explain h[t+1] before observing u[t]?
# Which information becomes available at the end of t?
