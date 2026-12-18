#!/bin/bash
#SBATCH --job-name=pop-maps
#SBATCH --output=/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/output/logs/slurm/pop_maps_%j.out
#SBATCH --error=/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/output/logs/slurm/pop_maps_%j.err
#SBATCH --account=cil
#SBATCH --partition=amd
#SBATCH --cpus-per-task=1
#SBATCH --mem=32G
#SBATCH --time=01:00:00

# IR population maps (SSP3, 2050 & 2099): new, old, new - old -> output/figures/new_vs_old/pop_maps
# Needs output/tables/new_vs_old/pop_new_old_2050_2099.csv from prep_pop_new_vs_old.py
# Usage: sbatch run_map_pop_new_vs_old.sbatch

cd /project/cil/home_dirs/maiqi/repos/labor-code-release-2020/3_projection/2_extract_projections/new_vs_old
/project/cil/home_dirs/maiqi/envs/r_env/bin/Rscript map_pop_new_vs_old.R
