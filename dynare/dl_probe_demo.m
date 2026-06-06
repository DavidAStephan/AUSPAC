% dl_probe_demo.m — throwaway: report the demographic (eps_pop_bar) shock IRF for housing
% + confirm the monetary (eps_i) IRF is unchanged (dln_pop_bar is exogenous => monetary-neutral).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod nograph
% --- demographic shock: 1 s.d. eps_pop_bar (scale = 1.0, i.e. raw 1 s.d.) ---
sig_pop = sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_pop_bar'), strcmp(M_.exo_names,'eps_pop_bar')));
fprintf('\n=== Demographic shock eps_pop_bar (1 s.d. = %.3f) ===\n', sig_pop);
dvars = {'dln_pop_bar','dln_ih','ln_IH','dln_n','yhat_au','ln_Q'};
for k = 1:numel(dvars)
    f = [dvars{k} '_eps_pop_bar'];
    if isfield(oo_.irfs, f)
        x = oo_.irfs.(f); n = min(40,numel(x));
        [mn,qi]=min(x(1:n)); [mx,qm]=max(x(1:n));
        if abs(mn)>=abs(mx), pk=mn;q=qi; else pk=mx;q=qm; end
        fprintf('  %-12s peak %+10.6f @Q%-2d | Q1 %+10.6f | Q40 %+10.6f\n', dvars{k}, pk, q, x(1), x(min(40,numel(x))));
    else
        fprintf('  %-12s (not in irfs)\n', dvars{k});
    end
end
% --- monetary unchanged check ---
sig_i = sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_i'), strcmp(M_.exo_names,'eps_i')));
si = 0.25/sig_i;
y = oo_.irfs.yhat_au_eps_i*si; [mn,qi]=min(y(1:40));
fprintf('  [monetary check] yhat_au trough %+.7f%% @Q%d (must equal baseline -0.0370%%)\n', mn, qi);
fprintf('=== end demo probe ===\n');
