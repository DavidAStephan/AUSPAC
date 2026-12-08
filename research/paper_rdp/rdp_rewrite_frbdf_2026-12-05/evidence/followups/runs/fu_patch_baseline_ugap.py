#!/usr/bin/env python3
"""fu_patch_baseline_ugap.py -- CANDIDATE (B), follow-ups 2026-12-08, NOT LANDED. Adds to auspac_baseline.m's 'rebase' block a launch add-factor on
the unemployment-identity residual res_AU_U_GAP that decays at the residual's own AR(1), estimated inside the function on the inverted history up
to the launch (derived, never typed). AUSPAC_REBASE_UGAP=0 disables it; AUSPAC_REBASE_UGAP_RHO=<r> overrides the decay (sensitivity only).

Usage (the Tier D DEV_PATCH convention): python3 fu_patch_baseline_ugap.py <tree>/auspac/model/consumption_joint.mod
  -> edits <tree>/auspac/parity/auspac_baseline.m (the joint itself is NOT touched). The anchor is asserted exactly once.
  Or: python3 fu_patch_baseline_ugap.py --file <path to an auspac_baseline.m copy>
"""
import os, sys

ANCHOR = """        fprintf('  %-14s D_n = %+8.4f  employment-target launch add-factor %+.6f decaying at %.3f/q on res_AU_L_O (R184; =0 disables)\\n', 'AU_L_MKT', Dn, ntshift, nrho);
    end
"""
BLOCK = """    % CANDIDATE (B) (follow-ups 2026-12-08, register 1.-1244; NOT LANDED): THE UNEMPLOYMENT-IDENTITY RESIDUAL HELD AT ITS LAUNCH VALUE, DECAYING AT
    % ITS OWN MEASURED PERSISTENCE. R308 put the ABS rate on history and the identity's difference in res_AU_U_GAP (supply.m:280), zero in simulation.
    % That residual is 100(N/LF)[exp((1-au_phi_lfp)*AU_LFP_GAP) - 1] plus a ~0.01 pp employment-source term: the identity (consumption_joint.mod:3491)
    % counts half the participation gap, the data's labour force (build_dbase.m:526/:871, NSUP_L + LFP_GAP = log LF) all of it. Zeroed at Q1 it moved
    % the unemployment rate by minus its launch value in one quarter (-0.23 pp at the 2026Q2 launch; positive at every launch tested). Carried as
    % G*rho^h, h = 1..T (Q1 = the AR(1) one-step forecast), rho the OLS AR(1) without a constant of the inverted residual up to the launch.
    % AUSPAC_REBASE_UGAP=0 disables it (the pre-candidate baseline); AUSPAC_REBASE_UGAP_RHO=<r> overrides the decay (sensitivity only).
    if ~strcmp(getenv('AUSPAC_REBASE_UGAP'), '0')
        jug = find(strcmp(exon, 'res_AU_U_GAP'), 1); assert(~isempty(jug), 'auspac_baseline UGAP: res_AU_U_GAP is not an exogenous of the compiled model');
        Gug = dbase_full{'res_AU_U_GAP'}(last).data; assert(isfinite(Gug), 'auspac_baseline UGAP: no finite launch-quarter u-gap identity residual');
        rhu = dbase_full{'res_AU_U_GAP'}(firstinv+2:last).data; rhu = rhu(isfinite(rhu));
        assert(numel(rhu) >= 40, 'auspac_baseline UGAP: only %d finite quarters of the inverted u-gap residual', numel(rhu));
        rug = (rhu(1:end-1)'*rhu(2:end)) / (rhu(1:end-1)'*rhu(1:end-1));
        if ~isempty(getenv('AUSPAC_REBASE_UGAP_RHO')), rug = str2double(getenv('AUSPAC_REBASE_UGAP_RHO')); end
        assert(isfinite(rug) && rug >= 0 && rug < 1, 'auspac_baseline UGAP: the residual''s AR(1) %g is not in [0, 1)', rug);
        X0(:, jug) = X0(:, jug) + Gug * (rug .^ (1:T)');
        fprintf('  %-14s G = %+8.4f  the u-gap identity residual held, decaying at its own AR(1) %.4f (%d q): add-factor at Q1 %+.6f on res_AU_U_GAP\\n', 'AU_U_GAP', Gug, rug, numel(rhu), Gug*rug);
    end
"""

def main():
    if len(sys.argv) == 3 and sys.argv[1] == '--file':
        p = sys.argv[2]
    else:
        j = sys.argv[1]
        p = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(j))), 'parity', 'auspac_baseline.m')
    t = open(p).read()
    assert t.count(ANCHOR) == 1, f'fu_patch_baseline_ugap: the anchor occurs {t.count(ANCHOR)} times in {p} (expected 1)'
    assert 'AUSPAC_REBASE_UGAP' not in t, f'fu_patch_baseline_ugap: {p} is already patched'
    t = t.replace(ANCHOR, ANCHOR + BLOCK)
    open(p, 'w').write(t)
    print(f'fu_patch_baseline_ugap: patched {p} (+{BLOCK.count(chr(10))} lines after the R184 block)')

if __name__ == '__main__':
    main()
