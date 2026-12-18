"""
Population time series, SSP3: new socioeconomics (ir_combined, annual) vs old (population-merged, 5-yearly).

Old series reproduces how the legacy aggregation used it: datastore/population.py fills the years between
5-year knots by holding the previous knot constant. Panels: global total + three example IRs.

Usage: python plot_pop_timeseries_new_vs_old.py
Output: output/figures/new_vs_old/SSP3_pop_timeseries_new_vs_old.png (stops if it already exists)
"""
import os
import sys

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
import xarray as xr

NEW = "/project/cil/gcp/outputs_newsocioeconomics/socioeconomics/1.0.0/ir_combined.zarr"
OLD = "/project/cil/gcp/social/baselines/population/merged/population-merged.SSP3.csv"
OUT = "/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/output/figures/new_vs_old/SSP3_pop_timeseries_new_vs_old.png"
YEARS = np.arange(2010, 2101)
IRS = {"NGA.25.510": "Lagos", "USA.14.608": "US IR", "CHN.3.19.93": "China IR"}


def old_pop():
    d = pd.read_csv(OLD, comment="#").pivot(index="year", columns="region", values="value")
    # same fill as legacy population.py: hold each 5-year knot until the next one
    return d.reindex(np.arange(d.index.min(), 2101)).ffill().loc[YEARS]


def new_pop():
    z = xr.open_zarr(NEW)["pop"].sel(ssp="SSP3", model="OECD Env-Growth", year=YEARS)
    return z.load().to_pandas().T if z.dims[0] == "region" else z.load().to_pandas()


def main():
    if os.path.exists(OUT):
        sys.exit(f"{OUT} already exists; not overwriting")
    old, new = old_pop(), new_pop()
    print("new frame:", new.shape, "old frame:", old.shape)

    series = [("Global", new.sum(axis=1) / 1e9, old.sum(axis=1) / 1e9, "billion")]
    for ir, name in IRS.items():
        series.append((f"{name} ({ir})", new[ir] / 1e6, old[ir] / 1e6, "million"))

    fig, axes = plt.subplots(2, 2, figsize=(11, 8))
    for ax, (title, n, o, unit) in zip(axes.flat, series):
        ax.plot(YEARS, n, color="#1f77b4", lw=1.8, label="New (ir_combined, annual)")
        ax.step(YEARS, o, where="post", color="#d62728", lw=1.8, label="Old (merged, held constant)")
        ax.set_title(title, fontsize=12)
        ax.set_ylabel(f"Population ({unit})")
        ax.grid(alpha=0.3)
    axes.flat[0].legend(frameon=False, fontsize=9)
    fig.suptitle("SSP3 population, new vs old socioeconomics", fontsize=14)
    fig.tight_layout()
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    fig.savefig(OUT, dpi=200)
    print(f"Saved: {OUT}")


if __name__ == "__main__":
    main()
