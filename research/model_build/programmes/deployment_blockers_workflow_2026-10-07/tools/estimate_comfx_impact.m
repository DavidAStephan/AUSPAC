function estimate_comfx_impact()
% estimate_comfx_impact -- R204 (R199 build) step 1: estimate the commodity->AUD IMPACT coefficient au_s_dpcom IN THE MODEL'S OWN
% EXCHANGE-RATE LAW (financial.mod AU_S_GAP), never from the reduced-form comparator (R199: the 0.22-0.27 data elasticity is the TEST,
% ineligible as the SOURCE). Candidate term:  - au_s_dpcom*(100*(AU_PCOM_L - AU_PCOM_L(-1)))   [AU_S_GAP PERCENT; the commodity log
% is FRACTION, so the x100 bridge is visible on the regressor; AU_S_GAP < 0 = appreciation, so au_s_dpcom > 0 = appreciation on a rise].
% (1) CONDITIONAL (the shipped estimate): every other coefficient at its shipped value read from M_ of the compiled record; the law's
%     unexplained part r_t regressed on [1, 100*dpcom_t]; Newey-West HAC (4 lags). (2) JOINT (robustness): AU_S_GAP_t - offsets on
%     [1, AU_S_GAP_{t-1}, 100*dpcom_t] (au_s_rho free). Samples: 1995Q1-2026Q2 (the block's rangeOLS start), 1995Q1-2019Q4.
% Data: auspac/data/dbase_updated.mat (the record's). CWD auspac/model. Token 'COMFX IMPACT ESTIMATE: DONE'.
global M_ %#ok<NUSED>
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'estimate_comfx_impact: CWD must be auspac/model');
here = fileparts(mfilename('fullpath')); out = fullfile(here, '..', 'evidence', 'db5', 'r204'); if ~isfolder(out), mkdir(out); end
d = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
P = jsondecode(fileread(fullfile('..', 'aux', 'auspac_model_object.json')));
pv = @(n) getp(P, n);
rho = pv('au_s_rho'); uip = pv('au_s_uip'); tot = pv('au_s_tot'); spi = pv('au_s_pi'); nfa = pv('au_s_nfa');
fr = fopen(fullfile(out, 'comfx_impact_estimate.txt'), 'w');
fprintf(fr, 'COMFX IMPACT ESTIMATE (R204 step 1) | %s | dbase auspac/data/dbase_updated.mat | shipped au_s_rho %.4f au_s_uip %.4f au_s_tot %.4f au_s_pi %.4f au_s_nfa %.3e\n', ...
        char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), rho, uip, tot, spi, nfa);
fprintf(fr, 'term: -au_s_dpcom*(100*dAU_PCOM_L); positive = appreciation on a commodity rise. HAC Newey-West, 4 lags.\n\n');
S = d.AU_S_GAP.data; pc = d.AU_PCOM_L.data; pb = d.AU_PCOM_BAR.data; PV = d.AU_PV_I_UIP.data;
pg = d.AU_PI_GAP.data; pu = d.AU_PI_US_GAP.data; ng = d.AU_NFA_GDP.data; nb = d.AU_NFA_BAR.data;
t = 2:numel(S);
off = -uip*100*PV(t) - tot*(pc(t) - pb(t)) + spi*pg(t) - spi*pu(t) - nfa*100*ng(t-1) + nfa*100*nb(t-1);
x = 100*(pc(t) - pc(t-1));
y = S(t); ylag = S(t-1);
dt = d.dates(t);
samples = {{'1995Q1-2026Q2', dates('1995Q1'), dates('2026Q2')}, {'1995Q1-2019Q4', dates('1995Q1'), dates('2019Q4')}};
for k = 1:numel(samples)
    sm = samples{k}; in = (dt >= sm{2}) & (dt <= sm{3});
    in = in(:) & isfinite(y) & isfinite(ylag) & isfinite(off) & isfinite(x);
    % (1) conditional
    r = y(in) - rho*ylag(in) - off(in);
    X = [ones(nnz(in), 1), -x(in)];   % the term enters with a minus: coefficient on -x is au_s_dpcom
    [b, se] = olshac(r, X, 4);
    fprintf(fr, '[%s] CONDITIONAL (shipped law): n=%d  au_s_dpcom = %.5f  HAC se %.5f  t = %.2f  | const %.4f (se %.4f)\n', sm{1}, nnz(in), b(2), se(2), b(2)/se(2), b(1), se(1));
    % (2) joint (rho free)
    X2 = [ones(nnz(in), 1), ylag(in), -x(in)];
    [b2, se2] = olshac(y(in) - off(in), X2, 4);
    fprintf(fr, '[%s] JOINT (rho free):          n=%d  au_s_dpcom = %.5f  HAC se %.5f  t = %.2f  | rho %.4f (se %.4f)\n', sm{1}, nnz(in), b2(3), se2(3), b2(3)/se2(3), b2(2), se2(2));
end
fprintf(fr, '\nMapping to the R199 statistic (arm B, realised +10 %% held, R0): impact el adds about au_s_dpcom (dAU_E_L(Q1) gains -100*au_s_dpcom*0.1 %%),\n');
fprintf(fr, 'so on the step-0 control 0.1865 the test band 0.2206..0.27 needs au_s_dpcom in about [0.034, 0.083] -- read, not imposed.\n');
fprintf(fr, 'COMFX IMPACT ESTIMATE: DONE\n'); fclose(fr);
type(fullfile(out, 'comfx_impact_estimate.txt'));
end

function v = getp(P, n)
% the model object's parameter list (auspac_model_object.json: param = [{i, name, value}, ...])
Q = P.param; if iscell(Q), Q = [Q{:}]; end
k = find(strcmp({Q.name}, n), 1); assert(~isempty(k), 'estimate_comfx_impact: %s not in the model object', n); v = Q(k).value;
end

function [b, se] = olshac(y, X, L)
b = X \ y; e = y - X*b; n = numel(y);
XX = inv(X'*X); S = zeros(size(X, 2));
for l = 0:L
    w = 1 - l/(L+1); G = zeros(size(X, 2));
    for i = l+1:n, G = G + e(i)*e(i-l)*(X(i, :)'*X(i-l, :)); end
    if l == 0, S = S + G; else, S = S + w*(G + G'); end
end
V = XX*S*XX; se = sqrt(diag(V));
end
