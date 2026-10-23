function sp_t1_decomp(out)
% sp_t1_decomp -- ROW SP.T1 Tier 0 (PREREG_SP_T1.md; DIAGNOSTIC, the live record, no model change): the permanent commodity arm
% (res_AU_PCOM_BAR +0.1 at Q1, the class table's eps_tot_perm) in R0 (auspac_simul_bw) and MCE (pf_exhibit_setup + pf_solve_auspac, the class
% table's own route); consumption's Δlog split term by term and its target split by component, as deviations from each regime's own no-shock
% path, cumulated to the consumption peak. Bars C0 (reproduce the class-table cell) and C1 (the identity closes). Token 'SP_T1 DECOMP: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
R = '/Users/davidstephan/Documents/AUSPAC/auspac';
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
p('SP_T1 DECOMP (Tier 0) | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
T = 200; W = 160; SH = 'res_AU_PCOM_BAR'; IMP = 0.1;
NM = {'AU_HH_COR','AU_HH_TARGET','AU_HH_OCOR_L','AU_HH_YPOT','AU_PV_YH','AU_I_GAP','AU_PI_GAP','AU_TAU_PAYG_GAP','AU_WEALTH_GAP', ...
      'AU_Y_GAP','AU_WT_H_REAL_GAP','AU_DSR_GAP','AU_DEP_INC_GAP','AU_TR_H_REAL_GAP','AU_YER','AU_YSTAR_L'};
% ---------------- R0
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P = param_struct();
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
s0 = auspac_simul_bw(initB, T, innov0B);
X = innov0B.data; j = find(strcmp(exonB, SH), 1); assert(~isempty(j), 'sp_t1: %s not exogenous', SH); X(1, j) = X(1, j) + IMP;
s1 = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB));
g = @(s, v) s{v}.data(end-T-1:end);   % T+2 values: two lags then the window
B0 = struct(); B1 = struct(); for k = 1:numel(NM), B0.(NM{k}) = g(s0, NM{k}); B1.(NM{k}) = g(s1, NM{k}); end
r0 = decompose('R0', B1, B0, P, [], [], T, W, p);
% ---------------- MCE (the class table's PF column)
S0 = pf_exhibit_setup(T);
P = param_struct();
mlP = S0.mlP; b0 = S0.fullb; b0.guess = S0.ooT0.endo_simul;
[oo0, d0] = pf_solve_auspac(T, S0.a, b0);
p('MCE no-shock: converged %d relres %.3e\n', d0.ok, d0.relres);
a = S0.a; a.ishk = find(ismember(S0.xnames, {SH})); assert(numel(a.ishk) == 1 && S0.a.x2p(a.ishk) > 0, 'sp_t1: PF exo not mapped');
a.shock = IMP; a.shape = [1; zeros(T-1, 1)];
b1 = S0.fullb; b1.shock = true; b1.guess = oo0.endo_simul;
[oo1, d1] = pf_solve_auspac(T, a, b1);
p('MCE shocked: converged %d relres %.3e\n', d1.ok, d1.relres);
en = cellstr(M_.endo_names); cols = [max(mlP-1, 1), mlP + (0:T)];   % mlP = 1 in MCE: the t-2 column repeats the initial one (pre-shock deviations are 0)
gp = @(oo, v) oo.endo_simul(find(strcmp(en, v), 1), cols)';
M0 = struct(); M1 = struct(); for k = 1:numel(NM), M0.(NM{k}) = gp(oo0, NM{k}); M1.(NM{k}) = gp(oo1, NM{k}); end
pe0 = gp(oo0, 'PE_MCE_AU_HH_COR'); pe1 = gp(oo1, 'PE_MCE_AU_HH_COR');
rm = decompose('MCE', M1, M0, P, pe1, pe0, T, W, p);
% ---------------- MCE minus R0 at each regime's peak and at common quarters
p('\n=== MCE - R0: cumulated contribution to 100*dlog C at the SAME quarters (Q34 = MCE peak, Q91 = R0 peak, Q200) ===\n');
for q = [34 91 200]
    p('Q%-3d', q); f = fieldnames(rm.cum);
    for k = 1:numel(f), p(' | %s %+.4f', f{k}, rm.cum.(f{k})(q) - r0.cum.(f{k})(q)); end
    p('\n');
end
p('SP_T1 DECOMP: DONE\n');
end

function P = param_struct()
global M_ %#ok<GVMIS>
P = struct(); pn = cellstr(M_.param_names);
for k = 1:numel(pn), P.(pn{k}) = M_.params(k); end
end

function r = decompose(lab, S1, S0, P, pe1, pe0, T, W, p)
% deviations; index i = 3..T+2 is quarter t = i-2; i-1 = t-1, i-2 = t-2
D = @(v) S1.(v) - S0.(v); Lc = log(S1.AU_HH_COR) - log(S0.AU_HH_COR);
q = (3:T+2)';
dlc = Lc(q) - Lc(q-1);
tg = D('AU_HH_TARGET');
t.EC   = P.au_ecm_pac_consumption * (tg(q-1) - Lc(q-1));
t.MOM  = P.au_hh_cor_pac_L1 * (Lc(q-1) - Lc(q-2));
t.YGAP = P.b3_c * D('AU_Y_GAP'); t.YGAP = t.YGAP(q);
wt = D('AU_WT_H_REAL_GAP'); t.WB = P.alpha_c_wb * (wt(q-1) - wt(q-2));
ds = D('AU_DSR_GAP'); dp = D('AU_DEP_INC_GAP'); tr = D('AU_TR_H_REAL_GAP');
t.FIN  = P.au_c_dsr * (ds(q) - ds(q-1)) + P.au_c_dep * (dp(q) - dp(q-1)) + P.au_c_trwb * (tr(q-1) - tr(q-2));
known = t.EC + t.MOM + t.YGAP + t.WB + t.FIN;
if isempty(pe1)
    t.EXP = dlc - known; c1 = NaN;   % R0: the belief PAC expectation (pe_* + growth-neutrality) is the remainder by definition
else
    pe = pe1 - pe0; t.EXP = pe(q); c1 = max(abs(dlc - known - t.EXP));
end
f = fieldnames(t); cum = struct();
for k = 1:numel(f), cum.(f{k}) = 100 * cumsum(t.(f{k})); end
dev = 100 * Lc(q); [~, pk] = max(abs(dev(1:W)));
p('\n=== %s: consumption 100*dlog C peak %+.4f @Q%d (C0: class table MCE +0.7434 @Q34, R0 +0.6007 @Q91); C1 identity max |resid| %s ===\n', ...
  lab, dev(pk), pk, ternary_s(isnan(c1), 'n/a (remainder defines EXP)', sprintf('%.2e', c1)));
p('cumulated contributions (pp of 100*log C) at the peak Q%d:', pk);
for k = 1:numel(f), p(' %s %+.4f |', f{k}, cum.(f{k})(pk)); end
p(' sum %+.4f\n', sum(cellfun(@(x) cum.(x)(pk), f)));
% target components (levels of the deviation, pp of log)
ypot = log(S1.AU_HH_YPOT) - log(S0.AU_HH_YPOT); oc = D('AU_HH_OCOR_L');
comp.PV_YH = D('AU_PV_YH'); comp.OCOR = oc;
comp.OCOR_YPOT = P.au_hh_ypot * [NaN; ypot(1:end-1)]; comp.OCOR_TOTGAIN = oc - comp.OCOR_YPOT;
comp.RATE = P.au_c_tw_i_live * D('AU_I_GAP') + P.au_c_tw_pi_live * D('AU_PI_GAP');
tx = D('AU_TAU_PAYG_GAP'); comp.TAX = P.au_c_pvtax * [NaN; tx(1:end-1)];
wg = D('AU_WEALTH_GAP'); comp.WEALTH = P.au_c_w * [NaN; wg(1:end-1)];
comp.TARGET = tg;
fc = fieldnames(comp);
for qq = unique([pk 8 20 34 91 200])
    i = qq + 2; p('target @Q%-3d (x100):', qq);
    for k = 1:numel(fc), p(' %s %+.4f', fc{k}, 100 * comp.(fc{k})(i)); end
    ys = D('AU_YSTAR_L'); yg = D('AU_Y_GAP'); ig = D('AU_I_GAP'); pg = D('AU_PI_GAP');
    p(' | log C %+.4f | gap(target-C) %+.4f | GDP %+.4f | YSTAR %+.4f | Y_GAP %+.4f | I_GAP %+.4f | PI_GAP %+.4f\n', 100*Lc(i), 100*(tg(i)-Lc(i)), ...
      100*(log(S1.AU_YER(i)) - log(S0.AU_YER(i))), 100*ys(i), 100*yg(i), ig(i), pg(i));
end
r.cum = cum; r.pk = pk; r.dev = dev;
end

function s = ternary_s(c, a, b)
if c, s = a; else, s = b; end
end
