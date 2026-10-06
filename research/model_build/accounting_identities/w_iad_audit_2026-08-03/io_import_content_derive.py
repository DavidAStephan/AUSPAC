#!/usr/bin/env python3
"""
io_import_content_derive.py -- AU import contents (direct+indirect) per final-demand
category, derived from data/io_tables_australia.xlsx (ABS 5209, 2021-22).

Written for the ADVERSARIAL REVIEW of research/model_build/accounting_identities/w_iad_audit_2026-08-03/IAD_AUDIT.md
(lens: provenance-data), 2026-08-03. MEASUREMENT ONLY -- reads two sheets, writes
nothing. No MATLAB, no dynare, no .mod contact.

WHY THIS EXISTS. The audit asserts that mu_ih / mu_g / mu_x "do not exist in the repo"
and schedules a MATLAB experiment (iad_basis_experiment.m sec 4.3) to derive them. They
are derivable now, in Python, from the workbook already tracked in git -- the only
missing ingredient is 'Table 3' ("Imports - supply by product group and inputs by
industry and final use category"), which data/build_io_bridge.m never reads.

METHOD (deliberately the same machinery as data/build_io_bridge.m, so the reader can be
validated against the committed CSV):
    x_i   = Table 2 total-use of product i          (col 126, 1-based)
    v_i   = Table 2 'V1' gross value added, col i
    imp_i = Table 2 'P6' imports of product i, col i   (== Table 3 row-i total)
    L     = Table 7 / 100                            (total requirement coefficients,
                                                      direct allocation of imports)
    B     = diag(v_i/x_i) . L        -> VA content per $ of final demand
    M     = diag(imp_i/x_i) . L      -> IMPORT content per $ of final demand   <-- new
    mu_j  = sum(M f_j) / sum(f_j)    for f_j the Table 2 final-demand column(s) j

VALIDATION (the equivalent of the audit's assert A2): 1 - sum(B f_C)/sum(f_C) must
reproduce io_bridge_coefficients.csv's w_nm_m = 0.171851 exactly. It does, to 6 dp.

FRAME CAVEATS, stated because they are load-bearing:
  * nominal, basic prices, single year 2021-22 -- NOT chain volume, NOT the model's
    sample-average expenditure weights w_j.
  * Table 2's use cells are inclusive of imports (verified: Table 3 <= Table 2 cell-wise
    on the HFCE column, 0 violations across 115 products), so mu_j is a share of
    basic-price spending on that column.
  * GFCF is split by INSTITUTIONAL SECTOR (private / public corporations / general
    government), NOT by asset type. Dwellings CANNOT be separated from business
    investment in this workbook. mu_ih must ride private GFCF.
  * the exports column carries no direct imports; the 13850 re-export row is reported
    separately and added in the 'incl re-export' line.
"""

import numpy as np
import openpyxl

XLSX = "data/io_tables_australia.xlsx"
N = 115
# python 0-based column indices into the row lists (MATLAB 1-based col - 1)
COL_TOTUSE = 125
COL = {"C": [117], "G": [118], "GFCF_priv": [119], "GFCF_pubcorp": [120],
       "GFCF_govt": [121], "GFCF_total": [119, 120, 121], "INV": [122], "X": [123]}
ROW_P6, ROW_V1 = 127, 131          # verified by label in column 0


def num(v):
    try:
        if v is None or v == "":
            return 0.0
        return float(v)
    except (TypeError, ValueError):
        return 0.0


def main():
    wb = openpyxl.load_workbook(XLSX, read_only=True, data_only=True)
    t2 = [list(r) for r in wb["Table 2"].iter_rows(values_only=True)]
    t3 = [list(r) for r in wb["Table 3"].iter_rows(values_only=True)]
    t7 = [list(r) for r in wb["Table 7"].iter_rows(values_only=True)]

    assert str(t2[ROW_P6][0]).strip() == "P6", "P6 row moved"
    assert str(t2[ROW_V1][0]).strip() == "V1", "V1 row moved"

    x = np.array([num(t2[i][COL_TOTUSE]) for i in range(1, N + 1)])
    v = np.array([num(t2[ROW_V1][c]) for c in range(1, N + 1)])
    imp = np.array([num(t2[ROW_P6][c]) for c in range(1, N + 1)])
    L = np.array([[num(t7[i][c]) for c in range(1, N + 1)]
                  for i in range(1, N + 1)]) / 100.0

    safe = np.where(x > 0, x, 1.0)
    B = np.diag(np.where(x > 0, v / safe, 0.0)) @ L
    M = np.diag(np.where(x > 0, imp / safe, 0.0)) @ L

    def fd(cols, tab=t2):
        f = np.zeros(N)
        for c in cols:
            for i in range(1, N + 1):
                f[i - 1] += num(tab[i][c])
        return f

    # ---- A2-equivalent validation --------------------------------------------------
    fC = fd(COL["C"])
    leak_C = 1.0 - (B @ fC).sum() / fC.sum()
    print("VALIDATION  leak_C = %.6f   (io_bridge_coefficients.csv w_nm_m = 0.171851)"
          % leak_C)
    assert abs(leak_C - 0.171851) < 1e-6, "reader is NOT faithful -- stop"

    print("\nAU import contents, direct+indirect (ABS 5209 2021-22, nominal basic prices)")
    mu = {}
    for k, cs in COL.items():
        f = fd(cs)
        s = f.sum()
        mu[k] = (M @ f).sum() / s
        va = (B @ f).sum() / s
        direct = fd(cs, t3).sum() / s
        print("  %-13s mu=%.4f  va=%.4f  resid(tax/other)=%+.4f  direct=%.4f  spend=%10.1f"
              % (k, mu[k], va, 1 - va - mu[k], direct, s))
    reexp = 13850.0
    Xsp = fd(COL["X"]).sum()
    mu["X_incl_reexport"] = mu["X"] + reexp / Xsp
    print("  %-13s mu=%.4f" % ("X+re-export", mu["X_incl_reexport"]))

    # ---- basis (c) of IAD_AUDIT sec 4.4, on AU contents ----------------------------
    w = {"c": 0.55, "ib": 0.13, "ih": 0.06, "g": 0.20, "x": 0.25}
    w_m, w_gi = 0.23, 0.04
    wne = {"c": 0.193, "ib": 0.276, "ih": 0.161, "g": 0.106, "x": 0.337}
    we = {"c": 0.027, "ib": 0.007, "ih": 0.001, "g": 0.009, "x": 0.014}
    mu_au = {"c": mu["C"], "ib": mu["GFCF_priv"], "ih": mu["GFCF_priv"],
             "g": mu["G"], "x": mu["X_incl_reexport"]}
    sq = {k: 0.95 * wne[k] + 0.05 * we[k] for k in w}      # implied coef on dln_D_j in dln_m
    muw = {k: mu_au[k] * w[k] for k in w}
    S = sum(muw.values())
    print("\nSum_j w_j*mu_j = %.5f vs w_m = 0.23  -> %+.1f%%   (with ig leg: %.5f, %+.1f%%)"
          % (S, (S - w_m) / w_m * 100,
             S + mu["GFCF_govt"] * w_gi,
             (S + mu["GFCF_govt"] * w_gi - w_m) / w_m * 100))
    print("\n  j    kappa(basis c, AU)   status quo   ratio    w_m*kappa   w_m*sq")
    for k in w:
        kc = muw[k] / S
        print("  %-3s      %.4f            %.4f     %.2fx    %.6f   %.6f"
              % (k, kc, sq[k], kc / sq[k], w_m * kc, w_m * sq[k]))


if __name__ == "__main__":
    main()
