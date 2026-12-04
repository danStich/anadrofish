#' @title Simulate population dynamics through time.
#'
#' @param nyears Number of forecast years to simulate. For Atlantic salmon,
#' when \code{warmup_returns_1sw} and \code{warmup_returns_msw} are supplied,
#' the warm-up years are simulated in addition to \code{nyears}; therefore
#' \code{nyears} remains the forecast horizon rather than the total number
#' of annual simulation steps.
#'
#' @description Use functions from \code{\link{anadrofish}} to simulate
#' population change through time relative to upstream and downstream
#' passage probabilities and uncertainty in life-history information.
#'
#' @param species Species for which population dynamics will be simulated.
#' Choices include American shad (\code{"AMS"}), alewife (\code{"ALE"}), 
#' blueback herring (\code{"BBH"}), and Atlantic salmon (\code{"SAL"}).
#'
#' @param river River basin. Available rivers implemented in package
#' can be viewed by calling \code{\link{get_rivers}} with no arguments
#' (e.g., \code{get_rivers()}). Alternatively, the user can specify
#' \code{rivers = sample(get_rivers, 1)} to randomly sample river
#' within larger simulation studies. Information about each river can be
#' found in the \code{\link{habitat}} dataset. If specifying 
#' \code{custom_habitat}, then \code{river} must match the name of the river
#' used in \code{custom_habitat} (see also 
#' \code{\link{custom_habitat_template}}).
#'
#' @param max_age Maximum age of fish in population. If \code{NULL}
#' (default), then based on the maximum age of females for the
#' corresponding region in the \code{\link{max_ages}} dataset for American shad
#' or the region- and species-specific maximum age in the
#' \code{\link{mortality_rh}} dataset for alewife and blueback herring.
#' This argument is not used when \code{species = "SAL"}, because Atlantic
#' salmon are represented using explicit freshwater smolt-age and 1SW/MSW
#' cohort states rather than the existing age-structured population vector.
#'
#' @param nM Instantaneous natural mortality. If \code{NULL}
#' (default), then based on sex-specific or sex-aggregated values for the
#' corresponding region in the datasets for each species.
#' For American shad, the default values are drawn from \code{\link{mortality}}
#' with \code{\link{make_mortality}} within the \code{sim_pop()}
#' function. For alewife and blueback herring, default values are drawn from
#' \code{\link{mortality_rh}} within \code{\link{make_mortality}}.
#' This argument is not used when \code{species = "SAL"}. Atlantic salmon
#' freshwater natural mortality is represented explicitly as proportional
#' mortality using \code{fw_mortality_1sw} and \code{fw_mortality_msw};
#' marine survival is incorporated through the sea-age-specific adult
#' return probabilities.
#'
#' @param fM Instantaneous fishing mortality. The default value is zero.
#' This argument is not used when \code{species = "SAL"}. Atlantic salmon
#' rod-fishery effects are represented explicitly using
#' \code{rod_exploitation_1sw}, \code{rod_exploitation_msw},
#' \code{retention_1sw}, \code{retention_msw},
#' \code{release_mortality_1sw}, and \code{release_mortality_msw}.
#'
#' @param n_init Initial population seed (number of Age-1 individuals)
#' used to simulate the starting population. Default is to use a draw
#' from a wide uniform distribution, but it may be beneficial to narrow
#' once expectations for abundance at population stability are determined.
#' This argument is not used when \code{species = "SAL"}. Initial Atlantic
#' salmon abundance is supplied separately as returning 1SW and MSW adults
#' using \code{n_init_1sw} and \code{n_init_msw}.
#'
#' @param spawnRecruit Probability of recruitment to spawn at age. If
#' \code{NULL} (default), then probabilities are based on the mean of
#' male and female recruitment to first spawn at age from the
#' \code{\link{maturity}} dataset for American shad within
#' \code{\link{make_spawnrecruit}} or simulated within
#' \code{\link{make_spawnrecruit_rh}} for alewife and blueback herring.
#' This argument is not used when \code{species = "SAL"}. Atlantic salmon
#' first-time spawning states are represented explicitly as returning
#' 1SW and MSW adults.
#'
#' @param eggs Number of eggs per female. Can be a vector of length 1
#' if eggs per female is age invariant, or can be vector of length
#' \code{max_age} if age-specific. If \code{NULL} (default) then
#' estimated based on weight-batch fecundity regression relationships
#' for each life-history region in the \code{\link{olney_mcbride}}
#' dataset (Olney and McBride 2003) and mean number of batches spawned
#' (6.1 +/- 2.1, McBride et al. 2016) using \code{\link{make_eggs}} for
#' American shad or parameters from Sullivan et al. (2019) for river herring.
#' This argument is not used when \code{species = "SAL"}. Atlantic salmon
#' fecundity is supplied separately using \code{eggs_1sw} and
#' \code{eggs_msw}, with repeat-spawner fecundity adjusted using
#' \code{repeat_mult_1sw} and \code{repeat_mult_msw}.
#'
#' @param sr Sex ratio (expressed as percent female or P(female)).
#' This argument is not used when \code{species = "SAL"}. Atlantic salmon
#' female proportions are specified separately for 1SW and MSW fish using
#' \code{female_prop_1sw} and \code{female_prop_msw}.
#'
#' @param b Density-dependent parameter for the Beverton-Holt
#' stock-recruitment relationship. The default value (\code{0.21904}) is used
#' to approximate a larval carrying capacity at 100 adult fish per acre based
#' on fecundity American shad and river herring. A value of about 0.05
#' approximates a carrying capacity that corresponds to about 500 adult fish
#' per acre.
#' This argument is not used when \code{species = "SAL"}. Atlantic salmon
#' stock-recruitment uses a Ricker relationship parameterised by
#' \code{ricker_a} and \code{ricker_b}.
#'
#' @param n_init_1sw Initial number of Atlantic salmon returning as
#' first-time 1SW adults in the first simulation year. Used only when
#' \code{species = "SAL"}.
#'
#' @param n_init_msw Initial number of Atlantic salmon returning as
#' first-time MSW adults in the first simulation year. Used only when
#' \code{species = "SAL"}.
#'
#' @param warmup_returns_1sw Optional numeric vector of observed 1SW adult
#' returns used to initialise the Atlantic salmon cohort model before the
#' forecast period. Values represent consecutive warm-up years and must be
#' finite and non-negative. Must be supplied together with
#' \code{warmup_returns_msw}. Used only when \code{species = "SAL"}.
#'
#' @param warmup_returns_msw Optional numeric vector of observed MSW adult
#' returns used to initialise the Atlantic salmon cohort model before the
#' forecast period. Must have the same length as
#' \code{warmup_returns_1sw}; values must be finite and non-negative.
#' Must be supplied together with \code{warmup_returns_1sw}. Used only when
#' \code{species = "SAL"}.
#'
#' @param female_prop_1sw Proportion of first-time 1SW Atlantic salmon
#' spawners that are female. Must be between 0 and 1. Used only when
#' \code{species = "SAL"}.
#'
#' @param female_prop_msw Proportion of first-time MSW Atlantic salmon
#' spawners that are female. Must be between 0 and 1. Used only when
#' \code{species = "SAL"}.
#'
#' @param eggs_1sw Number of eggs produced per first-time 1SW female
#' Atlantic salmon. Used only when \code{species = "SAL"}.
#'
#' @param eggs_msw Number of eggs produced per first-time MSW female
#' Atlantic salmon. Used only when \code{species = "SAL"}.
#'
#' @param repeat_mult_1sw Fecundity multiplier applied to female repeat
#' spawners originating from the 1SW spawning group. A value of 1 implies
#' the same fecundity as a first-time 1SW female. Used only when
#' \code{species = "SAL"}.
#'
#' @param repeat_mult_msw Fecundity multiplier applied to female repeat
#' spawners originating from the MSW spawning group. A value of 1 implies
#' the same fecundity as a first-time MSW female. Used only when
#' \code{species = "SAL"}.
#'
#' @param ricker_a Density-independent productivity parameter for the
#' Atlantic salmon Ricker stock-recruitment relationship. Recruitment is
#' calculated as \eqn{R = a S \exp(-b S)}, where \eqn{S} is total egg
#' deposition and \eqn{R} is predicted total smolt production. Used only
#' when \code{species = "SAL"}.
#'
#' @param ricker_b Density-dependent parameter for the Atlantic salmon
#' Ricker stock-recruitment relationship. Its units must be consistent
#' with the units used for total egg deposition. Used only when
#' \code{species = "SAL"}.
#'
#' @param smolt_age_probs Named numeric vector giving the assumed
#' proportion of an Atlantic salmon cohort smolting at each freshwater age.
#' Names must follow the form \code{"age1"}, \code{"age2"}, etc.; values
#' must be between 0 and 1 and sum to 1. The River Wye implementation
#' currently approximates cohort-level smolt-age probabilities using
#' observed annual smolt-run age composition. Used only when
#' \code{species = "SAL"}.
#'
#' @param return_1sw Probability that an emigrating Atlantic salmon smolt
#' subsequently returns as a first-time 1SW adult. The return occurs one
#' sea winter after smolt emigration. Used only when
#' \code{species = "SAL"}.
#'
#' @param return_msw Probability that an emigrating Atlantic salmon smolt
#' subsequently returns as a first-time MSW adult. In the current
#' implementation, the return occurs two sea winters after smolt emigration.
#' Used only when \code{species = "SAL"}.
#'
#' @param rod_exploitation_1sw Proportion of returning first-time 1SW
#' Atlantic salmon caught by the rod fishery. Must be between 0 and 1.
#' Used only when \code{species = "SAL"}.
#'
#' @param rod_exploitation_msw Proportion of returning first-time MSW
#' Atlantic salmon caught by the rod fishery. Must be between 0 and 1.
#' Used only when \code{species = "SAL"}.
#'
#' @param retention_1sw Proportion of rod-caught 1SW Atlantic salmon that
#' are retained rather than released. The default is 0. Must be between
#' 0 and 1. Used only when \code{species = "SAL"}.
#'
#' @param retention_msw Proportion of rod-caught MSW Atlantic salmon that
#' are retained rather than released. The default is 0. Must be between
#' 0 and 1. Used only when \code{species = "SAL"}.
#'
#' @param release_mortality_1sw Proportion of released 1SW Atlantic salmon
#' that die following capture and release. Applied only to caught fish that
#' are not retained. Must be between 0 and 1. Used only when
#' \code{species = "SAL"}.
#'
#' @param release_mortality_msw Proportion of released MSW Atlantic salmon
#' that die following capture and release. Applied only to caught fish that
#' are not retained. Must be between 0 and 1. Used only when
#' \code{species = "SAL"}.
#'
#' @param fw_mortality_1sw Proportion of surviving 1SW Atlantic salmon
#' that die from natural causes in freshwater before spawning. This is a
#' proportional mortality, not an instantaneous mortality rate. Must be
#' between 0 and 1. Used only when \code{species = "SAL"}.
#'
#' @param fw_mortality_msw Proportion of surviving MSW Atlantic salmon
#' that die from natural causes in freshwater before spawning. This is a
#' proportional mortality, not an instantaneous mortality rate. Must be
#' between 0 and 1. Used only when \code{species = "SAL"}.
#'
#' @param repeat_prob_1sw_next Probability that a female originating as a
#' first-time 1SW spawner returns as a repeat spawner in the following
#' year. Used only when \code{species = "SAL"}.
#'
#' @param repeat_prob_1sw_skip Probability that a female originating as a
#' first-time 1SW spawner returns as a repeat spawner after skipping one
#' spawning year. Used only when \code{species = "SAL"}.
#'
#' @param repeat_prob_msw_next Probability that a female originating as a
#' first-time MSW spawner returns as a repeat spawner in the following
#' year. Used only when \code{species = "SAL"}.
#'
#' @param repeat_prob_msw_skip Probability that a female originating as a
#' first-time MSW spawner returns as a repeat spawner after skipping one
#' spawning year. Used only when \code{species = "SAL"}.
#'
#' @param s_juvenile Survival from hatch to outmigrant. For American shad,
#' if NULL (default) then simulated from a (log) normal distribution using
#' mean and sd of \code{Sc} through \code{70 d} for 1979-1982 from
#' Crecco et al. (1983) in \code{\link{crecco_1983}} within the
#' \code{\link{sim_juvenile_s}} function. The default of NULL results in
#' juvenile survival being simulated truncated normal distribution based on
#' means and standard deviations from Overton et al. (2012) for blueback herring
#' or Hook et al. (2007) for alewife.
#' This argument is not used when \code{species = "SAL"}. For Atlantic salmon,
#' the Ricker stock-recruitment relationship predicts total smolt production
#' directly from total egg deposition, so an additional hatch-to-outmigrant
#' survival multiplier is not applied.
#' 
#' @param upstream Numeric of length 1 representing proportional
#' upstream passage through dams.
#'
#' @param downstream Numeric of length 1 indicating proportional
#' downstream survival through dams for adult fish.
#'
#' @param downstream_j Numeric of length 1 indicating proportional
#' downstream survival through dams for juveniles.
#'
#' @param output_years Temporal level of detail provided in output.
#' The default value of '\code{last}' returns the final year of simulation.
#' Any value other than the default '\code{last}' will return
#' data for all years of simulation. This is useful for testing.
#'
#' @param age_structured_output Should population and spawner abundance
#' in the output dataframe be age-structured? If \code{FALSE} (default),
#' then \code{pop} (non-spawning population) and \code{spawners} (spawning
#' population) are summed across all age classes for each year of simulation.
#' If \code{TRUE} then \code{pop} and \code{spawners} are returned for
#' each age class. For the sake of managing outputs, abundances for
#' \code{pop} and \code{spawners} are reported for all age classes 1-13
#' regardless of \code{max_age}, but all abundances for ages greater
#' than \code{max_age} are zero.
#'
#' @param sex_specific Whether to use sex-specific life-history data. Default
#' is \code{TRUE}. Sex-aggregate functionality has not been widely implemented
#' within the package and should be considered experimental (for future 
#' development).
#'
#' @param custom_habitat A dataframe containing columns corresponding to the
#' those in the output from \code{\link{custom_habitat_template}}. The default,
#' \code{NULL} uses the default habitat data set for a given combination of
#' \code{species} and \code{river}.
#' 
#' @details
#' For Atlantic salmon, prespawner-to-prespawner repeat-return
#' probabilities are applied to female spawners under the assumption that
#' first-time and repeat fish experience equivalent rod-fishery and natural
#' freshwater mortality. Consecutive- and skipped-year repeat-return
#' probabilities are treated as mutually exclusive outcomes.
#'
#' Observed annual smolt-run age composition is currently used as an
#' approximation of cohort-level smolt-age probabilities for Atlantic salmon.
#'
#' @return A dataframe containing simulation inputs (arguments
#' to \code{sim_pop}) and outputs (number of spawners) by year, minimally
#' including the following variables:
#'
#' \itemize{
#'     \item \code{river} Name of river.
#'     \item \code{region} Regional grouping, see \code{\link{get_region}}.
#'     \item \code{govt} Governmental unit at downstream terminus of habitat unit.
#'     \item \code{lat} Latitude at downstream terminus of habitat unit.
#'     \item \code{habitat} Amount of accessible habitat given upstream passage and river.
#'     \item \code{year} year of simulation. If \code{output_years = "last"} then \code{nyears}.
#'     \item \code{upstream} upstream passage through dams. Currently a single value.
#'     \item \code{downstream} adult downstream survival through dams. Currently a single value.
#'     \item \code{downstream_j} adult downstream survival through dams. Currently a single value.
#'     \item \code{max_age_m} maximum age of males in population.
#'     \item \code{max_age_m} maximum age of females in population.
#'     \item \code{nM_m} instantaneous natural mortality of males.
#'     \item \code{nM_f} instantaneous natural mortality of females.
#'     \item \code{fM} instantaneous fishing mortality rate in population.
#'     \item \code{n_init} number of adult fish used to seed population.
#'     \item \code{sr} sex ratio of adults.
#'     \item \code{s_juvenile} survival of juveniles from hatch to outmigrant.
#'     \item \code{s_spawn_m} survival of males during upstream spawning migration.
#'     \item \code{s_spawn_f} survival of females during upstream spawning migration.
#'     \item \code{s_postspawn_m} survival of males after spawning.
#'     \item \code{s_postspawn_f} survival of females after spawning.
#'     \item \code{iteroparity} probability of repeat spawning.
#'     \item \code{spawners} number of spawning adults entering river each year.
#'     \item \code{pop} total population abundance prior to spawning each year.
#'     \item \code{juveniles_out} number of juveniles exiting river each year.
#' }
#'
#' Additional columns and years are included depending on the values passed to
#' \code{ouput_years}, \code{age_structured_output}.
#'
#' @example inst/examples/simpop_ex.R
#'
#' @references Crecco, V., T. Savoy, and L. Gunn. 1983. Daily mortality rates
#' of larval and juvenile American shad (*Alosa sapidissima*) in the Connecticut
#' River with changes in year-class strength. Canadian Journal of
#' Fisheries and Aquatic Sciences 40:1719-1728.
#' 
#' Hook, T. O., E. S. Rutherford, D. M. Mason, and G. S. Carter. 2007. Hatch
#' Dates, Growth, Survival, and Overwinter Mortality of Age-0 Alewives in
#' Lake Michigan: Implications for Habitat-Specific Recruitment Success.
#' Transactions of the American Fisheries Society 136:1298-1312. 
#'
#' McBride, R. S., R. Ferreri, E. K. Towle, J. M. Boucher, and
#' G. Basilone, G. 2016. Yolked oocyte dynamics support agreement
#' between determinate- and indeterminate-method estimates of annual
#' fecundity for a northeastern United States population of
#' American shad. PLoS ONE 11(10):10.1371/journal.pone.0164203
#'
#' Olney, J. E. and R. S. McBride. 2003. Intraspecific
#' variation in batch fecundity of American shad (*Alosa sapidissima*):
#' revisiting the paradigm of reciprocal latitudinal trends
#' in reproductive traits. American Fisheries Society
#' Symposium 35:185-192.
#'
#' Overton A. S., N. A. Jones, and R. Rulifson. 2012. Spatial and temporal
#' variability in instantaneous growth, mortality, and recruitment of larval
#' river herring in the Tar-Pamlico River, North Carolina. Marine and Coastal
#' Fisheries: Dynamics, Management, and Ecosystem Science 4:218-227.
#'
#' Sullivan, K.M, M.M. Bailey, and D.L. Berlinksky. 2019.
#' Digital Image Analysis as a Technique for Alewife Fecundity Estimation in a
#' New Hampshire River. North American Journal of Fisheries Management 39:353-361.
#'
#' @export
#'
sim_pop <- function(
    species = c("ALE", "AMS", "BBH", "SAL"),
    nyears = 50,
    river,
    max_age = NULL,
    nM = NULL,
    fM = 0,
    n_init = runif(1, 10e5, 80e7),
    # Initial Atlantic salmon adult returns
    n_init_1sw = NULL,
    n_init_msw = NULL,
    # Optional observed adult returns used to initialise SAL cohort queues
    warmup_returns_1sw = NULL,
    warmup_returns_msw = NULL,
    spawnRecruit = NULL,
    eggs = NULL,
    sr = 0.50,
    b = 0.21904,
    
    # Salmon fecundity parameters
    female_prop_1sw = NULL,
    female_prop_msw = NULL,
    eggs_1sw = NULL,
    eggs_msw = NULL,
    repeat_mult_1sw = 1,
    repeat_mult_msw = 1,
    
    # Salmon Ricker parameters
    ricker_a = NULL,
    ricker_b = NULL,
    
    # Salmon freshwater smolt-age proportions
    smolt_age_probs = NULL,
    
    # Salmon smolt-to-adult return probabilities
    return_1sw = NULL,
    return_msw = NULL,
    
    # Salmon rod exploitation
    rod_exploitation_1sw = NULL,
    rod_exploitation_msw = NULL,
    
    # Proportion of caught fish retained
    retention_1sw = 0,
    retention_msw = 0,
    
    # Post-release mortality
    release_mortality_1sw = NULL,
    release_mortality_msw = NULL,
    
    # Natural freshwater mortality (proportion)
    fw_mortality_1sw = NULL,
    fw_mortality_msw = NULL,
    
    # Salmon female repeat-spawner return probabilities
    repeat_prob_1sw_next = NULL,
    repeat_prob_1sw_skip = NULL,
    repeat_prob_msw_next = NULL,
    repeat_prob_msw_skip = NULL,
    
    s_juvenile = NULL,
    upstream = 1,
    downstream = 1,
    downstream_j = 1,
    output_years = c("last", "all"),
    age_structured_output = FALSE,
    sex_specific = TRUE,
    custom_habitat = NULL) {
  # Error handling
  # Species error handling
  if (missing(species)) {
    stop("

    Argument 'species' must be one of 'ALE', 'AMS', 'BBH', or 'SAL'.")
  }

  if (!species %in% c("ALE", "AMS", "BBH", "SAL")) {
    stop("

    Argument 'species' must be one of 'ALE', 'AMS', 'BBH', or 'SAL'.")
  }

  # River error handling
  if (missing(river)) {
    stop("

    Argument 'river' must be specified.

    To see a list of available rivers, run get_rivers() or specify river name
    in custom_habitat if used.")
  }

  if (species!="SAL" && !river %in% get_rivers(species) && is.null(custom_habitat)) {
    stop("

    Argument 'river' must be one of those included in get_rivers() or in
    custom_habitat if used.

    To see a list of available rivers, run get_rivers()")
  }
  
  if (species == "SAL" && is.null(custom_habitat)){
    stop("
    For species = 'SAL', custom_habitat must currently be supplied.")
  }

  # Make a hidden environment so it is easier
  # to pass output to make_output_row()
  .sim_pop <- new.env()

  # Unlist function args to internal environment
  list2env(mget(names(formals(sim_pop))), envir = .sim_pop)

  # Argument matching for output_years
  .sim_pop$output_years <- match.arg(output_years)
  
  # Validate Atlantic salmon inputs before simulation
  if (species == "SAL") {
    
    validate_salmon_inputs(
      n_init_1sw = .sim_pop$n_init_1sw,
      n_init_msw = .sim_pop$n_init_msw,
      
      female_prop_1sw = .sim_pop$female_prop_1sw,
      female_prop_msw = .sim_pop$female_prop_msw,
      
      eggs_1sw = .sim_pop$eggs_1sw,
      eggs_msw = .sim_pop$eggs_msw,
      
      repeat_mult_1sw = .sim_pop$repeat_mult_1sw,
      repeat_mult_msw = .sim_pop$repeat_mult_msw,
      
      ricker_a = .sim_pop$ricker_a,
      ricker_b = .sim_pop$ricker_b,
      
      smolt_age_probs = .sim_pop$smolt_age_probs,
      
      return_1sw = .sim_pop$return_1sw,
      return_msw = .sim_pop$return_msw,
      
      rod_exploitation_1sw = .sim_pop$rod_exploitation_1sw,
      rod_exploitation_msw = .sim_pop$rod_exploitation_msw,
      
      retention_1sw = .sim_pop$retention_1sw,
      retention_msw = .sim_pop$retention_msw,
      
      release_mortality_1sw = .sim_pop$release_mortality_1sw,
      release_mortality_msw = .sim_pop$release_mortality_msw,
      
      fw_mortality_1sw = .sim_pop$fw_mortality_1sw,
      fw_mortality_msw = .sim_pop$fw_mortality_msw,
      
      repeat_prob_1sw_next = .sim_pop$repeat_prob_1sw_next,
      repeat_prob_1sw_skip = .sim_pop$repeat_prob_1sw_skip,
      
      repeat_prob_msw_next = .sim_pop$repeat_prob_msw_next,
      repeat_prob_msw_skip = .sim_pop$repeat_prob_msw_skip,
      
      warmup_returns_1sw = .sim_pop$warmup_returns_1sw,
      warmup_returns_msw = .sim_pop$warmup_returns_msw
    )
  }

  # Set Atlantic salmon warm-up period and total simulation length
  if (species == "SAL") {
    
    if (is.null(.sim_pop$warmup_returns_1sw)) {
      
      .sim_pop$n_warmup <- 0L
      
    } else {
      
      .sim_pop$n_warmup <-
        length(.sim_pop$warmup_returns_1sw)
    }
    
    # nyears remains the requested forecast horizon.
    # Warm-up years are additional simulation years.
    .sim_pop$n_sim_years <-
      .sim_pop$n_warmup + .sim_pop$nyears
    
  } else {
    
    # Preserve existing anadrofish behaviour
    .sim_pop$n_sim_years <- .sim_pop$nyears
  }
  
  # Get region for river system
  if (species == "SAL") {
    
    sal_region <- unique(.sim_pop$custom_habitat$region)
    
    if (length(sal_region) != 1) {
      stop("
    Atlantic salmon custom_habitat must contain exactly one region.")
    }
    
    .sim_pop$region <- sal_region
    
  } else {
    
    .sim_pop$region <- get_region(
      river = .sim_pop$river,
      species = .sim_pop$species,
      custom_habitat = .sim_pop$custom_habitat
    )
    
  }
  # Get governmental unit
  if (species == "SAL") {
    
    sal_govt <- unique(.sim_pop$custom_habitat$govt)
    
    if (length(sal_govt) != 1) {
      stop("
    Atlantic salmon custom_habitat must contain exactly one governmental unit.")
    }
    
    .sim_pop$govt <- sal_govt
    
  } else {
    
    .sim_pop$govt <- get_govt(
      .sim_pop$river,
      .sim_pop$species,
      custom_habitat = .sim_pop$custom_habitat
    )
    
  }
  

  # Get life-history parameters for existing anadrofish species.
  # SAL uses explicit sea-age, fecundity, Ricker recruitment,
  # freshwater cohort and mortality parameters.
  if (species != "SAL") {
  if (sex_specific == FALSE) {
    # Instantaneous natural mortality - avg for M and F within region
    if (is.null(.sim_pop$nM)) {
      .sim_pop$nM <- make_mortality(
        river = .sim_pop$river,
        sex = NULL,
        species = .sim_pop$species,
        custom_habitat = .sim_pop$custom_habitat
      )
    }

    # Maximum age if not specified
    ### ASMFC (2024) assumed age 10, but we have mort estimates through age
    ### 12 for some systems
    if (is.null(.sim_pop$max_age)) {
      .sim_pop$max_age <- make_maxage(
        river = .sim_pop$river,
        species = .sim_pop$species,
        custom_habitat = .sim_pop$custom_habitat
      )
    }

    # Maturity schedule if not specified
    if (is.null(.sim_pop$spawnRecruit)) {
      .sim_pop$spawnRecruit <- make_spawnrecruit(
        river = .sim_pop$river,
        species = .sim_pop$species,
        custom_habitat = .sim_pop$custom_habitat
      )
    }
  }

  # If sex_specific == TRUE
  if (sex_specific == TRUE) {
    # Instantaneous natural mortality - avg for M and F within region
    if (is.null(.sim_pop$nM_m)) {
      .sim_pop$nM_m <- make_mortality(
        river = .sim_pop$river,
        sex = "male",
        species = .sim_pop$species,
        custom_habitat = .sim_pop$custom_habitat
      )
      .sim_pop$nM_f <- make_mortality(
        river = .sim_pop$river,
        sex = "female",
        species = .sim_pop$species,
        custom_habitat = .sim_pop$custom_habitat
      )
    }

    # Maximum age if not specified
    if (is.null(.sim_pop$max_age)) {
      .sim_pop$max_age_m <- make_maxage(
        river = .sim_pop$river,
        sex = "male",
        species = .sim_pop$species,
        custom_habitat = .sim_pop$custom_habitat
      )
      .sim_pop$max_age_f <- make_maxage(
        river = .sim_pop$river,
        sex = "female",
        species = .sim_pop$species,
        custom_habitat = .sim_pop$custom_habitat
      )
    }

    # Maturity schedule if not specified
    if (is.null(.sim_pop$spawnRecruit)) {
      .sim_pop$spawnRecruit_m <- make_spawnrecruit(
        .sim_pop$river,
        sex = "male",
        species = .sim_pop$species,
        custom_habitat = .sim_pop$custom_habitat
      )
      .sim_pop$spawnRecruit_f <- make_spawnrecruit(
        .sim_pop$river,
        sex = "female",
        species = .sim_pop$species,
        custom_habitat = .sim_pop$custom_habitat
      )
    }
  }

  # Get estimated number of eggs per female if not specified
  if (is.null(.sim_pop$eggs)) {
    .sim_pop$eggs <- make_eggs(.sim_pop$river,
      species = .sim_pop$species,
      custom_habitat = .sim_pop$custom_habitat
    )
  }

  # Get hatch-to-outmigrant survival if not specified
  if (is.null(.sim_pop$s_juvenile)) {
    .sim_pop$s_juvenile <-
      sim_juvenile_s(species = .sim_pop$species)
  }
  }

  # Pre-allocate output row collector
  rows <- vector("list", .sim_pop$n_sim_years)
  
  # Initialise Atlantic salmon marine return queues
  if (species == "SAL") {
    
    if (is.null(n_init_1sw) || is.null(n_init_msw)) {
      stop(
        "SAL requires initial 1SW and MSW returning adult abundances."
      )
    }
    
  }
  
  if (species == "SAL") {
    
    .sim_pop$returns_1sw <- numeric(.sim_pop$n_sim_years)
    .sim_pop$returns_msw <- numeric(.sim_pop$n_sim_years)
    
    # Set initial returning adult populations
    .sim_pop$returns_1sw[1] <- .sim_pop$n_init_1sw
    .sim_pop$returns_msw[1] <- .sim_pop$n_init_msw
    
    # Freshwater smolt migration queue
    .sim_pop$smolt_queue <- numeric(.sim_pop$n_sim_years)
    
    # Female repeat-spawner queues
    .sim_pop$repeat_1sw_queue <- numeric(.sim_pop$n_sim_years)
    .sim_pop$repeat_msw_queue <- numeric(.sim_pop$n_sim_years)
    
  }

  # Make habitat from built-in data sets
  .sim_pop$acres <- make_habitat(
    river = .sim_pop$river,
    species = .sim_pop$species,
    upstream = .sim_pop$upstream,
    custom_habitat = .sim_pop$custom_habitat
  )

  # Make downstream survival through dams
  # Adult out-migrants
  .sim_pop$s_downstream <- make_downstream(
    river = .sim_pop$river,
    species = .sim_pop$species,
    downstream = .sim_pop$downstream,
    upstream = .sim_pop$upstream,
    custom_habitat = .sim_pop$custom_habitat
  )

  # Juvenile out-migrants
  .sim_pop$s_downstream_j <- make_downstream(
    river = .sim_pop$river,
    species = .sim_pop$species,
    downstream = .sim_pop$downstream_j,
    upstream = .sim_pop$upstream,
    custom_habitat = .sim_pop$custom_habitat
  )

  # Make the population for existing anadrofish species
  # Atlantic salmon population state is represented separately using
  # 1SW/MSW adult-return, smolt and repeat-spawner cohort queues.
  if (species != "SAL") {
    
    environment(make_pop) <- .sim_pop
    
    if (sex_specific == FALSE) {
      
      .sim_pop$pop <- make_pop(
        species = .sim_pop$species,
        max_age = .sim_pop$max_age,
        nM = .sim_pop$nM,
        fM = .sim_pop$fM,
        n_init = .sim_pop$n_init
      )
    }
    
    if (sex_specific == TRUE) {
      
      .sim_pop$pop_m <- make_pop(
        species = .sim_pop$species,
        max_age = .sim_pop$max_age_m,
        nM = .sim_pop$nM_m,
        fM = .sim_pop$fM,
        n_init = .sim_pop$n_init * (1 - .sim_pop$sr)
      )
      
      .sim_pop$pop_f <- make_pop(
        species = .sim_pop$species,
        max_age = .sim_pop$max_age_f,
        nM = .sim_pop$nM_f,
        fM = .sim_pop$fM,
        n_init = .sim_pop$n_init * .sim_pop$sr
      )
    }
  }


  # Simulate for nyears until population stabilizes.
  for (t in 1:.sim_pop$n_sim_years) {
    # Assign iterator to the hidden work spaces
    .sim_pop$t <- t
    
    # Retrieve female repeat spawners scheduled for this year
    if (species == "SAL") {
      
      .sim_pop$repeat_1sw <-
        .sim_pop$repeat_1sw_queue[t]
      
      .sim_pop$repeat_msw <-
        .sim_pop$repeat_msw_queue[t]
    }

    # Process Atlantic salmon smolts migrating this year
    if (species == "SAL") {
      
      # Retrieve smolts from freshwater cohorts scheduled
      # to migrate in the current year
      .sim_pop$smolts_out <-
        .sim_pop$smolt_queue[t]
      
      # Apply downstream passage survival
      .sim_pop$smolts_down <-
        .sim_pop$smolts_out * .sim_pop$s_downstream_j
      
      # Calculate future 1SW and MSW returns generated
      # by this year's smolt migration
      .sim_pop$new_returns <- make_returns_salmon(
        smolts = .sim_pop$smolts_down,
        return_1sw = .sim_pop$return_1sw,
        return_msw = .sim_pop$return_msw
      )
      
      # Schedule 1SW adults to return after one sea winter
      if (t + 1 <= .sim_pop$n_sim_years) {
        
        .sim_pop$returns_1sw[t + 1] <-
          .sim_pop$returns_1sw[t + 1] +
          unname(.sim_pop$new_returns["returns_1sw"])
      }
      
      # Schedule MSW adults to return after two sea winters
      if (t + 2 <= .sim_pop$n_sim_years) {
        
        .sim_pop$returns_msw[t + 2] <-
          .sim_pop$returns_msw[t + 2] +
          unname(.sim_pop$new_returns["returns_msw"])
      }
    }
    
    # Retrieve Atlantic salmon returning adults
    if (species == "SAL") {
      
      # During warm-up, use observed adult returns.
      # During the forecast, use returns generated by the cohort model.
      if (t <= .sim_pop$n_warmup) {
        
        .sim_pop$returning_1sw <-
          .sim_pop$warmup_returns_1sw[t]
        
        .sim_pop$returning_msw <-
          .sim_pop$warmup_returns_msw[t]
        
      } else {
        
        .sim_pop$returning_1sw <-
          .sim_pop$returns_1sw[t]
        
        .sim_pop$returning_msw <-
          .sim_pop$returns_msw[t]
      }
      
      # Calculate 1SW spawners after rod and freshwater mortality
      .sim_pop$spawners_1sw <- make_spawners_salmon(
        returns = .sim_pop$returning_1sw,
        rod_exploitation = .sim_pop$rod_exploitation_1sw,
        retention = .sim_pop$retention_1sw,
        release_mortality = .sim_pop$release_mortality_1sw,
        fw_mortality = .sim_pop$fw_mortality_1sw
      )
      
      # Calculate MSW spawners after rod and freshwater mortality
      .sim_pop$spawners_msw <- make_spawners_salmon(
        returns = .sim_pop$returning_msw,
        rod_exploitation = .sim_pop$rod_exploitation_msw,
        retention = .sim_pop$retention_msw,
        release_mortality = .sim_pop$release_mortality_msw,
        fw_mortality = .sim_pop$fw_mortality_msw
      )
      
      # Calculate female first-time spawners
      .sim_pop$female_spawners_1sw <-
        .sim_pop$spawners_1sw *
        .sim_pop$female_prop_1sw
      
      .sim_pop$female_spawners_msw <-
        .sim_pop$spawners_msw *
        .sim_pop$female_prop_msw
      
      
      # Prespawner-to-prespawner repeat probabilities are applied at the
      # spawner stage, assuming equivalent in-river fishery and natural
      # mortality for first-time and repeat spawners.
      
      
      # Schedule consecutive-year female repeat spawners
      if (t + 1 <= .sim_pop$n_sim_years) {
        
        .sim_pop$repeat_1sw_queue[t + 1] <-
          .sim_pop$repeat_1sw_queue[t + 1] +
          .sim_pop$female_spawners_1sw *
          .sim_pop$repeat_prob_1sw_next
        
        .sim_pop$repeat_msw_queue[t + 1] <-
          .sim_pop$repeat_msw_queue[t + 1] +
          .sim_pop$female_spawners_msw *
          .sim_pop$repeat_prob_msw_next
      }
      
      # Schedule skipped-year female repeat spawners
      if (t + 2 <= .sim_pop$n_sim_years) {
        
        .sim_pop$repeat_1sw_queue[t + 2] <-
          .sim_pop$repeat_1sw_queue[t + 2] +
          .sim_pop$female_spawners_1sw *
          .sim_pop$repeat_prob_1sw_skip
        
        .sim_pop$repeat_msw_queue[t + 2] <-
          .sim_pop$repeat_msw_queue[t + 2] +
          .sim_pop$female_spawners_msw *
          .sim_pop$repeat_prob_msw_skip
      }
      
    } else {
      
      # Existing AMS/ALE/BBH spawning code goes here

    if (sex_specific == FALSE) {
      # Make spawning population
      .sim_pop$spawners <- make_spawners(
        .sim_pop$pop,
        probs = .sim_pop$spawnRecruit
      )

      # Subtract the spawners from the ocean population
      .sim_pop$pop <- .sim_pop$pop - .sim_pop$spawners
    }

    if (sex_specific == TRUE) {
      # Make spawning population
      # Males
      .sim_pop$spawners_m <- make_spawners(
        .sim_pop$pop_m,
        probs = .sim_pop$spawnRecruit_m
      )
      # Females
      .sim_pop$spawners_f <- make_spawners(
        .sim_pop$pop_f,
        probs = .sim_pop$spawnRecruit_f
      )
      # Total
      .sim_pop$spawners <- add_unequal_vectors(
        .sim_pop$spawners_m,
        .sim_pop$spawners_f
      )

      # Subtract the spawners from the ocean population
      .sim_pop$pop_m <- .sim_pop$pop_m - .sim_pop$spawners_m
      .sim_pop$pop_f <- .sim_pop$pop_f - .sim_pop$spawners_f
      .sim_pop$pop <- add_unequal_vectors(.sim_pop$pop_m, .sim_pop$pop_f)
    }
    }

    # Make realized reproductive output of spawners
    if (species == "SAL") {
      
      # Calculate total egg deposition from first-time spawners
      # and female repeat spawners
      
      .sim_pop$total_eggs <- total_eggs(
        spawners_1sw = .sim_pop$spawners_1sw,
        spawners_msw = .sim_pop$spawners_msw,
        
        female_prop_1sw = .sim_pop$female_prop_1sw,
        female_prop_msw = .sim_pop$female_prop_msw,
        
        eggs_1sw = .sim_pop$eggs_1sw,
        eggs_msw = .sim_pop$eggs_msw,
        
        repeat_1sw = .sim_pop$repeat_1sw,
        repeat_msw = .sim_pop$repeat_msw,
        
        repeat_mult_1sw = .sim_pop$repeat_mult_1sw,
        repeat_mult_msw = .sim_pop$repeat_mult_msw
      )
   
      # Convert total eggs to smolts using Ricker
      .sim_pop$smolts <- ricker(
        a = .sim_pop$ricker_a,
        S = .sim_pop$total_eggs,
        b = .sim_pop$ricker_b
      )
      
      # Allocate this spawning cohort among freshwater smolt ages
      .sim_pop$smolts_by_age <- make_smolts_salmon(
        smolts = .sim_pop$smolts,
        smolt_age_probs = .sim_pop$smolt_age_probs
      )
      
      # Schedule each smolt-age class into its future migration year
      for (age_name in names(.sim_pop$smolts_by_age)) {
        
        smolt_age <- as.integer(
          sub("age", "", age_name)
        )
        
        migration_year <- t + smolt_age
        
        if (migration_year <= .sim_pop$n_sim_years) {
          
          .sim_pop$smolt_queue[migration_year] <-
            .sim_pop$smolt_queue[migration_year] +
            .sim_pop$smolts_by_age[age_name]
          
        }
      }
      
    } else {
      
    .sim_pop$fec <- make_recruits(
      eggs = .sim_pop$eggs,
      sr = .sim_pop$sr
    )

    # Calculate density-dependent recruitment from Beverton-Holt curve
    .sim_pop$recruits_f_age <- beverton_holt(
      a = .sim_pop$fec,
      S = .sim_pop$spawners,
      b = .sim_pop$b,
      acres = .sim_pop$acres,
      age_structured = TRUE
    )

    # Apply density-independent mortality for 0-70 d
    # Sum recruits to get age0 fish
    .sim_pop$age0 <- sum(.sim_pop$recruits_f_age * .sim_pop$s_juvenile)
    }


    # Get latitude for river by species
    .sim_pop$latitude <- make_lat(
      river = .sim_pop$river,
      species = .sim_pop$species,
      custom_habitat = .sim_pop$custom_habitat
    )

    # Get rate of iteroparity from river based on latitude for American shad
    # or assume a value of 1 (for now) for river herring
    .sim_pop$iteroparity <- 1
    if (species == "AMS") {
      .sim_pop$iteroparity <- make_iteroparity(.sim_pop$latitude)
    }

    # Apply post-spawn survival for excisting anadrofish species
    # SAL repeat spawning is handled explicitly using female
    # repeat-spawner return queues.
    if (species != "SAL") {
      
      # existing post-spawn code
      
      if (sex_specific == FALSE) {
        
        .sim_pop$s_postspawn <- make_postspawn(
          river = .sim_pop$river,
          species = .sim_pop$species,
          iteroparity = .sim_pop$iteroparity,
          nM = .sim_pop$nM,
          custom_habitat = .sim_pop$custom_habitat
        )
        
        .sim_pop$spawners2 <- .sim_pop$spawners * .sim_pop$s_postspawn
      }
      
      if (sex_specific == TRUE) {
        
        .sim_pop$s_postspawn_m <- make_postspawn(
          river = .sim_pop$river,
          species = .sim_pop$species,
          iteroparity = .sim_pop$iteroparity,
          nM = .sim_pop$nM_m,
          custom_habitat = .sim_pop$custom_habitat
        )
        
        .sim_pop$s_postspawn_f <- make_postspawn(
          river = .sim_pop$river,
          species = .sim_pop$species,
          iteroparity = .sim_pop$iteroparity,
          nM = .sim_pop$nM_f,
          custom_habitat = .sim_pop$custom_habitat
        )
        
        .sim_pop$spawners2_m <-
          .sim_pop$spawners_m * .sim_pop$s_postspawn_m
        
        .sim_pop$spawners2_f <-
          .sim_pop$spawners_f * .sim_pop$s_postspawn_f
        
        .sim_pop$spawners2 <- add_unequal_vectors(
          .sim_pop$spawners2_m,
          .sim_pop$spawners2_f
        )
      }
    }

    # Calculate pre-spawn (fw survival) based on post-spawn and M
    # Note that this value is output but is not currently used in the population
    # model due to cohorting - it can be used to derive number of fish that die
    # in freshwater environments for estimating nutrient import and export
    # (e.g., Zydlewski et al. 2021)
    # SAL freshwater mortality is applied explicitly in make_spawners_salmon()
    if (species != "SAL"){
      if (sex_specific == FALSE) {
      .sim_pop$s_spawn <- make_s_spawn(.sim_pop$nM, .sim_pop$s_postspawn)
    }

    if (sex_specific == TRUE) {
      .sim_pop$s_spawn_m <- make_s_spawn(
        nM = .sim_pop$nM_m,
        s_postspawn = .sim_pop$s_postspawn_m
      )
      .sim_pop$s_spawn_f <- make_s_spawn(
        nM = .sim_pop$nM_f,
        s_postspawn = .sim_pop$s_postspawn_f
      )
    }
    }

    # Outmigrant survival
    # SAL uses explicit smolt and marine return cohort queues
    if (species != "SAL") {
    .sim_pop$age0_down <- .sim_pop$age0 * .sim_pop$s_downstream_j
    .sim_pop$spawners_down <- .sim_pop$spawners2 * .sim_pop$s_downstream

    # Project population into next time step
    if (sex_specific == FALSE) {
      .sim_pop$pop <- project_pop(
        x = .sim_pop$pop + .sim_pop$spawners_down,
        age0 = .sim_pop$age0_down,
        nM = .sim_pop$nM,
        fM = .sim_pop$fM,
        max_age = .sim_pop$max_age,
        species = .sim_pop$species
      )
    }
    if (sex_specific == TRUE) {
      .sim_pop$pop_m <- project_pop(
        x = add_unequal_vectors(
          .sim_pop$pop_m,
          .sim_pop$spawners_down * (1 - .sim_pop$sr)
        )[1:.sim_pop$max_age_m],
        age0 = .sim_pop$age0_down * (1 - .sim_pop$sr),
        nM = .sim_pop$nM_m,
        fM = .sim_pop$fM,
        max_age = .sim_pop$max_age_m,
        species = .sim_pop$species
      )

      .sim_pop$pop_f <- project_pop(
        x = add_unequal_vectors(
          .sim_pop$pop_f, .sim_pop$spawners_down * .sim_pop$sr
        ),
        age0 = .sim_pop$age0_down * .sim_pop$sr,
        nM = .sim_pop$nM_f,
        fM = .sim_pop$fM,
        max_age = .sim_pop$max_age_f,
        species = .sim_pop$species
      )

      .sim_pop$pop <- add_unequal_vectors(
        .sim_pop$pop_m,
        .sim_pop$pop_f
      )
    }
    }

    # Capture output for this year
    if (species == "SAL") {
      
      rows[[t]] <- make_output_row_salmon(.sim_pop)
      
    } else {
      
      rows[[t]] <- make_output_row(
        .sim_pop,
        sex_specific
      )
    }
  } # YEAR LOOP

  # Assemble results into a data.frame
  if (species == "SAL") {
    
    sal_output <- do.call(
      rbind,
      rows
    )
    
    if (.sim_pop$output_years == "last") {
      
      sal_output <- sal_output[
        nrow(sal_output),
        ,
        drop = FALSE
      ]
    }
    
    sal_output
    
  } else {
    
    assemble_output(
      rows,
      .sim_pop$age_structured_output,
      .sim_pop$output_years
    )
  }
}