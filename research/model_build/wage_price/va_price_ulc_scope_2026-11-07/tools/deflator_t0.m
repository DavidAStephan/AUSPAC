function deflator_t0(tree, out)
% deflator_t0 -- Tier 0 for ruling R426 (register §1.-1157): after row WP3 the market price level drifts (base drift), so every other
% deflator must follow it one for one in the long run. R0 on <tree>, two one-quarter shocks (a 1 % cost push res_AU_PQ_NM, a 1 % government
% consumption impulse res_AU_G) against the no-shock path; at Q20/Q80/Q200 each deflator's FULL level against the market's, 100*log (percent):
% the P_STAR family (detrended by AU_P_STAR_L), the PTREND family (detrended by AU_PTREND_L), CPI and the wage. A homogeneous law reads 0
% at Q200; Check RP's relp_dw / relp_g are two rows of this table. CWD is set to <tree>/auspac/model. Token 'DEFLATOR T0: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); cd(fullfile(tree, 'auspac', 'model'));
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 200; dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
s0 = auspac_simul_bw(initB, T, innov0B);
STAR = {'AU_P_IB_L', 'AU_P_IH_L', 'AU_P_C_L', 'AU_P_X_L', 'AU_P_M_L', 'AU_P_QG_L', 'AU_P_M_NE_L', 'AU_P_M_E_L', 'AU_P_EN_L', 'AU_P_FOOD_L'};
TRND = {'AU_P_QDW_LEVEL', 'AU_P_QM_L'};
fid = fopen(out, 'w'); P = @(varargin) cellfun(@(f) fprintf(f, varargin{:}), {1, fid}, 'UniformOutput', false);
P('DEFLATOR T0 | R0 | model %s | full level minus the market level AU_P_QNM_L, 100*log, at Q20 / Q80 / Q200\n', M_.fname);
for sh = {'res_AU_PQ_NM', 'res_AU_G'}
    j = find(strcmp(exonB, sh{1})); if isempty(j), P('  %s not exogenous -- skipped\n', sh{1}); continue, end
    X = innov0B.data; X(1, j) = X(1, j) + 0.01; s1 = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB));
    dv = @(v, q) s1{v}(rs(q)).data - s0{v}(rs(q)).data; Q = [20 80 200];
    P('\n== %s +0.01 one quarter ==\n', sh{1});
    P('  %-16s %+9.4f %+9.4f %+9.4f   (the market level itself; 100*dlog PQ_NM %+9.4f at Q200)\n', 'AU_P_QNM_L', arrayfun(@(q) dv('AU_P_QNM_L', q), Q), 100*(log(s1{'AU_PQ_NM'}(rs(200)).data) - log(s0{'AU_PQ_NM'}(rs(200)).data)));
    for v = STAR, P('  %-16s %+9.4f %+9.4f %+9.4f\n', v{1}, arrayfun(@(q) dv(v{1}, q) + dv('AU_P_STAR_L', q) - dv('AU_P_QNM_L', q), Q)); end
    for v = TRND, P('  %-16s %+9.4f %+9.4f %+9.4f   (PTREND family)\n', v{1}, arrayfun(@(q) dv(v{1}, q) + dv('AU_PTREND_L', q) - dv('AU_P_QNM_L', q), Q)); end
    lg = @(v, q) 100*(log(s1{v}(rs(q)).data) - log(s0{v}(rs(q)).data));
    P('  %-16s %+9.4f %+9.4f %+9.4f\n', 'CPI AU_PQ', arrayfun(@(q) lg('AU_PQ', q) - dv('AU_P_QNM_L', q), Q));
    P('  %-16s %+9.4f %+9.4f %+9.4f   (the wage, against the market level)\n', 'AU_W', arrayfun(@(q) lg('AU_W', q) - dv('AU_P_QNM_L', q), Q));
end
fclose(fid); fprintf('DEFLATOR T0: DONE (%s)\n', out);
end
