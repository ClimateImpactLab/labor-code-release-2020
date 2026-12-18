"""
Split the global worker disutility (% of global GDP) into the part from high-risk and from low-risk workers.

At the impact-region level the projection's total impact is
    rebased = clip * highriskimpacts + (1 - clip) * lowriskimpacts
(clip = share of high-risk workers; high/lowriskimpacts = impact per high-/low-risk worker), so
    high-risk contribution = clip * highriskimpacts,   low-risk contribution = (1 - clip) * lowriskimpacts
and they add up to the total. The -gdp-aggregated files aggregate each variable separately, so their
highriskimpacts / lowriskimpacts are NOT these contributions; this script builds them from the IR-level files.

Per MC draw (batch x GCM), for each adaptation scenario:
  1. IR-level contributions from <model>{-incadapt,-noadapt}.nc4 and the matching histclim file
     (histclim for fulladapt / incadapt, histclim-noadapt for noadapt, as in extract_mc.sh)
  2. global value = 0.00487 * sum(x * pop * gdppc_raw) / sum(pop * gdppc_raw), the gdp aggregation config
     (reproduces the -gdp-aggregated global value exactly)
  3. scenario minus histclim
Then the GCM-weighted mean across draws (weights as in quantiles.py).

Check: total = high + low is compared with the existing extraction SSP3-{rcp}_high_rebased_{adapt}-gdp-aggregated.csv.
Years: 2010-2099 only (the Fig 8 range). From 2010 on step 2 reproduces the -gdp-aggregated value exactly; before 2010
the aggregation weights follow a rule not replicated here, and some draws stop at 2099.

Usage: python extract_risk_contributions.py [rcp]   (default rcp45)
Output: .../extracted/<model>/risk_contributions/SSP3-{rcp}_high_risk_contributions-gdp-aggregated.csv
        (columns: year, adapt, total, highrisk, lowrisk; same sign/units as the extracted 'mean'; stops if it exists)
"""
import glob
import os
import sys
from multiprocessing import Pool

import numpy as np
import pandas as pd
import xarray as xr

RCP = sys.argv[1] if len(sys.argv) > 1 else "rcp45"
MODEL = "uninteracted_main_model_agnonag_27_28_41"
MC_ROOT = "/project/cil/gcp/outputs_newsocioeconomics/labor/montecarlo"
EXTRACTED = f"/project/cil/gcp/outputs_newsocioeconomics/labor/extracted/{MODEL}"
SOCIO = "/project/cil/gcp/outputs_newsocioeconomics/socioeconomics/1.0.0/ir_combined.zarr"
OUT = f"{EXTRACTED}/risk_contributions/SSP3-{RCP}_high_risk_contributions-gdp-aggregated.csv"
GDP_FACTOR = 0.00487  # from 3_aggregation/configs/montecarlo/.../gdp-batch*.yml
YEARS = np.arange(2010, 2100)  # Fig 8 range; every draw covers it

# scenario file suffix -> histclim file it is differenced against (same pairing as extract_mc.sh)
SCENARIOS = {
    "fulladapt": ("", "-histclim"),
    "incadapt": ("-incadapt", "-histclim"),
    "noadapt": ("-noadapt", "-histclim-noadapt"),
}

WEIGHTS = None  # (year, region) aggregation weights, set in main() and inherited by workers


def global_contributions(path):
    """Global total / high-risk / low-risk series (years,) for one IR-level file."""
    with xr.open_dataset(path) as ds:
        ds = ds.sel(year=YEARS)
        clip = ds["clip"].values
        high = ds["highriskimpacts"].values
        low = ds["lowriskimpacts"].values
        total = ds["rebased"].values
    parts = {"total": total, "highrisk": clip * high, "lowrisk": (1 - clip) * low}
    # same region mask for all three so high + low adds up to total
    mask = np.isfinite(total) & np.isfinite(WEIGHTS)
    w = np.where(mask, WEIGHTS, 0.0)
    denom = w.sum(axis=1)
    return {k: GDP_FACTOR * (np.where(mask, v, 0.0) * w).sum(axis=1) / denom for k, v in parts.items()}


def draw_diff(args):
    """Scenario minus histclim contributions for one draw directory."""
    d, scn_suffix, hist_suffix = args
    s = global_contributions(f"{d}/{MODEL}{scn_suffix}.nc4")
    h = global_contributions(f"{d}/{MODEL}{hist_suffix}.nc4")
    return d, {k: s[k] - h[k] for k in s}


def main():
    global WEIGHTS
    if os.path.exists(OUT):
        sys.exit(f"{OUT} already exists; not overwriting")

    dirs = sorted(glob.glob(f"{MC_ROOT}/batch*/{RCP}/*/high/SSP3"))
    print(f"{len(dirs)} draw directories for {RCP}")

    # region / year layout of the projection output, and the matching aggregation weights pop * gdppc_raw
    with xr.open_dataset(f"{dirs[0]}/{MODEL}.nc4") as ds:
        regions = [str(r) for r in ds["regions"].values]
    years = YEARS
    z = xr.open_zarr(SOCIO).sel(ssp="SSP3", model="OECD Env-Growth")
    w = (z["pop"] * z["gdppc_raw"]).sel(year=years).load().to_pandas()  # region x year
    WEIGHTS = w.reindex(index=regions).T.values  # year x region

    # GCM weights used by quantiles.py (same for every batch), read from the kernel-density valuescsv
    kd = pd.read_csv(glob.glob(f"{EXTRACTED}/kernel_density/SSP3-{RCP}_high_rebased_fulladapt-gdp-levels-*.csv")[0])
    gcm_w = kd.drop_duplicates("gcm").set_index("gcm")["weight"]

    rows = []
    with Pool(int(os.environ.get("SLURM_CPUS_PER_TASK", 4))) as pool:
        for scn, (scn_suffix, hist_suffix) in SCENARIOS.items():
            results = pool.map(draw_diff, [(d, scn_suffix, hist_suffix) for d in dirs])
            wts = np.array([gcm_w[d.split("/")[-3]] for d, _ in results])
            wts = wts / wts.sum()
            out = pd.DataFrame({"year": years, "adapt": scn})
            for k in ["total", "highrisk", "lowrisk"]:
                out[k] = np.sum([wt * r[k] for wt, (_, r) in zip(wts, results)], axis=0)
            rows.append(out)
            print(f"{scn}: done ({len(results)} draws)")
    table = pd.concat(rows, ignore_index=True)

    # check against the existing extraction of the total
    for scn in SCENARIOS:
        ext = pd.read_csv(f"{EXTRACTED}/{RCP}/high/SSP3/SSP3-{RCP}_high_rebased_{scn}-gdp-aggregated.csv",
                          usecols=["region", "year", "mean"])
        ext = ext[ext["region"].isna()].set_index("year")["mean"]
        mine = table[table.adapt == scn].set_index("year")
        diff = (mine["total"] - ext.reindex(mine.index)).abs().max()
        add = (mine["highrisk"] + mine["lowrisk"] - mine["total"]).abs().max()
        print(f"check {scn}: max |total - extracted mean| = {diff:.2e}; max |high + low - total| = {add:.2e}")

    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    table.to_csv(OUT, index=False)
    print(f"Saved: {OUT}")


if __name__ == "__main__":
    main()
