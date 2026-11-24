% defl_audit_probe -- after row PG (2026-11-21; the principal: "investigate the other deflators in the model to make sure there are not other
% issues like the government consumption deflator"). The public deflator's fault was a law that grew away from the target for ever on the
% balanced path. This reads, in R0, EVERY price-type object of the model and every implied deflator of the nominal account, in four arms:
%   A  the live no-shock path, T = 800 (windows Q300-Q400 and Q700-Q800: is anything still growing away, and is a small rate decaying?)
%   B  trend OFF (opts.trend = false: no productivity, population or world growth), T = 400: a law that nets a CONSTANT in place of the
%      trend it should read holds on A and fails here
%   C  the inflation target one point a year higher for good (AU_PITAR_DEV + 0.25 a quarter), T = 400: every price must grow one point faster
%   D  foreign trend inflation one point a year higher for good (res_AU_PIBAR_US), T = 400: no domestic price may grow faster
% and the history residual of every price and wage law (mean, naive t): a law the data outrun, as the public deflator's now is.
% A read: no wall, no verdict. CWD = auspac/model. ENV: DA_OUT.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'defl_audit_probe: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
pv = @(n) M_.params(strcmp(M_.param_names, n));
en = M_.endo_names(1:M_.orig_endo_nbr);
keep = ~cellfun(@isempty, regexp(en, '^(AU_P[A-Z]*_.*|AU_PI.*|AU_PQ.*|AU_W|AU_W_O|AU_E_L|AU_PTREND_L|AU_DLN_PH|AU_PH_.*|AU_RW_L|AU_DPCOM|AU_RER.*|AU_RPM.*|AU_S_BAR|AU_S_GAP|AU_PBW_DEV|AU_I_GAP|AU_YPH_L)$', 'once'));
drop = ~cellfun(@isempty, regexp(en, '^(AU_PV_.*|AU_PROD.*|AU_PROP.*|AU_POT.*)$', 'once'));
vars = en(keep & ~drop);
pairs = {'GDP','AU_YEN','AU_YER'; 'mining VA','AU_VN_M','AU_Q_M'; 'non-mining market VA','AU_VN_NM','AU_Q_NM'; 'non-market VA','AU_VN_NMK','AU_Q_NMK'; ...
    'dwelling VA','AU_VN_DW','AU_Q_DW'; 'farm VA','AU_VN_AG','AU_Q_AG'; 'taxes less subsidies','AU_TLS_N','AU_TLS'; 'consumption','AU_EN_C','AU_HH_COR'; ...
    'business investment','AU_EN_IB','AU_IB'; 'dwelling investment','AU_EN_IH','AU_IH'; 'public consumption','AU_EN_G','AU_G'; 'public investment','AU_EN_IG','AU_IG'; ...
    'exports','AU_EN_X','AU_X'; 'imports','AU_EN_M','AU_M'};
shares = {'labour share, all','AU_COE','AU_YEN'; 'labour share, mining','AU_COE_M','AU_VN_M'; 'labour share, non-market','AU_COE_NMK','AU_VN_NMK'; ...
    'labour share, farm','AU_COE_AG','AU_VN_AG'; 'labour share, market','AU_COE_MKT','AU_VN_NM'};
fid = fopen(getenv('DA_OUT'), 'w'); c = onCleanup(@() fclose(fid));
fprintf(fid, 'DEFLATOR AUDIT PROBE | R0 | stamp %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'anchors, per cent a quarter: au_piss_au %.4f | au_piss_us %.4f | au_g_y %.4f\n', pv('au_piss_au'), pv('au_piss_us'), pv('au_g_y'));
fprintf(fid, 'columns: mean = the mean over the window (for an inflation rate in per cent a quarter, x4 is per cent a year); chg/yr = four times the mean change a quarter\n');
fprintf(fid, '         (for a level carried as 100 x log, the growth in per cent a year); log%%/yr = 400 x the mean log change (only for a series positive throughout)\n');

% ---- arm A, T = 800
TA = 800; [X, lastB, nm, desc, innovA, exonA] = da_run(TA, struct(), '', 0, vars, pairs, shares);
fprintf(fid, '\n== ARM A | the live no-shock path | T=%d | launch %s\n', TA, char(lastB));
fprintf(fid, '%-34s %12s | %11s %11s %11s | %11s %11s %11s\n', 'object', sprintf('Q%d', TA), 'mean 3-400', 'chg/yr', 'log%/yr', 'mean 7-800', 'chg/yr', 'log%/yr');
for k = 1:numel(nm)
    x = X(:, k); fprintf(fid, '%-34s %12.5f | %11.5f %+11.5f %+11.5f | %11.5f %+11.5f %+11.5f\n', nm{k}, x(TA), mean(x(301:400)), da_chg(x,300,400), da_lg(x,300,400), mean(x(701:800)), da_chg(x,700,800), da_lg(x,700,800));
end
XA = X(1:400, :);

% ---- arms B, C, D at T = 400: each beside arm A over Q300-Q400
arms = {'B | trend OFF (no productivity, population or world growth)', struct('trend', false), '', 0; ...
        'C | the inflation target +1 point a year for good (AU_PITAR_DEV +0.25)', struct(), 'AU_PITAR_DEV', 0.25; ...
        'D | foreign trend inflation +1 point a year for good (res_AU_PIBAR_US)', struct(), 'res_AU_PIBAR_US', (1 - pv('au_lam_pibarus'))*0.25};
for a = 1:size(arms, 1)
    try
        [X, ~, nm2] = da_run(400, arms{a,2}, arms{a,3}, arms{a,4}, vars, pairs, shares); assert(isequal(nm, nm2));
    catch err
        fprintf(fid, '\n== ARM %s: DID NOT RUN (%s)\n', arms{a,1}, strrep(err.message, newline, ' ')); continue
    end
    fprintf(fid, '\n== ARM %s | T=400 | window Q300-Q400, and the difference from arm A over the same window\n', arms{a,1});
    fprintf(fid, '%-34s %12s | %11s %11s %11s | %11s %11s %11s\n', 'object', 'Q400', 'mean', 'chg/yr', 'log%/yr', 'd mean', 'd chg/yr', 'd log%/yr');
    for k = 1:numel(nm)
        x = X(:, k); xa = XA(:, k);
        fprintf(fid, '%-34s %12.5f | %11.5f %+11.5f %+11.5f | %+11.5f %+11.5f %+11.5f\n', nm{k}, x(400), mean(x(301:400)), da_chg(x,300,400), da_lg(x,300,400), ...
            mean(x(301:400)) - mean(xa(301:400)), da_chg(x,300,400) - da_chg(xa,300,400), da_lg(x,300,400) - da_lg(xa,300,400));
    end
end

% ---- the history residual of every price and wage law
R = desc.residuals; rn = R.name; kk = ~cellfun(@isempty, regexp(rn, '^res_(AU_P.*|AU_W|AU_W_O|AU_E_L|AU_DLN_PH|AU_S_.*|AU_RW.*)$', 'once')) & cellfun(@isempty, regexp(rn, '^res_(AU_PV_.*|AU_PROD.*|AU_PROP.*|AU_POT.*)$', 'once'));
rn = rn(kk); S = zeros(numel(rn), 6);
for k = 1:numel(rn)
    r = R{rn{k}}.data; r = r(isfinite(r)); n = numel(r); m = mean(r); s = std(r); l8 = mean(r(max(1,n-7):n));
    j = find(strcmp(exonA, rn{k}), 1); if isempty(j), p1 = NaN; p40 = NaN; else, q = innovA{rn{k}}.data; p1 = q(1); p40 = q(40); end
    S(k, :) = [n, m, m/(s/sqrt(max(n,1))), l8, p1, p40];
end
[~, o] = sort(-abs(S(:,3)));
fprintf(fid, '\n== HISTORY RESIDUALS of the price and wage laws (the baseline''s inversion; sorted by |naive t|), and what the projection carries\n');
fprintf(fid, '%-28s %5s %12s %9s %12s | %12s %12s\n', 'residual', 'n', 'mean', 'naive t', 'mean last 8', 'proj Q1', 'proj Q40');
for k = o', fprintf(fid, '%-28s %5d %+12.5f %+9.2f %+12.5f | %+12.5f %+12.5f\n', rn{k}, S(k,1), S(k,2), S(k,3), S(k,4), S(k,5), S(k,6)); end
fprintf(fid, 'DEFLATOR AUDIT PROBE: DONE\n'); fprintf('DEFLATOR AUDIT PROBE: DONE\n');

function [X, lastB, nm, desc, innov0B, exonB] = da_run(T, opts, shk, amt, vars, pairs, shares)
% one R0 no-shock path; shk (an exogenous name) is raised by amt in every projection quarter
[initB, innov0B, exonB, lastB, desc] = auspac_baseline(T, opts); rs = (lastB+1):(lastB+T);
if ~isempty(shk)
    assert(any(strcmp(exonB, shk)), 'defl_audit_probe: %s is not exogenous', shk);
    innov0B{shk} = innov0B{shk} + amt;
end
sim = auspac_simul_bw(initB, T, innov0B);
G = @(v) da_get(sim, innov0B, exonB, rs, v, T);
nm = [vars(:); cellfun(@(s) ['DEFL ' s], pairs(:,1), 'UniformOutput', false); cellfun(@(s) ['SHARE ' s], shares(:,1), 'UniformOutput', false)];
X = zeros(T, numel(nm));
for k = 1:numel(vars), X(:, k) = G(vars{k}); end
for k = 1:size(pairs, 1), X(:, numel(vars) + k) = 100*log(G(pairs{k,2})./G(pairs{k,3})); end
for k = 1:size(shares, 1), X(:, numel(vars) + size(pairs,1) + k) = G(shares{k,2})./G(shares{k,3}); end
end

function x = da_get(sim, innov, exon, rs, v, T)
if any(strcmp(sim.name, v)), x = sim{v}(rs).data; else, assert(any(strcmp(exon, v)), 'defl_audit_probe: %s is neither endogenous nor exogenous', v); x = innov{v}.data(1:T); end
end

function g = da_chg(x, a, b)
g = 4*(x(b) - x(a))/(b - a);
end

function g = da_lg(x, a, b)
if all(x(a:b) > 0), g = 400*(log(x(b)) - log(x(a)))/(b - a); else, g = NaN; end
end
