# =============================================================================
# End-to-end tests for Atlantic salmon sim_pop()
# =============================================================================
#
# These tests check the deterministic Atlantic salmon life-cycle pathway
# implemented within sim_pop().
#
# Test values are illustrative and are not River Wye model parameter estimates.
#
# The tests cover:
#   - multi-year simulation output
#   - initial 1SW and MSW returns
#   - freshwater smolt cohort timing
#   - downstream smolt passage
#   - 1SW and MSW marine return lags
#   - female repeat-spawner timing
#   - non-negative and finite population states
#
# =============================================================================


test_that("SAL runs a deterministic multi-year simulation correctly", {
  
  # ---------------------------------------------------------------------------
  # Test habitat
  # ---------------------------------------------------------------------------
  
  test_habitat <- data.frame(
    river = "Wye",
    region = "Wye",
    govt = "UK",
    lat = 51.9,
    lon = -2.6,
    dam_name = "Test barrier",
    dam_order = 1,
    Hab_sqkm = 1
  )
  
  
  # ---------------------------------------------------------------------------
  # Run deterministic SAL simulation
  # ---------------------------------------------------------------------------
  
  result <- sim_pop(
    species = "SAL",
    river = "Wye",
    custom_habitat = test_habitat,
    nyears = 5,
    
    # Initial adult returns
    n_init_1sw = 1000,
    n_init_msw = 500,
    
    # Sex ratios
    female_prop_1sw = 0.2,
    female_prop_msw = 0.8,
    
    # Fecundity
    eggs_1sw = 3000,
    eggs_msw = 8000,
    
    # Repeat-spawner fecundity
    repeat_mult_1sw = 2,
    repeat_mult_msw = 1.5,
    
    # Ricker recruitment
    ricker_a = 0.017,
    ricker_b = 1.3e-8,
    
    # Freshwater smolt-age distribution
    smolt_age_probs = c(
      age1 = 0.1,
      age2 = 0.7,
      age3 = 0.2
    ),
    
    # Smolt-to-adult return probabilities
    return_1sw = 0.03,
    return_msw = 0.01,
    
    # Rod exploitation
    rod_exploitation_1sw = 0.2,
    rod_exploitation_msw = 0.1,
    
    # Retention
    retention_1sw = 0,
    retention_msw = 0,
    
    # Post-release mortality
    release_mortality_1sw = 0.1,
    release_mortality_msw = 0.1,
    
    # Natural freshwater mortality
    fw_mortality_1sw = 0.15,
    fw_mortality_msw = 0.10,
    
    # Female repeat-spawner return probabilities
    repeat_prob_1sw_next = 0.10,
    repeat_prob_1sw_skip = 0.05,
    repeat_prob_msw_next = 0.10,
    repeat_prob_msw_skip = 0.05,
    
    # Downstream smolt survival
    downstream_j = 0.9,
    
    # Return every simulation year
    output_years = "all"
  )
  
  
  # ---------------------------------------------------------------------------
  # Basic output structure
  # ---------------------------------------------------------------------------
  
  expect_s3_class(
    result,
    "data.frame"
  )
  
  expect_equal(
    nrow(result),
    5
  )
  
  expect_equal(
    result$year,
    1:5
  )
  
  
  # ---------------------------------------------------------------------------
  # Initial adult returns
  # ---------------------------------------------------------------------------
  
  expect_equal(
    result$returning_1sw[1],
    1000
  )
  
  expect_equal(
    result$returning_msw[1],
    500
  )
  
  
  # ---------------------------------------------------------------------------
  # First-year spawning abundance
  # ---------------------------------------------------------------------------
  
  # 1SW:
  # 1000 returners
  # rod mortality = 0.2 * 0.1 = 0.02
  # freshwater survival = 1 - 0.15 = 0.85
  # 1000 * 0.98 * 0.85 = 833
  
  expect_equal(
    result$spawners_1sw[1],
    833
  )
  
  # MSW:
  # 500 returners
  # rod mortality = 0.1 * 0.1 = 0.01
  # freshwater survival = 1 - 0.10 = 0.90
  # 500 * 0.99 * 0.90 = 445.5
  
  expect_equal(
    result$spawners_msw[1],
    445.5
  )
  
  
  # ---------------------------------------------------------------------------
  # First-year egg deposition
  # ---------------------------------------------------------------------------
  
  # 1SW eggs:
  # 833 * 0.2 * 3000 = 499800
  #
  # MSW eggs:
  # 445.5 * 0.8 * 8000 = 2851200
  #
  # Total = 3351000
  
  expect_equal(
    result$total_eggs[1],
    3351000
  )
  
  
  # ---------------------------------------------------------------------------
  # Ricker egg-to-smolt recruitment
  # ---------------------------------------------------------------------------
  
  expected_smolts_year1 <- ricker(
    a = 0.017,
    S = result$total_eggs[1],
    b = 1.3e-8
  )
  
  expect_equal(
    result$smolts[1],
    expected_smolts_year1
  )
  
  
  # ---------------------------------------------------------------------------
  # Freshwater cohort timing
  # ---------------------------------------------------------------------------
  
  # Year 2 receives the age-1 fraction of the year-1 cohort.
  
  expect_equal(
    result$smolts_out[2],
    result$smolts[1] * 0.1
  )
  
  # Year 3 receives:
  #   age-2 smolts from the year-1 cohort
  #   plus age-1 smolts from the year-2 cohort.
  
  expect_equal(
    result$smolts_out[3],
    result$smolts[1] * 0.7 +
      result$smolts[2] * 0.1
  )
  
  
  # ---------------------------------------------------------------------------
  # Downstream smolt passage
  # ---------------------------------------------------------------------------
  
  expect_equal(
    result$smolts_down,
    result$smolts_out * 0.9
  )
  
  
  # ---------------------------------------------------------------------------
  # 1SW marine cohort timing
  # ---------------------------------------------------------------------------
  
  # Smolts emigrating in year 2 return as 1SW adults in year 3.
  
  expect_equal(
    result$returning_1sw[3],
    result$smolts_down[2] * 0.03
  )
  
  # Smolts emigrating in year 3 return as 1SW adults in year 4.
  
  expect_equal(
    result$returning_1sw[4],
    result$smolts_down[3] * 0.03
  )
  
  
  # ---------------------------------------------------------------------------
  # MSW marine cohort timing
  # ---------------------------------------------------------------------------
  
  # Smolts emigrating in year 2 return as MSW adults in year 4.
  
  expect_equal(
    result$returning_msw[4],
    result$smolts_down[2] * 0.01
  )
  
  # Smolts emigrating in year 3 return as MSW adults in year 5.
  
  expect_equal(
    result$returning_msw[5],
    result$smolts_down[3] * 0.01
  )
  
  
  # ---------------------------------------------------------------------------
  # Consecutive-year female repeat spawners
  # ---------------------------------------------------------------------------
  
  # 1SW:
  # 833 spawners * 0.2 female * 0.10 return probability = 16.66
  
  expect_equal(
    result$repeat_1sw[2],
    result$spawners_1sw[1] *
      0.2 *
      0.10
  )
  
  # MSW:
  # 445.5 spawners * 0.8 female * 0.10 return probability = 35.64
  
  expect_equal(
    result$repeat_msw[2],
    result$spawners_msw[1] *
      0.8 *
      0.10
  )
  
  
  # ---------------------------------------------------------------------------
  # Skipped-year female repeat spawners
  # ---------------------------------------------------------------------------
  
  # The year-3 repeat queues include both skipped-year repeats from year 1
  # and any consecutive-year repeats generated from first-time spawners
  # returning in year 2.
  #
  # In this deterministic test there are no first-time adult returns in
  # year 2, so year-3 repeat abundance is entirely the skipped-year
  # contribution from year 1.
  
  expect_equal(
    result$repeat_1sw[3],
    result$spawners_1sw[1] *
      0.2 *
      0.05
  )
  
  expect_equal(
    result$repeat_msw[3],
    result$spawners_msw[1] *
      0.8 *
      0.05
  )
  
  
  # ---------------------------------------------------------------------------
  # Repeat-spawner contribution to egg production
  # ---------------------------------------------------------------------------
  
  # There are no first-time spawners in year 2 in this deterministic
  # setup. Egg production therefore comes entirely from the consecutive
  # repeat females.
  
  expected_repeat_eggs_year2 <-
    result$repeat_1sw[2] *
    3000 *
    2 +
    result$repeat_msw[2] *
    8000 *
    1.5
  
  expect_equal(
    result$total_eggs[2],
    expected_repeat_eggs_year2
  )
  
  
  # ---------------------------------------------------------------------------
  # Non-negative abundance
  # ---------------------------------------------------------------------------
  
  abundance_vars <- c(
    "returning_1sw",
    "returning_msw",
    "spawners_1sw",
    "spawners_msw",
    "repeat_1sw",
    "repeat_msw",
    "total_eggs",
    "smolts",
    "smolts_out",
    "smolts_down"
  )
  
  expect_true(
    all(
      as.matrix(
        result[, abundance_vars]
      ) >= 0
    )
  )
  
  
  # ---------------------------------------------------------------------------
  # Finite abundance
  # ---------------------------------------------------------------------------
  
  expect_true(
    all(
      is.finite(
        as.matrix(
          result[, abundance_vars]
        )
      )
    )
  )
  
})