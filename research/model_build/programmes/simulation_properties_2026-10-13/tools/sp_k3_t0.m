function sp_k3_t0(out)
% sp_k3_t0 -- ROW SP.K3 Tier 0 (PREREG_SP_K3.md, Addendum A): do Australian corporate spreads help the non-mining business-investment host? A spread
% S (percent per quarter, gap) adds au_rkb_i10y*phi*S to the user-cost law (its own AR), which feeds the belief HAT and so the live target O + HAT;
% phi = the spread's weight relative to the government yield. Also a DIRECT form (S(-1) raw). Token 'SP_K3 T0: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
EV = fullfile(fileparts(mfilename('fullpath')), '..', 'evidence'); HS = load(fullfile(EV, 'sp_k', 'sp_k_pacnls_H.mat'));
R = '/Users/davidstephan/Documents/AUSPAC/auspac'; cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
P0 = M_.params; pv = @(n) P0(strcmp(M_.param_names, n)); init = get_init();
[tf, ix] = ismember(HS.hn, M_.param_names); assert(all(tf));
ec0 = pv('au_ecm_pac_binv'); l1 = pv('au_ib_nm_pac_L1'); EC = HS.EC; nE = numel(EC);
i0 = find(abs(EC - ec0) < 1e-9, 1); j0 = find(abs(HS.L1 - l1) < 1e-9, 1);
dh = max(abs(P0(ix) - HS.H(:, i0, j0, 1))); assert(dh < 1e-9, 'sp_k3_t0: the h grid does not belong to the live record (%.2e)', dh);
q = init.dates.strings; q = q(:); n = numel(q); L = @(x, k) [nan(k,size(x,2)); x(1:end-k,:)]; g = @(nm) init.(nm).data;
lib = log(g('AU_IB_NM')); dl = [nan; diff(lib)]; gap = L(g('AU_IB_NM_TARGET'), 1) - L(lib, 1); lag1 = L(dl, 1); lag2 = L(dl, 2);
O = g('AU_IB_NM_O'); docv = L(O,1) - L(O,2); isgn = strcmp(HS.hn, 'pac_binv_component1_pac_growth_neutrality_correction'); hatw = pv('au_binv_hat_w');
Eg = nan(n, nE);
for i = 1:nE
    M_.params = P0; M_.params(ix) = HS.H(:, i, j0, 1); d = equation.evaluate(init, {'pe_ibnm_o', 'pe_ibhat'}); hv = HS.H(:, i, j0, 1);
    Eg(:, i) = d.pe_ibnm_o.data + hv(isgn)*docv + hatw*d.pe_ibhat.data;
end
M_.params = P0;
cov = ismember(q, {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'});
DF = g('AU_HH_COR') + g('AU_IH') + g('AU_G') + g('AU_IG') + g('AU_X'); ddf = [nan; diff(log(DF))]; xdf = ddf - mean(ddf(isfinite(ddf) & ~cov));
% the spreads, aligned to the model's quarters; percent per quarter less the model's own 10-year yield (AU_I10Y_GAP is i10y/4 demeaned)
C = readtable(fullfile(EV, 'sp_k3', 'spreads_q.csv'), 'TextType', 'string'); [tfq, iq] = ismember(string(q), C.date);
col = @(nm) subsasgn(nan(n,1), substruct('()', {tfq}), C.(nm)(iq(tfq)));
I10 = g('AU_I10Y_GAP'); SS = {'SL  small-business variable rate - 10y', col('filrsbvrt_ann')/4 - I10; 'SLB large-business rate - 10y (to 2019Q3)', col('filrlbwav_ann')/4 - I10; 'SB  BBB 10y yield - 10y', col('ybbb10_ann')/4 - I10};
ki = pv('au_rkb_i10y'); ar = pv('au_rkb_ar_L1'); rho = pv('rho_ib_aux_w'); sig = pv('sigma_nm_w');
p('SP_K3 T0 | record EC %.4f L1 %.2f | grid check %.1e | user-cost chain: i10y loading %.4f, AR %.4f; belief rho %.4f, sigma %.4f, w_hat %.2f | %s\n', ec0, l1, dh, ki, ar, rho, sig, hatw, char(datetime('now','Format','yyyy-MM-dd HH:mm')));
base = all(isfinite([dl gap lag1 lag2 xdf Eg(:, i0)]), 2);
for s = 1:size(SS, 1)
    S = SS{s, 2}; okS = base & isfinite(S) & isfinite(L(S,1)) & isfinite(L(S,2)); S = S - mean(S(okS));
    f1 = find(isfinite(S), 1); dR = zeros(n,1); dH = zeros(n,1);
    for t = f1+1:n, if ~isfinite(S(t)), dR(t:end) = nan; dH(t:end) = nan; break, end, dR(t) = ki*S(t) + ar*dR(t-1); dH(t) = rho*dH(t-1) + (1-rho)*sig*dR(t-1); end
    dR(1:f1) = nan; dH(1:f1) = nan; XH = hatw*L(dH, 1); XD = L(S, 1); okS = okS & isfinite(XH);
    T = sum(okS); Sa = S(okS)*400; p('\n### %s | sample %s..%s (T %d) | spread (annual pp, demeaned) sd %.2f, min %+.2f, max %+.2f\n', SS{s,1}, q{find(okS,1)}, q{find(okS,1,'last')}, T, std(Sa), min(Sa), max(Sa));
    for xcv = [true false]
        D = zeros(n, 0); lab = 'full sample';
        if xcv, ixc = find(cov & okS); D = zeros(n, numel(ixc)); for k = 1:numel(ixc), D(ixc(k), k) = 1; end, lab = 'ex-2020/21 (PRIMARY)'; end
        for form = {'record (no spread)', []; 'phi through the user cost -> HAT -> target', XH; 'direct S(-1)', XD}'
            X = form{2}; Sx = nan(nE, 1);
            for i = 1:nE
                y = dl - Eg(:, i) - EC(i)*gap - l1*lag1; if isempty(X), Z = [lag2 xdf D]; elseif form{2}(1) == XH(1) || true, Z = [lag2 xdf D]; end
                if ~isempty(X), if strcmp(form{1}, 'direct S(-1)'), Z = [X lag2 xdf D]; else, Z = [EC(i)*X lag2 xdf D]; end, end
                b = Z(okS,:)\y(okS); e = y(okS) - Z(okS,:)*b; Sx(i) = e'*e;
            end
            [smin, im] = min(Sx); kx = ~isempty(X); bic = T*log(smin/T) + (kx + 2 + size(D,2) + 1)*log(T);
            y = dl - Eg(:, im) - EC(im)*gap - l1*lag1;
            if isempty(X), p('   %-22s %-44s EC opt %.3f | BIC %8.2f\n', lab, form{1}, EC(im), bic); continue, end
            if strcmp(form{1}, 'direct S(-1)'), Z = [X lag2 xdf D]; else, Z = [EC(im)*X lag2 xdf D]; end
            [b, se] = ols(y(okS), Z(okS,:));
            p('   %-22s %-44s EC opt %.3f | BIC %8.2f | coefficient %+.4f (se %.4f, t %+.2f)\n', lab, form{1}, EC(im), bic, b(1), se(1), b(1)/se(1));
        end
    end
end
p('\nSP_K3 T0: DONE\n'); fclose(fid); type(out);
end

function init = get_init()
evalc('[init, ~, ~, last] = auspac_baseline(40);'); %#ok<NASGU>
end

function [b, se] = ols(y, X)
b = X\y; e = y - X*b; T = numel(y); k = size(X,2); se = sqrt(diag((e'*e/(T-k))*pinv(X'*X)));
end
