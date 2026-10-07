#!/usr/bin/env python3
"""ROW N1.0b (PRINCIPAL RULING R69, register 1.-464) — the typed growth constants au_g_*
follow the SAME derived drift the trend projection uses, instead of production's g_*.

  python3 research/model_build/programmes/dd_form_production_2026-09-16/apply_N1_0b.py --root <tree> [--revert]

--root is REQUIRED (memory feedback_apply_script_clone_path). Anchors asserted exactly once.
"""
import argparse, sys, pathlib

ON_ANCHOR = """    if strcmp(wdrded, 'bgp')
"""
ON_NEW = """    % ⭐⭐⭐ ROW N1.0b (PRINCIPAL RULING R69, register §1.-464): THE TYPED GROWTH CONSTANTS FOLLOW
    % THE SAME DERIVED DRIFT THIS PROJECTION USES. Before this row au_g_c/g/ib/ih/m/x/y were
    % set_param_value'd from PRODUCTION's g_* in four block builders (business_inv, exports, fiscal,
    % supply) and SEAM-ASSERTED equal to them -- and that assert is why the inconsistency survived,
    % because it locked the constants to production's BGP while this projection ran on the auspac's own
    % rate: AU_EFF_L IMPOSED at the RBA's 0.175 %/q (G_PROD_RBA above) plus the derived AU_LSUP_L drift.
    % ⭐ WHY IT MATTERED: AU_K_DW_G's fixed point is growth(AU_IH) - au_g_ih/100, so a 0.19 %/q
    % disagreement parked it at -0.0019114 (measured AU_K_DW_USE -0.001869) and that CONSTANT was then
    % added to the ACCUMULATING AU_Q_NM_DEM_L every quarter -- a linear drift by construction, which is
    % ROW N1.6's baseline non-closure (attribution 94 %; AU_U_GAP +0.425 @Q800 and heading to +0.58).
    % ⚠ DERIVED, NEVER TYPED (R69): the rate is gder's own sum -- the SAME one AU_G_WORLD takes a few
    % lines below -- so the constant and the projection cannot diverge at the next window or eff_regime
    % revision. Typing a number here would re-create the defect one revision later.
    if g_align
        g_bgp = 100 * (gder.AU_EFF_L + gder.AU_LSUP_L);
        assert(isfinite(g_bgp) && g_bgp > 0, 'auspac_baseline ROW N1.0b: derived BGP rate is not positive');
        for kg = 1:numel(GNAMES_N10B)
            ixg = find(strcmp(M_.param_names, GNAMES_N10B{kg}), 1);
            assert(~isempty(ixg), 'auspac_baseline ROW N1.0b: %s is not a compiled parameter', GNAMES_N10B{kg});
            M_.params(ixg) = g_bgp;
        end
        % asserted, not assumed (the C2 idiom used for AU_G_WORLD below)
        for kg = 1:numel(GNAMES_N10B)
            assert(abs(M_.params(strcmp(M_.param_names, GNAMES_N10B{kg})) - g_bgp) < 1e-15, ...
                   'auspac_baseline ROW N1.0b: %s did not land the derived BGP rate', GNAMES_N10B{kg});
        end
    end
    if strcmp(wdrded, 'bgp')
"""

OFF_ANCHOR = """    for rn = {'AU_G_QNM', 'AU_G_WORLD', 'AU_G_IAD'}
        j = find(strcmp(exon, rn{1}), 1);
        assert(~isempty(j), 'auspac_baseline ROW N1.0: %s is not an exogenous of the joint model', rn{1});
        X0(:, j) = 0;
    end
"""
OFF_NEW = OFF_ANCHOR + """    % ROW N1.0b (R69): the TYPED constants get N1.0's treatment for the same reason. Under trend-OFF
    % every driver is held at its terminal value, so the rate each de-drift subtracts must be ZERO --
    % and au_g_* de-drift exactly as AU_G_QNM does (AU_K_DW_G reads dln(AU_IH) - au_g_ih/100).
    if g_align
        for kg = 1:numel(GNAMES_N10B)
            ixg = find(strcmp(M_.param_names, GNAMES_N10B{kg}), 1);
            assert(~isempty(ixg), 'auspac_baseline ROW N1.0b: %s is not a compiled parameter', GNAMES_N10B{kg});
            M_.params(ixg) = 0;
        end
    end
"""

OPT_ANCHOR = """res_decay = 1.0;
"""
OPT_NEW = """% ROW N1.0b (R69, §1.-464): au_g_* follow the derived drift. DEFAULT TRUE -- it is a principal
% ruling, not an option -- and opts.g_align = false exists only so the A/B can be measured.
g_align = true;
if isfield(opts, 'g_align'), g_align = logical(opts.g_align); end
if strcmp(getenv('AUSPAC_G_ALIGN'), '0'), g_align = false; end
GNAMES_N10B = {'au_g_c','au_g_g','au_g_ib','au_g_ih','au_g_m','au_g_x','au_g_y'};
res_decay = 1.0;
"""

DESC_ANCHOR = """desc = struct('res_carry', res_carry, 'res_window', res_window, 'res_decay', res_decay, ..."""
DESC_NEW = """desc = struct('g_align', g_align, 'res_carry', res_carry, 'res_window', res_window, 'res_decay', res_decay, ..."""

EDITS = [(OPT_ANCHOR, OPT_NEW), (ON_ANCHOR, ON_NEW), (OFF_ANCHOR, OFF_NEW), (DESC_ANCHOR, DESC_NEW)]

def main():
    ap = argparse.ArgumentParser(); ap.add_argument('--root', required=True); ap.add_argument('--revert', action='store_true')
    a = ap.parse_args()
    p = pathlib.Path(a.root) / 'auspac' / 'parity' / 'auspac_baseline.m'
    if not p.is_file(): sys.exit(f'apply_N1_0b: not found: {p}')
    s = p.read_text()
    pairs = [(b, x) for x, b in EDITS] if a.revert else EDITS
    for i, (old, new) in enumerate(pairs, 1):
        n = s.count(old)
        if n != 1: sys.exit(f'apply_N1_0b: anchor {i} matched {n} times (expected 1) — REFUSING.')
        s = s.replace(old, new)
    p.write_text(s)
    print(f'apply_N1_0b: {"REVERTED" if a.revert else "APPLIED"} {len(EDITS)}/{len(EDITS)} anchors in {p}')

if __name__ == '__main__': main()
