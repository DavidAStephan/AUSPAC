function sp_l2_t0(out)
% sp_l2_t0 -- ROW SP.L2 Tier 0 (PREREG_SP_L2.md): the dwelling target's composition on the live record, h from the L0 grid (the legs do not
% enter h). Forms A record, B legs free, C O + HAT, D O + HAT + legs free, E record + output scale, F record + income scale. Token 'SP_L2 T0: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ oo_ options_ %#ok<GVMIS,NUSED>
R = fullfile(fileparts(mfilename('fullpath')), '..', '..', '..', '..', '..', 'auspac');
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'model')); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system(['git hash-object ' fullfile(R, 'model', 'consumption_joint.mod')]);
p('SP_L2 T0 | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now','Format','yyyy-MM-dd HH:mm')));
HS = load(fullfile(fileparts(mfilename('fullpath')), '..', 'evidence', 'sp_l', 'sp_l0_pacnls_H.mat')); H = HS.H; EC = HS.EC; L1 = HS.L1; hn = HS.hn;
P0 = M_.params; pv = @(n) P0(strcmp(M_.param_names, n)); init = get_init();
[tf, ix] = ismember(hn, M_.param_names); assert(all(tf)); isgn = strcmp(hn, 'pac_ih_component1_pac_growth_neutrality_correction');
ec0 = pv('au_ecm_pac_ih'); l10 = pv('au_ih_pac_L1'); i0 = find(abs(EC - ec0) < 1e-12, 1); j0 = find(abs(L1 - l10) < 1e-12, 1);
dh = max(abs(P0(ix) - H(:, i0, j0))); p('grid check (h at the record point (%.3f, %.2f) vs the joint) %.2e\n', ec0, l10, dh); assert(dh < 1e-9);
q = init.dates.strings; q = q(:); n = numel(q); L = @(x, k) [nan(k,size(x,2)); x(1:end-k,:)]; g = @(nm) init.(nm).data;
lib = log(g('AU_IH')); O = g('AU_IH_O'); TG = g('AU_IH_TARGET'); HAT = g('AU_IH_HAT');
dl = [nan; diff(lib)] - pv('au_ih_pop')*[nan; diff(g('AU_POP_L'))] - pv('au_ih_ygap_sr')*[nan; diff(g('AU_Y_GAP'))];
lag1 = L([nan; diff(lib)], 1); docv = L(O,1) - L(O,2); cg = L(g('AU_DLN_PH'), 1); hatw = pv('au_ih_hat_w');
% the four legs as they enter TARGET(t) (each at t-1), signed so that TARGET = O + sum(a_k * leg_k)
LG = [L(g('AU_UC_H_GAP'),1), L(g('AU_HD_GAP'),1), L(g('AU_PH_GAP'),1), -L((g('AU_P_IH_L') - g('AU_P_C_L'))/100, 1)];
an = [pv('au_ih_uc'), pv('a_ih_hd_w'), pv('au_ih_ph'), pv('au_ih_pnew')]; ln = {'uc (user cost)', 'hd (dwellings/head)', 'ph (house price)', 'pnew (rel. new price)'};
dct = TG - O - LG*an'; ct = std(dct, 'omitnan'); p('C-T (Addendum A): AU_IH_TARGET - O - legs = a constant %+.5f (sd %.2e -> %s); every form carries a free constant\n', mean(dct, 'omitnan'), ct, string(ct < 1e-9));
cov = ismember(q, {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'});
SY = L(log(g('AU_YER')) - g('AU_ELS_L'), 1); SI = L(log(g('AU_HH_DIR')) - g('AU_ELS_L'), 1);
Eg = nan(n, numel(EC), numel(L1));
for i = 1:numel(EC), for j = 1:numel(L1)
    if any(~isfinite(H(:, i, j))), continue, end
    M_.params = P0; M_.params(ix) = H(:, i, j); d = equation.evaluate(init, {'pe_ih_o', 'pe_ih_hat'});
    Eg(:, i, j) = d.pe_ih_o.data + H(isgn, i, j)*docv + hatw*d.pe_ih_hat.data;
end, end
M_.params = P0;
ok0 = all(isfinite([dl lag1 cg L(TG,1) L(HAT,1) L(LG,1) L(SY,1) L(SI,1) Eg(:, i0, j0)]), 2); T = sum(ok0); tt = (1:n)';
for s = {'S_Y = ln YER - ELS_L', SY; 'S_I = ln HH_DIR - ELS_L', SI}'
    x = s{2}; b = [ones(T,1) tt(ok0)]\x(ok0); p('scale object %s: history drift %+.4f pp/q (mean %+.4f)\n', s{1}, 100*b(2), mean(x(ok0)));
end
SY = SY - mean(SY(ok0)); SI = SI - mean(SI(ok0));
p('sample %s..%s (T %d); a_y held at %.4f (R261); a_c free\n', q{find(ok0,1)}, q{find(ok0,1,'last')}, T, pv('au_ih_ygap_sr'));
% each form: the EC-gap object (lagged 1 in the host) and the extra linear regressors that are multiplied by EC (target legs, lagged 1)
F = {'A  record target', L(TG,1), zeros(n,0), {};
     'B  O + the four legs FREE', L(O,1), L(LG,1), ln;
     'C  O + HAT (the ECB-BASE PAC structure)', L(O + hatw*HAT,1), zeros(n,0), {};
     'D  O + HAT + the four legs FREE', L(O + hatw*HAT,1), L(LG,1), ln;
     'E  record + phi*S_Y (output scale)', L(TG,1), L(SY,1), {'phi_Y'};
     'F  record + phi*S_I (income scale)', L(TG,1), L(SI,1), {'phi_I'}};
for xcv = [true false]
    D = zeros(n, 0); lab = 'FULL SAMPLE';
    if xcv, ixc = find(cov & ok0); D = zeros(n, numel(ixc)); for k = 1:numel(ixc), D(ixc(k), k) = 1; end, lab = 'EX-2020Q1-2021Q4 (PRIMARY)'; end
    p('\n=== %s\n', lab);
    for f = 1:size(F, 1)
        tg = F{f, 2}; X = F{f, 3}; gap = tg - L(lib, 1); S = nan(numel(EC), numel(L1));
        for i = 1:numel(EC), for j = 1:numel(L1)
            if any(~isfinite(Eg(ok0, i, j))), continue, end
            y = dl - Eg(:, i, j) - EC(i)*gap - L1(j)*lag1; Z = [X cg ones(n,1) D]; b = Z(ok0,:)\y(ok0); e = y(ok0) - Z(ok0,:)*b; S(i, j) = e'*e;
        end, end
        [smin, k] = min(S(:)); [im, jm] = ind2sub(size(S), k); lr = T*log(S/smin); ci = EC(min(lr, [], 2) <= 3.84); ciL = L1(min(lr, [], 1) <= 3.84);
        y = dl - Eg(:, im, jm) - EC(im)*gap - L1(jm)*lag1; [b, se, e] = ols(y(ok0), [X(ok0,:) cg(ok0) ones(T,1) D(ok0,:)]); kx = size(X, 2);
        bic = T*log(e'*e/T) + (kx + 2 + size(D,2) + 2)*log(T);
        p('%-44s optimum EC %.3f L1 %+.2f | EC 95%% %.3f..%.3f | L1 %+.2f..%+.2f | a_c %+.3f (t %+.2f) | const/EC %+.3f | BIC %.2f | LR at (0.05, 0.20) %.2f\n', F{f,1}, EC(im), L1(jm), min(ci), max(ci), min(ciL), max(ciL), b(kx+1), b(kx+1)/se(kx+1), b(kx+2)/EC(im), bic, lr(abs(EC-0.05)<1e-12, abs(L1-0.20)<1e-12));
        for r = 1:kx
            a = b(r)/EC(im); sa = se(r)/EC(im);
            if startsWith(F{f,4}{r}, 'phi'), anc = 1; else, anc = an(r); end
            p('      %-24s loading %+.4f (se %.4f; t vs 0 %+.2f; t vs %s %+.4f: %+.2f)\n', F{f,4}{r}, a, sa, a/sa, ternary(startsWith(F{f,4}{r}, 'phi'), 'unit', 'record'), anc, (a-anc)/sa);
        end
    end
end
p('\nSP_L2 T0: DONE\n'); fclose(fid); type(out);
end

function [b, se, e] = ols(y, X)
b = X\y; e = y - X*b; T = numel(y); k = size(X,2); se = sqrt(diag((e'*e/(T-k))*pinv(X'*X)));
end

function init = get_init()
evalc('[init, ~, ~, last] = auspac_baseline(40);'); %#ok<NASGU>
end

function r = ternary(c, a, b)
if c, r = a; else, r = b; end
end
