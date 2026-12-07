% ref_m1_fiscal_u -- referee run M1 (programme RW, 2026-12-07): the government-consumption shock (class table eps_g arm) in R0, the change in the
% unemployment rate split into the four employment components of AU_N = AU_N_MKT + AU_N_M + AU_N_NMK + AU_N_AG and the labour force.
% The model's unemployment definition (consumption_joint.mod: AU_U = AU_UBAR_EFF + AU_U_GAP, AU_U_GAP = 100*(1-AU_UBAR_EFF/100)*(1-exp(AU_N_LEVEL
% - au_phi_lfp*AU_LFP_GAP)) + res, AU_N_LEVEL = log(AU_N) - AU_NSTAR_L, AU_NSTAR_L = AU_NSUP_L + log(1-AU_UBAR_EFF/100)) is algebraically
% AU_U = 100*(1 - AU_N/LF), LF = exp(AU_NSUP_L + au_phi_lfp*AU_LFP_GAP). So dU = -100*(N1/LF1 - N0/LF0) = sum_j [-100*dN_j/LF0] + [-100*N1*(1/LF1-1/LF0)], exact.
% PROBE ONLY: no model file is edited. CWD = <tree>/auspac/model, called by name. ENV: REF_OUT (output folder), REF_REPORT (class_table_report.txt),
% REF_PATHS (class_table_paths.csv). Token 'REF M1: DONE' or 'REF M1: GDP CONTROL FAILED'.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'ref_m1: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<GVMIS,NUSED>
outd = getenv('REF_OUT'); impf = getenv('REF_REPORT'); pathf = getenv('REF_PATHS'); assert(isfolder(outd) && isfile(impf) && isfile(pathf), 'ref_m1: REF_OUT / REF_REPORT / REF_PATHS');
T = 200;
txt = fileread(impf); tk = regexp(txt, '(?m)^ARM eps_g\s+kind=(\w+)\s+exo=\{([^}]*)\} impulse=(\S+)', 'tokens', 'once');
assert(~isempty(tk) && strcmp(tk{1}, 'res'), 'ref_m1: the eps_g ARM line did not parse'); exo = strtrim(strsplit(tk{2}, ',')); imp = str2double(tk{3});
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
[init, innov0, exon, last] = auspac_baseline(T); rs = (last+1):(last+T);
s0 = auspac_simul_bw(init, T, innov0);
ix = find(ismember(exon, exo)); assert(numel(ix) == numel(exo), 'ref_m1: exo missing');
X1 = innov0.data; X1(1, ix) = X1(1, ix) + imp;
s1 = auspac_simul_bw(init, T, dseries(X1, last+1, exon));
g = @(s, v) s.(v)(rs).data;
% ---- control: GDP against the published class-table path
gdp = 100*(log(g(s1, 'AU_YER')) - log(g(s0, 'AU_YER')));
C = readlines(pathf); row = C(startsWith(C, "eps_g,gdp_pct,R0,")); assert(isscalar(row), 'ref_m1: eps_g,gdp_pct,R0 row');
ref = str2double(strsplit(extractAfter(row, "eps_g,gdp_pct,R0,"), ',')); nq = numel(ref);
dctl = max(abs(gdp(1:nq) - ref(:))); okc = dctl < 1e-3;
urow = C(startsWith(C, "eps_g,unemployment_rate_pp,R0,")); uref = str2double(strsplit(extractAfter(urow, "eps_g,unemployment_rate_pp,R0,"), ','));
f = fopen(fullfile(outd, 'M1_fiscal_u.txt'), 'w'); rep = @(varargin) fprintf(f, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod'); sha = strtrim(sha);
rep('REF M1 -- eps_g (res_AU_G impulse %.8g, Q1) in R0, T = %d | joint %s | run %s\n', imp, T, sha(1:min(12,end)), char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
rep('CONTROL: max|GDP response - class_table_paths.csv (eps_g, gdp_pct, R0)| over Q1-%d = %.3e : %s\n', nq, dctl, string(okc));
dU = g(s1, 'AU_U') - g(s0, 'AU_U');
rep('CONTROL: max|unemployment response - class_table_paths.csv| over Q1-%d = %.3e\n\n', nq, max(abs(dU(1:nq) - uref(:))));
if ~okc, fclose(f); fprintf('REF M1: GDP CONTROL FAILED (%.3e)\n', dctl); return, end
phi = M_.params(strcmp(M_.param_names, 'au_phi_lfp'));
LF = @(s) exp(g(s, 'AU_NSUP_L') + phi*g(s, 'AU_LFP_GAP'));
cmp = {'AU_N_MKT', 'AU_N_M', 'AU_N_NMK', 'AU_N_AG'}; N0 = g(s0, 'AU_N'); N1 = g(s1, 'AU_N'); L0 = LF(s0); L1 = LF(s1);
idres = max(abs(N1 - (g(s1,'AU_N_MKT') + g(s1,'AU_N_M') + g(s1,'AU_N_NMK') + g(s1,'AU_N_AG'))) ./ N1);
ulaw0 = max(abs(g(s0, 'AU_U') - 100*(1 - N0./L0))); ulaw1 = max(abs(g(s1, 'AU_U') - 100*(1 - N1./L1)));
rep('IDENTITIES: employment identity residual (share of AU_N) %.2e | AU_U = 100*(1-N/LF) residual, no-shock %.2e pp, shocked %.2e pp (a non-zero value is res_AU_U_GAP / AU_UBAR_EFF movement)\n', idres, ulaw0, ulaw1);
K = zeros(T, numel(cmp)); for j = 1:numel(cmp), K(:, j) = -100*(g(s1, cmp{j}) - g(s0, cmp{j}))./L0; end
KL = -100*N1.*(1./L1 - 1./L0); tot = sum(K, 2) + KL; resid = dU - tot;
rep('DECOMPOSITION residual max|dU - sum of contributions| = %.2e pp\n\n', max(abs(resid)));
[~, qpk] = max(abs(dU(1:160)));
rep('unemployment response: impact Q1 %+.4f pp, peak %+.4f pp at Q%d\n', dU(1), dU(qpk), qpk);
sh = zeros(1, 4); for j = 1:4, x = g(s0, cmp{j}); sh(j) = x(1)/N0(1); end
rep('baseline shares of employment at Q1 (exact): MKT %.4f  M %.4f  NMK %.4f  AG %.4f\n\n', sh);
rep('%-4s %9s | %9s %9s %9s %9s %9s | %9s | %8s %8s %8s %8s %8s | %8s %8s\n', 'Q', 'dU pp', 'N_MKT', 'N_M', 'N_NMK', 'N_AG', 'lab.force', 'NMK share', '%dN', '%dN_MKT', '%dN_M', '%dN_NMK', '%dN_AG', '%dLF', '%dG');
pc = @(v) 100*(log(g(s1, v)) - log(g(s0, v))); dG = pc('AU_G'); dLF = 100*(log(L1) - log(L0));
Q = unique([1 2 3 4 5 6 8 10 12 16 20 30 40 qpk]);
for q = Q
    rep('Q%-3d %+9.4f | %+9.4f %+9.4f %+9.4f %+9.4f %+9.4f | %9.3f | %+8.4f %+8.4f %+8.4f %+8.4f %+8.4f | %+8.4f %+8.4f\n', q, dU(q), K(q, 1), K(q, 2), K(q, 3), K(q, 4), KL(q), K(q, 3)/dU(q), ...
        pc_at(pc('AU_N'), q), pc_at(pc('AU_N_MKT'), q), pc_at(pc('AU_N_M'), q), pc_at(pc('AU_N_NMK'), q), pc_at(pc('AU_N_AG'), q), dLF(q), dG(q));
end
rep('\ncolumns 3-7 are contributions to dU in percentage points (employment component j: -100*dN_j/LF0; labour force: -100*N1*(1/LF1 - 1/LF0)); they sum to dU.\n');
rep('NMK share = the non-market employment contribution as a share of dU. %%d columns are per cent deviations of each level from the no-shock path.\n');
rep('\nREF M1: DONE\n'); fclose(f);
writematrix([(1:T)', dU, K, KL, gdp], fullfile(outd, 'M1_fiscal_u_paths.csv'));
fprintf('REF M1: DONE (control %.3e)\n', dctl);

function v = pc_at(x, q), v = x(q); end
