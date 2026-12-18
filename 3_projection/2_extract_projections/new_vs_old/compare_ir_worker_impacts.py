"""
Step 2 of the new vs old welfare-loss decomposition: do the per-worker responses agree between the runs?

The two MC runs used different csvv seeds, so individual draws are not comparable; MC means should agree
up to sampling noise if only the socioeconomics changed. For each RCP, year (2050, 2099) and worker type
this compares the IR-level MC means of highriskimpacts / lowriskimpacts (new vs old run) and puts the
differences next to the change in the high-risk share (clip), the channel the income update works through:
  - correlation and median / p5 / p95 of new - old across IRs
  - GDP-weighted (pop * gdppc_raw, new socioeconomics) global means, as in the -gdp-aggregated files
  - midpoint split of the IR-level change in the scenario impact (levels, histclim not subtracted):
        d_loss = d_clip * (h_bar - l_bar)                       <- workforce composition (income update)
               + clip_bar * d_h + (1 - clip_bar) * d_l          <- per-worker responses (seed / sampling noise)
    aggregated with the same GDP weights, so the two parts add up exactly to the weighted d_loss

Usage: python compare_ir_worker_impacts.py
Output: output/tables/new_vs_old/ir_worker_impacts_new_vs_old.csv (stops if it already exists)
"""
import os
import sys

import numpy as np
import pandas as pd
import xarray as xr

MODEL = "uninteracted_main_model_agnonag_27_28_41"
EXTRACTED = f"/project/cil/gcp/outputs_newsocioeconomics/labor/extracted/{MODEL}"
SOCIO = "/project/cil/gcp/outputs_newsocioeconomics/socioeconomics/1.0.0/ir_combined.zarr"
OUT = "/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/output/tables/new_vs_old/ir_worker_impacts_new_vs_old.csv"
YEARS = [2050, 2099]
# clip was extracted for 2015 / 2020 / 2099 only, so the composition split is done for 2099
CLIP_YEARS = [2099]
GDP_FACTOR = 0.00487  # % of GDP, as in the gdp aggregation config


def read_mean(path, year):
    d = pd.read_csv(path, usecols=["region", "year", "mean"])
    return d[d["year"] == year].set_index("region")["mean"]


def worker(data, rcp, var, year):
    return read_mean(f"{EXTRACTED}/ir_worker_impacts/{data}/{rcp}/high/SSP3/SSP3-{rcp}_high_{var}_fulladapt.csv", year)


def clip(data, rcp, year):
    clipdir = "extracted_clip" if data == "new" else "extracted_clip_oldsocio"
    return read_mean(f"{EXTRACTED}/{clipdir}/{rcp}/high/SSP3/SSP3-{rcp}_high_clip_fulladapt.csv", year)


def main():
    if os.path.exists(OUT):
        sys.exit(f"{OUT} already exists; not overwriting")

    z = xr.open_zarr(SOCIO).sel(ssp="SSP3", model="OECD Env-Growth")
    rows = []
    for rcp in ["rcp45", "rcp85"]:
        for year in YEARS:
            w = (z["pop"] * z["gdppc_raw"]).sel(year=year).load().to_pandas()
            d = pd.DataFrame({f"{v}_{k}": worker(k, rcp, v, year)
                              for v in ["highriskimpacts", "lowriskimpacts"] for k in ["new", "old"]}).join(w.rename("w"))
            for v in ["highriskimpacts", "lowriskimpacts"]:
                s = d[[f"{v}_new", f"{v}_old", "w"]].dropna()
                diff = s[f"{v}_new"] - s[f"{v}_old"]
                wm = lambda x: GDP_FACTOR * 100 * np.average(x, weights=s["w"])  # % of global GDP
                rows.append({"rcp": rcp, "year": year, "variable": v, "n_IR": len(s),
                             "corr": s[f"{v}_new"].corr(s[f"{v}_old"]),
                             "diff_median": diff.median(), "diff_p5": diff.quantile(.05), "diff_p95": diff.quantile(.95),
                             "global_new_pctGDP": wm(s[f"{v}_new"]), "global_old_pctGDP": wm(s[f"{v}_old"])})

            if year in CLIP_YEARS:
                c = d.join(clip("new", rcp, year).rename("clip_new")).join(clip("old", rcp, year).rename("clip_old")).dropna()
                h_bar = (c.highriskimpacts_new + c.highriskimpacts_old) / 2
                l_bar = (c.lowriskimpacts_new + c.lowriskimpacts_old) / 2
                c_bar = (c.clip_new + c.clip_old) / 2
                composition = (c.clip_new - c.clip_old) * (h_bar - l_bar)
                responses = c_bar * (c.highriskimpacts_new - c.highriskimpacts_old) + (1 - c_bar) * (c.lowriskimpacts_new - c.lowriskimpacts_old)
                total = (c.clip_new * c.highriskimpacts_new + (1 - c.clip_new) * c.lowriskimpacts_new) \
                    - (c.clip_old * c.highriskimpacts_old + (1 - c.clip_old) * c.lowriskimpacts_old)
                wm = lambda x: GDP_FACTOR * 100 * np.average(x, weights=c["w"])
                rows.append({"rcp": rcp, "year": year, "variable": "split of scenario impact (fulladapt, levels)", "n_IR": len(c),
                             "d_total_pctGDP": wm(total), "d_composition_pctGDP": wm(composition),
                             "d_responses_pctGDP": wm(responses),
                             "check_parts_sum_minus_total": wm(composition + responses - total)})

    table = pd.DataFrame(rows)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    table.to_csv(OUT, index=False)
    with pd.option_context("display.width", 250, "display.max_columns", 20):
        print(table.round(4).to_string(index=False))
    print(f"Saved: {OUT}")


if __name__ == "__main__":
    main()
