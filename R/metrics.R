# All rows are fictional. The two MRI criteria apply to the same participants.
accuracy <- function(d) {
  stopifnot(identical(sort(d$group), c("comparison", "susac")))
  m <- as.matrix(d[match(c("susac", "comparison"), d$group),
                   c("central", "other_only", "none")])
  stopifnot(is.numeric(m), all(is.finite(m)), all(m >= 0),
            all(m == floor(m)), all(rowSums(m) > 0))
  totals <- rowSums(m)
  evaluate <- function(label, positive) {
    tp <- positive[1]
    fp <- positive[2]
    tn <- totals[2] - fp
    sens <- tp / totals[1]
    spec <- tn / totals[2]
    ci_s <- binom.test(tp, totals[1])$conf.int
    ci_p <- binom.test(tn, totals[2])$conf.int
    lr <- if (fp > 0) sens / (fp / totals[2]) else if (tp > 0) Inf else NA_real_
    data.frame(rule = label, TP = tp, FN = totals[1] - tp, FP = fp, TN = tn,
               sensitivity = sens, sens_low = ci_s[1], sens_high = ci_s[2],
               specificity = spec, spec_low = ci_p[1], spec_high = ci_p[2],
               LR_positive = lr, row.names = NULL)
  }
  rbind(evaluate("Any callosal lesion", m[, 1] + m[, 2]),
        evaluate("Central lesion", m[, 1]))
}

recurrence <- function(events) {
  stopifnot(nrow(events) > 0, !anyNA(events), all(nzchar(events$id)),
            all(events$visit > 0), all(events$visit == floor(events$visit)),
            !anyDuplicated(events[c("id", "visit")]),
            all(events$change %in% c("stable", "improved", "worse", "unknown")),
            all(events$uncertain %in% 0:1))
  sorted <- events[order(events$id, events$visit), ]
  first <- sorted[!duplicated(sorted$id), ]
  summarize <- function(x, label) {
    known <- sum(x$change != "unknown")
    hits <- sum(x$change %in% c("stable", "improved"))
    missing <- nrow(x) - known
    ratio <- function(a,b) if (b > 0) a / b else NA_real_
    data.frame(scenario = label, people = nrow(x), evaluable = known,
               stable_or_improved = hits, unknown = missing,
               proportion = ratio(hits, known), lower_bound = ratio(hits, nrow(x)),
               upper_bound = ratio(hits + missing, nrow(x)))
  }
  rbind(summarize(first, "First event"),
        summarize(first[first$uncertain == 0, ], "First event, certain only"))
}
