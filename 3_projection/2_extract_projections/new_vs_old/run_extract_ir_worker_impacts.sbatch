#!/bin/bash
#SBATCH --job-name=irworker-extract
#SBATCH --output=/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/output/logs/slurm/irworker_extract_%j.out
#SBATCH --error=/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/output/logs/slurm/irworker_extract_%j.err
#SBATCH --account=cil
#SBATCH --partition=amd
#SBATCH --cpus-per-task=8
#SBATCH --mem=128G
#SBATCH --time=04:00:00

# IR-level per-worker impacts, new vs old run (8 extractions in parallel, one CPU each)
# Submit from anywhere: sbatch run_extract_ir_worker_impacts.sbatch

module load python
source activate /project/cil/home_dirs/rcc/envs/risingverse-py27
cd /project/cil/home_dirs/maiqi/repos/labor-code-release-2020/3_projection/2_extract_projections/new_vs_old
bash extract_ir_worker_impacts.sh
