% md_mining_gap_read -- READ (register 1.-1228, open item): why mining investment stands under AU_IB_M_O on the R0 no-shock path. Decomposes the host
% equation term by term at a quarter grid. CWD = auspac/model, called by name. Writes evidence/MD_mining_gap_read.txt. R0 only, T = 400.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 400; dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[init, innov0, ~, last] = auspac_baseline(T); s0 = auspac_simul_bw(init, T, innov0); rs = (last+1):(last+T);
P = @(n) M_.params(strcmp(M_.param_names, n)); x = @(v) s0{v}((last-40):(last+T)).data; last0 = 41;   % forty history quarters, then the projection
L = @(v, k) [NaN(k, 1); v(1:end-k)];
ib = log(x('AU_IB_M')); o = x('AU_IB_M_O'); els = x('AU_ELS_L');
ecl = P('au_ecm_pac_mining')*(L(o,1) - L(ib,1)); arl = P('au_ib_m_pac_L1')*(L(ib,1) - L(ib,2)); pe = x('pac_expectation_pac_mining');
gn = P('pac_mining_pac_growth_neutrality_correction')*(L(els,1) - L(els,2)); pc = x('AU_PCOM_AUD_L'); sr = P('au_ib_m_pcom_sr')*(pc - L(pc,1));
kg = P('au_ib_m_kgap')*L(x('AU_KM_TGAP'),1); dib = ib - L(ib,1); rsd = dib - ecl - arl - pe - gn - sr - kg;
fid = fopen(fullfile(root, '..', 'research', 'model_build', 'programmes', 'ecbmc_review_fixes_2026-11-29', 'evidence', 'MD_mining_gap_read.txt'), 'w');
pr = @(varargin) cellfun(@(f) fprintf(f, varargin{:}), {1, fid}, 'UniformOutput', false);
pr('MD mining gap read | R0 no-shock path | stamp %s \n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
g = [1 4 8 20 40 80 120 200 300 400]; q = last0 + g;
pr('%-34s', 'quarter'); pr(' %9d', g); pr('\n');
V = {'100*(AU_IB_M_O - log AU_IB_M)', 100*(o - ib); '100*dlog AU_IB_M', 100*dib; '100*ec*(O(-1)-ib(-1))', 100*ecl; '100*L1*dlog(-1)', 100*arl; '100*pac_expectation', 100*pe; ...
     '100*GN*dELS(-1)', 100*gn; '100*pcom_sr*dPCOM_AUD', 100*sr; '100*kgap*KM_TGAP(-1)', 100*kg; '100*residual (res_AU_IB_M)', 100*rsd; 'AU_KM_TGAP', x('AU_KM_TGAP'); ...
     'AU_IB_M_O - AU_KM_L', o - x('AU_KM_L'); 'log AU_IB_M - AU_KM_L', ib - x('AU_KM_L'); 'AU_PCOM_L', x('AU_PCOM_L'); 'AU_PCOM_BAR', x('AU_PCOM_BAR'); 'AU_PCOM_GAP', x('AU_PCOM_GAP'); ...
     'AU_S_GAP', x('AU_S_GAP'); 'AU_S_BAR', x('AU_S_BAR'); 'AU_CF_IBM_GAP', x('AU_CF_IBM_GAP'); 'AU_PCIB_L', x('AU_PCIB_L'); 'AU_FEER_L', x('AU_FEER_L'); 'AU_ABS_L', x('AU_ABS_L'); 'AU_SEI_L', x('AU_SEI_L'); 'AU_PDS', x('AU_PDS'); 'AU_FEERW_L', x('AU_FEERW_L')};
for k = 1:size(V, 1), pr('%-34s', V{k, 1}); pr(' %+9.4f', V{k, 2}(q)); pr('\n'); end
hq = last0 + (-11:0); pr('HISTORY, the last twelve quarters: 100*(AU_IB_M_O - log AU_IB_M):'); pr(' %+.1f', 100*(o(hq) - ib(hq))); pr('\n');
pr('HISTORY mean of 100*(O - ib), the last forty quarters: %+.2f\n', 100*mean(o(1:last0) - ib(1:last0), 'omitnan'));
for n = {'h_pac_mining_constant', 'h_pac_mining_var_AU_IB_M_O_lag_1', 'h_pac_mining_var_AU_PCOM_GAP_lag_1', 'h_pac_mining_var_AU_PCOM_BAR_lag_1', 'au_km_tgap_c', 'au_mining_tar_const', 'au_ibm_cf_load', 'au_s_rent_m'}, pr('  %s = %.9g\n', n{1}, P(n{1})); end
pr('MD MINING READ: DONE\n'); fclose(fid);
