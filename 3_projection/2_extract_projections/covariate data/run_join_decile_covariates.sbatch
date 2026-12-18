#!/bin/bash
#SBATCH --job-name=join-decile-covariates
#SBATCH --output=/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/output/logs/slurm/join_cov_deciles_%j.out
#SBATCH --error=/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/output/logs/slurm/join_cov_deciles_%j.err
#SBATCH --account=cil
#SBATCH --partition=amd
#SBATCH --cpus-per-task=1
#SBATCH --mem=32G
#SBATCH --time=01:00:00

# Builds covariates_new/SSP3-{rcp}-high_covariates_decile_plots.csv for the Fig 7 decile plots
# (rcp set inside join_decile_covariates.R; the script stops if the output already exists)
# Submit from anywhere: sbatch run_join_decile_covariates.sbatch

cd "/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/3_projection/2_extract_projections/covariate data"
/project/cil/home_dirs/maiqi/envs/r_env/bin/Rscript join_decile_covariates.R
