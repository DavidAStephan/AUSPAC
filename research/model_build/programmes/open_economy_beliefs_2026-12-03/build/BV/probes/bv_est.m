function bv_est()
% bv_est -- PROBE BV-P1, row BV1 of programme OB (register 1.-1238; specs/BV_SPEC.md sections 2, 3, 4 and 7). Run R2.
% A dd-frame estimator of the insulated belief core, EQUATION BY EQUATION in the reference's structure (E1, OLS), with the SUR read (E2)
% beside it. READ-ONLY on the repository: it writes only to the programme's evidence/ folder (or $BV_EV).
%
% Invocation (repo root, one MATLAB):  $AUSPAC_MATLAB -batch "addpath('<P>/build/BV/probes'); bv_est"
% Outputs:  evidence/BV_est.txt (the report), bv_est_A.json, bv_est_B.json (the adoption sets, DD units, belief_core_vals.inc names),
%           bv_est_resid.mat (structural residuals per set and the data sd per state, read by bv_pv.m for the Lyapunov moments).
% Token:    'PROBE BV-P1: DONE' (last line); a self-check failure is an ERROR before any estimate is read.
%
% THE FRAME. auspac/data/dbase.mat passed through belief_core_dbase(dbase, pprod), exactly as consumption.m:268/:273 build the frame the MINT
% copy of the core is defined in; never dbase_updated (which carries the SIMULATED copy's AU_BS_* histories and is read only by SC1-sim, SC2 and a
% FRAME-EXCEPTION for AU_PI_M if its mint-frame history is law-generated).
% SELF-CHECKS, in order, before any estimate is printed:
%   provenance: each of the fifteen states' source, first and last finite date, sd, asserted inside its unit class (consumption.m:589-590's house
%               bounds) for the eleven states the estimable rows read; AU_G_GAP, AU_PIBAR and the two lag states are printed (WARN only);
%   SC1-mint:   for every estimable row, the probe's own residual at the PORTED values (y - X*b_ported, its regressor code) equals the law residual
%               of belief_core_eqns.inc evaluated by an independent text evaluator (local_eval; it shares no code with local_row) to 1e-10;
%   SC1 PLANTS: the IS row without the /100 on the US gap, and with PI_GAP(-1) replaced by PI_GAP, must each FAIL SC1, or the probe stops;
%   SC1-sim:    the same identity on belief_state_eqns.inc and dbase_updated's AU_BS_* histories (the G-OMIT arm's frame);
%   SC2:        each row's state equals its AU_BS_* (or live) series in dbase_updated (a mismatch is printed with its dates; the row is not adopted);
%   a row whose law residual is identically zero is law-generated: NOT ESTIMABLE;
%   CIRCULARITY GUARD: a row whose regressand's mint-frame history comes from belief_core_dbase (its own ported law on observed forcing; the DW
%               branch's residual is (1-rho)*d(t-1), so SC1 cannot see it) is NOT ESTIMABLE, except AU_PI_M under the FRAME-EXCEPTION.
% STATISTICS, named exactly: t0 = b/se, t_anchor = (b - b_ported)/se, se the classical OLS standard error, dof T - k, critical value 1.96; a
% Newey-West (4 lags) t beside each, not used by the rule. PER COEFFICIENT (R89): |t0| >= 1.96 -> ESTIMATED; else the ported value is KEPT and the
% row re-fitted with it imposed (all insignificant ones at once, repeated until stable). A significant WRONG-SIGNED estimate is never overridden:
% its row goes FOR THE PRINCIPAL and is in no set. SET A: rows passing SC1, SC2, not law-generated, with an ESTIMATED coefficient and no principal
% flag (a row is adopted whole). SET B: the rows of A with an ESTIMATED coefficient whose |t_anchor| >= 1.96.
% NOT ESTIMATED, by ruling or construction (BV_SPEC section 2): phi_g / rho_g (the AU_G_GAP frozen-state verdict; phi_g is PRINTED in arm G-FREE),
% a1_i (imposed; read (i) prints it free), a2_i and psi_qm (zero restrictions), the weights, lambda_pibar, the constants.

t00 = tic;
here = fileparts(mfilename('fullpath'));
P = fileparts(fileparts(fileparts(here)));
REPO = P; for k = 1:4, REPO = fileparts(REPO); end
if ~isempty(getenv('BV_ROOT')), REPO = getenv('BV_ROOT'); end
EV = getenv('BV_EV'); if isempty(EV), EV = fullfile(P, 'evidence'); end
if ~isfolder(EV), mkdir(EV); end
dyn = getenv('AUSPAC_DYNARE'); if isempty(dyn), dyn = '/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'; end
addpath(dyn); dynare_config;
addpath(fullfile(REPO, 'auspac')); addpath(fullfile(REPO, 'auspac', 'blocks'));
fid = fopen(fullfile(EV, 'BV_est.txt'), 'w'); assert(fid > 0, 'bv_est: cannot write BV_est.txt in %s', EV);
pr = @(varargin) local_pr(fid, varargin{:});
pr('PROBE BV-P1 (bv_est.m) -- row BV1, programme OB (register 1.-1238; specs/BV_SPEC.md). Repository %s\n', REPO);
pr('run %s\n\n', char(datetime('now')));

% ---------------------------------------------------------------- the reference core (anchors) and its unit classes, READ, never typed
vtxt = fileread(fullfile(REPO, 'auspac', 'blocks', 'belief_core_vals.inc'));
assert(isempty(strfind(vtxt, 'ROW BV2 ESTIMATE OVERLAY')), 'bv_est: the live belief_core_vals.inc carries an estimate overlay; the anchors must be the reference core');
tk = regexp(vtxt, '(?m)^(bc_\w+)\s*=\s*([-+0-9.eE]+)\s*;', 'tokens');
V = struct(); for k = 1:numel(tk), V.(tk{k}{1}) = str2double(tk{k}{2}); end
assert(numel(fieldnames(V)) >= 40, 'bv_est: only %d bc_* values parsed', numel(fieldnames(V)));
dtxt = fileread(fullfile(REPO, 'auspac', 'blocks', 'belief_core_decl.inc'));
ct = regexp(dtxt, '(?m)^(AU_\w+)\s*//\s*\S+\s+(fraction|percent)', 'tokens');
CLS = containers.Map(); for k = 1:numel(ct), CLS(ct{k}{1}) = ct{k}{2}; end
ST = {'AU_YHAT_NM','AU_I_GAP','AU_I_GAP_LAG','AU_PI_GAP','AU_U_GAP','AU_QM_GAP','AU_YHAT_NMK_GAP','AU_YHAT_DW_GAP', ...
      'AU_S_GAP','AU_S_GAP_LAG','AU_G_GAP','AU_YHAT_US','AU_DPCOM','AU_PIBAR','AU_PI_M'};
assert(all(isKey(CLS, ST)) && CLS.Count == 15, 'bv_est: belief_core_decl.inc does not declare the fifteen core states with a unit class');
EM = fileread(fullfile(REPO, 'auspac', 'blocks', 'belief_core_eqns.inc'));
ES = fileread(fullfile(REPO, 'auspac', 'blocks', 'belief_state_eqns.inc'));
LAWM = local_laws(EM); LAWS = local_laws(ES);
assert(numel(fieldnames(LAWM)) == 15 && numel(fieldnames(LAWS)) == 12, 'bv_est: expected 15 mint laws and 12 simulated laws');

% ---------------------------------------------------------------- the frames
PJ = jsondecode(fileread(fullfile(REPO, 'auspac', 'ported', 'model_object.json')));
pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;
if exist('auspac_income_rho_lookup', 'file') == 2, pprod = auspac_income_rho_lookup(pprod); end   % as consumption.m:53 does before :273
db0 = dseries(fullfile(REPO, 'auspac', 'data', 'dbase.mat'));
dbm = belief_core_dbase(db0, pprod);
dbu = dseries(fullfile(REPO, 'auspac', 'data', 'dbase_updated.mat'));
qs = dbm.dates.strings; qs = qs(:);
Lg = @(x, k) [NaN(k, 1); x(1:end-k)];
F = struct(); SRC = struct();
for k = 1:numel(ST)
    n = ST{k};
    if ismember(n, dbm.name)
        F.(n) = dbm.(n).data;
        if ismember(n, db0.name), SRC.(n) = 'dbase.mat'; else, SRC.(n) = 'belief_core_dbase (its own ported law on observed forcing)'; end
    else
        assert(strcmp(n, 'AU_I_GAP_LAG'), 'bv_est: %s is neither on dbase.mat nor built by belief_core_dbase', n);
        F.AU_I_GAP_LAG = Lg(dbm.AU_I_GAP.data, 1); SRC.(n) = 'the exact lag of AU_I_GAP (built here)';
    end
end
BSMAP = {'AU_YHAT_NM','AU_BS_YHAT_NM'; 'AU_I_GAP','AU_BS_I_GAP'; 'AU_I_GAP_LAG','AU_BS_I_GAP_LAG'; 'AU_PI_GAP','AU_BS_PI_GAP'; ...
         'AU_U_GAP','AU_BS_U_GAP'; 'AU_QM_GAP','AU_BS_QM_GAP'; 'AU_YHAT_NMK_GAP','AU_BS_YHAT_NMK_GAP'; 'AU_YHAT_DW_GAP','AU_BS_YHAT_DW_GAP'; ...
         'AU_S_GAP','AU_BS_S_GAP'; 'AU_S_GAP_LAG','AU_BS_S_GAP_LAG'; 'AU_G_GAP','AU_BS_G_GAP'; 'AU_YHAT_US','AU_BS_YHAT_US'; ...
         'AU_DPCOM','AU_DPCOM'; 'AU_PIBAR','AU_PIBAR'; 'AU_PI_M','AU_PI_M'};
FS = struct(); GS = struct();
for k = 1:size(BSMAP, 1)
    assert(ismember(BSMAP{k,2}, dbu.name), 'bv_est: dbase_updated lacks %s', BSMAP{k,2});
    FS.(BSMAP{k,1}) = local_get(dbu, BSMAP{k,2}, qs); GS.(BSMAP{k,2}) = FS.(BSMAP{k,1});
end
% FRAME-EXCEPTION: AU_PI_M law-generated in the mint frame -> its row is read from dbase_updated (data, prices.m:850)
FX = F; pim_exc = ~ismember('AU_PI_M', db0.name);
if pim_exc, FX.AU_PI_M = FS.AU_PI_M; end
pr('FRAME: auspac/data/dbase.mat + belief_core_dbase (the mint frame), %s..%s, %d quarters; dbase_updated for SC1-sim, SC2%s\n\n', qs{1}, qs{end}, numel(qs), ...
   local_tern(pim_exc, ' and the AU_PI_M FRAME-EXCEPTION (its mint-frame history is its own ported law)', ''));

% ---------------------------------------------------------------- provenance and unit-class bounds (before any bridge)
GATED = {'AU_YHAT_NM','AU_S_GAP','AU_QM_GAP','AU_YHAT_NMK_GAP','AU_YHAT_DW_GAP','AU_I_GAP','AU_PI_GAP','AU_U_GAP','AU_YHAT_US','AU_DPCOM','AU_PI_M'};
pr('PROVENANCE (state, class, source, first..last finite, sd):\n');
SDD = nan(1, numel(ST));
for k = 1:numel(ST)
    n = ST{k}; x = F.(n); f = find(isfinite(x)); s = std(x(f)); SDD(k) = s;
    if strcmp(CLS(n), 'fraction'), lo = 1e-4; hi = 0.1; if strcmp(n, 'AU_DPCOM'), hi = 0.5; end
    else, lo = 0.05; hi = 100; end
    inb = s > lo && s < hi;
    pr('  %-16s %-8s %-58s %s..%s  sd %.6g  %s\n', n, CLS(n), SRC.(n), qs{f(1)}, qs{f(end)}, s, ...
       local_tern(inb, 'in class bounds', local_tern(ismember(n, GATED), 'OUT OF CLASS BOUNDS', 'WARN: outside the class bounds (not an estimable row state)')));
    if ismember(n, GATED)
        assert(inb, 'bv_est PROVENANCE: %s (%s) has sd %.6g outside (%g, %g) -- a unit-class error?', n, CLS(n), s, lo, hi);
    end
end
pr('  (AU_DPCOM upper bound 0.5: a quarterly log change of commodity prices; a x100 error gives sd of order 5)\n\n');

% ---------------------------------------------------------------- rows
ROWS = {'IS','AU_YHAT_NM'; 'QM','AU_QM_GAP'; 'PI','AU_PI_GAP'; 'U','AU_U_GAP'; 'I','AU_I_GAP'; 'US','AU_YHAT_US'; 'S','AU_S_GAP'; ...
        'DW','AU_YHAT_DW_GAP'; 'NMK','AU_YHAT_NMK_GAP'; 'DPCOM','AU_DPCOM'; 'PIM','AU_PI_M'};
o0 = struct('plant', '', 'g', 'imposed', 'a1free', false);
P8 = {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'}; P6 = P8(1:6);
dum = @(lst) double(cell2mat(cellfun(@(q) strcmp(qs, q), lst, 'UniformOutput', false)));
D8 = dum(P8); D6 = dum(P6); D0 = zeros(numel(qs), 0);
all_t = true(numel(qs), 1);
i19 = find(strcmp(qs, '2019Q4')); k19 = all_t; if ~isempty(i19), k19((i19+1):end) = false; end
i24 = find(strcmp(qs, '2024Q4')); k24 = all_t; if ~isempty(i24), k24((i24+1):end) = false; end

% SC1-mint (+ plants) and SC1-sim, SC2
pr('SELF-CHECK SC1 (the residual identity at the PORTED values, to 1e-10, where both are finite):\n');
RR = struct([]);
for r = 1:size(ROWS, 1)
    id = ROWS{r,1}; lhs = ROWS{r,2};
    Fr = F; if strcmp(id, 'PIM') && pim_exc, Fr = FX; end
    [y, X, nm, bp] = local_row(id, Fr, V, o0);
    ep = y - X*bp(:);
    el = Fr.(lhs) - local_eval(LAWM.(lhs), V, Fr);
    [ok1, d1, n1] = local_cmp(ep, el);
    lawgen = n1 > 0 && max(abs(el(isfinite(el)))) < 1e-12;
    pr('  SC1-mint %-6s %-16s %3d quarters, max |e_probe - e_law| %.2e -> %s%s\n', id, lhs, n1, d1, local_tern(ok1, 'PASS', 'FAIL'), ...
       local_tern(lawgen, '; the law residual is IDENTICALLY ZERO: LAW-GENERATED, NOT ESTIMABLE', ''));
    sim = '';
    if isfield(LAWS, ['AU_BS_' lhs(4:end)])
        o1 = o0; if strcmp(id, 'IS'), o1.g = 'omit'; end
        [ys, Xs, ~, bps] = local_row(id, FS, V, o1);
        es = ys - Xs*bps(:);
        bsn = ['AU_BS_' lhs(4:end)];
        els = GS.(bsn) - local_eval(LAWS.(bsn), V, GS);
        [oks, ds, ns] = local_cmp(es, els);
        sim = sprintf('SC1-sim (frame G-OMIT) %3d quarters, %.2e -> %s', ns, ds, local_tern(oks, 'PASS', 'FAIL'));
        pr('           %s\n', sim);
    else
        oks = true;
    end
    bsn2 = BSMAP{strcmp(BSMAP(:,1), lhs), 2};
    [sc2, sc2txt] = local_sc2(Fr.(lhs), FS.(lhs), qs);
    pr('  SC2      %-6s %-16s against dbase_updated %s: %s\n', id, lhs, bsn2, sc2txt);
    % CIRCULARITY GUARD (BV_SPEC section 2): a regressand whose mint-frame history belief_core_dbase BUILT from its own ported law is not data. SC1's
    % law-generated test sees it only when the construction IS the law (NMK, PIM); the AU_YHAT_DW_GAP branch (belief_core_dbase.m:88-102) filters
    % observed forcing, x(t) = rho_dw*x(t-1) + (1-rho_dw)*d(t-1), so its law residual is (1-rho_dw)*d(t-1), not zero, and the row would estimate
    % rho_dw on its own filter. Any such row is OUT of both sets, whatever SC1 says (dead today: dbase.mat ships AU_YHAT_DW_GAP and AU_YHAT_NMK_GAP).
    circ = strncmp(SRC.(lhs), 'belief_core_dbase', numel('belief_core_dbase')) && ~(strcmp(id, 'PIM') && pim_exc);
    if circ
        pr('  CIRCULAR %-6s %-16s the mint-frame history is built by belief_core_dbase from the ported law (%s): NOT ESTIMABLE, out of both sets\n', id, lhs, SRC.(lhs));
    end
    RR(r).id = id; RR(r).lhs = lhs; RR(r).sc1 = ok1 && oks; RR(r).lawgen = lawgen; RR(r).sc2 = sc2; RR(r).frame_exc = strcmp(id, 'PIM') && pim_exc; %#ok<AGROW>
    RR(r).circ = circ;
end
% the plants: SC1 must be able to FAIL
for pl = {'nobridge_us', 'lag_pi'}
    o2 = o0; o2.plant = pl{1};
    [y, X, ~, bp] = local_row('IS', F, V, o2);
    [okp, dp] = local_cmp(y - X*bp(:), F.AU_YHAT_NM - local_eval(LAWM.AU_YHAT_NM, V, F));
    pr('  SC1 PLANT %-12s (IS row): max |e_probe - e_law| %.2e -> %s\n', pl{1}, dp, local_tern(okp, 'PASSED (SC1 CANNOT FAIL)', 'FAILS, as required'));
    assert(~okp, 'PROBE BV-P1: SC1 did not fail on the planted %s error -- the self-check cannot see a wrong bridge or lag; stopping', pl{1});
end
for n = fieldnames(LAWM)'
    if ~ismember(n{1}, ROWS(:,2))
        e = F.(n{1}) - local_eval(LAWM.(n{1}), V, F); f = isfinite(e);
        pr('  law residual (no estimable row) %-16s %3d quarters, sd %.4g, max |e| %.3g\n', n{1}, sum(f), std(e(f)), max(abs(e(f))));
    end
end
pr('\n');

% ---------------------------------------------------------------- E1: OLS, primary arm (8 pandemic dummies), per-coefficient rule
pr('E1 OLS, EQUATION BY EQUATION (primary: one dummy per quarter 2020Q1..2021Q4; no intercept; restrictions as the reference)\n');
pr('  %-6s %-24s %10s %10s %9s %8s %8s %8s  %-9s %s\n', 'row', 'coefficient', 'ported', 'estimate', 'se', 't0', 't_anchor', 't_NW', 'status', 'T, window');
for r = 1:numel(RR)
    id = RR(r).id; Fr = F; if RR(r).frame_exc, Fr = FX; end
    [y, X, nm, bp] = local_row(id, Fr, V, o0);
    [C, U0] = local_cond(y, X, D8, all_t, bp, qs);
    RR(r).nm = nm; RR(r).bp = bp; RR(r).C = C; RR(r).U0 = U0;
    RR(r).principal = any(strcmp(C.status, 'ESTIMATED') & sign(C.b) ~= sign(bp) & bp ~= 0);
    for j = 1:numel(nm)
        pr('  %-6s %-24s %+10.5g %+10.5g %9.3g %+8.2f %+8.2f %+8.2f  %-9s %d, %s..%s\n', id, nm{j}, bp(j), C.b(j), C.se(j), C.t0(j), C.tA(j), C.tnw(j), ...
           C.status{j}, C.T, C.w1, C.w2);
    end
    pr('  %-6s unrestricted fit: %s; R2 %.3f, DW %.2f; intercept diagnostic %+.4g (t %+.2f)%s\n', id, ...
       strjoin(arrayfun(@(j) sprintf('%s %+.5g (t0 %+.2f, t_anchor %+.2f)', nm{j}, U0.b(j), U0.b(j)/U0.se(j), (U0.b(j) - bp(j))/U0.se(j)), 1:numel(nm), 'UniformOutput', false), '; '), ...
       U0.R2, U0.DW, U0.cb, U0.ct, local_tern(RR(r).principal, '   ** A SIGNIFICANT WRONG-SIGNED ESTIMATE: FOR THE PRINCIPAL (never overridden)', ''));
end
pr('\n');
% the arms
ARMS = {'q6 (the reference six dummies 2020Q1..2021Q2)', D6, all_t; 'none (no dummies)', D0, all_t; 'pre2020 (sample to 2019Q4)', D0, k19};
pr('ARMS (unrestricted fits; the rule reads the primary arm only):\n');
for r = 1:numel(RR)
    Fr = F; if RR(r).frame_exc, Fr = FX; end
    [y, X, nm] = local_row(RR(r).id, Fr, V, o0);
    for a = 1:size(ARMS, 1)
        A = local_ols(y, X, ARMS{a,2}, ARMS{a,3});
        pr('  %-6s %-46s %s (T %d)\n', RR(r).id, ARMS{a,1}, strjoin(arrayfun(@(j) sprintf('%s %+.5g (t %+.2f)', nm{j}, A.b(j), A.b(j)/A.se(j)), 1:numel(nm), 'UniformOutput', false), '; '), A.T);
    end
end
% the IS arms G-FREE and G-OMIT
pr('\nIS ARMS (the fiscal leg; phi_g and rho_g stay PORTED under the AU_G_GAP frozen-state verdict, frozen_states_pin.txt:34):\n');
[y, X] = local_row('IS', F, V, o0); Ui = local_ols(y, X, D8, all_t);
o3 = o0; o3.g = 'free'; [y, X, nm3, bp3] = local_row('IS', F, V, o3); Uf = local_ols(y, X, D8, all_t);
pr('  G-FREE: phi_g %+.5g (se %.3g, t0 %+.2f, t_anchor %+.2f against %.4g), T %d\n', Uf.b(4), Uf.se(4), Uf.b(4)/Uf.se(4), (Uf.b(4) - bp3(4))/Uf.se(4), bp3(4), Uf.T);
for j = 1:3
    sh = Uf.b(j) - Ui.b(j);
    pr('    %-14s imposed-phi_g %+.5g, G-FREE %+.5g, shift %+.3g (%.2f se)%s\n', nm3{j}, Ui.b(j), Uf.b(j), sh, abs(sh)/Ui.se(j), ...
       local_tern(abs(sh) > Ui.se(j), '   ** SHIFT > 1 SE: FOR THE PRINCIPAL', ''));
end
if abs(Uf.b(4)/Uf.se(4)) >= 1.96, pr('  ** phi_g is significant in G-FREE: FOR THE PRINCIPAL with the AU_G_GAP verdict cited (not adoptable here)\n'); end
o4 = o0; o4.g = 'omit'; [y, X] = local_row('IS', FS, V, o4); Uo = local_ols(y, X, D8, all_t);
pr('  G-OMIT (the simulated copy''s frame, AU_BS_G_GAP = 0): %s (T %d)\n\n', strjoin(arrayfun(@(j) sprintf('%s %+.5g (t %+.2f)', nm3{j}, Uo.b(j), Uo.b(j)/Uo.se(j)), 1:3, 'UniformOutput', false), '; '), Uo.T);

% ---------------------------------------------------------------- read (i) for the principal: a1_i free
o5 = o0; o5.a1free = true; [y, X, nm5, bp5] = local_row('I', F, V, o5); Ua = local_ols(y, X, D8, all_t);
pr('READ (i), FOR THE PRINCIPAL (not adoptable: a1_i is imposed, au_pac.mod:1121-1130): a1_i free %+.5g (se %.3g, t against 0.93 %+.2f); %s\n\n', ...
   Ua.b(1), Ua.se(1), (Ua.b(1) - bp5(1))/Ua.se(1), strjoin(arrayfun(@(j) sprintf('%s %+.5g (t %+.2f)', nm5{j}, Ua.b(j), Ua.b(j)/Ua.se(j)), 2:3, 'UniformOutput', false), '; '));

% ---------------------------------------------------------------- E2: SUR (feasible GLS), read only
pr('E2 SUR (feasible GLS, flat prior, unrestricted, primary dummies, common window), READ ONLY:\n');
use = find([RR.sc1] & ~[RR.lawgen] & ~[RR.circ]);
Ys = cell(1, numel(use)); Xs = Ys; Ns = Ys; okc = all_t;
for q = 1:numel(use)
    Fr = F; if RR(use(q)).frame_exc, Fr = FX; end
    [Ys{q}, Xs{q}, Ns{q}] = local_row(RR(use(q)).id, Fr, V, o0);
    okc = okc & isfinite(Ys{q}) & all(isfinite(Xs{q}), 2);
end
dz = any(D8(okc, :), 1); Dc = D8(okc, dz); Tc = sum(okc);
Eo = zeros(Tc, numel(use)); Zb = cell(1, numel(use)); Yb = [];
for q = 1:numel(use)
    Z = [Xs{q}(okc, :), Dc]; yq = Ys{q}(okc); bq = Z\yq; Eo(:, q) = yq - Z*bq; Zb{q} = Z; Yb = [Yb; yq]; %#ok<AGROW>
end
Sg = (Eo'*Eo)/Tc; Zbig = blkdiag(Zb{:}); W = kron(Sg\eye(numel(use)), eye(Tc));
Cv = (Zbig'*W*Zbig)\eye(size(Zbig, 2)); bs = Cv*(Zbig'*W*Yb); ses = sqrt(diag(Cv));
c0 = 0;
for q = 1:numel(use)
    kq = size(Zb{q}, 2); kx = numel(Ns{q});
    U0 = RR(use(q)).U0;
    pr('  %-6s %s\n', RR(use(q)).id, strjoin(arrayfun(@(j) sprintf('%s SUR %+.5g (se %.3g) | OLS %+.5g', Ns{q}{j}, bs(c0+j), ses(c0+j), U0.b(j)), 1:kx, 'UniformOutput', false), '; '));
    c0 = c0 + kq;
end
pr('  common window %d quarters (%d rows)\n\n', Tc, numel(use));

% ---------------------------------------------------------------- SC3 comparator (not a gate): the reference's window and OLS column
pr('SC3 COMPARATOR (not a gate): our unrestricted fit on the reference window (to 2024Q4, six dummies) beside data/pac_blocks/results_esat_bvar.matport.txt''s OLS column in dd units:\n');
REFMAP = {'lambda_q','IS','bc_lambda_q',1; 'sigma_q','IS','bc_sigma_q',1; 'delta','IS','bc_delta',1; 'phi_g_belief','IS','bc_phi_g_belief',1; ...
          'rho_qm','QM','bc_rho_qm_belief',1; 'psi_qm_wd','QM','bc_psi_qm_wd_belief',1; 'lambda_pi','PI','bc_lambda_pi_belief',1; ...
          'kappa_pi','PI','bc_kappa_pi_belief',1; 'beta_pc_m','PI','bc_beta_pc_m_belief',1; 'gamma_oil','PI','bc_gamma_oil_belief',1; ...
          'rho_u','U','bc_rho_u_gap',1; 'kappa_okun','U','bc_okun_coeff',1; 'alpha_i','I','bc_alpha_i_belief',1; ...
          'beta_u_belief','I','bc_beta_u_belief',1/100; 'lambda_q_us','US','bc_lambda_q_us_belief',1; 'rho_g_belief','',  'bc_rho_g_belief',1};
rt = fileread(fullfile(REPO, 'data', 'pac_blocks', 'results_esat_bvar.matport.txt'));
REF = struct();
rl = regexp(rt, '(?m)^(\w+)\s+([-0-9.]+)\s+([-0-9.]+)\s+([-0-9.]+)\s+([-0-9.]+)\s+([-0-9.]+)\s+([-0-9.]+)\s+([-0-9.]+)\s+\d+%', 'tokens');
for k = 1:numel(rl)
    REF.(rl{k}{1}) = struct('post', str2double(rl{k}{4}), 'model', str2double(rl{k}{6}), 'ols', str2double(rl{k}{7}), 'olst', str2double(rl{k}{8}));
end
FIT3 = struct();
for id = {'IS','QM','PI','U','I','US'}
    o6 = o0; if strcmp(id{1}, 'IS'), o6.g = 'free'; end
    [y, X, nm6] = local_row(id{1}, F, V, o6); A3 = local_ols(y, X, D6, k24);
    for j = 1:numel(nm6), FIT3.(nm6{j}) = [A3.b(j), A3.b(j)/A3.se(j), A3.T]; end
end
for k = 1:size(REFMAP, 1)
    rn = REFMAP{k,1}; dn = REFMAP{k,3};
    if ~isfield(REF, rn), pr('  %-14s not in the results file\n', rn); continue, end
    R0 = REF.(rn); fac = NaN; if R0.post ~= 0, fac = R0.model/R0.post*REFMAP{k,4}; end
    if isfield(FIT3, dn)
        f3 = FIT3.(dn); sg = sign(f3(1)) ~= sign(R0.ols);
        pr('  %-14s ours %+.5g (t %+.2f, T %d) | reference OLS %+.5g in dd units (t %+.2f)%s\n', rn, f3(1), f3(2), f3(3), R0.ols*fac, R0.olst, local_tern(sg, '   SIGN DIFFERS', ''));
    else
        pr('  %-14s (no dd row: frozen state) | reference OLS %+.5g in dd units (t %+.2f)\n', rn, R0.ols*fac, R0.olst);
    end
end
pr('\n');

% ---------------------------------------------------------------- sets A and B
for r = 1:numel(RR)
    est = strcmp(RR(r).C.status, 'ESTIMATED');
    why = '';
    if ~RR(r).sc1, why = 'SC1 failed'; elseif RR(r).lawgen, why = 'law-generated regressand';
    elseif RR(r).circ, why = 'circular: the regressand''s mint-frame history is built by belief_core_dbase from its own ported law'; elseif ~RR(r).sc2, why = 'SC2 failed (the state is not its dbase_updated history)';
    elseif RR(r).principal, why = 'a significant wrong-signed estimate: FOR THE PRINCIPAL'; elseif ~any(est), why = 'no coefficient significant against zero'; end
    RR(r).inA = isempty(why); RR(r).whyA = why;
    RR(r).inB = RR(r).inA && any(est & abs(RR(r).C.tA) >= 1.96);
end
pr('ADOPTION SETS (a row is adopted whole):\n');
for r = 1:numel(RR)
    pr('  %-6s set A: %-3s set B: %-3s %s\n', RR(r).id, local_tern(RR(r).inA, 'IN', 'out'), local_tern(RR(r).inB, 'IN', 'out'), ...
       local_tern(RR(r).inA, local_tern(RR(r).inB, '', '(no estimate rejects its anchor at 5 %)'), ['-- ' RR(r).whyA]));
end
SETV = struct('PORTED', V);
for sn = {'A', 'B'}
    Vs = V; ent = {};
    for r = 1:numel(RR)
        inS = RR(r).(['in' sn{1}]);
        for j = 1:numel(RR(r).nm)
            n = RR(r).nm{j}; C = RR(r).C;
            if inS && strcmp(C.status{j}, 'ESTIMATED')
                st = 'ESTIMATED'; v = C.b(j); rsn = 'R89: |t0| >= 1.96'; Vs.(n) = v;
            elseif inS
                st = 'KEPT'; v = RR(r).bp(j); rsn = 'R89: insignificant against zero, the ported value imposed (disclosed as calibrated)';
            else
                st = 'KEPT'; v = RR(r).bp(j); rsn = ['row not in set ' sn{1} ': ' local_tern(RR(r).inA, 'no estimate rejects its anchor', RR(r).whyA)];
            end
            ent{end+1} = struct('name', n, 'row', RR(r).id, 'value', v, 'ported', RR(r).bp(j), 'se', C.se(j), 't0', C.t0(j), 't_anchor', C.tA(j), ...
                                't_nw', C.tnw(j), 'T', C.T, 'window', [C.w1 '..' C.w2], 'status', st, 'reason', rsn); %#ok<AGROW>
        end
    end
    Vs.bc_okun_map = Vs.bc_okun_coeff * (Vs.bc_w_okun_m + Vs.bc_w_okun_nm + Vs.bc_w_okun_nmk) * 100;   % the generator's own formula
    SETV.(sn{1}) = Vs;
    local_json(fullfile(EV, ['bv_est_' sn{1} '.json']), sn{1}, ent);
    pr('  wrote bv_est_%s.json: %d ESTIMATED of %d coefficients\n', sn{1}, sum(cellfun(@(e) strcmp(e.status, 'ESTIMATED'), ent)), numel(ent));
end

% ---------------------------------------------------------------- residuals per set (structural, the mint laws at the set's values), for bv_pv.m
RES = struct('names', {ST}, 'sd_data', SDD, 'dropped', {P8});
cov19 = ismember(qs, P8);
for sn = {'PORTED', 'A', 'B'}
    Vs = SETV.(sn{1}); E = nan(numel(qs), numel(ST));
    for k = 1:numel(ST)
        n = ST{k}; Fr = F; if strcmp(n, 'AU_PI_M') && pim_exc, Fr = FX; end
        E(:, k) = Fr.(n) - local_eval(LAWM.(n), Vs, Fr);
    end
    E(:, ismember(ST, {'AU_I_GAP_LAG', 'AU_S_GAP_LAG'})) = 0;
    keep = all(isfinite(E), 2) & ~cov19;
    RES.(sn{1}) = E(keep, :);
    pr('  residuals %-6s %d common quarters (pandemic quarters dropped)\n', sn{1}, sum(keep));
end
save(fullfile(EV, 'bv_est_resid.mat'), 'RES');
pr('\nwrote %s, bv_est_A.json, bv_est_B.json, bv_est_resid.mat (%.0f s)\n', fullfile(EV, 'BV_est.txt'), toc(t00));
pr('PROBE BV-P1: DONE\n');
fclose(fid);
end

% ================================================================= local functions
function local_pr(fid, fmt, varargin)
s = sprintf(fmt, varargin{:}); fprintf(fid, '%s', s); fprintf('%s', s);
end

function s = local_tern(c, a, b)
if c, s = a; else, s = b; end
end

function y = local_get(db, n, qs)
x = db.(n); xd = x.dates.strings; xd = xd(:); d = x.data;
[tf, loc] = ismember(qs, xd); y = NaN(numel(qs), 1); y(tf) = d(loc(tf));
end

function E = local_laws(txt)
% the [name='X'] X = rhs; blocks of a generated .inc -> E.X = rhs (whitespace collapsed)
tk = regexp(txt, '\[name=''(AU_\w+)''\]\s*\n\s*(AU_\w+)\s*=\s*([^;]*);', 'tokens');
E = struct();
for k = 1:numel(tk)
    assert(strcmp(tk{k}{1}, tk{k}{2}), 'bv_est: the law tagged %s defines %s', tk{k}{1}, tk{k}{2});
    E.(tk{k}{2}) = strtrim(regexprep(tk{k}{3}, '\s+', ' '));
end
end

function v = local_eval(rhs, V, C)
% THE LAW EVALUATOR: the law's own text, bc_* names substituted from V, residuals zero, lags shifted; shares no code with local_row.
e = regexprep(rhs, '(?<!\w)res_\w+', '0');
nm = fieldnames(V); [~, o] = sort(cellfun(@numel, nm), 'descend'); nm = nm(o);
for k = 1:numel(nm)
    e = regexprep(e, ['(?<!\w)' nm{k} '(?!\w)'], sprintf('(%.17g)', V.(nm{k})));
end
LG = cell(1, 2);
for q = 1:2
    LG{q} = struct();
    for f = fieldnames(C)'
        x = C.(f{1}); LG{q}.(f{1}) = [NaN(q, 1); x(1:end-q)];
    end
end
e = regexprep(e, '(AU_\w+)\(-(\d)\)', 'LG{$2}.$1');
e = regexprep(e, '(?<![\w.])(AU_\w+)', 'C.$1');
e = strrep(strrep(e, '*', '.*'), '/', './');
assert(isempty(regexp(e, '(?<![\w.])bc_\w', 'once')), 'bv_est local_eval: an unsubstituted parameter in %s', e);
v = eval(e);
end

function [ok, d, n] = local_cmp(a, b)
f = isfinite(a) & isfinite(b); n = sum(f);
if n == 0, d = Inf; else, d = max(abs(a(f) - b(f))); end
ok = n >= 20 && d < 1e-10;
end

function [ok, txt] = local_sc2(a, b, qs)
ok = isequaln(a, b);
if ok, txt = 'isequaln: PASS'; return, end
bad = find(~((isnan(a) & isnan(b)) | (a == b)));
f = isfinite(a) & isfinite(b);
txt = sprintf('MISMATCH at %d quarters (%s..%s), max |diff| where both finite %.3g; the row is NOT adopted', numel(bad), qs{bad(1)}, qs{bad(end)}, max([0; abs(a(f) - b(f))]));
end

function [y, X, nm, bp] = local_row(id, F, V, opt)
% THE REGRESSOR BUILDER (BV_SPEC section 3): each fitted coefficient IS the model-unit value of belief_core_vals.inc; the bridge sits on the regressor.
Lg = @(x, k) [NaN(k, 1); x(1:end-k)];
switch id
    case 'IS'
        X = [Lg(F.AU_YHAT_NM, 1), -(Lg(F.AU_I_GAP, 1) - Lg(F.AU_PI_GAP, 1)), Lg(F.AU_YHAT_US, 1)/100];
        if strcmp(opt.plant, 'nobridge_us'), X(:, 3) = Lg(F.AU_YHAT_US, 1); end
        if strcmp(opt.plant, 'lag_pi'), X(:, 2) = -(Lg(F.AU_I_GAP, 1) - F.AU_PI_GAP); end
        nm = {'bc_lambda_q', 'bc_sigma_q', 'bc_delta'};
        switch opt.g
            case 'imposed', y = F.AU_YHAT_NM - V.bc_phi_g_belief*Lg(F.AU_G_GAP, 1);
            case 'free',    y = F.AU_YHAT_NM; X = [X, Lg(F.AU_G_GAP, 1)]; nm{end+1} = 'bc_phi_g_belief';
            case 'omit',    y = F.AU_YHAT_NM;
        end
    case 'QM'
        y = F.AU_QM_GAP; X = [Lg(F.AU_QM_GAP, 1), Lg(F.AU_YHAT_US, 1)/100]; nm = {'bc_rho_qm_belief', 'bc_psi_qm_wd_belief'};
    case 'PI'
        w = V.bc_w_qn_m*Lg(F.AU_QM_GAP, 1) + (V.bc_w_qn_nm + V.bc_w_qn_ag)*Lg(F.AU_YHAT_NM, 1) + V.bc_w_qn_nmk*Lg(F.AU_YHAT_NMK_GAP, 1) ...
          + V.bc_w_qn_dw*Lg(F.AU_YHAT_DW_GAP, 1);
        y = F.AU_PI_GAP; X = [Lg(F.AU_PI_GAP, 1), w, Lg(F.AU_PI_M, 1) - Lg(F.AU_PIBAR, 1), 100*Lg(F.AU_DPCOM, 1)];
        nm = {'bc_lambda_pi_belief', 'bc_kappa_pi_belief', 'bc_beta_pc_m_belief', 'bc_gamma_oil_belief'};
    case 'U'
        ws = V.bc_w_okun_m + V.bc_w_okun_nm + V.bc_w_okun_nmk;
        y = F.AU_U_GAP; X = [Lg(F.AU_U_GAP, 1), 100*ws*(V.bc_w_okun_m*F.AU_QM_GAP + V.bc_w_okun_nm*F.AU_YHAT_NM + V.bc_w_okun_nmk*F.AU_YHAT_NMK_GAP)];
        nm = {'bc_rho_u_gap', 'bc_okun_coeff'};
    case 'I'
        if opt.a1free
            y = F.AU_I_GAP; X = [Lg(F.AU_I_GAP, 1), Lg(F.AU_PI_GAP, 1), -F.AU_U_GAP]; nm = {'bc_a1_i', 'bc_alpha_i_belief', 'bc_beta_u_belief'};
        else
            y = F.AU_I_GAP - V.bc_a1_i*Lg(F.AU_I_GAP, 1); X = [Lg(F.AU_PI_GAP, 1), -F.AU_U_GAP]; nm = {'bc_alpha_i_belief', 'bc_beta_u_belief'};
        end
    case 'US'
        y = F.AU_YHAT_US; X = Lg(F.AU_YHAT_US, 1); nm = {'bc_lambda_q_us_belief'};
    case 'S'
        y = F.AU_S_GAP; X = Lg(F.AU_S_GAP, 1); nm = {'bc_rho_s_belief'};
    case 'DW'
        y = F.AU_YHAT_DW_GAP; X = Lg(F.AU_YHAT_DW_GAP, 1); nm = {'bc_rho_dw'};
    case 'NMK'
        y = F.AU_YHAT_NMK_GAP; X = [Lg(F.AU_YHAT_NMK_GAP, 1), Lg(F.AU_YHAT_US, 1)/100, Lg(F.AU_YHAT_NM, 1)];
        nm = {'bc_rho_nmk', 'bc_beta_nmk_xed', 'bc_beta_nmk_c'};
    case 'DPCOM'
        y = F.AU_DPCOM; X = Lg(F.AU_DPCOM, 1); nm = {'bc_rho_pcom'};
    case 'PIM'
        pss = V.bc_pi_ss_au;
        y = F.AU_PI_M - pss; X = [Lg(F.AU_PI_M, 1) - pss, (Lg(F.AU_S_GAP, 1) - Lg(F.AU_S_GAP, 2))/100]; nm = {'bc_rho_pm', 'bc_b_pm_s_belief'};
    otherwise
        error('bv_est: unknown row %s', id);
end
bp = cellfun(@(n) V.(n), nm);
end

function R = local_ols(y, X, D, keep)
kx = size(X, 2);
Z = [X, D]; ok = keep & isfinite(y) & all(isfinite(Z), 2);
Z = Z(ok, :); yy = y(ok);
dz = any(Z ~= 0, 1); dz(1:kx) = true; Z = Z(:, dz);
[T, k] = size(Z); b = Z\yy; e = yy - Z*b; s2 = (e'*e)/(T - k); iZ = (Z'*Z)\eye(k); se = sqrt(diag(s2*iZ));
S = zeros(k); for t = 1:T, S = S + e(t)^2*(Z(t, :)'*Z(t, :)); end
for l = 1:4
    wl = 1 - l/5;
    for t = (l+1):T, G = e(t)*e(t-l)*(Z(t, :)'*Z(t-l, :)); S = S + wl*(G + G'); end
end
senw = sqrt(diag(iZ*S*iZ));
Zc = [Z, ones(T, 1)]; bc = Zc\yy; ec = yy - Zc*bc; sec = sqrt(diag(((ec'*ec)/(T - k - 1))*((Zc'*Zc)\eye(k + 1))));
idx = find(ok);
R = struct('b', b(1:kx), 'se', se(1:kx), 'senw', senw(1:kx), 'T', T, 'e', e, 'R2', 1 - (e'*e)/sum((yy - mean(yy)).^2), ...
           'DW', sum(diff(e).^2)/(e'*e), 'i1', idx(1), 'i2', idx(end), 'cb', bc(end), 'ct', bc(end)/sec(end));
end

function [C, U0] = local_cond(y, X, D, keep, bp, qs)
% R89, per coefficient: |t0| >= 1.96 -> ESTIMATED; else the ported value is imposed and the row re-fitted (repeated until stable)
U0 = local_ols(y, X, D, keep);
k = numel(bp); imp = false(1, k); R = U0;
for it = 1:k + 1
    free = ~imp;
    if ~any(free), break, end
    R = local_ols(y - X(:, imp)*reshape(bp(imp), [], 1), X(:, free), D, keep);   % reshape: a scalar bp indexed by false(1,1) is 0x0, not 0x1 (RUN-1 S1 crash on the US row)
    fi = find(free); sig = abs(R.b ./ R.se) >= 1.96;
    nimp = imp; nimp(fi(~sig)) = true;
    if isequal(nimp, imp), break, end
    imp = nimp;
end
C.b = bp; C.se = nan(1, k); C.tnw = nan(1, k); C.status = repmat({'KEPT'}, 1, k);
C.t0 = (U0.b ./ U0.se)'; C.tA = ((U0.b - bp(:)) ./ U0.se)';         % for a KEPT coefficient: the unrestricted fit's statistics, printed
C.tnw = (U0.b ./ U0.senw)';
if any(~imp)
    fi = find(~imp);
    C.b(fi) = R.b'; C.se(fi) = R.se'; C.t0(fi) = (R.b ./ R.se)'; C.tA(fi) = ((R.b - bp(fi)') ./ R.se)'; C.tnw(fi) = (R.b ./ R.senw)';
    C.status(fi) = {'ESTIMATED'};
end
C.se(imp) = U0.se(imp)';
C.T = R.T; C.w1 = qs{R.i1}; C.w2 = qs{R.i2};
end

function local_json(path, setname, ent)
num = @(x) local_tern(isfinite(x), sprintf('%.17g', x), 'null');
s = sprintf('{\n "set": "%s",\n "written_by": "bv_est.m (PROBE BV-P1)",\n "units": "dd (belief_core_vals.inc names; bc_okun_coeff in okun_coeff units, okun_map = okun_coeff*(w_okun sum)*100)",\n "coefficients": [\n', setname);
for k = 1:numel(ent)
    e = ent{k};
    s = [s sprintf(['  {"name": "%s", "row": "%s", "value": %s, "ported": %s, "se": %s, "t0": %s, "t_anchor": %s, "t_nw": %s, "T": %d, ' ...
                    '"window": "%s", "status": "%s", "reason": "%s"}%s\n'], e.name, e.row, num(e.value), num(e.ported), num(e.se), num(e.t0), ...
                    num(e.t_anchor), num(e.t_nw), e.T, e.window, e.status, strrep(e.reason, '"', ''''), local_tern(k < numel(ent), ',', ''))]; %#ok<AGROW>
end
s = [s sprintf(' ]\n}\n')];
f = fopen(path, 'w'); assert(f > 0, 'bv_est: cannot write %s', path); fprintf(f, '%s', s); fclose(f);
end
