#===============================================================================
# FILE:    map_pop_new_vs_old.R
#
# PURPOSE:
#   IR-level SSP3 population maps, 2050 and 2099: new socioeconomics, old, and new - old.
#   Levels are mapped as log10(population) on one common scale so new and old are comparable.
#   Differences: absolute (thousand people, topcoded at +-500k) and percent ((new-old)/old, topcoded at +-100%).
#   Old 2099 = 2095 knot, as used by the legacy aggregation (held constant between 5-year knots).
#
# INPUT:  output/tables/new_vs_old/pop_new_old_2050_2099.csv  (from prep_pop_new_vs_old.py)
# OUTPUT: output/figures/new_vs_old/pop_maps/SSP3_pop_{new,old,diff_abs,diff_pct}_{year}.{pdf,png}
#         existing files are skipped, never overwritten
#
# Run with run_map_pop_new_vs_old.sbatch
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

in_csv  <- file.path(DIR_REPO_LABOR, "output", "tables", "new_vs_old", "pop_new_old_2050_2099.csv")
out_dir <- file.path(DIR_REPO_LABOR, "output", "figures", "new_vs_old", "pop_maps")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

years   <- c(2050, 2099)
abs_cap <- 500    # thousand people
pct_cap <- 100    # percent
# common log10 scale for both datasets: 1,000 to 10 million people
log_lb  <- 3
log_ub  <- 7

# same export size as the Figure 5 maps
width  <- 8.3
height <- 6.0

mymap <- st_read(
  paste0(ROOT_INT_DATA, "/shapefiles/world-combo-new-nytimes/new_shapefile.shp"),
  quiet = TRUE
)
# drop Antarctica for presentation purposes
lat_pt <- st_coordinates(st_point_on_surface(st_geometry(mymap)))[, 2]
mymap <- mymap[lat_pt > -60, ]

pop <- read_csv(in_csv, show_col_types = FALSE) %>% mutate(region = as.character(region))

save_map <- function(p, stem) {
  ggsave(file.path(out_dir, glue("{stem}.pdf")), p, width = width, height = height, units = "in")
  ggsave(file.path(out_dir, glue("{stem}.png")), p, width = width, height = height, units = "in", dpi = 300)
  message(glue("Saved: {out_dir}/{stem}.{{pdf,png}}"))
}

exists_already <- function(stem) {
  hit <- file.exists(file.path(out_dir, glue("{stem}.pdf"))) || file.exists(file.path(out_dir, glue("{stem}.png")))
  if (hit) message(glue("SKIP: {stem} already exists; not overwriting"))
  hit
}

style <- theme(
  plot.title = element_text(face = "bold", size = 16, hjust = 0.5, color = "black"),
  legend.position = "bottom",
  legend.title = element_text(size = 11, color = "black"),
  legend.text = element_text(size = 9, color = "black")
)

for (y in years) {
  d <- pop %>% filter(year == y)

  # levels: new and old on the same log10 scale
  for (src in c("new", "old")) {
    stem <- glue("SSP3_pop_{src}_{y}")
    if (exists_already(stem)) next
    df <- d %>% transmute(region, v = ifelse(.data[[paste0("pop_", src)]] > 0,
                                             log10(.data[[paste0("pop_", src)]]), NA))
    p <- join.plot.map(
      map.df = mymap, df = df, df.key = "region", plot.var = "v",
      topcode = TRUE, topcode.lb = log_lb, topcode.ub = log_ub,
      breaks_labels_val = seq(log_lb, log_ub, 1),
      color.scheme = "seq", rescale_val = c(log_lb, log_ub),
      colorbar.title = "log10(population)   (3 = 1,000;  5 = 100,000;  7 = 10 million)",
      map.title = glue("Population, {src} socioeconomics: SSP3 {y}")
    ) + labs(caption = NULL) + style
    save_map(p, stem)
  }

  # absolute difference, thousand people
  stem <- glue("SSP3_pop_diff_abs_{y}")
  if (!exists_already(stem)) {
    df <- d %>% transmute(region, v = (pop_new - pop_old) / 1e3)
    print(summary(df$v))
    p <- join.plot.map(
      map.df = mymap, df = df, df.key = "region", plot.var = "v",
      topcode = TRUE, topcode.lb = -abs_cap, topcode.ub = abs_cap,
      breaks_labels_val = seq(-abs_cap, abs_cap, abs_cap / 2),
      color.scheme = "div", rescale_val = c(-abs_cap, 0, abs_cap),
      colorbar.title = glue("Population, new - old (thousand people, topcoded at +-{abs_cap})"),
      map.title = glue("Population, new - old: SSP3 {y}")
    ) + labs(caption = NULL) + style
    save_map(p, stem)
  }

  # percent difference relative to old
  stem <- glue("SSP3_pop_diff_pct_{y}")
  if (!exists_already(stem)) {
    df <- d %>% transmute(region, v = ifelse(pop_old > 0, 100 * (pop_new - pop_old) / pop_old, NA))
    print(summary(df$v))
    p <- join.plot.map(
      map.df = mymap, df = df, df.key = "region", plot.var = "v",
      topcode = TRUE, topcode.lb = -pct_cap, topcode.ub = pct_cap,
      breaks_labels_val = seq(-pct_cap, pct_cap, pct_cap / 2),
      color.scheme = "div", rescale_val = c(-pct_cap, 0, pct_cap),
      colorbar.title = glue("Population, (new - old) / old (%, topcoded at +-{pct_cap})"),
      map.title = glue("Population, % change new vs old: SSP3 {y}")
    ) + labs(caption = NULL) + style
    save_map(p, stem)
  }
}

message(glue("Done. Outputs in: {out_dir}"))
