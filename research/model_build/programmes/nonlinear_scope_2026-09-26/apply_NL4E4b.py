#!/usr/bin/env python3
"""apply_NL4E4b.py -- ROW NL4-E4b: AU_PI_AU (the CPI aggregate) moves from the linear
Sum_j w_j*pi_j (retired) onto the EXACT Lowe LEVEL index, log(Sum_j w_j*e^{p_j-p_j0}), written as
a growth-rate law over four new launch-zero relative-level accumulators AU_LOWE_R_FOOD/EN/RENT/
CORE (research/model_build/programmes/nonlinear_scope_2026-09-26/specs/SPEC_NL4-E3_E4.md A2.1, amended in full by
specs/SPEC_NL4-E4b_AMENDMENT.md -- F1-F7, sec1 E1-E9, sec2 predictions, sec3 controls, sec4 kills;
rulings R120 (BUILD stands, own row, HY-S mandatory) and R129 (P-rows are predictions unless the
spec makes them STOPs); register 1.-664). `--root <auspac dir>` retargets at a scratch clone --
REQUIRED by CLAUDE.md: this script resolves its own target from `__file__` and must NEVER run
against the real tree without `--root`.

THE CHANGE, in one paragraph (amendment sec0). AU_PI_AU is currently a RESIDUAL-FREE weighted sum
of four component PERCENT rates (food/energy/rent/core). The Lowe form instead carries the
relative PRICE LEVEL of each component (FRACTION, unit-root, launch-zero at kL = the auspac_baseline
launch quarter, tied by the identity Sum_j w_j*e^{R_j} == 1 which the law preserves exactly) and
recovers the headline RATE as 100*log(Sum_j w_j*e^{R_j(-1)+pi_j/100}) every quarter -- Jensen's
inequality makes this level-consistent rate >= the linear sum, by a wedge that is a SECOND-ORDER
function of cross-sectional relative-price dispersion (T0: no-shock max level Jensen J = 1.010e-05,
growth wedge loaded onto AU_PI_GAP up to 2.29e-4 %/q). No parameter is added or removed: the four
weights (au_cpi_w_food/en/rent, core = 1-sum) are UNCHANGED, so there is no dyn_ols substring risk
and Check D has nothing new to sweep.

F1-F7 (amendment, read first, each fixes a specific defect in the ORIGINAL A2.1 spec text this row
also amends -- SEE mark_spec_superseded() below for the ONE mark this script itself applies):
  F1: A2.1's "res_AU_PQ_C ... is CARRIED (trailing-window mean)" is FALSE under the default
      baseline (auspac_baseline.m:272 res_carry='rebase' default; :148 zeroes every res_* on the
      projection; the :490 carry block only runs when res_carry NOT IN {none,rebase}). So
      res_AU_PQ_C == 0 on every default-path projection, before and after this row -- C-CARRY
      (nl4_e4b_controls.m) is disclosure-only on the default path, live only under
      AUSPAC_RES_CARRY=hosts. This script marks A2.1's own sentence [superseded NL4-E4b] --
      research/, not a Check-T-scanned auspac source, so it uses the CLAUDE.md bracketed-name
      form rather than Check T's bare-bracket form (see the SUPERSEDED_RE note below).
  F2: the base quarter is kL = the last finite dbase.AU_IB_M (the auspac_baseline launch, register
      1.-628, read at prices.m:1861 in the CURRENT tree -- an exact line cite is not re-verified
      here since it is outside this row's edit list), NOT literally "last all-finite quarter"
      (kE): CPI data may reach a later quarter than the launch series. The law is generated on
      to kE; C-E4b (i) is tested at kL specifically.
  F3: PJ is already a captured production model_object struct in prices.m (line ~45/46: `pprod`);
      R/L are pre-existing loop locals (~line 683). Every NEW local this row introduces takes the
      prefix `lw_`.
  F4: no launch rebase (R101(e)) is needed or built -- algebra, not a re-litigation of R101(e)
      itself: nothing reads the CPI LEVEL except through a RATE (AU_PIBAR, AU_PI_GAP, AU_PI_AU's
      own law), AU_PI_AU has no lagged reader (only AU_PI_AU_NONTRAD and its own law read it), and
      at launch the shares are w exactly so the launch quarter differs from the retired linear
      form only by the within-quarter Jensen RATE term, which is bounded and not a level.
  F5: C-E4b (iii) ("law re-evaluation") is near-tautological (it recomputes the SAME lw_R history
      the main loop built) -- disclosed in the control's own comment, not hidden. The independent
      evaluation is Check H (Python, against the compiled joint), run at battery time.
  F6: HY-S's arm for this row is `eps_pibar_perm` (the row's own LR4 wall arm), NOT the E3/E4a
      default `eps_pop_bar_B` -- set in the per-row gate list (PREREG_NL4E4B.md), not built here.
  F7: C-PV's admissible-move set is EMPTY for this row (cpv_e4b.py, the R126(b)-style widening
      check finds NO block whose ESTIMATOR reads the closure {AU_PI_AU, AU_LOWE_R_*} -> prices'
      own estimator does not read them either) -- see cpv_e4b.py's own docstring for the method.

Sentinel: `ROW NL4-E4b` and `AU_LOWE` each occur 0 times under auspac/ before this script runs
(checked tree-wide below, not just in the two edited files); the script exits before touching
anything if either is already present, so a second run is refused.

Files touched: auspac/blocks/prices.mod, auspac/blocks/prices.m (E1-E9, sec1) and (research-side,
NOT auspac) specs/SPEC_NL4-E3_E4.md's own A2.1 "CARRIED" sentence, marked [superseded NL4-E4b]
per F1, resolved relative to --root's PARENT (the amendment's own instruction -- --root is the
auspac dir, so its parent is the scratch/repo root that also holds research/).

NOT BUILT HERE (battery-time hand acts, apply_NL4E4a.py precedent): the evidence_E4b/pre/ snapshot
(every *.inc, joint, dbase, `NL_TAG=E4bpre nl_baseline_snap`); Check H, C-LIVE (the COMPILED
joint's own token check -- a MATLAB-free STATIC SUBSTITUTE, C-LIVE-SRC, runs below on the
just-edited prices.mod SOURCE, since this row's C-LIVE line (unlike E4a's) is on a line prices.mod
itself declares and Dynare's own aggregation does not reorder the block-local `[name='AU_PI_AU']`
tag before it exists as a joint equation -- disclosed as a substitute regardless, on the
apply_NL4E4a.py C-LIVE-SRC precedent); HY-S, C-HY, C-NS, C-LAUNCH, C-W3 (all need a compiled
model -- nl4_e4b_controls.m, run by name, CWD auspac/model); C-PV (cpv_e4b.py, run post-battery
against the dbase/inc snapshots); the coverage_map_pin.txt `pi_au` PORT -> PORT-EXACT relabel and
the D-b4 landing hand act (the principal's act, per the amendment's sec5 RISKS).

Usage: python3 apply_NL4E4b.py [--root <auspac dir>]"""
import argparse
import pathlib
import re
import sys

SENT = 'ROW NL4-E4b'

# ---------------------------------------------------------------------------------------------
# Check-T phrase hygiene (auspac/aux/check_auspac_claims.py CLASS_D/X/R_PHRASES, :84-109),
# reproduced verbatim (not imported: this script must also work against a scratch clone, the
# apply_NL4E4a.py precedent) so every NEWLY INSERTED comment/code line is swept before it is
# written. A hit refuses the whole apply.
# ---------------------------------------------------------------------------------------------
CLASS_D_PHRASES = [
    r'\bno\s+term\s+structure\b', r'\bresidual\s+alone\b', r'\bown\s+residual\b',
    r'\bthere\s+is\s+no\b', r'\bthere\s+was\s+no\b', r'\bhas\s+no\b', r'\bhad\s+no\b',
    r'\bhave\s+no\b', r'\bnothing\s+(?:reads|drives|feeds|pulls)\b', r'\bnot\s+wired\b',
    r'\bno\s+driver\b', r'\bis\s+absent\b', r'\bwas\s+absent\b', r'\bare\s+absent\b',
    r'\bdid\s+not\s+exist\b', r'\bdoes\s+not\s+exist\b', r'\bcannot\s+reach\b',
    r'\breach\w*\s+.{0,30}through\s+nothing\b', r'\bby\s+no\s+path\b', r'\bnever\s+moves\b',
    r'\bno\s+channel\b', r'\bno\s+transmission\b', r'\bstill\s+no\b', r'\bstill\s+absent\b',
]
CLASS_X_PHRASES = [
    r'\bis\s+exogenous\b', r'\bstays\s+exogenous\b', r'\bremains\s+exogenous\b',
    r'\bheld\s+(?:constant|fixed|flat)\b', r'\bis\s+not\s+endogenous\b',
]
CLASS_R_PHRASES = [
    r'\bread\s+by\s+nothing\b', r'\bnothing\s+reads\b', r'\bno\s+reader\b', r'\bnot\s+read\s+by\s+any\b',
]
CLAIM_PHRASE_RE = re.compile('|'.join(CLASS_D_PHRASES + CLASS_X_PHRASES + CLASS_R_PHRASES), re.I)
# check_auspac_claims.py's SUPERSEDED_RE is the LITERAL bracket `[superseded]` (no content) or
# `[historical]` / `SUPERSEDED:` / `HISTORICAL:` -- NOT CLAUDE.md's `[superseded ROW]` form (a
# space plus content between the word and the closing bracket defeats it). The ONE auspac-side
# comment this row inserts that must survive Check T (E3, below) is written in Check T's own
# literal form for exactly this reason -- disclosed here, not assumed.
SUPERSEDED_RE = re.compile(r'\[superseded\]|\[historical\]|\bSUPERSEDED:|\bHISTORICAL:', re.I)


def scan_claims(text, where):
    for line in text.split('\n'):
        if SUPERSEDED_RE.search(line):
            continue
        m = CLAIM_PHRASE_RE.search(line)
        if m:
            sys.exit(f"apply_NL4E4b: {where}: new text carries a Check-T claim phrase ({m.group(0)!r}) -- refused")


def edit(root, rel, pairs):
    p = root / rel
    t = p.read_text()
    if SENT in t:
        sys.exit(f'apply_NL4E4b: {rel} already carries the sentinel -- this row already ran')
    for old, new, n_exp, what in pairs:
        scan_claims(new, f'{rel} ({what})')
        n = t.count(old)
        if n != n_exp:
            sys.exit(f'apply_NL4E4b: {rel}: anchor for {what} found {n} times, expected {n_exp}')
        t = t.replace(old, new)
    p.write_text(t)
    print(f'apply_NL4E4b: edited {rel} ({len(pairs)} anchors)')


def assert_sentinel_absent(root):
    """Sentinel (amendment sec1 header): `ROW NL4-E4b` and `AU_LOWE` each occur 0 times under
    auspac/ before this script touches anything. Swept tree-wide (not just prices.mod/prices.m),
    excluding generated Dynare +namespaces and .git, on the apply_NL4E4a.py check_n_iad_tw_retired
    precedent."""
    hits_sent, hits_lowe = [], []
    for f in sorted(root.rglob('*')):
        if not f.is_file():
            continue
        if any(part.startswith('+') or part == '.git' for part in f.relative_to(root).parts):
            continue
        if f.suffix in ('.json', '.mat', '.png', '.pdf'):
            continue
        try:
            txt = f.read_text(errors='replace')
        except OSError:
            continue
        if SENT in txt:
            hits_sent.append(str(f.relative_to(root)))
        if 'AU_LOWE' in txt:
            hits_lowe.append(str(f.relative_to(root)))
    if hits_sent:
        sys.exit(f'apply_NL4E4b: sentinel {SENT!r} already present in {hits_sent} -- refused (already applied)')
    if hits_lowe:
        sys.exit(f'apply_NL4E4b: AU_LOWE already present in {hits_lowe} -- refused (already applied)')
    print(f'apply_NL4E4b: sentinel check PASSED -- 0 occurrences of {SENT!r} and "AU_LOWE" under {root}')


# ==================================================================================================
# sec1 E1-E3: prices.mod
# ==================================================================================================
def edit_mod(root):
    # E1: the whole-line anchor AU_PI_AU_NONTRAD (:302, regex ^AU_PI_AU_NONTRAD$, closed by the var
    # block's own ';' line) -- insert the four new endogenous names, no comments/';'/brackets.
    E1_OLD = "AU_PI_AU_NONTRAD\n;\n"
    E1_NEW = "AU_PI_AU_NONTRAD\nAU_LOWE_R_FOOD\nAU_LOWE_R_EN\nAU_LOWE_R_RENT\nAU_LOWE_R_CORE\n;\n"

    # E2: the 3-line linear-aggregate RHS (:1693-1695) -> the 4-line Lowe law + 4 tagged R laws
    # (amendment sec1 item 2, verbatim). The `[name='AU_PI_AU']` tag line ABOVE this anchor is
    # untouched.
    E2_OLD = (
        "  AU_PI_AU = au_cpi_w_food*AU_PI_AU_FOOD + au_cpi_w_en*AU_PI_AU_EN\n"
        "           + au_cpi_w_rent*(AU_PIBAR + AU_PI_Q_DW)\n"
        "           + (1 - au_cpi_w_food - au_cpi_w_en - au_cpi_w_rent)*AU_PI_AU_CORE;\n"
    )
    E2_NEW = (
        "  AU_PI_AU = 100*log( au_cpi_w_food*exp(AU_LOWE_R_FOOD(-1) + AU_PI_AU_FOOD/100)\n"
        "                    + au_cpi_w_en*exp(AU_LOWE_R_EN(-1) + AU_PI_AU_EN/100)\n"
        "                    + au_cpi_w_rent*exp(AU_LOWE_R_RENT(-1) + (AU_PIBAR + AU_PI_Q_DW)/100)\n"
        "                    + (1 - au_cpi_w_food - au_cpi_w_en - au_cpi_w_rent)*exp(AU_LOWE_R_CORE(-1) + AU_PI_AU_CORE/100) );   // "
        + SENT + " Lowe\n"
        "  [name='AU_LOWE_R_FOOD']\n"
        "  AU_LOWE_R_FOOD = AU_LOWE_R_FOOD(-1) + (AU_PI_AU_FOOD - AU_PI_AU)/100;\n"
        "  [name='AU_LOWE_R_EN']\n"
        "  AU_LOWE_R_EN = AU_LOWE_R_EN(-1) + (AU_PI_AU_EN - AU_PI_AU)/100;\n"
        "  [name='AU_LOWE_R_RENT']\n"
        "  AU_LOWE_R_RENT = AU_LOWE_R_RENT(-1) + (AU_PIBAR + AU_PI_Q_DW - AU_PI_AU)/100;\n"
        "  [name='AU_LOWE_R_CORE']\n"
        "  AU_LOWE_R_CORE = AU_LOWE_R_CORE(-1) + (AU_PI_AU_CORE - AU_PI_AU)/100;\n"
    )

    # E3: the header supersession note (Check T's OWN literal `[superseded]` form -- SUPERSEDED_RE
    # above -- so this comment, unlike the other new comments here, is EXEMPT from the phrase
    # sweep by construction, though it does not use a banned phrase anyway).
    E3_OLD = "  // au_pac.mod:2293 -- the CPI as a structural aggregate. RESIDUAL-FREE, as production's is.\n"
    E3_NEW = (
        "  // [superseded] " + SENT + " 2026-09-27: the linear aggregate is now the Lowe level form below\n"
        + E3_OLD
    )

    edit(root, 'blocks/prices.mod', [
        (E1_OLD, E1_NEW, 1, 'E1: declare AU_LOWE_R_FOOD/EN/RENT/CORE'),
        (E2_OLD, E2_NEW, 1, 'E2: AU_PI_AU Lowe level law + 4 tagged R laws'),
        (E3_OLD, E3_NEW, 1, 'E3: [superseded] header note above the AU_PI_AU equation block'),
    ])


# ==================================================================================================
# sec1 E4-E9: prices.m
# ==================================================================================================
def edit_m(root):
    # E4: the piau linear-combination assignment (:1634-1635) -> the lw_ construction (amendment
    # sec1 "E4's body", VERBATIM). lw_lin is kept only for C-E4b (vi)/(vii) below.
    E4_OLD = (
        "piau   = port_ag.au_cpi_w_food*pifd + port_ag.au_cpi_w_en*pien ...\n"
        "       + port_ag.au_cpi_w_rent*(Bq + dbase.AU_PI_Q_DW.data) + ag_core_w*picore;\n"
    )
    E4_NEW = (
        "% " + SENT + ": the EXACT Lowe level law (SPEC_NL4-E4b_AMENDMENT.md sec1 E4). UNITS: lw_PJ is\n"
        "% PERCENT (%/q rates); lw_R is FRACTION (log relative level, launch-zero at lw_kL). Every new\n"
        "% local here takes the lw_ prefix (F3): PJ/R/L are already used elsewhere in this file.\n"
        "lw_PJ = [pifd, pien, Bq + dbase.AU_PI_Q_DW.data, picore];\n"
        "lw_W  = [port_ag.au_cpi_w_food, port_ag.au_cpi_w_en, port_ag.au_cpi_w_rent, ag_core_w];\n"
        "lw_lin = lw_PJ*lw_W';                          % the linear aggregate, kept only for C-E4b (vi)/(vii)\n"
        "lw_fin = all(isfinite(lw_PJ),2); lw_kE = find(lw_fin,1,'last');\n"
        "lw_s0 = find(~lw_fin(1:lw_kE),1,'last') + 1; if isempty(lw_s0), lw_s0 = 1; end\n"
        "assert(lw_s0 >= 2 && all(lw_fin(lw_s0:lw_kE)) && ~any(lw_fin(1:lw_s0-1)), 'prices " + SENT + ": component rates not one contiguous block (s0 %d kE %d)', lw_s0, lw_kE);\n"
        "lw_kL = find(isfinite(dbase.AU_IB_M.data),1,'last');   % the auspac_baseline launch (register 1.-628)\n"
        "assert(lw_kL >= lw_s0 && lw_kL <= lw_kE, 'prices " + SENT + ": launch %d outside [%d,%d]', lw_kL, lw_s0, lw_kE);\n"
        "lw_X0 = -sum(lw_PJ(lw_s0:lw_kL,:),1)/100;\n"
        "lw_R = nan(numel(Bq),4); lw_R(lw_s0-1,:) = lw_X0 - log(lw_W*exp(lw_X0)');\n"
        "piau = nan(size(Bq));\n"
        "for lw_t = lw_s0:lw_kE\n"
        "    piau(lw_t) = 100*log(lw_W*exp(lw_R(lw_t-1,:) + lw_PJ(lw_t,:)/100)');\n"
        "    lw_R(lw_t,:) = lw_R(lw_t-1,:) + (lw_PJ(lw_t,:) - piau(lw_t))/100;\n"
        "end\n"
    )

    # E5: after the AU_PI_AU dseries write, write the four new AU_LOWE_R_* histories -- placed
    # ABOVE the first estimator call (:2007/:2011, trap 17: a dbase field an estimator later reads
    # must exist on dbase before that call; none of these four is an estimator input for THIS row,
    # but the placement matches E3/E4a's own precedent regardless, and costs nothing).
    E5_OLD = "dbase.AU_PI_AU          = dseries(piau,   dbase.dates(1), 'AU_PI_AU');\n"
    E5_NEW = (
        E5_OLD +
        "lw_nm = {'AU_LOWE_R_FOOD','AU_LOWE_R_EN','AU_LOWE_R_RENT','AU_LOWE_R_CORE'};   % " + SENT + "\n"
        "for lw_jl = 1:4, dbase.(lw_nm{lw_jl}) = dseries(lw_R(:,lw_jl), dbase.dates(1), lw_nm{lw_jl}); end\n"
    )

    # E6: the AG-C3 block (:1794-1798, VERBATIM anchor) -> CONTROL C-E4b (i)-(vii), whole series.
    # `ag3` has no other reader [S], so this is a full replacement, not an append -- restated as a
    # comment (CLAUDE.md: "restates, never deletes") rather than silently dropped.
    E6_OLD = (
        "ag3 = piau - (port_ag.au_cpi_w_food*pifd + port_ag.au_cpi_w_en*pien ...\n"
        "      + port_ag.au_cpi_w_rent*(Bq + dbase.AU_PI_Q_DW.data) + ag_core_w*picore);\n"
        "ag3 = ag3(isfinite(ag3));\n"
        "assert(isempty(ag3) || max(abs(ag3)) < 1e-12, ...\n"
        "    'prices STAGE 3a (AG-C3): AU_PI_AU does not equal its own weighted sum (max %.3e)', max(abs(ag3)));\n"
    )
    E6_NEW = (
        "% [superseded] " + SENT + ": CONTROL AG-C3 (the linear weighted-sum identity) is replaced\n"
        "% by CONTROL C-E4b below, the exact Lowe law's own controls (i)-(vii). F5, DISCLOSED: arm\n"
        "% (iii) recomputes the SAME lw_R history the loop above built (a vectorised re-evaluation of\n"
        "% the identical formula), so it is close to tautological as a check on the CONSTRUCTION --\n"
        "% the independent evaluation is Check H (Python, against the compiled joint), not this arm.\n"
        "lw_rs = lw_s0:lw_kE;\n"
        "% (i) the base is reached at the launch quarter\n"
        "lw_arm_i = max(abs(lw_R(lw_kL,:)));\n"
        "assert(lw_arm_i <= 1e-12, ...\n"
        "    'prices " + SENT + " C-E4b(i): max|lw_R(launch,:)| %.3e exceeds 1e-12', lw_arm_i);\n"
        "% (ii) the identity Sum w*exp(R) == 1 on every finite row (lw_s0-1:lw_kE)\n"
        "lw_rows2 = (lw_s0-1):lw_kE;\n"
        "lw_arm_ii = max(abs(sum(lw_W.*exp(lw_R(lw_rows2,:)), 2) - 1));\n"
        "assert(lw_arm_ii <= 1e-12, ...\n"
        "    'prices " + SENT + " C-E4b(ii): max|Sum w.*exp(R) - 1| %.3e exceeds 1e-12', lw_arm_ii);\n"
        "% (iii) law re-evaluation (F5: near-tautological, disclosed)\n"
        "lw_piau_re = nan(size(piau));\n"
        "for lw_t2 = lw_rs\n"
        "    lw_piau_re(lw_t2) = 100*log(lw_W*exp(lw_R(lw_t2-1,:) + lw_PJ(lw_t2,:)/100)');\n"
        "end\n"
        "lw_arm_iii = max(abs(lw_piau_re(lw_rs) - piau(lw_rs)));\n"
        "assert(lw_arm_iii <= 1e-12, ...\n"
        "    'prices " + SENT + " C-E4b(iii): law re-evaluation max|diff| %.3e exceeds 1e-12', lw_arm_iii);\n"
        "% (iv) K-HOM: c = 0.3 added to all four rates moves piau by exactly c on s0..kE\n"
        "lw_khc = 0.3;\n"
        "[lw_piau_khom, ~] = lw_lowe_recon(lw_PJ + lw_khc, lw_W, lw_s0, lw_kL, lw_kE);\n"
        "lw_arm_iv = max(abs((lw_piau_khom(lw_rs) - piau(lw_rs)) - lw_khc));\n"
        "assert(lw_arm_iv <= 1e-12, ...\n"
        "    'prices " + SENT + " C-E4b(iv) K-HOM: max|Delta piau - c| %.3e exceeds 1e-12', lw_arm_iv);\n"
        "% (v) Jensen: min over s0-1..kE of [log(Sum w*exp(x)) - Sum w*x] >= -1e-15, x = X0 + cumsum(PJ/100)\n"
        "lw_cum = [zeros(1,4); cumsum(lw_PJ(lw_rs,:)/100, 1)];\n"
        "lw_x   = lw_X0 + lw_cum;\n"
        "lw_J   = log(exp(lw_x)*lw_W') - lw_x*lw_W';\n"
        "lw_arm_v = min(lw_J);\n"
        "assert(lw_arm_v >= -1e-15, ...\n"
        "    'prices " + SENT + " C-E4b(v) Jensen: min(J) %.3e below -1e-15', lw_arm_v);\n"
        "% (vi) arm L: max|piau - lw_lin| on s0..kE >= 1.145e-4 %%/q (0 on an unpatched build)\n"
        "lw_armL_bar = 1.145e-4;\n"
        "lw_arm_vi = max(abs(piau(lw_rs) - lw_lin(lw_rs)));\n"
        "assert(lw_arm_vi >= lw_armL_bar, ...\n"
        "    'prices " + SENT + " C-E4b(vi) arm L: max|piau - lw_lin| %.6e below the bar %.6e (history stayed linear)', ...\n"
        "    lw_arm_vi, lw_armL_bar);\n"
        "% (vii) the finite mask is unchanged\n"
        "lw_arm_vii = isequal(isfinite(piau), isfinite(lw_lin));\n"
        "assert(lw_arm_vii, 'prices " + SENT + " C-E4b(vii): finite mask of piau and lw_lin disagree');\n"
    )

    # E7: the AG-C3 PASS report line (:2564) -> the C-E4b report block (all seven arms + kL/s0/kE).
    E7_OLD = "fprintf(fid, '  CONTROL AG-C3 (AU_PI_AU equals its own weighted sum): PASS\\n');\n"
    E7_NEW = (
        "fprintf(fid, '  [superseded] " + SENT + ": CONTROL AG-C3 is replaced by CONTROL C-E4b (the exact Lowe law):\\n');\n"
        "fprintf(fid, '    kL=%s s0=%s kE=%s\\n', char(dbase.dates(lw_kL)), char(dbase.dates(lw_s0)), char(dbase.dates(lw_kE)));\n"
        "fprintf(fid, '    (i)   base reached at launch: max|R(kL,:)| = %.3e (bar 1e-12) : PASS\\n', lw_arm_i);\n"
        "fprintf(fid, '    (ii)  Sum w*exp(R) == 1 on every finite row: max|.-1| = %.3e (bar 1e-12) : PASS\\n', lw_arm_ii);\n"
        "fprintf(fid, '    (iii) law re-evaluation (F5: near-tautological, disclosed): max|diff| = %.3e (bar 1e-12) : PASS\\n', lw_arm_iii);\n"
        "fprintf(fid, '    (iv)  K-HOM (c=0.3 on all four rates): max|Delta piau - c| = %.3e (bar 1e-12) : PASS\\n', lw_arm_iv);\n"
        "fprintf(fid, '    (v)   Jensen: min(J) = %.3e (bar >= -1e-15) : PASS\\n', lw_arm_v);\n"
        "fprintf(fid, '    (vi)  arm L (distance from the retired linear form): max|piau-lin| = %.6e (bar >= %.6e) : PASS\\n', lw_arm_vi, lw_armL_bar);\n"
        "fprintf(fid, '    (vii) finite mask unchanged (piau vs lin) : PASS\\n');\n"
    )

    # E8: cherrypick list (:2867) -- the four new names join it (CONTROL C-E4b covers their
    # history; A-C7 below covers the two-way guard).
    E8_OLD = "     'AU_RER_PQ_GAP'}, false);\n"
    E8_NEW = (
        "     ... % ---- " + SENT + ": the four Lowe-level accumulators join the same list (CONTROL\n"
        "     ... % C-E4b covers their history; A-C7 below covers the two-way guard).\n"
        "     'AU_LOWE_R_FOOD', 'AU_LOWE_R_EN', 'AU_LOWE_R_RENT', 'AU_LOWE_R_CORE', ...\n"
        + E8_OLD
    )

    # E9: the A-C7 two-way guard list (:2892) -- same four names join it.
    E9_OLD = "                'AU_XN_L', 'AU_CN_L', 'AU_IHN_L', 'AU_PI_AU_TRAD', 'AU_PI_AU_NONTRAD'};\n"
    E9_NEW = (
        "                ... % ⭐ " + SENT + "'s four Lowe-level accumulators join the same two-way guard.\n"
        "                'AU_LOWE_R_FOOD', 'AU_LOWE_R_EN', 'AU_LOWE_R_RENT', 'AU_LOWE_R_CORE', ...\n"
        + E9_OLD
    )

    edit(root, 'blocks/prices.m', [
        (E4_OLD, E4_NEW, 1, 'E4: piau -> the lw_ Lowe-law construction'),
        (E5_OLD, E5_NEW, 1, 'E5: write the four AU_LOWE_R_* histories to dbase'),
        (E6_OLD, E6_NEW, 1, 'E6: AG-C3 -> CONTROL C-E4b (i)-(vii)'),
        (E7_OLD, E7_NEW, 1, 'E7: AG-C3 report line -> C-E4b report block'),
        (E8_OLD, E8_NEW, 1, 'E8: cherrypick list +4'),
        (E9_OLD, E9_NEW, 1, 'E9: A-C7 two-way guard list +4'),
    ])

    # --------------------------------------------------------------------------------------------
    # NEW local function, appended at prices.m's OWN end (the apply_NL4E3.py e3c3_recon /
    # "script-function rule" precedent: local functions in ONE block, explicit args, no closures).
    # Used only by C-E4b(iv)'s K-HOM control above; the MAIN law (E4) stays the amendment's literal
    # inline loop, unrefactored, so this function is NOT on the row's own critical path.
    # --------------------------------------------------------------------------------------------
    FUNC_MARK = 'function [piau_o, R_o] = lw_lowe_recon('
    p = root / 'blocks' / 'prices.m'
    t = p.read_text()
    if FUNC_MARK in t:
        sys.exit('apply_NL4E4b: prices.m already carries lw_lowe_recon -- refused')
    FUNC_TEXT = (
        "\n"
        "function [piau_o, R_o] = lw_lowe_recon(PJ, W, s0, kL, kE)\n"
        "% " + SENT + " (C-E4b K-HOM, script-function rule -- explicit args only, no closures): the\n"
        "% SAME Lowe-law construction as the main equation body above, callable on a perturbed PJ.\n"
        "% Returns piau and R over the WHOLE series (NaN outside s0-1:kE).\n"
        "X0 = -sum(PJ(s0:kL,:), 1)/100;\n"
        "R_o = nan(size(PJ,1), size(PJ,2));\n"
        "R_o(s0-1,:) = X0 - log(W*exp(X0)');\n"
        "piau_o = nan(size(PJ,1), 1);\n"
        "for t = s0:kE\n"
        "    piau_o(t) = 100*log(W*exp(R_o(t-1,:) + PJ(t,:)/100)');\n"
        "    R_o(t,:) = R_o(t-1,:) + (PJ(t,:) - piau_o(t))/100;\n"
        "end\n"
        "end\n"
    )
    scan_claims(FUNC_TEXT, 'prices.m (lw_lowe_recon, new local function)')
    p.write_text(t + FUNC_TEXT)
    print("apply_NL4E4b: appended lw_lowe_recon (local function) at prices.m's end")


# ==================================================================================================
# CHECK C-LIVE-SRC (post-edit, MATLAB-free): a static substitute for nl4_e4b_controls.m's C-LIVE
# (which needs the COMPILED joint), reading the just-edited prices.mod SOURCE directly -- the
# apply_NL4E4a.py C-LIVE-SRC precedent, order-independent (Dynare's aggregation can still reorder
# operands by the time this reaches the joint; this is a substitute, not a replacement, disclosed).
# ==================================================================================================
def check_live_src(root):
    text = (root / 'blocks' / 'prices.mod').read_text()
    m = re.search(r"\[name='AU_PI_AU'\](.*?;)", text, re.S)
    if not m:
        sys.exit('apply_NL4E4b: C-LIVE-SRC: AU_PI_AU equation not found in prices.mod')
    eq = m.group(1)
    n_log = eq.count('log(')
    n_exp = eq.count('exp(')
    n_r = {j: len(re.findall(r"AU_LOWE_R_%s\(-1\)" % j, eq)) for j in ('FOOD', 'EN', 'RENT', 'CORE')}
    n_old = eq.count('AU_PI_AU_FOOD*au_cpi_w_food')
    ok = (n_log == 1 and n_exp == 4 and all(v == 1 for v in n_r.values()) and n_old == 0)
    if not ok:
        sys.exit(f"apply_NL4E4b: C-LIVE-SRC FAILED: log( x{n_log} (want 1), exp( x{n_exp} (want 4), "
                 f"AU_LOWE_R_<j>(-1) counts {n_r} (want all 1), retired-form token x{n_old} (want 0)")
    print(f"apply_NL4E4b: C-LIVE-SRC PASSED: log( x{n_log}, exp( x{n_exp}, "
          f"AU_LOWE_R_<j>(-1) {n_r}, retired-form token x{n_old}")


# ==================================================================================================
# Mark SPEC_NL4-E3_E4.md's A2.1 "CARRIED" sentence [superseded NL4-E4b] (F1). This is a
# research/-side file, NOT a Check-T-scanned auspac source, resolved relative to --root's PARENT
# per the amendment's own instruction.
# ==================================================================================================
def mark_spec_superseded(root):
    spec = root.parent / 'research' / 'model_build' / 'programmes' / 'nonlinear_scope_2026-09-26' / 'specs' / 'SPEC_NL4-E3_E4.md'
    if not spec.is_file():
        sys.exit(f'apply_NL4E4b: SPEC_NL4-E3_E4.md not found at {spec}')
    OLD = (
        "res_AU_PQ_C = Δlog CPI − AU_PI_AU/100 moves by −ΔJ(t), and it is CARRIED "
        "(trailing-window mean). Near k, ΔJ → 0 [I]. C-CARRY prints the carried value's move."
    )
    NEW = (
        "res_AU_PQ_C = Δlog CPI − AU_PI_AU/100 moves by −ΔJ(t). "
        "[superseded NL4-E4b] \"it is CARRIED (trailing-window mean)\" is FALSE under the DEFAULT "
        "baseline (F1: auspac_baseline.m:272 defaults res_carry='rebase'; :148 zeroes every res_* on "
        "the projection; the :490 carry block runs only when res_carry is NOT in {none, rebase} -- "
        "so res_AU_PQ_C == 0 exactly on every default-path projection, before and after this row). "
        "Near k, ΔJ → 0 [I]. C-CARRY (nl4_e4b_controls.m) prints the carried value's move; it "
        "is live content only under AUSPAC_RES_CARRY=hosts."
    )
    t = spec.read_text(encoding='utf-8')
    if '[superseded NL4-E4b]' in t:
        sys.exit('apply_NL4E4b: SPEC_NL4-E3_E4.md already carries the [superseded NL4-E4b] mark')
    n = t.count(OLD)
    if n != 1:
        sys.exit(f'apply_NL4E4b: SPEC_NL4-E3_E4.md: A2.1 CARRIED sentence found {n} times, expected 1')
    t = t.replace(OLD, NEW)
    spec.write_text(t, encoding='utf-8')
    print(f'apply_NL4E4b: marked {spec} (A2.1 CARRIED sentence) [superseded NL4-E4b]')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--root', default=None)
    args = ap.parse_args()
    root = pathlib.Path(args.root).resolve() if args.root else (pathlib.Path(__file__).resolve().parents[2] / 'auspac')
    if not root.is_dir():
        sys.exit(f'apply_NL4E4b: --root {root} is not a directory')

    assert_sentinel_absent(root)
    edit_mod(root)
    edit_m(root)
    check_live_src(root)
    mark_spec_superseded(root)

    print('apply_NL4E4b: done')
    print('apply_NL4E4b: NOT BUILT HERE (battery-time hand acts):')
    print('  evidence_E4b/pre/ snapshot (every *.inc, joint, dbase) + NL_TAG=E4bpre nl_baseline_snap;')
    print('  nl4_e4b_controls.m (C-LIVE against the COMPILED joint, C-LAUNCH, C-NS, C-CARRY, C-W3);')
    print('  cpv_e4b.py (C-PV, run post-build against the pre snapshot);')
    print('  the coverage_map_pin.txt pi_au PORT -> PORT-EXACT relabel (D-b4, the principal''s act).')


if __name__ == '__main__':
    main()
