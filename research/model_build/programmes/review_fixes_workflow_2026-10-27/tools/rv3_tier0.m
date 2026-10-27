function rv3_tier0(out)
% rv3_tier0 -- PROGRAMME RV Tier 0 (PREREG_RV3.md). DIAGNOSTIC on the live record, no model change. Three questions:
%  (A) RV2.5/I2: the 10-year's neutral-rate leg -- a res_AU_IBAR impulse in R0 and MCE, the 10-year gap printed in both.
%  (B) RV3.4: the imported-fuel arm (AU_P_FUEL_USD_L +10 % held 8 q, then 0.9 a quarter; rule and FX ENDOGENOUS, unlike the comparator's
%      held arm) -- consumption decomposed by SP.T1's machinery in R0 and MCE.
%  (C) RV3.6: government consumption +1 % of GDP held (res_AU_G = d at Q1, then au_ecm_pac_g*d each quarter, an approximation of the
%      comparator's G-pin) -- consumption decomposed in R0 and MCE.
% Token 'RV3 TIER0: DONE'.
root = fileparts(fileparts(fileparts(fileparts(fileparts(fileparts(mfilename('fullpath')))))));
addpath(fullfile(root, 'auspac')); addpath(auspac_paths('dynare')); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
R = fullfile(root, 'auspac');
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod');
p('RV3 TIER0 | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
T = 200; W = 160;
NM = {'AU_HH_COR','AU_HH_TARGET','AU_HH_OCOR_L','AU_HH_YPOT','AU_PV_YH','AU_I_GAP','AU_PI_GAP','AU_TAU_PAYG_GAP','AU_WEALTH_GAP', ...
      'AU_Y_GAP','AU_WT_H_REAL_GAP','AU_DSR_GAP','AU_DEP_INC_GAP','AU_TR_H_REAL_GAP','AU_YER','AU_YSTAR_L','AU_I10Y_GAP','AU_IBAR'};
t = (1:T)';
Lp = 10*ones(T,1); Lp(9:end) = 10*0.9.^(t(9:end)-8); fuel = Lp - [0; Lp(1:end-1)];
dG = 0.043790006;
% ---------------- R0
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P = param_struct(); gpath = [dG; P.au_ecm_pac_g*dG*ones(T-1,1)];
ARMS = {'res_AU_IBAR', [0.25; zeros(T-1,1)], 'A: AU_IBAR +100 bp (annualised) impulse';
        'res_AU_P_FUEL_USD_L', fuel, 'B: imported fuel +10 % held 8 q';
        'res_AU_G', gpath, 'C: government consumption +1 % of GDP held'};
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
s0 = auspac_simul_bw(initB, T, innov0B);
g = @(s, v) s{v}.data(end-T-1:end);
B0 = struct(); for k = 1:numel(NM), B0.(NM{k}) = g(s0, NM{k}); end
for a = 1:size(ARMS, 1)
    X = innov0B.data; j = find(strcmp(exonB, ARMS{a,1}), 1); assert(~isempty(j), 'rv3: %s not exogenous', ARMS{a,1}); X(1:T, j) = X(1:T, j) + ARMS{a,2};
    s1 = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB));
    B1 = struct(); for k = 1:numel(NM), B1.(NM{k}) = g(s1, NM{k}); end
    p('\n######## R0 %s\n', ARMS{a,3});
    if a == 1
        d10 = 4*(B1.AU_I10Y_GAP - B0.AU_I10Y_GAP); dib = 4*(B1.AU_IBAR - B0.AU_IBAR);
        p('R0 10-year gap pp ann Q1 %+.4f Q2 %+.4f Q4 %+.4f Q8 %+.4f | AU_IBAR pp ann Q1 %+.4f Q4 %+.4f\n', d10(3), d10(4), d10(6), d10(10), dib(3), dib(6));
    else
        decompose(['R0 ' ARMS{a,3}], B1, B0, P, [], [], T, W, p);
    end
end
% ---------------- MCE
S0 = pf_exhibit_setup(T);
P = param_struct();
mlP = S0.mlP; b0 = S0.fullb; b0.guess = S0.ooT0.endo_simul;
[oo0, d0] = pf_solve_auspac(T, S0.a, b0);
p('\nMCE no-shock: converged %d relres %.3e\n', d0.ok, d0.relres);
en = cellstr(M_.endo_names); cols = [max(mlP-1, 1), mlP + (0:T)];
gp = @(oo, v) oo.endo_simul(find(strcmp(en, v), 1), cols)';
M0 = struct(); for k = 1:numel(NM), M0.(NM{k}) = gp(oo0, NM{k}); end
pe0 = gp(oo0, 'PE_MCE_AU_HH_COR');
for a = 1:size(ARMS, 1)
    aa = S0.a; aa.ishk = find(ismember(S0.xnames, ARMS(a,1))); assert(numel(aa.ishk) == 1 && S0.a.x2p(aa.ishk) > 0, 'rv3: PF exo %s not mapped', ARMS{a,1});
    sc = max(abs(ARMS{a,2})); aa.shock = sc; aa.shape = ARMS{a,2}/sc;
    b1 = S0.fullb; b1.shock = true; b1.guess = oo0.endo_simul;
    [oo1, d1] = pf_solve_auspac(T, aa, b1);
    p('\n######## MCE %s: converged %d relres %.3e\n', ARMS{a,3}, d1.ok, d1.relres);
    M1 = struct(); for k = 1:numel(NM), M1.(NM{k}) = gp(oo1, NM{k}); end
    if a == 1
        d10 = 4*(M1.AU_I10Y_GAP - M0.AU_I10Y_GAP); dib = 4*(M1.AU_IBAR - M0.AU_IBAR);
        p('MCE 10-year gap pp ann Q1 %+.4f Q2 %+.4f Q4 %+.4f Q8 %+.4f | AU_IBAR pp ann Q1 %+.4f Q4 %+.4f\n', d10(3), d10(4), d10(6), d10(10), dib(3), dib(6));
    else
        decompose(['MCE ' ARMS{a,3}], M1, M0, P, gp(oo1, 'PE_MCE_AU_HH_COR'), pe0, T, W, p);
    end
end
p('\nRV3 TIER0: DONE\n');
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
p('\n=== %s: consumption 100*dlog C peak %+.4f @Q%d; C1 identity max |resid| %s ===\n', ...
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
