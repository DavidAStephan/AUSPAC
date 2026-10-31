function bc2v_tier0(out)
% bc2v_tier0 -- Programme BC, R393 follow-up (principal 2026-10-31: "look at ways to speed up the ECM term? covid dummies, linear trends,
% etc."). DATA TIER 0, no model change; pre-registered in PREREG_BC2V.md (variants V0-V9 and the selection rule). Token 'BC2V TIER0: DONE'.
R = '/Users/davidstephan/Documents/AUSPAC/auspac'; addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
addpath(R); cd(fullfile(R, 'blocks'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
db = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
need = {'AU_DLN_PH','AU_Y_GAP','AU_I_GAP','AU_PI_GAP','AU_HD_GAP','AU_PI_AU_RENT','AU_PIBAR','AU_PQ','AU_I_LH','AU_TAU_STAMP_GAP'};
for i = 1:numel(need), assert(ismember(need{i}, db.name), 'bc2v: %s not in dbase_updated', need{i}); end
dl = 0.00718; N = numel(db.AU_PQ.data); d1 = db.dates(1);
T = auspac_cut(readtable(fullfile('..', '..', 'data', 'house_price_q.csv')), 'house_price_q.csv');
hq = year(datetime(T.date))*4 + floor((month(datetime(T.date))-1)/3); hv = log(T.ph_spliced(:));
tk = sscanf(char(d1), '%dQ%d'); t0 = tk(1)*4 + tk(2) - 1; pa = nan(N,1);
for t = 1:N, j = find(hq == t0 + t - 1, 1); if ~isempty(j), pa(t) = hv(j); end, end
% the 40q trailing average needs house prices before dbase start: build the full real series on the csv's own dates
lpq = log(db.AU_PQ.data); ph = pa - lpq;
rent = db.AU_PI_AU_RENT.data; f = find(isfinite(rent), 1); lr = nan(N,1); lr(f) = 0; for t = f+1:N, lr(t) = lr(t-1) + rent(t)/100; end
rr_ = lr - lpq; ix = (1:N)'; okr = isfinite(rr_); bR = [ones(sum(okr),1) ix(okr)] \ rr_(okr); g = 4*bR(2);
ilh = db.AU_I_LH.data; pib = db.AU_PIBAR.data;
uc1 = 4*(ilh - pib)/100 + 4*dl - g; luc = log(uc1);
dph = [NaN; diff(ph)]; g40 = nan(N,1); for t = 41:N, w = dph(t-39:t); if all(isfinite(w)), g40(t) = 4*mean(w); end, end
uc9 = 4*(ilh - pib)/100 + 4*dl - g40; fl9 = uc9 < 0.005; uc9(fl9 & isfinite(uc9)) = 0.005; luc9 = log(uc9);
z = ph - rr_ + luc; z9 = ph - rr_ + luc9;
okp = find(isfinite(db.AU_DLN_PH.data) & isfinite(z));
rng = max(db.dates(okp(1)) + 4, dates('1995Q1')):db.dates(okp(end)); NR = numel(db.AU_PQ(rng).data);
k0 = find(db.dates == rng(1)); K = (k0:k0+NR-1)'; s = rng.strings; s = string(s(:));
yr = str2double(extractBefore(s, 'Q')); qq = str2double(extractAfter(s, 'Q'));
cov = (yr == 2020 | yr == 2021); D = zeros(NR, 8); ci = find(cov); for j = 1:numel(ci), D(ci(j), j) = 1; end
tt = (K - 1 - K(1) + 1);                                          % trend at t-1, quarters since start
brk = @(yb) min(tt, find(yr == yb & qq == 1, 1));                 % broken trend: rises until the break quarter, flat after
lg = @(x) x(K-1); Ld = @(sname, k) db.(sname)(rng - k).data;
p('BC2V TIER0 (data) | %s | %s..%s, n %d | U1 uc: F5 mortgage - PIBAR + delta_h - real-rent drift %.4f/yr\n', char(datetime('now','Format','yyyy-MM-dd HH:mm')), char(rng(1)), char(rng(end)), NR, g);
p('V9 extrapolative g: 40q trailing real house-price growth, uc floored at 0.5%% in %d of %d sample quarters\n\n', sum(fl9(K-1) & isfinite(uc9(K-1))), NR);
SR = [ones(NR,1), Ld('AU_DLN_PH',1), Ld('AU_Y_GAP',1), (Ld('AU_I_GAP',1) - Ld('AU_PI_GAP',1))/100];
HD = Ld('AU_HD_GAP',1); ST = Ld('AU_TAU_STAMP_GAP',1);
% each variant: EC block (first column = the loading called lambda), extra block, gap series builder
V = {
 'V0 base',                    [lg(z)],                 [],          @(b) lg(z);
 'V1 + COVID dummies',         [lg(z)],                 D,           @(b) lg(z);
 'V2 + linear trend',          [lg(z) tt],              [],          @(b) lg(z) + b(2)/b(1)*tt;
 'V3 + trend + COVID',         [lg(z) tt],              D,           @(b) lg(z) + b(2)/b(1)*tt;
 'V4 broken trend @2004Q1',    [lg(z) brk(2004)],       [],          @(b) lg(z) + b(2)/b(1)*brk(2004);
 'V6 free uc loading',         [lg(ph - rr_) lg(luc)],  [],          @(b) lg(ph - rr_) + b(2)/b(1)*lg(luc);
 'V7 free uc + trend',         [lg(ph - rr_) lg(luc) tt], [],        @(b) lg(ph - rr_) + b(2)/b(1)*lg(luc) + b(3)/b(1)*tt;
 'V8 + stamp duty',            [lg(z)],                 ST,          @(b) lg(z);
 'V9 extrapolative g',         [lg(z9)],                [],          @(b) lg(z9)};
for h = 0:1
    p('================ %s ================\n', ternary(h, 'E1h (with HD_GAP(-1))', 'E1 (no HD_GAP)'));
    p('%-26s %9s %7s %7s %7s %9s %8s  %s\n', 'variant', 'lambda', 't full', 't exCV', 'halfq', 'BIC', 'ADF gap', 'other');
    for v = 1:size(V,1)
        row(V(v,:), h);
    end
    % V5 searched break (on this flavour)
    best = Inf; yb = NaN;
    for y = 1998:2016
        X = [SR, lg(z), brk(y)]; if h, X = [X HD]; end %#ok<AGROW>
        [~, ~, ~, bic] = fit(Ld('AU_DLN_PH',0), X, true(NR,1)); if bic < best, best = bic; yb = y; end
    end
    row({sprintf('V5 broken trend @%dQ1 (srch)', yb), [lg(z) brk(yb)], [], @(b) lg(z) + b(2)/b(1)*brk(yb)}, h);
    p('\n');
end
p('BC2V TIER0: DONE\n');

    function row(v, h)
        EC = v{2}; EX = v{3}; X = [SR, EC, EX]; if h, X = [X HD]; end
        Y = Ld('AU_DLN_PH', 0); ne = size(EC, 2); j0 = size(SR, 2) + 1;
        [b, tn, ~, bic, n, VV] = fit(Y, X, true(NR,1));
        Xe = [SR, EC]; if h, Xe = [Xe HD]; end                                % ex-COVID: dummies dropped, quarters dropped
        [be, te] = fit(Y, Xe, ~cov);
        lam = b(j0); gap = v{4}(b(j0:j0+ne-1)); ok = isfinite(gap);
        withtrend = any(strcmp(v{1}(1:2), {'V2','V3','V7'}));
        a = adf(gap(ok), 4, false);
        oth = '';
        if ne >= 2 && any(strcmp(v{1}(1:2), {'V2','V3','V4','V5'})), oth = sprintf('anchor drift %+.2f %%/yr (t %.2f) to the break/end', -400*b(j0+1)/lam, tn(j0+1)); end
        if any(strcmp(v{1}(1:2), {'V6','V7'})), w = b(j0+1) - b(j0); sw = sqrt(VV(j0,j0) + VV(j0+1,j0+1) - 2*VV(j0,j0+1)); oth = sprintf('implied uc loading b %+.2f (theory +1; t of b=1 restriction %.2f)', b(j0+1)/lam, w/sw); end
        if strcmp(v{1}(1:2), 'V7'), oth = sprintf('%s; drift %+.2f %%/yr', oth, -400*b(j0+2)/lam); end
        if strcmp(v{1}(1:2), 'V8'), oth = sprintf('stamp %+.4f (t %.2f)', b(end - h), tn(end - h)); end
        if h, oth = sprintf('%s | HD %+.2f (t %.2f)', oth, b(end), tn(end)); end
        p('%-26s n %3d %+9.4f %7.2f %7.2f %7.1f %9.2f %8.2f  %s\n', v{1}, n, lam, tn(j0), te(j0), log(0.5)/log(1+lam), bic, a, oth);
        if withtrend, p('%26s ADF on the de-drifted gap (5%% -2.89; a free trend would be -3.45)\n', ''); end
    end
end

function [b, tnw, r, bic, n, V] = fit(Y, X, m)
kk = m & isfinite(Y) & all(isfinite(X), 2); Y = Y(kk); X = X(kk, :); X = X(:, any(X ~= 0, 1));
n = numel(Y); kp = size(X, 2); b = X \ Y; r = Y - X*b; Q = inv(X'*X);
S = (X.*r)'*(X.*r); for l = 1:4, w = 1 - l/5; G = (X(l+1:end,:).*r(l+1:end))'*(X(1:end-l,:).*r(1:end-l)); S = S + w*(G + G'); end
V = Q*S*Q*n/(n-kp); tnw = b./sqrt(diag(V)); bic = n*log(r'*r/n) + kp*log(n);
end

function s = adf(x, L, ~)
x = x(:); dx = diff(x); n = numel(dx); Y = dx(L+1:n); X = [ones(n-L,1) x(L+1:n)];
for l = 1:L, X = [X dx(L+1-l:n-l)]; end %#ok<AGROW>
b = X \ Y; r = Y - X*b; s2 = (r'*r)/(numel(Y) - size(X,2)); se = sqrt(s2*diag(inv(X'*X))); s = b(2)/se(2);
end

function o = ternary(c, a, b)
if c, o = a; else, o = b; end
end
