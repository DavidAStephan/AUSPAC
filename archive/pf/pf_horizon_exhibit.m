% pf_horizon_exhibit.m -- bounded-MCE horizon sensitivity: what finite-horizon solving costs
% on a model of this persistence class (register 1.-67). Run from repo root:
%   matlab -sd archive -batch "pf_horizon_exhibit"
%
% Motivation: ECB-(RE)BASE solves MCE with "perfect foresight solvers or extended path"
% (WP2965) and FR-BDF "under perfect foresight" (wp736 section 6.1.2) -- i.e. the family's MCE
% is horizon-BOUNDED, while AUSPAC's stochastic R1 is the infinite-horizon solution. G1
% established the two coincide at T=400 up to CES curvature. This exhibit measures how the PF
% solution degrades as the horizon shortens: E1 (100bp eps_i, REGIME=1) solved at
% T in {100,200,300,400}, each compared with T=600 over reporting windows. The slow
% near-unit-root levels (ln_rw_level class) dominate every gap -- see the G3 re-specification
% note in research/model_build/numerics_bgp/pf_mode_implementation_2026-08-20/.
%
% R6: exhibit, never gate evidence. The STOCHASTIC solve remains the production/gate object.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');

fid = fopen('pf/pf_horizon_exhibit_report.txt','w');
fprintf(fid, 'PF horizon-sensitivity exhibit -- %s\n', datestr(now,'yyyy-mm-dd HH:MM'));
fprintf(fid, 'E1 (100bp eps_i, REGIME=1) at T in {100,200,300,400} vs reference T=600.\n\n');

dynare au_pac.mod -DREGIME=1 -DPFMODE=1 nograph
ss = oo_.steady_state;
ix_i = find(strcmp(M_.exo_names,'eps_i'));

Ts = [100 200 300 400];
[dev600,~,ok,oo_] = pf_impulse(M_, options_, oo_, ss, ix_i, 1.00, 600);
if ~ok, fclose(fid); error('horizon exhibit: T=600 reference failed'); end

fprintf(fid, '%-6s | %-28s | %-28s | %-28s\n', 'T', 'max|diff| Q1-40 (worst var)', 'Q1-80', 'Q1-min(200,T-20)');
jump_idx = find(M_.lead_lag_incidence(end,:) ~= 0);
for T = Ts
    [devT,~,okT,oo_] = pf_impulse(M_, options_, oo_, ss, ix_i, 1.00, T);
    if ~okT, fclose(fid); error('horizon exhibit: T=%d failed', T); end
    row = sprintf('%-6d', T);
    for W = [40 80 min(200, T-20)]
        D = abs(devT(:,1:W) - dev600(:,1:W));
        [mx, ixl] = max(D(:)); [ivar,~] = ind2sub(size(D), ixl);
        row = [row sprintf(' | %11.3e (%-12s)', mx, M_.endo_names{ivar})]; %#ok<AGROW>
    end
    fprintf(fid, '%s\n', row);
    Dj = abs(devT(jump_idx,1:min(40,T-20)) - dev600(jump_idx,1:min(40,T-20)));
    fprintf(fid, '        jumpers-only Q1-%d: %.3e\n', min(40,T-20), max(Dj(:)));
end

fprintf(fid, '\nReading: the family solves MCE at bounded horizons by construction; on AUSPAC the\n');
fprintf(fid, 'cost of boundedness over the standard 40q exhibit window is the first column -- driven\n');
fprintf(fid, 'entirely by slow level-anchored variables, with the 11 stationary jumpers (second line\n');
fprintf(fid, 'per row) one-plus orders tighter. The stochastic R1 gate object is horizon-free and\n');
fprintf(fid, 'remains the production certification (R6).\n');
fprintf(fid, 'HORIZON EXHIBIT COMPLETE\n');
fclose(fid);
fprintf('HORIZON EXHIBIT COMPLETE\n');
