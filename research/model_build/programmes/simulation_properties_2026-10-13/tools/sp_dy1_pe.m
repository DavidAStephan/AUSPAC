function sp_dy1_pe(out)
% sp_dy1_pe -- ROW SP.DY1 Tier 0, Addendum C: pe_l_hat on the eps_i arm split by h-vector loading; the live hat law's drivers beside the
% companion's forcing. R0, T = 60. Diagnostic. Token 'SP_DY1 PE: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
R = '/Users/davidstephan/Documents/AUSPAC/auspac';
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
p('SP_DY1 PE (Tier 0, R0) | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
pn = cellstr(M_.param_names); P = @(n) M_.params(strcmp(pn, n));
T = 60; [initB, innov0B, exonB, lastB] = auspac_baseline(T);
s0 = auspac_simul_bw(initB, T, innov0B);
X = innov0B.data; for e = {'res_AU_I_GAP', 'res_bs_i_gap'}, j = find(strcmp(exonB, e{1}), 1); X(1, j) = X(1, j) + 0.25; end
s1 = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB));
rl = lastB:(lastB+T-1); rs = (lastB+1):(lastB+T);    % lag-1 window and the current window
dvl = @(v) s1{v}(rl).data - s0{v}(rl).data;
q = [2 3 4 6 8 10 12 14 16 20 24];
hp = pn(startsWith(pn, 'h_pac_l_component2_var_')); tot = zeros(T, 1);
p('pe_l_hat split by loading (x100; contribution = h x the lagged state''s deviation), quarters Q%s; ranked by |sum Q2..Q12|\n', strjoin(arrayfun(@num2str, q, 'UniformOutput', false), ' Q'));
rows = {}; sc = [];
for k = 1:numel(hp)
    st = regexprep(hp{k}, '^h_pac_l_component2_var_(.*)_lag_1$', '$1'); h = P(hp{k});
    if h == 0, continue, end
    if strcmp(st, 'AUX_DIFF_10'), x = dvl('AU_L_O') - [0; dvl('AU_L_O')]; x = x(1:T); else, x = dvl(st); end
    cc = 100*h*x; tot = tot + cc; rows(end+1, :) = {st, h, cc}; sc(end+1) = sum(abs(cc(2:12))); %#ok<AGROW>
end
[~, o] = sort(sc, 'descend');
for k = o, p('%-18s h %+.4e |', rows{k, 1}, rows{k, 2}); p(' %+7.4f', rows{k, 3}(q)); p('\n'); end
pe = 100*(s1{'pe_l_hat'}(rs).data - s0{'pe_l_hat'}(rs).data);
p('%-31s |', 'sum of loadings'); p(' %+7.4f', tot(q)); p('\n%-31s |', 'pe_l_hat (simulated)'); p(' %+7.4f', pe(q)); p('\n');
p('C-PE: max |sum - pe_l_hat| %.2e\n', max(abs(tot - pe)));
p('\nthe live hat law vs the companion''s forcing (deviations x100):\n');
lh = 100*dvl('AU_L_HAT'); p('%-31s |', 'AU_L_HAT'); p(' %+7.3f', lh(q)); p('\n');
yg = 100*P('au_nlive')*P('au_n_mkt_w')*P('au_l_hat_y')*dvl('AU_Y_GAP'); rw = 100*P('au_nlive')*P('au_n_mkt_w')*P('au_n_rw')*dvl('AU_RW_L');
yc = 100*P('au_l_hat_y')*dvl('AU_YHAT_NM');
p('%-31s |', 'live leg a_y*AU_Y_GAP(-1)'); p(' %+7.3f', yg(q)); p('\n%-31s |', 'live leg a_rw*AU_RW_L(-1)'); p(' %+7.3f', rw(q));
p('\n%-31s |', 'companion a_y*AU_YHAT_NM(-1)'); p(' %+7.3f', yc(q)); p('\n');
p('params: au_l_hat_rho %.4f, au_l_hat_y %.4f, au_n_rw %.4f\n', P('au_l_hat_rho'), P('au_l_hat_y'), P('au_n_rw'));
p('SP_DY1 PE: DONE\n');
end
