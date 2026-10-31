function bc2u_tier0(out)
% bc2u_tier0 -- Programme BC, R393 (principal 2026-10-31: "the long-run asset price relationship should be house price = rent/usercost").
% DATA TIER 0, no model change; pre-registered in PREREG_BC2U.md. Long run log P - log R + log uc = const; house prices error-correct to it.
% Token 'BC2U TIER0: DONE'.
R = '/Users/davidstephan/Documents/AUSPAC/auspac'; addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
addpath(R); cd(fullfile(R, 'blocks'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
db = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
need = {'AU_DLN_PH','AU_PH_GAP','AU_PH_EQ','AU_Y_GAP','AU_I_GAP','AU_PI_GAP','AU_HD_GAP','AU_PI_AU_RENT','AU_PIBAR','AU_PQ','AU_I_LH'};
for i = 1:numel(need), assert(ismember(need{i}, db.name), 'bc2u: %s not in dbase_updated', need{i}); end
dl = 0.00718;   % au_delta_h, compiled (model_facts.py au_delta_h, 2026-10-31)
N = numel(db.AU_PQ.data); d1 = db.dates(1);
% house price exactly as dwelling.m (date join, log, less log CPI), WITHOUT its de-trend
T = auspac_cut(readtable(fullfile('..', '..', 'data', 'house_price_q.csv')), 'house_price_q.csv');
hq = year(datetime(T.date))*4 + floor((month(datetime(T.date))-1)/3); hv = log(T.ph_spliced(:));
tk = sscanf(char(d1), '%dQ%d'); t0 = tk(1)*4 + tk(2) - 1; pa = nan(N,1);
for t = 1:N, j = find(hq == t0 + t - 1, 1); if ~isempty(j), pa(t) = hv(j); end, end
assert(sum(isfinite(pa)) > 100, 'bc2u: house-price join matched only %d quarters', sum(isfinite(pa)));
lpq = log(db.AU_PQ.data); ph = pa - lpq;
rent = db.AU_PI_AU_RENT.data; f = find(isfinite(rent), 1); lr = nan(N,1); lr(f) = 0; for t = f+1:N, lr(t) = lr(t-1) + rent(t)/100; end
rr_ = lr - lpq;
okr = isfinite(rr_); ix = (1:N)'; bR = [ones(sum(okr),1) ix(okr)] \ rr_(okr); g = 4*bR(2);          % real-rent drift, annual fraction
yy = [nan(4,1); (lpq(5:end) - lpq(1:end-4))*100];                                                   % year-ended CPI, %
ilh = db.AU_I_LH.data; pib = db.AU_PIBAR.data;
U = {'U1 pie=PIBAR, g=rent drift', 4*(ilh - pib)/100 + 4*dl - g; 'U2 pie=PIBAR, g=0', 4*(ilh - pib)/100 + 4*dl; ...
     'U3 pie=y/y CPI, g=rent drift', (4*ilh - yy)/100 + 4*dl - g};
okp = find(isfinite(db.AU_DLN_PH.data) & isfinite(ph) & isfinite(rr_) & isfinite(U{1,2}));
rng = max(db.dates(okp(1)) + 4, dates('1995Q1')):db.dates(okp(end)); NR = numel(db.AU_PQ(rng).data);   % numel(dates range) is 1
k0 = find(db.dates == rng(1)); K = (k0:k0+NR-1)'; yr = str2double(extractBefore(string(rng.strings), 'Q')); yr = yr(:);
p('BC2U TIER0 (data) | %s | %s..%s, n %d | delta_h %.5f/q, real-rent drift g %.4f /yr\n', char(datetime('now','Format','yyyy-MM-dd HH:mm')), char(rng(1)), char(rng(end)), NR, dl, g);
p('mortgage rate %% p.a.: %.2f..%.2f; PIBAR %% p.a.: %.2f..%.2f\n', min(4*ilh(K)), max(4*ilh(K)), min(4*pib(K)), max(4*pib(K)));
v = @(x) x(K); lg = @(x) x(K-1);
Ld = @(s, k) s(rng - k).data;
for u = 1:size(U, 1)
    uc = U{u,2}; bad = uc <= 0.002; luc = log(max(uc, 0.002)); luc(bad) = NaN;
    p('\n######## %s | uc %% p.a. min %.2f max %.2f mean %.2f | quarters dropped (uc<=0.2%%): %d ########\n', U{u,1}, 100*min(uc(K)), 100*max(uc(K)), 100*mean(uc(K),'omitnan'), sum(bad(K)));
    z = ph - rr_ + luc;
    % LR1 levels
    X = [ones(NR,1) v(rr_) v(luc)]; Y = v(ph); kk = all(isfinite([X Y]), 2);
    [b, tn, ~, r] = ols(Y(kk), X(kk,:));
    se = b./tn;
    p('LR1 levels ph = c + a r + b log uc: a %+.3f (t_NW vs +1 %+.2f)  b %+.3f (t_NW vs -1 %+.2f) | EG ADF(4) on resid %.2f (5%% ~ -3.74)\n', b(2), (b(2)-1)/se(2), b(3), (b(3)+1)/se(3), adf(r, 4));
    zz = v(z); p('LR2 imposed z = ph - r + log uc: mean %+.3f sd %.3f | ADF(4) %.2f (5%% ~ -2.89)\n', mean(zz,'omitnan'), std(zz,'omitnan'), adf(zz(isfinite(zz)), 4));
    sr = {'const', ones(NR,1); 'DLN_PH(-1)', Ld(db.AU_DLN_PH,1); 'Y_GAP(-1)', Ld(db.AU_Y_GAP,1); 'rr(-1)', (Ld(db.AU_I_GAP,1) - Ld(db.AU_PI_GAP,1))/100};
    M = {'E0 live regressors', [sr; {'PH_GAP(-1)', Ld(db.AU_PH_GAP,1); 'PH_EQ(-1)', Ld(db.AU_PH_EQ,1); 'HD_GAP(-1)', Ld(db.AU_HD_GAP,1)}]; ...
         'E1 z(-1)', [sr; {'z(-1)', lg(z)}]; 'E1h z(-1) + HD_GAP(-1)', [sr; {'z(-1)', lg(z); 'HD_GAP(-1)', Ld(db.AU_HD_GAP,1)}]; ...
         'E2 unrestricted levels', [sr; {'ph(-1)', lg(ph); 'r(-1)', lg(rr_); 'log uc(-1)', lg(luc)}]};
    for cs = {{'full', true(NR,1)}, {'ex-2020-21', ~(yr == 2020 | yr == 2021)}}
        m = cs{1}{2}; p('  -- %s (y = AU_DLN_PH) --\n', cs{1}{1});
        Yd = Ld(db.AU_DLN_PH, 0);
        % E0 must be scored on the same quarters as the others: common sample = finite in every model
        cm = m & isfinite(Yd); for q = 1:size(M,1), cm = cm & all(isfinite(cell2mat(M{q,2}(:,2)')), 2); end
        for q = 1:size(M, 1)
            X = cell2mat(M{q,2}(:,2)'); nm = M{q,2}(:,1);
            [b, tn, tO, r, V] = ols(Yd(cm), X(cm,:)); n = sum(cm); kp = numel(b);
            p('    %-24s n %3d  BIC %9.3f |', M{q,1}, n, n*log(r'*r/n) + kp*log(n));
            for j = 5:kp, p(' %s %+.4f (t_NW %.2f)', nm{j}, b(j), tn(j)); end
            if q == 4
                a = -b(6)/b(5); bb = -b(7)/b(5);
                Rm = [0 0 0 0 1 1 0; 0 0 0 0 -1 0 1]; w = Rm*b; W = w'*((Rm*V*Rm') \ w);   % a=1 <=> b_r = -b_ph; b=-1 <=> b_uc = b_ph
                p(' | implied a %+.3f, b %+.3f; Wald(a=1,b=-1) chi2(2) %.2f (5%% 5.99)', a, bb, W);
            end
            p('\n');
        end
    end
end
p('\nBC2U TIER0: DONE\n');
end

function [b, tnw, tols, r, V] = ols(Y, X)
n = numel(Y); kp = size(X, 2); b = X \ Y; r = Y - X*b; Q = inv(X'*X);
S = (X.*r)'*(X.*r); for l = 1:4, w = 1 - l/5; G = (X(l+1:end,:).*r(l+1:end))'*(X(1:end-l,:).*r(1:end-l)); S = S + w*(G + G'); end
V = Q*S*Q*n/(n-kp); tnw = b./sqrt(diag(V)); tols = b./sqrt(diag(Q)*(r'*r)/(n-kp));
end

function s = adf(x, L)
x = x(:); dx = diff(x); n = numel(dx); Y = dx(L+1:n); X = [ones(n-L,1) x(L+1:n)];
for l = 1:L, X = [X dx(L+1-l:n-l)]; end %#ok<AGROW>
b = X \ Y; r = Y - X*b; s2 = (r'*r)/(numel(Y) - size(X,2)); se = sqrt(s2*diag(inv(X'*X))); s = b(2)/se(2);
end
