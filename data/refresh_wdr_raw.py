#!/usr/bin/env python3
"""refresh_wdr_raw.py -- rebuild the world-demand observable's raw cache from the ORIGINAL PUBLISHERS (2026-09-29).

WHY. data/build_wdr_observable.py reads nine partner legs by their FRED names (fred_<ID>.csv in its raw cache). FRED's CSV endpoint
is blocked to scripted downloads from this machine (fred.stlouisfed.org refuses the connection; the API needs a key). FRED only
re-publishes these series, so this script fetches them from the publishers FRED mirrors and writes them under the SAME file names,
in FRED's CSV format, so the builder runs unchanged:

  fred_NAEXKP07<CC>Q657S.csv  <- OECD QNA  (OECD.SDD.NAD, DSD_NAMAIN1@DF_QNA_EXPENDITURE_GROWTH_OECD), Q.Y.<area>...P7......G1:
                                 imports of goods and services, chain-linked volume, % change on previous period, SA+CA
  fred_XTIMVA01CNQ667S.csv    <- OECD IMTS (OECD.SDD.TPS, DSD_IMTS@DF_IMTS), CHN.W.M.C.Q.USD_EXC.Y.N: China goods imports, USD, SA
  fred_IMPGSC1.csv            <- BEA NIPA flat file NipaDataQ.txt, series A021RX (real imports of goods and services, chained
                                 dollars, millions -> billions as FRED publishes)
  fred_IR.csv, abs_merch_exp.csv, wits_*.xml  <- copied unchanged from the previous cache (IR already covers the quarter needed;
                                 the export-share weights use calendar years up to t-1)

VALIDATION, printed for every refreshed leg: the overlap with the previous cache -- quarters compared, how many agree to 1e-3, and the
first quarter that differs. Measured 2026-09-29 against the 2026-08-08 cache: Korea and the UK agree over their whole history (the
same series); the others agree over long early stretches and differ from a revision point on, the signature of vintage revisions,
not of a different series. The script takes the publisher's CURRENT vintage for the whole history (a vintage update), it does not
splice one new quarter onto the old vintage.

USAGE  python3 data/refresh_wdr_raw.py <previous_raw_dir> <new_raw_dir>
       then: WDR_RAW=<new_raw_dir> python3 data/build_wdr_observable.py --write-observable
"""
import csv, io, os, shutil, subprocess, sys
from collections import OrderedDict

UA = ["-A", "Mozilla/5.0"]
OECD = "https://sdmx.oecd.org/public/rest/data"
PARTNERS = OrderedDict([("JPN", "JP"), ("KOR", "KR"), ("IND", "IN"), ("NZL", "NZ"), ("GBR", "GB"), ("DEU", "DE"), ("IDN", "ID")])


def curl(url, timeout=300):
    r = subprocess.run(["curl", "-s", "--max-time", str(timeout)] + UA + [url], capture_output=True, text=True)
    if r.returncode != 0 or not r.stdout:
        raise RuntimeError(f"fetch failed ({r.returncode}): {url}")
    return r.stdout


def q_to_date(p):                      # '2026-Q2' -> '2026-04-01'
    y, q = p.split("-Q")
    return f"{y}-{3 * (int(q) - 1) + 1:02d}-01"


def write_fred(path, series_id, rows):
    with open(path, "w", newline="") as f:
        f.write(f"observation_date,{series_id}\n")
        for d, v in rows:
            f.write(f"{d},{v}\n")


def read_fred(path):
    out = {}
    if not os.path.exists(path):
        return out
    for line in open(path).read().strip().splitlines()[1:]:
        d, v = line.split(",")[:2]
        try:
            out[d] = float(v)
        except ValueError:
            pass
    return out


def compare(label, old, new, rel=False):
    common = sorted(set(old) & set(new))
    if not common:
        print(f"  {label:26s} no overlap with the previous cache"); return
    diff = [(d, abs(new[d] / old[d] - 1) if rel else abs(new[d] - old[d])) for d in common]
    agree = [d for d, x in diff if x < 1e-3]
    first = next((d for d, x in diff if x >= 1e-3), None)
    print(f"  {label:26s} overlap {len(common):3d} ({common[0]}..{common[-1]}) | agree {len(agree):3d} | first differing {first} "
          f"| new last {max(new)} = {new[max(new)]:.6g}")


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    old_dir, new_dir = sys.argv[1], sys.argv[2]
    os.makedirs(new_dir, exist_ok=True)
    print("refresh_wdr_raw: previous cache", old_dir, "-> new cache", new_dir)
    # --- seven OECD QNA import-volume growth legs
    areas = "+".join(PARTNERS)
    txt = curl(f"{OECD}/OECD.SDD.NAD,DSD_NAMAIN1@DF_QNA_EXPENDITURE_GROWTH_OECD,/Q.Y.{areas}...P7......G1.?startPeriod=1960-Q1&format=csvfile")
    rows = list(csv.DictReader(io.StringIO(txt)))
    for area, cc in PARTNERS.items():
        sid = f"NAEXKP07{cc}Q657S"
        ser = sorted((q_to_date(r["TIME_PERIOD"]), float(r["OBS_VALUE"])) for r in rows
                     if r["REF_AREA"] == area and r["PRICE_BASE"] == "L" and r["OBS_VALUE"] not in ("", "NaN"))
        write_fred(os.path.join(new_dir, f"fred_{sid}.csv"), sid, ser)
        compare(sid, read_fred(os.path.join(old_dir, f"fred_{sid}.csv")), dict(ser))
    # --- China goods imports, USD, SA (OECD IMTS)
    txt = curl(f"{OECD}/OECD.SDD.TPS,DSD_IMTS@DF_IMTS,/CHN.W.M.C.Q.USD_EXC.Y.N?startPeriod=1990-Q1&format=csvfile")
    rows = list(csv.DictReader(io.StringIO(txt)))
    ser = sorted((q_to_date(r["TIME_PERIOD"]), float(r["OBS_VALUE"]) * 10 ** int(r.get("UNIT_MULT") or 0)) for r in rows
                 if r["OBS_VALUE"] not in ("", "NaN"))
    write_fred(os.path.join(new_dir, "fred_XTIMVA01CNQ667S.csv"), "XTIMVA01CNQ667S", ser)
    compare("XTIMVA01CNQ667S (rel)", read_fred(os.path.join(old_dir, "fred_XTIMVA01CNQ667S.csv")), dict(ser), rel=True)
    # --- US real imports (BEA A021RX, millions -> billions)
    txt = curl("https://apps.bea.gov/national/Release/TXT/NipaDataQ.txt", timeout=600)
    ser = []
    for code, per, v in csv.reader(io.StringIO(txt)):
        if code == "A021RX":
            y, q = per.split("Q")
            ser.append((f"{y}-{3 * (int(q) - 1) + 1:02d}-01", float(v.replace(",", "")) / 1000.0))
    ser.sort()
    write_fred(os.path.join(new_dir, "fred_IMPGSC1.csv"), "IMPGSC1", [(d, f"{v:.3f}") for d, v in ser])
    compare("IMPGSC1 (rel)", read_fred(os.path.join(old_dir, "fred_IMPGSC1.csv")), dict(ser), rel=True)
    # --- unchanged inputs
    for f in os.listdir(old_dir):
        if f == "fred_IR.csv" or f == "abs_merch_exp.csv" or f.startswith("wits_"):
            shutil.copy2(os.path.join(old_dir, f), os.path.join(new_dir, f))
    print("  copied unchanged: fred_IR.csv, abs_merch_exp.csv, wits_*.xml")


if __name__ == "__main__":
    main()
