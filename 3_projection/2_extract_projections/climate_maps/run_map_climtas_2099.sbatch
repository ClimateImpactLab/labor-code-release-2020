#!/bin/bash
#SBATCH --job-name=climtas-map
#SBATCH --output=/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/output/logs/slurm/climtas_map_%j.out
#SBATCH --error=/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/output/logs/slurm/climtas_map_%j.err
#SBATCH --account=cil
#SBATCH --partition=amd
#SBATCH --cpus-per-task=1
#SBATCH --mem=48G
#SBATCH --time=01:00:00

# climtas 2099 map (CCSM4, RCP4.5) -> output/figures/climate_maps
# Usage: sbatch run_map_climtas_2099.sbatch

cd /project/cil/home_dirs/maiqi/repos/labor-code-release-2020/3_projection/2_extract_projections/climate_maps
/project/cil/home_dirs/maiqi/envs/r_env/bin/Rscript map_climtas_2099.R
