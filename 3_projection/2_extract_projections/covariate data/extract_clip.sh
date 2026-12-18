#!/bin/bash
# This bash script is a wrapper that calls quantiles.py.
# Extracts the projected share of high-risk (ag) workers ("clip") from an MC run,
# for Fig 5C/5D maps, the Fig 7 ag-share deciles (via join_decile_covariates.R) and new vs old comparisons.
# Levels, not changes: unlike extract_mc.sh, nothing is subtracted (no histclim).
# Usage: bash extract_clip.sh [new|old] [ir|popagg]
#   new (default): new-socioeconomics MC run -> .../extracted/<model>/extracted_clip
#   old:           impacts-woodwork MC run   -> .../extracted/<model>/extracted_clip_oldsocio
#   ir (default):  IR-level share, years 2015 / 2020 / 2099 (extract_clip.yml)
#   popagg:        population-weighted share from the -pop-aggregated files, every year
#                  (extract_clip_popagg.yml for new, extract_clip_popagg_old.yml for old)
# In command line, run:
#   1. module load python
#   2. source activate /project/cil/home_dirs/rcc/envs/risingverse-py27
#   3. bash extract_clip.sh [new|old]
# or submit run_extract_clip.sbatch [new|old]

DATA=${1:-new}
LEVEL=${2:-ir}

ssplist=( SSP3 ) # SSP2 SSP3 SSP4
rcplist=( rcp85 rcp45 ) # rcp45 rcp85
iamlist=( high ) # low high
scnlist=( fulladapt incadapt noadapt ) # noadapt incadapt fulladapt

#declaring some more arrays to fill information
declare -A ADAPTS #adaptation scenario suffix in the netcdf.
ADAPTS[fulladapt]=''
ADAPTS[noadapt]=-noadapt
ADAPTS[incadapt]=-incadapt

# quantiles.py and extraction config locations
script=/project/cil/home_dirs/maiqi/repos/prospectus-tools/gcp/extract/quantiles.py
config_dir="/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/3_projection/2_extract_projections/covariate data"
output=/project/cil/gcp/outputs_newsocioeconomics/labor/extracted
logdir=/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/output/logs/extraction

# define basename (no quotations)
basename=uninteracted_main_model_agnonag_27_28_41

if [ "$DATA" == "new" ]; then
    config="${config_dir}/extract_clip.yml"
    clipdir=extracted_clip
elif [ "$DATA" == "old" ]; then
    config="${config_dir}/extract_clip_old.yml"
    # old-run re-extraction kept in our own folder, not in the impacts-woodwork tree
    clipdir=extracted_clip_oldsocio
else
    echo "ERROR: unknown data '${DATA}', use new or old"
    exit 1
fi

if [ "$LEVEL" == "popagg" ]; then
    if [ "$DATA" == "new" ]; then
        config="${config_dir}/extract_clip_popagg.yml"
    else
        config="${config_dir}/extract_clip_popagg_old.yml"
    fi
    agg_suffix=-pop-aggregated
elif [ "$LEVEL" == "ir" ]; then
    agg_suffix=""
else
    echo "ERROR: unknown level '${LEVEL}', use ir or popagg"
    exit 1
fi

mkdir -p ${logdir}

for rcp in "${rcplist[@]}" ; do
    for iam in "${iamlist[@]}" ; do
        for ssp in "${ssplist[@]}" ; do
            for scn in "${scnlist[@]}" ; do

                # same extracted_clip/rcp/iam/ssp layout as the old impacts-woodwork extraction
                out=${output}/${basename}/${clipdir}/${rcp}/${iam}/${ssp}
                target=${out}/${ssp}-${rcp}_${iam}_clip_${scn}${agg_suffix}.csv
                if [ -e "${target}" ] ; then
                    echo "SKIP: ${target} already exists; not overwriting"
                    continue
                fi
                mkdir -p ${out}

                log=${logdir}/extract_${DATA}_${ssp}-${rcp}_${iam}_clip_${scn}${agg_suffix}.log
                python ${script} "${config}" --column=clip --only-rcp=${rcp} --only-iam=${iam} --only-ssp=${ssp} --output-dir=${out} --suffix=_${iam}_clip_${scn}${agg_suffix} ${basename}${ADAPTS[${scn}]}${agg_suffix} > ${log} 2>&1
            done
        done
    done
done
