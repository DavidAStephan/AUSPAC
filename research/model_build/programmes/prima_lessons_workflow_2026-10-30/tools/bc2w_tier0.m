function bc2w_tier0(out, startq)
if nargin < 2, startq = '1995Q1'; end   % '2004Q1' = the ABS RPPI-only sample (the BIS back-chain ends 2003Q3 + 2 lags)
% bc2w_tier0 -- principal 2026-10-31: "do we have lagged house price growth in the SR?" DATA TIER 0, no model change.
% The BC2U/BC2V anchor (U1 z = log real P - log real R + log uc) with HD_GAP: (a) the momentum coefficient(s) and the half-life of the
% LEVEL adjustment from the dominant root of the implied AR polynomial in log P (the ln0.5/ln(1+lambda) half-life of BC2U/V ignores
% momentum); (b) 1 to 4 lags of house-price growth. Token 'BC2W TIER0: DONE'.
R = '/Users/davidstephan/Documents/AUSPAC/auspac'; addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
addpath(R); cd(fullfile(R, 'blocks'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
db = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
dl = 0.00718; N = numel(db.AU_PQ.data); d1 = db.dates(1);
T = auspac_cut(readtable(fullfile('..', '..', 'data', 'house_price_q.csv')), 'house_price_q.csv');
hq = year(datetime(T.date))*4 + floor((month(datetime(T.date))-1)/3); hv = log(T.ph_spliced(:));
tk = sscanf(char(d1), '%dQ%d'); t0 = tk(1)*4 + tk(2) - 1; pa = nan(N,1);
for t = 1:N, j = find(hq == t0 + t - 1, 1); if ~isempty(j), pa(t) = hv(j); end, end
lpq = log(db.AU_PQ.data); ph = pa - lpq;
rent = db.AU_PI_AU_RENT.data; f = find(isfinite(rent), 1); lr = nan(N,1); lr(f) = 0; for t = f+1:N, lr(t) = lr(t-1) + rent(t)/100; end
rr_ = lr - lpq; ix = (1:N)'; okr = isfinite(rr_); bR = [ones(sum(okr),1) ix(okr)] \ rr_(okr); g = 4*bR(2);
luc = log(4*(db.AU_I_LH.data - db.AU_PIBAR.data)/100 + 4*dl - g); z = ph - rr_ + luc;
rng = dates(startq):db.dates(find(isfinite(db.AU_DLN_PH.data) & isfinite(z), 1, 'last')); NR = numel(db.AU_PQ(rng).data);
k0 = find(db.dates == rng(1)); K = (k0:k0+NR-1)'; s = string(rng.strings); yr = str2double(extractBefore(s(:), 'Q')); cov = (yr == 2020 | yr == 2021);
Ld = @(nm, k) db.(nm)(rng - k).data; Y = Ld('AU_DLN_PH', 0);
p('BC2W TIER0 (data) | %s | %s..%s, n %d | anchor U1, with HD_GAP(-1)\n', char(datetime('now','Format','yyyy-MM-dd HH:mm')), char(rng(1)), char(rng(end)), NR);
p('%-10s %-34s %9s %7s %7s %10s %10s %9s\n', 'lags', 'momentum coefs (t_NW)', 'lambda', 't', 't exCV', 'half(1+l)', 'half root', 'BIC');
for nl = 1:4
    MOM = zeros(NR, nl); for l = 1:nl, MOM(:, l) = Ld('AU_DLN_PH', l); end
    X = [ones(NR,1) MOM Ld('AU_Y_GAP',1) (Ld('AU_I_GAP',1) - Ld('AU_PI_GAP',1))/100 z(K-1) Ld('AU_HD_GAP',1)];
    [b, tn, bic] = fit(Y, X, true(NR,1)); [~, te] = fit(Y, X, ~cov);
    jl = nl + 4; lam = b(jl); rho = b(2:nl+1);
    % log P: dp_t = sum rho_l dp_{t-l} + lam p_{t-1} + ... -> AR(nl+1) in p: p_t = (1+rho1+lam) p_{t-1} + sum_l (rho_l - rho_{l-1}) p_{t-l} - rho_nl p_{t-nl-1}
    a = zeros(1, nl+1); a(1) = 1 + rho(1) + lam; for l = 2:nl, a(l) = rho(l) - rho(l-1); end; a(nl+1) = -rho(nl);
    rt = roots([1 -a]); dom = max(abs(rt));
    ms = strjoin(arrayfun(@(l) sprintf('%+.3f(%.1f)', rho(l), tn(l+1)), 1:nl, 'UniformOutput', false), ' ');
    p('%-10d %-34s %+9.4f %7.2f %7.2f %10.1f %10.1f %9.2f   dominant root %.4f\n', nl, ms, lam, tn(jl), te(jl), log(0.5)/log(1+lam), log(0.5)/log(dom), bic, dom);
end
p('\nBC2W TIER0: DONE\n');
end

function [b, tnw, bic] = fit(Y, X, m)
kk = m & isfinite(Y) & all(isfinite(X), 2); Y = Y(kk); X = X(kk, :);
n = numel(Y); kp = size(X, 2); b = X \ Y; r = Y - X*b; Q = inv(X'*X);
S = (X.*r)'*(X.*r); for l = 1:4, w = 1 - l/5; G = (X(l+1:end,:).*r(l+1:end))'*(X(1:end-l,:).*r(1:end-l)); S = S + w*(G + G'); end
tnw = b./sqrt(diag(Q*S*Q*n/(n-kp))); bic = n*log(r'*r/n) + kp*log(n);
end
