% probe_irf.m -- run au_pac.mod with the dynare flags in env var DYN_FLAGS, report whether the
% SS computed + BK + the 100bp eps_i IRF peaks. Generic probe for the three expectation versions:
% DYN_FLAGS="-DREGIME=0" (VAR) / "-DREGIME=1" (full-MCE) / "-DREGIME=2" (HYBRID, financial-forward).
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
flags = getenv('DYN_FLAGS');
fprintf('\n############ CONFIG: dynare au_pac.mod %s nograph ############\n', flags);
ok = true;
try
    eval(['dynare au_pac.mod ' flags ' nograph']);
catch ME
    ok = false; fprintf('[probe] dynare threw: %s\n', ME.message);
end

have_dr = exist('oo_','var') && isfield(oo_,'dr') && isfield(oo_.dr,'ghx') ...
          && ~isempty(oo_.dr.ghx) && all(isfinite(oo_.dr.ghx(:)));
fprintf('SS+BK solved (finite ghx): %d\n', have_dr);
if have_dr && isfield(oo_.dr,'eigval')
    ev = oo_.dr.eigval;
    fprintf('n_exp(|.|>1)=%d  max|eig|=%.6f  nsfwrd=%d  max|SS|=%.3e\n', ...
            sum(abs(ev)>1+1e-9), max(abs(ev(isfinite(ev)))), M_.nsfwrd, max(abs(oo_.steady_state)));
end
if have_dr && isfield(oo_,'irfs') && ~isempty(fieldnames(oo_.irfs))
    stdv = sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_i'), strcmp(M_.exo_names,'eps_i')));
    sc = 0.25/stdv;
    show = {'yhat_au','s_gap','ln_Q','dln_c','pi_au','i_10y','nfa_gdp'};
    for k=1:numel(show)
        fn = [show{k} '_eps_i'];
        if isfield(oo_.irfs, fn)
            v = oo_.irfs.(fn)*sc*100; [pk,q]=max(abs(v));
            fprintf('  IRF %-9s peak %+.4f%% @Q%-3d (end %+.4f%%)\n', show{k}, v(q), q, v(end));
        end
    end
else
    fprintf('  (no IRFs -- SS/BK failed for this config)\n');
end
fprintf('##############################################################\n');
