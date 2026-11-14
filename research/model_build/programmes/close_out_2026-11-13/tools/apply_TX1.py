#!/usr/bin/env python3
"""apply_TX1.py --root <tree> -- row TX1, LANDING FORM (the income-tax gap in the consumption target, counted four times;
research/model_build/programmes/close_out_2026-11-13/specs/ROW_TX1.md; Tier D form: tools/dev_patch_tx1.py).

<tree> is the directory that CONTAINS auspac/ (the repo root, or a workspace copy such as ~/AUSPAC_devws). --root is REQUIRED and every path is
resolved from it, never from __file__, so the script cannot touch the live tree unless it is NAMED as the root.

Edits, all under <root>/auspac/ (every anchor asserted to match exactly once; every file computed in memory first, written only if every
anchor held; refuses if row TX1 is already applied in any of the files):
  1. blocks/consumption.m    the separate present-value tax term retires: au_c_pvtax = au_c_tw_tau = 0 (kept DECLARED at 0; the live target keeps
                             its `+au_c_pvtax*AU_TAU_PAYG_GAP` term at weight 0, the belief weight is unread), the `< 0` / `==` asserts become `== 0`;
                             sf_k = -0.70 stays as the after-tax scale (fiscal.m reads it for au_dis_tax and asserts it equals this line's value);
                             the old lines stay as `[superseded 2026-11-14, row TX1]` comments.
  2. blocks/fiscal.m         au_alpha_tr_payg = 0 (override after the f7map port, with the other overrides); au_dis_tax derived and asserted
                             = -0.396785 (1e-6); the AU_YH_DIS_REP history twin `yhd(t)` reads +au_dis_tax*gap.
     blocks/fiscal.mod       au_dis_tax declared (+ placeholder value, set in fiscal.m), AU_YH_DIS_REP law reads +au_dis_tax*AU_TAU_PAYG_GAP,
                             au_alpha_tr_payg placeholder 0 (fiscal.m is the source, as for au_rho_wlth / au_kappa_nwy).
  3. blocks/consumption.mod  belief component 5 retires: `component AU_TAU_PAYG_GAP` (pe_c_tau) and the `+ au_c_tw_tau*AU_TAU_PAYG_GAP` term of the belief
                             target AU_HH_TARGET. It is the LAST component (verified from the compiled names: AU_HH_OCOR_L, AU_I_GAP, AU_PI_GAP,
                             AU_YH_RATIO, AU_TAU_PAYG_GAP = components 1..5), so nothing renumbers. AU_TAU_PAYG_GAP stays a var_model MEMBER (state).
  4. gates/pilot_gate.m      WALL 6 row {'component5','AU_TAU_PAYG_GAP','au_c_tw_tau'} deleted.
     pe_eval_names.m         'pe_c_tau' leaves the evaluated-names list.
     probes/mce_wedge_probe.m  consumption host row: the fifth component, kind and coefficient leave the table.
NOT TOUCHED (owed at landing, listed in the run report): *_pin.txt, scenario/DISCLOSURES.txt, every *_report.txt, generated joints.
"""
import argparse, sys
from pathlib import Path

ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
ap.add_argument('--root', required=True, help='directory that contains auspac/ (REQUIRED; never defaults, never __file__)')
args = ap.parse_args()
ROOT = Path(args.root).expanduser().resolve()
A = ROOT / 'auspac'
if not (A / 'blocks' / 'consumption.m').is_file():
    sys.exit('REFUSED: %s/auspac/blocks/consumption.m not found -- --root must be the directory that contains auspac/' % ROOT)

FILES = {k: A / v for k, v in dict(
    cons_m='blocks/consumption.m', cons_mod='blocks/consumption.mod', fis_m='blocks/fiscal.m', fis_mod='blocks/fiscal.mod',
    gate='gates/pilot_gate.m', pen='pe_eval_names.m', probe='probes/mce_wedge_probe.m').items()}
T = {k: p.read_text(encoding='utf-8') for k, p in FILES.items()}
for k, t in T.items():
    if 'ROW TX1' in t:
        sys.exit('REFUSED: row TX1 is already applied (%s contains "ROW TX1")' % FILES[k])
LOG = []


def once(key, old, new, what):
    n = T[key].count(old)
    assert n == 1, 'TX1 anchor for "%s" in %s matched %d times (want 1)' % (what, FILES[key].name, n)
    T[key] = T[key].replace(old, new)
    LOG.append('%-22s %s' % (FILES[key].name, what))


def once_lines(key, first, check, new_lines, what):
    """replace the len(check) consecutive lines that start with `first` (a line prefix, must be unique) and whose successors start with `check`"""
    lines = T[key].split('\n')
    idx = [i for i, l in enumerate(lines) if l.startswith(first)]
    assert len(idx) == 1, 'TX1 anchor for "%s" in %s: first line matched %d times' % (what, FILES[key].name, len(idx))
    i = idx[0]
    for j, c in enumerate(check):
        assert lines[i + j].startswith(c), 'TX1 anchor for "%s": line %d does not start with %r' % (what, i + j + 1, c)
    lines[i:i + len(check)] = new_lines
    T[key] = '\n'.join(lines)
    LOG.append('%-22s %s' % (FILES[key].name, what))


# ---------------------------------------------------------------------------------------------------------------- 1. consumption.m
once_lines('cons_m', 'sf_k = -0.70;', [
    'sf_k = -0.70;',
    "% ⭐ R373 (register §1.-1066)",
    "% than R229's PV from tau_(t-1)",
    'sf_w = (1 - pprod',
    "set_param_value('au_c_pvtax', sf_k * sf_w);",
    "set_param_value('au_c_tw_tau', sf_k * sf_w);",
    "assert(abs(pval('au_c_pvtax')",
    "    'ROW SP.F: au_c_pvtax is not",
    "assert(pval('au_c_tw_tau') == pval('au_c_pvtax')",
    "fprintf('ROW SP.F v2: after-tax scale",
], [
    '% ⭐⭐ ROW TX1 (2026-11-14; research/model_build/programmes/close_out_2026-11-13/specs/ROW_TX1.md): THE SEPARATE PRESENT-VALUE TAX TERM RETIRES. Since row CT (R404)',
    '% the target\'s income leg is disposable income, so the gap reached the target four times (payable leg of AU_YH_DIS_REP through AU_YH_RATIO and AU_PV_YH,',
    '% the after-tax labour leg, the transfers leg, and this direct PV term): a long-run loading of -1.44 against about -0.70. The after-tax scale sf_k = -0.70',
    '% now sits ONCE, in the payable leg of AU_YH_DIS_REP: au_dis_tax = sf_k - (w_l/sum w)*au_alpha_wth_payg (fiscal.m derives and asserts it, and asserts',
    '% that this line\'s sf_k is the value it used). au_c_pvtax and au_c_tw_tau stay DECLARED at 0 (R229, R230, R373 reopened): the live target keeps',
    '% `+au_c_pvtax*AU_TAU_PAYG_GAP` at weight 0, and the belief target and its fifth component (pe_c_tau) are gone from consumption.mod.',
    '% [superseded 2026-11-14, row TX1] the lines below set au_c_pvtax = au_c_tw_tau = sf_k*sf_w (R229 stage A: host -1.12, long run -0.72, never rejecting -0.70).',
    'sf_k = -0.70;   % ROW TX1: still the AFTER-TAX scale; now carried by au_dis_tax in fiscal.m (the payable leg of AU_YH_DIS_REP)',
    '% [superseded 2026-11-14, row TX1] % ⭐ R373 (register §1.-1066): the live target reads the gap at t, so the PV weight is the present value FROM tau_t, (1-beta)/(1-beta*rho) -- one rho fewer',
    '% [superseded 2026-11-14, row TX1] % than R229\'s PV from tau_(t-1), (1-beta)*rho/(1-beta*rho). The belief weight stays equal to it (R230).',
    "% [superseded 2026-11-14, row TX1] sf_w = (1 - pprod('beta_c')) / (1 - pprod('beta_c')*pval('rho_tau_PAYG'));   % the PV of the gap's belief AR, from the current quarter",
    "% [superseded 2026-11-14, row TX1] set_param_value('au_c_pvtax', sf_k * sf_w);  set_param_value('au_c_tw_tau', sf_k * sf_w);   (asserts: R373 PV weight, < 0, belief == live)",
    "set_param_value('au_c_pvtax', 0);",
    "set_param_value('au_c_tw_tau', 0);",
    "assert(pval('au_c_pvtax') == 0, 'ROW TX1: au_c_pvtax must be 0 -- the separate present-value tax term is retired (the after-tax scale lives in au_dis_tax, fiscal.m).');",
    "assert(pval('au_c_tw_tau') == 0, 'ROW TX1: au_c_tw_tau must be 0 -- belief component 5 is retired.');",
    "fprintf('ROW TX1: after-tax scale %.2f now carried by au_dis_tax (fiscal.m); au_c_pvtax = au_c_tw_tau = %g (retired)\\n', sf_k, pval('au_c_pvtax'));",
], 'sf_k kept; au_c_pvtax = au_c_tw_tau = 0; asserts == 0; old lines marked [superseded]')

# ---------------------------------------------------------------------------------------------------------------- 2. fiscal.m / fiscal.mod
FW = "set_param_value('au_alpha_fw_i', 0); set_param_value('au_fw_ve', -0.23128)"
once_lines('fis_m', FW, [FW], [
    T['fis_m'].split('\n')[[i for i, l in enumerate(T['fis_m'].split('\n')) if l.startswith(FW)][0]],
    '% ⭐⭐ ROW TX1 (2026-11-14; research/model_build/programmes/close_out_2026-11-13/specs/ROW_TX1.md): the income-tax gap reached the consumption target four times.',
    '% (a) the transfers leg retires: transfer history has been gross benefits since SP.M1c, so the reference\'s "net transfer income" loading is a duplicate -> au_alpha_tr_payg = 0',
    '% (the f7map port above stays exact; this is a declared override, like au_rho_wlth). (b) the payable leg of AU_YH_DIS_REP reads the gap at au_dis_tax =',
    '% sf_k - (w_l/sum w)*au_alpha_wth_payg, so the after-tax labour leg (au_alpha_wth_payg, kept: R231\'s host leg reads it) and the payable leg together carry',
    '% R229\'s after-tax scale sf_k = -0.70 and nothing more. sf_k is DEFINED in consumption.m (which runs BEFORE this block, so it cannot be read from here as a',
    '% parameter): this block restates it and ASSERTS that consumption.m\'s own `sf_k = ...;` line carries the same value.',
    "set_param_value('au_alpha_tr_payg', 0);",
    'tx1_sf_k = -0.70;',
    "tx1_tok = regexp(fileread('consumption.m'), '^sf_k\\s*=\\s*([-+0-9.]+);', 'tokens', 'lineanchors');   % CWD = auspac/blocks/",
    "assert(numel(tx1_tok) == 1 && str2double(tx1_tok{1}{1}) == tx1_sf_k, 'ROW TX1: consumption.m''s sf_k is not the after-tax scale %.2f this block uses for au_dis_tax.', tx1_sf_k);",
    "set_param_value('au_dis_tax', tx1_sf_k - (pval('au_w_sav_l')/(pval('au_w_sav_l') + pval('au_w_sav_t') + pval('au_w_sav_p')))*pval('au_alpha_wth_payg'));",
    "assert(abs(pval('au_dis_tax') - (-0.396785)) < 1e-6 && pval('au_alpha_tr_payg') == 0, 'ROW TX1: au_dis_tax = %.9f, want -0.396785 (sf_k -0.70 less the labour share 0.758037 x au_alpha_wth_payg -0.4); au_alpha_tr_payg = %g.', pval('au_dis_tax'), pval('au_alpha_tr_payg'));",
    "fprintf('ROW TX1: au_dis_tax = %.9f (sf_k %.2f - labour share x au_alpha_wth_payg %.2f); au_alpha_tr_payg = %g\\n', pval('au_dis_tax'), tx1_sf_k, pval('au_alpha_wth_payg'), pval('au_alpha_tr_payg'));",
], 'au_alpha_tr_payg override 0; au_dis_tax derived + asserted -0.396785; sf_k agreement with consumption.m asserted')
once('fis_m', "/wsum) - E2.AU_TAU_PAYG_GAP(t);   % ROW NL4-E1",
     "/wsum) + pval('au_dis_tax')*E2.AU_TAU_PAYG_GAP(t);   % ROW NL4-E1; ROW TX1: the payable leg at au_dis_tax, was -1",
     'yhd(t) history twin: - gap -> + au_dis_tax*gap')
once('fis_m', "fprintf(fid, '\\n=== DERIVED, STEP F ===\\n');",
     "fprintf(fid, '  ROW TX1 overrides the ported au_alpha_tr_payg above: it is 0 in the model (ported from production alpha_tr_tau by f7map, then overridden; the value printed on its line is the model value).\\n');\n"
     "fprintf(fid, '\\n=== DERIVED, STEP F ===\\n');\n"
     "fprintf(fid, '  %-24s = %+.16g   <- ROW TX1: sf_k (%.2f, consumption.m) - labour share of w_sav x au_alpha_wth_payg; the payable leg of AU_YH_DIS_REP\\n', 'au_dis_tax', pval('au_dis_tax'), tx1_sf_k);",
     'report: au_dis_tax and the override line')

once('fis_mod', 'au_rho_d2y au_a_d2y_to au_alpha_wth_payg\n',
     'au_rho_d2y au_a_d2y_to au_alpha_wth_payg\nau_dis_tax   // ROW TX1: the payable leg of AU_YH_DIS_REP reads the tax gap at sf_k - (w_l/sum w)*au_alpha_wth_payg = -0.396785 (DERIVED and asserted in fiscal.m)\n',
     'au_dis_tax declared')
once('fis_mod', 'au_alpha_wth_payg = -0.4;   // ROW IG7a',
     'au_dis_tax = -0.396785;   // ROW TX1: placeholder equal to the derived value; fiscal.m sets and asserts it\nau_alpha_wth_payg = -0.4;   // ROW IG7a',
     'au_dis_tax placeholder value')
once('fis_mod', 'au_alpha_tr_u = 0.3; au_alpha_tr_payg = -0.4;',
     'au_alpha_tr_u = 0.3; au_alpha_tr_payg = 0;   // ROW TX1: 0 (was -0.4, the reference\'s net-transfer-income loading; transfer history is gross benefits since SP.M1c); fiscal.m ports then overrides',
     'au_alpha_tr_payg placeholder 0')
once('fis_mod', "                      /(au_w_sav_l + au_w_sav_t + au_w_sav_p))\n                - AU_TAU_PAYG_GAP;",
     "                      /(au_w_sav_l + au_w_sav_t + au_w_sav_p))\n"
     "                + au_dis_tax*AU_TAU_PAYG_GAP;   // ROW TX1: the payable leg at au_dis_tax = -0.396785 (was - AU_TAU_PAYG_GAP); the after-tax labour leg (au_alpha_wth_payg) and this leg together carry sf_k = -0.70",
     'AU_YH_DIS_REP: - AU_TAU_PAYG_GAP -> + au_dis_tax*AU_TAU_PAYG_GAP')

# ---------------------------------------------------------------------------------------------------------------- 3. consumption.mod
once_lines('cons_mod', '  component AU_TAU_PAYG_GAP;', [
    '  component AU_TAU_PAYG_GAP;',
    '    auxname pe_c_tau;',
    '    kind dl;   // ROW DB1.4',
    '               // forecast of its future CHANGES',
    '               // the gap (S > 0 at',
], [
    '  // ROW TX1 (2026-11-14, research/model_build/programmes/close_out_2026-11-13/specs/ROW_TX1.md): belief component 5 (`component AU_TAU_PAYG_GAP; auxname pe_c_tau; kind dl;`) RETIRES with the',
    '  // separate present-value tax term (au_c_tw_tau = 0). It was the LAST component, so no later one renumbers. AU_TAU_PAYG_GAP stays a MEMBER of the var_model above (a state).',
], 'component AU_TAU_PAYG_GAP / pe_c_tau removed (component 5, last; nothing renumbers)')
once('cons_mod', "AU_HH_TARGET = AU_HH_OCOR_L + au_c_tw_i*AU_I_GAP + au_c_tw_pi*AU_PI_GAP\n               + au_c_tw_yh*AU_YH_RATIO + au_c_tw_tau*AU_TAU_PAYG_GAP;",
     "AU_HH_TARGET = AU_HH_OCOR_L + au_c_tw_i*AU_I_GAP + au_c_tw_pi*AU_PI_GAP\n               + au_c_tw_yh*AU_YH_RATIO;   // ROW TX1: [superseded 2026-11-14] + au_c_tw_tau*AU_TAU_PAYG_GAP (component 5 retired)",
     'belief target AU_HH_TARGET: tax term removed')

# ---------------------------------------------------------------------------------------------------------------- 4. readers
once('gate', "{'component4','AU_YH_RATIO','au_c_tw_yh'}, ...\n                                                       {'component5','AU_TAU_PAYG_GAP','au_c_tw_tau'}}; ...",
     "{'component4','AU_YH_RATIO','au_c_tw_yh'}}; ...\n  ... % ROW TX1 2026-11-14: the WALL 6 row {'component5','AU_TAU_PAYG_GAP','au_c_tw_tau'} is DELETED -- belief component 5 (pe_c_tau) is retired, au_c_tw_tau = 0.",
     "WALL 6 row component5 deleted")
once('pen', "'pe_yh', 'pe_c_tau', 'AU_I_GAP_LAG'", "'pe_yh', 'AU_I_GAP_LAG'", "'pe_c_tau' removed from names")   # ROW TX1: comments above the brace only
once('probe', "'comps',{{'AU_HH_OCOR_L','AU_I_GAP','AU_PI_GAP','AU_YH_RATIO','AU_TAU_PAYG_GAP'}},'kinds',{{'dd','dl','dl','dl','dl'}}, ...\n    'coef',{{'1','au_c_tw_i','au_c_tw_pi','au_c_tw_yh','au_c_tw_tau'}}",
     "'comps',{{'AU_HH_OCOR_L','AU_I_GAP','AU_PI_GAP','AU_YH_RATIO'}},'kinds',{{'dd','dl','dl','dl'}}, ...   % ROW TX1: component 5 (AU_TAU_PAYG_GAP) retired\n    'coef',{{'1','au_c_tw_i','au_c_tw_pi','au_c_tw_yh'}}",
     'consumption host row: component 5 removed')
# pe_eval_names carries no ROW TX1 marker of its own in code; stamp the file so a second run refuses
T['pen'] = T['pen'].replace("names = {'AU_HH_TARGET', 'pe_ocor',", "% ROW TX1 2026-11-14: 'pe_c_tau' (belief component 5) removed from the list below.\nnames = {'AU_HH_TARGET', 'pe_ocor',", 1)
assert T['pen'].count('ROW TX1') == 1

# ---------------------------------------------------------------------------------------------------------------- write
for k, p in FILES.items():
    p.write_text(T[k], encoding='utf-8')
print('apply_TX1: ROW TX1 applied under %s' % A)
for l in LOG:
    print('  edit  ' + l)
print('OWED AT LANDING (not touched): provenance_pin.txt (au_c_pvtax row, new au_dis_tax row, au_alpha_tr_payg), minted_loadings_verdicts.txt (AU_TAU_PAYG_GAP component5 note),')
print('  coverage_map / identity_history / lr / sector_leak / claims / rulings_index pins, scenario/DISCLOSURES.txt (39, 49, 73 iii), every *_report.txt, the generated joints,')
print('  auspac_model_object.json (export_auspac_model_object), the recalibration, Check H in a clone.')
