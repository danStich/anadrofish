#' @title Calculate Atlantic salmon adult returns
#'
#' @description Calculates first-time 1SW and MSW adult returns
#' from emigrating smolts using sea-age-specific return probabilities.
#'
#' @param smolts Number of smolts entering the marine environment.
#' @param return_1sw Probability of returning as a 1SW adult.
#' @param return_msw Probability of returning as an MSW adult.
#'
#' @return A named vector containing 1SW and MSW returns.
#'
#' @export
make_returns_salmon <- function(
    smolts,
    return_1sw,
    return_msw
) {
  
  returns_1sw <- smolts * return_1sw
  
  returns_msw <- smolts * return_msw
  
  return(c(
    returns_1sw = returns_1sw,
    returns_msw = returns_msw
  ))
}