#!/usr/bin/env python3
"""apply_AB.py --root <tree> -- ROW AB + ROW AB2 (2026-11-24, ruling R470, the principal: "land"; register §1.-1205). Edits SOURCES only; the pilot
rebuilds the joint. Run once per tree: every anchor is asserted exactly once.
ROW AB: the equilibrium real exchange rate's commodity response gets a second, slower part (auspac/model/apply_review_rows.m, after row GA):
    AU_S_BAR  = ... - 100*au_pcib_theta*AU_PCIB_L
    AU_PCIB_L = au_pcib_rho*AU_PCIB_L(-1) + (1 - au_pcib_rho)*AU_PCDV_L          the smoothed change of the trend since the launch
    AU_PCDV_L = AU_PCDV_L(-1) + AU_PCOM_BAR - AU_PCOM_BAR(-1) + res_AU_PCDV_L    the change of the trend since the launch
  au_pcib_theta 0.211 (CALIBRATED by the solved-level rule: the R0 unemployment gap's deviation after a permanent +10 % commodity rise is zero over
  Q361-Q400, tools/a3/solved_level_probe.m, evidence/a3/rv/slv_S2.txt), au_pcib_rho 0.944 (a three-year half-life, CALIBRATED). Tested as
  tools/a3/rv_ab3_patch.py (dev loop RVAB5).
ROW AB2: the foreign-asset leg and the inflation-differential leg of the exchange-rate gap law are set to zero (auspac/blocks/financial.m), and the
  unit-bridge pin's au_s_pi row follows (auspac/aux/unit_bridges_pin.txt)."""
import argparse, os, re
ap = argparse.ArgumentParser(); ap.add_argument('--root', required=True); a = ap.parse_args()
R = os.path.abspath(a.root)
def edit(rel, pairs):
    p = os.path.join(R, rel); t = open(p, encoding='utf-8').read()
    for old, new, what in pairs:
        assert t.count(old) == 1, '%s: %s: anchor occurs %d times' % (rel, what, t.count(old)); t = t.replace(old, new)
    open(p, 'w', encoding='utf-8').write(t); print('apply_AB: %s (%d edit(s))' % (rel, len(pairs)))

AB_BLOCK = r"""% ---- ROW AB (2026-11-24, register §1.-1205, ruling R470): THE EQUILIBRIUM REAL EXCHANGE RATE'S COMMODITY RESPONSE GETS A SECOND, SLOWER PART. After a
% permanent commodity rise the model kept a standing unemployment gap (-0.064 pp at 100 years in R0 on RVL1) and the target-anchored wage law turned it into
% standing inflation, which forward wall W3e reads (R468; research/model_build/programmes/close_out_2026-11-13/ROW_AB_EXCHANGE_RATE_REVIEW_2026-11-24.md).
% The direct part au_theta_rer_com stays as ported, on impact; the second part reads the change of the commodity TREND since the launch, smoothed at
% au_pcib_rho (a three-year half-life, CALIBRATED): AU_S_BAR ... - 100*au_pcib_theta*AU_PCIB_L. au_pcib_theta is CALIBRATED by a stated rule: the value at
% which the R0 unemployment gap's deviation after a permanent +10 per cent commodity rise is zero over Q361-Q400 (tools/a3/solved_level_probe.m, the solved
% long-run level; 0.211 with the foreign-asset leg off, row AB2). The trend is a random walk with no add-factor in the projection and no other shock moves
% it, so both states are zero on history and on the no-shock path and no other shock's response changes through them. The mining slot is NOT netted:
% mining reads the whole commodity part of the equilibrium rate, the direct part and this one.
for ab_n = {'au_pcib_theta', 'au_pcib_rho', 'AU_PCIB_L', 'AU_PCDV_L', 'res_AU_PCDV_L'}
    assert(isempty(regexp(txt, ['(?<![A-Za-z0-9_])' ab_n{1} '(?![A-Za-z0-9_])'], 'once')), 'apply_review_rows ROW AB: the name %s already exists in the joint', ab_n{1});
end
aab = '-au_ga_on*100*au_ga_theta*AU_ABS_L;';
assert(numel(strfind(txt, aab)) == 1 && ~isempty(regexp(txt, 'AU_S_BAR =  [^\n]*-au_ga_on\*100\*au_ga_theta\*AU_ABS_L;', 'once')), 'apply_review_rows ROW AB: the AU_S_BAR equation');
txt = strrep(txt, aab, ['-au_ga_on*100*au_ga_theta*AU_ABS_L-100*au_pcib_theta*AU_PCIB_L;' newline newline ...
      sprintf('\t[blockname='''',name=''AU_PCIB_L'']') newline sprintf('\tAU_PCIB_L =  au_pcib_rho*AU_PCIB_L(-1)+(1-au_pcib_rho)*AU_PCDV_L;') newline newline ...
      sprintf('\t[blockname='''',name=''AU_PCDV_L'']') newline sprintf('\tAU_PCDV_L =  AU_PCDV_L(-1)+AU_PCOM_BAR-AU_PCOM_BAR(-1)+res_AU_PCDV_L;')]);
n0 = numel(txt); txt = regexprep(txt, '^var\n', ['var' newline sprintf('\tAU_PCIB_L\n\tAU_PCDV_L\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW AB: the two states not declared');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_pcib_theta\n\tau_pcib_rho\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW AB: au_pcib_* not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tres_AU_PCDV_L\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW AB: res_AU_PCDV_L not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf(['au_pcib_theta = 0.211;   // REVIEW ROW AB: CALIBRATED by the solved-level rule (R0 unemployment gap zero at 100 years after a permanent commodity rise); real appreciation per 1 of log commodity trend, the slower part\n' ...
      'au_pcib_rho = 0.944;   // REVIEW ROW AB: CALIBRATED, the speed of the slower part (a three-year half-life)\n']) 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW AB: au_pcib_* not assigned');
"""
edit('auspac/model/apply_review_rows.m', [
    ('% ---- ROW AU2.G3 (2026-11-15', AB_BLOCK + '% ---- ROW AU2.G3 (2026-11-15', 'the row AB block, before row AU2.G3'),
    ("    db.AU_ABS_L = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_ABS_L');",
     "    db.AU_PCIB_L = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_PCIB_L'); db.AU_PCDV_L = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_PCDV_L');   % ROW AB: both states are zero on history\n"
     "    db.AU_ABS_L = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_ABS_L');", 'the history of the two states'),
    ("rows 2.1, 1.4, 4.4, GM, GN, GA, 2.3,", "rows 2.1, 1.4, 4.4, GM, GN, GA, AB, 2.3,", 'the closing message'),
])
edit('auspac/blocks/financial.m', [
    ("    'au_s_pi',            0.002 * S_BRIDGE_PI);   % ⭐ ROW SP.P6b (R275, §1.-907): CALIBRATED 0.2 --",
     "    'au_s_pi',            0 * S_BRIDGE_PI);   % ⭐ ROW AB2 (R470, §1.-1205, 2026-11-24): ZERO -- the leg is removed: its own estimate on the real TWI has the\n"
     "    ... % opposite sign, it has no long-run role, and the two exchange-rate class signs it was kept for (efficiency, cost push) hold without it (dev loop RVAB5).\n"
     "    ... % [superseded 2026-11-24, row AB2] ROW SP.P6b (R275, §1.-907): CALIBRATED 0.2 [superseded] --", 'au_s_pi'),
    ("ri_j_alpha_s_nfa = 5.0e-4;",
     "ri_j_alpha_s_nfa = 0;   % ⭐ ROW AB2 (R470, §1.-1205, 2026-11-24): ZERO -- the foreign-asset leg is removed. It was never identified (the NFA gap is zero on\n"
     "% history), the RBA's small-model equations find no role for net foreign liabilities, the stock is stationary by dilution without it, and with it row AB\n"
     "% had to over-appreciate to offset it (0.273 against 0.211). [superseded 2026-11-24, row AB2] ROW RI.J: 5.0e-4 [superseded]", 'ri_j_alpha_s_nfa'),
])
edit('auspac/aux/unit_bridges_pin.txt', [
    ("au_s_pi    | alpha_s_pi | pct  | frac | pct  | pct  | 20    | EXPECTED | ROW SP.P6b",
     "au_s_pi    | alpha_s_pi | pct  | frac | pct  | pct  | 0     | EXPECTED | ROW AB2 (R470, register §1.-1205, 2026-11-24): au_s_pi = 0, the leg removed; the bridge (100) is unchanged. [superseded 2026-11-24, row AB2] ROW SP.P6b", 'the au_s_pi row'),
])
