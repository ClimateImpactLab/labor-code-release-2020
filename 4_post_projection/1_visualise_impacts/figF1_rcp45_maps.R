#========================================================================================#
#' Appendix F.1 C, D | Projected impact in labor supply and disutility costs, RCP 4.5
#'
#' Produces:
#'   [Need Illustrator]
#'   - Appendix F.1C | Impact Map (Minutes/worker/day, rcp45/high/SSP3, 2099)
#'   - Appendix F.1D | Impact Map (% GDP, rcp45/high/SSP3, 2099)
#'   F.1A, F.1B are the Figure 6 maps (fig6_impact_maps.R with rcp_in = 'rcp85')
#'
#' Scenario, input and output folder are set in 00_fig_settings.R (RCP fixed to rcp45 here)
#' Output: {fig_dir}/maps
#=========================================================================================#

USER = Sys.getenv("USER")
source(glue::glue("/project/cil/home_dirs/{USER}/repos/labor-code-release-2020/4_post_projection/1_visualise_impacts/00_fig_settings.R"))

plot.impact.map(model.name = model_name,
                rcp="rcp45",
                ssp=ssp_in,
                iam=iam_in,
                adapt=adapt_in,
                impact=impact_in,
                aggregation="",
                year=2099,
                output.folder = glue("{fig_dir}/maps"))

plot.impact.map(model.name = model_name,
                rcp="rcp45",
                ssp=ssp_in,
                iam=iam_in,
                adapt=adapt_in,
                impact=impact_in,
                aggregation="-gdp-levels",
                year=2099,
                output.folder = glue("{fig_dir}/maps"))
