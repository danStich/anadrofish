# Tests for Atlantic salmon input validation


# Helper containing a valid baseline set of SAL parameters.
# Values are deterministic test values, not River Wye parameter estimates.
valid_salmon_inputs <- function() {
  
  list(
    n_init_1sw = 1000,
    n_init_msw = 500,
    
    female_prop_1sw = 0.2,
    female_prop_msw = 0.8,
    
    eggs_1sw = 3000,
    eggs_msw = 8000,
    
    repeat_mult_1sw = 2,
    repeat_mult_msw = 1.5,
    
    ricker_a = 0.017,
    ricker_b = 1.3e-8,
    
    smolt_age_probs = c(
      age1 = 0.1,
      age2 = 0.7,
      age3 = 0.2
    ),
    
    return_1sw = 0.03,
    return_msw = 0.01,
    
    rod_exploitation_1sw = 0.2,
    rod_exploitation_msw = 0.1,
    
    retention_1sw = 0,
    retention_msw = 0,
    
    release_mortality_1sw = 0.1,
    release_mortality_msw = 0.1,
    
    fw_mortality_1sw = 0.15,
    fw_mortality_msw = 0.10,
    
    repeat_prob_1sw_next = 0.10,
    repeat_prob_1sw_skip = 0.05,
    
    repeat_prob_msw_next = 0.10,
    repeat_prob_msw_skip = 0.05
  )
}


test_that("valid SAL inputs pass validation", {
  
  pars <- valid_salmon_inputs()
  
  expect_true(
    do.call(
      validate_salmon_inputs,
      pars
    )
  )
})


test_that("missing required SAL parameters are rejected", {
  
  pars <- valid_salmon_inputs()
  
  pars$return_1sw <- NULL
  
  expect_error(
    do.call(
      validate_salmon_inputs,
      pars
    ),
    "return_1sw"
  )
})


test_that("non-numeric SAL parameters are rejected", {
  
  pars <- valid_salmon_inputs()
  
  pars$eggs_1sw <- "3000"
  
  expect_error(
    do.call(
      validate_salmon_inputs,
      pars
    ),
    "finite numeric value"
  )
})


test_that("non-finite SAL parameters are rejected", {
  
  pars <- valid_salmon_inputs()
  
  pars$ricker_a <- Inf
  
  expect_error(
    do.call(
      validate_salmon_inputs,
      pars
    ),
    "finite numeric value"
  )
})


test_that("negative initial salmon abundance is rejected", {
  
  pars <- valid_salmon_inputs()
  
  pars$n_init_1sw <- -1
  
  expect_error(
    do.call(
      validate_salmon_inputs,
      pars
    ),
    "abundances cannot be negative"
  )
})


test_that("negative salmon fecundity is rejected", {
  
  pars <- valid_salmon_inputs()
  
  pars$eggs_msw <- -1
  
  expect_error(
    do.call(
      validate_salmon_inputs,
      pars
    ),
    "eggs per female cannot be negative"
  )
})


test_that("negative repeat fecundity multiplier is rejected", {
  
  pars <- valid_salmon_inputs()
  
  pars$repeat_mult_1sw <- -0.5
  
  expect_error(
    do.call(
      validate_salmon_inputs,
      pars
    ),
    "fecundity multipliers cannot be negative"
  )
})


test_that("negative Ricker alpha is rejected", {
  
  pars <- valid_salmon_inputs()
  
  pars$ricker_a <- -0.017
  
  expect_error(
    do.call(
      validate_salmon_inputs,
      pars
    ),
    "ricker_a.*cannot be negative"
  )
})


test_that("negative Ricker beta is rejected", {
  
  pars <- valid_salmon_inputs()
  
  pars$ricker_b <- -1.3e-8
  
  expect_error(
    do.call(
      validate_salmon_inputs,
      pars
    ),
    "ricker_b.*cannot be negative"
  )
})


test_that("probabilities below zero are rejected", {
  
  pars <- valid_salmon_inputs()
  
  pars$fw_mortality_1sw <- -0.1
  
  expect_error(
    do.call(
      validate_salmon_inputs,
      pars
    ),
    "fw_mortality_1sw"
  )
})


test_that("probabilities above one are rejected", {
  
  pars <- valid_salmon_inputs()
  
  pars$rod_exploitation_msw <- 1.1
  
  expect_error(
    do.call(
      validate_salmon_inputs,
      pars
    ),
    "rod_exploitation_msw"
  )
})


test_that("combined 1SW repeat probabilities cannot exceed one", {
  
  pars <- valid_salmon_inputs()
  
  pars$repeat_prob_1sw_next <- 0.7
  pars$repeat_prob_1sw_skip <- 0.4
  
  expect_error(
    do.call(
      validate_salmon_inputs,
      pars
    ),
    "combined 1SW"
  )
})


test_that("combined MSW repeat probabilities cannot exceed one", {
  
  pars <- valid_salmon_inputs()
  
  pars$repeat_prob_msw_next <- 0.6
  pars$repeat_prob_msw_skip <- 0.5
  
  expect_error(
    do.call(
      validate_salmon_inputs,
      pars
    ),
    "combined MSW"
  )
})


test_that("smolt-age probabilities must sum to one", {
  
  pars <- valid_salmon_inputs()
  
  pars$smolt_age_probs <- c(
    age1 = 0.2,
    age2 = 0.7,
    age3 = 0.2
  )
  
  expect_error(
    do.call(
      validate_salmon_inputs,
      pars
    ),
    "sum to 1"
  )
})


test_that("negative smolt-age probabilities are rejected", {
  
  pars <- valid_salmon_inputs()
  
  pars$smolt_age_probs <- c(
    age1 = -0.1,
    age2 = 0.9,
    age3 = 0.2
  )
  
  expect_error(
    do.call(
      validate_salmon_inputs,
      pars
    ),
    "between 0 and 1"
  )
})


test_that("unnamed smolt-age probabilities are rejected", {
  
  pars <- valid_salmon_inputs()
  
  pars$smolt_age_probs <- c(
    0.1,
    0.7,
    0.2
  )
  
  expect_error(
    do.call(
      validate_salmon_inputs,
      pars
    ),
    "named finite numeric vector"
  )
})


test_that("invalid smolt-age names are rejected", {
  
  pars <- valid_salmon_inputs()
  
  pars$smolt_age_probs <- c(
    one = 0.1,
    two = 0.7,
    three = 0.2
  )
  
  expect_error(
    do.call(
      validate_salmon_inputs,
      pars
    ),
    "format age1"
  )
})


test_that("duplicate smolt-age names are rejected", {
  
  pars <- valid_salmon_inputs()
  
  pars$smolt_age_probs <- c(
    age1 = 0.1,
    age2 = 0.7,
    age2 = 0.2
  )
  
  expect_error(
    do.call(
      validate_salmon_inputs,
      pars
    ),
    "must be unique"
  )
})


test_that("NA smolt-age probabilities are rejected", {
  
  pars <- valid_salmon_inputs()
  
  pars$smolt_age_probs <- c(
    age1 = 0.1,
    age2 = NA_real_,
    age3 = 0.9
  )
  
  expect_error(
    do.call(
      validate_salmon_inputs,
      pars
    ),
    "named finite numeric vector"
  )
})

test_that("sim_pop invokes SAL input validation", {
  
  wye_habitat <- data.frame(
    river = "Wye",
    region = "Wye",
    govt = "UK",
    lat = 51.9,
    lon = -2.6,
    dam_name = "Test barrier",
    dam_order = 1,
    Hab_sqkm = 1
  )
  
  expect_error(
    sim_pop(
      species = "SAL",
      river = "Wye",
      custom_habitat = wye_habitat,
      nyears = 5,
      
      n_init_1sw = 1000,
      n_init_msw = 500,
      
      female_prop_1sw = 1.2,
      female_prop_msw = 0.8,
      
      eggs_1sw = 3000,
      eggs_msw = 8000,
      
      repeat_mult_1sw = 2,
      repeat_mult_msw = 1.5,
      
      ricker_a = 0.017,
      ricker_b = 1.3e-8,
      
      smolt_age_probs = c(
        age1 = 0.1,
        age2 = 0.7,
        age3 = 0.2
      ),
      
      return_1sw = 0.03,
      return_msw = 0.01,
      
      rod_exploitation_1sw = 0.2,
      rod_exploitation_msw = 0.1,
      
      retention_1sw = 0,
      retention_msw = 0,
      
      release_mortality_1sw = 0.1,
      release_mortality_msw = 0.1,
      
      fw_mortality_1sw = 0.15,
      fw_mortality_msw = 0.10,
      
      repeat_prob_1sw_next = 0.10,
      repeat_prob_1sw_skip = 0.05,
      
      repeat_prob_msw_next = 0.10,
      repeat_prob_msw_skip = 0.05
    ),
    "female_prop_1sw"
  )
})

test_that("valid SAL warm-up return vectors are accepted", {
  
  pars <- valid_salmon_inputs()
  
  pars$warmup_returns_1sw <- c(1669, 632, 558, 169, 345)
  pars$warmup_returns_msw <- c(3648, 2514, 4298, 2554, 2140)
  
  expect_true(
    do.call(validate_salmon_inputs, pars)
  )
})

test_that("SAL warm-up return vectors must be supplied together", {
  
  pars <- valid_salmon_inputs()
  
  pars$warmup_returns_1sw <- c(1669, 632, 558, 169, 345)
  pars$warmup_returns_msw <- NULL
  
  expect_error(
    do.call(validate_salmon_inputs, pars),
    "both be supplied or both be NULL"
  )
})

test_that("SAL warm-up return vectors must have equal length", {
  
  pars <- valid_salmon_inputs()
  
  pars$warmup_returns_1sw <- c(1669, 632, 558, 169, 345)
  pars$warmup_returns_msw <- c(3648, 2514, 4298, 2554)
  
  expect_error(
    do.call(validate_salmon_inputs, pars),
    "equal-length"
  )
})

test_that("SAL warm-up returns cannot contain negative abundance", {
  
  pars <- valid_salmon_inputs()
  
  pars$warmup_returns_1sw <- c(1669, 632, -1, 169, 345)
  pars$warmup_returns_msw <- c(3648, 2514, 4298, 2554, 2140)
  
  expect_error(
    do.call(validate_salmon_inputs, pars),
    "non-negative"
  )
})
