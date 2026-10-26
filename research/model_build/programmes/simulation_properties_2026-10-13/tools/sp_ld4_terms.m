function sp_ld4_terms(out, R)
% sp_ld4_terms -- ROW SP.LD4 Tier 0 (PREREG_SP_LD4.md): export and non-fuel import price inflation at the launch, split exactly into the law's terms.
% Token 'SP_LD4 TERMS: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
if nargin < 2, R = '/Users/davidstephan/Documents/AUSPAC/auspac'; end
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
p('SP_LD4 TERMS | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
pn = cellstr(M_.param_names); Pv = @(n) M_.params(strcmp(pn, n));
T = 12; [initB, innov0B, exonB, lastB] = auspac_baseline(T); s = auspac_simul_bw(initB, T, innov0B);
rs = (lastB-1):(lastB+6); g = @(v) s{v}(rs).data; d = @(x) [NaN; diff(x)]; l = @(x) [NaN; x(1:end-1)];
X0 = innov0B.data; rx = @(n) [NaN; X0(1:7, strcmp(exonB, n))];   % the projection's residual (add-factor) at Q1..Q7; NaN at the launch quarter
dq = 100*d(log(g('AU_PQ_NM'))); pb = g('AU_PIBAR');
L = {'export price AU_PI_X', 'AU_PI_X', 'au_rho_px', 'au_alpha_px', 'au_b_sr_px', 'AU_P_OIL_AUD_L', 'au_b_ecm_px', g('AU_P_X_STAR_L') - g('AU_P_STAR_L') - g('AU_P_X_L'), 'res_AU_PI_X';
     'non-fuel import price AU_PI_M_NE', 'AU_PI_M_NE', 'au_pmne_rho', 'au_pmne_alpha', 'au_pmne_sr', 'AU_PCM_AUD_L', 'au_pmne_ecm', g('AU_P_M_NE_STAR_L') - g('AU_P_STAR_L') - g('AU_P_M_NE_L'), 'res_AU_PI_M_NE'};
q = 2:8;   % rows = Q1..Q7 (row 1 = the launch quarter)
p('launch %s; columns Q1..Q7 (%%/q)\n', char(lastB));
for k = 1:2
    pi = g(L{k, 2}); rho = Pv(L{k, 3}); al = Pv(L{k, 4}); sr = Pv(L{k, 5}); ec = Pv(L{k, 7});
    t.persistence = rho*l(pi); t.domestic = al*dq; t.anchor = (1 - rho - al)*pb; t.commodity = sr*d(g(L{k, 6})); t.EC = ec*l(L{k, 8}); t.addfactor = rx(L{k, 9});
    f = fieldnames(t); tot = zeros(size(pi));
    p('\n%s (rho %.3f, alpha %.3f, sr %.3f on %s, ecm %.4f)\n%-14s', L{k, 1}, rho, al, sr, L{k, 6}, ec, 'inflation'); p(' %+7.3f', pi(q)); p('\n');
    for i = 1:numel(f), x = t.(f{i}); tot = tot + x; p('%-14s', f{i}); p(' %+7.3f', x(q)); p('\n'); end
    p('C0: max |sum - inflation| over Q1..Q7 = %.2e\n', max(abs(tot(q) - pi(q))));
end
p('\npaths (levels x100 log, change from the launch quarter): '); 
for v = {'AU_E_L', 'AU_PCM_F_L', 'AU_P_OIL_AUD_L', 'AU_PCM_AUD_L'}
    x = g(v{1}); p('\n  %-16s', v{1}); p(' %+7.2f', x(q) - x(1));
end
p('\nSP_LD4 TERMS: DONE\n');
end
