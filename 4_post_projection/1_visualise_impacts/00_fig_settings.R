#========================================================================================#
#' Shared settings for the projected-impact figure scripts in this folder
#' (fig6_impact_maps.R, fig7_decile_plots.R, fig8_time_series.R,
#'  figF1_rcp45_maps.R, figG2_ts_multicolor_ci.R)
#'
#' Each figure script sources this file first. It loads packages, paths and the
#' 0_utils plotting functions, and sets the scenario, input and output locations.
#'
#' Split out of figs6-8_F1_G2_projected_impacts.R
#' (Created By: Elliot Grenier; Latest Edits By: Nishka Sharma)
#'
#' Env vars (optional, so sbatch files can redirect without editing this file):
#'   LABOR_FIG_INPUT : root of the extracted projections
#'   LABOR_FIG_DIR   : root folder the figures are written to
#'   LABOR_COV_DIR   : decile covariates (read in 0_utils/decile_plot.R)
#=========================================================================================#

#==============================================================================#
# raster and rnaturalearth dropped: unused unless plot.lakes = TRUE, and missing from r_env
packages = c("ggplot2", "dplyr", "magrittr", "readr", "RColorBrewer",
             "glue", "scales", "parallel", "sf")

message(" ---- loading packages ---- ")
invisible(lapply(packages, function(pkg) {
  suppressPackageStartupMessages(library(pkg, character.only = TRUE))
}))

rm(packages)

#==============================================================================#
# get user and source paths
USER = Sys.getenv("USER")
source(glue("/project/cil/home_dirs/{USER}/repos/labor-code-release-2020/0_subroutines/paths.R"))

# source labor utils/functions.
Rfiles = Sys.glob(glue("{DIR_REPO_LABOR}", "/4_post_projection/0_utils/*.R"))
Rfiles = Rfiles[!mapply(x=Rfiles, grepl, MoreArgs=list(pattern='load_utils'))]
null = lapply(Rfiles, source)

#==================change this section to customise plots======================#
# projection model whose impacts are plotted
model_name = "uninteracted_main_model_agnonag_27_28_41"

# RCP scenario ('rcp85', 'rcp45')
# Figure 6 with rcp85 gives Appendix F.1A, F.1B; F.1C, F.1D are always rcp45
rcp_in = 'rcp85'

# Economic modeling scenario
#   'low': "IIASA GDP"
#  'high': "OECD Econ Growth"
iam_in = 'high'

# SSP ('SSP2', 'SSP3', 'SSP4')
ssp_in = 'SSP3'

# impact
# 'rebased': minutes worked
#   'clip' : share of high risk workers
impact_in = 'rebased'

# adaptation scenario ('fulladapt', 'incadapt', 'noadapt')
adapt_in = 'fulladapt'

# input path to single/median/mc
input_path = Sys.getenv("LABOR_FIG_INPUT",
                        "/project/cil/gcp/outputs/labor/impacts-woodwork/montecarlo/extracted")

# figures go under {fig_dir}/maps, /density_plots, /decile_plots, /timeseries
fig_dir = Sys.getenv("LABOR_FIG_DIR", glue("{DIR_FIG}/mc"))
