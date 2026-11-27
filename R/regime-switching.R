# Plot shading for the regime-switching chapter; statistical routines are in IdSS.
ms_shade <- function(x, indicator, col="grey90") {
  if(length(x)!=length(indicator)) stop("Shading dates and indicators must align")
  r <- rle(as.logical(indicator)); ends <- cumsum(r$lengths)
  starts <- c(1L,head(ends,-1L)+1L); y <- par("usr")[3:4]
  numeric_x <- as.numeric(x)
  boundaries <- c(numeric_x[1]-(numeric_x[2]-numeric_x[1])/2,
                  (head(numeric_x,-1)+tail(numeric_x,-1))/2,
                  tail(numeric_x,1)+diff(tail(numeric_x,2))/2)
  for(j in which(r$values)) rect(boundaries[starts[j]],y[1],boundaries[ends[j]+1L],
                                 y[2],col=col,border=NA)
  invisible(NULL)
}
