#!/usr/bin/env python3
"""
P3 production copy of research/comparators/cross_model_comparison_2026-08-08/phase0/build_wdr_series.py
(paths adapted: caches in data/wdr_raw/, output data/wdr_observable_q.csv with provenance header).

build_wdr_series.py — candidate ln_wdr observable: "demand addressed to Australia"
====================================================================================
Trade F1/F2 of research/comparators/cross_model_comparison_2026-08-08/trade_external.md.

Construction (Hubrich-Karlsson style, as used by FR-BDF wdr / ECB-BASE wdex):

    dln_wdr_obs_t = sum_j  w_tilde_{j,t} * dlog(M_{j,t})

  M_{j,t}   = partner j's real import volume (FRED; two partners fall back to
              deflated goods-import values / GDP-adjacent series, see LEGS).
  w_{j,t}   = AU export share of partner j, 3-year trailing average of annual
              shares ending in calendar year(t)-1 (lagged so commodity-price
              swings in export values never enter contemporaneously).
              Sources: WITS (WB, goods exports USD) 1988-2015,
                       ABS Data API MERCH_EXP (goods exports AUD) 2016-.
  w_tilde   = w renormalised at each t over the legs with data at t
              (=> the changing partner mix — the market-share rotation of
              trade F2 — is INSIDE the series; no share regressor needed).

Outputs (both in this phase0/ directory):
  wdr_series.csv   quarter, dln_wdr_obs (fraction/q), ln_wdr_obs_x100
                   (cumulated, 1993Q2=0), coverage, per-leg dlogs and weights
  wdr_compare.txt  cyclical comparison vs the yhat_us proxy (US GDP HP-gap)

Run from anywhere:  python3 build_wdr_series.py   (caches raw pulls in ./raw/)
Re-pull from scratch: delete ./raw/ first.

Read-only w.r.t. the model and the estimation panel. Does NOT touch data/.
"""
import os, re, csv, subprocess, sys
from collections import defaultdict

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(HERE)
# 2026-09-29: the raw cache directory is settable (WDR_RAW); refresh it from the original publishers with data/refresh_wdr_raw.py
# when FRED is unreachable. Default kept as before.
RAW = os.environ.get("WDR_RAW") or os.path.join(HERE, "raw")
os.makedirs(RAW, exist_ok=True)

# ----------------------------------------------------------------------------
# 0. tiny utils
# ----------------------------------------------------------------------------

def fetch(url, fname, headers=None, timeout=120):
    """curl with on-disk cache in ./raw/."""
    path = os.path.join(RAW, fname)
    if os.path.exists(path) and os.path.getsize(path) > 0:
        return open(path, encoding="utf-8", errors="ignore").read()
    cmd = ["curl", "-s", "-m", str(timeout), url]
    for h in headers or []:
        cmd += ["-H", h]
    out = subprocess.run(cmd, capture_output=True, text=True, check=True).stdout
    if not out or "NoRecordsFound" in out[:200] or out.startswith("<string"):
        raise RuntimeError(f"fetch failed: {url}\n{out[:200]}")
    with open(path, "w") as f:
        f.write(out)
    return out


def qidx(y, q):
    return y * 4 + (q - 1)


def qlab(i):
    return f"{i // 4}Q{i % 4 + 1}"


def fred_csv(series):
    """FRED fredgraph CSV -> dict {qidx: float} (quarterly series) or
    list of (year, month, float) for monthly."""
    txt = fetch(f"https://fred.stlouisfed.org/graph/fredgraph.csv?id={series}",
                f"fred_{series}.csv")
    rows = []
    for line in txt.strip().splitlines()[1:]:
        d, v = line.split(",")[:2]
        if v in (".", ""):
            continue
        y, m = int(d[:4]), int(d[5:7])
        rows.append((y, m, float(v)))
    return rows


def fred_quarterly(series):
    return {qidx(y, (m - 1) // 3 + 1): v for y, m, v in fred_csv(series)}


def hp_filter(y, lam=1600.0):
    """Dense HP filter, returns cycle."""
    T = len(y)
    I = np.eye(T)
    D = np.zeros((T - 2, T))
    for i in range(T - 2):
        D[i, i:i + 3] = [1.0, -2.0, 1.0]
    trend = np.linalg.solve(I + lam * D.T @ D, y)
    return y - trend

# ----------------------------------------------------------------------------
# 1. partner activity legs  (all FRED; foreign-data policy: FRED for foreign)
# ----------------------------------------------------------------------------
# type 'pct657'  : OECD QNA imports of goods+services, growth rate q/q SA, %
# type 'level'   : SA chained level -> dlog
# type 'cn_defl' : China goods-import USD value (NSA, quarterly sum) deflated by
#                  the US import price index (IR, monthly->q mean), dlog,
#                  quarter-dummy seasonally adjusted.  China has NO import- or
#                  GDP-volume quarterly series live on FRED (probed 2026-08-08:
#                  NAEXKP07CNQ652S absent, NGDPRSAXDCCNQ absent,
#                  CHNGDPNQDSMEI ends 2023Q3) — this is the documented fallback.

LEGS = {
    "CHN": ("XTIMVA01CNQ667S", "cn_defl"),
    "JPN": ("NAEXKP07JPQ657S", "pct657"),
    "KOR": ("NAEXKP07KRQ657S", "pct657"),
    "USA": ("IMPGSC1",         "level"),
    "IND": ("NAEXKP07INQ657S", "pct657"),
    "NZL": ("NAEXKP07NZQ657S", "pct657"),
    "GBR": ("NAEXKP07GBQ657S", "pct657"),
    "DEU": ("NAEXKP07DEQ657S", "pct657"),
    "IDN": ("NAEXKP07IDQ657S", "pct657"),
}


def leg_dlog(code):
    series, typ = LEGS[code]
    if typ == "pct657":
        return {q: np.log1p(v / 100.0) for q, v in fred_quarterly(series).items()}
    if typ == "level":
        lv = fred_quarterly(series)
        return {q: np.log(lv[q] / lv[q - 1]) for q in sorted(lv) if q - 1 in lv}
    if typ == "cn_defl":
        val = fred_quarterly(series)                       # USD value, NSA
        ir_m = fred_csv("IR")                              # US import price idx, M
        acc = defaultdict(list)
        for y, m, v in ir_m:
            acc[qidx(y, (m - 1) // 3 + 1)].append(v)
        ir = {q: np.mean(v) for q, v in acc.items()}
        real = {q: val[q] / ir[q] for q in val if q in ir}
        dl = {q: np.log(real[q] / real[q - 1]) for q in sorted(real) if q - 1 in real}
        # quarter-dummy SA on the dlog (Lunar-NY seasonality)
        qs, xs = np.array(sorted(dl)), np.array([dl[q] for q in sorted(dl)])
        mu = xs.mean()
        for k in range(4):
            sel = (qs % 4) == k
            xs[sel] -= xs[sel].mean() - mu
        return dict(zip(qs.tolist(), xs.tolist()))
    raise ValueError(typ)


# ----------------------------------------------------------------------------
# 2. weights — AU goods-export shares by partner, annual
# ----------------------------------------------------------------------------

def wits_annual(partner):
    """WITS: AU total goods exports to partner, USD 000s, annual 1988-2015."""
    txt = fetch("https://wits.worldbank.org/API/V1/SDMX/V21/rest/data/"
                f"DF_WITS_TradeStats_Trade/A.AUS.{partner}.Total.XPRT-TRD-VL/"
                "?startperiod=1988&endperiod=2015&detail=dataonly",
                f"wits_{partner}.xml")
    obs = re.findall(r'TIME_PERIOD" value="(\d{4})" */>'
                     r'<generic:ObsValue value="([\d.Ee+-]+)"', txt)
    return {int(y): float(v) for y, v in obs}


ABS_CODE = {"CHN": "CHIN", "JPN": "JAP", "KOR": "RKOR", "USA": "USA",
            "IND": "INIA", "NZL": "NZ", "GBR": "UK", "DEU": "FGMY",
            "IDN": "INDO"}


def abs_annual():
    """ABS Data API MERCH_EXP: monthly AUD exports by partner since 2015-07;
    -> calendar-year sums per partner (full years 2016+; 2026 partial kept,
    only used via the lagged 3y window so partial-year bias is immaterial)."""
    key = "TOT." + "+".join(ABS_CODE.values()) + ".TOT.M"
    txt = fetch("https://data.api.abs.gov.au/rest/data/ABS,MERCH_EXP,1.0.0/"
                f"{key}?startPeriod=2015-07", "abs_merch_exp.csv",
                headers=["Accept: text/csv"])
    inv = {v: k for k, v in ABS_CODE.items()}
    out = defaultdict(float)
    for row in csv.DictReader(txt.splitlines()):
        p = inv.get(row["COUNTRY_DEST"])
        if p is None:
            continue
        y = int(row["TIME_PERIOD"][:4])
        out[(p, y)] += float(row["OBS_VALUE"])
    return out


def annual_shares():
    """share_{j,y} of the 9-partner covered set (renormalised within set).
    WITS for 1988-2015, ABS for 2016-. Currencies differ (USD vs AUD) but
    shares within a year are currency-invariant."""
    vals = {}
    for p in LEGS:
        for y, v in wits_annual(p).items():
            vals[(p, y)] = v
    for (p, y), v in abs_annual().items():
        if y >= 2016:
            vals[(p, y)] = v
    years = sorted({y for _, y in vals})
    shares = {}
    for y in years:
        tot = sum(vals.get((p, y), 0.0) for p in LEGS)
        for p in LEGS:
            if (p, y) in vals:
                shares[(p, y)] = vals[(p, y)] / tot
    return shares, vals


def weight_at(shares, p, t_q):
    """3-year trailing average of annual shares ending year(t)-1."""
    yr = t_q // 4
    w = [shares[(p, y)] for y in (yr - 1, yr - 2, yr - 3) if (p, y) in shares]
    return float(np.mean(w)) if w else None


# ----------------------------------------------------------------------------
# 3. aggregate
# ----------------------------------------------------------------------------

def main():
    dlogs = {p: leg_dlog(p) for p in LEGS}
    shares, raw_vals = annual_shares()

    # 2026-09-29: the end is the last quarter EVERY leg covers (was hard-coded 2026Q1), so a new vintage needs no edit here.
    t0 = qidx(1991, 1)
    t1 = min(max(d) for d in dlogs.values())
    recs = []
    for t in range(t0, t1 + 1):
        avail = [p for p in LEGS if t in dlogs[p] and weight_at(shares, p, t)]
        wsum = sum(weight_at(shares, p, t) for p in avail)
        row = {"q": qlab(t), "_t": t, "coverage_nlegs": len(avail),
               "covered_weight": round(wsum, 4)}
        agg = 0.0
        for p in LEGS:
            if p in avail:
                w = weight_at(shares, p, t) / wsum
                row[f"w_{p}"] = round(w, 4)
                row[f"dlog_{p}"] = round(dlogs[p][t], 6)
                agg += w * dlogs[p][t]
            else:
                row[f"w_{p}"] = ""
                row[f"dlog_{p}"] = ""
        row["dln_wdr_obs"] = round(agg, 6)
        recs.append(row)

    # cumulate; base 1993Q2 = 0 (panel start)
    base = next(i for i, r in enumerate(recs) if r["q"] == "1993Q2")
    lev = np.cumsum([r["dln_wdr_obs"] for r in recs])
    lev = (lev - lev[base]) * 100.0
    for r, l in zip(recs, lev):
        r["ln_wdr_obs_x100"] = round(l, 4)

    cols = (["q", "dln_wdr_obs", "ln_wdr_obs_x100", "coverage_nlegs",
             "covered_weight"] +
            [f"w_{p}" for p in LEGS] + [f"dlog_{p}" for p in LEGS])
    with open(os.path.join(HERE, "wdr_series.csv"), "w", newline="") as f:
        wtr = csv.DictWriter(f, fieldnames=cols, extrasaction="ignore")
        wtr.writeheader()
        wtr.writerows(recs)

    # ---- weights table (for the memo) ----
    print("=== annual shares within covered set (selected years) ===")
    hdr = "year " + " ".join(f"{p:>6}" for p in LEGS)
    print(hdr)
    for y in (1990, 1995, 2000, 2005, 2010, 2015, 2020, 2025):
        line = f"{y} " + " ".join(
            f"{shares.get((p, y), float('nan')) * 100:6.1f}" for p in LEGS)
        print(line)

    if "--write-observable" in sys.argv:
        write_observable(recs)
    # ---- comparison vs the yhat_us proxy (US GDP HP-gap) ---- (a diagnostic; 2026-09-29: its path now resolves inside the repo,
    #      and it cannot abort the build)
    try:
        compare_us(recs, lev)
    except Exception as exc:  # noqa: BLE001
        print("comparison vs US GDP skipped:", exc)
    print("\nwrote wdr_series.csv (%d quarters, %s-%s)" % (len(recs), recs[0]["q"], recs[-1]["q"]))


def write_observable(recs):
    """Rewrite data/wdr_observable_q.csv's DATA rows from this build, keeping its '#' provenance header and replacing only the
    'Moments' line (recomputed) and a 'Vintage' line (added once)."""
    path = os.path.join(REPO, "data", "wdr_observable_q.csv")
    head = [l for l in open(path).read().splitlines() if l.startswith("#")]
    cols = (["q", "dln_wdr_obs", "ln_wdr_obs_x100", "coverage_nlegs", "covered_weight"] +
            [f"w_{p}" for p in LEGS] + [f"dlog_{p}" for p in LEGS])
    use = [r for r in recs if r["_t"] >= qidx(1994, 2)]
    x = np.array([r["dln_wdr_obs"] for r in use]) * 100.0
    mom = ("# Moments %s-%s (n=%d): mean dln %.3f%%/q, std %.3f%%/q, AR(1)=%.3f." %
           (use[0]["q"], use[-1]["q"], len(x), x.mean(), x.std(), np.corrcoef(x[1:], x[:-1])[0, 1]))
    head = [mom if l.startswith("# Moments") else l for l in head if not l.startswith("# Vintage")]
    head.append("# Vintage %s: legs rebuilt from the original publishers by data/refresh_wdr_raw.py (OECD QNA/IMTS, BEA A021RX), "
                "FRED being unreachable; raw cache %s." % (recs[-1]["q"], os.path.relpath(RAW, REPO)))
    with open(path, "w", newline="") as f:
        f.write("\n".join(head) + "\n")
        w = csv.DictWriter(f, fieldnames=cols, extrasaction="ignore")
        w.writeheader(); w.writerows(recs)
    print("wrote data/wdr_observable_q.csv (%d quarters, %s-%s)" % (len(recs), recs[0]["q"], recs[-1]["q"]))


def compare_us(recs, lev):
    repo = REPO
    gd = {}
    with open(os.path.join(repo, "data", "abs_rba", "fred_gdpc1.csv")) as f:
        for line in list(f)[1:]:
            d, v = line.strip().split(",")[:2]
            if v not in (".", ""):
                gd[qidx(int(d[:4]), (int(d[5:7]) - 1) // 3 + 1)] = float(v)
    ts = [r["_t"] for r in recs]
    common = [t for t in ts if t in gd]
    lw = np.array([lev[ts.index(t)] / 100.0 for t in common])
    lus = np.log(np.array([gd[t] for t in common]))
    cw, cu = hp_filter(lw), hp_filter(lus)
    out = ["=== cyclical comparison: HP(1600) cycles, %s-%s ===" %
           (qlab(common[0]), qlab(common[-1])),
           "std(wdr cycle) = %.4f   std(US GDP cycle) = %.4f   ratio = %.2f" %
           (cw.std(), cu.std(), cw.std() / cu.std())]
    for k in range(-4, 5):
        if k >= 0:
            c = np.corrcoef(cw[k:], cu[:len(cu) - k])[0, 1]
        else:
            c = np.corrcoef(cw[:k], cu[-k:])[0, 1]
        out.append("corr(wdr_t, usgdp_{t%+d}) = %+.3f" % (-k, c))
    dw = np.diff(lw)
    du = np.diff(lus)
    out.append("corr(dln_wdr, dln_usgdp) = %+.3f" % np.corrcoef(dw, du)[0, 1])
    out.append("mean dln_wdr = %.4f /q (model g_world = 0.0075 as fraction; "
               "g_world param = 0.75 %%/q units)" % dw.mean())
    full = np.array([r["dln_wdr_obs"] for r in recs])
    out.append("mean dln_wdr full sample %s- = %.4f /q, std = %.4f" %
               (recs[0]["q"], full.mean(), full.std()))
    txt = "\n".join(out)
    print(txt)
    with open(os.path.join(HERE, "wdr_compare.txt"), "w") as f:
        f.write(txt + "\n")



if __name__ == "__main__":
    main()
