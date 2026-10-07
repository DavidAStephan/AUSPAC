% pf_e2_double_shock_run.m -- E2, the FR-BDF "double shock", stylised AUSPAC auspac
% (register 1.-67; Phase 2 of the 1.-65 scope). Run from repo root:
%   matlab -sd archive -batch "pf_e2_double_shock_run"
%
% ADJUDICATED DESIGN (sizing disclosed; family numbers are COMPARATORS, warnings only):
% FR-BDF-update section 6 runs (i) a ~16-quarter short-rate path and (ii) a SIMULTANEOUS
% upward shift of the perceived terminal policy rate (their i-bar; SMA-implied, +1.25pp at
% peak in the long-horizon forecast), both reverting gradually. Headline: the terminal leg
% contributes "close to one half of the peak responses of GDP and HICP inflation", and it
% MUTES the backward regime (the expectations block reads the rate in DEVIATION from the
% terminal value, so shocking both narrows the gap) while financial-forward regimes tighten
% via the term structure. AUSPAC has the same mechanics natively: the belief companion and
% E-SAT-analogue read i_gap = i_au - ibar, pv_i passes ibar through 1:1 (:2827 anchor
% comment), and the stylised auspac is:
%   leg SR : eps_i = +1.00 (100bp) at Q1                        [= E1, comparability]
%   leg TR : eps_ibar path holding ibar at +1.00 for Q1-16, then natural decay
%            (lambda_ibar = 0.985 -> half-life ~46q, "reverts gradually")
%            eps_ibar_1 = 1, eps_ibar_{2..16} = 1 - lambda_ibar
%   E2     : both legs together
% Run under R0 (their VBE), R2 (hybrid), R1 (MCE) -- the family's section 6.4.1/6.4.2 grid.
% Terminal-leg contribution measured as peak|E2| vs peak|SR| decomposition per regime.
%
% R6: scenario exhibits, NEVER gate evidence.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');

fid = fopen('pf/pf_e2_report.txt','w');
fprintf(fid, 'E2 double-shock exhibit -- %s\n', datestr(now,'yyyy-mm-dd HH:MM'));
fprintf(fid, 'Stylised FR-BDF section-6.4 auspac: SR = 100bp eps_i @Q1; TR = ibar held +100bp Q1-16 then decay.\n');
fprintf(fid, 'Comparator (WARNING only): FR-BDF finds the TR leg ~= half of peak GDP/inflation responses.\n\n');

vars = {'yhat_au','pi_au','i_au','i_10y','s_gap','ln_C','ln_IB','u_gap'};
T = 400;

for regime = [0 2 1]
    dynare('au_pac.mod', sprintf('-DREGIME=%d',regime), '-DPFMODE=1', 'nograph');
    ss = oo_.steady_state;
    ix_i    = find(strcmp(M_.exo_names,'eps_i'));
    ix_ibar = find(strcmp(M_.exo_names,'eps_ibar'));
    lam     = M_.params(strcmp(M_.param_names,'lambda_ibar'));
    maxlag  = M_.maximum_lag;

    % TR leg path: hold ibar dev at +1.00 for 16 quarters
    trq = 1:16; trv = [1.00, repmat(1.00*(1-lam), 1, 15)];

    runs = struct('label',{},'dev',{});
    specs = {  % {label, exo cols, quarters, values}
        'SR (eps_i 100bp)',      {ix_i},          {1},        {1.00};
        'TR (ibar +100bp held)', {ix_ibar},       {trq},      {trv};
        'E2 (both)',             {ix_i, ix_ibar}, {1, trq},   {1.00, trv};
    };
    for s = 1:size(specs,1)
        options_.periods = T;
        oo_ = perfect_foresight_setup(M_, options_, oo_);
        oo_.exo_simul(:) = 0;
        for L = 1:numel(specs{s,2})
            oo_.exo_simul(maxlag + specs{s,3}{L}, specs{s,2}{L}) = specs{s,4}{L};
        end
        oo_ = perfect_foresight_solver(M_, options_, oo_);
        if ~oo_.deterministic_simulation.status
            fclose(fid); error('E2: solver failed, regime %d, %s', regime, specs{s,1});
        end
        runs(s).label = specs{s,1};
        runs(s).dev   = oo_.endo_simul(:, maxlag+1:maxlag+T) - ss;
    end

    fprintf(fid, '== REGIME=%d ==\n', regime);
    fprintf(fid, '%-10s %22s %22s %22s %12s\n', 'var', runs(1).label, runs(2).label, runs(3).label, 'TR share');
    for v = 1:numel(vars)
        iv = find(strcmp(M_.endo_names, vars{v}));
        pk = zeros(1,3); pq = zeros(1,3);
        for s = 1:3
            [~, q] = max(abs(runs(s).dev(iv,1:40)));
            pk(s) = runs(s).dev(iv,q); pq(s) = q;
        end
        % TR share of the double-shock peak: 1 - peak|SR|/peak|E2| (linear model: ~ TR contribution)
        share = 1 - abs(pk(1))/max(abs(pk(3)),1e-12);
        fprintf(fid, '%-10s %15.4f @Q%-3d %15.4f @Q%-3d %15.4f @Q%-3d %10.2f\n', ...
                vars{v}, pk(1), pq(1), pk(2), pq(2), pk(3), pq(3), share);
    end
    fprintf(fid, '\n');
    save(sprintf('pf/runs/e2_regime%d.mat', regime), 'runs', 'T');
end

fprintf(fid, 'TR share = 1 - peak|SR|/peak|E2| over Q1-40 (linear decomposition proxy).\n');
fprintf(fid, 'E2 EXHIBIT COMPLETE\n');
fclose(fid);
fprintf('E2 EXHIBIT COMPLETE\n');
