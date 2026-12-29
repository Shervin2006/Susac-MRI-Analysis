source("R/metrics.R")
d <- read.csv("data/diagnostic.csv", stringsAsFactors = FALSE)
events <- read.csv("data/events.csv", stringsAsFactors = FALSE)
a <- accuracy(d)
b <- recurrence(events)
dir.create("results", showWarnings = FALSE)
write.csv(a, "results/diagnostic.csv", row.names = FALSE)
write.csv(b, "results/recurrence.csv", row.names = FALSE)
print(a)
print(b)
pdf("results/accuracy.pdf", width = 8, height = 4)
par(mar = c(4, 10, 4, 1), las = 1)
plot(NA, xlim = c(0, 100), ylim = c(0.5, 4.5), yaxt = "n",
     ylab = "", xlab = "Percent", main = "Synthetic MRI criteria with exact 95% intervals")
axis(2, at = 4:1, labels = rep(a$rule, 2), tick = FALSE)
for (i in 1:2) {
  y <- c(5-i, 3-i)
  cols <- c("#11695E", "#6F469D")
  segments(100*c(a$sens_low[i], a$spec_low[i]), y,
           100*c(a$sens_high[i], a$spec_high[i]), y, col = cols, lwd = 2)
  points(100*c(a$sensitivity[i], a$specificity[i]), y, col = cols, pch = 19)
}
legend("bottomleft", c("Sensitivity", "Specificity"), pch = 19,
       col = c("#11695E", "#6F469D"), bty = "n", cex = 0.8)
dev.off()
