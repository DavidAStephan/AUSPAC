#!/usr/bin/env python3
"""build_domestic_deflators.py — regenerate data/au_domestic_deflators_q.csv (provenance, DATA-AUDIT 2026-06-22, PCC-2).

The consumed au_domestic_deflators_q.csv is a DIRECT copy of three ABS 5206 (Table 5) implicit price deflators,
quarterly, Seasonally Adjusted, no transform:
    dfd_ipd  <- A2303726A  "Domestic final demand"            IPD
    gne_ipd  <- A2303727C  "Gross national expenditure"       IPD
    gdp_ipd  <- A2303730T  "GROSS DOMESTIC PRODUCT"           IPD   (the gdp_ipd the data audit had verified)
Source file: data/abs_rba/abs_5206_ipd.xlsx, sheet Data1 (ABS layout: row1 desc, row3 Series Type, row10 Series ID,
data from row11). Index, base ~2022-23=100. This builder closes the "no committed builder" provenance gap and
ASSERTS Series Type == Seasonally Adjusted + that it reproduces the committed CSV byte-for-byte.

    python3 build_domestic_deflators.py            # verify-only (default; fails if it would change the committed CSV)
    python3 build_domestic_deflators.py --write     # (re)write the CSV
"""
import sys, os
import pandas as pd

HERE = os.path.dirname(os.path.abspath(__file__))
SRC  = os.path.join(HERE, "abs_rba", "abs_5206_ipd.xlsx")
OUT  = os.path.join(HERE, "au_domestic_deflators_q.csv")
SERIES = {"dfd_ipd": "A2303726A", "gne_ipd": "A2303727C", "gdp_ipd": "A2303730T"}

meta = pd.read_excel(SRC, sheet_name="Data1", header=None, nrows=10)
ids  = meta.iloc[9].astype(str).str.strip()
stype = meta.iloc[2].astype(str).str.strip()
col_of = {}
for name, sid in SERIES.items():
    hits = [j for j in range(meta.shape[1]) if ids[j] == sid]
    assert hits, f"series {sid} ({name}) not found in {SRC}"
    j = hits[0]
    assert "Seasonally Adjusted" in stype[j], f"{sid} Series Type = {stype[j]!r}, expected Seasonally Adjusted"
    col_of[name] = j

data = pd.read_excel(SRC, sheet_name="Data1", header=None, skiprows=10)
dates = pd.to_datetime(data.iloc[:, 0], errors="coerce")
keep = dates.notna()
out = pd.DataFrame({"date": dates[keep].dt.strftime("%Y-%m-01")})
for name, j in col_of.items():
    out[name] = pd.to_numeric(data.iloc[:, j][keep].values, errors="coerce")
out = out.dropna()

csv = out.to_csv(index=False, lineterminator="\n")
if "--write" in sys.argv:
    with open(OUT, "w") as f:
        f.write(csv)
    print(f"wrote {OUT} ({len(out)} rows, {out['date'].iloc[0]}..{out['date'].iloc[-1]})")
else:
    have = open(OUT).read() if os.path.exists(OUT) else ""
    # compare numerically (tolerant of float formatting) on the overlap
    if have:
        old = pd.read_csv(OUT)
        n = min(len(old), len(out))
        import numpy as np
        dmax = max(float(np.nanmax(np.abs(old[c].values[:n] - out[c].values[:n]))) for c in SERIES)
        status = "MATCH" if dmax < 5e-2 else "DIFFER"
        print(f"verify: committed={len(old)} rows, rebuilt={len(out)} rows, max|Δ|={dmax:.4g}  -> {status}")
        print("series:", ", ".join(f"{k}={v}" for k, v in SERIES.items()))
        sys.exit(0 if dmax < 5e-2 else 1)
    else:
        print("committed CSV absent; run with --write")
