% dp5_tier0 -- DP5.2 (R142): the mechanism behind the Tier-0 grid (evidence/dp5/tier0_qnm.txt). On eps_g (res_AU_G, the class impulse,
% READ), R0, the RECORD model and the scratch joint consumption_joint_dp5t0.mod (the host leg re-pointed to diff(log(AU_Q_NM)), au_n_dy
% held at the record value): 100*dlog of AU_YER, AU_Q_NM, AU_Q_NMK, AU_G, AU_N_MKT, AU_N_NMK, AU_N and the u-gap at Q1..Q8, and the
% host's growth-leg contribution au_n_dy*dlog(regressor). Disclosure only; never a STOP. CWD = repo root.
repo = pwd; root = fullfile(repo, 'auspac');
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0, 'DefaultFigureVisible', 'off');
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'model'));
out = fullfile(repo, 'research', 'model_build/programmes/dd_form_deployment_decisions_2026-09-28', 'evidence', 'dp5', 'tier0_mechanism.txt');
ctab = fileread(fullfile(root, 'probes', 'class_table_report.txt'));
tk = regexp(ctab, 'ARM eps_g\s+kind=res\s+exo=\{res_AU_G\} impulse=([0-9.eE+-]+)', 'tokens', 'once'); gimp = str2double(tk{1});
cd(fullfile(root, 'model')); global M_ options_ oo_ %#ok<GVMIS>
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid)); rep = @(varargin) fprintf(fid, varargin{:});
rep('dp5_tier0 | %s | eps_g impulse %.9g (class table) | R0, deviations from the no-shock path\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), gimp);
H = 40; Q = 1:8;
for mdl = {'consumption_joint', 'consumption_joint_dp5t0'}
    dynare(mdl{1}, 'stochastic', 'nopreprocessoroutput', 'notime');
    ip = @(n) find(strcmp(M_.param_names, n)); dy = M_.params(ip('au_n_dy'));
    [init, innov0, exon, last] = auspac_baseline(H); s0 = simul_backward_model(init, H, innov0); rs = (last+1):(last+H);
    jg = find(strcmp(exon, 'res_AU_G')); X = innov0.data; X(1, jg) = X(1, jg) + gimp; s = simul_backward_model(init, H, dseries(X, last+1, exon));
    rep('\n==== %s (au_n_dy %.4f)\n  %-36s%s\n', mdl{1}, dy, 'quarter', sprintf('%9s', strcat('Q', string(Q))));
    for v = {'AU_YER', 'AU_Q_NM', 'AU_Q_NMK', 'AU_G', 'AU_N_MKT', 'AU_N_NMK', 'AU_N'}
        d = 100*(log(s.(v{1})(rs).data) - log(s0.(v{1})(rs).data)); rep('  %-36s%s\n', ['100 dlog ' v{1}], sprintf('%+9.4f', d(Q)));
    end
    for v = {'AU_YER', 'AU_Q_NM'}
        d = 100*(log(s.(v{1})(rs).data) - log(s0.(v{1})(rs).data)); g = diff([0; d]);
        rep('  %-36s%s\n', ['au_n_dy x 100 dlog-growth ' v{1}], sprintf('%+9.4f', dy*g(Q)));
    end
    u = s.AU_U_GAP(rs).data - s0.AU_U_GAP(rs).data; rep('  %-36s%s\n', 'u-gap pp', sprintf('%+9.4f', u(Q)));
    lv = @(v) s.(v)(rs(1)).data; rep('  launch levels Q1: YER %.2f  Q_NM %.2f  Q_NMK %.2f  G %.2f ($bn)\n', lv('AU_YER'), lv('AU_Q_NM'), lv('AU_Q_NMK'), lv('AU_G'));
end
fprintf('dp5_tier0 -> %s\n', out);
