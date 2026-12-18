#===============================================================================
# FILE:    map_climtas_2099.R
#
# PURPOSE:
#   IR map of the projection climate covariate climtas in 2099: 30-year mean daily
#   average temperature over 2069-2098 (covariate year t = mean over t-30 .. t-1).
#   Single GCM: CCSM4, RCP4.5 (the new-socioeconomics single writecalcs run).
#
# INPUT:  allcalcs of single-writecalcs-SSP3-rcp45-high (CCSM4), header on line 32
# OUTPUT: output/figures/climate_maps/climtas_2099_CCSM4_rcp45.{pdf,png}  (skipped if it exists)
#
# Run with run_map_climtas_2099.sbatch
#===============================================================================

rm(list = ls())

user <- Sys.info()[["user"]]
source(paste0("/project/cil/home_dirs/", user,
              "/repos/labor-code-release-2020/0_subroutines/paths.R"))

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(glue)
  library(sf)
  library(scales)
  library(RColorBrewer)
  library(grid)
  library(ggplot2)
})

source(paste0(DIR_REPO_LABOR, "/4_post_projection/0_utils/mapping.R"))

allcalcs_file <- paste0("/project/cil/gcp/outputs_newsocioeconomics/labor/single_writecalcs_agnonag_27_28_41/",
                        "rcp45/CCSM4/high/SSP3/single-writecalcs-SSP3-rcp45-high-allcalcs-",
                        "uninteracted_main_model_agnonag_27_28_41.csv")
out_dir <- file.path(DIR_REPO_LABOR, "output", "figures", "climate_maps")
stem    <- "climtas_2099_CCSM4_rcp45"
year0   <- 2099
# color bar range in deg C; colder / hotter IRs take the end colors
t_lb <- -10
t_ub <- 35

dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
if (file.exists(file.path(out_dir, glue("{stem}.pdf"))) || file.exists(file.path(out_dir, glue("{stem}.png")))) {
  stop(glue("{stem} already exists in {out_dir}; not overwriting"))
}

# allcalcs has two "year" columns (row year, covariate year), so read by position
allcalcs_header <- strsplit(readLines(allcalcs_file, n = 32)[32], ",")[[1]]
idx <- c(1, which(allcalcs_header == "year")[2], which(allcalcs_header == "climtas"))
clim <- read_csv(allcalcs_file, skip = 31, col_select = all_of(idx), show_col_types = FALSE) %>%
  setNames(c("region", "year", "climtas")) %>%
  filter(year == year0) %>%
  distinct(region, .keep_all = TRUE)

message(glue("{nrow(clim)} regions; climtas {year0} summary:"))
print(summary(clim$climtas))

mymap <- st_read(
  paste0(ROOT_INT_DATA, "/shapefiles/world-combo-new-nytimes/new_shapefile.shp"),
  quiet = TRUE
)
# drop Antarctica for presentation purposes
lat_pt <- st_coordinates(st_point_on_surface(st_geometry(mymap)))[, 2]
mymap <- mymap[lat_pt > -60, ]

p <- join.plot.map(
  map.df = mymap, df = clim %>% dplyr::select(region, climtas), df.key = "region", plot.var = "climtas",
  topcode = TRUE, topcode.lb = t_lb, topcode.ub = t_ub,
  breaks_labels_val = seq(t_lb, t_ub, 5),
  color.scheme = "seq", rescale_val = c(t_lb, t_ub),
  colorbar.title = "30-year mean temperature, 2069-2098 (deg C; CCSM4, RCP4.5)",
  map.title = glue("Long-run average temperature (climtas): {year0}")
) +
  labs(caption = NULL) +
  theme(
    plot.title = element_text(face = "bold", size = 16, hjust = 0.5, color = "black"),
    legend.position = "bottom",
    legend.title = element_text(size = 11, color = "black"),
    legend.text = element_text(size = 9, color = "black")
  )

# same export size as the Figure 5 maps
ggsave(file.path(out_dir, glue("{stem}.pdf")), p, width = 8.3, height = 6.0, units = "in")
ggsave(file.path(out_dir, glue("{stem}.png")), p, width = 8.3, height = 6.0, units = "in", dpi = 300)
message(glue("Saved: {out_dir}/{stem}.{{pdf,png}}"))
