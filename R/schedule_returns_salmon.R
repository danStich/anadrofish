#' @title Schedule Atlantic salmon adult returns
#'
#' @description Allocates 1SW and MSW adult returns to
#' the appropriate years following smolt migration.
#'
#' @param smolts Numeric vector of annual smolt emigrants.
#' @param return_1sw Smolt-to-adult return probability for 1SW fish.
#' @param return_msw Smolt-to-adult return probability for MSW fish.
#'
#' @return Data frame containing annual 1SW and MSW returns.
#'
#' @export

schedule_returns_salmon <- function(
    smolts,
    return_1sw,
    return_msw
) {
  
  nyears <- length(smolts)
  
  returns_1sw <- numeric(nyears)
  returns_msw <- numeric(nyears)
  
  for (t in seq_len(nyears)) {
    
    returns <- make_returns_salmon(
      smolts = smolts[t],
      return_1sw = return_1sw,
      return_msw = return_msw
    )
    
    # 1SW fish return one year after smolting
    if (t + 1 <= nyears) {
      returns_1sw[t + 1] <- returns_1sw[t + 1] +
        returns["returns_1sw"]
    }
    
    # MSW fish return two years after smolting
    if (t + 2 <= nyears) {
      returns_msw[t + 2] <- returns_msw[t + 2] +
        returns["returns_msw"]
    }
  }
  
  data.frame(
    year = seq_len(nyears),
    returns_1sw = returns_1sw,
    returns_msw = returns_msw
  )
}