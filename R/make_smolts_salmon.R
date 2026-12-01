make_smolts_salmon <- function(
    smolts,
    smolt_age_probs
) {
  
  if (any(smolt_age_probs < 0) ||
      any(smolt_age_probs > 1) ||
      !isTRUE(all.equal(sum(smolt_age_probs), 1))) {
    stop("Smolt-age probabilities must be between 0 and 1 and sum to 1.")
  }
  
  smolts_by_age <- smolts * smolt_age_probs
  
  return(smolts_by_age)
}