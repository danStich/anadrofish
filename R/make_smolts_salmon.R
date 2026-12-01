#' @title Allocate Atlantic salmon smolts by freshwater age
#'
#' @description Allocates Ricker-predicted Atlantic salmon smolt
#' production among freshwater smolt ages.
#'
#' @param smolts Total number of smolts predicted from an egg cohort
#' using the Ricker stock-recruitment relationship.
#'
#' @param smolt_age_probs Named numeric vector containing the
#' proportion of smolts migrating at each freshwater age.
#' Values must be between 0 and 1 and sum to 1.
#' Names must follow the format "age1", "age2", etc.
#'
#' @details
#' The River Wye PVA uses observed annual smolt-age composition
#' as an approximation of the smolt-age distribution within
#' individual egg cohorts.
#'
#' This assumes that annual smolt-age composition is representative
#' of cohort-level smolting probabilities.
#'
#' The function allocates total predicted smolts among freshwater
#' ages but does not schedule smolt migration into future years.
#' Cohort timing is handled separately within the population model.
#'
#' @return A named numeric vector containing predicted smolt
#' abundance at each freshwater age.
#'
#' @export
#'
make_smolts_salmon <- function(
    smolts,
    smolt_age_probs
) {
  
  # Check total smolt abundance
  if (!is.numeric(smolts) ||
      length(smolts) != 1 ||
      !is.finite(smolts) ||
      smolts < 0) {
    
    stop("smolts must be one non-negative finite number.")
  }
  
  # Check smolt-age probabilities
  if (!is.numeric(smolt_age_probs) ||
      length(smolt_age_probs) == 0 ||
      is.null(names(smolt_age_probs)) ||
      anyNA(smolt_age_probs) ||
      any(!is.finite(smolt_age_probs)) ||
      any(smolt_age_probs < 0) ||
      any(smolt_age_probs > 1) ||
      !isTRUE(all.equal(sum(smolt_age_probs), 1))) {
    
    stop(
      "Smolt-age probabilities must be named, between 0 and 1, and sum to 1."
    )
  }
  
  # Check freshwater age labels
  if (anyNA(names(smolt_age_probs)) ||
      any(!grepl("^age[1-9][0-9]*$", names(smolt_age_probs))) ||
      anyDuplicated(names(smolt_age_probs))) {
    
    stop(
      "Smolt-age names must be unique and follow the format age1, age2, age3, etc."
    )
  }
  
  # Allocate predicted smolts among freshwater ages
  smolts_by_age <- smolts * smolt_age_probs
  
  # Return smolts by age
  return(smolts_by_age)
  
}
