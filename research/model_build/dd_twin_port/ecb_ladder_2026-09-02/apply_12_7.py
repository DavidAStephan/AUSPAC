#!/usr/bin/env python3
"""⚠ SUPERSEDED IN PART BY THE L97A FIX -- read this first.
This script applied row 12.7's FIRST landed form, with the joint-model rewrite written INLINE in
build_joint.m. Battery L97A then died at `pf_phase0_probe: endogenous sets differ`, because
build_joint_pf.m calls aggregate() INDEPENDENTLY and so never saw that rewrite. The rewrite now lives
in auspac/model/apply_live_n_target.m and BOTH build_joint.m and build_joint_pf.m call it. The edits
below to blocks/employment.mod and model/build_joint_mce.m still stand exactly as written; the
build_joint.m edit was replaced by a one-line call. See research/model_build/dd_twin_port/lean/ROW_12.7.md.

apply_12_7.py -- ROW 12.7 (register §1.-448's worklist): production's LIVE EMPLOYMENT TARGET moves
from the MCE-only generator into the JOINT model, so R0 and HY read it too.

THE OBJECT. Production's employment target (au_pac.mod:2199) is
    n_hat = rho_n_aux*n_hat(-1) + (yhat_nm_dem/w_qn_nm)*a_n_y + (ln_rw_level/100)*a_n_rw + a_n_pop*dln_pop_bar(-1)
The auspac carried only a damped proxy of the second term -- `au_n_hat_y*AU_YHAT_NM(-1)`, the raw
non-mining gap rather than production's demand-determined one over the market share -- and NO real-wage
leg at all. Row 10.2m put production's form into build_joint_mce.m, the MCE-ONLY generator, so as of
L96B the MCE column reads the live target and R0 and HY read the proxy.

WHY THAT ASYMMETRY IS THE DEFECT, MEASURED (L96B class table, register §1.-448):
    eps_g / unemployment_gap_pp   band -0.44..-0.19   MCE -0.1123 (RIGHT sign)   R0 +0.1584  HY +0.1570 (WRONG)
    eps_g / policy_rate_ann_pp    band +0.22..+0.28   MCE +0.0733 (RIGHT sign)   R0 -0.0651  HY -0.0632 (WRONG)
A government spending increase RAISES unemployment and CUTS the policy rate in two of three regimes.
The only structural difference between the columns is this equation. It is also the object row 3.6's
2026-09-08 blocker named ("the Okun/participation object") among four UNTESTED suspects, so this row
re-opens 3.6 by measurement rather than by argument.

⛔⭐⭐⭐ WHERE THE EDIT GOES, AND WHY NOT THE OBVIOUS PLACE -- MEASURED ON A SCRATCH SMOKE, NOT GUESSED.
The first build of this row put the live target in `blocks/employment.mod`, which is where the equation
is written. run_pilot REFUSED it:
    ERROR: in Equation AU_N_HAT. A VAR model may not have lagged or leaded exogenous variables on the RHS.
AU_N_HAT is a member of the BELIEF VAR `esat_n` (employment.mod:179). A VAR equation's RHS may read only
that VAR's own members; AU_YHAT_NM_DEM and AU_RW_L are not members, so Dynare classes them exogenous and
refuses the block.
⭐ THAT IS A FINDING, NOT AN OBSTACLE, and it is why row 10.2m worked at the joint level:
  - the belief VAR is the EXPECTATION COMPANION -- minted, frozen (h_pac_* literals, Check F, Tier-3
    Leg A), deliberately simplified. Its job is to FORECAST this target, not to be it. Changing its
    variable set would change what the auspac's expectations ARE, which this row does not propose.
  - aggregate() STRIPS every var_model when it builds consumption_joint.mod. Verified: zero var_model
    lines there, and AU_RW_L is a proper endogenous with its own equation at :2500.
  => So the live target goes in build_joint.m, right after aggregate(). R0 compiles that file directly;
  build_joint_mce.m generates BOTH the hybrid and the mce models from it. One edit, three regimes, and
  nothing frozen moves.

⭐⭐ THE DESIGN CONSTRAINT THAT SHAPES THE REST: **THE MCE MODEL MUST NOT MOVE.**
L96B's attribution rests on a class-table diff of R0 changed 0 / HY changed 0 / MCE changed 40. If this
row perturbs the MCE column that attribution is gone and BOTH rows become unadjudicable. So the joint
model takes production's form WITHOUT the reference subtraction, and build_joint_mce.m's rewrite is
NARROWED from "substitute the whole term" to "subtract the two reference paths from the terms already
there" -- the same ALGEBRA, reached by a different route.
  ⛔⭐ THE ACCEPTANCE TEST IS NOT BYTE-IDENTITY -- I checked before promising it. aggregate() RE-PRINTS
  every expression (`au_n_hat_y*AU_YHAT_NM(-1)` in the block becomes `AU_YHAT_NM(-1)*au_n_hat_y` in the
  joint model), so the same algebra reached by a different route can differ in CHARACTERS for reasons
  that have nothing to do with economics. The test is therefore:
     (i)  the MCE CLASS-TABLE COLUMN MOVES ZERO CELLS  <- the economically meaningful statement, and
          the one L96B's attribution actually rests on;
     (ii) the compiled MCE model carries the SAME endo / exo / param counts; and
     (iii) the AU_N_HAT line of consumption_joint_mce.mod is ALGEBRAICALLY the same -- recorded in full
          before and after in the row record, so the comparison is a reader's and not mine.
  ⛔ If (i) fails, the row STOPS.

WHY THE JOINT FORM CARRIES NO REFERENCE. X_AU_DEMREF / X_AU_RWREF are drive-OFF no-shock paths from
pf_uref_auspac.m, which exist to stop a FORWARD present value pricing a parked baseline into levels
forever (R62). The employment target is a BACKWARD AR recursion and has no such sum. R0 solves as
deviations from baseline, where a constant exogenous cancels identically. ⚠ HY is PF-solved and its
level baseline DOES matter, so whether HY needs the reference is an OPEN QUESTION this row MEASURES
rather than assumes. PRE-REGISTERED: if HY's walls fail or its class column moves implausibly, the
finding is "the PF regimes need the reference and the backward one does not", and the fix is to extend
the narrowed rewrite to hybrid mode -- NOT to revert the port.

PRE-REGISTERED EXPECTED PAYMENT (written before the build, so the row is adjudicated against its own
promise rather than against whatever it happens to produce):
  EXPECT  a D3 SIGN regain in R0 and HY on eps_g -- unemployment_rate_pp, unemployment_gap_pp,
          policy_rate_ann_pp -- the three cells MCE already regained at L96B.
  EXPECT  MCE unchanged: R0/HY class cells move, MCE moves ZERO cells.
  ⛔ DO NOT EXPECT a D2c cell gain. MCE's own magnitude on the u-gap cell is 0.1123 against a nearer
     band edge of 0.19 -- 59 % of it, still OUTSIDE. A row that regains the SIGN and stays outside the
     BAND has met this promise. Claiming a band gain afterwards would be post-hoc.
  KILL    any NEW wrong-signed cell in R0/HY, any MCE movement, or a W1/W2/W3e wall failure.

Usage: python3 apply_12_7.py --root <repo-root> [--apply]
⚠ --root is REQUIRED and every path is built from it: running this file from the REAL tree while
smoke-testing a CLONE is how row 10.2's block reached the real build_joint_mce.m (memory:
feedback_apply_script_clone_path). Pass the clone's root, or run the clone's own copy.
"""
import argparse
import os
import sys

ap = argparse.ArgumentParser()
ap.add_argument('--root', required=True)
ap.add_argument('--apply', action='store_true')
A = ap.parse_args()
R = os.path.abspath(A.root)
J = lambda *p: os.path.join(R, 'auspac', *p)

# The live target, written once here so the joint-model edit and the generator's asserts agree.
LIVE = ("au_nlive*au_n_mkt_w*(AU_YHAT_NM_DEM(-1)/au_w_qn_nm*au_n_hat_y"
        "+au_n_rw*AU_RW_L(-1))")

# ---- what goes into build_joint.m, as lines (no nested MATLAB continuations) ----
BJ = [
    "% ---- ROW 12.7 (2026-09-16, register §1.-448): production's LIVE EMPLOYMENT TARGET, applied ONCE",
    "% HERE so all three expectation regimes carry it -- R0 compiles this file directly, and",
    "% build_joint_mce.m generates BOTH the hybrid and the mce models from it.",
    "%   production   n_hat = rho*n_hat(-1) + (yhat_nm_dem/w_qn_nm)*a_n_y + (ln_rw_level/100)*a_n_rw + ...",
    "%   auspac before  au_n_hat_y*AU_YHAT_NM(-1)        <- the RAW gap, and NO real-wage leg at all",
    "% MEASURED need (§1.-448): under the proxy a government spending increase RAISES unemployment",
    "% (+0.158 against a class band of -0.44..-0.19) and CUTS the policy rate, in R0 and HY. MCE already",
    "% reads the live form (row 10.2m) and is right-signed on both.",
    "% ⛔ IT CANNOT GO IN blocks/employment.mod: AU_N_HAT is a belief-VAR member there, and a VAR",
    "% equation may not read non-member variables -- the preprocessor refuses the block. aggregate()",
    "% strips the var_model, so the joint model is the first place the live form is legal.",
    "% ⚠ UNITS: AU_YHAT_NM_DEM and AU_RW_L are both LOG levels (fraction class), as is the target.",
    "% production's /100 bridges its PERCENT ln_rw_level, which the auspac does not carry -- so NO bridge",
    "% belongs here, and adding one would be a 100x error (CLAUDE.md's two unit classes).",
    "jp  = fullfile(root, 'model', 'consumption_joint.mod');",
    "txt = fileread(jp);",
    "PJ  = jsondecode(fileread(fullfile(root, '..', 'dynare', 'aux', 'model_object.json')));",
    "pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;",
    "a_n_rw  = pprod('a_n_rw');",
    "n_mkt_w = pprod('share_n_nm') - pprod('share_n_nmk') - pprod('share_n_ag');",
    "% READ, never typed -- and range-asserted, because a sign flip in a_n_rw would silently turn a real",
    "% wage RISE into an employment RISE and every wall would still pass.",
    "assert(a_n_rw < 0, 'ROW 12.7: production a_n_rw is no longer negative -- re-derive before porting');",
    "assert(n_mkt_w > 0 && n_mkt_w < 1, 'ROW 12.7: the market employment share is not a share (%g)', n_mkt_w);",
    "anc127 = 'AU_YHAT_NM(-1)*au_n_hat_y';",
    "assert(numel(strfind(txt, anc127)) == 1, 'ROW 12.7: expected exactly ONE proxy term in the joint model, found %d', numel(strfind(txt, anc127)));",
    "txt = strrep(txt, anc127, '" + LIVE + "');",
    "n127 = numel(txt);",
    "txt = regexprep(txt, '^parameters\\n', ['parameters' newline sprintf('\\tau_nlive\\n\\tau_n_mkt_w\\n\\tau_n_rw\\n')], 'once', 'lineanchors');",
    "assert(numel(txt) > n127, 'ROW 12.7: the three parameters were not declared');",
    "asg127 = sprintf('au_nlive = 1;\\nau_n_mkt_w = %.16g;\\nau_n_rw = %.16g;\\n', n_mkt_w, a_n_rw);",
    "n127 = numel(txt);",
    "txt = regexprep(txt, '^model;', [asg127 'model;'], 'once', 'lineanchors');",
    "assert(numel(txt) > n127, 'ROW 12.7: the three parameters were not assigned');",
    "fid127 = fopen(jp, 'w');  fwrite(fid127, txt);  fclose(fid127);",
    "fprintf('build_joint ROW 12.7: live employment target applied (au_n_mkt_w %.6g, au_n_rw %.6g)\\n', n_mkt_w, a_n_rw);",
    "",
    "dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime')",
]

MCE = [
    "    % ⭐⭐ ROW 12.7 (2026-09-16, §1.-448): THE TARGET ITSELF IS NOW APPLIED IN build_joint.m, so every",
    "    % regime reads it. What is MCE-specific is ONLY the drive-OFF REFERENCE subtraction (R62): a",
    "    % forward-solved LEVEL path must not price the auspac's parked baseline into the target forever.",
    "    % So this rewrite narrows to 'subtract the reference paths from the terms already there'. The",
    "    % ALGEBRA this file emits is unchanged by row 12.7 -- that is the row's acceptance test.",
    "    % ⚠ ORDER-AGNOSTIC BY CONSTRUCTION: aggregate() re-prints expressions (the block's",
    "    % `au_n_hat_y*AU_YHAT_NM(-1)` arrives as `AU_YHAT_NM(-1)*au_n_hat_y`), so any anchor assuming",
    "    % operand order is a latent build failure. These substitute on the VARIABLE READS alone.",
    "    assert(contains(lines{hnh}, 'AU_YHAT_NM_DEM(-1)') && contains(lines{hnh}, 'AU_RW_L(-1)'), '11.1m/12.7: AU_N_HAT does not carry the live employment target. build_joint.m applies it after aggregate(); if that has been reverted, this generator must go back to substituting the whole term -- it must NOT silently emit the damped proxy under MCE.');",
    "    assert(numel(strfind(lines{hnh}, 'AU_YHAT_NM_DEM(-1)')) == 1 && numel(strfind(lines{hnh}, 'AU_RW_L(-1)')) == 1, '11.1m/12.7: AU_N_HAT reads a referenced variable more than once -- the rewrite would double-subtract');",
    "    lines{hnh} = strrep(lines{hnh}, 'AU_YHAT_NM_DEM(-1)', '(AU_YHAT_NM_DEM(-1)-X_AU_DEMREF)');",
    "    lines{hnh} = strrep(lines{hnh}, 'AU_RW_L(-1)', '(AU_RW_L(-1)-X_AU_RWREF)');",
    "    assert(contains(lines{hnh}, 'X_AU_DEMREF') && contains(lines{hnh}, 'X_AU_RWREF'), '11.1m/12.7: the MCE reference subtraction did not reach AU_N_HAT');",
]

MCE_PARAMS = [
    "        % ⭐ ROW 12.7: au_nlive / au_n_mkt_w / au_n_rw are DECLARED AND ASSIGNED BY build_joint.m now",
    "        % (READ from model_object.json there). Re-declaring them here would shadow the joint values",
    "        % (Check D). Asserted present instead, so a revert upstream is a STOP rather than a silent",
    "        % zero -- au_nlive = 0 would multiply the whole target away with every wall still passing,",
    "        % which is exactly Check J's failure mode.",
    "        for pn = {'au_nlive', 'au_n_mkt_w', 'au_n_rw', 'au_w_qn_nm'}",
    "            assert(~isempty(regexp(txt2, ['(?<![A-Za-z0-9_])' pn{1} '\\s*='], 'once')), 'build_joint_mce ROW 12.7: %s is not assigned by the joint model', pn{1});",
    "        end",
]

BLOCK_NOTE = [
    "  // ⭐⭐ ROW 12.7 (2026-09-16, §1.-448) -- READ THIS BEFORE 'FIXING' THE PROXY BELOW.",
    "  // production's n_hat (au_pac.mod:2199) reads (yhat_nm_dem/w_qn_nm)*a_n_y PLUS a real-wage leg",
    "  // (ln_rw_level/100)*a_n_rw. The auspac's LIVE model now carries exactly that -- but it is applied",
    "  // in build_joint.m, AFTER aggregate(), and deliberately NOT here.",
    "  // ⛔ WHY NOT HERE, MEASURED (run_pilot on a scratch clone, 2026-09-16): this equation is a member",
    "  // of the belief VAR esat_n (the var_model above). A VAR equation's RHS may read only that VAR's",
    "  // own members, and AU_YHAT_NM_DEM / AU_RW_L are not members, so the preprocessor REFUSES it:",
    "  //   'in Equation AU_N_HAT. A VAR model may not have lagged or leaded exogenous variables'",
    "  // That is correct behaviour, not an obstacle. The belief VAR is the EXPECTATION COMPANION --",
    "  // minted, frozen (h_pac_* literals, Check F, Tier-3 Leg A), deliberately simplified. Its job is",
    "  // to FORECAST this target, not to be it; changing its variable set would change what the auspac's",
    "  // expectations ARE. aggregate() strips every var_model, which is why the live form is legal in",
    "  // the joint model and not here.",
]

PROXY = ("  AU_N_HAT = au_n_hat_rho*AU_N_HAT(-1) + au_n_hat_y*AU_YHAT_NM(-1)\n"
         "           + au_n_hat_pop*AU_DPOP_BAR(-1) + res_b_nhat;")

OLD_MCE = ("    assert(contains(lines{hnh}, 'AU_YHAT_NM(-1)*au_n_hat_y'), '11.1m: anchor');\n"
           "    lines{hnh} = strrep(lines{hnh}, 'AU_YHAT_NM(-1)*au_n_hat_y', "
           "'au_nlive*au_n_mkt_w*((AU_YHAT_NM_DEM(-1)-X_AU_DEMREF)/au_w_qn_nm*au_n_hat_y"
           "+au_n_rw*(AU_RW_L(-1)-X_AU_RWREF))');")

OLD_MCE_PARAMS = (
    "        a_n_rw = PJ.param(find(strcmp({PJ.param.name}, 'a_n_rw'), 1)).value;\n"
    "        txt2 = regexprep(txt2, '^parameters\\n', ['parameters' newline sprintf('\\tau_n_rw\\n')], 'once', 'lineanchors');\n"
    "        txt2 = regexprep(txt2, '^parameters\\n', ['parameters' newline sprintf('\\tau_nlive\\n')], 'once', 'lineanchors');\n"
    "        n_mkt_w = PJ.param(find(strcmp({PJ.param.name}, 'share_n_nm'), 1)).value - "
    "PJ.param(find(strcmp({PJ.param.name}, 'share_n_nmk'), 1)).value - "
    "PJ.param(find(strcmp({PJ.param.name}, 'share_n_ag'), 1)).value;\n"
    "        txt2 = regexprep(txt2, '^parameters\\n', ['parameters' newline sprintf('\\tau_n_mkt_w\\n')], 'once', 'lineanchors');\n"
    "        txt2 = regexprep(txt2, '^model;', [sprintf('au_nlive = 1;\\nau_n_mkt_w = %.16g;   "
    "// share_n_nm - share_n_nmk - share_n_ag, READ\\nau_n_rw = %.16g;   // production a_n_rw, READ', "
    "n_mkt_w, a_n_rw) newline 'model;'], 'once', 'lineanchors');")

EDITS = {
    # 1. the base block keeps the proxy and gains the REASON, at the site.
    J('blocks', 'employment.mod'): [(PROXY, "\n".join(BLOCK_NOTE) + "\n" + PROXY)],
    # 2. the joint model gets the live target, once, for every regime.
    J('model', 'build_joint.m'): [
        ("dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime')",
         "\n".join(BJ))],
    # 3. the MCE generator narrows to the reference subtraction.
    J('model', 'build_joint_mce.m'): [
        (OLD_MCE, "\n".join(MCE)),
        (OLD_MCE_PARAMS, "\n".join(MCE_PARAMS)),
    ],
}


def main():
    n_files = n_edits = 0
    for path, subs in EDITS.items():
        if not os.path.isfile(path):
            print('MISSING %s' % path)
            return 2
        with open(path, encoding='utf-8') as fh:
            txt = fh.read()
        orig = txt
        for old, new in subs:
            c = txt.count(old)
            if c != 1:
                print('ANCHOR %d (need 1) in %s:\n  %r' % (c, os.path.relpath(path, R), old[:120]))
                return 2
            txt = txt.replace(old, new)
            n_edits += 1
        if txt != orig:
            n_files += 1
            if A.apply:
                with open(path, 'w', encoding='utf-8') as fh:
                    fh.write(txt)
    print('%s: %d edit(s) across %d file(s) under %s'
          % ('APPLIED' if A.apply else 'DRY-RUN OK', n_edits, n_files, R))
    return 0


if __name__ == '__main__':
    sys.exit(main())
