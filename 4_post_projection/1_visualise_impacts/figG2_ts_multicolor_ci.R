#========================================================================================#
#' Appendix G.2 | Time series w/ multicolor CI by RCP
#'
#' Produces:
#'   [Do not need Illustrator]
#'   - Figure G.2A | Time Series w/ multicolor CI (% GDP, rcp85/high/SSP3, 2000-2099)
#'   - Figure G.2B | Time Series w/ multicolor CI (% GDP, rcp45/high/SSP3, 2000-2099)
#'
#'   Projected disutility costs by RCPs under the benefits of income growth and
#'   adaptation while additionally accounting for the temperature sensitivity of
#'   high-risk labor supply. Appendix time series all account for adaptation costs.
#'
#' Scenario, input and output folder are set in 00_fig_settings.R
#' Output: {fig_dir}/timeseries
#=========================================================================================#

USER = Sys.getenv("USER")
source(glue::glue("/project/cil/home_dirs/{USER}/repos/labor-code-release-2020/4_post_projection/1_visualise_impacts/00_fig_settings.R"))

plot.ts.ci.model(model.name = model_name,
                 ssp = ssp_in,
                 iam = iam_in,
                 adapt = adapt_in,
                 impact = impact_in,
                 aggregation = "-gdp-aggregated",
                 fill_var = "adapt_scen",
                 color_var = "adapt_scen",
                 ir = "global",
                 x_title = "Year",
                 labs_color = "Worker disutility costs of climate change",
                 output.folder = glue("{fig_dir}/timeseries"))
