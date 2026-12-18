#!/bin/bash
#SBATCH --job-name=extract-labor-newsocio
#SBATCH --output=/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/output/logs/slurm/extract_%j.out
#SBATCH --error=/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/output/logs/slurm/extract_%j.err
#SBATCH --account=cil
#SBATCH --partition=amd
#SBATCH --cpus-per-task=4
#SBATCH --mem=64G
#SBATCH --time=36:00:00

# Extract new-socioeconomics MC results for Figures 6, 7, 8 (+ Appendix F.1, G.2):
#   extract_mc.sh -> IR-level and global quantiles; extract_kd.sh -> city kernel density inputs
# Submit from anywhere: sbatch run_extract_mc.sbatch

SHELL_DIR=/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/3_projection/2_extract_projections/extraction_shells

module load python
source activate /project/cil/home_dirs/rcc/envs/risingverse-py27

cd ${SHELL_DIR}
# bash extract_kd.sh  # kernel density inputs already extracted (Nov 24, job 63844074)
bash extract_mc.sh
