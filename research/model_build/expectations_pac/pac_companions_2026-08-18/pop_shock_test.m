function pop_shock_test(regime)
% pop_shock_test(regime) -- does syncing the employment companion's rho_pop (0.95 -> live
% 0.5579) move the frozen h-vector expectation TOWARD REGIME=1's exact forward solution?
%
% WHY THIS SHOCK. The §1.-54 audit flagged rho_pop as the plausible cause of the employment
% expectation being 2.1x too large on a MONETARY shock. It cannot be: eps_i never moves
% dln_pop_bar, so that state contributes exactly 0 to the monetary IRF (measured in
% results_hvec_decomp_R0.txt). rho_pop is only visible under a POPULATION shock -- which is
% the shock class it actually mis-prices, and a live one for Australia (the 2022-24 migration
% surge is what the §1.-53 dwelling work found driving house prices).
%
% CF-B re-mint (results_hvec_counterfactuals.txt) moved exactly one coefficient:
%   h_pac_n_nm_var_dln_pop_bar_lag_1  0.694422 -> 0.588090
% so the counterfactual is applied here by set_param_value -- no recompile, and every other
% coefficient is provably untouched.
%
%   matlab -sd dynare -batch "addpath('../research/model_build/expectations_pac/pac_companions_2026-08-18'); pop_shock_test(0)"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
evalin('base', sprintf('dynare au_pac.mod -DREGIME=%d nograph nolog noclearall', regime));
M_ = evalin('base','M_'); oo_ = evalin('base','oo_'); options_ = evalin('base','options_');

H = 60;
CF_NAME = 'h_pac_n_nm_var_dln_pop_bar_lag_1';
CF_BASE = 0.694422;      % as committed (aux_employment_nm rho_pop = 0.95)
CF_SYNC = 0.588090;      % re-minted with rho_pop = 0.5579 (live)

en = cellstr(M_.endo_names); pn = cellstr(M_.param_names);
ip = find(strcmp(pn, CF_NAME), 1);

    function X = irf_for(shockname, size_)
        dr = oo_.dr; iv = dr.order_var;
        if isfield(dr,'nstatic'), ns=dr.nstatic; np=dr.npred; nb=dr.nboth;
        else, ns=M_.nstatic; np=M_.npred; nb=M_.nboth; end
        sidx = iv(ns+(1:(np+nb)));
        u = zeros(M_.exo_nbr,1); u(strcmp(cellstr(M_.exo_names),shockname)) = size_;
        X = zeros(M_.endo_nbr,H); X(iv,1) = dr.ghu*u;
        for t = 2:H, X(iv,t) = dr.ghx*X(sidx,t-1); end
    end

    function [pe, nl, nh] = run_case(hval, shockname, size_)
        if ~isnan(hval)
            M_.params(ip) = hval;
            assignin('base','M_',M_);
            % qz_criterium is set inside stoch_simul, not by the preprocessor -- resol needs it
            evalin('base','if isempty(options_.qz_criterium), options_.qz_criterium = 1+1e-6; end');
            evalin('base','[oo_.dr,info] = resol(0,M_,options_,oo_.dr,oo_.steady_state,oo_.exo_steady_state,oo_.exo_det_steady_state); assert(info(1)==0, sprintf(''resol failed info=%d'',info(1)));');
            oo_ = evalin('base','oo_');
        end
        X = irf_for(shockname, size_);
        gg = @(v) X(find(strcmp(en,v),1),:).';
        pe = 100*gg('pac_expectation_pac_n_nm');
        nl = 100*gg('ln_n_level_nm');
        nh = 100*gg('n_hat');
    end

OUTD = fileparts(mfilename('fullpath'));
fid = fopen(fullfile(OUTD, sprintf('results_pop_shock_R%d.txt',regime)),'w');
pr = @(varargin) fprintf(fid, varargin{:});
pr('pop_shock_test -- REGIME=%d. Employment PAC block under a POPULATION-TREND shock.\n', regime);
pr('Counterfactual applied by set_param_value on the ONE coefficient the CF-B re-mint moved:\n');
pr('   %s : %.6f (committed, rho_pop=0.95)  ->  %.6f (rho_pop=0.5579 live)\n\n', CF_NAME, CF_BASE, CF_SYNC);
pr('All series x100 (fraction class).\n\n');

for sh = {'eps_pop_bar','eps_i'}
    shock = sh{1}; sz = 0.25;
    pr('--------------------------------------------------------------------------------\n');
    pr('SHOCK: %s (size %.2f)\n', shock, sz);
    pr('--------------------------------------------------------------------------------\n');
    [peB, nlB, nhB] = run_case(CF_BASE, shock, sz);
    [peS, nlS, nhS] = run_case(CF_SYNC, shock, sz);
    [~,qB] = max(abs(peB)); [~,qS] = max(abs(peS));
    pr('  pac_expectation_pac_n_nm   committed %+9.5f @Q%-3d   synced %+9.5f @Q%-3d   ratio %.3f\n', ...
        peB(qB), qB, peS(qS), qS, peB(qB)/peS(qS));
    [~,q1] = max(abs(nlB)); [~,q2] = max(abs(nlS));
    pr('  ln_n_level_nm              committed %+9.5f @Q%-3d   synced %+9.5f @Q%-3d\n', nlB(q1), q1, nlS(q2), q2);
    [~,q3] = max(abs(nhB));
    pr('  n_hat (target)             %+9.5f @Q%-3d   (identical both cases: target law is live-side)\n', nhB(q3), q3);
    pr('  max|expectation delta| over %d quarters: %.6f\n', H, max(abs(peB-peS)));
    pr('  max|level delta|        over %d quarters: %.6f\n\n', H, max(abs(nlB-nlS)));
    pr('   Q   expect(committed)  expect(synced)      delta    level(committed)  level(synced)\n');
    for t = [1 2 4 8 12 20 30 40 60]
        if t <= H
            pr('  %3d   %14.6f  %14.6f  %+9.6f   %14.6f %14.6f\n', t, peB(t), peS(t), peS(t)-peB(t), nlB(t), nlS(t));
        end
    end
    pr('\n');
end
fclose(fid);
type(fullfile(OUTD, sprintf('results_pop_shock_R%d.txt',regime)));
end
