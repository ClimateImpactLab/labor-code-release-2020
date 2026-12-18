#========================================================================================#
#' Figure 6 | End of century impact maps and IR density plots (Uninteracted Main Model, MC)
#'
#' Produces:
#'   [Need Illustrator]
#'   - Figure 6A | Impact Map (Minutes/worker/day, rcp85/high/SSP3, 2099)
#'   - Figure 6B | Impact Map (% GDP, rcp85/high/SSP3, 2099) + IR density plots
#'   - With rcp_in = 'rcp85' the two maps are also Appendix F.1A, F.1B
#'
#'   - Impact map (Figure 6A): Impact-region level map showing the change in mins
#'     per worker per day in 2099. Impacts represent the mean across Monte Carlo
#'     simulations conducted on 33 climate models.
#'   - Impact map (Figure 6B): Impact-region level map showing the corresponding
#'     total annual labor disutility costs for each impact in 2099. Impacts
#'     represent the mean across Monte Carlo simulations conducted on 33 climate
#'     models.
#'   - IR density plots (Figure 6B): Full distribution of estimated impacts across
#'     GCMs and Monte Carlo draws. Solid lines indiciate mean estimate with shading
#'     at one, two, and three standard deviations from the mean.
#'
#' Scenario, input and output folder are set in 00_fig_settings.R
#' Output: {fig_dir}/maps, {fig_dir}/density_plots
#=========================================================================================#

USER = Sys.getenv("USER")
source(glue::glue("/project/cil/home_dirs/{USER}/repos/labor-code-release-2020/4_post_projection/1_visualise_impacts/00_fig_settings.R"))

# figure 6A
plot.impact.map(model.name = model_name,
                rcp=rcp_in,
                ssp=ssp_in,
                iam=iam_in,
                adapt=adapt_in,
                impact=impact_in,
                aggregation="",
                year=2099,
                output.folder = glue("{fig_dir}/maps"))

# figure 6B
plot.impact.map(model.name = model_name,
                rcp=rcp_in,
                ssp=ssp_in,
                iam=iam_in,
                adapt=adapt_in,
                impact=impact_in,
                aggregation="-gdp-levels",
                year=2099,
                output.folder = glue("{fig_dir}/maps"))

# Regions - Lagos, Delhi, Beijing, Sao Paulo, Chicago, Oslo
regions = c("NGA.25.510", "IND.10.121.371", "CHN.2.18.78",
                  "BRA.25.5212.R3fd4ed07b36dfd9c", "USA.14.608", "NOR.12.288")
# IR density plots without accounting for adaptation costs (Figure 6B)
impacts.density.plot(model.name = model_name,
                     ssp=ssp_in,
                     rcp=rcp_in,
                     iam=iam_in,
                     impact=impact_in,
                     adapt=adapt_in,
                     aggregation="-gdp-levels",
                     regions=regions,
                     year=2099,
                     output.folder = glue("{fig_dir}/density_plots"))
