#!/usr/bin/env python3
"""apply_SP_H7.py -- ROW SP.H7 (R277, PREREG_SP_H7.md; register §1.-915): AU_W becomes COMPENSATION PER EMPLOYEE (audit H7). Was COE / ALL employed
persons, self-employed included, while COE pays only employees and OMIEs. Now COE / (employed persons x the national-accounts EMPLOYEE SHARE), the
share by AUSPAC sector from the LFS (6291.0.55.001 EQ05, data/lfs_employee_shares_by_sector_q.csv, data/build_lfs_employee_shares_q.py) weighted by
the Labour Account heads shares. Four new exogenous AU_ESH_{M,NMK,AG,MKT} carry the sector shares; sector COE = AU_W x heads x share and AU_COE is
their sum (the COE history is unchanged). AU_RW_L keeps its formula and so becomes the ADJUSTED wage share (AMECO/ECB-BASE: compensation per employee
over output per person employed), as the price target's ULC does. Independent of apply_SP_H4.py (either order). Usage: [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_H7: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
S, D, M, X, W = 'emp_division_shares.m', 'data/build_dbase.m', 'simulation/identities/model.inc', 'simulation/identities/exogenous.inc', 'blocks/wages.m'
assert 'ROW SP.H7' not in (root / D).read_text(encoding='utf-8'), 'apply_SP_H7: sentinel present'

rep(S, "S.mkt = 1 - S.ag - S.m - S.nmk;\n",
       "S.mkt = 1 - S.ag - S.m - S.nmk;\n"
       "% ⭐ ROW SP.H7 (R277, register §1.-915): the NATIONAL-ACCOUNTS EMPLOYEE SHARE of each sector's employed persons ((employees + owner managers of\n"
       "% incorporated enterprises) / employed: the people COE pays), LFS 6291.0.55.001 EQ05, SA by quarter-of-year means, built by\n"
       "% data/build_lfs_employee_shares_q.py. esh = the all-industry share at the Labour Account heads mix. Nearest LFS quarter outside its range (disclosed).\n"
       "fe = fullfile(fileparts(mfilename('fullpath')), '..', 'data', 'lfs_employee_shares_by_sector_q.csv');\n"
       "Es = auspac_cut(readtable(fe, 'TextType', 'string'), 'lfs_employee_shares_by_sector_q.csv');\n"
       "ke = str2double(extractBefore(Es.date, 'Q'))*4 + str2double(extractAfter(Es.date, 'Q')) - 1;\n"
       "assert(numel(ke) > auspac_min_obs(100) && all(diff(ke) == 1), 'emp_division_shares ROW SP.H7: the LFS employee-share series is short or has a gap');\n"
       "ie = min(max(kr - ke(1) + 1, 1), numel(ke));\n"
       "S.esh_ag = Es.share_ag_sa(ie); S.esh_m = Es.share_m_sa(ie); S.esh_nmk = Es.share_nmk_sa(ie); S.esh_mkt = Es.share_mkt_sa(ie);\n"
       "assert(all([S.esh_ag; S.esh_m; S.esh_nmk; S.esh_mkt] > 0 & [S.esh_ag; S.esh_m; S.esh_nmk; S.esh_mkt] <= 1), 'emp_division_shares ROW SP.H7: an employee share outside (0, 1]');\n"
       "S.esh = S.ag.*S.esh_ag + S.m.*S.esh_m + S.nmk.*S.esh_nmk + S.mkt.*S.esh_mkt;\n"
       "S.first_lfs = ke(1); S.last_lfs = ke(end);\n")

rep(D, "AU_W   = AU_COE ./ AU_N;\n",
       "% ⭐ ROW SP.H7 (R277, register §1.-915, audit H7): COMPENSATION PER EMPLOYEE -- COE over the people it pays (employees + OMIEs, the LFS national-\n"
       "% accounts employee share by sector at the Labour Account heads mix, emp_division_shares.m). [superseded 2026-10-18, row SP.H7] AU_COE ./ AU_N, per\n"
       "% employed person with the self-employed in the denominator. The identity is now AU_COE = AU_W x sum_j(N_j x esh_j) (simulation/identities).\n"
       "addpath(fileparts(root)); esh7 = emp_division_shares(q1, numel(AU_N));\n"
       "AU_W   = AU_COE ./ (AU_N .* esh7.esh);\n"
       "fprintf('build_dbase ROW SP.H7: NA-employee share of employed persons %.4f (first) .. %.4f (launch); AU_W is COE per EMPLOYEE\\n', esh7.esh(1), esh7.esh(end));\n")
rep(D, "dbase.AU_N_MKT = dseries(nall - nm_ - nk_ - na_, dbase.dates(1), 'AU_N_MKT');\n",
       "dbase.AU_N_MKT = dseries(nall - nm_ - nk_ - na_, dbase.dates(1), 'AU_N_MKT');\n"
       "% ROW SP.H7 (register §1.-915): the sector employee shares, exogenous in the joint model (held at launch forward), and the COE identity on history.\n"
       "dbase.AU_ESH_M = dseries(es.esh_m, dbase.dates(1), 'AU_ESH_M'); dbase.AU_ESH_NMK = dseries(es.esh_nmk, dbase.dates(1), 'AU_ESH_NMK');\n"
       "dbase.AU_ESH_AG = dseries(es.esh_ag, dbase.dates(1), 'AU_ESH_AG'); dbase.AU_ESH_MKT = dseries(es.esh_mkt, dbase.dates(1), 'AU_ESH_MKT');\n"
       "h7_coe = dbase.AU_W.data .* (nm_.*es.esh_m + nk_.*es.esh_nmk + na_.*es.esh_ag + dbase.AU_N_MKT.data.*es.esh_mkt);\n"
       "h7_ok = isfinite(h7_coe) & isfinite(dbase.AU_COE.data); h7_c = max(abs(h7_coe(h7_ok)./dbase.AU_COE.data(h7_ok) - 1));\n"
       "assert(sum(h7_ok) >= 100 && h7_c < 1e-12, 'build_dbase ROW SP.H7 C-COE: AU_W x sum_j N_j esh_j misses AU_COE by %.3e (relative) on history', h7_c);\n"
       "fprintf('build_dbase ROW SP.H7 C-COE: AU_COE = AU_W x sum_j N_j x esh_j on %d quarters, max relative error %.1e\\n', sum(h7_ok), h7_c);\n")

rep(M, "AU_COE = AU_W * AU_N + res_AU_COE;",
       "AU_COE = AU_W*(AU_N_M*AU_ESH_M + AU_N_NMK*AU_ESH_NMK + AU_N_AG*AU_ESH_AG + AU_N_MKT*AU_ESH_MKT) + res_AU_COE;   // ROW SP.H7 (R277, register §1.-915): AU_W is COE per EMPLOYEE; the AU_ESH_* are the sectors' national-accounts employee shares (LFS, exogenous, held at launch); superseded 2026-10-18: AU_W * AU_N (no square brackets in an .inc line: aggregate() reads them as a tag)")
rep(M, "AU_COE_M = AU_W*AU_N_M;   //", "AU_COE_M = AU_W*AU_N_M*AU_ESH_M;   // ROW SP.H7: x the sector's employee share.")
rep(M, "AU_COE_NMK = AU_W*AU_N_NMK;\n", "AU_COE_NMK = AU_W*AU_N_NMK*AU_ESH_NMK;   // ROW SP.H7\n")
rep(M, "AU_COE_AG = AU_W*AU_N_AG;\n", "AU_COE_AG = AU_W*AU_N_AG*AU_ESH_AG;   // ROW SP.H7\n")
rep(M, "AU_COE_MKT = AU_W*AU_N_MKT;   // the four add to AU_W*AU_N exactly, because AU_N is their sum (ROW IG5)",
       "AU_COE_MKT = AU_W*AU_N_MKT*AU_ESH_MKT;   // the four add to AU_COE less its residual exactly (ROW SP.H7; ROW IG5)")
rep(X, "\tAU_SD", "\tAU_ESH_M\n\tAU_ESH_NMK\n\tAU_ESH_AG\n\tAU_ESH_MKT\n\tAU_SD")   # no comment: aggregate() drops commented varexo lines
rep(W, "dbase.AU_RW_L = dseries(log(dbase.AU_W.data) - log(dbase.AU_PQ_NM.data) - dbase.AU_PROD_LAB.data ...\n",
       "% ROW SP.H7 (register §1.-915): AU_W is COE per EMPLOYEE and AU_PROD_LAB output per PERSON EMPLOYED, so AU_RW_L is the log ADJUSTED wage share\n"
       "% (AMECO/ECB-BASE), less its constant. [superseded 2026-10-18] per employed person: the unadjusted share.\n"
       "dbase.AU_RW_L = dseries(log(dbase.AU_W.data) - log(dbase.AU_PQ_NM.data) - dbase.AU_PROD_LAB.data ...\n")
L, Q = 'data/build_sector_layer.m', 'probes/scale_map_check.m'
rep(L, "wg = g('AU_W'); cm = wg .* dbase.AU_N_M.data; cn = wg .* dbase.AU_N_NMK.data; ca = wg .* dbase.AU_N_AG.data; ck = wg .* nmkt;",
       "% ROW SP.H7 (register §1.-915): AU_W is COE per EMPLOYEE, so sector COE = AU_W x heads x the sector's employee share (as the joint identities).\n"
       "wg = g('AU_W'); cm = wg .* dbase.AU_N_M.data .* g('AU_ESH_M'); cn = wg .* dbase.AU_N_NMK.data .* g('AU_ESH_NMK'); ca = wg .* dbase.AU_N_AG.data .* g('AU_ESH_AG'); ck = wg .* nmkt .* g('AU_ESH_MKT');")
rep(Q, "ci = max(abs(N.AU_COE.data - N.AU_W.data .* N.AU_N.data));",
       "ci = max(abs(N.AU_COE.data - N.AU_W.data .* (N.AU_N_M.data.*N.AU_ESH_M.data + N.AU_N_NMK.data.*N.AU_ESH_NMK.data + N.AU_N_AG.data.*N.AU_ESH_AG.data + N.AU_N_MKT.data.*N.AU_ESH_MKT.data)));   % ROW SP.H7: W per employee")
if DRY: print('apply_SP_H7: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_H7: edited', root / rel)
