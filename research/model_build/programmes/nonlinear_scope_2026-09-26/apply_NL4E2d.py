#!/usr/bin/env python3
"""apply_NL4E2d.py -- ROW NL4-E2d: the private-potential-income base AU_HH_YPOT (specs/SPEC_NL4-E2.md
sec1 E2d, option A per R115) moves the mining-slice factor from its first-order form
(1 - phi_fo_w_qn_m*q) onto the EXACT form (1 - phi_fo_w_qn_m*(exp(q) - 1)), where
q = AU_QNM_CYC - au_ypot_qk*(AU_ELS_L - AU_QM_TREND - au_elsqmt_launch), the expansion point
production itself uses (q = 0). No parameter is added, changed or removed: phi_fo_w_qn_m,
au_ypot_qk and au_elsqmt_launch keep their PORT/READ provenance untouched (spec sec1
"Estimates" -- E2d moves no PARAMETER by construction of the equation; it moves three
ESTIMATES via dyn_ols/sur re-running on the changed AU_HH_YPOT history, which this script does
not perform (D3's assertion below reads the numbers a live pilot run produces)).

T0 (research/model_build/programmes/nonlinear_scope_2026-09-26/nl4_e2_t0.m -> .txt, blob 1e12cb4958064c9bc989f1cd
5578 18bde9f10644 on record L159A): NL4-E2d T0 verdict is BUILD (no-shock max|loaded wedge|
8.2086e-03 exceeds the 1e-4 bar; the worst arm ratio 8.3605e-01 on eps_tot_perm exceeds 0.01).
K-D passes to 1e-6. Arm-L bar is HALF the T0-measured no-shock history max at T=400
(nl4_e2_t0.txt line 169): 4.104304e-03 -- baked in below, never re-derived, never lowered after a
result. T0's Delta const (mean(delta lagged) over rangeOLS, nl4_e2_t0.txt line 42) is
+3.12088e-03 -- also baked in below, cited to that line.

The P63 comment at consumption.mod:856-858 is reworded to the exact form (the repo's
`[superseded ...]` convention: restated, not deleted). Run Check T after the edit (this script's
own static substitute, CHECK_TWIN_CLAIMS-style, scans every NEW string it writes, including this
comment).

D3's Delta-const assertion (au_consumption_tar_const_new - _old == T0's printed Delta const, to
1e-8) needs the OLD (pre-E2d) value of au_consumption_tar_const. dyn_ols updates M_.params LIVE
(dyn_ols.m:154, default update_params=true), so pval('au_consumption_tar_const') called AFTER the
dyn_ols call at consumption.m:347 already returns the NEW (post-edit) estimate -- there is no live
route to the OLD one without a second estimation, which this script does not run. So the OLD value
is instead READ AS A LITERAL from the CURRENT (pre-edit)
simulation/estimation/consumption/parameter-values.inc AT APPLY TIME (this script's own read,
2026-09-27, on the tree as it stands with NL4-E1 already applied but NL4-E2d not yet applied):
au_consumption_tar_const = -0.5321686354872071. That is the method used below -- disclosed here
because the alternative (a second estimation) was not available to this script.

CHECK C-D (consumption.m, WHOLE series, isfinite mask -- broader than the literal `rangeOLS`
window, which is not yet defined at the D3-C-D insertion point (:146); rangeOLS is a strict
SUBSET of the natural finite mask (1995Q1..launch vs the dbase's own 1993Q2..launch start), so
sweeping the broader mask is a STRICTER superset check, not a narrower one):
  * HH_YPOT finite wherever q is finite.
  * exact <= linear + 1e-12 everywhere finite (e^q - 1 >= q, so the exact factor is <= the linear
    factor and HH_YPOT_exact <= HH_YPOT_lin).
  * Arm L: max relative wedge |HH_YPOT - HH_YPOT_lin|/HH_YPOT > 4.104304e-03 (T0's bar).
A second control, inserted immediately after the dyn_ols call at :347, asserts the Delta-const
identity above.

CHECK C-LIVE-SRC (post-edit, MATLAB-free): a static substitute for the spec's full C-LIVE (sec3
item 6, which needs a MATLAB build/compile pass on consumption_joint.mod, not run here). This
script re-reads the EDITED consumption.mod AU_HH_YPOT equation directly and asserts `exp(` occurs
exactly twice and the old bare (un-exponentiated) leg substring occurs 0 times.

Usage: python3 apply_NL4E2d.py [--root <dd_twin dir>]"""
import pathlib, re, sys

R = pathlib.Path(__file__).resolve().parents[2] / 'dd_twin'
if '--root' in sys.argv:
    R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW NL4-E2d'

# T0-measured constants (research/model_build/programmes/nonlinear_scope_2026-09-26/nl4_e2_t0.txt), read at apply time and
# baked in as literals -- never re-derived by this script, never lowered after a result.
ARM_L_BAR = 4.104304e-03      # nl4_e2_t0.txt line 169: "E2d: half of no-shock history max|loaded wedge| (T=400)"
DELTA_CONST = 3.12088e-03     # nl4_e2_t0.txt line 42: "Delta const = mean(delta lagged) over rangeOLS = 0.00312088"

# The OLD (pre-E2d) au_consumption_tar_const, read as a LITERAL from the CURRENT
# simulation/estimation/consumption/parameter-values.inc AT APPLY TIME -- see the module docstring
# for why a second estimation was not available to this script.
_PVFILE = pathlib.Path(__file__).resolve().parents[2] / 'dd_twin' / 'simulation' / 'estimation' / 'consumption' / 'parameter-values.inc'
_m = re.search(r"au_consumption_tar_const\s*=\s*([-\d.eE]+);", _PVFILE.read_text())
if not _m:
    sys.exit('apply_NL4E2d: could not read the CURRENT au_consumption_tar_const from '
              f'{_PVFILE} at apply time -- refusing to guess the old constant')
CONST_OLD = float(_m.group(1))

# Check-T-style claim phrases (dd_twin/aux/check_twin_claims.py CLASS_D_PHRASES and neighbours):
# refuse to write any NEW text that contains one of these. Applied to every `new` string below.
CLAIM_PHRASE_RE = re.compile(
    r'\bhas\s+no\b|\bhad\s+no\b|\bno\s+reader\b|\bnothing\s+(?:reads|drives|feeds)\b|'
    r'\bnot\s+wired\b|\bis\s+absent\b|\bcannot\s+reach\b|\bnever\s+moves\b|'
    r'\bis\s+exogenous\b|\bown\s+residual\b|\bresidual\s+alone\b|\bthere\s+is\s+no\b',
    re.I)


def scan_claims(text, where):
    m = CLAIM_PHRASE_RE.search(text)
    if m:
        sys.exit(f"apply_NL4E2d: {where}: new text carries a Check-T claim phrase ({m.group(0)!r}) -- refused")


def edit(rel, pairs):
    p = R / rel
    t = p.read_text()
    if SENT in t:
        sys.exit(f'apply_NL4E2d: {rel} already carries the sentinel')
    for old, new, n_exp, what in pairs:
        scan_claims(new, f'{rel} ({what})')
        n = t.count(old)
        if n != n_exp:
            sys.exit(f'apply_NL4E2d: {rel}: anchor for {what} found {n} times, expected {n_exp}')
        t = t.replace(old, new)
    p.write_text(t)
    print(f'apply_NL4E2d: edited {rel} ({len(pairs)} anchors)')


# ==================================================================================================
# D1: dd_twin/blocks/consumption.mod -- AU_HH_YPOT's exact mining-slice factor, and the P63 comment
# reworded to match (the [superseded] convention -- restated, not deleted).
# ==================================================================================================
P63_OLD = "  // (1 - phi_fo*w_qn_m*AU_QNM_CYC), zero at launch (AU_QNM_CYC is de-drifted, SS 0).\n"
P63_NEW = (
    "  // (1 - phi_fo*w_qn_m*AU_QNM_CYC), zero at launch (AU_QNM_CYC is de-drifted, SS 0).\n"
    "  // [superseded " + SENT + " 2026-09-27]: the factor below is now the EXACT\n"
    "  // (1 - phi_fo*w_qn_m*(exp(q) - 1)), q the launch-netted mining gap AU_QNM_CYC -\n"
    "  // au_ypot_qk*(AU_ELS_L - AU_QM_TREND - au_elsqmt_launch), first-order identical at the\n"
    "  // same launch-zero expansion point (production's own q = 0).\n"
)
D1_OLD = "  AU_HH_YPOT = exp(AU_YSTAR_L)*(1 - phi_fo_w_qn_m*(AU_QNM_CYC - au_ypot_qk*(AU_ELS_L - AU_QM_TREND - au_elsqmt_launch))) - w_nm_g*AU_G;\n"
D1_NEW = (
    "  AU_HH_YPOT = exp(AU_YSTAR_L)*(1 - phi_fo_w_qn_m*(exp(AU_QNM_CYC - au_ypot_qk*(AU_ELS_L - AU_QM_TREND - au_elsqmt_launch)) - 1)) - w_nm_g*AU_G;   // "
    + SENT + "\n"
)
edit('blocks/consumption.mod', [
    (P63_OLD, P63_NEW, 1, 'P63 comment reworded to the exact form'),
    (D1_OLD, D1_NEW, 1, 'AU_HH_YPOT exact mining-slice factor'),
])

# ==================================================================================================
# D2-D3: dd_twin/blocks/consumption.m -- the history law (D2, must equal D1) and CONTROL C-D (D3),
# inserted right after :146 (finite/exact-linear/arm-L, whole-series) and right after the dyn_ols
# call at :347 (the Delta-const identity, which needs rangeOLS and the LIVE pval()).
# ==================================================================================================
D2_OLD = "dbase.AU_HH_YPOT = dseries(exp(dbase.AU_YSTAR_L.data).*(1 - port.phi_fo_w_qn_m*qrel) - port.w_nm_g*dbase.AU_G.data, dbase.dates(1), 'AU_HH_YPOT');\n"
D2_NEW = (
    "dbase.AU_HH_YPOT = dseries(exp(dbase.AU_YSTAR_L.data).*(1 - port.phi_fo_w_qn_m*(exp(qrel) - 1)) - port.w_nm_g*dbase.AU_G.data, dbase.dates(1), 'AU_HH_YPOT');   % "
    + SENT + ": law = history\n"
)
D3_TAIL_OLD = (
    D2_NEW +
    "assert(all(dbase.AU_HH_YPOT.data(isfinite(dbase.AU_HH_YPOT.data)) > 0), ...\n"
    "    'P52: the private potential-income base must be positive everywhere it is defined.');\n"
)
C_D_BLOCK = (
    "% " + SENT + " CONTROL C-D: the exact mining-slice factor against its retired linear law,\n"
    "% WHOLE series (isfinite mask -- a superset of rangeOLS, defined below at :300).\n"
    "n42d_lin = exp(dbase.AU_YSTAR_L.data).*(1 - port.phi_fo_w_qn_m*qrel) - port.w_nm_g*dbase.AU_G.data;   % retired linear law: controls only, never saved\n"
    "n42d_ok = isfinite(dbase.AU_HH_YPOT.data) & isfinite(n42d_lin);\n"
    "assert(all(isfinite(dbase.AU_HH_YPOT.data(isfinite(qrel)))), 'consumption " + SENT + " C-D: "
    "AU_HH_YPOT is not finite wherever the mining-relative factor q is defined');\n"
    "assert(all(dbase.AU_HH_YPOT.data(n42d_ok) - n42d_lin(n42d_ok) <= 1e-12), 'consumption " + SENT + " "
    "C-D: exact HH_YPOT exceeds its retired linear law -- e^q-1>=q is violated (a sign error)');\n"
    "n42d_relwedge = abs(dbase.AU_HH_YPOT.data(n42d_ok) - n42d_lin(n42d_ok)) ./ abs(dbase.AU_HH_YPOT.data(n42d_ok));\n"
    "n42d_relmax = max(n42d_relwedge);\n"
    f"assert(n42d_relmax > {ARM_L_BAR:.6e}, 'consumption " + SENT + " C-D arm L: max relative wedge "
    f"%.4e does not exceed the T0 bar {ARM_L_BAR:.6e} -- the history equals the retired linear law', n42d_relmax);\n"
    "fprintf('consumption " + SENT + " CONTROL C-D: max relative wedge %.4e (bar "
    + f"{ARM_L_BAR:.4e}" + "), max level wedge %.4e\\n', n42d_relmax, max(abs(dbase.AU_HH_YPOT.data(n42d_ok) - n42d_lin(n42d_ok))));\n"
)
D3_TAIL_NEW = D3_TAIL_OLD + C_D_BLOCK

DOLS_OLD = "dbase = dyn_ols(dbase, {'AU_HH_OCOR_TARGET', 'AU_HH_OCOR_L'}, {'AU_HH_OCOR_TARGET'}, {}, {{'au_consumption_tar_const'}}, rangeOLS);\n"
DOLS_NEW = (
    DOLS_OLD +
    "% " + SENT + " CONTROL C-D (Delta-const): the OLD au_consumption_tar_const, read as a LITERAL\n"
    "% from simulation/estimation/consumption/parameter-values.inc AT APPLY TIME by apply_NL4E2d.py\n"
    "% (a second estimation to recover it live is not available to that script -- see its report).\n"
    f"n42d_const_old = {CONST_OLD!r};\n"
    "n42d_const_new = pval('au_consumption_tar_const');\n"
    "n42d_dconst = n42d_const_new - n42d_const_old;\n"
    f"assert(abs(n42d_dconst - {DELTA_CONST:.8f}) < 1e-8, 'consumption " + SENT + " C-D: "
    "au_consumption_tar_const_new - _old = %.8f, does not match nl4_e2_t0.txt''s printed Delta "
    f"const {DELTA_CONST:.8f} to 1e-8', n42d_dconst);\n"
    "fprintf('consumption " + SENT + " CONTROL C-D (Delta-const): new %.10f - old %.10f = %.8f "
    f"(T0 Delta const {DELTA_CONST:.8f})\\n', n42d_const_new, n42d_const_old, n42d_dconst);\n"
)

edit('blocks/consumption.m', [
    (D2_OLD, D2_NEW, 1, 'AU_HH_YPOT exact history law'),
    (D3_TAIL_OLD, D3_TAIL_NEW, 1, 'CONTROL C-D (finite/exact-linear/arm-L) insertion'),
    (DOLS_OLD, DOLS_NEW, 1, 'CONTROL C-D (Delta-const) insertion after dyn_ols'),
])


# ==================================================================================================
# CHECK C-LIVE-SRC (post-edit, MATLAB-free): the AU_HH_YPOT equation in the just-edited
# consumption.mod carries exp( exactly twice and the old bare (un-exponentiated) leg substring 0
# times. A static substitute for the spec's joint-model-level C-LIVE (needs a MATLAB build/compile
# pass, not run here).
# ==================================================================================================
def check_live_src():
    text = (R / 'blocks/consumption.mod').read_text()
    # matched on the ASSIGNMENT LINE itself, not "[name=...] .. first ;" -- the preceding P63
    # comment block contains an English semicolon ("... from the log base; on the level base ...")
    # that would truncate a bracket-to-semicolon span short of the actual equation.
    m = re.search(r"\n  AU_HH_YPOT = (.*?;)", text, re.S)
    if not m:
        sys.exit('apply_NL4E2d: C-LIVE-SRC: AU_HH_YPOT equation not found in consumption.mod')
    eq = m.group(1)
    n_exp = eq.count('exp(')
    if n_exp != 2:
        sys.exit(f'apply_NL4E2d: C-LIVE-SRC FAILED: exp( occurs {n_exp} times in the AU_HH_YPOT '
                  f'equation, expected exactly 2')
    old_bare = '(1 - phi_fo_w_qn_m*(AU_QNM_CYC -'
    if old_bare in eq:
        sys.exit('apply_NL4E2d: C-LIVE-SRC FAILED: the old un-exponentiated leg substring is still '
                  'present in the AU_HH_YPOT equation')
    print('apply_NL4E2d: C-LIVE-SRC PASSED: consumption.mod AU_HH_YPOT equation carries exp( '
          'exactly twice, and the old bare leg substring 0 times')


check_live_src()

print('apply_NL4E2d: done')
print(f'apply_NL4E2d: OLD au_consumption_tar_const read at apply time from parameter-values.inc: {CONST_OLD!r}')
print('apply_NL4E2d: NOT BUILT HERE: E2-T0 (already run this session, nl4_e2_t0.m/.txt, BUILD verdict')
print('  on E2d); the pre-pilot evidence_E2x/pre/ snapshot + nl_baseline_snap; C-HY (spec sec3 item 3,')
print('  the pre-mini HY solvability control, run via lr_probe.m); the mini/NL4 phase battery; the')
print("  W3E-R gates-only pass. All battery-time hand acts, not this script's concern.")
