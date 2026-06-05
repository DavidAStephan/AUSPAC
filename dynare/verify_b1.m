% verify_b1.m — verify the ECB-MC B1 inventories block is REPORT-ONLY (live IRFs untouched).
% Decisive test: under the new eps_iv shock, every LIVE variable must be ~0 (only iv_gap/yhat_E/
% sd_gap respond) => iv_gap feeds nothing live => the model is block-triangular and all existing
% shocks' IRFs are bit-identical to baseline (so the 5e-5 max|eig| wobble is QZ numerics).
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('/Users/davidstephan/Documents/AUSPAC/dynare/verify_b1.m')"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/dynare');
dynare au_pac.mod

ev = oo_.dr.eigval; n_exp = sum(abs(ev) > 1 + 1e-9); maxss = max(abs(oo_.steady_state));
irfs = oo_.irfs;

live = {'ln_Q','yhat_au','yhat_nm','ln_IB','ln_N','pi_au','dln_c','dln_ib','dln_ih','dln_n','s_gap','pi_w','ln_C','piQ','i_au'};
rep  = {'iv_gap','yhat_E','sd_gap'};

L = {};
L{end+1} = sprintf('======== B1 inventories report-only verification ========');
L{end+1} = sprintf('Dynare %s | BK solved: %d | n_exp=%d | max|eig|=%.5f | max|ss|=%.2e', ...
    dynare_version, (isfield(oo_.dr,'ghx') && ~isempty(oo_.dr.ghx)), n_exp, max(abs(ev)), maxss);

% (1) under eps_iv: live vars must be identically zero
L{end+1} = sprintf('--- under eps_iv (new inventory shock): LIVE vars must be ~0 ---');
worst = 0; worstv = '';
for k = 1:numel(live)
    fn = [live{k} '_eps_iv'];
    if isfield(irfs, fn)
        m = max(abs(irfs.(fn)));
        if m > worst, worst = m; worstv = live{k}; end
    end
end
L{end+1} = sprintf('  max |live IRF to eps_iv| = %.3e  (worst: %s)   [PASS if < 1e-10]', worst, worstv);
L{end+1} = sprintf('--- under eps_iv: reporting vars should RESPOND (nonzero) ---');
for k = 1:numel(rep)
    fn = [rep{k} '_eps_iv'];
    if isfield(irfs, fn), L{end+1} = sprintf('  %-8s peak |IRF| = %.4f', rep{k}, max(abs(irfs.(fn)))); end
end

% (2) sanity: monetary eps_i still produces the known live IRF (baseline ln_Q trough ~ -0.115% at 1 stderr*scale)
stderr_i = sqrt(M_.Sigma_e(strcmp(M_.exo_names,'eps_i'), strcmp(M_.exo_names,'eps_i')));
scale = 0.25/stderr_i;   % same convention as verify_p37
L{end+1} = sprintf('--- monetary eps_i (scale=%.2f, same as verify_p37): live IRF sanity ---', scale);
for v = {'ln_Q','yhat_au','ln_IB','ln_N','pi_au'}
    fn = [v{1} '_eps_i'];
    if isfield(irfs, fn)
        x = irfs.(fn)*scale; [mn,qi]=min(x(1:40)); [mx,qm]=max(x(1:40));
        if abs(mn)>abs(mx), L{end+1}=sprintf('  %-9s %+.5f%% Q%d', v{1}, mn, qi);
        else,               L{end+1}=sprintf('  %-9s %+.5f%% Q%d', v{1}, mx, qm); end
    end
end
% (3) the inventory shock's own IRF (the new channel)
x = irfs.iv_gap_eps_iv; L{end+1} = sprintf('--- eps_iv channel: iv_gap impact=%.4f, Q4=%.4f, half-life ~%.1fq (rho=0.33) ---', x(1), x(4), log(0.5)/log(0.3278));
L{end+1} = sprintf('=========================================================');
txt = strjoin(L, '\n'); fprintf('\n%s\n', txt);
fid=fopen('verify_b1_report.txt','w'); fprintf(fid,'%s\n',txt); fclose(fid);
fprintf('Wrote verify_b1_report.txt\n');
