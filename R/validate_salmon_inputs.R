#' @title Validate Atlantic salmon simulation inputs
#'
#' @description
#' Validates Atlantic salmon life-history and population parameters
#' supplied to \code{sim_pop()} before the simulation begins.
#'
#' @param n_init_1sw Initial number of returning 1SW adults.
#' @param n_init_msw Initial number of returning MSW adults.
#'
#' @param female_prop_1sw Proportion female among first-time 1SW adults.
#' @param female_prop_msw Proportion female among first-time MSW adults.
#'
#' @param eggs_1sw Eggs per first-time 1SW female.
#' @param eggs_msw Eggs per first-time MSW female.
#'
#' @param repeat_mult_1sw Fecundity multiplier for female repeat
#' spawners originating as 1SW fish.
#' @param repeat_mult_msw Fecundity multiplier for female repeat
#' spawners originating as MSW fish.
#'
#' @param ricker_a Density-independent productivity parameter for the
#' Ricker egg-to-smolt relationship.
#' @param ricker_b Density-dependent parameter for the Ricker
#' egg-to-smolt relationship.
#'
#' @param smolt_age_probs Named numeric vector of assumed cohort-level
#' smolt-age probabilities. Values must be between 0 and 1 and sum to 1.
#'
#' @param return_1sw Smolt-to-adult return probability for 1SW fish.
#' @param return_msw Smolt-to-adult return probability for MSW fish.
#'
#' @param rod_exploitation_1sw Proportion of 1SW adults caught by
#' the rod fishery.
#' @param rod_exploitation_msw Proportion of MSW adults caught by
#' the rod fishery.
#'
#' @param retention_1sw Proportion of caught 1SW adults retained.
#' @param retention_msw Proportion of caught MSW adults retained.
#'
#' @param release_mortality_1sw Proportion of released 1SW adults
#' dying following release.
#' @param release_mortality_msw Proportion of released MSW adults
#' dying following release.
#'
#' @param fw_mortality_1sw Proportion of 1SW adults dying from
#' natural freshwater mortality before spawning.
#' @param fw_mortality_msw Proportion of MSW adults dying from
#' natural freshwater mortality before spawning.
#'
#' @param repeat_prob_1sw_next Probability that a female 1SW spawner
#' returns as a repeat spawner in the following year.
#' @param repeat_prob_1sw_skip Probability that a female 1SW spawner
#' returns as a repeat spawner after skipping one spawning year.
#' @param repeat_prob_msw_next Probability that a female MSW spawner
#' returns as a repeat spawner in the following year.
#' @param repeat_prob_msw_skip Probability that a female MSW spawner
#' returns as a repeat spawner after skipping one spawning year.
#'
#' @param warmup_returns_1sw Optional numeric vector of observed 1SW adult
#' returns used to initialise Atlantic salmon cohort queues before the
#' forecast period. Must be supplied together with
#' \code{warmup_returns_msw}.
#'
#' @param warmup_returns_msw Optional numeric vector of observed MSW adult
#' returns used to initialise Atlantic salmon cohort queues before the
#' forecast period. Must be supplied together with
#' \code{warmup_returns_1sw}.
#'
#' @return Invisibly returns \code{TRUE} when all inputs are valid.
#'
#' @export
#'
validate_salmon_inputs <- function(
    n_init_1sw,
    n_init_msw,
    female_prop_1sw,
    female_prop_msw,
    eggs_1sw,
    eggs_msw,
    repeat_mult_1sw,
    repeat_mult_msw,
    ricker_a,
    ricker_b,
    smolt_age_probs,
    return_1sw,
    return_msw,
    rod_exploitation_1sw,
    rod_exploitation_msw,
    retention_1sw,
    retention_msw,
    release_mortality_1sw,
    release_mortality_msw,
    fw_mortality_1sw,
    fw_mortality_msw,
    repeat_prob_1sw_next,
    repeat_prob_1sw_skip,
    repeat_prob_msw_next,
    repeat_prob_msw_skip,
    warmup_returns_1sw = NULL,
    warmup_returns_msw = NULL
) {
  
  # ------------------------------------------------------------
  # Required scalar parameters
  # ------------------------------------------------------------
  
  scalar_inputs <- list(
    n_init_1sw = n_init_1sw,
    n_init_msw = n_init_msw,
    female_prop_1sw = female_prop_1sw,
    female_prop_msw = female_prop_msw,
    eggs_1sw = eggs_1sw,
    eggs_msw = eggs_msw,
    repeat_mult_1sw = repeat_mult_1sw,
    repeat_mult_msw = repeat_mult_msw,
    ricker_a = ricker_a,
    ricker_b = ricker_b,
    return_1sw = return_1sw,
    return_msw = return_msw,
    rod_exploitation_1sw = rod_exploitation_1sw,
    rod_exploitation_msw = rod_exploitation_msw,
    retention_1sw = retention_1sw,
    retention_msw = retention_msw,
    release_mortality_1sw = release_mortality_1sw,
    release_mortality_msw = release_mortality_msw,
    fw_mortality_1sw = fw_mortality_1sw,
    fw_mortality_msw = fw_mortality_msw,
    repeat_prob_1sw_next = repeat_prob_1sw_next,
    repeat_prob_1sw_skip = repeat_prob_1sw_skip,
    repeat_prob_msw_next = repeat_prob_msw_next,
    repeat_prob_msw_skip = repeat_prob_msw_skip
  )
  
  missing_inputs <- names(
    scalar_inputs[
      vapply(scalar_inputs, is.null, logical(1))
    ]
  )
  
  if (length(missing_inputs) > 0) {
    stop(
      paste0(
        "The following required SAL parameters are missing: ",
        paste(missing_inputs, collapse = ", "),
        "."
      )
    )
  }
  
  invalid_scalar <- vapply(
    scalar_inputs,
    function(x) {
      !is.numeric(x) ||
        length(x) != 1 ||
        is.na(x) ||
        !is.finite(x)
    },
    logical(1)
  )
  
  if (any(invalid_scalar)) {
    stop(
      paste0(
        "The following SAL parameters must each be one finite numeric value: ",
        paste(names(scalar_inputs)[invalid_scalar], collapse = ", "),
        "."
      )
    )
  }
  
  
  # ------------------------------------------------------------
  # Initial abundance
  # ------------------------------------------------------------
  
  if (n_init_1sw < 0 || n_init_msw < 0) {
    stop(
      "Initial SAL 1SW and MSW returning-adult abundances cannot be negative."
    )
  }
  
  
  # ------------------------------------------------------------
  # Fecundity
  # ------------------------------------------------------------
  
  if (eggs_1sw < 0 || eggs_msw < 0) {
    stop(
      "SAL eggs per female cannot be negative."
    )
  }
  
  if (repeat_mult_1sw < 0 || repeat_mult_msw < 0) {
    stop(
      "SAL repeat-spawner fecundity multipliers cannot be negative."
    )
  }
  
  
  # ------------------------------------------------------------
  # Ricker parameters
  # ------------------------------------------------------------
  
  if (ricker_a < 0) {
    stop(
      "SAL Ricker parameter 'ricker_a' cannot be negative."
    )
  }
  
  if (ricker_b < 0) {
    stop(
      "SAL Ricker parameter 'ricker_b' cannot be negative."
    )
  }
  
  
  # ------------------------------------------------------------
  # Probability parameters
  # ------------------------------------------------------------
  
  probabilities <- c(
    female_prop_1sw = female_prop_1sw,
    female_prop_msw = female_prop_msw,
    
    return_1sw = return_1sw,
    return_msw = return_msw,
    
    rod_exploitation_1sw = rod_exploitation_1sw,
    rod_exploitation_msw = rod_exploitation_msw,
    
    retention_1sw = retention_1sw,
    retention_msw = retention_msw,
    
    release_mortality_1sw = release_mortality_1sw,
    release_mortality_msw = release_mortality_msw,
    
    fw_mortality_1sw = fw_mortality_1sw,
    fw_mortality_msw = fw_mortality_msw,
    
    repeat_prob_1sw_next = repeat_prob_1sw_next,
    repeat_prob_1sw_skip = repeat_prob_1sw_skip,
    
    repeat_prob_msw_next = repeat_prob_msw_next,
    repeat_prob_msw_skip = repeat_prob_msw_skip
  )
  
  invalid_probabilities <-
    probabilities < 0 | probabilities > 1
  
  if (any(invalid_probabilities)) {
    stop(
      paste0(
        "The following SAL probability parameters must be between 0 and 1: ",
        paste(
          names(probabilities)[invalid_probabilities],
          collapse = ", "
        ),
        "."
      )
    )
  }
  
  
  # ------------------------------------------------------------
  # Repeat-spawner probabilities
  # ------------------------------------------------------------
  
  if (
    repeat_prob_1sw_next +
    repeat_prob_1sw_skip > 1
  ) {
    stop(
      paste0(
        "The combined 1SW consecutive- and skipped-year ",
        "repeat-spawner probabilities cannot exceed 1."
      )
    )
  }
  
  if (
    repeat_prob_msw_next +
    repeat_prob_msw_skip > 1
  ) {
    stop(
      paste0(
        "The combined MSW consecutive- and skipped-year ",
        "repeat-spawner probabilities cannot exceed 1."
      )
    )
  }
  
  
  # ------------------------------------------------------------
  # Warm-up adult returns
  # ------------------------------------------------------------
  
  # Either both warm-up vectors must be supplied, or neither
  if (xor(
    is.null(warmup_returns_1sw),
    is.null(warmup_returns_msw)
  )) {
    stop(
      paste0(
        "SAL warm-up 1SW and MSW return vectors must either ",
        "both be supplied or both be NULL."
      )
    )
  }
  
  # Validate supplied warm-up vectors
  if (!is.null(warmup_returns_1sw)) {
    
    if (
      !is.numeric(warmup_returns_1sw) ||
      !is.numeric(warmup_returns_msw) ||
      length(warmup_returns_1sw) == 0 ||
      length(warmup_returns_1sw) != length(warmup_returns_msw) ||
      anyNA(warmup_returns_1sw) ||
      anyNA(warmup_returns_msw) ||
      any(!is.finite(warmup_returns_1sw)) ||
      any(!is.finite(warmup_returns_msw)) ||
      any(warmup_returns_1sw < 0) ||
      any(warmup_returns_msw < 0)
    ) {
      stop(
        paste0(
          "SAL warm-up return vectors must be non-empty, equal-length, ",
          "finite, non-negative numeric vectors."
        )
      )
    }
  }
  
  
  # ------------------------------------------------------------
  # Smolt-age probabilities
  # ------------------------------------------------------------
  
  if (
    !is.numeric(smolt_age_probs) ||
    length(smolt_age_probs) == 0 ||
    is.null(names(smolt_age_probs)) ||
    anyNA(smolt_age_probs) ||
    any(!is.finite(smolt_age_probs))
  ) {
    stop(
      paste0(
        "SAL smolt-age probabilities must be a named finite ",
        "numeric vector."
      )
    )
  }
  
  if (
    any(smolt_age_probs < 0) ||
    any(smolt_age_probs > 1)
  ) {
    stop(
      "SAL smolt-age probabilities must be between 0 and 1."
    )
  }
  
  if (
    !isTRUE(
      all.equal(
        sum(smolt_age_probs),
        1
      )
    )
  ) {
    stop(
      "SAL smolt-age probabilities must sum to 1."
    )
  }
  
  if (
    anyNA(names(smolt_age_probs)) ||
    anyDuplicated(names(smolt_age_probs)) ||
    any(
      !grepl(
        "^age[1-9][0-9]*$",
        names(smolt_age_probs)
      )
    )
  ) {
    stop(
      paste0(
        "SAL smolt-age names must be unique and follow ",
        "the format age1, age2, age3, etc."
      )
    )
  }
  
  
  # ------------------------------------------------------------
  # Successful validation
  # ------------------------------------------------------------
  
  invisible(TRUE)
}