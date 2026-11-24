function tr_pac_t0(out, root, host)
% tr_pac_t0 -- TIER 0 for BATCH TR2 (2026-11-22; the principal's "1,2 and 3 all together"), the two PAC hosts of the batch: the dwelling-investment and
% the mining-investment host by a PAC-CONSISTENT concentrated NLS (the h vector re-minted at each (EC speed, own lag) point after the block driver has
% run in the base workspace of a SCRATCH copy `root` = <workspace>/auspac; simulation_properties_2026-10-13/tools/sp_l0_pacnls.m's method), with
% a constant and target trends added to the fit as regressors that stay OUT of the law (the baseline re-bases both targets at the launch, 'T' mode).
% Does a trend in the target move the speed in the BLOCK's frame, as it did in the screen (evidence/a3/pg/ecm_trend_screen.txt)? A read: no wall.
% host: 'dwelling' or 'mining'. Token 'TR2 PAC T0 (<host>): DONE'. CONTROL: the hand-built residual at the record point equals the data base's own.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ oo_ options_ %#ok<GVMIS,NUSED>
switch host
    case 'dwelling', c = struct('pac', 'pac_ih', 'hp', 'h_pac_ih_', 'gn', 'pac_ih_component1_pac_growth_neutrality_correction', 'ec', 'au_ecm_pac_ih', 'l1', 'au_ih_pac_L1', 'res', 'res_AU_IH');
        c.pe = {'pe_ih_o', 'pe_ih_hat'};
    case 'mining', c = struct('pac', 'pac_mining', 'hp', 'h_pac_mining_', 'gn', 'pac_mining_pac_growth_neutrality_correction', 'ec', 'au_ecm_pac_mining', 'l1', 'au_ib_m_pac_L1', 'res', 'res_AU_IB_M');
        c.pe = {'pac_expectation_pac_mining'};
    otherwise, error('tr_pac_t0: host must be dwelling or mining');
end
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
p('TR2 PAC T0 (%s) | root %s | stamp %s\n', host, root, char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
cd(fullfile(root, 'blocks')); addpath(fullfile(root, 'blocks')); addpath(root);
dbu = fullfile(root, 'data', 'dbase_updated.mat'); copyfile(dbu, [dbu '.tr2bak']);
tic; evalc(sprintf('evalin(''base'', ''%s'')', host)); p('block driver ran in %.0f s\n', toc);
rp = evalin('base', 'rangePAC'); r1 = char(rp(1)); r2 = char(rp(end));
pb = @(n) gparam(n); hn = M_.param_names(startsWith(M_.param_names, c.hp) | strcmp(M_.param_names, c.gn));
ec0 = pb(c.ec); l10 = pb(c.l1);
EC = unique([0.002 0.005 0.01:0.01:0.30, 0.35:0.05:0.60, ec0]); L1 = unique([-0.30:0.05:0.80, round(l10, 12)]);
H = nan(numel(hn), numel(EC), numel(L1)); nfail = 0; tic;
for i = 1:numel(EC), for j = 1:numel(L1)
    set_param_value(c.ec, EC(i)); set_param_value(c.l1, L1(j));
    try, evalc(sprintf('pac.update.expectation(''%s'')', c.pac)); H(:, i, j) = cellfun(pb, hn); catch, nfail = nfail + 1; end
end, end
p('stage 1: %d h parameters re-minted on %d x %d points in %.0f s (%d failed); record EC %.4f, own lag %.4f\n', numel(hn), numel(EC), numel(L1), toc, nfail, ec0, l10);
copyfile([dbu '.tr2bak'], dbu);
clear global M_ oo_ options_; global M_ oo_ options_ %#ok<GVMIS,TLEV,REDEFGG>
cd(fullfile(root, 'model')); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes')); dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
P0 = M_.params; pv = @(n) P0(strcmp(M_.param_names, n)); db = dseries(dbu);
[tf, ix] = ismember(hn, M_.param_names); assert(all(tf), 'tr_pac_t0: an h parameter of the block is not in the joint');
i0 = find(abs(EC - ec0) < 1e-12, 1); j0 = find(abs(L1 - l10) < 1e-10, 1); assert(~isempty(i0) && ~isempty(j0));
dh = max(abs(P0(ix) - H(:, i0, j0))); p('C-H block h at the record point vs the joint: max|diff| %.2e -> %s\n', dh, string(dh < 1e-9));
q = db.dates.strings; q = q(:); n = numel(q); L = @(x, k) [nan(k,size(x,2)); x(1:end-k,:)]; g = @(nm) db{nm}.data; isgn = strcmp(hn, c.gn);
% the expectation is LINEAR in h: one evaluation per h parameter gives the basis, exactly
Bs = zeros(n, numel(hn));
for k = find(~isgn)'
    M_.params = P0; M_.params(ix) = 0; M_.params(ix(k)) = 1; d = equation.evaluate(db, c.pe);
    switch host
        case 'dwelling', Bs(:, k) = d.pe_ih_o.data + pv('au_ih_hat_w')*d.pe_ih_hat.data;
        case 'mining',   Bs(:, k) = d.pac_expectation_pac_mining.data;
    end
end
M_.params = P0;
switch host
    case 'dwelling'
        lx = log(g('AU_IH')); dl = [nan; diff(lx)] - pv('au_ih_pop')*[nan; diff(g('AU_POP_L'))]; O = g('AU_IH_O'); Bs(:, isgn) = L(O,1) - L(O,2);
        gap = L(g('AU_IH_TARGET'), 1) - L(lx, 1); SR = [[nan; diff(g('AU_Y_GAP'))], L(g('AU_DLN_PH'), 1)]; sr0 = [pv('au_ih_ygap_sr'); pv('au_ih_ceg')]; srn = {'output-gap change', 'house-price growth(-1)'};
        assert(pv('au_ih_dy') == 0, 'tr_pac_t0: au_ih_dy is not zero');
    case 'mining'
        lx = log(g('AU_IB_M')); dl = [nan; diff(lx)]; E = g('AU_ELS_L'); Bs(:, isgn) = L(E,1) - L(E,2);
        gap = L(g('AU_IB_M_O'), 1) - L(lx, 1); SR = [[nan; diff(g('AU_PCOM_AUD_L'))], L(g('AU_KM_TGAP'), 1)]; sr0 = [pv('au_ib_m_pcom_sr'); pv('au_ib_m_kgap')]; srn = {'A$ commodity price change', 'capital-stock gap(-1)'};
end
lag1 = L([nan; diff(lx)], 1);
Eg = nan(n, numel(EC), numel(L1));
for i = 1:numel(EC), for j = 1:numel(L1), if all(isfinite(H(:, i, j))), Eg(:, i, j) = Bs*H(:, i, j); end, end, end
i1 = find(strcmp(q, r1), 1); i2 = find(strcmp(q, r2), 1); inr = false(n, 1); inr(i1:i2) = true;
ok0 = inr & all(isfinite([dl gap lag1 SR Eg(:, i0, j0)]), 2); T = sum(ok0);
e0 = dl - Eg(:, i0, j0) - ec0*gap - l10*lag1 - SR*sr0;
desc = get_desc(); rr = desc.residuals; rq = rr.dates.strings; [tq, iq] = ismember(rq(:), q); rs = nan(n, 1); rd = rr{c.res}.data; rs(iq(tq)) = rd(tq); ck = ok0 & isfinite(rs);
p('host sample %s..%s (T %d; the block''s rangePAC %s..%s) | record residual sd %.5f\n', q{find(ok0,1)}, q{find(ok0,1,'last')}, T, r1, r2, std(e0(ok0)));
p('CONTROL hand-built residual at the record point vs the baseline''s inverted %s: max|diff| %.2e over %d quarters -> %s\n', c.res, max(abs(e0(ck) - rs(ck))), sum(ck), string(max(abs(e0(ck) - rs(ck))) < 1e-8));
CV = squeeze(max(abs(H(:, :, j0) - H(:, i0, j0)), [], 1)); p('C-V the h vector moves with the speed: max|h - h_record| at EC %.3f %.2e, at EC %.3f %.2e\n', EC(1), CV(1), EC(end), CV(end));
gb = [ones(T,1) (1:T)']\gap(ok0); p('level gap (target(-1) - log(-1)) on the sample: mean %+.4f, OLS trend %+.3f %% a year\n', mean(gap(ok0)), 400*gb(2));
tr = (1:n)'; one = ones(n, 1); qi = @(s) find(strcmp(q, s), 1); K = @(s) L(min(tr, qi(s)), 1); t1 = L(tr, 1);
cov = ismember(q, {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'});
% the best kink, half-yearly 2000..2019, by the full-sample SSR at the concentrated optimum (linear + kink)
bk = ''; bs = inf;
for yq = 2000:2019, for qq = [1 3]
    s = sprintf('%dQ%d', yq, qq); S = prof(dl, Eg, EC, L1, gap, lag1, [SR, one, t1, K(s)], ok0); if min(S(:)) < bs, bs = min(S(:)); bk = s; end
end, end
specs = {'record form (no constant)', zeros(n,0), 0; 'constant', one, 0; 'constant + linear trend', [one, t1], 1; 'linear + kink 2008Q3', [one, t1, K('2008Q3')], 2; ...
         'linear + kink 2011Q3', [one, t1, K('2011Q3')], 2; ['linear + best kink ' bk], [one, t1, K(bk)], 2; 'kinked trend ALONE 2011Q3', [one, K('2011Q3')], 3; 'kinked trend ALONE 2008Q3', [one, K('2008Q3')], 3};
for xcv = [false true]
    D = zeros(n, 0); lab = 'FULL SAMPLE';
    if xcv, ixc = find(cov & ok0); D = zeros(n, numel(ixc)); for k = 1:numel(ixc), D(ixc(k), k) = 1; end, lab = 'WITH A DUMMY ON EACH QUARTER 2020Q1-2021Q4'; end
    p('\n=== %s (T %d)\n', lab, T);
    for s = 1:size(specs, 1)
        Z = [SR, specs{s,2}, D]; S = prof(dl, Eg, EC, L1, gap, lag1, Z, ok0);
        [smin, k] = min(S(:)); [im, jm] = ind2sub(size(S), k); lr = T*log(S/smin); lrE = min(lr, [], 2); ci = EC(lrE <= 3.84);
        [~, jr] = min(S(:, j0)); y = dl - Eg(:, im, jm) - EC(im)*gap - L1(jm)*lag1; [b, se, e] = ols(y(ok0), Z(ok0, :));
        edge = ''; if any(ci == EC(1)) || any(ci == EC(end)), edge = ' (grid edge)'; end
        p('%-28s | optimum EC %.3f, own lag %+.2f | EC 95%% LR set %.3f..%.3f%s | record point LR %.2f | EC at the record own lag %.3f | SSR %.6f | sd %.5f\n', specs{s,1}, EC(im), L1(jm), min(ci), max(ci), edge, lr(i0, j0), EC(jr), smin, std(e));
        p('      %s %+.4f [%+.2f; record %+.4f] | %s %+.4f [%+.2f; record %+.4f]', srn{1}, b(1), b(1)/se(1), sr0(1), srn{2}, b(2), b(2)/se(2), sr0(2));
        switch specs{s,3}
            case 1, p(' | trend t %+.2f, target trend %+.2f %% a year', b(4)/se(4), 400*b(4)/EC(im));
            case 2, p(' | trend t %+.2f, kink t %+.2f, target trend before %+.2f, after %+.2f %% a year', b(4)/se(4), b(5)/se(5), 400*(b(4)+b(5))/EC(im), 400*b(4)/EC(im));
            case 3, p(' | kink t %+.2f, target trend before %+.2f %% a year, none after', b(4)/se(4), 400*b(4)/EC(im));
        end
        Sh = prof(dl - SR*sr0, Eg, EC, L1, gap, lag1, [specs{s,2}, D], ok0); if isempty([specs{s,2}, D]), Sh = prof0(dl - SR*sr0, Eg, EC, L1, gap, lag1, ok0); end
        [~, kh] = min(Sh(:)); [ih, jh] = ind2sub(size(Sh), kh); lrh = T*log(Sh/min(Sh(:))); cih = EC(min(lrh, [], 2) <= 3.84);
        p(' | short-run legs HELD at the record: optimum EC %.3f, own lag %+.2f, EC set %.3f..%.3f, record point LR %.2f', EC(ih), L1(jh), min(cih), max(cih), lrh(i0, j0));
        p('\n      EC profile (LR, own lag concentrated out): %s\n', strjoin(arrayfun(@(i) sprintf('%.3f:%.1f', EC(i), lrE(i)), find(ismember(round(EC, 3), [0.005 0.01 0.02 0.03 0.05 0.07 0.10 0.15 0.20 0.25 0.30 0.40 0.50])), 'UniformOutput', false), '  '));
    end
end
save(fullfile(fileparts(out), ['tr_pac_t0_H_' host '.mat']), 'H', 'EC', 'L1', 'hn');
p('\nTR2 PAC T0 (%s): DONE\n', host); fclose(fid); fprintf('TR2 PAC T0 (%s): DONE\n', host);
end

function S = prof(dl, Eg, EC, L1, gap, lag1, Z, ok0)
% the concentrated SSR on the (EC, own lag) grid: the regressors in Z are fitted by OLS at each point
S = nan(numel(EC), numel(L1)); Zk = Z(ok0, :); Q = eye(sum(ok0)) - Zk*pinv(Zk);
for i = 1:numel(EC), for j = 1:numel(L1)
    if any(~isfinite(Eg(ok0, i, j))), continue, end
    y = dl(ok0) - Eg(ok0, i, j) - EC(i)*gap(ok0) - L1(j)*lag1(ok0); e = Q*y; S(i, j) = e'*e;
end, end
end

function S = prof0(dl, Eg, EC, L1, gap, lag1, ok0)
% the SSR on the grid with nothing fitted
S = nan(numel(EC), numel(L1));
for i = 1:numel(EC), for j = 1:numel(L1)
    if any(~isfinite(Eg(ok0, i, j))), continue, end
    e = dl(ok0) - Eg(ok0, i, j) - EC(i)*gap(ok0) - L1(j)*lag1(ok0); S(i, j) = e'*e;
end, end
end

function desc = get_desc()
evalc('[~, ~, ~, ~, desc] = auspac_baseline(40);');
end

function [b, se, e] = ols(y, X)
b = X\y; e = y - X*b; T = numel(y); k = size(X,2); se = sqrt(diag((e'*e/(T-k))*pinv(X'*X)));
end

function v = gparam(n)
global M_ %#ok<GVMIS>
v = M_.params(strcmp(M_.param_names, n));
end
