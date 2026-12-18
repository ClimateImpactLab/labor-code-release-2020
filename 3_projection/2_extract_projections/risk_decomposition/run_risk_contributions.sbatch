#!/bin/bash
#SBATCH --job-name=risk-contributions
#SBATCH --output=/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/output/logs/slurm/risk_contributions_%j.out
#SBATCH --error=/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/output/logs/slurm/risk_contributions_%j.err
#SBATCH --account=cil
#SBATCH --partition=cil
#SBATCH --cpus-per-task=8
#SBATCH --mem=64G
#SBATCH --time=06:00:00

# High-risk vs low-risk worker disutility (Fig 8A by worker type), new socioeconomics:
#   1. extract_risk_contributions.py -> .../extracted/<model>/risk_contributions/SSP3-{rcp}_high_risk_contributions-gdp-aggregated.csv
#   2. fig8_risk_contributions.R      -> output/figures/mc_newsocio_risk/ (one figure per worker type)
# Usage: sbatch run_risk_contributions.sbatch [rcp]   (default rcp45)
# Both steps stop instead of overwriting existing outputs.

RCP=${1:-rcp45}
BASE=/project/cil/home_dirs/maiqi/repos/labor-code-release-2020

cd ${BASE}/3_projection/2_extract_projections/risk_decomposition
/project/cil/home_dirs/maiqi/envs/fair162/bin/python extract_risk_contributions.py ${RCP} || exit 1

export LABOR_RCP=${RCP}
cd ${BASE}/4_post_projection/1_visualise_impacts
/project/cil/home_dirs/maiqi/envs/r_env/bin/Rscript fig8_risk_contributions.R
