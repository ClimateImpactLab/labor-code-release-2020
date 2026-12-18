#!/bin/bash
# This bash script is a wrapper that calls quantiles.py.
# Extracts new-socioeconomics MC results for Figures 6, 7, 8 (and Appendix F.1, G.2).
# In command line, run:
#   1. module load python
#   2. source activate /project/cil/home_dirs/rcc/envs/risingverse-py27
#   3. bash extract_mc.sh
# or submit run_extract_mc.sbatch

show_output="FALSE" # if FALSE parallelizes using run_bg below, logs go to ${logdir}

# env VARLIST / SUFFIXES override the defaults, e.g. VARLIST="highriskimpacts lowriskimpacts" SUFFIXES="-gdp-aggregated"
varlist=( ${VARLIST:-rebased} ) # rebased highriskimpacts lowriskimpacts clip
ssplist=( SSP3 ) # SSP2 SSP3 SSP4
rcplist=( rcp85 rcp45 ) # rcp45 rcp85
iamlist=( high ) # low high
scnlist=( fulladapt incadapt noadapt ) # noadapt incadapt fulladapt
# "" = IR-level minutes (Fig 6A, F.1C); -gdp-levels = IR-level % GDP (Fig 6B, 7, F.1D);
# -gdp-aggregated = global % GDP (Fig 8, G.2)
if [ -n "${SUFFIXES+x}" ]; then read -ra suffix_list <<< "${SUFFIXES}"; else suffix_list=( "" "-gdp-levels" "-gdp-aggregated" ); fi
processes=4 #set number of processes so that extraction will not use more than this

# quantiles.py and extraction config locations
script=/project/cil/home_dirs/maiqi/repos/prospectus-tools/gcp/extract/quantiles.py
# env MC_CONFIG / OUT_MODEL_DIR switch to another MC run, e.g. the old one: extract_mc_old.yml + <model>_oldsocio
config=${MC_CONFIG:-/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/3_projection/2_extract_projections/extraction_configs/extract_mc.yml}
# outside montecarlo/: histclim-noadapt and aggregation treat every subdir there as a batch
output=/project/cil/gcp/outputs_newsocioeconomics/labor/extracted
logdir=/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/output/logs/extraction

# define basename (no quotations)
basename=uninteracted_main_model_agnonag_27_28_41

#declaring some more arrays to fill information
declare -A ADAPTS #adaptation scenario suffix in the netcdf.

ADAPTS[fulladapt]=''
ADAPTS[noadapt]=-noadapt
ADAPTS[incadapt]=-incadapt
ADAPTS[histclim]=-histclim

mkdir -p ${logdir}

# Run in background
run_bg() {
  "$@" &
  while [ "$(jobs -rp | wc -l)" -ge "$processes" ]; do
    sleep 1
  done
}

for rcp in "${rcplist[@]}" ; do
    for iam in "${iamlist[@]}" ; do
        for ssp in "${ssplist[@]}" ; do
            for v in "${varlist[@]}" ; do
                for scn in "${scnlist[@]}" ; do
                    for suffix_aggregated in "${suffix_list[@]}" ; do

                        # IR-level minutes are only plotted for fulladapt
                        if [ "${suffix_aggregated}" == "" ] && [ "${scn}" != "fulladapt" ] ; then
                            continue
                        fi

                        # same rcp/iam/ssp layout the 4_post_projection plotting functions read
                        out=${output}/${OUT_MODEL_DIR:-${basename}}/${rcp}/${iam}/${ssp}
                        if [ -e "${out}/${ssp}-${rcp}_${iam}_${v}_${scn}${suffix_aggregated}.csv" ] ; then
                            echo "SKIP: ${ssp}-${rcp}_${iam}_${v}_${scn}${suffix_aggregated}.csv already exists; not overwriting"
                            continue
                        fi
                        mkdir -p ${out}

                        if [ "${scn}" != "noadapt" ] && [ "${scn}" != "histclim" ] && [ "${v}" != "clip" ] ; then
                            # subtract histclim only if scn isn't “noadapt” or “histclim”
                            file="${basename}${ADAPTS[${scn}]}${suffix_aggregated} -${basename}-histclim${suffix_aggregated}"
                        else
                            file="${basename}${ADAPTS[${scn}]}${suffix_aggregated} -${basename}-histclim-noadapt${suffix_aggregated}"
                        fi

                        log=${logdir}/extract_${OUT_MODEL_DIR:-${basename}}_${ssp}-${rcp}_${iam}_${v}_${scn}${suffix_aggregated}.log
                        if [ "$show_output" == "FALSE" ] ; then
                            run_bg python ${script} ${config} --column=${v} --only-rcp=${rcp} --only-iam=${iam} --only-ssp=${ssp} --output-dir=${out} --suffix=_${iam}_${v}_${scn}${suffix_aggregated}  ${file} > ${log} 2>&1
                        else
                            python ${script} ${config} --column=${v} --only-rcp=${rcp} --only-iam=${iam} --only-ssp=${ssp} --output-dir=${out} --suffix=_${iam}_${v}_${scn}${suffix_aggregated}  ${file}
                        fi
                    done
                done
            done
        done
    done
done

wait
