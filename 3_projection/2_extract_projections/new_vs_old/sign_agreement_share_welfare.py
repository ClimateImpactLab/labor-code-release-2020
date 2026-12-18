"""
Sign agreement between the new - old change in high-risk worker share and in welfare loss, by IR.

For each RCP and adaptation scenario (fulladapt, incadapt, noadapt), 2099, SSP3 / high:
  d_share   = clip_new - clip_old                                   (share of high-risk workers, pp)
  d_welfare = (-100 * mean_new) - (-100 * mean_old) of -gdp-levels  (welfare loss, % of GDP; + = larger loss)
and the share of IRs where the two changes have the same sign, split into both negative / both positive.

Usage: python -I sign_agreement_share_welfare.py
Output: output/tables/new_vs_old/sign_agreement_share_welfare_2099.csv (stops if it already exists)
"""
import os
import sys

import numpy as np
import pandas as pd

MODEL = "uninteracted_main_model_agnonag_27_28_41"
YEAR = 2099
RCPS = ["rcp85", "rcp45"]
SCENARIOS = ["fulladapt", "incadapt", "noadapt"]

NEW = f"/project/cil/gcp/outputs_newsocioeconomics/labor/extracted/{MODEL}"
OLD = f"/project/cil/gcp/outputs/labor/impacts-woodwork/montecarlo/extracted/{MODEL}"
POP = "/project/cil/battuta_shares/gcp/estimation/labor/code_release_int_data/projection_outputs/covariates_new/pop_gdppc_2015_2099.csv"
OUT = "/project/cil/home_dirs/maiqi/repos/labor-code-release-2020/output/tables/new_vs_old/sign_agreement_share_welfare_2099.csv"


def read_year(path, col="mean"):
    df = pd.read_csv(path, usecols=["region", "year", col])
    return df[df["year"] == YEAR].set_index("region")[col]


def clip_path(root_dir, rcp, scn):
    return f"{root_dir}/{rcp}/high/SSP3/SSP3-{rcp}_high_clip_{scn}.csv"


def welfare_path(root, rcp, scn):
    return f"{root}/{rcp}/high/SSP3/SSP3-{rcp}_high_rebased_{scn}-gdp-levels.csv"


def main():
    if os.path.exists(OUT):
        sys.exit(f"{OUT} already exists; not overwriting")

    # 2099 population (new socioeconomics) for the population-weighted columns
    pop = pd.read_csv(POP)
    pop = pop[pop["year"] == YEAR].set_index("region")["pop"]

    rows = []
    for rcp in RCPS:
        for scn in SCENARIOS:
            # old fulladapt clip is the existing impacts-woodwork extraction; the rest were re-extracted by extract_clip.sh old
            old_clip_dir = f"{OLD}/extracted_clip" if scn == "fulladapt" else f"{NEW}/extracted_clip_oldsocio"
            d = pd.DataFrame({
                "share_new": read_year(clip_path(f"{NEW}/extracted_clip", rcp, scn)),
                "share_old": read_year(clip_path(old_clip_dir, rcp, scn)),
                "loss_new": -100 * read_year(welfare_path(NEW, rcp, scn)),
                "loss_old": -100 * read_year(welfare_path(OLD, rcp, scn)),
            }).join(pop.rename("pop"))
            # IRs with all four values (drops IRs without GDP, where % GDP is undefined)
            d = d.dropna(subset=["share_new", "share_old", "loss_new", "loss_old"])

            s = np.sign(d["share_new"] - d["share_old"])
            w = np.sign(d["loss_new"] - d["loss_old"])
            groups = {
                "same_sign": (s == w) & (s != 0),
                "both_negative": (s < 0) & (w < 0),
                "both_positive": (s > 0) & (w > 0),
                "opposite_sign": (s * w) < 0,
                "any_zero": (s == 0) | (w == 0),
            }
            row = {"rcp": rcp, "adapt": scn, "n_IR": len(d)}
            for name, mask in groups.items():
                row[f"{name}_pct_IR"] = 100 * mask.mean()
            p = d["pop"].fillna(0)
            for name, mask in groups.items():
                row[f"{name}_pct_pop"] = 100 * p[mask].sum() / p.sum()
            rows.append(row)

    table = pd.DataFrame(rows)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    table.to_csv(OUT, index=False)
    print(table.round(1).to_string(index=False))
    print(f"Saved: {OUT}")


if __name__ == "__main__":
    main()
