% dh4_tier0 -- DH4.1 + the DH4.3 decision (PREREG_DH4.md), R0, on the tree as it stands (DH3 applied). No build.
% A. eps_g: the price host's terms cumulated (why the CPI y/y argmax is negative) at the record au_pq_ygap_sr.
% B. the rule: au_pq_ygap_sr in {record, 0.09 (FR-BDF wp736 Table 4.4.3)}; CPI y/y argmax Q1-40 on eps_g, eps_i, eps_s, eps_tot_perm,
%    eps_tp (normalised: Q1 AU_I10Y_GAP = +0.25 %/q), eps_eff_bar (+0.01 on AU_EFF_L, permanent); prints the three rule lines and DECISION.
repo = pwd; root = fullfile(repo, 'auspac');
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0, 'DefaultFigureVisible', 'off');
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'model'));
out = fullfile(repo, 'research', 'model_build/programmes/dd_form_deployment_hardening_2026-09-28', 'evidence', 'dh4', 'tier0.txt');
ctab = fileread(fullfile(root, 'probes', 'class_table_report.txt'));
imp = @(a) str2double(subsref(regexp(ctab, ['ARM ' a '\s+kind=\w+\s+exo=\{[^}]*\} impulse=([0-9.eE+-]+)'], 'tokens', 'once'), struct('type', '{}', 'subs', {{1}})));
cd(fullfile(root, 'model')); global M_ options_ oo_ %#ok<GVMIS>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid)); rep = @(varargin) fprintf(fid, varargin{:});
rep('dh4_tier0 | %s | model %s (DH3 applied)\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), strtrim(evalc('system(''git hash-object consumption_joint.mod'');')));
P0 = M_.params; ip = @(n) find(strcmp(M_.param_names, n)); H = 80;
arms = {{'eps_g', {'res_AU_G'}, imp('eps_g'), 'res'}, {'eps_i', {'res_AU_I_GAP', 'res_bs_i_gap'}, 0.25, 'res'}, ...
        {'eps_s', {'res_AU_S_GAP', 'res_bs_s_gap'}, imp('eps_s'), 'res'}, {'eps_tot_perm', {'res_AU_PCOM_BAR'}, imp('eps_tot_perm'), 'res'}, ...
        {'eps_tp', {'res_AU_TP'}, NaN, 'res'}, {'eps_eff_bar', {'AU_EFF_L'}, 0.01, 'level'}};
vals = {{'record', P0(ip('au_pq_ygap_sr'))}, {'FR-BDF 0.09 unbridged (run 1-2 value)', 0.09}, {'FR-BDF 0.09 on the aggregate gap, bridged /au_w_qn_nm (the build value)', 0.09/P0(ip('au_w_qn_nm'))}};
R = struct();
for v = 1:numel(vals)
    M_.params = P0; M_.params(ip('au_pq_ygap_sr')) = vals{v}{2};
    [init, innov0, exon, last] = auspac_baseline(H); s0 = simul_backward_model(init, H, innov0); rs = (last+1):(last+H);
    rep('\n==== au_pq_ygap_sr = %+.4f (%s)\n', vals{v}{2}, vals{v}{1});
    for a = 1:numel(arms)
        A = arms{a}; j = cellfun(@(c) find(strcmp(exon, c)), A{2}); X = innov0.data; x = A{3};
        if isnan(x)   % eps_tp: normalise so that Q1 AU_I10Y_GAP = +0.25 %/q
            X1 = X; X1(1, j) = X1(1, j) + 1; t1 = simul_backward_model(init, H, dseries(X1, last+1, exon));
            x = 0.25/(t1.AU_I10Y_GAP(rs(1)).data - s0.AU_I10Y_GAP(rs(1)).data);
        end
        if strcmp(A{4}, 'level'), X(:, j) = X(:, j) + x; else, X(1, j) = X(1, j) + x; end
        s = simul_backward_model(init, H, dseries(X, last+1, exon));
        p = movsum(100*(diff([0; log(s.AU_PQ(rs).data) - log(s0.AU_PQ(rs).data)])), [3 0]);   % shock_legs dpiyy
        [~, im] = max(abs(p(1:40))); g = 100*(log(s.AU_YER(rs).data) - log(s0.AU_YER(rs).data)); [~, ig] = max(abs(g(1:40)));
        r = 4*(s.AU_I_AU(rs).data - s0.AU_I_AU(rs).data); [~, ir] = max(abs(r(1:40)));
        R.(sprintf('v%d_%s', v, A{1})) = p(im); if v == numel(vals), R.(sprintf('v2_%s', A{1})) = p(im); end   % the rule reads the LAST (build) value
        rep('  %-13s CPI y/y argmax %+8.4f @Q%-3d | early Q6 %+8.4f | GDP pk %+7.3f @Q%-2d | rate pk %+7.3f @Q%d\n', A{1}, p(im), im, p(6), g(ig), ig, r(ir), ir);
        if v == 1 && strcmp(A{1}, 'eps_g'), SG = s; SG0 = s0; RSG = rs; end
    end
end
% ---- the rule
r1 = R.v2_eps_g > 0;
r2 = R.v2_eps_i < 0 && R.v2_eps_s < 0 && R.v2_eps_tot_perm > 0 && (R.v2_eps_tp < 0 || sign(R.v2_eps_tp) == sign(R.v1_eps_tp))   % PREREG_DH4 text (b3014fcc): 'eps_tp negative-or-unchanged sign vs record'; the first run's code dropped 'negative-or' (instrument defect, disclosed) && sign(R.v2_eps_eff_bar) == sign(R.v1_eps_eff_bar);
r3 = abs(R.v2_eps_i) >= abs(R.v1_eps_i);
rep('\n==== PREREG_DH4 DECISION RULE\n  1. eps_g CPI y/y argmax positive at the build value: %+.4f : %d\n', R.v2_eps_g, r1);
rep('  2. no other CPI sign lost (eps_i %+.4f<0, eps_s %+.4f<0, eps_tot_perm %+.4f>0, eps_tp %+.4f vs %+.4f, eps_eff_bar %+.4f vs %+.4f) : %d\n', ...
    R.v2_eps_i, R.v2_eps_s, R.v2_eps_tot_perm, R.v2_eps_tp, R.v1_eps_tp, R.v2_eps_eff_bar, R.v1_eps_eff_bar, r2);
rep('  3. eps_i CPI trough magnitude does not fall: %.4f -> %.4f : %d\n', abs(R.v1_eps_i), abs(R.v2_eps_i), r3);
rep('DECISION: %s\n', char(string(ifelse_(r1 && r2 && r3, 'BUILD DH4.3', 'DO NOT BUILD -> DH4.4 scope out, disclosed'))));
% ---- A. the eps_g price host terms at the record value (the DH4.1 decomposition), cumulated, x100 (log points of PQ_NM)
M_.params = P0; s = SG; s0 = SG0; rs = RSG; d = @(v) s.(v)(rs).data - s0.(v)(rs).data; pv = @(n) P0(ip(n)); L1 = @(x) [0; x(1:end-1)];
lp = log(s.AU_PQ_NM(rs).data) - log(s0.AU_PQ_NM(rs).data); dlp = diff([0; lp]);
T = {'EC ecm*(target(-1) - p(-1))', pv('au_ecm_pac_pq')*(L1(d('AU_PQ_TARGET')) - L1(lp)); 'own lag', pv('au_pq_pac_L1')*L1(dlp); ...
     'pe_pq_o', d('pe_pq_o'); 'hat expectation', pv('au_pq_hat_tw')*d('pe_pq_hat'); 'ULC (PIW_GAP/100)', pv('au_pq_ulc_sr')*d('AU_PIW_GAP')/100; ...
     'RER leg', pv('au_pq_rer')*L1(d('AU_RER_PQ_GAP')); 'demand gap leg', pv('au_pq_ygap_sr')*d('AU_YHAT_NM_DEM'); 'user cost leg', pv('au_pq_uck_sr')*diff([0; d('AU_RKB_GAP')])};
Q = [1 2 4 6 8 12 16 20 24 30 40];
rep('\n==== A. eps_g: the non-mining VA price host, each term cumulated (x100 log points), record value\n  %-32s%s\n', 'quarter', sprintf('%9s', strcat('Q', string(Q))));
tot = zeros(H, 1); for k = 1:size(T, 1), c = cumsum(T{k, 2}); tot = tot + c; rep('  %-32s%s\n', T{k, 1}, sprintf('%+9.4f', 100*c(Q))); end
rep('  %-32s%s\n', 'SUM (excl. GN, residual)', sprintf('%+9.4f', 100*tot(Q))); rep('  %-32s%s\n', 'log PQ_NM (actual)', sprintf('%+9.4f', 100*lp(Q)));
rep('  %-32s%s\n', 'CPI level log x100', sprintf('%+9.4f', 100*(log(s.AU_PQ(rs(Q)).data) - log(s0.AU_PQ(rs(Q)).data))));
rep('  %-32s%s\n', 'policy rate pp ann', sprintf('%+9.4f', 4*(s.AU_I_AU(rs(Q)).data - s0.AU_I_AU(rs(Q)).data)));
rep('  %-32s%s\n', 'FX S_GAP (+ = depreciation)', sprintf('%+9.4f', s.AU_S_GAP(rs(Q)).data - s0.AU_S_GAP(rs(Q)).data));
rep('  %-32s%s\n', 'demand gap YHAT_NM_DEM x100', sprintf('%+9.4f', 100*(s.AU_YHAT_NM_DEM(rs(Q)).data - s0.AU_YHAT_NM_DEM(rs(Q)).data)));
function v = ifelse_(c, a, b), if c, v = a; else, v = b; end, end
