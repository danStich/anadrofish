#' @title Calculate Atlantic salmon spawning abundance
#'
#' @description Calculates spawning abundance after rod exploitation,
#' post-release mortality and natural freshwater mortality.
#'
#' @param returns Number of returning adult salmon.
#' @param rod_exploitation Proportion of adults caught by rod fisheries.
#' @param retention Proportion of caught fish retained.
#' @param release_mortality Proportion of released fish that die.
#' @param fw_mortality Proportion of fish dying naturally in freshwater
#' before spawning.
#'
#' @return Number of surviving spawners.
#'
#' @export

make_spawners_salmon <- function(
    returns,
    rod_exploitation,
    retention = 0,
    release_mortality,
    fw_mortality
) {
  
  # Mortality associated with rod fisheries
  rod_mortality <-
    rod_exploitation *
    (retention + (1 - retention) * release_mortality)
  
  # Survival through rod fisheries
  rod_survival <- 1 - rod_mortality
  
  # Natural freshwater survival
  fw_survival <- 1 - fw_mortality
  
  # Successful spawners
  spawners <- returns * rod_survival * fw_survival
  
  return(spawners)
}