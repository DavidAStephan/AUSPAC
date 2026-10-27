function rv31_tier0(out)
% rv31_tier0 -- PROGRAMME RV row RV3.1 Tier 0 (PREREG_RV31.md). DIAGNOSTIC, no model change: is a long-rate
% differential leg in the AU_S_GAP law AU-significant? Run in the financial block's own frame: dbase_updated.mat as
% the live pilot left it, the block's OLS range, the law's fixed terms at the compiled values.
% CONTROL: y on AU_S_GAP(-1) alone must reproduce the block's printed native au_s_rho (+0.979791) to 1e-4.
% Token 'RV31 TIER0: DONE' (or 'RV31 TIER0: CONTROL FAILED').
root = fileparts(fileparts(fileparts(fileparts(fileparts(fileparts(mfilename('fullpath')))))));
addpath(fullfile(root, 'auspac')); addpath(auspac_paths('dynare')); dynare_config;
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
dump = getenv('RV31_DUMP');   % the block's own database AT its AU_S_GAP OLS (clone pilot with the dump line), else dbase_updated
if ~isempty(dump), S = load(dump); db = S.dbase; else, db = dseries(fullfile(root, 'auspac', 'data', 'dbase_updated.mat')); end
[~, sha] = system(sprintf('git -C "%s" hash-object auspac/model/consumption_joint.mod', root));
p('RV31 TIER0 | consumption_joint.mod %s | frame %s | %s\n', strtrim(sha), char(string(dump)), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
% compiled values of the law's fixed terms (model_facts.py, 66a857736742)
s_uip = 0.0185; s_tot = 3; s_pi = 0.2; s_nfa = 1.125e-4; NATIVE = 0.979791;
r = dates('1995Q2'):dates('2026Q2'); rl = r - 1;   % dyn_ols's own sample (oo_.ols.AU_S_GAP.Yobs, 125 obs): the block range 1995Q1..2026Q2 less the quarter its lag spends
g = @(n, rr) db.(n)(rr).data;
y = g('AU_S_GAP', r) - ( -s_uip*100*g('AU_PV_I_UIP', r) - s_tot*(g('AU_PCOM_L', r) - g('AU_PCOM_BAR', r)) ...
      + s_pi*g('AU_PI_GAP', r) - s_pi*g('AU_PI_US_GAP', r) - s_nfa*100*g('AU_NFA_GDP', rl) + s_nfa*100*g('AU_NFA_BAR', rl) );
x1 = g('AU_S_GAP', rl);
k = isfinite(y) & isfinite(x1);
b0 = x1(k) \ y(k);
p('control: OLS of y on AU_S_GAP(-1) alone, %d obs: rho %+.6f, block native %+.6f, |diff| %.2e\n', sum(k), b0, NATIVE, abs(b0 - NATIVE));
if abs(b0 - NATIVE) > 1e-4
    p('RV31 TIER0: CONTROL FAILED -- the frame does not reproduce the block; no estimate is read\n'); return
end
% US 10-year: FRED GS10 (monthly, % p.a.) -> quarterly mean, /4 (%/q, the model's rate unit), aligned to the database
T = readtable(fullfile(root, 'data', 'fred_GS10.csv'));
dq = year(T.observation_date)*10 + ceil(month(T.observation_date)/3);
[uq, ~, ix] = unique(dq); gq = accumarray(ix, T.GS10, [], @mean)/4;
nd = db.nobs; us = nan(nd, 1);
for i = 1:nd
    s = char(db.dates(i)); key = str2double(s(1:4))*10 + str2double(s(6));
    j = find(uq == key, 1); if ~isempty(j), us(i) = gq(j); end
end
au10 = db.AU_I10Y_GAP.data; piau = db.AU_PI_GAP.data; pius = db.AU_PI_US_GAP.data;
ir = find(db.dates == r(1)) - 1 : find(db.dates == r(end)) - 1;   % the lagged (-1) rows of the range
fin = ir(isfinite(us(ir)) & isfinite(au10(ir)));
usg = us - mean(us(fin));                                            % US10_gap: demeaned over the range
hp = @(v) v - hpt(v);
usH = nan(nd,1); auH = nan(nd,1); ff = find(isfinite(us) & isfinite(au10));
ff = ff(ff >= ir(1) - 20 & ff <= ir(end));
usH(ff) = hp(us(ff)); auH(ff) = hp(au10(ff));
L = struct();
L.D_A = (au10 - piau) - (usg - pius);
L.D_B = (auH - piau) - (usH - pius);
L.D_C = au10 - usg;
tp = db.AU_TP_GAP.data;
p('AU_TP_GAP on history: sd %.3e over the range (R303: TP held at its steady state on history; no estimate possible)\n', std(tp(ir), 'omitnan'));
p('US10 (GS10/4) over the lagged range: mean %.4f %%/q, sd %.4f; AU_I10Y_GAP sd %.4f; corr(AU_I10Y_GAP, US10_gap) %.3f\n', ...
  mean(us(fin)), std(us(fin)), std(au10(fin)), corr(au10(fin), usg(fin)));
nm = fieldnames(L);
for q = 1:numel(nm)
    d = L.(nm{q}); xd = d(ir);
    kk = k & isfinite(xd);
    X = [x1(kk) xd(kk)]; Y = y(kk); n = sum(kk);
    b = X \ Y; e = Y - X*b; XXi = inv(X'*X);
    se = sqrt(diag(XXi * (e'*e)/(n - 2)));
    nwse = sqrt(diag(nw(X, e, 4, XXi)));
    p('%s: %d obs | rho %+.4f | b %+.4f (per 1 %%/q; %+.4f %% per 1 pp annualised) | t_OLS %+.2f | t_NW4 %+.2f | sd(leg) %.4f\n', ...
      nm{q}, n, b(1), b(2), b(2)/4, b(2)/se(2), b(2)/nwse(2), std(xd(kk)));
    p('     se_NW4 %.4f | t_NW4 against the reference anchor -2.0 (alpha_s_rlong 0.02 x100): %+.2f\n', nwse(2), (b(2) + 2.0)/nwse(2));
end
p('reference: alpha_s_rlong 0.02 on a FRACTION s_gap = 2.0 %% per 1 %%/q of the real differential (x100 bridge) [inferred: reference rates %%/q]\n');
p('bar (PREREG_RV31): D_A coefficient NEGATIVE with |t_NW4| >= 1.96\n');
p('RV31 TIER0: DONE\n');
end

function tr = hpt(v)
n = numel(v); lam = 1600;
D = spdiags(repmat([1 -2 1], n-2, 1), 0:2, n-2, n);
tr = (speye(n) + lam*(D'*D)) \ v(:);
end

function V = nw(X, e, Lg, XXi)
S = (X .* e)' * (X .* e);
for l = 1:Lg
    w = 1 - l/(Lg + 1);
    G = (X(l+1:end, :) .* e(l+1:end))' * (X(1:end-l, :) .* e(1:end-l));
    S = S + w*(G + G');
end
V = XXi * S * XXi;
end
