#!/bin/bash
#SBATCH --job-name=extract-clip-newsocio
#SBATCH --output=/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/output/logs/slurm/extract_clip_%j.out
#SBATCH --error=/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/output/logs/slurm/extract_clip_%j.err
#SBATCH --account=cil
#SBATCH --partition=amd
#SBATCH --cpus-per-task=1
#SBATCH --mem=32G
#SBATCH --time=12:00:00

# Extract new-socioeconomics high-risk worker share (clip) for Fig 5C/5D and Fig 7 panel 3
# Submit from anywhere: sbatch run_extract_clip.sbatch [new|old] [ir|popagg]

module load python
source activate /project/cil/home_dirs/rcc/envs/risingverse-py27

cd "/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/3_projection/2_extract_projections/covariate data"
bash extract_clip.sh "${1:-new}" "${2:-ir}"
