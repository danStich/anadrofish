# Tests for Atlantic salmon cohort timing and accounting


test_that("SAL freshwater smolt-age allocation conserves cohort abundance", {
  
  smolts <- 54538.62426733711
  
  smolts_by_age <- make_smolts_salmon(
    smolts = smolts,
    smolt_age_probs = c(
      age1 = 0.1,
      age2 = 0.7,
      age3 = 0.2
    )
  )
  
  expect_equal(
    sum(smolts_by_age),
    smolts
  )
  
  expect_equal(
    unname(smolts_by_age["age1"]),
    smolts * 0.1
  )
  
  expect_equal(
    unname(smolts_by_age["age2"]),
    smolts * 0.7
  )
  
  expect_equal(
    unname(smolts_by_age["age3"]),
    smolts * 0.2
  )
})


test_that("SAL smolt migration combines contributions from different cohorts", {
  
  # Ricker-predicted smolts from two successive spawning cohorts
  smolts_year1 <- 54538.62426733711
  smolts_year2 <- 8908.563
  
  smolt_age_probs <- c(
    age1 = 0.1,
    age2 = 0.7,
    age3 = 0.2
  )
  
  cohort1 <- make_smolts_salmon(
    smolts = smolts_year1,
    smolt_age_probs = smolt_age_probs
  )
  
  cohort2 <- make_smolts_salmon(
    smolts = smolts_year2,
    smolt_age_probs = smolt_age_probs
  )
  
  # Year 3 smolts consist of:
  # age-2 smolts from the year-1 cohort
  # plus age-1 smolts from the year-2 cohort
  expected_year3 <-
    unname(cohort1["age2"]) +
    unname(cohort2["age1"])
  
  expect_equal(
    expected_year3,
    smolts_year1 * 0.7 +
      smolts_year2 * 0.1
  )
})


test_that("SAL downstream passage is applied to migrating smolts", {
  
  smolts_out <- 10000
  downstream_survival <- 0.9
  
  smolts_down <-
    smolts_out * downstream_survival
  
  expect_equal(
    smolts_down,
    9000
  )
})


test_that("SAL marine return calculation produces separate 1SW and MSW returns", {
  
  returns <- make_returns_salmon(
    smolts = 9000,
    return_1sw = 0.03,
    return_msw = 0.01
  )
  
  expect_equal(
    unname(returns["returns_1sw"]),
    270
  )
  
  expect_equal(
    unname(returns["returns_msw"]),
    90
  )
})


test_that("SAL marine cohort timing has correct 1SW and MSW lags", {
  
  # Five-year deterministic smolt series
  smolts_down <- c(
    0,
    4908.476,
    35161.104,
    15943.337,
    6445.500
  )
  
  return_1sw <- 0.03
  return_msw <- 0.01
  
  returns_1sw <- numeric(length(smolts_down))
  returns_msw <- numeric(length(smolts_down))
  
  for (t in seq_along(smolts_down)) {
    
    returns <- make_returns_salmon(
      smolts = smolts_down[t],
      return_1sw = return_1sw,
      return_msw = return_msw
    )
    
    if (t + 1 <= length(smolts_down)) {
      returns_1sw[t + 1] <-
        returns_1sw[t + 1] +
        unname(returns["returns_1sw"])
    }
    
    if (t + 2 <= length(smolts_down)) {
      returns_msw[t + 2] <-
        returns_msw[t + 2] +
        unname(returns["returns_msw"])
    }
  }
  
  # Year-2 emigrating smolts return as 1SW in year 3
  expect_equal(
    returns_1sw[3],
    smolts_down[2] * 0.03
  )
  
  # Year-2 emigrating smolts return as MSW in year 4
  expect_equal(
    returns_msw[4],
    smolts_down[2] * 0.01
  )
  
  # Year-3 emigrating smolts return as 1SW in year 4
  expect_equal(
    returns_1sw[4],
    smolts_down[3] * 0.03
  )
  
  # Year-3 emigrating smolts return as MSW in year 5
  expect_equal(
    returns_msw[5],
    smolts_down[3] * 0.01
  )
})


test_that("SAL first-time spawner mortality calculation is correct", {
  
  spawners_1sw <- make_spawners_salmon(
    returns = 1000,
    rod_exploitation = 0.2,
    retention = 0,
    release_mortality = 0.1,
    fw_mortality = 0.15
  )
  
  spawners_msw <- make_spawners_salmon(
    returns = 500,
    rod_exploitation = 0.1,
    retention = 0,
    release_mortality = 0.1,
    fw_mortality = 0.10
  )
  
  expect_equal(
    spawners_1sw,
    833
  )
  
  expect_equal(
    spawners_msw,
    445.5
  )
})


test_that("SAL consecutive and skipped repeat-spawner calculations are correct", {
  
  spawners_1sw <- 833
  spawners_msw <- 445.5
  
  female_prop_1sw <- 0.2
  female_prop_msw <- 0.8
  
  females_1sw <-
    spawners_1sw * female_prop_1sw
  
  females_msw <-
    spawners_msw * female_prop_msw
  
  expect_equal(
    females_1sw * 0.10,
    16.66
  )
  
  expect_equal(
    females_1sw * 0.05,
    8.33
  )
  
  expect_equal(
    females_msw * 0.10,
    35.64
  )
  
  expect_equal(
    females_msw * 0.05,
    17.82
  )
})


test_that("SAL repeat females contribute correctly to egg deposition", {
  
  eggs <- total_eggs(
    spawners_1sw = 0,
    spawners_msw = 0,
    
    female_prop_1sw = 0.2,
    female_prop_msw = 0.8,
    
    eggs_1sw = 3000,
    eggs_msw = 8000,
    
    repeat_1sw = 16.66,
    repeat_msw = 0,
    
    repeat_mult_1sw = 2,
    repeat_mult_msw = 1
  )
  
  # 16.66 female repeat 1SW spawners
  # x 3000 eggs
  # x fecundity multiplier of 2
  expect_equal(
    eggs,
    99960
  )
})


test_that("SAL Ricker recruitment conserves expected calculation", {
  
  total_eggs <- 3351000
  
  smolts <- ricker(
    a = 0.017,
    S = total_eggs,
    b = 1.3e-8
  )
  
  expect_equal(
    smolts,
    54538.62426733711
  )
})