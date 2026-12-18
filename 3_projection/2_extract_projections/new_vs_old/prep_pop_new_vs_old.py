"""
IR-level SSP3 population in 2050 and 2099, new socioeconomics vs old, for map_pop_new_vs_old.R.

New: ir_combined.zarr (OECD Env-Growth), annual.
Old: population-merged.SSP3.csv, 5-yearly; filled the way the legacy aggregation did (hold the previous
knot constant), so old 2099 = the 2095 knot -- the value the old runs actually used.

Usage: python prep_pop_new_vs_old.py
Output: output/tables/new_vs_old/pop_new_old_2050_2099.csv (stops if it already exists)
"""
import os
import sys

import numpy as np
import pandas as pd
import xarray as xr

NEW = "/project/cil/gcp/outputs_newsocioeconomics/socioeconomics/1.0.0/ir_combined.zarr"
OLD = "/project/cil/gcp/social/baselines/population/merged/population-merged.SSP3.csv"
OUT = "/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/output/tables/new_vs_old/pop_new_old_2050_2099.csv"
YEARS = [2050, 2099]


def main():
    if os.path.exists(OUT):
        sys.exit(f"{OUT} already exists; not overwriting")

    old = pd.read_csv(OLD, comment="#").pivot(index="year", columns="region", values="value")
    # legacy population.py fill: hold each 5-year knot until the next one
    old = old.reindex(np.arange(old.index.min(), 2101)).ffill().loc[YEARS]
    old = old.stack().rename("pop_old").reset_index().rename(columns={"level_0": "year"})

    z = xr.open_zarr(NEW)["pop"].sel(ssp="SSP3", model="OECD Env-Growth", year=YEARS).load()
    new = z.to_dataframe(name="pop_new").reset_index()[["region", "year", "pop_new"]]

    # outer join so IRs present in only one dataset stay visible (NA = grey on the map)
    d = new.merge(old, on=["region", "year"], how="outer")
    for y in YEARS:
        s = d[d.year == y]
        print(f"{y}: IRs new={s.pop_new.notna().sum()} old={s.pop_old.notna().sum()} both={s.dropna().shape[0]}; "
              f"global new={s.pop_new.sum()/1e9:.2f}bn old={s.pop_old.sum()/1e9:.2f}bn")
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    d.to_csv(OUT, index=False)
    print(f"Saved: {OUT}")


if __name__ == "__main__":
    main()
