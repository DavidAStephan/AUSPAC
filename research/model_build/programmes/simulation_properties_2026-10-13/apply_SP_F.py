#!/usr/bin/env python3
"""apply_SP_F.py -- ROW SP.F (R229, PREREG_SP_F_B1.md; register §1.-832): taxes in the consumption target the FR-BDF way -- through the present
value of AFTER-TAX income. blocks/consumption.m: the PAYG gap's history is the OBSERVED household tax rate on COE (ABS 5206, data/
au_household_tax_rate_q.csv, deviation from its 1995Q1+ mean) instead of the synthetic recursion; its persistence is ESTIMATED each vintage (R89:
adopted iff |t| >= 1.96; the output-gap loading likewise, else the ported anchor stands); the belief weight au_c_tw_tau is the after-tax scale
-0.70 (labour income taxed: SP.F stage A); the new parameter au_c_pvtax = -0.70 * the PV weight of the gap under its belief law (the AU_PV_YH
formula), DERIVED and asserted. blocks/consumption.mod: the live target reads au_c_pvtax*AU_TAU_PAYG_GAP(-1) in place of the separate
contemporaneous term. Usage: apply_SP_F.py [--root <auspac dir>] [--dry]. Anchors asserted once; sentinel ROW SP.F."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_F: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
D, M = 'blocks/consumption.mod', 'blocks/consumption.m'
assert 'ROW SP.F' not in (root / D).read_text(encoding='utf-8'), 'apply_SP_F: sentinel present'
# ---- consumption.mod
rep(D, "               + au_c_tw_tau*AU_TAU_PAYG_GAP\n  // ⭑⭑⭑ M6 STAGE 7 STEP G",
       "  // ⭐ ROW SP.F (R229, register §1.-832): the PAYG (personal income tax) gap enters through the PRESENT VALUE of after-tax income, the\n"
       "  // FR-BDF way: au_c_pvtax = au_c_tw_tau (-0.70, the after-tax scale) x the gap's PV weight under its belief law (consumption.m derives\n"
       "  // and asserts it), read LAGGED as AU_PV_YH's legs are. It replaces the separate contemporaneous au_c_tw_tau*AU_TAU_PAYG_GAP term.\n"
       "               + au_c_pvtax*AU_TAU_PAYG_GAP(-1)\n  // ⭑⭑⭑ M6 STAGE 7 STEP G")
rep(D, "au_c_tw_yh\nau_c_tw_tau\n", "au_c_tw_yh\nau_c_tw_tau\nau_c_pvtax   // ROW SP.F: the PAYG gap's live-target loading = au_c_tw_tau x its PV weight (DERIVED in consumption.m)\n")
rep(D, "au_c_tw_i = -0.01;  au_c_tw_pi = 0.01;  au_c_tw_yh = 1.0;  au_c_tw_tau = -0.24;",
       "au_c_tw_i = -0.01;  au_c_tw_pi = 0.01;  au_c_tw_yh = 1.0;  au_c_tw_tau = -0.10;  au_c_pvtax = -0.10;   // ROW SP.F v2: both set in consumption.m")
# ---- consumption.m: the observed history and the estimated law
rep(M, """taug = nan(size(ygap)); taug(okg(1)) = 0;
for t = okg(1)+1:okg(end)
    taug(t) = pprod('rho_tau_PAYG')*taug(t-1) + pprod('alpha_tau')*ygap(t-1);
end
dbase.AU_TAU_PAYG_GAP = dseries(taug, dbase.dates(1), 'AU_TAU_PAYG_GAP');
dbase.res_c_taupayg   = dseries(zeros(size(yh)), dbase.dates(1), 'res_c_taupayg');""",
"""% ⭐ ROW SP.F (R229, register §1.-832): [superseded: the synthetic recursion above] the history is the OBSERVED household income-tax rate
% on compensation of employees (ABS 5206 SA, data/au_household_tax_rate_q.csv, built by data/build_household_tax_rate.py), as a deviation
% from its 1995Q1+ mean. SP.F stage A: the synthetic series correlated -0.11 with it and was ~10x too smooth.
sfT = readtable(fullfile('..', '..', 'data', 'au_household_tax_rate_q.csv'), 'TextType', 'string');
sfq = string(dbase.dates.strings); sfq = sfq(:); [sfok, sfloc] = ismember(sfq, sfT.quarter);
taur = nan(size(ygap)); taur(sfok) = sfT.tau_coe(sfloc(sfok));
sfin = isfinite(taur) & (1:numel(taur))' >= find(sfq == "1995Q1", 1);
taug = taur - mean(taur(sfin));
% the law, ESTIMATED each vintage on the observed gap (R89: adopted iff |t| >= 1.96; otherwise the ported anchor stands)
sft = find(sfin & [false; isfinite(taug(1:end-1))] & [false; isfinite(ygap(1:end-1))]);
sfX = [ones(numel(sft),1) taug(sft-1) ygap(sft-1)]; sfb = sfX \\ taug(sft); sfe = taug(sft) - sfX*sfb;
sfse = sqrt(diag((sfe'*sfe/(numel(sft)-3))*inv(sfX'*sfX))); sft_rho = sfb(2)/sfse(2); sft_a = sfb(3)/sfse(3);
if abs(sft_rho) >= 1.96, port.rho_tau_PAYG = sfb(2); end
if abs(sft_a) >= 1.96, port.alpha_tau = sfb(3); end
fprintf('ROW SP.F tax law on the observed gap (T %d): rho %.4f (t %.2f) %s | alpha %.4f (t %.2f) %s\\n', numel(sft), sfb(2), sft_rho, ...
        ternary_str(abs(sft_rho) >= 1.96, 'ADOPTED', 'anchor kept'), sfb(3), sft_a, ternary_str(abs(sft_a) >= 1.96, 'ADOPTED', 'anchor kept'));
taug(~isfinite(taug)) = 0;
dbase.AU_TAU_PAYG_GAP = dseries(taug, dbase.dates(1), 'AU_TAU_PAYG_GAP');
sfres = [0; taug(2:end) - port.rho_tau_PAYG*taug(1:end-1) - port.alpha_tau*ygap(1:end-1)]; sfres(~isfinite(sfres)) = 0;   % the live law: alpha on Y_GAP(t-1)
dbase.res_c_taupayg   = dseries(sfres, dbase.dates(1), 'res_c_taupayg');""")
rep(M, "set_param_value('au_c_tw_tau', direct_tau);",
"""% ⭐ ROW SP.F (R229): the belief weight is the AFTER-TAX scale (labour income taxed; SP.F stage A: host -1.12, long run -0.72, never rejecting
% -0.70), not production's a_c_PAYG; the live target reads its PV through au_c_pvtax.
% ⭐ v2 (R230, §1.-834): the BELIEF weight equals the live PV loading, so the expectation forecasts the SAME present-value term the target
% carries (FR-BDF: an expectation of the PV). v1 put -0.70 on the belief target and a tax rise RAISED consumption (§1.-833).
sf_k = -0.70;
sf_w = (1 - pprod('beta_c')) * pval('rho_tau_PAYG') / (1 - pprod('beta_c')*pval('rho_tau_PAYG'));   % the AU_PV_YH formula on the gap's belief AR
set_param_value('au_c_pvtax', sf_k * sf_w);
set_param_value('au_c_tw_tau', sf_k * sf_w);
assert(abs(pval('au_c_pvtax') - sf_k*(1 - pprod('beta_c'))*pval('rho_tau_PAYG')/(1 - pprod('beta_c')*pval('rho_tau_PAYG'))) < 1e-14 && pval('au_c_pvtax') < 0, ...
    'ROW SP.F: au_c_pvtax is not the after-tax scale times the PV weight of the gap under its belief law.');
assert(pval('au_c_tw_tau') == pval('au_c_pvtax'), 'ROW SP.F v2: the belief weight must equal the live PV loading.');
fprintf('ROW SP.F v2: after-tax scale %.2f x PV weight %.6f (beta_c %.3f, rho %.4f) -> au_c_pvtax = au_c_tw_tau = %.6f\\n', sf_k, sf_w, pprod('beta_c'), pval('rho_tau_PAYG'), pval('au_c_pvtax'));""")
# ---- v3 (R231, §1.-836): the host's current-income leg reads AFTER-tax labour income (the ECB-BASE hand-to-mouth channel on disposable labour income)
rep(D, "  + alpha_c_wb*diff(AU_WB_L(-1))",
       "  // ⭐ ROW SP.F v3 (R231, register §1.-836): the wage-bill leg reads AFTER-tax labour income AU_WT_H_REAL_GAP (= AU_WB_L + au_alpha_wth_payg*\n"
       "  // AU_TAU_PAYG_GAP(-1) + res), the current-income channel FR-BDF / ECB-BASE carry (ECB-BASE: hand-to-mouth on disposable labour income).\n"
       "  + alpha_c_wb*diff(AU_WT_H_REAL_GAP(-1))")
rep(D, "AU_WEALTH_GAP   // ROW SP.E: AU_WT_H_REAL_GAP, AU_PROP_H_REAL_GAP, AU_TR_H_FISC left with their legs (an unused varexo is a strict-preprocessing error)\n",
       "AU_WEALTH_GAP   // ROW SP.E: AU_WT_H_REAL_GAP, AU_PROP_H_REAL_GAP, AU_TR_H_FISC left with their legs (an unused varexo is a strict-preprocessing error)\n"
       "AU_WT_H_REAL_GAP   // ROW SP.F v3: back -- read by the host's after-tax wage-bill leg\n")
if 'function out = ternary_str' not in (E.get(M) or ''):
    E[M] = E[M].rstrip('\n') + "\n\nfunction out = ternary_str(c, a, b)\n% ROW SP.F helper.\nif c, out = a; else, out = b; end\nend\n"
if DRY: print('apply_SP_F: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_F: edited', root / rel)
