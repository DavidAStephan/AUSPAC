function sp_ld4_fx(out, R)
% sp_ld4_fx -- ROW SP.LD4 Addendum A: the baseline's launch exchange-rate path split into its law's terms. Token 'SP_LD4 FX: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
if nargin < 2, R = '/Users/davidstephan/Documents/AUSPAC/auspac'; end
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
pn = cellstr(M_.param_names); Pv = @(n) M_.params(strcmp(pn, n));
T = 12; [initB, innov0B, exonB, lastB] = auspac_baseline(T); s = auspac_simul_bw(initB, T, innov0B);
rs = (lastB-1):(lastB+6); g = @(v) s{v}(rs).data; d = @(x) [NaN; diff(x)]; l = @(x) [NaN; x(1:end-1)];
xr = @(n) [NaN; NaN; innov0B.data(1:6, strcmp(exonB, n))];   % projection residuals for Q1..Q6 (rows 3..8)
q = 2:8; lab = 'Q0(launch)  Q1      Q2      Q3      Q4      Q5      Q6';
p('SP_LD4 FX | launch %s | columns %s\n', char(lastB), lab);
E = g('AU_E_L'); S = g('AU_S_GAP'); B = g('AU_S_BAR'); ppp = -Pv('au_lambda_ppp')*l(g('AU_PCM_AUD_L') - g('AU_PQ_NM_CYC') - B);
p('\ndAU_E_L       '); dE = d(E); p(' %+7.3f', dE(q)); p('\n  dS_GAP      '); dS = d(S); p(' %+7.3f', dS(q)); p('\n  dS_BAR      '); dB = d(B); p(' %+7.3f', dB(q));
p('\n  PPP leg     '); p(' %+7.3f', ppp(q)); p('\n  residual    '); rE = xr('res_AU_E_L'); p(' %+7.3f', rE(q));
p('\n  (lambda_ppp %.4f)\n', Pv('au_lambda_ppp'));
t.persistence = Pv('au_s_rho')*l(S); t.UIP = -Pv('au_s_uip')*100*g('AU_PV_I_UIP'); t.ToT = -Pv('au_s_tot')*(g('AU_PCOM_L') - g('AU_PCOM_BAR'));
t.inflation = Pv('au_s_pi')*(g('AU_PI_GAP') - g('AU_PI_US_GAP')); t.NFA = -Pv('au_s_nfa')*100*l(g('AU_NFA_GDP') - g('AU_NFA_BAR')); t.residual = xr('res_AU_S_GAP');
p('\nAU_S_GAP level'); p(' %+7.3f', S(q)); p('\n');
f = fieldnames(t); tot = zeros(size(S));
for i = 1:numel(f), x = t.(f{i}); tot = tot + x; p('  %-12s', f{i}); p(' %+7.3f', x(q)); p('\n'); end
p('C0 (S_GAP, Q1..Q6): max |sum - S_GAP| = %.2e\n', max(abs(tot(3:8) - S(3:8))));
p('\nPCOM_L - PCOM_BAR '); pg = g('AU_PCOM_L') - g('AU_PCOM_BAR'); p(' %+7.3f', pg(q)); p('\n');
p('SP_LD4 FX: DONE\n');
end
