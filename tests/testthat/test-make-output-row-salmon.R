test_that("make_output_row_salmon returns expected SAL output", {
  
  sim <- new.env()
  
  # Metadata
  sim$river <- "Wye"
  sim$region <- "Wye"
  sim$govt <- "UK"
  sim$t <- 3
  sim$n_warmup <- 0L
  
  # Returning adults
  sim$returning_1sw <- 1000
  sim$returning_msw <- 500
  
  # First-time spawners
  sim$spawners_1sw <- 833
  sim$spawners_msw <- 445.5
  
  # Female repeat spawners
  sim$repeat_1sw <- 16.66
  sim$repeat_msw <- 17.82
  
  # Recruitment
  sim$total_eggs <- 3500000
  sim$smolts <- 55000
  
  # Smolt migration
  sim$smolts_out <- 40000
  sim$smolts_down <- 36000
  
  result <- make_output_row_salmon(sim)
  
  # Check output type
  expect_s3_class(result, "data.frame")
  expect_equal(nrow(result), 1)
  
  # Check column names
  expect_named(
    result,
    c(
      "river",
      "region",
      "govt",
      "year",
      "phase",
      "forecast_year",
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
  )
  
  
  # Check values
  expect_equal(result$phase, "forecast")
  expect_equal(result$forecast_year, 3L)
  
  expect_equal(result$river, "Wye")
  expect_equal(result$year, 3)
  
  expect_equal(result$returning_1sw, 1000)
  expect_equal(result$returning_msw, 500)
  
  expect_equal(result$spawners_1sw, 833)
  expect_equal(result$spawners_msw, 445.5)
  
  expect_equal(result$repeat_1sw, 16.66)
  expect_equal(result$repeat_msw, 17.82)
  
  expect_equal(result$total_eggs, 3500000)
  
  expect_equal(result$smolts, 55000)
  expect_equal(result$smolts_out, 40000)
  expect_equal(result$smolts_down, 36000)
})

test_that("make_output_row_salmon handles zero population states", {
  
  sim <- new.env()
  
  sim$river <- "Wye"
  sim$region <- "Wye"
  sim$govt <- "UK"
  sim$t <- 1
  sim$n_warmup <- 0L
  
  sim$returning_1sw <- 0
  sim$returning_msw <- 0
  
  sim$spawners_1sw <- 0
  sim$spawners_msw <- 0
  
  sim$repeat_1sw <- 0
  sim$repeat_msw <- 0
  
  sim$total_eggs <- 0
  
  sim$smolts <- 0
  sim$smolts_out <- 0
  sim$smolts_down <- 0
  
  result <- make_output_row_salmon(sim)
  
  expect_equal(nrow(result), 1)
  
  #Check forecast labelling
  expect_equal(result$phase, "forecast")
  expect_equal(result$forecast_year, 1L)
  
  abundance_cols <- c(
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
    all(result[1, abundance_cols] == 0)
  )
})