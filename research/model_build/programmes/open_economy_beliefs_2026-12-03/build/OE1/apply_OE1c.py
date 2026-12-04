#!/usr/bin/env python3
"""apply_OE1c.py -- programme OB, row OE1, form (c): a level step in the import target (specs/OE1_SPEC.md sections 2, 3, 10; register 1.-1238).

    python3 apply_OE1c.py <tree root> --date <YYYYQn>   edit <tree>/auspac/blocks/imports.mod and imports.m (the date is P1's dateA, never typed)
    python3 apply_OE1c.py <tree root> --post            after the pilot: the generated joint carries the step (read-only)
    python3 apply_OE1c.py <tree root> --date <q> --dry  print the diff, write nothing

<tree root> is a repository root (the live tree at LAND, ~/AUSPAC_devws at the W1 read). Every anchor is a literal asserted EXACTLY ONCE; a tree
that already carries AU_M_SHIFT or au_imp_tar_shift is REFUSED (idempotence). Nothing else is edited. The script writes where its argument points
(not where this file lives), so a workspace run never touches the live tree.

WHAT IT BUILDS (section 2 (c), section 3 'The shift term'):
  imports.mod  varexo AU_M_SHIFT (0 before the date, 1 from it; the projection holds the launch value, 1); parameter au_imp_tar_shift; the target
               AU_M_tmp = au_imp_tar_const + au_imp_tar_shift*AU_M_SHIFT + ... (fraction class: a log difference times a 0/1 series, no bridge)
  imports.m    the 0/1 series after `dbase.AU_M_tmp = log(dbase.AU_M);`, from ONE named date constant; before PASS 1 an assert that the least-squares
               date on the target's own rows (row 20 to row T-12, the probe's rule A) IS that constant, and that the new name is in no substring
               relation with another parameter (dyn_ols resolves by substring, Check D); au_imp_tar_shift estimated beside the constant in both
               passes (:184, :196-197); its value and a classical s.e. (a scale) in the block report (:323). The cherrypick list (:356) needs no
               change: AU_M_SHIFT is an exogenous of AU_IMP_TARGET, which is already listed (asserted present, not edited).
  The speeds are NOT edited: imports.m's ROW E1-m two-step re-fits them on the new target in the pilot (R89, K4).

GREP FOR TOOLS THAT REWRITE OR ZERO THE AU_M_O EQUATION BY PATTERN (spec section 10 trap; run 2026-12-03 over auspac/probes, auspac/scenario,
auspac/aux, auspac/parity, auspac/model/*.m, auspac/gates, auspac/*.m, auspac/*.sh for AU_M_O | au_imp_tar_const | AU_IMP_TARGET | AU_M_tmp):
  auspac/parity/auspac_baseline.m:363       the re-base row res_AU_M_O (mode 'T'): reads the dbase AU_M_O history, so a step constant over the window
                                            moves its add-factor by -(change in constant + delta) -- section 3's identity; oe1_identity.m asserts it
  auspac/parity/phase_attribution.m:642,659 decomp_target('AU_M_O') lists the legs AU_IAD_L, AU_RPM_*_GAP, AU_Y_GAP: the step is identical in a
                                            shock run and its no-shock run, so its leg is exactly zero there; no edit (a diagnostic, not a gate)
  auspac/probes/target_level_probe.m:41     a diagnostic table row (constant, elasticity); does not rewrite the equation
  auspac/probes/trade_price_probe.m:170-178 a regex scan for a RETIRED form (gamma_m_w*AU_S_GAP); unaffected
  auspac/probes/trade_drift_probe.m:69,118  reads d(AU_M_O); the step adds nothing to it on a projection
  auspac/probes/baseline_residual_probe.m:84, w37_nfa_probe.m:77, mce_xcheck_joint_native.mod (a frozen copy), gates/pilot_gate.m:210 (a replication
                                            list): read the target, none rewrites or zeroes it
  auspac/aux/check_auspac_structure.py:404  edits financial.mod's au_w_m*(AU_M_O on a TEXT COPY (a negative control); unaffected
  auspac/scenario, auspac/model/*.m: no hit. No tool found that zeroes or re-branches the target equation.
AT LAND (not this script): Check I counts, param_shadow_pin.txt and coverage_map_pin.txt move (one exogenous, one parameter); the provenance tag
(Check V) of au_imp_tar_shift; make_provenance_table.py only with --check.
"""
import argparse, difflib, os, re, sys

ap = argparse.ArgumentParser()
ap.add_argument('root'); ap.add_argument('--date'); ap.add_argument('--post', action='store_true'); ap.add_argument('--dry', action='store_true')
a = ap.parse_args()
root = os.path.abspath(a.root)
MOD = os.path.join(root, 'auspac', 'blocks', 'imports.mod'); MF = os.path.join(root, 'auspac', 'blocks', 'imports.m')
JOINT = os.path.join(root, 'auspac', 'model', 'consumption_joint.mod')

if a.post:
    j = open(JOINT, encoding='utf-8').read()
    vx = re.search(r'(?ms)^varexo\b(.*?);', j); assert vx, 'post: no varexo block in the joint'
    assert re.search(r'(?m)^\s*AU_M_SHIFT\b', vx.group(1)), 'post: AU_M_SHIFT is not an exogenous of the joint'
    eq = re.search(r"(?m)^\s*AU_M_O\s*=.*$", j); assert eq, 'post: no AU_M_O equation in the joint'
    assert re.search(r'au_imp_tar_shift\*AU_M_SHIFT|AU_M_SHIFT\*au_imp_tar_shift', eq.group(0)), 'post: the AU_M_O equation does not carry the step: ' + eq.group(0)[:200]
    asg = re.findall(r'(?m)^\s*au_imp_tar_shift\s*=\s*([^;]+);', j); assert len(asg) == 1, 'post: au_imp_tar_shift has %d assignment lines' % len(asg)
    v = float(asg[0]); assert v != 0.0 and abs(v) < 1, 'post: au_imp_tar_shift = %r (zero, or not a log step)' % v
    print('OE1c POST: PASS -- AU_M_SHIFT exogenous; AU_M_O carries au_imp_tar_shift*AU_M_SHIFT; au_imp_tar_shift = %.10f' % v)
    sys.exit(0)

assert a.date and re.fullmatch(r'(19|20)\d\dQ[1-4]', a.date), '--date YYYYQn is required (P1 token dateA)'
mod = open(MOD, encoding='utf-8').read(); mf = open(MF, encoding='utf-8').read()
for nm in ('AU_M_SHIFT', 'au_imp_tar_shift', 'ROW OE1'):
    if nm in mod or nm in mf:
        sys.exit('REFUSED: %s already carries %s -- form (c) is applied (or a partial edit is present); restore the tree first' % (root, nm))

TAG = 'ROW OE1 (c), programme OB, register 1.-1238'
def sub1(t, anchor, new, where):
    n = t.count(anchor); assert n == 1, '%s: anchor found %d times (expected exactly 1): %r' % (where, n, anchor[:90]); return t.replace(anchor, new)

# ---------------------------------------------------------------- imports.mod
m2 = mod
m2 = sub1(m2, 'res_AU_M\nres_AU_M_O\nres_AU_IAD_L\n',
          'AU_M_SHIFT   // %s: the import target\'s level step, 0 before %s and 1 from it (fraction class: multiplies a log difference)\nres_AU_M\nres_AU_M_O\nres_AU_IAD_L\n' % (TAG, a.date),
          'imports.mod varexo')
m2 = sub1(m2, 'parameters\nau_imp_tar_const\nau_m_o_drift\n',
          'parameters\nau_imp_tar_const\nau_imp_tar_shift   // %s: the step, estimated with the constant (imports.m)\nau_m_o_drift\n' % TAG, 'imports.mod parameters')
m2 = sub1(m2, 'au_imp_tar_const = 0.0;\n', 'au_imp_tar_const = 0.0;\nau_imp_tar_shift = 0.0;   // %s: placeholder, OVERWRITTEN by dyn_ols in imports.m\n' % TAG,
          'imports.mod values')
m2 = sub1(m2, 'AU_M_tmp = au_imp_tar_const + au_m_abs*AU_IAD_L + au_gamma_m_ne_w*AU_RPM_NE_GAP + au_gamma_m_e_w*AU_RPM_E_GAP',
          'AU_M_tmp = au_imp_tar_const + au_imp_tar_shift*AU_M_SHIFT + au_m_abs*AU_IAD_L + au_gamma_m_ne_w*AU_RPM_NE_GAP + au_gamma_m_e_w*AU_RPM_E_GAP',
          'imports.mod target')

# ---------------------------------------------------------------- imports.m
A_TMP = 'dbase.AU_M_tmp = log(dbase.AU_M);'
NEW_TMP = A_TMP + '''
%% %s (specs/OE1_SPEC.md section 2 (c)): the import target's level step. ONE named date (P1's rule-A date); asserted before PASS 1 to be the
%% least-squares date on the target's own rows. History: 0 before it, 1 from it; the projection holds the launch value 1 (auspac_baseline).
oe1_break = dates('%s');
oe1_kb = find(dbase.dates == oe1_break); assert(numel(oe1_kb) == 1, 'imports ROW OE1: the step date %%s is not a quarter of the dbase', char(oe1_break));
oe1_s = zeros(dbase.nobs, 1); oe1_s(oe1_kb:end) = 1;
dbase.AU_M_SHIFT = dseries(oe1_s, dbase.dates(1), 'AU_M_SHIFT');''' % (TAG, a.date)
A_P1 = "dyn_ols(dbase, {}, {'AU_IMP_TARGET'}, {}, {{'au_imp_tar_const', 'au_m_abs'}}, rangeOLS);"
NEW_P1 = '''%% %s: the date assert. The levels regression of log M less the imposed target terms on a constant and the step, over the target's
%% own rows (rangeOLS less its first quarter: dyn_ols slices ds(rangeOLS), so the (-1) of that quarter falls outside it -- oe1_probe.m SC7),
%% dates from row 20 to row T-12 of those rows (oe1_probe.m rule A). The smallest sum of squares must be at oe1_break.
assert(abs(pval('au_m_abs') - 1) < 1e-15, 'imports ROW OE1: au_m_abs is not the imposed 1 at the date search');
oe1_yh = dbase.AU_YHAT_NM_DEM.data; oe1_yh = [NaN; oe1_yh(1:end-1)];
oe1_y = log(dbase.AU_M.data) - (pval('au_m_abs')*dbase.AU_IAD_L.data + pval('au_gamma_m_ne_w')*dbase.AU_RPM_NE_GAP.data ...
      + pval('au_gamma_m_e_w')*dbase.AU_RPM_E_GAP.data + pval('chi_m_cyc_w')*oe1_yh);
oe1_in = false(dbase.nobs, 1); oe1_in((find(dbase.dates == rangeOLS(1)) + 1):find(dbase.dates == rangeOLS(end))) = true;
oe1_r = find(oe1_in & isfinite(oe1_y)); assert(numel(oe1_r) > 60 && all(diff(oe1_r) == 1), 'imports ROW OE1: the target rows are not one contiguous block');
oe1_ssr = inf(dbase.nobs, 1);
for oe1_i = oe1_r(20):oe1_r(end - 12)
    oe1_X = [ones(numel(oe1_r), 1), double(oe1_r >= oe1_i)]; oe1_e = oe1_y(oe1_r) - oe1_X*(oe1_X\\oe1_y(oe1_r)); oe1_ssr(oe1_i) = oe1_e'*oe1_e;
end
[~, oe1_imin] = min(oe1_ssr);
assert(oe1_imin == oe1_kb, 'imports ROW OE1: the least-squares step date on the target rows is %%s, not the named %%s -- re-read oe1_probe.m before changing the date', ...
       char(dbase.dates(oe1_imin)), char(oe1_break));
oe1_pn = pnames();
for oe1_j = 1:numel(oe1_pn)
    if strcmp(oe1_pn{oe1_j}, 'au_imp_tar_shift'), continue, end
    assert(isempty(strfind(oe1_pn{oe1_j}, 'au_imp_tar_shift')) && isempty(strfind('au_imp_tar_shift', oe1_pn{oe1_j})), ...
           'imports ROW OE1: au_imp_tar_shift and %%s are in a SUBSTRING relation; dyn_ols resolves by substring (Check D)', oe1_pn{oe1_j});
end
dyn_ols(dbase, {}, {'AU_IMP_TARGET'}, {}, {{'au_imp_tar_const', 'au_imp_tar_shift', 'au_m_abs'}}, rangeOLS);   %% %s: the step beside the constant''' % (TAG, TAG)
A_P2 = "{{'au_imp_tar_const'}}, rangeOLS);"
NEW_P2 = "{{'au_imp_tar_const', 'au_imp_tar_shift'}}, rangeOLS);   % " + TAG + """: the step beside the constant, the elasticity imposed
oe1_pi = find(oo_.ols.AU_IMP_TARGET.param_idxs == find(strcmp(M_.param_names, 'au_imp_tar_shift')), 1); oe1_shift_se = oo_.ols.AU_IMP_TARGET.stderr(oe1_pi);   % a SCALE (levels regression)"""
A_REP = "'au_imp_tar_const', pval('au_imp_tar_const'));"
NEW_REP = A_REP + "\nfprintf(fid, '  %-24s = %+.10f   (" + TAG + ": the level step on AU_M_SHIFT from %s; classical s.e. %.4f, a SCALE only -- a levels regression)\\n', 'au_imp_tar_shift', pval('au_imp_tar_shift'), char(oe1_break), oe1_shift_se);"
A_CP = "{'AU_IMP_ECM', 'AU_IMP_TARGET', 'AU_IAD_L', 'AU_IAD_E_L', 'AU_RPM_NE_GAP', 'AU_RPM_E_GAP', ..."
f2 = mf
f2 = sub1(f2, A_TMP, NEW_TMP, 'imports.m AU_M_tmp')
f2 = sub1(f2, A_P1, NEW_P1, 'imports.m PASS 1 (:184)')
f2 = sub1(f2, A_P2, NEW_P2, 'imports.m PASS 2 (:196-197)')
f2 = sub1(f2, A_REP, NEW_REP, 'imports.m report (:323)')
assert f2.count(A_CP) == 1, 'imports.m cherrypick list (:356): anchor found %d times (expected 1; not edited)' % f2.count(A_CP)
assert "'" not in a.date

def show(old, new, name):
    sys.stdout.writelines(difflib.unified_diff(old.splitlines(True), new.splitlines(True), name, name + ' (OE1c)', n=0))
if a.dry:
    show(mod, m2, MOD); show(mf, f2, MF); print('OE1c DRY: no file written'); sys.exit(0)
open(MOD, 'w', encoding='utf-8').write(m2); open(MF, 'w', encoding='utf-8').write(f2)
print('OE1c APPLIED to %s: imports.mod (4 edits), imports.m (4 edits), step from %s' % (root, a.date))
