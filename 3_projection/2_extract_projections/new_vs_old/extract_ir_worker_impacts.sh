#!/bin/bash
# IR-level MC mean of the per-worker impacts (highriskimpacts, lowriskimpacts), fulladapt, 2050 & 2099,
# for the new-socioeconomics run and the old impacts-woodwork run, to check whether the per-worker responses
# agree between the two runs (they differ draw by draw because the runs used different csvv seeds).
# Levels, nothing subtracted. The per-worker impacts are identical across adaptation scenarios, so fulladapt only.
# All 8 extractions run in parallel; existing outputs are skipped, never overwritten.
# Run with run_extract_ir_worker_impacts.sbatch

script=/project/cil/home_dirs/maiqi/repos/prospectus-tools/gcp/extract/quantiles.py
config_dir=/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/3_projection/2_extract_projections/new_vs_old
output=/project/cil/gcp/outputs_newsocioeconomics/labor/extracted/uninteracted_main_model_agnonag_27_28_41/ir_worker_impacts
logdir=/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/output/logs/extraction
basename=uninteracted_main_model_agnonag_27_28_41
ssp=SSP3
iam=high
scn=fulladapt

mkdir -p ${logdir}

for data in new old ; do
    for rcp in rcp45 rcp85 ; do
        for v in highriskimpacts lowriskimpacts ; do
            out=${output}/${data}/${rcp}/${iam}/${ssp}
            target=${out}/${ssp}-${rcp}_${iam}_${v}_${scn}.csv
            if [ -e "${target}" ] ; then
                echo "SKIP: ${target} already exists; not overwriting"
                continue
            fi
            mkdir -p ${out}
            log=${logdir}/extract_irworker_${data}_${ssp}-${rcp}_${iam}_${v}_${scn}.log
            python ${script} ${config_dir}/extract_ir_worker_impacts_${data}.yml --column=${v} --only-rcp=${rcp} --only-iam=${iam} --only-ssp=${ssp} --output-dir=${out} --suffix=_${iam}_${v}_${scn} ${basename} > ${log} 2>&1 &
        done
    done
done

wait
echo "done"
