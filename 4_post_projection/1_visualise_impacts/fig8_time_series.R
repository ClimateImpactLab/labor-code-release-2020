#========================================================================================#
#' Figure 8 | Time series of projected disutility cost of climate change
#'
#' Produces:
#'   [Need Illustrator]
#'   - Figure 8A | Time Series (% GDP, rcp85/high/SSP3, 2000-2099)
#'   - Figure 8A, both RCPs in one plot (Sep 2026 layout)
#'   - Figure 8B | Time Series w/ CI (% GDP, rcp85/high/SSP3, 2000-2099)
#'
#'   - Time series (Figure 8A): Comparison of disutility costs under different
#'     adaptation scenarios - without adaptation, with only the benefits of
#'     income growth, with the benefits of income growth and adaptation.
#'   - Time series (Figure 8B): Comparison of disutility costs with the benefits
#'     of income growth and adaptation under RCP4.5 and RCP8.5. Includes the
#'     10th-90th percentile range of the Monte Carlo simulations. Boxplots show
#'     the distribution of impacts at end of century for both RCPs.
#'
#' Scenario, input and output folder are set in 00_fig_settings.R
#' Output: {fig_dir}/timeseries
#=========================================================================================#

USER = Sys.getenv("USER")
source(glue::glue("/project/cil/home_dirs/{USER}/repos/labor-code-release-2020/4_post_projection/1_visualise_impacts/00_fig_settings.R"))

# Time series comparison of adaptation scenarios (Figure 8 Panel A)
plot.ts(model.name = model_name,
        rcp = rcp_in,
        ssp=ssp_in,
        iam=iam_in,
        impact=impact_in,
        aggregation="-gdp-aggregated",
        color_var = "adapt_scen",
        ir = "global",
        x_title = "Year",
        labs_color = "Worker disutility costs of climate change",
        output.folder = glue("{fig_dir}/timeseries")
)

# Both RCPs and all adaptation scenarios in one plot (Sep 2026 Figure 8A layout)
plot.ts.rcps(model.name = model_name,
             ssp = ssp_in,
             iam = iam_in,
             impact = impact_in,
             aggregation = "-gdp-aggregated",
             ir = "global",
             x_title = "Year",
             labs_color = "Worker disutility costs of climate change",
             output.folder = glue("{fig_dir}/timeseries"))

# Time series with uncertainty and comparison of RCPs (Figure 8 Panel B)
plot.ts.ci.rcp(model.name = model_name,
               ssp = ssp_in,
               iam = iam_in,
               adapt = adapt_in,
               impact = impact_in,
               aggregation = "-gdp-aggregated",
               fill_var = "rcp",
               linetype_var = "rcp",
               ir = "global",
               x_title = "Year",
               labs_linetype = "Worker disutility costs of climate change, \nwith changing workforce composition due to \neconomic development and climate adaptation",
               boxplot = TRUE,
               yr = 2099,
               output.folder = glue("{fig_dir}/timeseries")
)
