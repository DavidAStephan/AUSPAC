% pf_e3_forward_guidance_run.m -- E3, forward guidance k-sweep: the no-puzzle measurement
% (register 1.-67; Phase 2 of the 1.-65 scope). Run from repo root:
%   matlab -sd archive -batch "pf_e3_forward_guidance_run"
%
% Exercise (wp736 section 6.3 auspac): a +100bp policy shock ANNOUNCED at t=1 but dated
% quarter k, for k in {1,4,8,12,16}, REGIME=1 (the family-MCE analogue). PF semantics make
% the announcement structure exact: the whole path is revealed at simulation start.
%
% THE FORWARD-GUIDANCE PUZZLE would be: responses GROWING with announcement horizon k
% (standard NK models: unboundedly). The family claims no puzzle; AUSPAC's prediction
% [inferred, 1.-65 scope]: no puzzle, for the family's own reason -- no direct real-rate
% Euler leg in consumption (alpha_c_r = 0, the load-bearing closed zero). This script
% MEASURES the k-profile; per the standing instruction it does not "fix" anything.
%
% R6: scenario exhibit, NEVER gate evidence.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');

fid = fopen('pf/pf_e3_report.txt','w');
fprintf(fid, 'E3 forward-guidance k-sweep -- %s\n', datestr(now,'yyyy-mm-dd HH:MM'));
fprintf(fid, '+100bp eps_i dated quarter k, announced at t=1; REGIME=1; peaks over Q1-60.\n\n');

dynare au_pac.mod -DREGIME=1 -DPFMODE=1 nograph
ss = oo_.steady_state;
ix_i = find(strcmp(M_.exo_names,'eps_i'));
vars = {'yhat_au','pi_au','ln_C','ln_IB','i_10y','s_gap'};
ks = [1 4 8 12 16];
T = 400;

peaks = nan(numel(vars), numel(ks)); impacts = nan(numel(vars), numel(ks));
for kk = 1:numel(ks)
    options_.periods = T;
    oo_ = perfect_foresight_setup(M_, options_, oo_);
    oo_.exo_simul(:) = 0;
    oo_.exo_simul(M_.maximum_lag + ks(kk), ix_i) = 1.00;
    oo_ = perfect_foresight_solver(M_, options_, oo_);
    if ~oo_.deterministic_simulation.status, fclose(fid); error('E3: solver failed at k=%d', ks(kk)); end
    dev = oo_.endo_simul(:, M_.maximum_lag+1:M_.maximum_lag+T) - ss;
    for v = 1:numel(vars)
        iv = find(strcmp(M_.endo_names, vars{v}));
        [m, q] = max(abs(dev(iv,1:60)));
        peaks(v,kk) = sign(dev(iv,q))*m;
        impacts(v,kk) = dev(iv,1);
    end
end

fprintf(fid, 'PEAK response over Q1-60 (deviation units):\n%-10s', 'var');
for k = ks, fprintf(fid, '%12s', sprintf('k=%d',k)); end
fprintf(fid, '\n');
for v = 1:numel(vars)
    fprintf(fid, '%-10s', vars{v}); fprintf(fid, '%12.4f', peaks(v,:)); fprintf(fid, '\n');
end
fprintf(fid, '\nIMPACT (Q1, announcement-quarter) response:\n%-10s', 'var');
for k = ks, fprintf(fid, '%12s', sprintf('k=%d',k)); end
fprintf(fid, '\n');
for v = 1:numel(vars)
    fprintf(fid, '%-10s', vars{v}); fprintf(fid, '%12.4f', impacts(v,:)); fprintf(fid, '\n');
end

% no-puzzle verdict: peak |yhat_au| and |pi_au| must not GROW with k
iy = strcmp(vars,'yhat_au'); ip = strcmp(vars,'pi_au');
grow_y = max(abs(peaks(iy,2:end))) / abs(peaks(iy,1));
grow_p = max(abs(peaks(ip,2:end))) / abs(peaks(ip,1));
fprintf(fid, '\nNo-puzzle measure: max_k>1 peak / k=1 peak: yhat_au %.3f, pi_au %.3f\n', grow_y, grow_p);
fprintf(fid, '(>1 and growing in k = the FG puzzle; family claim and AUSPAC prediction: no growth)\n');
fprintf(fid, 'E3 SWEEP COMPLETE\n');
fclose(fid);
fprintf('E3 SWEEP COMPLETE\n');
