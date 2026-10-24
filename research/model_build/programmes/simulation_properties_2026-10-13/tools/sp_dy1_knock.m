function sp_dy1_knock(out)
% sp_dy1_knock -- ROW SP.DY1 Tier 0, part 2 (PREREG_SP_DY1.md Addendum A): post-compile parameter switches on the monetary unemployment response,
% R0, the class table's eps_i arm. Variants: control; the ported wrong-signed demand-gap leg au_l_ygap_sr = 0; hours per worker fixed
% (au_alpha_h_y = 0); the PAC expectation of the target's cyclical component off (every h_pac_l_component2_* = 0); all three. Diagnostic only.
% Token 'SP_DY1 KNOCK: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
R = '/Users/davidstephan/Documents/AUSPAC/auspac';
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
p('SP_DY1 KNOCK (Tier 0, R0) | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P0 = M_.params; pn = cellstr(M_.param_names);
hat = pn(startsWith(pn, 'h_pac_l_component2_'));
V = {'control (the record)', {}, {};
     'demand-gap leg au_l_ygap_sr = 0', {'au_l_ygap_sr'}, {0};
     'hours per worker fixed (au_alpha_h_y = 0)', {'au_alpha_h_y'}, {0};
     sprintf('hat-target PAC expectation off (%d h_pac_l_component2_* = 0)', numel(hat)), hat', num2cell(zeros(1, numel(hat)));
     'all three', [{'au_l_ygap_sr', 'au_alpha_h_y'}, hat'], num2cell(zeros(1, 2 + numel(hat)))};
T = 60;
p('%-62s | %-16s | %-12s | %-14s | %s\n', 'variant', 'u peak pp (Q)', 'GDP trough %', 'hours trough %', 'Okun u/ygap');
for k = 1:size(V, 1)
    M_.params = P0;
    for i = 1:numel(V{k, 2}), M_.params(strcmp(pn, V{k, 2}{i})) = V{k, 3}{i}; end
    try
        [initB, innov0B, exonB, lastB] = auspac_baseline(T);
        s0 = auspac_simul_bw(initB, T, innov0B);
        X = innov0B.data; for e = {'res_AU_I_GAP', 'res_bs_i_gap'}, j = find(strcmp(exonB, e{1}), 1); X(1, j) = X(1, j) + 0.25; end
        s1 = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB));
        rs = (lastB+1):(lastB+T);
        du = s1.AU_U_GAP(rs).data - s0.AU_U_GAP(rs).data; [~, qu] = max(du(1:40));
        dy = 100*(log(s1.AU_YER(rs).data) - log(s0.AU_YER(rs).data)); yg = 100*(s1.AU_Y_GAP(rs).data - s0.AU_Y_GAP(rs).data);
        dh = 100*(log(s1.AU_L_MKT(rs).data) - log(s0.AU_L_MKT(rs).data)); [~, qh] = min(dh(1:40));
        p('%-62s | %+.4f (Q%2d)    | %+.4f      | %+.4f (Q%2d)   | %.3f\n', V{k, 1}, du(qu), qu, min(dy(1:40)), dh(qh), qh, du(qu)/min(yg(1:40)));
    catch err
        p('%-62s | FAILED: %s\n', V{k, 1}, strtok(err.message, newline));
    end
end
M_.params = P0;
p('(class band for the u peak: +0.11 .. +0.22 pp per +100 bp)\nSP_DY1 KNOCK: DONE\n');
end
