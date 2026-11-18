function inv_stock_t0()
% inv_stock_t0 -- programme A3, group INV (spec specs/a3/INV.md), DATA TIER 0, no model change. The non-mining business-investment host in
% its OWN frame (auspac/blocks/business_inv.m: ../data/dbase_updated.mat, sample from 1995Q1+5 quarters, the 2020Q1-2021Q4 quarters out in
% the primary sample), at the RECORD's coefficients and the RECORD's minted h vectors (parsed from the live joint's pe_ibnm_o / pe_ibhat
% lines and valued from auspac/aux/auspac_model_object.json), asks:
%   PART 1 (finding 2): does the PURE capital-stock gap log(AU_KB_NM) - AU_ELS_L (de-trended; no user cost) enter the host's residual with
%          the theory sign (a stock above its path lowers investment)? Also the Tobin-q forms (the record's AU_Q_GAP, theta_kq 0.8255; and
%          theta = sigma 0.5366) and R242's host timing for comparison.
%   PART 2: the same with the EC speed free (indicative only: h is held at the record's EC, so the expectation is not re-minted).
%   PART 3 (finding 1): the business hat AU_IB_NM_HAT rebuilt on the LEVEL market gap AU_YHAT_NM_DEM/au_w_qn_nm (own smoothing, and
%          unsmoothed = the quasi-difference form) in place of the growth filter AU_YHAT_NM: fit at the record's speeds.
%   PART 4 (finding 3): the capital part of market potential (the CES term of AU_QN_NM_L on AU_KB_NM) in the target: free loading and phi=1.
%   PART 5: the combinations (F3 at phi 1 with the q-form stock term at psi 0.35 / 1 / 1.5; and with F1).
% TIMING: a term placed in the TARGET at (-1) reaches the host at t-2 (the host reads AU_IB_NM_TARGET(-1)); so target terms enter the
% residual regressions at lag 2 and a coefficient b on X(t-2) is a target loading b/EC (EC = au_ecm_pac_binv, 0.07). R242's host term
% au_binv_kacc*AU_Q_GAP(-1) is lag 1 and is reported beside it.
%
% DECISION RULES (stated before any result; the report prints them first):
%  F2 pure (PART 1, row P1, ex 2020-21): b on the de-trended stock gap at lag 2, Newey-West(4) t.
%    (a) b < 0 and t <= -1.96: ESTIMATED -- Tier D at psi = -b/EC and at psi +- one s.e.;
%    (b) b < 0 and |t| < 1.96: not identified -- a calibrated psi = -b/EC is admissible only as row IHK's precedent (principal's call), and
%        only in the q form beside F3 (spec F2.3: the pure form scales the long-run user-cost response down by 1/(1+psi));
%    (c) b >= 0 and t < 1.96: no data support -- F2 is not built alone; the stock enters only through F3's scale (the references' route);
%    (d) b > 0 and t >= 1.96: closed by measurement (wrong-signed and significant, R242's class) and disclosed.
%  F2 q form (PART 1, row Q2 = the record's AU_Q_GAP at lag 2): the same four cases with the sign reversed (theory sign b > 0).
%  F1 (PART 3): the level-gap hat is carried to Tier D unless it worsens the host's BIC by more than 6 against the record on the primary
%    sample (strong evidence against, Kass-Raftery); between +2 and +6 it proceeds with the evidence disclosed. The landing decision rests
%    on Tier D and the forward wall W3e, not on this fit (SP.K6: the data were indifferent and W3e decided).
%  F3 (PART 4): phi is IMPOSED at 1 (theory and every reference model) unless the free loading is significantly NEGATIVE (t <= -1.96),
%    in which case it is not imposed (never against a significant estimate).
%
%   cd auspac/blocks; $AUSPAC_MATLAB -batch "addpath('<abs path to tools/a3>'); inv_stock_t0"      Last console line: INV STOCK T0: DONE
% Report: research/model_build/programmes/close_out_2026-11-13/evidence/a3/inv_stock_t0.txt. Writes nothing else; the dbase is read from a copy.
here = fileparts(mfilename('fullpath')); evdir = fullfile(here, '..', '..', 'evidence', 'a3'); if ~isfolder(evdir), mkdir(evdir); end
fid = fopen(fullfile(evdir, 'inv_stock_t0.txt'), 'w'); fcl = onCleanup(@() fclose(fid)); %#ok<NASGU>
P = @(varargin) say(fid, varargin{:});
assert(isfile(fullfile(pwd, 'business_inv.m')) && isfile(fullfile(pwd, 'business_inv.mod')), 'inv_stock_t0: run with CWD = auspac/blocks');
aus = fullfile(pwd, '..');
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
src = fullfile(aus, 'data', 'dbase_updated.mat'); tmp = [tempname() '.mat']; copyfile(src, tmp); dbc = onCleanup(@() delete(tmp)); %#ok<NASGU>
db = dseries(tmp); n = db.nobs; g = @(nm) col(db, nm);
[st, txt] = system(sprintf('python3 "%s" --stamp', fullfile(aus, 'aux', 'model_facts.py')));
P('inv_stock_t0   run %s\nmodel_facts --stamp (status %d): %s\n', char(datetime('now')), st, strtrim(txt));
[st2, txt2] = system(sprintf('python3 "%s" --check', fullfile(aus, 'aux', 'model_facts.py')));
P('model_facts --check (status %d): %s\n', st2, strtrim(txt2));
assert(st2 == 0 && contains(txt2, 'FRESH'), 'inv_stock_t0: the compiled object is not FRESH against the joint -- export it first (the h values would be stale)');
PJ = jsondecode(fileread(fullfile(aus, 'aux', 'auspac_model_object.json'))); pn = {PJ.param.name};
pv = @(nm) PJ.param(find(strcmp(pn, nm), 1)).value;
J = fileread(fullfile(aus, 'model', 'consumption_joint.mod'));

P('\nDECISION RULES (fixed before the results; see the file header):\n');
P('  F2 pure: b on the de-trended stock gap (lag 2), ex 2020-21. (a) b<0, t<=-1.96 estimated, psi=-b/EC; (b) b<0, |t|<1.96 not identified,\n');
P('     calibration admissible only as row IHK''s precedent and only in the q form beside F3; (c) b>=0, t<1.96 not built alone; (d) b>0, t>=1.96 closed.\n');
P('  F2 q: the record''s AU_Q_GAP at lag 2, the same cases with theory sign b>0.  F1: proceeds unless BIC worsens by > 6 (2..6: disclosed).\n');
P('  F3: phi imposed at 1 unless the free loading is significantly negative (t <= -1.96).\n');

% ---- the frame: rows and samples (business_inv.m: rangeOLS from max(first observed, 1995Q1), rangePAC = rangeOLS(1)+5 on)
need = {'AU_IB_NM','AU_IB_NM_O','AU_IB_NM_HAT','AU_IB_NM_TARGET','AU_ELS_L','AU_KB_NM','AU_RKB_GAP','AU_Q_GAP','AU_DF_G','AU_DLN_IB1', ...
        'AU_YHAT_NM','AU_YHAT_NM_DEM','AU_QN_NM_L'};
for k = 1:numel(need), assert(ismember(need{k}, db.name), 'inv_stock_t0: dbase_updated lacks %s', need{k}); end
d1 = sscanf(char(db.dates(1)), '%dQ%d'); kq = d1(1)*4 + d1(2) - 1 + (0:n-1)';
L = @(x, k) [nan(k, 1); x(1:end-k)];
lib = log(g('AU_IB_NM')); dl = [NaN; diff(lib)];
ec = pv('au_ecm_pac_binv'); l1 = pv('au_ib_nm_pac_L1'); l2 = pv('au_ib_nm_pac_L2'); df = pv('au_binv_df'); kacc = pv('au_binv_kacc');
hatw = pv('au_binv_hat_w'); gn = pv('pac_binv_component1_pac_growth_neutrality_correction');
rho = pv('rho_ib_aux_w'); snw = pv('sigma_nm_w'); wq = pv('au_w_qn_nm'); uc = pv('au_uc_k_ss'); thk = pv('au_theta_kq');
sg = pv('au_ces_sigma'); al = pv('au_ces_alpha'); kl0 = pv('au_ces_kl0_nm');
P('\nRecord coefficients (compiled object): EC %.4f, L1 %.4f, L2 %.4f, DF %.4f, kacc %g, hat_w %g, GN %.6f, rho_ib %.4f, sigma_nm_w %.6f, theta_kq %.6f\n', ...
  ec, l1, l2, df, kacc, hatw, gn, rho, snw, thk);
O = g('AU_IB_NM_O'); HAT = g('AU_IB_NM_HAT'); TGT = O + hatw*HAT; ELS = g('AU_ELS_L');
cT = max(abs(TGT - g('AU_IB_NM_TARGET')), [], 'omitnan'); cO = max(abs(O - (pv('au_binv_tar_const') + pv('au_binv_scale')*L(ELS, 1))), [], 'omitnan');
cD = max(abs(g('AU_DLN_IB1') - L(dl, 1)), [], 'omitnan');
P('CONTROLS: C-T max|O+hat_w*HAT - AU_IB_NM_TARGET| %.2e | C-O max|O - (const + scale*ELS(-1))| %.2e | C-D max|AU_DLN_IB1 - dlog IB(-1)| %.2e\n', cT, cO, cD);
assert(cT < 1e-10 && cO < 1e-10 && cD < 1e-10, 'inv_stock_t0: a frame control failed -- the dbase is not the block''s');
[E1, n1] = pe_eval(J, 'pe_ibnm_o', g, L, pv, struct()); [E2, n2] = pe_eval(J, 'pe_ibhat', g, L, pv, struct());
nh1 = sum(startsWith(pn, 'h_pac_binv_component1_')); nh2 = sum(startsWith(pn, 'h_pac_binv_component2_'));
P('C-PE parsed terms: pe_ibnm_o %d (object has %d h_pac_binv_component1_*), pe_ibhat %d (%d)\n', n1, nh1, n2, nh2);
assert(n1 == nh1 && n2 == nh2, 'inv_stock_t0: the pe parse does not cover every minted h');
Eo = E1 + gn*(L(O,1) - L(O,2));
host = @(tgt, Eh) dl - (ec*(L(tgt,1) - L(lib,1)) + l1*L(dl,1) + l2*L(dl,2) + Eo + hatw*Eh + df*g('AU_DF_G') + kacc*L(g('AU_Q_GAP'),1));
res = host(TGT, E2);
first = max(find(isfinite(lib), 1), find(kq == 1995*4, 1)) + 5;
cv = kq >= 2020*4 & kq <= 2021*4 + 3; base = (1:n)' >= first & isfinite(res);
SM = {'ex 2020-21 (PRIMARY)', base & ~cv; 'full', base; 'to 2019Q4', base & kq <= 2019*4 + 3};
P('host residual at the record: sd %.5f, mean %+.5f over %d q (primary); first row %dQ%d\n', std(res(SM{1,2})), mean(res(SM{1,2})), sum(SM{1,2}), floor(kq(first)/4), mod(kq(first),4)+1);

% ---- regressors
t1995 = find(kq == 1995*4, 1); tt = (1:n)';
S = log(g('AU_KB_NM')) - ELS; okS = isfinite(S) & tt >= t1995;
bS = [ones(sum(okS),1) tt(okS)]\S(okS); Sd = S - (bS(1) + bS(2)*tt); Sm = S - mean(S(okS));
u = g('AU_RKB_GAP')/uc;                                     % the proportional user-cost gap (percent per quarter over uc_k_ss: the P67C bridge)
Q2 = g('AU_Q_GAP');                                         % the record's: ELS - theta_kq*RKB/uc - log K - launch
Qs = ELS - sg*u - log(g('AU_KB_NM')); Qs = Qs - mean(Qs(okS));
cesk = sg/(sg-1)*log(1 - al + al*exp((sg-1)/sg*(log(g('AU_KB_NM')) - ELS - kl0))); ckm = cesk - mean(cesk(okS));
P('stock gap log(AU_KB_NM) - AU_ELS_L: trend %+.5f /q (de-trended on 1995Q1 on); launch value %.5f; sd de-trended %.4f; CES capital term sd %.4f\n', bS(2), S(find(isfinite(S),1,'last')), std(Sd(okS)), std(cesk(okS)));

% ---- PART 1 / PART 2
X1 = {'P1 pure stock gap, de-trended (lag 2) [F2 PRIMARY]', L(Sd,2), -1;
      'P2 pure stock gap, demeaned (lag 2)', L(Sm,2), -1;
      'P3 pure stock gap, de-trended (lag 1, host timing)', L(Sd,1), -1;
      'Q2 AU_Q_GAP theta_kq (lag 2) [F2 q form]', L(Q2,2), +1;
      'Q1 AU_Q_GAP theta_kq (lag 1, R242''s host term)', L(Q2,1), +1;
      'QS q gap at theta = sigma (lag 2)', L(Qs,2), +1;
      'PU stock gap de-trended and user cost (lag 2), jointly', [L(Sd,2) L(u,2)], -1};
for s = 1:size(SM, 1)
    P('\n=== PART 1: the residual at the record''s coefficients on each stock form -- %s\n', SM{s,1});
    rows = SM{s,2}; [~, ~, e0] = nwols(res(rows), ones(sum(rows),1), 4); T = sum(rows); bic0 = T*log(e0'*e0/T) + log(T);
    for k = 1:size(X1, 1)
        X = X1{k,2}; ok = rows & all(isfinite(X), 2); [b, se, e] = nwols(res(ok), [ones(sum(ok),1) X(ok,:)], 4); Tk = sum(ok);
        bic = Tk*log(e'*e/Tk) + (size(X,2)+1)*log(Tk); xtra = '';
        if size(X,2) > 1, xtra = sprintf(' | user cost %+.5f (t %+5.2f)', b(3), b(3)/se(3)); end
        P('  %-58s T %3d | b %+.5f (NW t %+5.2f)%s | implied target loading %+.3f (s.e. %.3f) | BIC %+.2f vs const-only %+.2f\n', X1{k,1}, Tk, b(2), b(2)/se(2), ...
          xtra, X1{k,3}*b(2)/ec, se(2)/ec, bic, bic0);
    end
    P('  -- PART 2 (indicative: EC free, the expectation held at the record''s h): dlog IB - E - L1 - L2 - DF on [gap, X]\n');
    yb = dl - (l1*L(dl,1) + l2*L(dl,2) + Eo + hatw*E2 + df*g('AU_DF_G')); gap = L(TGT,1) - L(lib,1);
    for k = [1 4]
        X = X1{k,2}; ok = rows & isfinite(yb) & isfinite(gap) & all(isfinite(X), 2); [b, se] = nwols(yb(ok), [ones(sum(ok),1) gap(ok) X(ok,:)], 4);
        P('     %-56s EC %+.4f (t %+5.2f) | b %+.5f (t %+5.2f) | loading %+.3f\n', X1{k,1}, b(2), b(2)/se(2), b(3), b(3)/se(3), X1{k,3}*b(3)/max(b(2), 1e-6));
    end
end

% ---- PART 3: the level-gap hat (finding 1)
G = g('AU_YHAT_NM_DEM')/wq; Y0 = g('AU_YHAT_NM');
P('\n=== PART 3: the business hat on the LEVEL market gap G = AU_YHAT_NM_DEM/au_w_qn_nm (finding 1)\n');
okg = isfinite(G) & isfinite(Y0) & tt >= t1995; bg = [ones(sum(okg),1) tt(okg)]\G(okg);
Gk = G(okg); Yk = Y0(okg); cc = corrcoef(Gk, Yk);
blq = regexp(fileread(fullfile(pwd, 'belief_core_vals.inc')), '(?m)^bc_lambda_q\s*=\s*([-+0-9.eE]+)', 'tokens', 'once');   % not in the joint's object
P('  G: trend %+.5f pp/q, sd %.4f, AR(1) %.3f | AU_YHAT_NM: sd %.4f, AR(1) %.3f | corr %.3f | the belief''s persistence bc_lambda_q %s\n', ...
  100*bg(2), std(Gk), ar1(Gk), std(Yk), ar1(Yk), cc(1,2), strjoin(blq, ''));
H = {'record (AU_YHAT_NM, own smoothing)', HAT;
     'level gap, own smoothing (INV_F1_S=own)', hatlaw(G, [], u*uc, rho, snw);
     'level gap, unsmoothed (INV_F1_S=0)', hatlaw(G, 'qd', u*uc, rho, snw)};
cH = max(abs(hatlaw(Y0, [], u*uc, rho, snw) - HAT), [], 'omitnan');
P('  C-H the hat law rebuilt on AU_YHAT_NM reproduces the dbase hat: max|diff| %.2e (seed: the first forcing value, as business_inv.m)\n', cH);
RH = cell(size(H, 1), 1);
for k = 1:size(H, 1)
    hk = H{k,2}; Ek = pe_eval(J, 'pe_ibhat', g, L, pv, struct('AU_IB_NM_HAT', hk)); Eok = pe_eval(J, 'pe_ibnm_o', g, L, pv, struct('AU_IB_NM_HAT', hk)) + gn*(L(O,1) - L(O,2));
    RH{k} = dl - (ec*(L(O + hatw*hk,1) - L(lib,1)) + l1*L(dl,1) + l2*L(dl,2) + Eok + hatw*Ek + df*g('AU_DF_G'));
end
P('  C-R the record row rebuilt through the same path reproduces the residual: max|diff| %.2e\n', max(abs(RH{1} - res), [], 'omitnan'));
for s = 1:size(SM, 1)
    ok = SM{s,2} & all(isfinite([RH{:}]), 2); T = sum(ok); P('  -- %s (T %d, common rows)\n', SM{s,1}, T);
    e0 = RH{1}(ok) - mean(RH{1}(ok)); ssr0 = e0'*e0;
    for k = 1:size(H, 1)
        e = RH{k}(ok) - mean(RH{k}(ok)); ssr = e'*e;
        P('     %-42s | residual sd %.5f | BIC change vs the record %+6.2f (same rows, same parameter count)\n', H{k,1}, std(e), T*log(ssr/ssr0));
    end
end

% ---- PART 4: the capital part of potential in the target (finding 3), and PART 5: the combinations
for s = 1:size(SM, 1)
    rows = SM{s,2}; P('\n=== PART 4 / 5 -- %s\n', SM{s,1});
    X = L(ckm, 2); ok = rows & isfinite(X); [b, se] = nwols(res(ok), [ones(sum(ok),1) X(ok)], 4);
    P('  PART 4 free loading on the CES capital term (lag 2): b %+.5f (NW t %+5.2f) -> phi = b/EC %+.3f (s.e. %.3f); t of phi against 1: %+.2f\n', b(2), b(2)/se(2), b(2)/ec, se(2)/ec, (b(2)/ec - 1)/(se(2)/ec));
    % PART 5: the F3 term is placed in the TARGET here (INV_F3_SITE=TARGET's form: the expectation's diff(AU_IB_NM_O(-1)) does not see it)
    C5 = {'record', 0, 0, HAT; 'F3 phi 1', 1, 0, HAT; 'F3 + F2q psi 0.35', 1, 0.35, HAT; 'F3 + F2q psi 1', 1, 1, HAT; 'F3 + F2q psi 1.5', 1, 1.5, HAT;
          'F2q psi 1 alone', 0, 1, HAT; 'F1 own + F3 + F2q psi 1', 1, 1, H{2,2}};
    R5 = cell(size(C5, 1), 1);
    for k = 1:size(C5, 1)
        hk = C5{k,4}; tg = O + hatw*hk + C5{k,2}*L(ckm,1) + C5{k,3}*L(Q2,1);
        Ek = pe_eval(J, 'pe_ibhat', g, L, pv, struct('AU_IB_NM_HAT', hk)); Eok = pe_eval(J, 'pe_ibnm_o', g, L, pv, struct('AU_IB_NM_HAT', hk)) + gn*(L(O,1) - L(O,2));
        R5{k} = dl - (ec*(L(tg,1) - L(lib,1)) + l1*L(dl,1) + l2*L(dl,2) + Eok + hatw*Ek + df*g('AU_DF_G'));
    end
    ok = rows & all(isfinite([R5{:}]), 2); T = sum(ok); e0 = R5{1}(ok) - mean(R5{1}(ok)); ssr0 = e0'*e0;
    for k = 1:size(C5, 1)
        e = R5{k}(ok) - mean(R5{k}(ok)); ssr = e'*e;
        P('  PART 5 %-28s T %3d | residual sd %.5f | BIC change vs the record %+6.2f (no parameter estimated)\n', C5{k,1}, T, std(e), T*log(ssr/ssr0));
    end
end
P('\nNOT COVERED: the dwelling hat (finding 1''s second law) -- Tier D only; the expectation is never re-minted here (h at the record''s EC).\n');
P('INV STOCK T0: DONE\n');
end

function [E, nt] = pe_eval(J, lhs, g, L, pv, over)
% value the joint's backward PAC expectation line `lhs` on history: h * X(-1), h * diff(X(-1)) and the constant; `over` replaces a series
tok = regexp(J, ['\n\t' lhs ' =  ([^\n]*);'], 'tokens', 'once'); assert(~isempty(tok), 'pe_eval: %s not found in the joint', lhs);
terms = strtrim(strsplit(tok{1}, '+')); E = 0; nt = 0;
for k = 1:numel(terms)
    tm = terms{k}; if isempty(tm), continue; end
    a = regexp(tm, '^(h_pac_\w+?)\*diff\((\w+)\(-1\)\)$', 'tokens', 'once'); b = regexp(tm, '^(h_pac_\w+?)\*(\w+)\(-1\)$', 'tokens', 'once');
    if ~isempty(a), x = ser(a{2}); E = E + pv(a{1})*(L(x,1) - L(x,2)); nt = nt + 1;
    elseif ~isempty(b), x = ser(b{2}); E = E + pv(b{1})*L(x,1); nt = nt + 1;
    else, assert(~isempty(regexp(tm, '^h_pac_\w+_constant$', 'once')), 'pe_eval: unparsed term %s', tm); E = E + pv(tm); nt = nt + 1; end
end
    function x = ser(nm), if isfield(over, nm), x = over.(nm); else, x = g(nm); end, end
end

function h = hatlaw(Y, form, rkb, rho, snw)
% the business hat law on history, seeded as business_inv.m seeds it (the first finite forcing value: a stationary start)
f = (1-rho)*(Y + snw*rkb);
if strcmp(form, 'qd'), f = (1-rho)*snw*rkb + Y - rho*[NaN; Y(1:end-1)]; end   % the hat's output part equals Y(-1) exactly
h = nan(size(f)); i0 = find(isfinite(f), 1); h(1:i0) = f(i0)/(1-rho);
for t = i0+1:numel(f), if isfinite(f(t-1)), h(t) = rho*h(t-1) + f(t-1); else, h(t) = h(t-1); end, end
end

function r = ar1(x), x = x(isfinite(x)); c = corrcoef(x(2:end), x(1:end-1)); r = c(1,2); end
function say(fid, varargin), fprintf(fid, varargin{:}); fprintf(varargin{:}); end
function v = col(db, nm), v = db.(nm).data; v = v(:); end
function r = ternary(c, a, b), if c, r = a; else, r = b; end, end
function [b, se, e] = nwols(y, X, L)
b = X\y; e = y - X*b; Xe = X.*e; S = Xe'*Xe;
for l = 1:L, Gm = Xe(l+1:end, :)'*Xe(1:end-l, :); S = S + (1 - l/(L+1))*(Gm + Gm'); end
V = pinv(X'*X)*S*pinv(X'*X); se = sqrt(diag(V));
end
