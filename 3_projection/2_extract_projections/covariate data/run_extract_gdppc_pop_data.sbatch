#!/bin/bash
#SBATCH --job-name=extract-gdppc-pop
#SBATCH --output=/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/output/logs/slurm/extract_gdppc_pop_%j.out
#SBATCH --error=/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/output/logs/slurm/extract_gdppc_pop_%j.err
#SBATCH --account=cil
#SBATCH --partition=amd
#SBATCH --cpus-per-task=1
#SBATCH --mem=16G
#SBATCH --time=01:00:00

# Runs extract_gdppc_pop_data.ipynb in place (new-socioeconomics gdppc_raw + pop, SSP3/OECD, 2015 & 2099)
# -> code_release_int_data/projection_outputs/covariates_new/pop_gdppc_2015_2099.csv
# Submit from anywhere: sbatch run_extract_gdppc_pop_data.sbatch

NB_DIR="/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/3_projection/2_extract_projections/covariate data"

mkdir -p /project/cil/battuta_shares/gcp/estimation/labor/code_release_int_data/projection_outputs/covariates_new

cd "${NB_DIR}"
# fair162 provides nbconvert; the python3 kernel it launches is the one that ran this notebook before
/project/cil/home_dirs/maiqi/envs/fair162/bin/python -m nbconvert --to notebook --execute --inplace \
    --ExecutePreprocessor.timeout=1800 --ExecutePreprocessor.kernel_name=python3 \
    extract_gdppc_pop_data.ipynb
