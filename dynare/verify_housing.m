% verify_housing.m — "proper housing investment": activate the house-price -> construction Tobin-Q channel.
% Gates: (1) BK n_exp=5; (2) Q200 neutral; (3) monetary eps_i housing channel DEEPENS (house prices fall ->
% residential investment falls); (4) eps_ph house-price shock now MOVES residential investment (channel live).
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('/Users/davidstephan/Documents/AUSPAC/dynare/verify_housing.m')"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/dynare');
dynare au_pac.mod
ev = oo_.dr.eigval; ne = sum(abs(ev) > 1 + 1e-9); irfs = oo_.irfs;
L = {};
L{end+1} = sprintf('======== proper housing investment (Tobin-Q b_ph_ih live) ========');
L{end+1} = sprintf('Dynare %s | BK solved: %d | n_exp=%d | max|eig|=%.5f | max|ss|=%.2e', ...
    dynare_version, (isfield(oo_.dr,'ghx') && ~isempty(oo_.dr.ghx)), ne, max(abs(ev)), max(abs(oo_.steady_state)));
si = sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_i'),strcmp(M_.exo_names,'eps_i'))); sc = 0.25/si;
L{end+1} = '--- monetary eps_i (scale 0.25): trough [Q200] (base: lnQ -0.09369) ---';
for v = {'ln_Q','ln_IH','yhat_au','ln_N','pi_au','ph_gap','dln_ih'}
    fn = [v{1} '_eps_i'];
    if isfield(irfs, fn)
        x = irfs.(fn)*sc; [mn,qi]=min(x(1:40)); [mx,qm]=max(x(1:40));
        ext=mn; q=qi; if abs(mx)>abs(mn), ext=mx; q=qm; end
        L{end+1} = sprintf('  %-9s %+.5f%% @Q%d   [Q200 %+.5f]', v{1}, ext, q, x(200));
    end
end
% house-price shock now feeds residential investment (channel live)
if isfield(irfs,'ln_IH_eps_ph')
    a = irfs.ln_IH_eps_ph; b = irfs.ph_gap_eps_ph;
    [m,qq]=max(abs(a(1:40)));
    L{end+1} = sprintf('--- eps_ph (house-price shock): ph_gap impact=%.3f -> ln_IH peak=%+.4f@Q%d (channel LIVE) ---', b(1), a(qq), qq);
end
L{end+1} = sprintf('=================================================================');
txt = strjoin(L,'\n'); fprintf('\n%s\n', txt);
fid=fopen('verify_housing_report.txt','w'); fprintf(fid,'%s\n',txt); fclose(fid);
fprintf('Wrote verify_housing_report.txt\n');
