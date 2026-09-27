#!/usr/bin/env python3
"""apply_NL4E4a.py -- ROW NL4-E4a: AU_IAD_L, the import-content-weighted final-demand index, moves
from the linear (retired) Sum_j w_j*log(D_j) onto the EXACT log(Sum_j mu_j*D_j) + au_iad_lvl0
(specs/SPEC_NL4-E3_E4.md, the E4a section, §1 items 1-6; T0 verdict BUILD, research/
nonlinear_scope_2026-09-26/nl4_e4_t0.m -> nl4_e4_t0.txt: no-shock max|wedge| 2.543073e-03 >= 1e-4,
worst arm ratio 2.264482e-01 on eps_g >= 0.01 on every LR arm).

D5 (spec §5): remove the seven retired w_iad_c/ibnm/ibm/ih/g/x/ig .mod parameters -- they become
unread the moment the equation stops using them (Check X S2's alternative, a +7 re-pin, is the
principal's act, not this script's). N_iad_tw is KEPT: it is read by imports.m's CHECK A
(`pval('N_iad_tw')`) independently of the equation change.

D6 (spec §5, measured by nl4_e4_t0.txt): |au_ecm_pac_m * Delta_const| = 2.57360e-04 >= 1e-4, so
the spec's own rule says "apply an RW1c launch rebase". THIS SCRIPT DOES NOT BUILD THAT REBASE:
dd_twin/parity/twin_baseline.m is not in this spec's Files: list and carries no numbered §1 edit-
list item for E4a, and CLAUDE.md's hard rule is never to edit a file the spec did not name. The
arithmetic and the concrete disclosure are in this docstring's "D6 ANALYSIS" section below and in
the printed output; the rebase itself, if wanted, is a follow-on row for the principal to scope.

D6 ANALYSIS (read dd_twin/parity/twin_baseline.m RW1c ROW RW1/RW1b lines ~460-485, and imports.m's
dyn_ols re-estimation of au_imp_tar_const at rangeOLS): au_imp_tar_const is refit by OLS over the
WHOLE sample after this row lands, so its shift Delta_const = -mean_OLS(IAD_ex - IAD_geo) absorbs
the *average* historical wedge between the retired and exact AU_IAD_L constructions. au_iad_lvl0
is instead set so that AU_IAD_L(launch) is UNCHANGED (it is the wedge AT THE LAUNCH QUARTER
SPECIFICALLY, not the historical mean). Writing wedge(t) = IAD_ex(t) - IAD_geo(t):
    AU_M_O_new(t) - AU_M_O_old(t) = Delta_const + au_m_abs*(AU_IAD_L_new(t) - AU_IAD_L_old(t))
                                   = Delta_const - wedge(t) + wedge(launch)
which is 0 at t = launch ONLY IF Delta_const = 0. Since Delta_const = -mean(wedge) and the launch-
quarter wedge is generally != the historical mean wedge, AT THE LAUNCH QUARTER SPECIFICALLY:
    AU_M_O_new(launch) - AU_M_O_old(launch) = Delta_const - wedge(launch) + wedge(launch)
                                             = Delta_const  (exactly).
So the constant re-estimate and au_iad_lvl0 do NOT jointly achieve launch continuity in AU_M_O --
they hold two DIFFERENT moments continuous (the whole-sample mean vs the launch quarter), and the
gap between them is exactly Delta_const, whose effect on the FIRST projected quarter's import
growth is au_ecm_pac_m*Delta_const = -2.57360e-04 (T0), i.e. -0.0257 %/q, ABOVE the spec's own
1e-4 relative bar. res_AU_M_O IS already a member of dd_twin/parity/twin_baseline.m's GENERAL
'rebase' RB table (mode 'T', the res_carry='rebase' path, line ~354), which applies a WINDOW-MEAN
(not launch-quarter) add-factor to res_AU_M_O -- a pre-existing, row-independent mechanism that
does NOT specifically cancel Delta_const (it targets the actual-vs-target gap over a ~12q window,
a different quantity, and only partially/diluted-ly overlaps the launch quarter). A genuine RW1c-
style fix (an explicit launch-quarter add-factor of -Delta_const on res_AU_M_O, on the res_AU_PQ_O/
Dp precedent at twin_baseline.m lines ~480-485) would close the Q1 gap to 0 by construction -- but
that edit is OUT OF SCOPE for this script and is disclosed here, not built.

The exact edit list (spec §1, anchors asserted to occur once):
  1. imports.mod :236-239 -- the AU_IAD_L equation, linear -> exact (verbatim from the spec).
  2. imports.mod :122 (declare) and :200-206 (assign) -- remove the 7 retired w_iad_* names,
     declare au_iad_lvl0, give it a 0 placeholder (D5).
  3. NEW dd_twin/iad_exact_level.m -- [x, c0] = iad_exact_level(L, k), reading iad_weights.m's
     mu/w primitives (extended below to export w.mu).
  4. iad_weights.m -- export w.mu (a one-line struct), asserts unchanged.
  5. build_dbase.m :894-896 -- AU_IAD_L's history via the new helper (E3 not landed, so k is
     found internally, per the spec's own fallback instruction).
  6. imports.m -- set_param_value('au_iad_lvl0', ...); CHECK B/C rewritten on iw (iw.c.. sum to 1;
     the .mod mu_iad_*/om_iad_ibm equal iw.mu.* to 1e-15) since w_iad_* no longer exist as .mod
     parameters for CHECK B/C's old form to read via pval(); g_iad_val rewritten to read iw.*; the
     "SEVEN WEIGHTS" report loop rewritten to read iw.* instead of pval(wn{k}); CONTROL C-IAD
     (whole-series lockstep, arm L, launch equality, K-HOM) and a DERIVED report line for
     au_iad_lvl0.

Readers of the retired w_iad_* traced (grep, this session): besides imports.mod/imports.m/
iad_weights.m (all rewritten below), the ONLY other SOURCE-level reader is
dd_twin/probes/bgp_probe.m:193 (`WNM = {'w_iad_c', ...}; pval(WNM{i})`), the spec's own "Re-
derivers" list marks it "(hand-run; disclose)" -- NOT rebuilt here (it is not part of the
automated battery; DISCLOSED, not fixed, on the apply_NL4E1.py precedent for battery-time-only
hand acts). It WILL error (undefined parameter) if run as-is after this row; the fix (read
iad_weights().c/.ibnm/... instead of pval) is a one-line change for whoever next hand-runs it.
Every other w_iad_* hit is a GENERATED artefact (model/+consumption_joint*/driver.m,
model/consumption_joint*.mod, simulation/estimation/imports/*.inc) that a build/aggregate() pass
regenerates from the edited sources -- not this script's concern (same class as apply_NL4E1.py's
"the joint-model-level C-LIVE ... needs its own MATLAB build/compile pass and is NOT performed
here").

C-YNMD (spec §2 P3, §3): dd_twin/data/build_dbase.m:1119-1131's M5 demand fixed point reads
dIADL = diff(AU_IAD_L) (via IADv(t) = fin(dIADL(t)) - g_iad_s, loaded into QDEM(t) at
-m5.phi_msub*m5.w_m*(... - (m5.w_m_ne*IADv(t) + m5.w_m_e*IADE(t)))), and QDEM/YNMD feed
AU_Q_NM_DEM_L/AU_YHAT_NM_DEM (:1313-1314). Since au_iad_lvl0 is a CONSTANT, it cancels in the
diff and does NOT move dIADL; but AU_IAD_L's QUARTER-TO-QUARTER GROWTH genuinely differs between
Sum_j w_j*log(D_j) and log(Sum_j mu_j*D_j) at every quarter (not just the launch), because they
are different nonlinear functionals of the same seven series. So AU_YHAT_NM_DEM's and
AU_Q_NM_DEM_L's HISTORIES WILL move under this row -- this is exactly what C-YNMD (spec item 6,
"save the pre-row AU_YHAT_NM_DEM and AU_Q_NM_DEM_L histories") exists to bound at <= 1e-3. This
script cannot evaluate the magnitude (no MATLAB run here); C-YNMD is a battery-time evidence
comparison (evidence_E4a/pre/ vs post), not a script-level assertion, on the apply_NL4E1.py "NOT
BUILT HERE" precedent -- the pre-row snapshot is a battery-time hand act, not this script's.

NOT BUILT HERE (battery-time hand acts, on the apply_NL4E1.py precedent): the evidence_E4a/pre/
snapshot (every simulation/estimation/*/parameter-values.inc + block report, per spec item 6);
the pre-row AU_YHAT_NM_DEM / AU_Q_NM_DEM_L history save (C-YNMD's other half); the joint-model
C-LIVE (needs a MATLAB build/compile pass -- a static substitute, C-LIVE-SRC, is run below);
pilot_gate WALL 10 and Check H (need a compiled model); HY-S (needs lr_probe.m run against a
compiled build_joint_mce); the twin_baseline.m RW1c-style rebase discussed above (out of scope,
disclosed only).

Usage: python3 apply_NL4E4a.py [--root <dd_twin dir>]"""
import pathlib
import re
import sys

R = pathlib.Path(__file__).resolve().parents[2] / 'dd_twin'
if '--root' in sys.argv:
    R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW NL4-E4a'

# ⚠ Check-T-style claim phrases (dd_twin/aux/check_twin_claims.py CLASS_D_PHRASES and neighbours),
# reproduced (not imported: this script must also work against a scratch clone) on the
# apply_NL4E1.py precedent. A hit in NEWLY INSERTED text refuses the whole apply.
CLAIM_PHRASE_RE = re.compile(
    r'\bhas\s+no\b|\bhad\s+no\b|\bno\s+reader\b|\bnothing\s+(?:reads|drives|feeds)\b|'
    r'\bnot\s+wired\b|\bis\s+absent\b|\bcannot\s+reach\b|\bnever\s+moves\b|'
    r'\bis\s+exogenous\b|\bown\s+residual\b|\bresidual\s+alone\b|\bthere\s+is\s+no\b',
    re.I)


def scan_claims(text, where):
    m = CLAIM_PHRASE_RE.search(text)
    if m:
        sys.exit(f"apply_NL4E4a: {where}: new text carries a Check-T claim phrase ({m.group(0)!r}) -- refused")


def edit(rel, pairs):
    p = R / rel
    t = p.read_text()
    if SENT in t:
        sys.exit(f'apply_NL4E4a: {rel} already carries the sentinel')
    for old, new, n_exp, what in pairs:
        scan_claims(new, f'{rel} ({what})')
        n = t.count(old)
        if n != n_exp:
            sys.exit(f'apply_NL4E4a: {rel}: anchor for {what} found {n} times, expected {n_exp}')
        t = t.replace(old, new)
    p.write_text(t)
    print(f'apply_NL4E4a: edited {rel} ({len(pairs)} anchors)')


# ==================================================================================================
# E1: dd_twin/iad_weights.m -- export w.mu, the RAW (non-normalised) import-content coefficients,
# for iad_exact_level.m. Asserts unchanged (spec §1 item 3).
# ==================================================================================================
IW_OLD = (
    "% ⭑ THE ENERGY TWIN IS NO LONGER ABSENT -- it is built above (M5 STEP B+C, GATE 1).\n"
    "w.N = N;\n"
    "end\n"
)
IW_NEW = (
    "% ⭑ THE ENERGY TWIN IS NO LONGER ABSENT -- it is built above (M5 STEP B+C, GATE 1).\n"
    "w.N = N;\n"
    "\n"
    "% " + SENT + ": the RAW (non-normalised) import-content coefficients, for\n"
    "% dd_twin/iad_exact_level.m's log(Sum_j mu_j*D_j) -- the SAME primitives above, exported\n"
    "% rather than only consumed by the normalisation that produced w.c/.ibnm/.../.ig.\n"
    "w.mu = struct('c', mu_c, 'ib', mu_ib, 'ih', mu_ih, 'g', mu_g, 'x', mu_x, 'ig', mu_ig, 'ibm', om_ibm);\n"
    "end\n"
)
edit('iad_weights.m', [
    (IW_OLD, IW_NEW, 1, 'export w.mu'),
])

# ==================================================================================================
# E2-E4: dd_twin/blocks/imports.mod.
# ==================================================================================================
# E2: the parameter declaration line -- remove the 7 retired w_iad_*, declare au_iad_lvl0.
E2_OLD = "w_iad_c w_iad_ibnm w_iad_ibm w_iad_ih w_iad_g w_iad_x w_iad_ig\n"
E2_NEW = "au_iad_lvl0   // " + SENT + ": the launch-level constant, dd_twin/iad_exact_level.m\n"
# E3: the placeholder-value block -- remove the 7 retired assignments, placeholder au_iad_lvl0 = 0.
E3_OLD = (
    "w_iad_c    =  mu_iad_c*iad_w_c / N_iad_tw;\n"
    "w_iad_ibnm =  mu_iad_ib*iad_w_ib*(1 - iad_w_ib_m) / N_iad_tw;\n"
    "w_iad_ibm  =  om_iad_ibm*iad_w_ib*iad_w_ib_m / N_iad_tw;\n"
    "w_iad_ih   =  mu_iad_ih*iad_w_ih / N_iad_tw;\n"
    "w_iad_g    =  mu_iad_g*iad_w_gc / N_iad_tw;\n"
    "w_iad_x    =  mu_iad_x*iad_w_x / N_iad_tw;\n"
    "w_iad_ig   =  mu_iad_ig*iad_w_gi / N_iad_tw;   // == production's w_iad_ne_ig = 0.045731149318288825\n"
)
E3_NEW = (
    "au_iad_lvl0 = 0;   // " + SENT + " placeholder; imports.m sets the DERIVED launch level (iad_exact_level.m)\n"
)
# E4: the equation itself, verbatim from the spec, plus the supersession note on the comment above it.
E4_HDR_OLD = (
    "  // THE IMPORT-CONTENT-WEIGHTED FINAL-DEMAND INDEX (§1.-78, unchanged). An IDENTITY\n"
    "  // carrying a residual, and the residual is the guard: pilot_gate WALL 10 inverts\n"
    "  // res_AU_IAD_L on history and requires machine zero.\n"
)
E4_HDR_NEW = (
    E4_HDR_OLD +
    "  // [superseded " + SENT + "] \"unchanged\" described the WEIGHTS/PRIMITIVES, not the assembly: the\n"
    "  // equation below moved from the linear Sum_j w_j*log(D_j) to the EXACT log(Sum_j mu_j*D_j)\n"
    "  // + au_iad_lvl0 (dd_twin/iad_exact_level.m). Same primitives, same WALL 10 guard.\n"
)
E4_EQ_OLD = (
    "  AU_IAD_L = w_iad_c*log(AU_HH_COR) + w_iad_ibnm*log(AU_IB_NM) + w_iad_ibm*log(AU_IB_M)\n"
    "           + w_iad_ih*log(AU_IH) + w_iad_g*log(AU_G) + w_iad_x*log(AU_X)\n"
    "           + w_iad_ig*log(AU_IG)\n"
    "           + res_AU_IAD_L;\n"
)
E4_EQ_NEW = (
    "  AU_IAD_L = log(mu_iad_c*AU_HH_COR + mu_iad_ib*AU_IB_NM + om_iad_ibm*AU_IB_M + mu_iad_ih*AU_IH + mu_iad_g*AU_G + mu_iad_x*AU_X + mu_iad_ig*AU_IG) + au_iad_lvl0 + res_AU_IAD_L;   // "
    + SENT + "\n"
)
edit('blocks/imports.mod', [
    (E2_OLD, E2_NEW, 1, 'declare au_iad_lvl0, remove the 7 retired w_iad_*'),
    (E3_OLD, E3_NEW, 1, 'placeholder au_iad_lvl0 = 0, remove the 7 retired assignments (D5)'),
    (E4_HDR_OLD, E4_HDR_NEW, 1, '[superseded] note on the preceding comment block'),
    (E4_EQ_OLD, E4_EQ_NEW, 1, 'AU_IAD_L exact-levels-sum equation'),
])

# ==================================================================================================
# E5: dd_twin/data/build_dbase.m -- AU_IAD_L's history via the new helper. AU_IAD_E_L (the energy
# twin, two lines below) is UNCHANGED -- spec §0: "it is left geometric and disclosed."
# ==================================================================================================
E5_OLD = (
    "AU_IAD_L = iadw.c   *log(AU_HH_COR) + iadw.ibnm*log(AU_IB_NM) + iadw.ibm*log(AU_IB_M) ...\n"
    "         + iadw.ih  *log(AU_IH)     + iadw.g   *log(AU_G)     + iadw.x  *log(AU_X) ...\n"
    "         + iadw.ig  *log(AU_IG);\n"
)
E5_NEW = (
    "[AU_IAD_L, iad_c0] = iad_exact_level(struct('HH_COR', AU_HH_COR, 'IB_NM', AU_IB_NM, 'IB_M', AU_IB_M, ...\n"
    "    'IH', AU_IH, 'G', AU_G, 'X', AU_X, 'IG', AU_IG));   % " + SENT + ": exact log(Sum mu*D);\n"
    "    % E3 (a separate row) is not landed, so k is found internally (the spec's own fallback).\n"
    "AU_IAD_L = AU_IAD_L + iad_c0;\n"
)
edit('data/build_dbase.m', [
    (E5_OLD, E5_NEW, 1, 'AU_IAD_L history via iad_exact_level.m'),
])

# ==================================================================================================
# E6: dd_twin/iad_exact_level.m -- NEW FILE.
# ==================================================================================================
HELPER = R / 'iad_exact_level.m'
if HELPER.exists():
    sys.exit('apply_NL4E4a: iad_exact_level.m already exists')
HELPER_TEXT = """function [x, c0] = iad_exact_level(L, k)
% iad_exact_level -- """ + SENT + """ (research/nonlinear_scope_2026-09-26/specs/SPEC_NL4-E3_E4.md
% E4a §1 item 3): the EXACT import-content-weighted demand index, log(Sum_j mu_j*D_j), against
% the RETIRED linear form Sum_j w_j*log(D_j) it replaces in imports.mod's [name='AU_IAD_L']
% equation (register §1.-78; dd_twin/iad_weights.m's mu/w primitives, production's own I-O
% construction, unchanged). Called by data/build_dbase.m (the history) and blocks/imports.m (the
% launch-level parameter au_iad_lvl0 and CONTROL C-IAD) -- ONE definition, on the iad_weights.m
% precedent.
%
% L is a struct with numeric column fields HH_COR, IB_NM, IB_M, IH, G, X, IG -- the same seven
% series the retired linear law read (iad_weights.m's c/ibnm/ibm/ih/g/x/ig legs).
%
% k is the launch index. If omitted or empty, this function finds its own, on E3's OWN convention
% (research/nonlinear_scope_2026-09-26/specs/SPEC_NL4-E3_E4.md E3 §1 item E1,
% dd_twin/ydom_launch_shares.m): the last index where every one of the seven series is finite,
% asserted to equal the last finite index of L.IB_M (the twin_baseline launch, register §1.-628).
% E4a's own spec (§1 item 4) says explicitly to fall back to this when NL4-E3 (a separate row)
% has not landed -- as of this row it has not, so build_dbase.m calls this function without k.
%
% x = log(mu_c*HH_COR + mu_ib*IB_NM + om_ibm*IB_M + mu_ih*IH + mu_g*G + mu_x*X + mu_ig*IG), the raw
% exact object BEFORE the launch-level constant (a vector, same shape as the L fields). c0 is the
% scalar constant that makes AU_IAD_L(k) = x(k) + c0 equal the RETIRED linear form's OWN value at
% k, so the launch quarter's level is UNCHANGED by this row (R101(e)):
%     c0 = Sum_j w_j*log(D_j(k)) - x(k).

iw = iad_weights();
mu = iw.mu;
x = log(mu.c*L.HH_COR + mu.ib*L.IB_NM + mu.ibm*L.IB_M + mu.ih*L.IH + mu.g*L.G + mu.x*L.X + mu.ig*L.IG);

if nargin < 2 || isempty(k)
    allfin = isfinite(L.HH_COR) & isfinite(L.IB_NM) & isfinite(L.IB_M) & isfinite(L.IH) ...
           & isfinite(L.G) & isfinite(L.X) & isfinite(L.IG);
    k = find(allfin, 1, 'last');
end
assert(k == find(isfinite(L.IB_M), 1, 'last'), ...
    'iad_exact_level: launch index disagrees with the twin_baseline launch (last finite AU_IB_M)');

exist_k = iw.c*log(L.HH_COR(k)) + iw.ibnm*log(L.IB_NM(k)) + iw.ibm*log(L.IB_M(k)) ...
        + iw.ih*log(L.IH(k)) + iw.g*log(L.G(k)) + iw.x*log(L.X(k)) + iw.ig*log(L.IG(k));
c0 = exist_k - x(k);
end
"""
scan_claims(HELPER_TEXT, 'iad_exact_level.m (new file)')
HELPER.write_text(HELPER_TEXT)
print('apply_NL4E4a: wrote iad_exact_level.m (dd_twin root)')

# ==================================================================================================
# E7: dd_twin/blocks/imports.m.
# ==================================================================================================
# E7a: CHECK B/C, rewritten on iw (spec item 5 bullet 2). iw = iad_weights() moves up so both use
# it; CHECK B now reads iw.c/.ibnm/... (no longer .mod parameters); CHECK C now compares the .mod's
# mu_iad_*/om_iad_ibm against iad_weights.m's iw.mu.* to 1e-15 (the spec's own bar).
E7A_OLD = (
    "% CHECK B — the six twin weights sum to ONE (what makes \"unit elasticity\" a restriction\n"
    "% on the index rather than on the index times an arbitrary scale).\n"
    "% ⭑ SEVEN weights since M5 STEP B+C: ig is UN-FOLDED onto its own series AU_IG.\n"
    "W6 = [pval('w_iad_c') pval('w_iad_ibnm') pval('w_iad_ibm') ...\n"
    "      pval('w_iad_ih') pval('w_iad_g') pval('w_iad_x') pval('w_iad_ig')];\n"
    "okB = abs(sum(W6) - 1) < 1e-14;\n"
    "\n"
    "% CHECK C — the .mod weights and ../iad_weights.m agree (the duplication's other guard\n"
    "% is pilot_gate WALL 10).\n"
    "iw   = iad_weights();\n"
    "okC  = max(abs(W6 - [iw.c iw.ibnm iw.ibm iw.ih iw.g iw.x iw.ig])) < 1e-14;\n"
)
E7A_NEW = (
    "% CHECK B — [superseded " + SENT + ": w_iad_c/ibnm/ibm/ih/g/x/ig are no longer .mod\n"
    "% parameters -- the equation now reads mu_iad_*/om_iad_ibm directly (CHECK C, below)] the\n"
    "% seven twin weights, read from iad_weights.m (iw.c/.ibnm/.../.ig, NOT .mod parameters since\n"
    "% this row), sum to ONE (what makes \"unit elasticity\" a restriction on the index rather than\n"
    "% on the index times an arbitrary scale).\n"
    "iw  = iad_weights();\n"
    "W6  = [iw.c iw.ibnm iw.ibm iw.ih iw.g iw.x iw.ig];\n"
    "okB = abs(sum(W6) - 1) < 1e-14;\n"
    "\n"
    "% CHECK C — [superseded " + SENT + ": the .mod side dropped the normalised w_iad_* and now\n"
    "% carries mu_iad_*/om_iad_ibm directly in the exact equation] the .mod's\n"
    "% mu_iad_c/mu_iad_ib/mu_iad_ih/mu_iad_g/mu_iad_x/mu_iad_ig/om_iad_ibm equal iad_weights.m's\n"
    "% iw.mu.* (the duplication's other guard is pilot_gate WALL 10, on AU_IAD_L's history vs law).\n"
    "okC = max(abs([pval('mu_iad_c') pval('mu_iad_ib') pval('mu_iad_ih') pval('mu_iad_g') ...\n"
    "               pval('mu_iad_x') pval('mu_iad_ig') pval('om_iad_ibm')] ...\n"
    "            - [iw.mu.c iw.mu.ib iw.mu.ih iw.mu.g iw.mu.x iw.mu.ig iw.mu.ibm])) < 1e-15;\n"
)

# E7b: g_iad_val, rewritten to read iw.* (spec item 5 bullet 3).
E7B_OLD = (
    "g_iad_val = (pval('w_iad_c')*pprod('g_c') + (pval('w_iad_ibnm')+pval('w_iad_ibm'))*pprod('g_ib') ...\n"
    "           + pval('w_iad_ih')*pprod('g_ih') + pval('w_iad_g')*pprod('g_g') ...\n"
    "           + pval('w_iad_x')*pprod('g_x') + pval('w_iad_ig')*pprod('g_g')) / 100;\n"
)
E7B_NEW = (
    "g_iad_val = (iw.c*pprod('g_c') + (iw.ibnm+iw.ibm)*pprod('g_ib') ...\n"
    "           + iw.ih*pprod('g_ih') + iw.g*pprod('g_g') ...\n"
    "           + iw.x*pprod('g_x') + iw.ig*pprod('g_g')) / 100;   % " + SENT + ": reads iw.*, not pval('w_iad_*')\n"
)

# E7c: NEW BLOCK -- au_iad_lvl0 set + CONTROL C-IAD, inserted right after CHECK A-E's combined
# assert and before the "PORT: the host speeds" section (spec item 5 bullets 1 and 4; §3 item 2).
E7C_ANCHOR_OLD = (
    "assert(okA && okB && okC && okD && okE, ...\n"
    "    ['imports: I-O weight port failed (A %d worst %.3e on %s | B %d sum %.16f | C %d' ...\n"
    "     ' | D %d | E %d worst %.3e on %s)'], ...\n"
    "    okA, chkA_worst, chkA_worstname, okB, sum(W6), okC, okD, okE, chkE_worst, chkE_worstname);\n"
)
E7C_BLOCK = (
    "\n"
    "% ======================================================================\n"
    "% " + SENT + ": AU_IAD_L moves from the linear Sum_j w_j*log(D_j) (retired) to the EXACT\n"
    "% log(Sum_j mu_j*D_j) + au_iad_lvl0 (imports.mod; dd_twin/iad_exact_level.m). au_iad_lvl0 is\n"
    "% DERIVED so AU_IAD_L(launch) equals the retired linear form's own launch-quarter value\n"
    "% (R101(e)). CONTROL C-IAD (whole series) follows.\n"
    "% ======================================================================\n"
    "Liad = struct('HH_COR', dbase.AU_HH_COR.data, 'IB_NM', dbase.AU_IB_NM.data, ...\n"
    "              'IB_M', dbase.AU_IB_M.data, 'IH', dbase.AU_IH.data, 'G', dbase.AU_G.data, ...\n"
    "              'X', dbase.AU_X.data, 'IG', dbase.AU_IG.data);\n"
    "[iad_geo, iad_c0] = iad_exact_level(Liad);\n"
    "set_param_value('au_iad_lvl0', iad_c0);\n"
    "assert(abs(pval('au_iad_lvl0') - iad_c0) < 1e-15, ...\n"
    "    'imports " + SENT + ": au_iad_lvl0 did not set (|diff| >= 1e-15)');\n"
    "\n"
    "% CONTROL C-IAD (whole series, SPEC_NL4-E3_E4.md E4a §3 item 2).\n"
    "iad_law  = iad_geo + iad_c0;\n"
    "iad_hist = dbase.AU_IAD_L.data;\n"
    "iad_fin  = isfinite(iad_hist);\n"
    "assert(isequal(iad_fin, isfinite(iad_law)), ...\n"
    "    'imports " + SENT + " C-IAD: AU_IAD_L''s NaN mask does not match the reconstructed law');\n"
    "iad_d = max(abs(iad_hist(iad_fin) - iad_law(iad_fin)));\n"
    "assert(iad_d < 1e-12, ...\n"
    "    'imports " + SENT + " C-IAD: history vs law max|diff| %.3e exceeds 1e-12', iad_d);\n"
    "iad_ex = iw.c*log(Liad.HH_COR) + iw.ibnm*log(Liad.IB_NM) + iw.ibm*log(Liad.IB_M) ...\n"
    "       + iw.ih*log(Liad.IH) + iw.g*log(Liad.G) + iw.x*log(Liad.X) + iw.ig*log(Liad.IG);\n"
    "iad_wedge = iad_ex(iad_fin) - iad_geo(iad_fin);\n"
    "iad_armL  = max(abs(iad_wedge));\n"
    "iad_armL_bar = 0.5 * 2.543073e-03;   % " + SENT + ": 0.5 x nl4_e4_t0.txt's no-shock history max|wedge|\n"
    "assert(iad_armL >= iad_armL_bar, ...\n"
    "    'imports " + SENT + " C-IAD arm L: max|IAD_ex - IAD_geo| %.3e is below 0.5x T0''s history max %.3e', ...\n"
    "    iad_armL, iad_armL_bar);\n"
    "iad_k = find(isfinite(Liad.IB_M), 1, 'last');\n"
    "iad_launch_d = abs((iad_geo(iad_k) + iad_c0) - iad_ex(iad_k));\n"
    "assert(iad_launch_d < 1e-12, ...\n"
    "    'imports " + SENT + " C-IAD: AU_IAD_L(launch) is not the retired linear form''s own launch value (|diff| %.3e)', iad_launch_d);\n"
    "iad_D7  = [1.1 0.9 1.3 0.8 1.05 0.95 1.2];   % arbitrary positive test levels, one per leg -- K-HOM is a pure algebraic identity\n"
    "iad_muv = [iw.mu.c iw.mu.ib iw.mu.ibm iw.mu.ih iw.mu.g iw.mu.x iw.mu.ig];\n"
    "iad_wv  = [iw.c iw.ibnm iw.ibm iw.ih iw.g iw.x iw.ig];\n"
    "iad_wedge_pre  = sum(iad_wv.*log(iad_D7)) - log(sum(iad_muv.*iad_D7));\n"
    "iad_a = 0.37;\n"
    "iad_wedge_post = sum(iad_wv.*log(iad_D7*exp(iad_a))) - log(sum(iad_muv.*(iad_D7*exp(iad_a))));\n"
    "assert(abs(iad_wedge_post - iad_wedge_pre) < 1e-14, ...\n"
    "    'imports " + SENT + " C-IAD K-HOM: a common proportional move changed the wedge by %.3e (bar 1e-14)', ...\n"
    "    abs(iad_wedge_post - iad_wedge_pre));\n"
    "fprintf('imports " + SENT + " C-IAD: history-law max|diff| %.3e, NaN mask matches, arm L max|wedge| %.4e (bar %.4e), launch |diff| %.3e, K-HOM |Delta wedge| %.3e\\n', ...\n"
    "    iad_d, iad_armL, iad_armL_bar, iad_launch_d, abs(iad_wedge_post - iad_wedge_pre));\n"
)
E7C_NEW = E7C_ANCHOR_OLD + E7C_BLOCK

# E7d: CHECK B/C print lines, rewritten (okC's meaning changed).
E7D_OLD = (
    "fprintf(fid, 'CHECK B the six twin weights sum to %.16f (wall |.-1| < 1e-14) : %s\\n', sum(W6), string(okB));\n"
    "fprintf(fid, 'CHECK C .mod weights == ../iad_weights.m (the bridge''s own copy) : %s\\n\\n', string(okC));\n"
)
E7D_NEW = (
    "fprintf(fid, 'CHECK B the seven iad_weights.m shares sum to %.16f (wall |.-1| < 1e-14) : %s\\n', sum(W6), string(okB));\n"
    "fprintf(fid, 'CHECK C .mod mu_iad_*/om_iad_ibm == iad_weights.m iw.mu.* (wall 1e-15, " + SENT + ") : %s\\n\\n', string(okC));\n"
    "fprintf(fid, '  %-24s = %+.10f   <- " + SENT + ": DERIVED, keeps AU_IAD_L(launch) at the retired linear form''s own value (iad_exact_level.m)\\n', 'au_iad_lvl0', pval('au_iad_lvl0'));\n"
)

# E7e: the "SEVEN WEIGHTS ACTUALLY SHIPPED" report loop -- pval(wn{k}) no longer resolves (the
# names are gone from the .mod); read iw.* instead, and the header no longer claims they are
# .mod parameters.
E7E_OLD = (
    "fprintf(fid, 'THE SEVEN WEIGHTS ACTUALLY SHIPPED (effective loadings of au_pac.mod:2993):\\n');\n"
    "wn = {'w_iad_c','w_iad_ibnm','w_iad_ibm','w_iad_ih','w_iad_g','w_iad_x','w_iad_ig'};\n"
    "wd = {'household consumption', 'non-mining business inv', ...\n"
    "      'mining capex', 'dwelling investment', 'government consumption', 'exports', ...\n"
    "      'general-government GFCF (M5 STEP B+C: UN-FOLDED onto AU_IG)'};\n"
    "for k = 1:7\n"
    "    fprintf(fid, '  %-12s = %.10f   %s\\n', wn{k}, pval(wn{k}), wd{k});\n"
    "end\n"
)
E7E_NEW = (
    "fprintf(fid, 'THE SEVEN NORMALISED WEIGHTS (effective loadings of au_pac.mod:2993; [superseded " + SENT + "]\\n');\n"
    "fprintf(fid, '  they are NOT .mod parameters any more -- the equation reads mu_iad_*/om_iad_ibm directly,\\n');\n"
    "fprintf(fid, '  these are iad_weights.m''s iw.* shares, kept only to derive au_iad_lvl0 and for audit):\\n');\n"
    "wn = {'w_iad_c','w_iad_ibnm','w_iad_ibm','w_iad_ih','w_iad_g','w_iad_x','w_iad_ig'};\n"
    "wd = {'household consumption', 'non-mining business inv', ...\n"
    "      'mining capex', 'dwelling investment', 'government consumption', 'exports', ...\n"
    "      'general-government GFCF (M5 STEP B+C: UN-FOLDED onto AU_IG)'};\n"
    "wv = [iw.c iw.ibnm iw.ibm iw.ih iw.g iw.x iw.ig];\n"
    "for k = 1:7\n"
    "    fprintf(fid, '  %-12s = %.10f   %s\\n', wn{k}, wv(k), wd{k});\n"
    "end\n"
)

edit('blocks/imports.m', [
    (E7A_OLD, E7A_NEW, 1, 'CHECK B/C rewritten on iw'),
    (E7B_OLD, E7B_NEW, 1, 'g_iad_val reads iw.*'),
    (E7C_ANCHOR_OLD, E7C_NEW, 1, 'au_iad_lvl0 set + CONTROL C-IAD'),
    (E7D_OLD, E7D_NEW, 1, 'CHECK B/C print lines + au_iad_lvl0 DERIVED report line'),
    (E7E_OLD, E7E_NEW, 1, '"SEVEN WEIGHTS" report loop reads iw.*, header restated'),
])


# ==================================================================================================
# CHECK C-LIVE-SRC (post-edit, MATLAB-free): a static substitute for the spec's full C-LIVE (§3
# item 5, prediction P5's token test), which needs a compiled joint model -- not run here. This
# script instead re-reads the EDITED imports.mod block source directly and asserts the AU_IAD_L
# equation carries 'log(mu_iad_c*AU_HH_COR' exactly once and 'w_iad_c*log(' zero times.
# ==================================================================================================
def check_live_src():
    text = (R / 'blocks/imports.mod').read_text()
    m = re.search(r"\[name='AU_IAD_L'\](.*?;)", text, re.S)
    if not m:
        sys.exit('apply_NL4E4a: C-LIVE-SRC: AU_IAD_L equation not found in imports.mod')
    eq = m.group(1)
    n_new = eq.count('log(mu_iad_c*AU_HH_COR')
    n_old = eq.count('w_iad_c*log(')
    if n_new != 1 or n_old != 0:
        sys.exit(f"apply_NL4E4a: C-LIVE-SRC FAILED: 'log(mu_iad_c*AU_HH_COR' occurs {n_new} times "
                  f"(expected 1) and 'w_iad_c*log(' occurs {n_old} times (expected 0) in the "
                  f"AU_IAD_L equation")
    print("apply_NL4E4a: C-LIVE-SRC PASSED: imports.mod AU_IAD_L equation carries the exact form "
          "once, the retired linear form zero times")


check_live_src()

# ==================================================================================================
# Collision grep (Check D-style, static): au_iad_lvl0 must not be a substring of, or contain as a
# substring, any other declared parameter name in imports.mod.
# ==================================================================================================
def check_collision():
    text = (R / 'blocks/imports.mod').read_text()
    names = set(re.findall(r'\b(au_[a-z0-9_]+|mu_iad_[a-z0-9_]+|om_iad_ibm|w_iad_[a-z0-9_]+|iad_w_[a-z0-9_]+|N_iad_[a-z0-9_]+|chi_[a-z0-9_]+)\b', text))
    for n in sorted(names):
        if n == 'au_iad_lvl0':
            continue
        if 'au_iad_lvl0' in n or n in 'au_iad_lvl0':
            sys.exit(f'apply_NL4E4a: collision: au_iad_lvl0 and {n} are in a substring relation')
    print(f'apply_NL4E4a: collision grep PASSED: au_iad_lvl0 substring-clean against {len(names)} imports.mod names')


check_collision()

print('apply_NL4E4a: done')
print('apply_NL4E4a: NOT BUILT HERE (battery-time hand acts, apply_NL4E1.py precedent):')
print('  evidence_E4a/pre/ snapshot (parameter-values.inc + block reports) + nl_baseline_snap;')
print('  the pre-row AU_YHAT_NM_DEM / AU_Q_NM_DEM_L history save (C-YNMD''s other half);')
print('  the joint-model C-LIVE (needs a MATLAB build/compile pass; C-LIVE-SRC above is the static substitute);')
print('  pilot_gate WALL 10, Check H, HY-S (all need a compiled model);')
print('  dd_twin/probes/bgp_probe.m:193 (hand-run; reads the now-removed w_iad_* by pval -- WILL')
print('    error until hand-patched to read iad_weights().c/.ibnm/... instead; disclosed, not fixed);')
print('  the twin_baseline.m RW1c-style launch rebase (D6, out of scope -- see docstring D6 ANALYSIS;')
print('    Delta_const = -0.00536159, au_ecm_pac_m*Delta_const = -2.57360e-04, ABOVE the spec''s 1e-4 bar;')
print('    res_AU_M_O is already in twin_baseline.m''s general window-mean RB table, which does NOT')
print('    specifically cancel this launch-quarter artefact).')
