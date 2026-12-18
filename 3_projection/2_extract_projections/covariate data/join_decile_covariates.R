# Join the Fig 7 decile covariates (income, climate, high-risk worker share) into one file per RCP
# All three are the projection's own covariates/outputs under the new socioeconomics:
#   - loggdppc, climtas: allcalcs of the new-socioeconomics CCSM4 single run (writecalcs mode)
#       loggdppc in 2015 = mean log(gdppc_raw) over 2010-2014; climtas in 2015 = mean tas over 1985-2014
#   - ag_share: MC mean of clip (fulladapt) from extract_clip.sh
#   - population: new-socioeconomics pop from extract_gdppc_pop_data.ipynb (decile weights)

# load packages
packages = c("dplyr", "magrittr", "readr", "glue")
message(" ---- loading packages ---- ")
invisible(lapply(packages, function(pkg) {
  suppressPackageStartupMessages(library(pkg, character.only = TRUE))
}))
rm(packages)

# read paths
USER = Sys.getenv("USER")
source(glue("/project/cil/home_dirs/{USER}/repos/labor-code-release-2020/0_subroutines/paths.R"))

# RCP of the decile plot this covariate file is for ('rcp45'; allcalcs below is the rcp45 single run)
rcp_in = 'rcp45'
years_keep = c(2015, 2099)

# new-socioeconomics covariates live in their own folder so the old ones aren't overwritten
cov_new_dir = glue('{ROOT_INT_DATA}/projection_outputs/covariates_new')
out_file = glue('{cov_new_dir}/SSP3-{rcp_in}-high_covariates_decile_plots.csv')
if (file.exists(out_file)) stop(glue("{out_file} already exists; not overwriting"))

allcalcs_file = glue('/project/cil/gcp/outputs_newsocioeconomics/labor/single_writecalcs_agnonag_27_28_41',
                     '/{rcp_in}/CCSM4/high/SSP3',
                     '/single-writecalcs-SSP3-{rcp_in}-high-allcalcs-uninteracted_main_model_agnonag_27_28_41.csv')
stopifnot(file.exists(allcalcs_file))

# population (2015 = decile weights, 2099 = end-of-century weights) and gdppc_raw (only used to flag missing income)
pop <- read_csv(glue('{cov_new_dir}/pop_gdppc_2015_2099.csv'), show_col_types = FALSE) %>%
  filter(year %in% years_keep) %>%
  select(region, year, population = pop, gdppc_raw = gdppc)

# allcalcs: metadata header ends on line 31; it has two 'year' columns (weather year, covariate year),
# so read by position: region, loggdppc, covariate year, climtas
allcalcs_header <- strsplit(readLines(allcalcs_file, n = 32)[32], ",")[[1]]
idx <- c(1, which(allcalcs_header == "loggdppc"), which(allcalcs_header == "year")[2], which(allcalcs_header == "climtas"))
stopifnot(length(idx) == 4, allcalcs_header[idx[1]] == "region")
allcalcs <- read_csv(allcalcs_file, skip = 31, col_select = all_of(idx), show_col_types = FALSE) %>%
  setNames(c("region", "loggdppc", "year", "climtas")) %>%
  filter(year %in% years_keep) %>%
  # rows of the baseline weather years all carry the same covariate value; keep one per region-year
  distinct(region, year, .keep_all = TRUE)

# read share of high-risk (ag) workers, new-socioeconomics MC run
ag_share <- read_csv(glue('/project/cil/gcp/outputs_newsocioeconomics/labor/extracted',
                          '/uninteracted_main_model_agnonag_27_28_41/extracted_clip',
                          '/{rcp_in}/high/SSP3/SSP3-{rcp_in}_high_clip_fulladapt.csv'),
                     show_col_types = FALSE) %>%
  filter(year %in% years_keep) %>%
  select(region, year, ag_share = mean)

# combine the data
cov_deciles <- pop %>%
  inner_join(allcalcs, by = c("region", "year")) %>%
  inner_join(ag_share, by = c("region", "year")) %>%
  # the projection sets log income to 0 where income is missing; keep those regions out of the income deciles
  mutate(loggdppc = ifelse(is.na(gdppc_raw), NA, loggdppc),
         gdppc = exp(loggdppc)) %>%
  select(year, region, population, gdppc, loggdppc, climtas, ag_share)

message(glue("rows: {nrow(cov_deciles)}; NA loggdppc: {sum(is.na(cov_deciles$loggdppc))}"))

# output the data
write_csv(cov_deciles, out_file)
message(glue("Saved: {out_file}"))
