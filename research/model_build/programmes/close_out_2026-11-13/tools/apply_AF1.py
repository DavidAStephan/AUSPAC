#!/usr/bin/env python3
"""apply_AF1.py --root <tree> -- follow-up batch AF1 of the close-out (research/model_build/programmes/close_out_2026-11-13/LOG.md, "After TXL1"). Three rows.

<tree> is the directory that CONTAINS auspac/ (the repo root, or a workspace copy such as ~/AUSPAC_devws). --root is REQUIRED and every path is
resolved from it, never from __file__, so the script cannot touch the live tree unless it is NAMED as the root.

Edits (every anchor asserted to match exactly once; every file computed in memory first, written only if every anchor held; refuses if AF1 is applied):
  AF1.a  the farm export content au_ags_cx COMPUTED in the build, not typed (it moves with every landing: typed 0.515450, the account's 0.515560)
         model/apply_review_rows.m    cx_co7 = Check IOA's alpha_xag (xiA*ag_xag*basis_xag) on the LAUNCH quarter of the history (dbase_updated.mat, last observed
                                      quarter), tl from the au_tlsp_* of the joint text, tx / ag / s_crent_val from data/io_bridge_coefficients.csv; asserted in [0.45, 0.60]
         probes/io_account_probe.m    the base arm also writes quarter 0 (the launch quarter the simulation starts from) as `base,0,...`
         aux/check_io_account.py      S6 compares au_ags_cx with the formula on the base quarter-0 row; the row is removed from D before account(), so S1-S5 are unchanged;
                                      no quarter-0 row is the S6 finding "re-run auspac/run_sector_probe.sh"
  AF1.b  two provenance tags in blocks/fiscal.m's block report: au_dis_tax `<- DERIVED, ROW TX1: ...` (was unclassified), au_alpha_tr_payg `<- IMPOSED 0 (ROW TX1): ...`
         (was `<- production alpha_tr_tau` although the model value is 0). Report strings only; no model change.
  AF1.c  scenario/scenario_run.m      row govt_debt_gap_pp -> govt_net_debt_pp_gdp = -100*d(AU_W_G_GAP)/4 (pp of ANNUAL GDP, a rise is MORE net debt). The old label has no other
                                      reader outside archive/, scenario/out/ and research evidence (grepped 2026-11-14).
NOT TOUCHED (owed at landing): aux/guard_sweep_allow.txt (the check_io_account S6 allowance, until the probe is re-run on the new joint), every pin and *_report.txt,
the generated joints, auspac_model_object.json, scenario/out/*, the paper.
"""
import argparse, sys
from pathlib import Path

ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
ap.add_argument('--root', required=True, help='directory that contains auspac/ (REQUIRED; never defaults, never __file__)')
args = ap.parse_args()
ROOT = Path(args.root).expanduser().resolve()
A = ROOT / 'auspac'
if not (A / 'model' / 'apply_review_rows.m').is_file():
    sys.exit('REFUSED: %s/auspac/model/apply_review_rows.m not found -- --root must be the directory that contains auspac/' % ROOT)

FILES = {k: A / v for k, v in dict(
    arr='model/apply_review_rows.m', probe='probes/io_account_probe.m', chk='aux/check_io_account.py',
    fis='blocks/fiscal.m', scn='scenario/scenario_run.m').items()}
T = {k: p.read_text(encoding='utf-8') for k, p in FILES.items()}
for k, t in T.items():
    if 'ROW AF1' in t:
        sys.exit('REFUSED: row AF1 is already applied (%s contains "ROW AF1")' % FILES[k])
LOG = []


def once(key, old, new, what):
    n = T[key].count(old)
    assert n == 1, 'AF1 anchor for "%s" in %s matched %d times (want 1)' % (what, FILES[key].name, n)
    T[key] = T[key].replace(old, new)
    LOG.append('%-22s %s' % (FILES[key].name, what))


# ---------------------------------------------------------------------------------------------------------------- AF1.a  apply_review_rows.m
once('arr', "cx_co7 = 0.515450; d_co7 = 0.480509;   % cx_co7: Check IOA alpha_xag on the live dump (CO7 spec 3.1); d_co7: tools/co7_t0.py (evidence/co7_t0.txt)\n",
r"""% ROW AF1.a (2026-11-14): cx_co7 is COMPUTED here, not typed. It is Check IOA's alpha_xag (xiA*ag_xag*basis_xag, auspac/aux/check_io_account.py account()) evaluated on the LAUNCH
% quarter of the history: the quarter auspac_baseline launches the simulation from, which io_account_probe.m writes as quarter 0 of its base arm (S6 holds the joint's au_ags_cx to it at
% 1e-6). The data are the demand legs and AU_Q_AG of dbase_updated.mat at its last observed quarter; the labour-tax rates tl are the au_tlsp_* assignments of the joint text being edited;
% the tax, farm-content and rent-share coefficients are data/io_bridge_coefficients.csv (the file Check IOA reads). [superseded] cx_co7 = 0.515450, typed from the dump's quarter 1,
% which moves with every landing (0.515560 on TXL1: the wall missed). d_co7: tools/co7_t0.py (evidence/co7_t0.txt).
assert(nargin >= 2 && ~isempty(root), 'apply_review_rows ROW AF1.a: root is required -- au_ags_cx is computed from data/dbase_updated.mat');
af_cf = readtable(fullfile(fileparts(root), 'data', 'io_bridge_coefficients.csv'), 'TextType', 'string');   % root is auspac/; the bridge is the repo-level data/ (as nmk_io_contents.m reads it)
af_v = @(k) af_cf.value(find(af_cf.coefficient == k, 1));
af_k = {'s_crent_val', 'tax_c', 'tax_cnr', 'tax_ibx', 'tax_ih', 'tax_g', 'tax_gi', 'tax_xoth', 'tax_xres', 'tax_xag', 'ag_c', 'ag_cnr', 'ag_ibx', 'ag_ih_io', 'ag_g', 'ag_gi_io', 'ag_xoth', 'ag_xres', 'ag_xag'};
for k = 1:numel(af_k), assert(nnz(af_cf.coefficient == af_k{k}) == 1 && isfinite(af_v(af_k{k})), 'apply_review_rows ROW AF1.a: %s is not exactly once in io_bridge_coefficients.csv', af_k{k}); end
af_s = af_v('s_crent_val'); af_rent = @(n) (af_v([n '_c']) - (1 - af_s)*af_v([n '_cnr']))/af_s;   % the rent leg, the bridge's own split (Check IOA's rent())
af_tn = {'cnr', 'crent', 'ibx', 'ih', 'gc', 'gi', 'x'}; af_t = zeros(1, numel(af_tn));
for k = 1:numel(af_tn)
    af_tk = regexp(txt, ['(?<![A-Za-z0-9_])au_tlsp_' af_tn{k} '\s*=\s*([-0-9.eE+]+)\s*;'], 'tokens');
    assert(numel(af_tk) == 1, 'apply_review_rows ROW AF1.a: au_tlsp_%s is not exactly one numeric assignment in the joint (found %d)', af_tn{k}, numel(af_tk));
    af_t(k) = str2double(af_tk{1}{1});
end
% the ten legs, in Check IOA's order: cnr crent ibnm ibm ih g gi xnr xres xag (tl: the TLS rate of each; ibnm and ibm share au_tlsp_ibx, xnr / xres / xag share au_tlsp_x)
af_tl = af_t([1 2 3 3 4 5 6 7 7 7]);
af_tx = [af_v('tax_cnr') af_rent('tax') af_v('tax_ibx') af_v('tax_ibx') af_v('tax_ih') af_v('tax_g') af_v('tax_gi') af_v('tax_xoth') af_v('tax_xres') af_v('tax_xag')];
af_ag = [af_v('ag_cnr') af_rent('ag') af_v('ag_ibx') af_v('ag_ibx') af_v('ag_ih_io') af_v('ag_g') af_v('ag_gi_io') af_v('ag_xoth') af_v('ag_xres') af_v('ag_xag')];
af_bas = (1 - af_tl)./(1 - af_tx);   % the bridge is per basic-price $, the components are purchasers'-price volumes
af_db = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
af_ib = 'AU_IB_NM'; if any(strcmp(af_db.name, 'AU_IB')), af_ib = 'AU_IB'; end   % mirrors check_io_account.legs(): AU_IB - AU_IB_M when AU_IB exists, else AU_IB_NM
af_n = {'AU_HH_COR', 'AU_C_RENT_K', 'AU_IB_M', af_ib, 'AU_IH', 'AU_G', 'AU_IG', 'AU_X_NR', 'AU_X_RES', 'AU_X_AG', 'AU_Q_AG'};
assert(all(ismember(af_n, af_db.name)), 'apply_review_rows ROW AF1.a: dbase_updated lacks a demand leg or AU_Q_AG');
af_H = zeros(af_db.nobs, numel(af_n)); for k = 1:numel(af_n), af_H(:, k) = af_db{af_n{k}}.data; end
af_r = find(all(isfinite(af_H), 2), 1, 'last'); assert(~isempty(af_r), 'apply_review_rows ROW AF1.a: no quarter of dbase_updated has every demand leg and AU_Q_AG');
af_h = af_H(af_r, :); af_ibnm = af_h(4); if strcmp(af_ib, 'AU_IB'), af_ibnm = af_h(4) - af_h(3); end
af_F = [af_h(1) - af_h(2), af_h(2), af_ibnm, af_h(3), af_h(5:10)];
cx_co7 = (af_h(11)/sum(af_ag.*af_bas.*af_F))*af_ag(end)*af_bas(end);   % xiA*ag_xag*basis_xag
assert(isfinite(cx_co7) && cx_co7 >= 0.45 && cx_co7 <= 0.60, 'apply_review_rows ROW AF1.a: the computed farm export content au_ags_cx = %g is outside the plausible [0.45, 0.60] (typed 0.515450 at CO7): read the launch-quarter legs before building', cx_co7);
fprintf('apply_review_rows ROW AF1.a: au_ags_cx = %.6f computed on the launch quarter %s of the history (Check IOA S6 holds the dump quarter 0 to it at 1e-6)\n', cx_co7, char(af_db.dates(af_r)));
d_co7 = 0.480509;   % d_co7: tools/co7_t0.py (evidence/co7_t0.txt)
""", 'cx_co7 computed from the launch quarter (was typed 0.515450); plausibility wall; fprintf')
once('arr', "farm VA per $ of farm exports = Check IOA alpha_xag (asserted there, S6)\\n'",
     "farm VA per $ of farm exports = Check IOA alpha_xag on the launch quarter, COMPUTED in this build (ROW AF1.a; asserted there, S6)\\n'",
     'au_ags_cx comment in the joint text')

# ---------------------------------------------------------------------------------------------------------------- AF1.a  io_account_probe.m
once('probe', "    for t = 1:T, fprintf(fid,'%s,%d,%s\\n', A{a,1}, t,",
r"""    if a == 1   % ROW AF1.a: quarter 0 of the base arm = the LAUNCH quarter the simulation starts from (the last history observation, in the initial condition); Check IOA S6 evaluates the build's au_ags_cx on it. The exogenous columns are not defined there (NaN).
        D0 = nan(1, numel(V)+numel(X0)); for i = 1:numel(V), D0(i) = s{V{i}}(lastB).data; end
        fprintf(fid,'%s,0,%s\n', A{a,1}, strjoin(arrayfun(@(v) sprintf('%.17g',v), D0, 'UniformOutput', false), ','));
    end
    for t = 1:T, fprintf(fid,'%s,%d,%s\n', A{a,1}, t,""", 'base arm writes quarter 0 (launch quarter) before quarter 1')

# ---------------------------------------------------------------------------------------------------------------- AF1.a  check_io_account.py
once('chk', "equals this account's own live farm export content alpha_xag = xiA*ag_xag*basis_xag,\n      computed from the dump's base Q1, to 1e-6 relative (CO7 spec 3.4). The constant is read from the live .mod, so a superseded launch ratio fails here instead of standing",
     "equals this account's own farm export content alpha_xag = xiA*ag_xag*basis_xag,\n      computed from the dump's LAUNCH row (base, quarter 0: the last history observation the simulation starts from, ROW AF1.a), to 1e-6 relative (CO7 spec 3.4). The build COMPUTES the\n      constant from the same quarter of the history (apply_review_rows.m); it is read here from the live .mod, so a stale one fails instead of standing. A dump with no quarter-0 row is an S6 finding.\n      The quarter-0 row is removed from the arms before the account runs, so S1-S5 never see it",
     'docstring S6 sentence')
once('chk', "def account(D, p, c):\n", "def account(D, p, c, L0=None):   # L0: the launch row (ROW AF1.a), only for the S6 content; the arms D carry quarters 1.. only\n", 'account(): launch-row argument')
once('chk', "    return out, col, dict(xiM=xiM, xiA=xiA, cx=alpha['xag'])\n",
     "    cx0 = float('nan')\n"
     "    if L0 is not None:   # ROW AF1.a: the build's formula (apply_review_rows.m) on the launch row: xiA at quarter 0, alpha_xag = xiA*ag_xag*basis_xag\n"
     "        f0 = legs(L0); cx0 = L0['AU_Q_AG']/sum(ag[k]*basis[k]*f0[k] for k in f0)*ag['xag']*basis['xag']\n"
     "    return out, col, dict(xiM=xiM, xiA=xiA, cx=alpha['xag'], cx0=cx0)\n", 'account(): cx0 on the launch row')
once('chk', "    out, col, xi = account(D, p, c); F = []\n",
     "    L0 = D['base'].pop(0, None)     # ROW AF1.a: quarter 0 is the launch row; removed BEFORE account() so S1-S5 (arms zipped against base by quarter) are unchanged\n"
     "    out, col, xi = account(D, p, c, L0); F = []\n", 'main(): quarter-0 row removed from D')
once('chk', "    if not mc: F.append('S6 au_ags_cx is not assigned in the live joint')\n    else:\n        cx_live = float(mc.group(1)); S6 = abs(cx_live - xi['cx'])/xi['cx']\n",
     "    S6 = float('nan')\n"
     "    if not mc: F.append('S6 au_ags_cx is not assigned in the live joint')\n"
     "    elif L0 is None: F.append('S6 the dump has no launch row (quarter 0): re-run auspac/run_sector_probe.sh')\n"
     "    elif not math.isfinite(xi['cx0']): F.append('S6 the launch row (quarter 0) does not give a finite farm export content: re-run auspac/run_sector_probe.sh')\n"
     "    else:\n"
     "        cx_live = float(mc.group(1)); S6 = abs(cx_live - xi['cx0'])/xi['cx0']\n", 'S6: launch row, no-launch-row finding')
once('chk', "        if S6 > CX_REL: F.append('S6 au_ags_cx = %.6f but the live farm export content alpha_xag = %.6f (relative gap %.2e, wall %.0e): re-calibrate the constant' % (cx_live, xi['cx'], S6, CX_REL))\n",
     "        if S6 > CX_REL: F.append('S6 au_ags_cx = %.6f but the launch-quarter farm export content alpha_xag = %.6f (relative gap %.2e, wall %.0e): the build computes it, so rebuild the joint and re-run auspac/run_sector_probe.sh' % (cx_live, xi['cx0'], S6, CX_REL))\n",
     'S6 message')
once('chk', "'launch ratios imports %.4f farm %.4f; farm export content alpha_xag (= au_ags_cx) %.6f' % (xi['xiM'], xi['xiA'], xi['cx'])",
     "'Q1 ratios imports %.4f farm %.4f; Q1 farm export content %.6f; launch-quarter farm export content alpha_xag (= au_ags_cx) %.6f' % (xi['xiM'], xi['xiA'], xi['cx'], xi['cx0'])",
     'report line: launch-quarter content')
once('chk', "au_ags_cx = alpha_xag %.6f (rel gap %.1e, wall %.0e); control fires at %.3f $bn' % (max(S1, Sd), len(arms), WALL, len(pats), xi['cx'], S6, CX_REL, Sp)",
     "au_ags_cx = the launch-quarter farm export content %.6f (rel gap %.1e, wall %.0e); control fires at %.3f $bn' % (max(S1, Sd), len(arms), WALL, len(pats), xi['cx0'], S6, CX_REL, Sp)",
     'PASS line wording')

# ---------------------------------------------------------------------------------------------------------------- AF1.b  fiscal.m report strings
once('fis', "    fprintf(fid, '  %-24s = %+.16g   <- %s\\n', f7map{k,2}, pval(f7map{k,2}), src_);\n",
     "    if strcmp(f7map{k,2}, 'au_alpha_tr_payg'), src_ = 'IMPOSED 0 (ROW TX1): the ported production alpha_tr_tau is overridden; the tax is netted once, in disposable income'; end   % ROW AF1.b: the model value is the override, so the tag must not read `production`\n"
     "    fprintf(fid, '  %-24s = %+.16g   <- %s\\n', f7map{k,2}, pval(f7map{k,2}), src_);\n", 'port loop: au_alpha_tr_payg tag IMPOSED 0 (ROW TX1)')
once('fis', "   <- ROW TX1: sf_k (%.2f, consumption.m) - labour share of w_sav x au_alpha_wth_payg; the payable leg of AU_YH_DIS_REP\\n'",
     "   <- DERIVED, ROW TX1: sf_k (%.2f, consumption.m) - labour share of w_sav x au_alpha_wth_payg; the payable leg of AU_YH_DIS_REP (ROW AF1.b: the tag starts DERIVED for the provenance table)\\n'",
     'au_dis_tax tag starts DERIVED')

# ---------------------------------------------------------------------------------------------------------------- AF1.c  scenario_run.m
once('scn', "      'govt_debt_gap_pp', @(a, b) a.AU_W_G_GAP(rs).data - b.AU_W_G_GAP(rs).data; ...\n",
     "      'govt_net_debt_pp_gdp', @(a, b) -100*(a.AU_W_G_GAP(rs).data - b.AU_W_G_GAP(rs).data)/4; ...   % ROW AF1.c: AU_W_G_GAP is the government's net WEALTH as a fraction of QUARTERLY nominal GDP (au_w_G_ss = -0.9), so -100/4 x its change is percentage points of ANNUAL GDP and a rise is MORE net debt. [superseded] 'govt_debt_gap_pp' = the raw wealth gap (opposite sign, a fraction, not pp)\n",
     'row govt_debt_gap_pp -> govt_net_debt_pp_gdp (pp of annual GDP, + = more debt)')

# ---------------------------------------------------------------------------------------------------------------- write
for k, p in FILES.items():
    p.write_text(T[k], encoding='utf-8')
print('apply_AF1: rows AF1.a, AF1.b, AF1.c applied under %s' % A)
for l in LOG:
    print('  edit  ' + l)
print('OWED AT LANDING (not touched): re-run auspac/run_sector_probe.sh on the rebuilt joint (the probe now writes quarter 0; Check IOA S6 reports "no launch row" until then);')
print('  remove the check_io_account S6 allowance from aux/guard_sweep_allow.txt; the build moves au_ags_cx (0.515450 -> the launch-quarter value) and X_AU_AGSREF history with it;')
print('  fiscal block report + provenance pin (au_dis_tax -> LAUNCH/NORMALISATION, au_alpha_tr_payg -> CALIBRATED) after the next fiscal block run; scenario/out/* rename the row on the next scenario run.')
