function sp_k2_t0(out, K)
% sp_k2_t0 -- ROW SP.K2 Tier 0 (PREREG_SP_K2.md; no model change): the business-investment target's scale. Called by sp_k_pacnls (K0b) with
% its data struct K (the K0b h grid's expectation histories, the host's series, the samples). Adds the non-mining cyclical output to the
% record's target: K2a the actual VA gap (AU_YHAT_NM_DEM(-1)/w_qn_nm), K2b the gap state YHAT_NM(-1), both at unit elasticity and re-centred;
% K2c the elasticity free (gamma = EC*phi, linear given EC). Token 'SP_K2 T0: DONE'.
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:}); L = K.L; ok = K.ok0; T = sum(ok);
qa = L(K.YD, 1)/K.wq; qb = L(K.YHAT_NM, 1);
qa = qa - mean(qa(ok)); qb = qb - mean(qb(ok));
p('SP_K2 T0 | %s | sample %s..%s (T %d) | sd q-hat: K2a %.5f, K2b %.5f, corr %.3f\n', char(datetime('now','Format','yyyy-MM-dd HH:mm')), ...
  K.q{find(ok,1)}, K.q{find(ok,1,'last')}, T, std(qa(ok)), std(qb(ok)), corr(qa(ok), qb(ok)));
nE = numel(K.EC); nL = numel(K.L1);
for xcv = [true false]
    D = zeros(K.n, 0); lab = 'FULL SAMPLE';
    if xcv, ixc = find(K.cov & ok); D = zeros(K.n, numel(ixc)); for k = 1:numel(ixc), D(ixc(k), k) = 1; end, lab = 'EX-2020Q1-2021Q4 (PRIMARY)'; end
    p('\n=== %s\n', lab);
    V = {'record target', zeros(K.n,1), false; 'K2a + VA gap (unit)', qa, false; 'K2b + YHAT_NM (unit)', qb, false; 'K2c + VA gap (free phi)', qa, true};
    for v = 1:size(V,1)
        S = nan(nE, nL);
        for i = 1:nE, for j = 1:nL
            [y, Z] = spec(K, i, j, V{v,2}, V{v,3}, D); b = Z(ok,:)\y(ok); e = y(ok) - Z(ok,:)*b; S(i,j) = e'*e;
        end, end
        [smin, kk] = min(S(:)); [im, jm] = ind2sub(size(S), kk); lr = T*log(S/smin);
        [y, Z, nm] = spec(K, im, jm, V{v,2}, V{v,3}, D); [b, se] = ols(y(ok), Z(ok,:));
        kpar = size(Z,2) + 2; bic = T*log(smin/T) + kpar*log(T);
        ci = K.EC(min(lr, [], 2) <= 3.84); ciL = K.L1(min(lr, [], 1) <= 3.84);
        p('%-26s OPTIMUM EC %.3f L1 %+.2f | BIC %8.2f | EC 95%% %.3f..%.3f%s | L1 95%% %+.2f..%+.2f%s | record point LR %.2f\n', V{v,1}, K.EC(im), K.L1(jm), bic, ...
          min(ci), max(ci), edge(ci, K.EC), min(ciL), max(ciL), edge(ciL, K.L1), lr(K.i0, K.j0));
        for c = 1:numel(nm), p('      %-8s %+9.4f (se %.4f, t %+6.2f)', nm{c}, b(c), se(c), b(c)/se(c)); if strcmp(nm{c}, 'gamma'), ...
            p(' -> phi = gamma/EC %+.3f (se %.3f; t vs 0 %+.2f, t vs 1 %+.2f)', b(c)/K.EC(im), se(c)/K.EC(im), b(c)/se(c), (b(c)/K.EC(im) - 1)/(se(c)/K.EC(im))); end, p('\n'); end
    end
end
p('\nSP_K2 T0: DONE\n'); fclose(fid); type(out);
end

function [y, Z, nm] = spec(K, i, j, qv, free, D)
gap = K.gap; if ~free, gap = gap + qv; end
y = K.dl - K.Ecache{i, j, 1} - K.EC(i)*gap - K.L1(j)*K.lag1;
Z = [K.lag2 K.Xy K.Xk]; nm = {'L2', 'ay', 'ak'};
if free, Z = [Z K.EC(i)*0 + qv]; nm = [nm {'gamma'}]; end
Z = [Z D];
end

function s = edge(ci, g)
s = ''; if isempty(ci), s = ' (EMPTY)'; elseif any(ci == g(1)) || any(ci == g(end)), s = ' (edge)'; end
end

function [b, se] = ols(y, X)
b = X\y; e = y - X*b; T = numel(y); k = size(X,2); se = sqrt(diag((e'*e/(T-k))*inv(X'*X)));
end
