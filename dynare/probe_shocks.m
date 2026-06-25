% probe_shocks.m -- extract monetary + supply-shock IRF peaks for the current REGIME,
% to compare pre/post the demand-determined non-market rebuild. Tag = getenv('PROBETAG').
% Run per regime via DYN_FLAGS; writes probe_shocks_<TAG>.txt.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
flags = getenv('DYN_FLAGS'); if isempty(flags), flags='-DREGIME=2'; end
tag   = getenv('PROBETAG');  if isempty(tag),   tag='cur'; end
eval(['dynare au_pac.mod ' flags ' nograph noclearall']);

shocks = {'eps_i','eps_lambdaN_LR','eps_pop_bar','eps_ustar','eps_lfpstar','eps_hstar', ...
          'eps_gprod','eps_pQ_nm','eps_w','eps_y_nmk','eps_nmk'};
vars   = {'yhat_au','pi_au','i_au','s_gap','pi_w','i_10y','ln_Q'};
pk = @(x) x(find(abs(x)==max(abs(x)),1));

fid = fopen(['probe_shocks_' tag '.txt'],'w');
fprintf(fid,'=== probe_shocks  tag=%s  flags=%s ===\n', tag, flags);
fprintf(fid,'%-12s %-10s %12s %12s %12s\n','shock','var','peak','end','max|.|(blowup)');
maxabs_all = 0;
for s = 1:numel(shocks)
    for v = 1:numel(vars)
        fn = [vars{v} '_' shocks{s}];
        if isfield(oo_.irfs, fn)
            x = oo_.irfs.(fn);
            sc = startsWith(vars{v},'pi')||startsWith(vars{v},'i_'); sc = 1 + 99*~sc; % %/q vs x100
            xx = x*sc;
            fprintf(fid,'%-12s %-10s %12.4f %12.4f %12.4f\n', shocks{s}, vars{v}, pk(xx), xx(end), max(abs(xx)));
            maxabs_all = max(maxabs_all, max(abs(xx)));
        end
    end
end
fprintf(fid,'GLOBAL max|.| across all (sane if < ~10 for these): %.4f\n', maxabs_all);
fclose(fid);
fprintf('wrote probe_shocks_%s.txt  (global max|.|=%.4f)\n', tag, maxabs_all);
