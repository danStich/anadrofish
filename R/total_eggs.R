#' @title Calculate total Atlantic salmon egg deposition
#'
#' @description Calculates total egg deposition from 1SW and MSW
#' Atlantic salmon, including first-time and repeat spawners.
#'
#' @param spawners_1sw Number of first-time 1SW spawners (both sexes).
#' @param spawners_msw Number of first-time MSW spawners (both sexes).
#' @param female_prop_1sw Proportion female among 1SW spawners.
#' @param female_prop_msw Proportion female among MSW spawners.
#' @param eggs_1sw Eggs per first-time 1SW female.
#' @param eggs_msw Eggs per first-time MSW female.
#' @param repeat_1sw Number of female repeat 1SW spawners.
#' @param repeat_msw Number of female repeat MSW spawners.
#' @param repeat_mult_1sw Fecundity multiplier for repeat 1SW females.
#' @param repeat_mult_msw Fecundity multiplier for repeat MSW females.
#'
#' @return Total number of eggs deposited.
#'
#' @export

total_eggs <- function(
    spawners_1sw,
    spawners_msw,
    female_prop_1sw,
    female_prop_msw,
    eggs_1sw,
    eggs_msw,
    repeat_1sw = 0,
    repeat_msw = 0,
    repeat_mult_1sw = 1,
    repeat_mult_msw = 1
) {
  
  # First-time 1SW females
  eggs_first_1sw <-
    spawners_1sw * female_prop_1sw * eggs_1sw
  
  # First-time MSW females
  eggs_first_msw <-
    spawners_msw * female_prop_msw * eggs_msw
  
  # Repeat 1SW females
  eggs_repeat_1sw <-
    repeat_1sw * eggs_1sw * repeat_mult_1sw
  
  # Repeat MSW females
  eggs_repeat_msw <-
    repeat_msw * eggs_msw * repeat_mult_msw
  
  # Total egg deposition
  total <- eggs_first_1sw +
    eggs_first_msw +
    eggs_repeat_1sw +
    eggs_repeat_msw
  
  return(total)
}