% verify_c1.m — ECB-MC C1: house-price error-correction (reporting-only, mean-reversion).
% Gates: (1) BK n_exp=5; (2) under eps_ph every LIVE var ~0 (ph_gap feeds only MAPI_hat) => report-only,
% live IRFs bit-identical; (3) monetary eps_i live IRF matches the D1 baseline (ln_Q -0.0919% etc.);
% (4) ph_gap now MEAN-REVERTS (root ~0.81, Q200~0) instead of the old 0.98 near-unit-root.
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('/Users/davidstephan/Documents/AUSPAC/dynare/verify_c1.m')"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/dynare');
dynare au_pac.mod

ev = oo_.dr.eigval; n_exp = sum(abs(ev) > 1 + 1e-9); maxss = max(abs(oo_.steady_state));
irfs = oo_.irfs;
L = {};
L{end+1} = sprintf('======== ECB-MC C1 verification (house-price ECM) ========');
L{end+1} = sprintf('Dynare %s | BK solved: %d | n_exp=%d | max|eig|=%.5f | max|ss|=%.2e', ...
    dynare_version, (isfield(oo_.dr,'ghx') && ~isempty(oo_.dr.ghx)), n_exp, max(abs(ev)), maxss);

% (1) report-only: under eps_ph, live vars must be ~0
live = {'ln_Q','yhat_au','yhat_nm','ln_IB','ln_N','pi_au','dln_c','dln_ib','dln_ih','s_gap','pi_w','i_au'};
worst=0; wv='';
for k=1:numel(live)
    fn=[live{k} '_eps_ph']; if isfield(irfs,fn), m=max(abs(irfs.(fn))); if m>worst, worst=m; wv=live{k}; end; end
end
L{end+1} = sprintf('--- under eps_ph: max|LIVE IRF| = %.3e (worst %s)  [PASS if <1e-10] ---', worst, wv);

% (2) ph_gap mean-reversion under its own shock: impact + Q40 + Q200 (should decay, root ~0.81)
if isfield(irfs,'ph_gap_eps_ph')
    x=irfs.ph_gap_eps_ph;
    L{end+1}=sprintf('--- eps_ph: ph_gap impact=%.4f Q8=%.4f Q40=%.4f Q200=%.4f (mean-reverts; old 0.98 would not) ---', x(1),x(8),x(40),x(200));
end

% (3) monetary eps_i live IRF == D1 baseline
si = sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_i'),strcmp(M_.exo_names,'eps_i'))); sc=0.25/si;
base = struct('ln_Q',-0.09192,'yhat_au',-0.06044,'ln_IB',-0.63787,'ln_N',-0.15115,'pi_au',-0.02429);
L{end+1} = '--- monetary eps_i live IRF (must match D1 baseline) ---';
for v={'ln_Q','yhat_au','ln_IB','ln_N','pi_au'}
    fn=[v{1} '_eps_i'];
    if isfield(irfs,fn)
        x=irfs.(fn)*sc; [mn,qi]=min(x(1:40)); [mx,qm]=max(x(1:40));
        ext=mn; q=qi; if abs(mx)>abs(mn), ext=mx; q=qm; end
        L{end+1}=sprintf('  %-9s %+.5f%% @Q%d  (base %+.5f)', v{1}, ext, q, base.(v{1}));
    end
end
L{end+1} = sprintf('=========================================================');
txt=strjoin(L,'\n'); fprintf('\n%s\n',txt);
fid=fopen('verify_c1_report.txt','w'); fprintf(fid,'%s\n',txt); fclose(fid);
fprintf('Wrote verify_c1_report.txt\n');
