% verify_d1.m — ECB-MC D1: structural CES user-cost investment target + belief regen.
% Gates: (1) BK n_exp=5, max|eig| bounded; (2) Q200 NEUTRALITY of the level vars (the botched-regen
% hazard the memory warns about); (3) monetary eps_i IRF — investment response should DEEPEN via the
% new user-cost channel; (4) commodity eps_pcom sanity. Baseline (pre-D1, post-B1): ln_Q -0.08736%@Q11,
% yhat_au -0.05847%@Q10, ln_IB -0.50113%@Q15, ln_N -0.14740%@Q12, pi_au -0.02432%@Q8; all Q200~0.
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('/Users/davidstephan/Documents/AUSPAC/dynare/verify_d1.m')"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/dynare');
dynare au_pac.mod

ev = oo_.dr.eigval; n_exp = sum(abs(ev) > 1 + 1e-9); maxss = max(abs(oo_.steady_state));
irfs = oo_.irfs;
L = {};
L{end+1} = sprintf('======== ECB-MC D1 verification (user-cost investment target) ========');
L{end+1} = sprintf('Dynare %s | BK solved: %d | n_exp=%d | max|eig|=%.5f | max|ss|=%.2e', ...
    dynare_version, (isfield(oo_.dr,'ghx') && ~isempty(oo_.dr.ghx)), n_exp, max(abs(ev)), maxss);

si = sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_i'), strcmp(M_.exo_names,'eps_i'))); sc = 0.25/si;
vv = {'ln_Q','yhat_au','ln_IB','dln_ib','ln_N','pi_au','ln_ib_level_nm'};
base = struct('ln_Q',-0.08736,'yhat_au',-0.05847,'ln_IB',-0.50113,'ln_N',-0.14740,'pi_au',-0.02432);
L{end+1} = '--- monetary eps_i (scale 0.25): trough  [Q200 level]  (baseline in comment) ---';
for k = 1:numel(vv)
    fn = [vv{k} '_eps_i'];
    if isfield(irfs, fn)
        x = irfs.(fn)*sc; [tr,qi]=min(x(1:40)); [pk,qp]=max(x(1:40));
        ext = tr; q = qi; if abs(pk)>abs(tr), ext=pk; q=qp; end
        q200 = x(min(200,numel(x)));
        bstr = ''; if isfield(base, vv{k}), bstr=sprintf(' (base %+.5f)', base.(vv{k})); end
        L{end+1} = sprintf('  %-15s %+.5f%% @Q%d   [Q200 %+.5f%%]%s', vv{k}, ext, q, q200, bstr);
    end
end
% Q200 neutrality verdict
q200max = 0;
for k = {'ln_Q','ln_IB','ln_N','yhat_au'}
    fn=[k{1} '_eps_i']; if isfield(irfs,fn), q200max=max(q200max, abs(irfs.(fn)(200)*sc)); end
end
L{end+1} = sprintf('  >>> Q200 NEUTRALITY: max|level @Q200| = %.5f%%  [PASS if < ~0.02%%]', q200max);

% commodity sanity
sp = sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_pcom'),strcmp(M_.exo_names,'eps_pcom'))); scp=10/sp;
if isfield(irfs,'ln_Q_eps_pcom')
    x=irfs.ln_Q_eps_pcom*scp; [mx,qm]=max(x(1:40)); [mn,qi]=min(x(1:40));
    L{end+1}=sprintf('--- commodity eps_pcom (10%%): ln_Q max %+.4f@Q%d min %+.4f@Q%d (Q200 %+.4f) ---', mx,qm,mn,qi,x(200));
end
L{end+1} = sprintf('=====================================================================');
txt = strjoin(L,'\n'); fprintf('\n%s\n', txt);
fid=fopen('verify_d1_report.txt','w'); fprintf(fid,'%s\n',txt); fclose(fid);
fprintf('Wrote verify_d1_report.txt\n');
