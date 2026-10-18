#!/usr/bin/env python3
"""apply_SP_H4.py -- ROW SP.H4 (R277, PREREG_SP_H4.md; register §1.-916): MARKET TOTAL HOURS on the Labour Account's HOURS ACTUALLY WORKED
(audit H4). Was: market heads x the ALL-INDUSTRY hours per worker (no market-sector hours existed in the repo). Now: market heads x all-industry
hours per worker x the market's RELATIVE hours per worker, AU_HMKT_REL_L = log(market hours share / market heads share) from ABS 6150.0.55.003
(data/abs_labour_account_hours_by_division_q.csv, built by data/build_labour_account_hours_q.py), so log AU_L_MKT is the actual market hours (up to the
LFS-vs-Labour-Account level ratio the heads already carry). AU_HMKT_REL_L is a new exogenous of the joint model: it enters the heads identity
(AU_N_MKT = AU_L_MKT/exp(hours per worker + rel)) so heads stay the data heads, and trend market hours (AU_LSTAR_MKT_L), so the O-target compares
like with like; held at its launch value forward (every exogenous level is). Usage: apply_SP_H4.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_H4: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
S, D, M, X, B = 'emp_division_shares.m', 'data/build_dbase.m', 'simulation/identities/model.inc', 'simulation/identities/exogenous.inc', 'blocks/employment.mod'
assert 'ROW SP.H4' not in (root / D).read_text(encoding='utf-8'), 'apply_SP_H4: sentinel present'

rep(S, "S.mkt = 1 - S.ag - S.m - S.nmk;\n",
       "S.mkt = 1 - S.ag - S.m - S.nmk;\n"
       "% ⭐ ROW SP.H4 (R277, register §1.-916): the market's RELATIVE HOURS PER WORKER from the Labour Account's HOURS ACTUALLY WORKED in all jobs\n"
       "% (6150.0.55.003, SA; data/abs_labour_account_hours_by_division_q.csv, built from the release's industry cubes by data/build_labour_account_hours_q.py):\n"
       "% hrel = log(market hours share / market heads share) = log(market hours per worker / all-industry hours per worker), market = TOTAL - A - B - O - P - Q\n"
       "% as for heads. Same quarters, same nearest-quarter hold outside the ABS range (disclosed).\n"
       "fh = fullfile(fileparts(mfilename('fullpath')), '..', 'data', 'abs_labour_account_hours_by_division_q.csv');\n"
       "H = auspac_cut(readtable(fh, 'TextType', 'string'), 'abs_labour_account_hours_by_division_q.csv');\n"
       "H = H(H.MEASURE == \"HAW\", :);\n"
       "assert(all(H.TSEST == 20), 'emp_division_shares ROW SP.H4: the hours file must be seasonally adjusted only');\n"
       "H.k = key(H.TIME_PERIOD);\n"
       "hv = @(ind) arrayfun(@(k) sum(H.OBS_VALUE(H.k == k & H.LABOURACCT_IND == ind)), ks);\n"
       "hcov = arrayfun(@(k) all(ismember([\"A\" \"B\" \"O\" \"P\" \"Q\" \"TOTAL\"], H.LABOURACCT_IND(H.k == k))), ks);\n"
       "assert(all(hcov), 'emp_division_shares ROW SP.H4: the hours file misses %d of the %d employment quarters', nnz(~hcov), numel(ks));\n"
       "htot = hv(\"TOTAL\"); hmk = htot - hv(\"A\") - hv(\"B\") - hv(\"O\") - hv(\"P\") - hv(\"Q\");\n"
       "assert(all(hmk > 0 & hmk < htot), 'emp_division_shares ROW SP.H4: market hours are not a strict positive part of the total');\n"
       "hrel = log(hmk./htot) - log((tot - a - b - o)./tot);\n"
       "S.hrel_mkt = hrel(idx);\n")

rep(D, "spc1_htr = dbase.AU_LSUP_L.data - dbase.AU_NSUP_L.data; spc1_h = spc1_htr + dbase.AU_H_GAP.data;\n",
       "spc1_htr = dbase.AU_LSUP_L.data - dbase.AU_NSUP_L.data; spc1_h = spc1_htr + dbase.AU_H_GAP.data;\n"
       "% ⭐ ROW SP.H4 (R277, register §1.-916, audit H4): market hours per worker = all-industry hours per worker x the market's RELATIVE hours per worker\n"
       "% (Labour Account hours actually worked, emp_division_shares.m), so AU_L_MKT is the ACTUAL market hours; [superseded 2026-10-18, row SP.H4] market heads\n"
       "% x the aggregate hours per worker. The same relative factor enters trend market hours (the O-target driver) and the simulation's heads identity.\n"
       "spc1_hrel = es.hrel_mkt;\n"
       "dbase.AU_HMKT_REL_L = dseries(spc1_hrel, dbase.dates(1), 'AU_HMKT_REL_L');\n")
rep(D, "dbase.AU_LSTAR_MKT_L = dseries(dbase.AU_NSTAR_MKT_L.data + spc1_htr, dbase.dates(1), 'AU_LSTAR_MKT_L');\n",
       "dbase.AU_LSTAR_MKT_L = dseries(dbase.AU_NSTAR_MKT_L.data + spc1_htr + spc1_hrel, dbase.dates(1), 'AU_LSTAR_MKT_L');   % ROW SP.H4: + relative hours\n")
rep(D, "dbase.AU_L_MKT       = dseries(dbase.AU_N_MKT.data .* exp(spc1_h), dbase.dates(1), 'AU_L_MKT');\n",
       "dbase.AU_L_MKT       = dseries(dbase.AU_N_MKT.data .* exp(spc1_h + spc1_hrel), dbase.dates(1), 'AU_L_MKT');   % ROW SP.H4: + relative hours\n")
rep(D, "spc1_c1 = max(abs(log(dbase.AU_L_MKT.data(spc1_ok)) - log(dbase.AU_N_MKT.data(spc1_ok)) - spc1_h(spc1_ok)));\n"
       "assert(spc1_c1 < 1e-12, 'build_dbase ROW SP.C1 C1: log AU_L_MKT - log AU_N_MKT - hours per worker = %.3e on history', spc1_c1);\n",
       "spc1_c1 = max(abs(log(dbase.AU_L_MKT.data(spc1_ok)) - log(dbase.AU_N_MKT.data(spc1_ok)) - spc1_h(spc1_ok) - spc1_hrel(spc1_ok)));\n"
       "assert(spc1_c1 < 1e-12, 'build_dbase ROW SP.C1/SP.H4 C1: log AU_L_MKT - log AU_N_MKT - hours per worker - relative hours = %.3e on history', spc1_c1);\n"
       "assert(all(isfinite(spc1_hrel)) && max(abs(spc1_hrel)) < 0.10, 'build_dbase ROW SP.H4: relative market hours per worker out of (-10 %%, +10 %%) or not finite');\n"
       "fprintf('build_dbase ROW SP.H4: market relative hours per worker (log) first %+.4f, launch %+.4f, mean %+.4f, sd %.4f (Labour Account hours actually worked)\\n', ...\n"
       "    spc1_hrel(1), spc1_hrel(end), mean(spc1_hrel), std(spc1_hrel));\n")

rep(M, "AU_N_MKT = AU_L_MKT/exp(AU_HRS_TR_L + AU_H_GAP);   // ROW SP.C1",
       "AU_N_MKT = AU_L_MKT/exp(AU_HRS_TR_L + AU_H_GAP + AU_HMKT_REL_L);   // ROW SP.H4 (R277, §1.-916): + the market's relative hours per worker (Labour Account, exogenous). ROW SP.C1")
rep(M, "AU_LSTAR_MKT_L = AU_NSTAR_MKT_L + AU_HRS_TR_L;   // ROW SP.C1",
       "AU_LSTAR_MKT_L = AU_NSTAR_MKT_L + AU_HRS_TR_L + AU_HMKT_REL_L;   // ROW SP.H4: + relative hours. ROW SP.C1")
rep(X, "\tAU_SD;", "\tAU_SD\n\tAU_HMKT_REL_L;   // ROW SP.H4 (R277, register §1.-916): log market / all-industry hours per worker (Labour Account), held at launch forward")
rep(B, "// (AU_L_MKT); market heads are the residual AU_L_MKT/exp(AU_HRS_TR_L + AU_H_GAP) in simulation/identities,",
       "// (AU_L_MKT); market heads are the residual AU_L_MKT/exp(AU_HRS_TR_L + AU_H_GAP + AU_HMKT_REL_L) in simulation/identities (ROW SP.H4: + relative hours),")
if DRY: print('apply_SP_H4: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_H4: edited', root / rel)
