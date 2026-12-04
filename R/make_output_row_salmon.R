#' @title Make annual Atlantic salmon simulation output
#'
#' @description Creates one annual output row for an Atlantic salmon
#' population simulation.
#'
#' @param sim Environment containing the current sim_pop simulation state.
#'
#' @return A one-row data.frame containing annual Atlantic salmon
#' population states and flows.
#'
#' @export
make_output_row_salmon <- function(sim) {
  
  data.frame(
    river = sim$river,
    region = sim$region,
    govt = sim$govt,
    year = sim$t,
    
    phase = ifelse(
      sim$t <= sim$n_warmup,
      "warmup",
      "forecast"
    ),
    
    forecast_year = ifelse(
      sim$t <= sim$n_warmup,
      NA_integer_,
      sim$t - sim$n_warmup
    ),
    
    returning_1sw = sim$returning_1sw,
    returning_msw = sim$returning_msw,
    
    spawners_1sw = sim$spawners_1sw,
    spawners_msw = sim$spawners_msw,
    
    repeat_1sw = sim$repeat_1sw,
    repeat_msw = sim$repeat_msw,
    
    total_eggs = sim$total_eggs,
    
    smolts = sim$smolts,
    smolts_out = sim$smolts_out,
    smolts_down = sim$smolts_down
  )
}