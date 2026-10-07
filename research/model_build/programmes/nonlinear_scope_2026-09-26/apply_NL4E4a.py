#!/usr/bin/env python3
"""apply_NL4E4a.py -- ROW NL4-E4a: AU_IAD_L, the import-content-weighted final-demand index, moves
from the linear (retired) Sum_j w_j*log(D_j) onto the EXACT log(Sum_j mu_j*D_j) + au_iad_lvl0
(specs/SPEC_NL4-E3_E4.md, the E4a section; specs/SPEC_NL4-E4a_AMENDMENT_R119.md N0-N7; rulings
R116, R119, R126, register 1.-657/-659). T0 verdict BUILD (nl4_e4_t0.m -> nl4_e4_t0.txt: no-shock
max|wedge| 2.543073e-03 >= 1e-4, worst arm ratio 2.264482e-01 on eps_g >= 0.01 on every LR arm).

TWO STAGES, run SEPARATELY, so control C-RB0 can gate between them (R126(a)):
  --stage rb     N0 ONLY: auspac/parity/auspac_baseline.m's launch-quarter rebase on res_AU_M_O
                 (RW1c's own mechanism, register 1.-561 -- NOT the old "-Delta_const on
                 res_AU_M_O" proposal this docstring used to carry, which F1 showed would INJECT
                 a Q1 step of +2.57e-4 rather than remove one).
  --stage model  N1-N7: the exact AU_IAD_L law itself (imports.mod / imports.m / build_dbase.m /
                 iad_weights.m, the new iad_exact_level.m helper).
Each stage is sentinel-gated SEPARATELY (its own files, its own SENT check) and REFUSES a second
run of that stage. Running only one stage is a valid, supported state (that is the whole point of
C-RB0's gate). `--root <auspac dir>` retargets both stages at a scratch clone -- REQUIRED by
CLAUDE.md: this script resolves its target from `__file__` and must never run against the real tree.

============================================================================================
F1 (AMENDMENT, read first): the OLD "D6 ANALYSIS" this docstring used to carry -- "an explicit
launch-quarter add-factor of -Delta_const on res_AU_M_O" -- was WRONG, not merely out of scope.
au_imp_tar_const is refit by OLS over the WHOLE sample after this row lands; its shift
Delta_const = -mean_OLS(IAD_ex - IAD_geo) absorbs the AVERAGE historical wedge, which is a
DIFFERENT moment from the LAUNCH-QUARTER wedge au_iad_lvl0 holds continuous. Writing
wedge(t) = IAD_ex(t) - IAD_geo(t), AT THE LAUNCH QUARTER SPECIFICALLY:
    AU_M_O_new(launch) - AU_M_O_old(launch) = Delta_const  (exactly),
so the no-shock Q1 import-growth step is au_ecm_pac_m*Delta_const = -2.57360e-04 (T0), NOT
-au_ecm_pac_m*Delta_const as the withdrawn proposal would have built (it would have INJECTED
+2.57360e-04 instead of removing the actual step). R126(a) settles what closes it: RW1c's OWN
mechanism -- the launch-quarter DISTANCE replaces the window-mean D in auspac_baseline.m's general
rebase table for res_AU_M_O specifically (N0, below), not a hand add-factor on Delta_const. C-RB0
gates the result because RW1c's form ALSO removes the record's own imports window-versus-launch
gap, which is unmeasured before this row.

F2: N_iad_tw's only OTHER reader (besides the retired w_iad_* assignments this row already
removes) is imports.m:46 (`N_full = pval('N_iad_tw')`, CHECK A) -- fixed by N3, below. After N3,
N_iad_tw is read by no equation and NOT declared (N1 drops it from imports.mod's `parameters`
list), so it is retired outright rather than kept-but-unread (which would need a Check X S2 +1
re-pin the amendment says to avoid). Post-apply assertion, below: N_iad_tw occurs 0 times under
auspac/{blocks,data,gates,probes,parity,aux} (excluding generated JSON).

F3: four defects in an EARLIER draft of this script, fixed here: (a) Check V -- the seven
primitives become cherrypicked LIVE parameters and need explicit PORTED tags in the block report
(N5); (b) C-IAD arm L was not launch-normalised, so the constant c0 (~0.106) dominated and the bar
was taken from the wrong reference (N6: launch-normalise, bar = 0.5x T0's history |mean_OLS| of
the SAME launch-normalised wedge = 0.5 * 5.36159e-03); (c) the joint's C-LIVE token is
order-dependent after Dynare's aggregation reorders operands -- restated as its own control
(SPEC_NL4-E4a_AMENDMENT_R119.md sec3 item 6), run separately against the compiled joint, NOT by
this script; (d) the launch check (iad_launch_d) is close to tautological (it recomputes the same
formula iad_exact_level.m used to set c0) -- disclosed in the code comment, not hidden.

D5 (spec sec5): remove the seven retired w_iad_c/ibnm/ibm/ih/g/x/ig .mod parameters -- they become
unread the moment the equation stops using them. N_iad_tw is ALSO removed (F2/R126(b) supersedes
the earlier "N_iad_tw is KEPT" claim -- CHECK A no longer reads it after N3).

D6 (R126(a)): the RW1c launch rebase on res_AU_M_O IS built, as its own `--stage rb` (N0), NOT
folded into `--stage model`. C-RB0 gates it in isolation before `--stage model` lands so the two
effects (the rebase mechanism; the exact AU_IAD_L law) are never scored as one number.

R126(b): C-PV (cpv_e4a.py, this row's sibling script) admits the R118-class widening: in any block
whose ESTIMATOR reads AU_YHAT_NM_DEM / AU_Q_NM_DEM_L history (employment, prices, business_inv,
fiscal, supply -- derived by grep, see cpv_e4a.py's own docstring for the method), only that
block's tree-marked "<- ESTIMATED" coefficients, their identity complements, and that host's own
h_pac_<h>_*/pac_<h>_* re-mints may move. Not this script's concern (cpv_e4a.py runs post-battery).

Readers of the retired w_iad_* traced (grep, this session): besides imports.mod/imports.m/
iad_weights.m (all rewritten below), the ONLY other SOURCE-level reader is
auspac/probes/bgp_probe.m:193 (`WNM = {'w_iad_c', ...}; pval(WNM{i})`) -- the spec's own
"Re-derivers" list marks it "(hand-run; disclose)", NOT rebuilt here (apply_NL4E1.py precedent).
It WILL error (undefined parameter) if run as-is after `--stage model`; disclosed, not fixed.
Every other w_iad_* hit is a GENERATED artefact (model/+consumption_joint*/driver.m,
model/consumption_joint*.mod, simulation/estimation/imports/*.inc) that a build/aggregate() pass
regenerates from the edited sources.

C-YNMD (spec sec2 P3, sec3 item 5): AU_YHAT_NM_DEM's and AU_Q_NM_DEM_L's HISTORIES move under this
row (au_iad_lvl0 is a CONSTANT and cancels in the diff, but AU_IAD_L's quarter-to-quarter GROWTH
genuinely differs between the two functionals at every quarter). This script cannot evaluate the
magnitude (no MATLAB run here); it is a battery-time evidence comparison (evidence_E4a/pre/ vs
post), not a script-level assertion.

NOT BUILT HERE (battery-time hand acts, apply_NL4E1.py precedent): the evidence_E4a/pre/ snapshot;
the pre-row AU_YHAT_NM_DEM/AU_Q_NM_DEM_L history save; the joint-model C-LIVE (needs a MATLAB
build/compile pass -- a static substitute, C-LIVE-SRC, is run below on the BLOCK source, which is
unaffected by F3(c)'s aggregation-reordering defect because it reads blocks/imports.mod directly,
before Dynare ever sees it); pilot_gate WALL 10 and Check H (need a compiled model); HY-S (needs
lr_probe.m against a compiled build_joint_mce); C-RB0 (needs a compiled model, auspac/parity/
nl_baseline_snap.m's own NL_TAG snapshot procedure, run between the two stages); C-Q1M + NEG-1
(nl4_e4a_controls.m, CWD auspac/model, called by name).

Usage: python3 apply_NL4E4a.py --stage {rb,model} [--root <auspac dir>]"""
import argparse
import pathlib
import re
import sys

SENT = 'ROW NL4-E4a'

# Check-T-style claim phrases (auspac/aux/check_auspac_claims.py CLASS_D_PHRASES and neighbours),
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


def edit(root, rel, pairs, sentinel_check=True):
    p = root / rel
    t = p.read_text()
    if sentinel_check and SENT in t:
        sys.exit(f'apply_NL4E4a: {rel} already carries the sentinel -- this stage already ran')
    for old, new, n_exp, what in pairs:
        scan_claims(new, f'{rel} ({what})')
        n = t.count(old)
        if n != n_exp:
            sys.exit(f'apply_NL4E4a: {rel}: anchor for {what} found {n} times, expected {n_exp}')
        t = t.replace(old, new)
    p.write_text(t)
    print(f'apply_NL4E4a: edited {rel} ({len(pairs)} anchors)')


# ==================================================================================================
# STAGE "rb": N0 only -- auspac/parity/auspac_baseline.m, the RW1c launch rebase on res_AU_M_O.
# ==================================================================================================
def stage_rb(root):
    N0_OLD = "        D = D - ybar;   % the uniform cyclical removal (0 unless AUSPAC_REBASE_YGAP=1)\n"
    N0_NEW = (
        "        if strcmp(RB{k,1}, 'res_AU_M_O') && ~strcmp(getenv('AUSPAC_REBASE_MLAUNCH'), '0')   % " + SENT + " (R116/R119): ON by default; '0' disables\n"
        "            % " + SENT + ": the RW1c mechanism (register 1.-561) on the IMPORT target -- the LAUNCH-QUARTER distance replaces the\n"
        "            % window mean, so AU_M_O(-1) - log(AU_M(-1)) read at Q1 is -ybar whatever constant the target's OLS absorbs (R101(e)).\n"
        "            % FRACTION throughout (log levels, a log distance); no bridge.\n"
        "            Dmw = D;\n"
        "            Dm  = log(dbase_full{'AU_M'}(last).data) - dbase_full{'AU_M_O'}(last).data;\n"
        "            assert(isfinite(Dm), 'auspac_baseline " + SENT + ": no finite launch-quarter AU_M / AU_M_O');\n"
        "            fprintf('  %-14s " + SENT + " launch-quarter D = %+.10f replaces window mean %+.10f (diff %+.10f)\\n', 'AU_M', Dm, Dmw, Dm - Dmw);\n"
        "            D = Dm;\n"
        "        end\n"
        "        D = D - ybar;   % the uniform cyclical removal (0 unless AUSPAC_REBASE_YGAP=1)\n"
    )
    edit(root, 'parity/auspac_baseline.m', [
        (N0_OLD, N0_NEW, 1, 'N0: RW1c launch rebase on res_AU_M_O'),
    ])
    print('apply_NL4E4a: --stage rb done (N0 only). Run control C-RB0 now, BEFORE --stage model:')
    print('  NL_TAG=E4aRB0 NL_REF=E4apre matlab -batch "nl_baseline_snap" (CWD auspac/model)')
    print('  A breach of the row-scope bar (P7''s bounds, every quarter to Q200) is a STOP.')


# ==================================================================================================
# STAGE "model": N1-N7.
# ==================================================================================================
def stage_model(root):
    # --------------------------------------------------------------------------------------------
    # E1 (unchanged by the amendment): auspac/iad_weights.m -- export w.mu, the RAW (non-normalised)
    # import-content coefficients, for iad_exact_level.m.
    # --------------------------------------------------------------------------------------------
    IW_OLD = (
        "% ⭑ THE ENERGY AUSPAC IS NO LONGER ABSENT -- it is built above (M5 STEP B+C, GATE 1).\n"
        "w.N = N;\n"
        "end\n"
    )
    IW_NEW = (
        "% ⭑ THE ENERGY AUSPAC IS NO LONGER ABSENT -- it is built above (M5 STEP B+C, GATE 1).\n"
        "w.N = N;\n"
        "\n"
        "% " + SENT + ": the RAW (non-normalised) import-content coefficients, for\n"
        "% auspac/iad_exact_level.m's log(Sum_j mu_j*D_j) -- the SAME primitives above, exported\n"
        "% rather than only consumed by the normalisation that produced w.c/.ibnm/.../.ig.\n"
        "w.mu = struct('c', mu_c, 'ib', mu_ib, 'ih', mu_ih, 'g', mu_g, 'x', mu_x, 'ig', mu_ig, 'ibm', om_ibm);\n"
        "end\n"
    )
    edit(root, 'iad_weights.m', [
        (IW_OLD, IW_NEW, 1, 'export w.mu'),
    ])

    # --------------------------------------------------------------------------------------------
    # N1 (replaces the earlier script's E2): imports.mod's PARAMETER DECLARATION -- N_iad_tw AND
    # the 7 retired w_iad_* are BOTH dropped from `parameters`; au_iad_lvl0 is declared instead.
    # (F2: N_iad_tw's only other reader is imports.m:46, rewritten by N3, so it is retired outright.)
    # --------------------------------------------------------------------------------------------
    N1_OLD = "N_iad_tw\nw_iad_c w_iad_ibnm w_iad_ibm w_iad_ih w_iad_g w_iad_x w_iad_ig\n"
    N1_NEW = "au_iad_lvl0   // " + SENT + ": the launch-level constant, auspac/iad_exact_level.m\n"

    # E3 (unchanged): the placeholder-value block -- remove the 7 retired assignments, placeholder
    # au_iad_lvl0 = 0 (imports.m sets the DERIVED value later).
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

    # N2a: [superseded] prefix on the comment at imports.mod:164-165 (a restatement, not a deletion).
    N2A_OLD = (
        "// production's N_iad_ne, au_pac.mod:1713. The ig leg is IN the normaliser: it is not\n"
        "// dropped, it is folded into the non-mining investment weight below.\n"
    )
    N2A_NEW = (
        "// [superseded " + SENT + "] production's N_iad_ne, au_pac.mod:1713. The ig leg is IN the\n"
        "// normaliser: it is not dropped, it is folded into the non-mining investment weight below.\n"
        "// N_iad_tw itself is RETIRED (its only other reader, imports.m's CHECK A, now recomputes\n"
        "// the normaliser from the primitives directly) -- mu_iad_*/om_iad_ibm are read RAW by the\n"
        "// exact AU_IAD_L law, below.\n"
    )

    # N2b: the N_iad_tw = ... 4-line formula retired to a one-line comment (F2).
    N2B_OLD = (
        "N_iad_tw = mu_iad_c*iad_w_c + mu_iad_ib*iad_w_ib*(1 - iad_w_ib_m)\n"
        "         + om_iad_ibm*iad_w_ib*iad_w_ib_m\n"
        "         + mu_iad_ih*iad_w_ih + mu_iad_g*iad_w_gc + mu_iad_x*iad_w_x\n"
        "         + mu_iad_ig*iad_w_gi;\n"
    )
    N2B_NEW = (
        "// " + SENT + ": N_iad_tw (production's N_iad_ne) retired with the seven w_iad_* it\n"
        "// normalised; the exact law reads mu_iad_*/om_iad_ibm raw and imports.m CHECK A recomputes\n"
        "// the normaliser from the primitives.\n"
    )

    # E4 (unchanged): the header supersession note and the equation itself, verbatim from the spec.
    E4_HDR_OLD = (
        "  // THE IMPORT-CONTENT-WEIGHTED FINAL-DEMAND INDEX (§1.-78, unchanged). An IDENTITY\n"
        "  // carrying a residual, and the residual is the guard: pilot_gate WALL 10 inverts\n"
        "  // res_AU_IAD_L on history and requires machine zero.\n"
    )
    E4_HDR_NEW = (
        E4_HDR_OLD +
        "  // [superseded " + SENT + "] \"unchanged\" described the WEIGHTS/PRIMITIVES, not the assembly: the\n"
        "  // equation below moved from the linear Sum_j w_j*log(D_j) to the EXACT log(Sum_j mu_j*D_j)\n"
        "  // + au_iad_lvl0 (auspac/iad_exact_level.m). Same primitives, same WALL 10 guard.\n"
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
    edit(root, 'blocks/imports.mod', [
        (N1_OLD, N1_NEW, 1, 'N1: declare au_iad_lvl0, remove N_iad_tw + the 7 retired w_iad_* from `parameters`'),
        (E3_OLD, E3_NEW, 1, 'E3 (unchanged): placeholder au_iad_lvl0 = 0, remove the 7 retired assignments (D5)'),
        (N2A_OLD, N2A_NEW, 1, 'N2a: [superseded] restatement on the preceding comment (imports.mod:164-165)'),
        (N2B_OLD, N2B_NEW, 1, 'N2b: N_iad_tw formula retired to a one-line comment (F2)'),
        (E4_HDR_OLD, E4_HDR_NEW, 1, 'E4 (unchanged): [superseded] note on the equation''s comment block'),
        (E4_EQ_OLD, E4_EQ_NEW, 1, 'E4 (unchanged): AU_IAD_L exact-levels-sum equation'),
    ])

    # --------------------------------------------------------------------------------------------
    # E5 (unchanged): auspac/data/build_dbase.m -- AU_IAD_L's history via the new helper.
    # AU_IAD_E_L (the energy counterpart, two lines below) is UNCHANGED (spec sec0).
    # --------------------------------------------------------------------------------------------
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
    edit(root, 'data/build_dbase.m', [
        (E5_OLD, E5_NEW, 1, 'E5 (unchanged): AU_IAD_L history via iad_exact_level.m'),
    ])

    # --------------------------------------------------------------------------------------------
    # E6 (unchanged): auspac/iad_exact_level.m -- NEW FILE.
    # --------------------------------------------------------------------------------------------
    HELPER = root / 'iad_exact_level.m'
    if HELPER.exists():
        sys.exit('apply_NL4E4a: iad_exact_level.m already exists')
    HELPER_TEXT = """function [x, c0] = iad_exact_level(L, k)
% iad_exact_level -- """ + SENT + """ (research/model_build/programmes/nonlinear_scope_2026-09-26/specs/
% SPEC_NL4-E4a_AMENDMENT_R119.md sec1 N.6/E6): the EXACT import-content-weighted demand index,
% log(Sum_j mu_j*D_j), against the RETIRED linear form Sum_j w_j*log(D_j) it replaces in
% imports.mod's [name='AU_IAD_L'] equation (register §1.-78; auspac/iad_weights.m's mu/w
% primitives, production's own I-O construction, unchanged). Called by data/build_dbase.m (the
% history) and blocks/imports.m (the launch-level parameter au_iad_lvl0 and CONTROL C-IAD) -- ONE
% definition, on the iad_weights.m precedent.
%
% L is a struct with numeric column fields HH_COR, IB_NM, IB_M, IH, G, X, IG -- the same seven
% series the retired linear law read (iad_weights.m's c/ibnm/ibm/ih/g/x/ig legs).
%
% k is the launch index. If omitted or empty, this function finds its own, on E3's OWN convention
% (SPEC_NL4-E3_E4.md E3 sec1 item E1, auspac/ydom_launch_shares.m): the last index where every one
% of the seven series is finite, asserted to equal the last finite index of L.IB_M (the
% auspac_baseline launch, register §1.-628). E4a's own spec says explicitly to fall back to this
% when NL4-E3 (a separate row) has not landed -- as of this row it has not, so build_dbase.m calls
% this function without k.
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
    'iad_exact_level: launch index disagrees with the auspac_baseline launch (last finite AU_IB_M)');

exist_k = iw.c*log(L.HH_COR(k)) + iw.ibnm*log(L.IB_NM(k)) + iw.ibm*log(L.IB_M(k)) ...
        + iw.ih*log(L.IH(k)) + iw.g*log(L.G(k)) + iw.x*log(L.X(k)) + iw.ig*log(L.IG(k));
c0 = exist_k - x(k);
end
"""
    scan_claims(HELPER_TEXT, 'iad_exact_level.m (new file)')
    HELPER.write_text(HELPER_TEXT)
    print('apply_NL4E4a: wrote iad_exact_level.m (auspac root)')

    # --------------------------------------------------------------------------------------------
    # N3: imports.m:46 -- CHECK A no longer reads pval('N_iad_tw') (F2); it recomputes the
    # normaliser from the primitives directly and asserts it against production's N_iad_ne.
    # --------------------------------------------------------------------------------------------
    N3_OLD = "N_full = pval('N_iad_tw');   % includes the ig leg, exactly as production's N_iad_ne does\n"
    N3_NEW = (
        "N_full = pval('mu_iad_c')*pval('iad_w_c') + pval('mu_iad_ib')*pval('iad_w_ib')*(1 - pval('iad_w_ib_m')) ...\n"
        "       + pval('om_iad_ibm')*pval('iad_w_ib')*pval('iad_w_ib_m') + pval('mu_iad_ih')*pval('iad_w_ih') ...\n"
        "       + pval('mu_iad_g')*pval('iad_w_gc') + pval('mu_iad_x')*pval('iad_w_x') + pval('mu_iad_ig')*pval('iad_w_gi');   % "
        + SENT + ": N_iad_tw retired (F2); the ig leg included, as production's N_iad_ne\n"
        "assert(abs(N_full - pprod('N_iad_ne')) < 1e-14, ...\n"
        "    'imports " + SENT + " CHECK A: recomputed normaliser %.17g ~= production N_iad_ne %.17g', N_full, pprod('N_iad_ne'));\n"
    )

    # E7A (unchanged): CHECK B/C rewritten on iw (spec item 5 bullet 2).
    E7A_OLD = (
        "% CHECK B — the six auspac weights sum to ONE (what makes \"unit elasticity\" a restriction\n"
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
        "% seven auspac weights, read from iad_weights.m (iw.c/.ibnm/.../.ig, NOT .mod parameters since\n"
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

    # E7b (unchanged): g_iad_val, rewritten to read iw.* (spec item 5 bullet 3).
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

    # N6/E7c: au_iad_lvl0 set + CONTROL C-IAD (launch-normalised arm L, N6), + Check D collision
    # sweep over pnames() in both directions (N6's second half).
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
        "% log(Sum_j mu_j*D_j) + au_iad_lvl0 (imports.mod; auspac/iad_exact_level.m). au_iad_lvl0 is\n"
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
        "% CONTROL Check D (au_iad_lvl0 collision, C2-C5 idiom above, BOTH directions, over the LIVE\n"
        "% parameter list) -- " + SENT + " N6.\n"
        "all_pn_iad = pnames();\n"
        "for jd = 1:numel(all_pn_iad)\n"
        "    if strcmp(all_pn_iad{jd}, 'au_iad_lvl0'), continue; end\n"
        "    assert(isempty(strfind(all_pn_iad{jd}, 'au_iad_lvl0')) && isempty(strfind('au_iad_lvl0', all_pn_iad{jd})), ...\n"
        "        ['imports " + SENT + " Check D: parameter name collision -- au_iad_lvl0 and %s are in a ' ...\n"
        "         'SUBSTRING relation and dyn_ols resolves by substring. Rename one.'], all_pn_iad{jd});\n"
        "end\n"
        "\n"
        "% CONTROL C-IAD (whole series, SPEC_NL4-E3_E4.md E4a sec3 item 3 / AMENDMENT sec1 N6).\n"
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
        "iad_k     = find(isfinite(Liad.IB_M), 1, 'last');   % " + SENT + " N6: moved ABOVE arm L -- needed for the launch normalisation\n"
        "% " + SENT + " N6 (F3(b)): LAUNCH-NORMALISED. The un-normalised wedge is dominated by the constant c0 (~0.106) and\n"
        "% swamps any history-shaped bound; subtracting the wedge's OWN launch-quarter value isolates the part that varies.\n"
        "iad_wn    = (iad_ex - iad_geo) - (iad_ex(iad_k) - iad_geo(iad_k));\n"
        "iad_wedge = iad_wn(iad_fin);\n"
        "iad_armL  = max(abs(iad_wedge));\n"
        "iad_armL_bar = 0.5 * 5.36159e-03;   % " + SENT + " N6: 0.5 x T0's history |mean_OLS(IAD_ex-IAD_geo)| = |Delta_const|, the SAME launch-normalised wedge\n"
        "assert(iad_armL >= iad_armL_bar, ...\n"
        "    'imports " + SENT + " C-IAD arm L: max|launch-normalised wedge| %.3e is below 0.5x T0''s history |Delta_const| %.3e', ...\n"
        "    iad_armL, iad_armL_bar);\n"
        "% " + SENT + " F3(d), DISCLOSED: this recomputes the SAME formula iad_exact_level.m used to derive c0, so it is\n"
        "% close to tautological as a CHECK on the launch-continuity CONSTRUCTION, not an independent test of it.\n"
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

    # E7d (extended by N5): CHECK B/C print lines + the au_iad_lvl0 DERIVED report line + the
    # SEVEN mu_iad_*/om_iad_ibm PORTED report tags (N5 -- Check V needs these).
    E7D_OLD = (
        "fprintf(fid, 'CHECK B the six auspac weights sum to %.16f (wall |.-1| < 1e-14) : %s\\n', sum(W6), string(okB));\n"
        "fprintf(fid, 'CHECK C .mod weights == ../iad_weights.m (the bridge''s own copy) : %s\\n\\n', string(okC));\n"
    )
    E7D_NEW = (
        "fprintf(fid, 'CHECK B the seven iad_weights.m shares sum to %.16f (wall |.-1| < 1e-14) : %s\\n', sum(W6), string(okB));\n"
        "fprintf(fid, 'CHECK C .mod mu_iad_*/om_iad_ibm == iad_weights.m iw.mu.* (wall 1e-15, " + SENT + ") : %s\\n\\n', string(okC));\n"
        "fprintf(fid, '  %-24s = %+.10f   <- " + SENT + ": DERIVED, keeps AU_IAD_L(launch) at the retired linear form''s own value (iad_exact_level.m)\\n', 'au_iad_lvl0', pval('au_iad_lvl0'));\n"
        "% " + SENT + " N5 (F3(a), Check V): the seven primitives are now CHERRYPICKED LIVE parameters\n"
        "% (the exact equation reads them directly) and need an explicit PORTED tag each.\n"
        "pn_iad = {'mu_iad_c','mu_iad_ib','om_iad_ibm','mu_iad_ih','mu_iad_g','mu_iad_x','mu_iad_ig'};\n"
        "for kiad = 1:7\n"
        "    fprintf(fid, '  %-24s = %.15f   <- PORTED (au_pac.mod io_bridge imp_* row; " + SENT + ": read by the exact AU_IAD_L law)\\n', pn_iad{kiad}, pval(pn_iad{kiad}));\n"
        "end\n"
    )

    # E7e (unchanged): the "SEVEN WEIGHTS ACTUALLY SHIPPED" report loop -- pval(wn{k}) no longer
    # resolves (the names are gone from the .mod); read iw.* instead.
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

    edit(root, 'blocks/imports.m', [
        (N3_OLD, N3_NEW, 1, 'N3: CHECK A recomputes the normaliser from the primitives (F2)'),
        (E7A_OLD, E7A_NEW, 1, 'E7a (unchanged): CHECK B/C rewritten on iw'),
        (E7B_OLD, E7B_NEW, 1, 'E7b (unchanged): g_iad_val reads iw.*'),
        (E7C_ANCHOR_OLD, E7C_NEW, 1, 'N6/E7c: au_iad_lvl0 set + Check D collision + CONTROL C-IAD (launch-normalised)'),
        (E7D_OLD, E7D_NEW, 1, 'N5/E7d: CHECK B/C print lines + au_iad_lvl0 DERIVED + 7 PORTED tags'),
        (E7E_OLD, E7E_NEW, 1, 'E7e (unchanged): "SEVEN WEIGHTS" report loop reads iw.*, header restated'),
    ])

    # ==============================================================================================
    # CHECK C-LIVE-SRC (post-edit, MATLAB-free): a static substitute for the spec's C-LIVE (sec3
    # item 6), which needs the COMPILED joint (not run here -- F3(c): the joint's operand order is
    # NOT the source order, so this check is unaffected only because it reads the BLOCK source
    # directly, before Dynare ever aggregates it).
    # ==============================================================================================
    def check_live_src():
        text = (root / 'blocks/imports.mod').read_text()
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

    # ==============================================================================================
    # Collision grep (script-level, static): au_iad_lvl0 must not be a substring of, or contain as a
    # substring, any other declared parameter name in imports.mod. (imports.m's own runtime Check D,
    # N6, sweeps the LIVE pnames() list; this is the source-level counterpart.)
    # ==============================================================================================
    def check_collision():
        text = (root / 'blocks/imports.mod').read_text()
        names = set(re.findall(r'\b(au_[a-z0-9_]+|mu_iad_[a-z0-9_]+|om_iad_ibm|w_iad_[a-z0-9_]+|iad_w_[a-z0-9_]+|N_iad_[a-z0-9_]+|chi_[a-z0-9_]+)\b', text))
        for n in sorted(names):
            if n == 'au_iad_lvl0':
                continue
            if 'au_iad_lvl0' in n or n in 'au_iad_lvl0':
                sys.exit(f'apply_NL4E4a: collision: au_iad_lvl0 and {n} are in a substring relation')
        print(f'apply_NL4E4a: collision grep PASSED: au_iad_lvl0 substring-clean against {len(names)} imports.mod names')

    check_collision()

    # ==============================================================================================
    # Post-apply assertion (F2): N_iad_tw occurs 0 times under auspac/{blocks,data,gates,probes,
    # parity,aux} sources, excluding generated JSON. "Sources" is read as CODE, on the
    # nl6_c1b_controls.m precedent (`regexprep(strsplit(src, newline), '//.*', '')`, its own
    # code-lines-only idiom for exactly this question): a line comment DISCLOSING the retirement
    # (this row's own edits do exactly that, in imports.mod/imports.m, per CLAUDE.md's
    # "[superseded] restates, never deletes" convention) is not a live reader, so trailing `//`
    # (.mod) / `%` (.m) comment text is stripped before the substring search. Also excluded: any
    # path with a Dynare namespace directory component (starts with '+') -- a GENERATED artefact
    # from a PRIOR local compile of the untouched imports.mod (gitignored, `.gitignore:305`), which
    # a build/aggregate() pass regenerates from the edited sources and is not this script's concern
    # (the same class as the docstring's "model/+consumption_joint*/driver.m ... not this script's
    # concern" disclosure).
    # ==============================================================================================
    def strip_line_comments(txt):
        out = []
        for ln in txt.splitlines():
            i_mod = ln.find('//')
            i_pct = ln.find('%')
            i = min([x for x in (i_mod, i_pct) if x >= 0], default=-1)
            out.append(ln if i < 0 else ln[:i])
        return '\n'.join(out)

    def check_n_iad_tw_retired():
        dirs = ['blocks', 'data', 'gates', 'probes', 'parity', 'aux']
        hits = []
        for d in dirs:
            dp = root / d
            if not dp.is_dir():
                continue
            for f in sorted(dp.rglob('*')):
                if not f.is_file() or f.suffix == '.json':
                    continue
                if any(part.startswith('+') for part in f.relative_to(root).parts):
                    continue
                try:
                    txt = f.read_text(errors='replace')
                except (UnicodeDecodeError, OSError):
                    continue
                if 'N_iad_tw' in strip_line_comments(txt):
                    hits.append(str(f.relative_to(root)))
        if hits:
            sys.exit(f'apply_NL4E4a: N_iad_tw still occurs in live code in {hits} -- F2 retirement incomplete')
        print(f'apply_NL4E4a: N_iad_tw retirement PASSED: 0 live-code occurrences under auspac/{{{",".join(dirs)}}} (excl. JSON, generated +namespaces, comments)')

    check_n_iad_tw_retired()

    print('apply_NL4E4a: --stage model done')
    print('apply_NL4E4a: NOT BUILT HERE (battery-time hand acts, apply_NL4E1.py precedent):')
    print('  evidence_E4a/pre/ snapshot (parameter-values.inc + block reports) + nl_baseline_snap;')
    print('  the pre-row AU_YHAT_NM_DEM / AU_Q_NM_DEM_L history save (C-YNMD''s other half);')
    print('  the joint-model C-LIVE (needs a MATLAB build/compile pass; C-LIVE-SRC above is the static substitute);')
    print('  pilot_gate WALL 10, Check H, HY-S, C-RB0 (all need a compiled model);')
    print('  auspac/probes/bgp_probe.m:193 (hand-run; reads the now-removed w_iad_* by pval -- WILL')
    print('    error until hand-patched to read iad_weights().c/.ibnm/... instead; disclosed, not fixed);')
    print('  cpv_e4a.py (C-PV, the R126(b) widening) and nl4_e4a_controls.m (C-Q1M + NEG-1).')


# ==================================================================================================
# Mark PREREG_NL4_WAVE1.md:42 [superseded] -- "this one edits research/, resolve it relative to
# --root's parent" (the spec amendment's own instruction; --root is the auspac dir, so its parent
# is the scratch/repo root that also holds research/).
# ==================================================================================================
def mark_prereg_superseded(root):
    prereg = root.parent / 'research' / 'model_build' / 'programmes' / 'nonlinear_scope_2026-09-26' / 'PREREG_NL4_WAVE1.md'
    if not prereg.is_file():
        sys.exit(f'apply_NL4E4a: PREREG_NL4_WAVE1.md not found at {prereg}')
    OLD = (
        "- **E4a:** the D6 launch rebase is NOT built. `auspac_baseline.m` is outside the spec's file "
        "list. The residual no-shock Q1 imports-target step equals Δconst, with ecm·Δconst "
        "= −2.57e-4 (the T0). **C-YNMD:** the histories of AU_YHAT_NM_DEM / AU_Q_NM_DEM_L move "
        "through the M5 fixed point; the spec bounds max|Δ| at 1e-3, and a breach STOPS the row. "
        "`probes/bgp_probe.m` (hand-run) will error after E4a because it reads `w_iad_*`; this is disclosed."
    )
    NEW = (
        "- **E4a:** [superseded NL4-E4a] the D6 launch rebase IS built, as its own `--stage rb` "
        "(N0, auspac/parity/auspac_baseline.m), gated by control C-RB0, per ruling R126(a). The claim "
        "this bullet used to make -- \"the residual no-shock Q1 imports-target step equals Δconst\" "
        "-- was WRONG under the default baseline (SPEC_NL4-E4a_AMENDMENT_R119.md finding F1: the "
        "step is au_ecm_pac_m·Δconst = −2.57e-4 under res_carry='rebase''s default "
        "re-centring, not Δconst itself, and RW1c's launch-quarter mechanism removes it, not a "
        "hand −Δconst add-factor). **C-YNMD:** the histories of AU_YHAT_NM_DEM / "
        "AU_Q_NM_DEM_L move through the M5 fixed point; the spec bounds max|Δ| at 1e-3, and a "
        "breach STOPS the row. `probes/bgp_probe.m` (hand-run) will error after E4a because it reads "
        "`w_iad_*`; this is disclosed."
    )
    t = prereg.read_text()
    if '[superseded NL4-E4a]' in t:
        sys.exit('apply_NL4E4a: PREREG_NL4_WAVE1.md already carries the [superseded NL4-E4a] mark')
    n = t.count(OLD)
    if n != 1:
        sys.exit(f'apply_NL4E4a: PREREG_NL4_WAVE1.md: E4a disclosure bullet found {n} times, expected 1')
    t = t.replace(OLD, NEW)
    prereg.write_text(t)
    print(f'apply_NL4E4a: marked {prereg} line 42 [superseded NL4-E4a]')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--stage', required=True, choices=['rb', 'model'])
    ap.add_argument('--root', default=None)
    args = ap.parse_args()
    root = pathlib.Path(args.root).resolve() if args.root else (pathlib.Path(__file__).resolve().parents[2] / 'auspac')
    if not root.is_dir():
        sys.exit(f'apply_NL4E4a: --root {root} is not a directory')

    if args.stage == 'rb':
        stage_rb(root)
    else:
        stage_model(root)
        mark_prereg_superseded(root)

    print('apply_NL4E4a: done (stage=%s)' % args.stage)


if __name__ == '__main__':
    main()
