% p1115_where -- ROW 11.15: WHERE does the PF eps_i stall sit? (the equation and period of the worst RELATIVE and
% ABSOLUTE residual, pf_resid_auspac's own fields), on the 11.14 scratch. MEASUREMENT ONLY.
assert(exist('SCR','var') == 1); addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
root = fullfile(SCR,'auspac'); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes')); addpath(fullfile(root,'model')); addpath(fullfile(root,'gates'));
cd(fullfile(root,'model')); global M_ options_ oo_ %#ok<GVMIS>
fid = fopen('/Users/davidstephan/Documents/AUSPAC/research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_11_14/p1115_where_report.txt','w'); rep = @(varargin) fprintf(fid, varargin{:});
T = 200; ARMS = shock_defs('class'); sh = ARMS(find(strcmp({ARMS.cert},'eps_i') & [ARMS.primary],1));
S0 = pf_exhibit_setup(T);
b0 = S0.fullb; b0.guess = S0.ooT0.endo_simul; [oo0, d0] = pf_solve_auspac(T, S0.a, b0);
a = S0.a; a.ishk = find(ismember(S0.xnames, sh.exo)); a.shock = 0.25; a.shape = [1; zeros(T-1,1)];
for mi = [5 20 50 200]
    b1 = S0.fullb; b1.shock = true; b1.guess = oo0.endo_simul; options_.simul.maxit = mi;
    [oo1, d1] = pf_solve_auspac(T, a, b1);
    r = pf_resid_auspac(oo1, T, a);
    rep('maxit %3d: ok %d relres %.3e @ %s Q%d ; absres %.3e @ %s Q%d\n', mi, d1.ok, r.relres, r.releq, r.relper, r.absres, r.eq, r.per);
end
options_.simul.maxit = 200;
fclose(fid); fprintf('done\n');
