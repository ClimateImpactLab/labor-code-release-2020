#========================================================================================#
#' Figure 7 | Future disutility costs are correlated with present-day income and climate
#'
#' Produces:
#'   [Do not need Illustrator]
#'   - Figure 7 | Decile Plots (% GDP, rcp85/high/SSP3, 2099; income, temperature and
#'     ag-share deciles), one png per covariate plus the three side by side (_combined)
#'
#' Scenario, input and output folder are set in 00_fig_settings.R
#' Covariates: LABOR_COV_DIR (see 0_utils/decile_plot.R)
#' Output: {fig_dir}/decile_plots
#=========================================================================================#

USER = Sys.getenv("USER")
source(glue::glue("/project/cil/home_dirs/{USER}/repos/labor-code-release-2020/4_post_projection/1_visualise_impacts/00_fig_settings.R"))

decile_panels = lapply(c("loggdppc", "climtas", "ag_share"), function(covar) {
  deciles.plot(model.name = model_name,
               ssp = ssp_in,
               iam = iam_in,
               rcp = rcp_in,
               adapt = adapt_in,
               aggregation = "-gdp-levels",
               covar = covar,
               output.dir = glue("{fig_dir}/decile_plots"))
})

# combined Figure 7: panels side by side, only the income panel keeps the y axis
# (all three already share coord_cartesian(ylim) in deciles.plot, so the scales match)
no_y = theme(axis.title.y = element_blank(), axis.text.y = element_blank(),
             axis.ticks.y = element_blank(), axis.line.y = element_blank())
p_fig7 = patchwork::wrap_plots(decile_panels[[1]], decile_panels[[2]] + no_y,
                               decile_panels[[3]] + no_y, nrow = 1)
ggsave(glue("{fig_dir}/decile_plots/deciles_{adapt_in}_{ssp_in}_{rcp_in}_{iam_in}_combined.png"),
       p_fig7, width = 23, height = 7, dpi = 300)
