#!/usr/bin/env python3
"""apply_NL4E2a.py -- ROW NL4-E2a: the fiscal-rule tau_G transfer leg (specs/SPEC_NL4-E2.md sec1
E2a, options OPTION A per R115) moves from its first-order form onto the EXACT
alpha*log(1 + (tau_G_gap - tau_G_res)/tau_G_ss) leg, with the resource netting kept INSIDE the log
(so the closed non-recycling ruling is untouched). Both readers of the leg change together:
AU_TR_H_FISC (fiscal.mod:695-698) and the identical tau_G leg inside AU_TR_H_REAL_GAP
(fiscal.mod:853-859) -- the spec's own warning: the leg text occurs TWICE with different
indentation (15/17 vs 19/21 leading spaces), so every anchor below is the FULL multi-line block,
never a substring that could hit both.

T0 (research/model_build/programmes/nonlinear_scope_2026-09-26/nl4_e2_t0.m -> .txt, blob 1e12cb4958064c9bc989f1cd
5578 18bde9f10644 on record L159A): NL4-E2a T0 verdict is BUILD (no-shock max|loaded wedge|
2.3048e-03 exceeds the 1e-4 bar; the worst arm ratio 8.5993e-02 on eps_pibar_au exceeds 0.01 on
every LR arm). K-A passes to 1e-6. Arm-L bar is HALF the T0-measured no-shock history max at
T=400 (nl4_e2_t0.txt line 167): 1.152414e-03 -- baked in below, never re-derived and never
lowered after a result.

No parameter is added, changed or removed: au_rho_tr/au_alpha_tr_tauG/au_tau_G_ss keep their
PORT provenance and values untouched (spec sec1 "Estimates"). AU_TR_H_FISC and AU_TR_H_REAL_GAP
are ALREADY named in fiscal.m's cherrypick lists (line ~418's f7map-style list for AU_TR_H_FISC/
trH, and f7names at :632-636 for AU_TR_H_REAL_GAP/trh) -- no new equation name is introduced by
this row, so no cherrypick-list edit is needed.

Controls implemented (fiscal.m, inserted as NEW lines immediately before the existing
"% (STAR) CONTROLS C1/C2 -- each must FAIL if the chain is inert (trap 21)." anchor, per the
spec's own placement instruction -- NOTE this sits BEFORE the already-landed ROW NL4-E1 CONTROL
C-E1 block, which the current file inserts AFTER that same anchor, immediately before f7_win):
  * n42a_u: the lagged (tau_G_gap - tau_G_res)/tau_G_ss, swept over the WHOLE nT-length series
    via an isfinite mask (broader than any one loop's index range, per the general instruction to
    sweep the whole series rather than only the indices a loop wrote).
  * 1 + u > 0.5 wherever finite (distance from the log singularity at u = -1).
  * Jensen concavity: (1-rho)*alpha*(log(1+u) - u) <= 1e-15 everywhere finite.
  * Arm L: max|wedge| > 1.152414e-03 (T0's measured bar) -- fires on an unpatched .m edit left on
    the old linear law while .mod moved to the exact form.
  * C-NET: replay BOTH retired linear recursions (trH_lin over e7t0:e7t1, trh_lin over f7t0:f7t1,
    controls only, never saved) and assert |(trh-trH) - (trh_lin-trH_lin)| <= 1e-12 for
    t >= q0+60 (the 0.5^t start-remnant decay horizon the spec names). This is the .mod-vs-.m
    agreement check: a one-sided edit (only .mod or only .m patched) fires it at the size of the
    wedge, not at floating-point noise.
The same summary line is ALSO written into fiscal_block_report.txt, via the fid this file already
opens at STEP E (line ~1026, well after this insertion point) -- the ROW NL4-E1 precedent: the
in-memory scalars (n42a_wedge_max, n42a_netmax) are read again there rather than re-computed,
because fid opens after this control has already run.

CHECK C-LIVE-SRC (post-edit, MATLAB-free): a static substitute for the spec's full C-LIVE (sec3
item 6, which reads Dynare's re-serialised consumption_joint.mod and needs a MATLAB build/compile
pass -- not run by this script per instruction). This script instead re-reads the EDITED
fiscal.mod block source directly and asserts, per named equation, `log(` occurs exactly once and
the old un-logged leg substring occurs 0 times.

Usage: python3 apply_NL4E2a.py [--root <dd_twin dir>]"""
import pathlib, re, sys

R = pathlib.Path(__file__).resolve().parents[2] / 'dd_twin'
if '--root' in sys.argv:
    R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW NL4-E2a'

# T0-measured constants (research/model_build/programmes/nonlinear_scope_2026-09-26/nl4_e2_t0.txt), read at apply time and
# baked in as literals -- never re-derived by this script, never lowered after a result.
ARM_L_BAR = 1.152414e-03   # nl4_e2_t0.txt line 167: "E2a: half of no-shock history max|loaded wedge| (T=400)"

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
        sys.exit(f"apply_NL4E2a: {where}: new text carries a Check-T claim phrase ({m.group(0)!r}) -- refused")


def edit(rel, pairs):
    p = R / rel
    t = p.read_text()
    if SENT in t:
        sys.exit(f'apply_NL4E2a: {rel} already carries the sentinel')
    for old, new, n_exp, what in pairs:
        scan_claims(new, f'{rel} ({what})')
        n = t.count(old)
        if n != n_exp:
            sys.exit(f'apply_NL4E2a: {rel}: anchor for {what} found {n} times, expected {n_exp}')
        t = t.replace(old, new)
    p.write_text(t)
    print(f'apply_NL4E2a: edited {rel} ({len(pairs)} anchors)')


# ==================================================================================================
# A1-A2: dd_twin/blocks/fiscal.mod -- the SAME tau_G leg, in BOTH readers. Anchored as FULL
# multi-line blocks (including the named preceding line for A2) so the two different-indentation
# copies of the leg text cannot cross-match.
# ==================================================================================================
A1_OLD = (
    "  AU_TR_H_FISC = au_rho_tr*AU_TR_H_FISC(-1)\n"
    "               + (1 - au_rho_tr)*au_alpha_tr_tauG\n"
    "                 *(AU_TAU_G_GAP(-1) - AU_TAU_G_RES(-1))/au_tau_G_ss;\n"
)
A1_NEW = (
    "  AU_TR_H_FISC = au_rho_tr*AU_TR_H_FISC(-1)\n"
    "               + (1 - au_rho_tr)*au_alpha_tr_tauG\n"
    "                 *log(1 + (AU_TAU_G_GAP(-1) - AU_TAU_G_RES(-1))/au_tau_G_ss);   // "
    + SENT + ": exact alpha*log(tau_G/tau_G_ss); netting inside the log\n"
)
A2_OLD = (
    "                   + au_alpha_tr_payg*AU_TAU_PAYG_GAP(-1)\n"
    "                   + (1 - au_rho_tr)*au_alpha_tr_tauG\n"
    "                     *(AU_TAU_G_GAP(-1) - AU_TAU_G_RES(-1))/au_tau_G_ss\n"
)
A2_NEW = (
    "                   + au_alpha_tr_payg*AU_TAU_PAYG_GAP(-1)\n"
    "                   + (1 - au_rho_tr)*au_alpha_tr_tauG\n"
    "                     *log(1 + (AU_TAU_G_GAP(-1) - AU_TAU_G_RES(-1))/au_tau_G_ss)   // "
    + SENT + ": the SAME leg as AU_TR_H_FISC\n"
)
edit('blocks/fiscal.mod', [
    (A1_OLD, A1_NEW, 1, 'AU_TR_H_FISC exact log(1+u) leg'),
    (A2_OLD, A2_NEW, 1, 'AU_TR_H_REAL_GAP SAME leg'),
])

# ==================================================================================================
# A3-A5: dd_twin/blocks/fiscal.m -- trH(t)'s law (A3, must equal A1), trh(t)'s law (A4, must equal
# A2), and CONTROL C-E2a + C-NET (A5), inserted before the "CONTROLS C1/C2" anchor.
# ==================================================================================================
A3_OLD = "              *(tG(t-1) - tGr(t-1))/pval('au_tau_G_ss');\n"
A3_NEW = (
    "              *log(1 + (tG(t-1) - tGr(t-1))/pval('au_tau_G_ss'));   % " + SENT + ": law = history\n"
)
A4_OLD = "            + (1-pval('au_rho_tr'))*pval('au_alpha_tr_tauG')*(tG(t-1) - tGr(t-1))/pval('au_tau_G_ss');\n"
A4_NEW = (
    "            + (1-pval('au_rho_tr'))*pval('au_alpha_tr_tauG')*log(1 + (tG(t-1) - tGr(t-1))/pval('au_tau_G_ss'));   % "
    + SENT + "\n"
)

C_E2A_BLOCK = (
    "% " + SENT + " CONTROLS C-E2a and C-NET -- the exact log(1+u) tau_G leg against its retired\n"
    "% linear law, WHOLE series (isfinite mask, broader than any one loop's own index range).\n"
    "n42a_u = nan(nT,1);\n"
    "n42a_u(2:end) = (tG(1:end-1) - tGr(1:end-1))/pval('au_tau_G_ss');\n"
    "n42a_ufin = isfinite(n42a_u);\n"
    "assert(all(1 + n42a_u(n42a_ufin) > 0.5), 'fiscal " + SENT + " C-E2a: 1+u <= 0.5 somewhere on "
    "history -- too close to the log singularity');\n"
    "n42a_wedge = (1 - pval('au_rho_tr'))*pval('au_alpha_tr_tauG')*(log(1 + n42a_u) - n42a_u);\n"
    "assert(all(n42a_wedge(n42a_ufin) <= 1e-15), 'fiscal " + SENT + " C-E2a: Jensen violated -- a "
    "share or sign is wrong');\n"
    "n42a_wedge_max = max(abs(n42a_wedge(n42a_ufin)));\n"
    f"assert(n42a_wedge_max > {ARM_L_BAR:.6e}, 'fiscal " + SENT + " C-E2a arm L: max|wedge| %.4e "
    f"does not exceed the T0 bar {ARM_L_BAR:.6e} -- the history equals the retired linear law', n42a_wedge_max);\n"
    "% C-NET: replay BOTH retired linear recursions (controls only, never saved) and assert the\n"
    "% exact and linear differences agree past the 0.5^t start-remnant decay horizon.\n"
    "n42a_trH_lin = nan(nT,1); n42a_trH_lin(p0) = 0;\n"
    "for t = e7t0:e7t1\n"
    "    n42a_trH_lin(t) = pval('au_rho_tr')*n42a_trH_lin(t-1) + (1-pval('au_rho_tr'))*pval('au_alpha_tr_tauG')"
    "*(tG(t-1) - tGr(t-1))/pval('au_tau_G_ss');\n"
    "end\n"
    "n42a_trh_lin = nan(nT,1); n42a_trh_lin(q0) = 0;\n"
    "for t = f7t0:f7t1\n"
    "    n42a_trh_lin(t) = pval('au_rho_tr')*n42a_trh_lin(t-1) + pval('au_alpha_tr_u')*(E2.AU_U_GAP(t-1)/100) ...\n"
    "        + pval('au_alpha_tr_payg')*E2.AU_TAU_PAYG_GAP(t-1) ...\n"
    "        + (1-pval('au_rho_tr'))*pval('au_alpha_tr_tauG')*(tG(t-1) - tGr(t-1))/pval('au_tau_G_ss');\n"
    "end\n"
    "n42a_net = (trh - trH) - (n42a_trh_lin - n42a_trH_lin);\n"
    "n42a_t0 = q0 + 60;\n"
    "assert(n42a_t0 <= f7t1, 'fiscal " + SENT + " C-NET: q0+60 exceeds f7t1 -- the household window "
    "is too short for the decay horizon');\n"
    "n42a_netmax = max(abs(n42a_net(n42a_t0:f7t1)));\n"
    "assert(n42a_netmax <= 1e-12, 'fiscal " + SENT + " C-NET: exact-minus-linear leg mismatch max "
    "%.3e for t>=q0+60 -- the .mod and .m edits disagree', n42a_netmax);\n"
    "fprintf('fiscal " + SENT + " CONTROL C-E2a: max|wedge| %.4e (bar " + f"{ARM_L_BAR:.4e}" + "); "
    "C-NET max|diff| %.3e for t>=q0+60\\n', n42a_wedge_max, n42a_netmax);\n"
)
A5_ANCHOR = "% ⭐ CONTROLS C1/C2 — each must FAIL if the chain is inert (trap 21).\n"
A5_NEW = C_E2A_BLOCK + A5_ANCHOR

# The same C-E2a summary line, written into fiscal_block_report.txt via the fid this file already
# opens (STEP E's fid, line ~1026) -- next to the existing "Window .../Worst |diff|" report line,
# which fid-writes AFTER C-E2a has already run (the ROW NL4-E1 precedent).
FID_OLD = "fprintf(fid, 'Window %s. Worst |diff| on %d ported values: %.3e on %s\\n', f7_win, size(f7map,1), f7worst, f7worstname);\n"
FID_NEW = (
    FID_OLD +
    "fprintf(fid, '" + SENT + " CONTROL C-E2a: max|wedge| %.4e (bar " + f"{ARM_L_BAR:.4e}" + "); "
    "C-NET max|diff| %.3e for t>=q0+60\\n', n42a_wedge_max, n42a_netmax);\n"
)

edit('blocks/fiscal.m', [
    (A3_OLD, A3_NEW, 1, 'trH(t) exact log(1+u) law'),
    (A4_OLD, A4_NEW, 1, 'trh(t) SAME exact law'),
    (A5_ANCHOR, A5_NEW, 1, 'CONTROL C-E2a + C-NET insertion'),
    (FID_OLD, FID_NEW, 1, 'CONTROL C-E2a line into fiscal_block_report.txt'),
])


# ==================================================================================================
# CHECK C-LIVE-SRC (post-edit, MATLAB-free): each named equation in the just-edited fiscal.mod
# carries log( exactly once and the old un-logged leg substring 0 times. A static substitute for
# the spec's joint-model-level C-LIVE (which needs a MATLAB build/compile pass, not run here).
# ==================================================================================================
def check_live_src():
    text = (R / 'blocks/fiscal.mod').read_text()
    old_leg_bare = "(AU_TAU_G_GAP(-1) - AU_TAU_G_RES(-1))/au_tau_G_ss"
    for nm in ('AU_TR_H_FISC', 'AU_TR_H_REAL_GAP'):
        # matched on the ASSIGNMENT LINE itself, not "[name=...] .. first ;", so an English
        # semicolon in a preceding comment line cannot truncate the span short of the equation.
        m = re.search(r"\n  %s = (.*?;)" % nm, text, re.S)
        if not m:
            sys.exit(f'apply_NL4E2a: C-LIVE-SRC: {nm} equation not found in fiscal.mod')
        eq = m.group(1)
        n_log = eq.count('log(')
        if n_log != 1:
            sys.exit(f'apply_NL4E2a: C-LIVE-SRC FAILED: {nm}: log( occurs {n_log} times, expected 1')
        # the exact form contains this substring only INSIDE log(1 + ...leg...); a bare (un-logged)
        # copy of the leg -- the pre-edit form -- would make this count 0 while n_log stayed >= 1.
        n_logged = eq.count('log(1 + ' + old_leg_bare + ')')
        if n_logged != 1:
            sys.exit(f'apply_NL4E2a: C-LIVE-SRC FAILED: {nm}: log(1 + ...leg...) occurs {n_logged} '
                      f'times, expected 1')
    print('apply_NL4E2a: C-LIVE-SRC PASSED: both AU_TR_H_FISC and AU_TR_H_REAL_GAP carry '
          'log(1 + (tau_G leg)) exactly once each')


check_live_src()

print('apply_NL4E2a: done')
print('apply_NL4E2a: NOT BUILT HERE: E2-T0 (already run this session, nl4_e2_t0.m/.txt, BUILD verdict')
print('  on E2a); the pre-pilot evidence_E2x/pre/ snapshot + nl_baseline_snap; C-HY (spec sec3 item 3,')
print('  the pre-mini HY solvability control, run via lr_probe.m); the mini/NL4 phase battery; the')
print("  W3E-R gates-only pass. All battery-time hand acts, not this script's concern.")
