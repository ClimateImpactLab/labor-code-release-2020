# Covariates for the Fig 7 decile plots (new socioeconomics)

Builds `SSP3-{rcp}-high_covariates_decile_plots.csv`, the file `4_post_projection/0_utils/decile_plot.R` reads
to split regions into deciles of 2015 income, climate, and high-risk worker share.
All three deciles use the projection's own covariates / outputs, so the panels are consistent:
- income `loggdppc` (2015) = mean log(`gdppc_raw`) over 2010-2014 (`econcovar: class: mean` in the model config)
- climate `climtas` (2015) = mean annual temperature over 1985-2014 (`climcovar: class: mean, length: 30`)
- high-risk share `ag_share` (2015) = projected `clip`, fulladapt, MC mean
`extract_clip.sh` also produces the input for the Fig 5C/5D maps.

All outputs go to new locations; every script stops or skips instead of overwriting an existing file.

## Run order

0. **Projection covariates (allcalcs)** — new-socioeconomics CCSM4 single run in writecalcs mode
   - `sbatch 3_projection/1_run_projections/1_run_config/cil2/uninteracted_main_model/run_single_writecalcs.sbatch`
     (config `single-writecalcs-SSP3-rcp45-high.yml`)
   - -> `/project/cil/gcp/outputs_newsocioeconomics/labor/single_writecalcs_agnonag_27_28_41/rcp45/CCSM4/high/SSP3/single-writecalcs-SSP3-rcp45-high-allcalcs-uninteracted_main_model_agnonag_27_28_41.csv`
1. **Population** (+ `gdppc_raw`, used only to flag regions without income) — `sbatch run_extract_gdppc_pop_data.sbatch`
   - runs `extract_gdppc_pop_data.ipynb`: `gdppc_raw` (saved as `gdppc`) and `pop`, SSP3 / OECD, 2015 & 2099
   - from `/project/cil/gcp/outputs_newsocioeconomics/socioeconomics/1.0.0/ir_combined.zarr`
   - -> `{ROOT_INT_DATA}/projection_outputs/covariates_new/pop_gdppc_2015_2099.csv`
2. **High-risk worker share** — `sbatch run_extract_clip.sbatch [new|old]`
   - runs `extract_clip.sh` with `extract_clip.yml` (`extract_clip_old.yml` for the old run): MC mean of `clip`,
     fulladapt / incadapt / noadapt, nothing subtracted, 2015 / 2020 / 2099
   - from `/project/cil/gcp/outputs_newsocioeconomics/labor/montecarlo`
   - -> `/project/cil/gcp/outputs_newsocioeconomics/labor/extracted/uninteracted_main_model_agnonag_27_28_41/extracted_clip/{rcp}/high/SSP3/`
3. **Join** — `sbatch run_join_decile_covariates.sbatch` (set `rcp_in` in `join_decile_covariates.R`)
   - `loggdppc` and `climtas` from 0, population from 1, `ag_share` from 2; regions without income get `loggdppc = NA`
   - -> `{ROOT_INT_DATA}/projection_outputs/covariates_new/SSP3-{rcp}-high_covariates_decile_plots.csv`

Then plot Fig 7 with `4_post_projection/1_visualise_impacts/run_figs6-8.sbatch` (decile_plot.R must read `covariates_new/`).
