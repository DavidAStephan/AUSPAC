#!/usr/bin/env python3
"""ROW N1.4 — the forward 10-year rate becomes a CONSOL (production / ECB-(RE)BASE form).

Prereg: research/model_build/dd_twin_port/lean/ROW_N1.4.md. Every anchor is asserted EXACTLY ONCE and the script refuses
rather than guessing (build_joint_mce.m's own row-7.6 discipline: assert, never mis-rewrite).

  python3 research/model_build/programmes/dd_form_production_2026-09-16/apply_N1_4.py --root <tree>   [--revert]

⚠ --root is REQUIRED (memory feedback_apply_script_clone_path: a __file__-resolved apply script
run via the real path edited the real tree from a scratch smoke).
"""
import argparse, re, sys, pathlib

FORM_A_BLOCK = """    terms = cell(1, fin.H);
    terms{1} = 'AU_I_GAP';
    for h = 1:fin.H-1, terms{h+1} = sprintf('AU_I_GAP(+%d)', h); end
    tptail = '';
    if has_tp, tptail = '+AU_TP_GAP'; end
    fin.eq = sprintf('\\tAU_I10Y_GAP =  (1/%d)*(%s)%s+res_AU_I10Y;', fin.H, strjoin(terms, '+'), tptail);
    lines{hit} = fin.eq;
    fin.line = hit;
    assert(~contains(fin.eq, 'au_i10y_'), 'build_joint_mce: the perceived EH weights survived the rewrite');
"""

CONSOL_BLOCK = """    % ⭐⭐⭐ ROW N1.4 (2026-09-18): THE FORWARD 10-Y IS A CONSOL, NOT A 40-TERM AVERAGE.
    % Production writes it `pv_i = (1-kappa_10)*(i_au - pv_anchor_i) + kappa_10*pv_i(+1)`
    % (au_pac.mod:2827, kappa_10 = 0.97) and the repo's ECB-(RE)BASE note records that form as
    % WP2965 Eqs 1-2's "console 10y bond" -- so production's pv_i was BUILT to match ECB-(RE)BASE.
    % Form A's own rationale was sound as a TRANSFORMATION (it replaced a PERCEIVED policy law with
    % the model-consistent path, keeping the shape) but the shape it kept was never the ECB-MC shape,
    % and the same build already writes AU_PV_I_UIP as a consol (row 9.2) -- the model disagreed with
    % itself. ⭐ The identity AU_I10Y_GAP = AU_PV_I + AU_TP_GAP + res_AU_I10Y is LEFT ALONE: it is
    % already production's `i_10y_eh = pv_i + tp + cp_gap`, so only the PV underneath it switches,
    % exactly as production's `@#if PVMODE_i` branch does.
    % ⭐ WHY CYCLE-ANCHORED: AU_I_AU = AU_I_GAP + AU_IBAR (consumption_joint.mod:2208). With the gap
    % parked at g and AU_IBAR at b, the anchor -> g and the driver -> (g + b - au_iss_dom) - g, so the
    % consol's fixed point is AU_PV_I = AU_IBAR - au_iss_dom -- EXACTLY the 1.000000000000*(AU_IBAR(-1)
    % - au_iss_dom) term the R0 belief literal carries (:2244). The two regimes keep the same long-run
    % map, which is production's stated reason for the form.
    % UNITS: AU_I_GAP / AU_IBAR / AU_I_AU / AU_PV_I / AU_TP_GAP / AU_I10Y_GAP are ALL percent-per-quarter,
    % so this change carries NO /100 bridge; the x4 to annualised pp stays a REPORTING bridge.
    % COST: Dynare expands leads > 1 into auxiliaries, so Form A's 39 leads were 39 of the model's 66
    % aux variables -- ~17 % of every forward solve's memory and time, stacked cost being quadratic in endo.
    fin.eq = sprintf('\\tAU_PV_I =  (1-%.16g)*((AU_I_AU-au_iss_dom)-AU_PV_ANCHOR_I)+%.16g*AU_PV_I(+1);', kappa_10, kappa_10);
    pvi = find(~cellfun(@isempty, regexp(lines, '^\\s*AU_PV_I\\s*=.*;\\s*$', 'once')));
    assert(numel(pvi) == 1, 'build_joint_mce ROW N1.4: expected exactly one AU_PV_I equation, found %d', numel(pvi));
    lines{pvi} = fin.eq;
    fin.line = pvi;
    assert(~contains(fin.eq, 'AU_BS_'), 'build_joint_mce ROW N1.4: the belief-state literal survived the rewrite');
    % the anchor state joins the FIN-ON newvars beside row 9.2's UIP anchor (appended below).
    fin.pvivars = {'AU_PV_ANCHOR_I'};
    fin.pvieqs  = {sprintf(['\\t[blockname='''',name=''AU_PV_ANCHOR_I'']\\n\\tAU_PV_ANCHOR_I =  %.16g*AU_PV_ANCHOR_I(-1)' ...
                            '+(1-%.16g)*AU_I_GAP;\\n'], rho_pv_anchor, rho_pv_anchor)};
"""

KAPPA_READ_ANCHOR = """rho_pv_anchor = str2double(tkr{1}{1});
"""
KAPPA_READ_NEW = """rho_pv_anchor = str2double(tkr{1}{1});
% ROW N1.4: production's consol decay, READ from its single assignment (never typed), same idiom as rho_pv_anchor above.
tkk = regexp(auptxt, '(?m)^kappa_10\\s*=\\s*([0-9.eE+-]+)\\s*;', 'tokens');
assert(numel(tkk) == 1, 'build_joint_mce ROW N1.4: expected ONE kappa_10 assignment in au_pac.mod, found %d', numel(tkk));
kappa_10 = str2double(tkk{1}{1});
assert(isscalar(kappa_10) && kappa_10 > 0 && kappa_10 < 1, 'build_joint_mce ROW N1.4: kappa_10 not read');
"""

NEWVARS_ANCHOR = """if fin.on && isfield(fin, 'uipvars')
    newvars = [newvars(:); fin.uipvars(:)];
    neweqs  = [neweqs(:);  fin.uipeqs(:)];
    nrw     = numel(newvars);
end
"""
NEWVARS_NEW = """if fin.on && isfield(fin, 'uipvars')
    newvars = [newvars(:); fin.uipvars(:)];
    neweqs  = [neweqs(:);  fin.uipeqs(:)];
    nrw     = numel(newvars);
end
% ROW N1.4: the consol's cycle anchor, on the same footing as row 9.2's UIP anchor.
if fin.on && isfield(fin, 'pvivars')
    newvars = [newvars(:); fin.pvivars(:)];
    neweqs  = [neweqs(:);  fin.pvieqs(:)];
    nrw     = numel(newvars);
end
"""

TAG_ANCHOR = "form_tag = 'fin-OFF'; if fin.on, form_tag = 'Form-A'; end"
TAG_NEW    = "form_tag = 'fin-OFF'; if fin.on, form_tag = 'Form-C'; end   % ROW N1.4: Form-C = the CONSOL 10-y (production / ECB-(RE)BASE); Form-A was the retired 40-quarter average"

MSG_ANCHOR = """    fprintf('build_joint_mce: R-B3(a) ON — AU_I10Y_GAP rewritten to the model-consistent %d-quarter EH average (Form A)\\n', fin.H);"""
MSG_NEW    = """    fprintf('build_joint_mce: R-B3(a) ON — AU_PV_I rewritten to production''s CONSOL, kappa_10 = %.16g (Form C; ROW N1.4 retires the %d-quarter average)\\n', kappa_10, fin.H);"""

TP_ANCHOR = """    has_tp = ~isempty(regexp(lines{hit}, 'AU_TP_GAP', 'once'));
"""
TP_NEW = """    % ROW N1.4: the identity is no longer REWRITTEN, so `has_tp` stops being a switch and becomes the
    % ASSERTION row 7.6 earned. The premium is a SEPARATE additive term in production's own
    % `i_10y_eh = pv_i + tp + cp_gap` and is VAR/exogenous in all three regimes (device C). When an
    % earlier rewrite dropped it, the L50A class table read +0.0000 on EVERY HY eps_tp leg -- a silently
    % disabled arm. Nothing rewrites it away now, and this refuses to build if it ever goes missing.
    has_tp = ~isempty(regexp(lines{hit}, 'AU_TP_GAP', 'once'));
    assert(has_tp, ['build_joint_mce ROW N1.4: the AU_I10Y_GAP identity has lost +AU_TP_GAP -- ' ...
                    'the eps_tp arm would read 0.0000 in every FIN-ON regime (row 7.6, battery L50A)']);
"""

EDITS = [(KAPPA_READ_ANCHOR, KAPPA_READ_NEW), (TP_ANCHOR, TP_NEW), (FORM_A_BLOCK, CONSOL_BLOCK),
         (NEWVARS_ANCHOR, NEWVARS_NEW), (TAG_ANCHOR, TAG_NEW), (MSG_ANCHOR, MSG_NEW)]

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--root', required=True, help='tree to edit (REQUIRED; never defaults to the real tree)')
    ap.add_argument('--revert', action='store_true')
    a = ap.parse_args()
    p = pathlib.Path(a.root) / 'dd_twin' / 'model' / 'build_joint_mce.m'
    if not p.is_file():
        sys.exit(f'apply_N1_4: not found: {p}')
    s = p.read_text()
    pairs = [(b, x) for x, b in EDITS] if a.revert else EDITS
    for i, (old, new) in enumerate(pairs, 1):
        n = s.count(old)
        if n != 1:
            sys.exit(f'apply_N1_4: anchor {i} matched {n} times (expected 1) — REFUSING. The block shape has moved.')
        s = s.replace(old, new)
    p.write_text(s)
    print(f'apply_N1_4: {"REVERTED" if a.revert else "APPLIED"} 6/6 anchors in {p}')

if __name__ == '__main__':
    main()
