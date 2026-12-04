#' @title Ricker stock-recruit curve
#'
#' @description Ricker stock-recruit relationship for predicting recruitment
#' from spawning stock abundance.
#'
#' @param a Density-independent productivity parameter. Equivalent to the
#' slope of the stock-recruit relationship near \code{S = 0}.
#'
#' @param S Spawning stock abundance. Numeric vector with one or more elements.
#'
#' @param b Density-dependent parameter.
#'
#' @return A numeric vector with one or more elements representing recruits.
#'
#' @details Recruitment is calculated as:
#'
#' \deqn{R = a S exp(-b S)}
#'
#' For Atlantic salmon in the River Wye PVA, \code{S} represents total egg
#' deposition and the returned recruitment represents total smolt production.
#'
#' @export
#'
ricker <- function(
    a,
    S,
    b) {
  
  r <- a * S * exp(-b * S)
  
  return(r)
}