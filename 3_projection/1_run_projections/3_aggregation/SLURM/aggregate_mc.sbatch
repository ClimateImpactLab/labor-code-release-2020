#!/bin/bash
#SBATCH --job-name=aggr-labor-newsocio
#SBATCH --output=/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/output/logs/slurm/aggr_%A_%a.out
#SBATCH --error=/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/output/logs/slurm/aggr_%A_%a.err
#SBATCH --account=cil
#SBATCH --partition=caslake
#SBATCH --cpus-per-task=1
# new socioeconomics CSVs are ~600MB each; 1G caused OOM, pop peaks at ~2.8G; wage loads population and income (peak ~4.3G); gdp peaks >7.6G (use 16G); gdppc uses income only
#SBATCH --mem=8G
#SBATCH --time=36:00:00
#SBATCH --array=0-989

# ==== DEFINE CONFIGS ==== #
PARENT_DIR="/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/3_projection/1_run_projections/3_aggregation/configs/montecarlo/uninteracted_main_model"

# aggregation type to run: wage, pop, gdp, or gdppc (one sbatch per type)
INFIX="gdppc"

CONFIG_FILES=()
for b in $(seq 0 14); do
  CONFIG_FILES+=("${INFIX}-batch${b}.yml")
done

SET_SIZE=${#CONFIG_FILES[@]}

# pick which config file for this task
CONFIG="${PARENT_DIR}/${CONFIG_FILES[$(( SLURM_ARRAY_TASK_ID % SET_SIZE ))]}"

# ==== STAGGERING VIA SLEEP ==== #
INTERVAL=10    # seconds between each batch of 15
group_index=$(( SLURM_ARRAY_TASK_ID / SET_SIZE ))
sleep_time=$(( group_index * INTERVAL ))

echo "Task ${SLURM_ARRAY_TASK_ID} sleeping for ${sleep_time}s" >&2
sleep $sleep_time

# ==== LOAD ENV + GO TO WORK DIR ==== #

module load python
source activate /project/cil/home_dirs/rcc/envs/impact-env
# must be maiqi's impact-calculations: only this version reads socioeconomic_data_dir for weights
cd /project/cil/home_dirs/maiqi/repos/impact-calculations

# ==== RUN ====
./aggregate.sh "$CONFIG"
