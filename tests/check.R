source("R/metrics.R")
d <- read.csv("data/diagnostic.csv", stringsAsFactors = FALSE)
e <- read.csv("data/events.csv", stringsAsFactors = FALSE)
a <- accuracy(d)
b <- recurrence(e)
same <- function(x,y) isTRUE(all.equal(x,y))
fails <- function(expr) inherits(try(expr, silent = TRUE), "try-error")
stopifnot(same(a$sensitivity, c(.9,.75)), same(a$specificity, c(.4,.9)),
          same(a$LR_positive, c(1.5,7.5)), same(b$proportion, c(4/10,3/8)),
          same(b$lower_bound, c(4/12,3/9)), same(b$upper_bound, c(6/12,4/9)),
          identical(b, recurrence(e[nrow(e):1, ])),
          fails(recurrence(rbind(e,e[1,]))), fails(accuracy(transform(d, none = -1))),
          all(is.na(recurrence(transform(e, change = "unknown"))$proportion)))
d$central[d$group == "comparison"] <- 0
stopifnot(is.infinite(accuracy(d)$LR_positive[2]))
d$central[] <- 0
stopifnot(is.na(accuracy(d)$LR_positive[2]))
cat("Checks passed.\n")
