% AUSPAC import block — PRODUCTION'S GROWTH-FORM ECM, term for term (rule P64 under
% RE-ORDER RULE R3; register §1.-146/-153). Runs with CWD = auspac/blocks/, after every
% block producing a component of the weighted demand index. Cherrypicks to
% ../simulation/estimation/imports/. The block is no longer a PAC host (imports.mod's
% header says why); nothing is fitted by NLS. The estimated objects are the target's OLS
% constant and (FREE-FIRST, then imposed) the long-run elasticity.
%
% ⚠ THE LONG-RUN IMPORT ELASTICITY IS 1 BY PRINCIPAL RULING (2026-08-20). It is an
% IMPOSED THEORY TARGET, not an estimate. This script still estimates it FREELY first
% and reports that number beside the imposed one — the free estimate on the RIGHT OBJECT
% is evidence (§1.-77's au_emp_scale doctrine).
%
% ⚠⚠ PROVENANCE: the report tags the host speeds PORTED, AU_G_IAD's history DERIVED (a
% varexo since S2 — seam-asserted, not assigned), the constant ESTIMATED,
% au_m_abs / gamma_m_w / chi_m_cyc_w IMPOSED (Check V).

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
dbase.AU_M_tmp = log(dbase.AU_M);
% ROW OE1 (c), programme OB, register 1.-1238 (specs/OE1_SPEC.md section 2 (c)): the import target's level step. ONE named date (P1's rule-A date); asserted before PASS 1 to be the
% least-squares date on the target's own rows. History: 0 before it, 1 from it; the projection holds the launch value 1 (auspac_baseline).
oe1_break = dates('2022Q1');
oe1_kb = find(dbase.dates == oe1_break); assert(numel(oe1_kb) == 1, 'imports ROW OE1: the step date %s is not a quarter of the dbase', char(oe1_break));
oe1_s = zeros(dbase.nobs, 1); oe1_s(oe1_kb:end) = 1;
dbase.AU_M_SHIFT = dseries(oe1_s, dbase.dates(1), 'AU_M_SHIFT');
% ⭐ ROW 3.5m: the two relative import prices' HISTORY, from prices.m's levels (pilot 7c), BEFORE dyn_ols reads the target.
dbase.AU_RPM_NE_GAP = dseries((dbase.AU_P_M_NE_L.data + dbase.AU_P_STAR_L.data - dbase.AU_P_QNM_L.data)/100, dbase.dates(1), 'AU_RPM_NE_GAP');   % ROW PC0-prime (register 1.-564)
dbase.AU_RPM_E_GAP  = dseries((dbase.AU_P_M_E_L.data  + dbase.AU_P_STAR_L.data - dbase.AU_P_QNM_L.data)/100, dbase.dates(1), 'AU_RPM_E_GAP');
assert(sum(isfinite(dbase.AU_RPM_NE_GAP.data)) > auspac_min_obs(40) && sum(isfinite(dbase.AU_RPM_E_GAP.data)) > auspac_min_obs(40), ...
       'imports ROW 3.5m: the relative import price histories are empty -- the target would be fitted on nothing');

ok       = find(isfinite(dbase.AU_M.data) & isfinite(dbase.AU_IAD_L.data) ...
              & isfinite(dbase.AU_P_M_NE_L.data) & isfinite(dbase.AU_P_M_E_L.data) & isfinite(dbase.AU_P_QNM_L.data) ...   % ROW 3.5m
              & isfinite(dbase.AU_Y_GAP.data) ...
              & isfinite(dbase.AU_YHAT_NM_DEM.data));   % M6 S1
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));

if isfolder(sprintf('%s/+imports', pwd())), rmdir('+imports', 's'); end
if isfolder(sprintf('%s/imports', pwd())), rmdir('imports', 's'); end

dynare('imports', 'nopreprocessoroutput', 'notime')

% ======================================================================
% CHECK A — THE PORT REPRODUCES PRODUCTION'S OWN WEIGHTS, BIT FOR BIT (§1.-78,
% unchanged at P64). Both sides are read, neither assumed: AUSPAC's from the compiled
% block just built, production's from auspac/ported/model_object.json (READ ONLY — R6).
% ======================================================================
PJ = jsondecode(fileread(fullfile('..', '..', 'auspac', 'ported', 'model_object.json')));
pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;
pprod = auspac_fuel_lookup(pprod);   % ROW FW (register §1.-1117): w_m_e, w_m_ne read the ABS fuel share

N_full = pval('N_iad_tw');   % includes the ig leg, exactly as production's N_iad_ne does
chkA = { ...
  'w_iad_ne_c',   pval('mu_iad_c')  *pval('iad_w_c') /N_full; ...
  'w_iad_ne_ib',  pval('mu_iad_ib') *pval('iad_w_ib')/N_full; ...
  'w_iad_ne_ih',  pval('mu_iad_ih') *pval('iad_w_ih')/N_full; ...
  'w_iad_ne_g',   pval('mu_iad_g')  *pval('iad_w_gc')/N_full; ...
  'w_iad_ne_x',   pval('mu_iad_x')  *pval('iad_w_x') /N_full; ...
  'w_iad_ne_ig',  pval('mu_iad_ig') *pval('iad_w_gi')/N_full; ...
  's_iad_ne_ibm', pval('om_iad_ibm')*pval('iad_w_ib')/N_full};
chkA_worst = 0; chkA_worstname = '';
for a = 1:size(chkA,1)
    d = abs(chkA{a,2} - pprod(chkA{a,1}));
    if d > chkA_worst, chkA_worst = d; chkA_worstname = chkA{a,1}; end
end
okA = chkA_worst < 1e-14;

% CHECK B — the six AUSPAC weights sum to ONE (what makes "unit elasticity" a restriction
% on the index rather than on the index times an arbitrary scale).
% ⭑ SEVEN weights since M5 STEP B+C: ig is UN-FOLDED onto its own series AU_IG.
W6 = [pval('w_iad_c') pval('w_iad_ibnm') pval('w_iad_ibm') ...
      pval('w_iad_ih') pval('w_iad_g') pval('w_iad_x') pval('w_iad_ig')];
okB = abs(sum(W6) - 1) < 1e-14;

% CHECK C — the .mod weights and ../iad_weights.m agree (the duplication's other guard
% is pilot_gate WALL 10).
iw   = iad_weights();
okC  = max(abs(W6 - [iw.c iw.ibnm iw.ibm iw.ih iw.g iw.x iw.ig])) < 1e-14;
WX = [pval('w_iad_xres') pval('w_iad_xnr') pval('w_iad_xag')];   % ROW IS8 (programme IS batch B, register §1.-1141; review M5): the export leg's three sub-weights
okC  = okC && max(abs(WX - [iw.xres iw.xnr iw.xag])) < 1e-14 && abs(sum(WX) - pval('w_iad_x')) < 1e-14;
assert(okC, 'imports CHECK C: the .mod index weights (incl. the ROW IS8 export split) disagree with ../iad_weights.m');

% CHECK D — M5 STEP B+C. The UN-FOLDED ib_nm leg and the ig leg must now each equal
% production's own compiled weight, which the FOLDED version could not: folding made
% w_iad_ibnm an AUSPAC-only number with no production counterpart. ⭑ This is the assertion
% the fold was hiding.
okD = abs((iw.ibnm + iw.ibm) - pprod('w_iad_ne_ib')) < 1e-14 ...
   && abs(iw.ig               - pprod('w_iad_ne_ig')) < 1e-14;

% CHECK E — M5 STEP B+C, GATE 1. The ENERGY weight set reproduces production's
% w_iad_e_* and N_iad_e. `iad_e` (au_pac.mod:2996) is an EQUATION, not a series: it
% needed no import-volume data, which is why the 1.1%% residue was never a DATA: row.
chkE = { 'w_iad_e_c',  iw.e.c; 'w_iad_e_ib', iw.e.ibnm + iw.e.ibm; ...
         'w_iad_e_ih', iw.e.ih; 'w_iad_e_g',  iw.e.g; ...
         'w_iad_e_x',  iw.e.x;  'w_iad_e_ig', iw.e.ig; 'N_iad_e', iw.Ne };
chkE_worst = 0; chkE_worstname = '';
for a = 1:size(chkE,1)
    d = abs(chkE{a,2} - pprod(chkE{a,1}));
    if d > chkE_worst, chkE_worst = d; chkE_worstname = chkE{a,1}; end
end
okE = chkE_worst < 1e-14;

assert(okA && okB && okC && okD && okE, ...
    ['imports: I-O weight port failed (A %d worst %.3e on %s | B %d sum %.16f | C %d' ...
     ' | D %d | E %d worst %.3e on %s)'], ...
    okA, chkA_worst, chkA_worstname, okB, sum(W6), okC, okD, okE, chkE_worst, chkE_worstname);

% ---- PORT: the host speeds, READ from model_object.json (never typed) -----------------
assert(pprod('beta_m_ne') == 1, 'imports: production beta_m_ne is not 1 — the elasticity map is void.');
% ⭐ ROW N1.0b / R69 (register §1.-464): au_g_m takes the AUSPAC's own derived BGP rate. ⛔ The
% g_iad_val seam below is NOT touched — it re-derives Sum_i w_iad_i*g_i against the AU_G_IAD
% HISTORY, which is production's g_y/100 by the S2 paired-seam ruling and stays so.
g_bgp_n10b = auspac_bgp_rate();
port_m = struct( ...
    'au_ecm_pac_m', pprod('b0_m_ne'), ...
    'au_m_pac_L1',  pprod('b1_m_ne'), ...
    'au_g_m',       g_bgp_n10b, ...        % ROW N1.0b / R69: AUSPAC's own BGP, not production's g_m
    ... % ⭑ LADDER ROW 2.1 (2026-09-03): the composite's two weights, au_pac.mod:1699-1700.
    ... % Both PERCENT-on-PERCENT, factor 1, no bridge.
    'au_wm_ne',     pprod('w_m_ne'), ...
    'au_wm_e',      pprod('w_m_e'), ...
    'au_gamma_m_ne_w', pprod('w_m_ne')*pprod('gamma_m_pne'), ...   % ROW 3.5m: DERIVED, au_pac.mod:1699 x :3008
    'au_gamma_m_e_w',  pprod('w_m_e')*pprod('gamma_m_pe'));        % ROW 3.5m: DERIVED, au_pac.mod:1700 x :3028
% The index's own steady HISTORY growth, DERIVED from the six shipped weights and
% production's component drifts (all %/q -> /100). [superseded] until S2 (Stage 2,
% 2026-08-31, PREREG_S2_IAD_SEAM.md) this was assigned to the parameter au_g_iad; the
% de-drift rate is now the varexo AU_G_IAD, and the derivation is KEPT as the SEAM CHECK:
% the dbase series must equal this derived value at every quarter (the equation and the
% history must agree — AU_IAD_L's deviation leg has its de-drift in the exo now).
g_iad_val = (pval('w_iad_c')*pprod('g_c') + (pval('w_iad_ibnm')+pval('w_iad_ibm'))*pprod('g_ib') ...
           + pval('w_iad_ih')*pprod('g_ih') + pval('w_iad_g')*pprod('g_g') ...
           + pval('w_iad_x')*pprod('g_x') + pval('w_iad_ig')*pprod('g_g')) / 100;
for fn = fieldnames(port_m)', set_param_value(fn{1}, port_m.(fn{1})); end
giadh_m = dbase.AU_G_IAD.data;
assert(all(abs(giadh_m(isfinite(giadh_m)) - g_iad_val) < 1e-12), ...
       'imports: dbase AU_G_IAD history does not equal the derived SUM_i w_iad_i*g_i/100 — the paired seam broke');
port_ok = true;
for fn = fieldnames(port_m)'
    port_ok = port_ok && abs(pval(fn{1}) - port_m.(fn{1})) < 1e-12;
end

% ======================================================================
% ⭑⭑⭑ LADDER ROW 2.1 / PHASE C STEP 2 (2026-09-03) -- THE COMPOSITE AU_PI_M, ITS CONTROLS.
% Prereg research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PREREG_2_1_PI_M_THETA_RER_JOINT.md. The EQUATION lives
% in imports.mod (above); the HISTORY was composed in prices.m at PILOT 7c, upstream of every
% consumer (§1.-265(4)/§1.-266(1)). What this block owns is the assertion that the two agree.
% ⭐ CONTROL C2-C2 -- the weights SUM TO ONE on production's values. A composite whose weights do
% not sum to one changes the steady state, and the SS (= pi_ss_au, structurally) is the whole
% reason the flip is worth making. Can be seen to fail: it is production's arithmetic.
assert(abs(pprod('w_m_ne') + pprod('w_m_e') - 1) < 1e-12, ...
    'imports ROW 2.1 (C2-C2): production''s w_m_ne + w_m_e = %.15g, not 1', pprod('w_m_ne') + pprod('w_m_e'));
% ⭐ CONTROL C2-C1 (cross-block) -- dbase.AU_PI_M satisfies THIS block's live equation at THIS
% block's live weights, over the WHOLE series (§6's sharpened form: not the region a loop wrote).
% If prices.m composed it with different weights, or a later block overwrote it, this fires.
c21_lhs = dbase.AU_PI_M.data;
c21_rhs = pval('au_wm_ne')*dbase.AU_PI_M_NE.data + pval('au_wm_e')*dbase.AU_PI_M_E.data;
c21_d   = c21_lhs - c21_rhs; c21_d = c21_d(isfinite(c21_d));
assert(~isempty(c21_d) && max(abs(c21_d)) < 1e-12, ...
    ['imports ROW 2.1 (C2-C1): dbase.AU_PI_M does not satisfy au_wm_ne*AU_PI_M_NE + au_wm_e*AU_PI_M_E ' ...
     'at the block''s live weights (max |diff| %.3e over %d finite quarters). The history and the ' ...
     'equation have diverged -- fix the construction in prices.m, not a pin.'], max(abs(c21_d)), numel(c21_d));
% ⭐ CONTROL C2-C9 -- the composite is NaN in EXACTLY the quarters AU_PI_M_NE is (§8.4: a
% residual-free identity has nothing to absorb a fabricated quarter).
assert(isequal(isfinite(c21_lhs), isfinite(dbase.AU_PI_M_NE.data)), ...
    'imports ROW 2.1 (C2-C9): AU_PI_M''s NaN pattern differs from AU_PI_M_NE''s -- a quarter was fabricated or dropped');
% ⭐ CONTROL C2-C5 -- Check D / §8.8, both directions, over the LIVE parameter list.
all_pn_m = pnames();
for k = {'au_wm_ne', 'au_wm_e'}
    for j = 1:numel(all_pn_m)
        if strcmp(all_pn_m{j}, k{1}), continue; end
        assert(isempty(strfind(all_pn_m{j}, k{1})) && isempty(strfind(k{1}, all_pn_m{j})), ...
            ['imports ROW 2.1 (C2-C5): parameter name collision -- %s and %s are in a SUBSTRING ' ...
             'relation and dyn_ols resolves by substring (Check D). Rename one.'], k{1}, all_pn_m{j});
    end
end
% ⭐ CONTROL C2-C6 -- RULE 15 in the block: the name is in imports.mod AND in the cherrypick list
% below (asserted on this file's own text, the prices.m A-C7 idiom).
assert(~isempty(regexp(fileread('imports.mod'), '\[name=''AU_PI_M''\]', 'once')), ...
    'imports ROW 2.1 (C2-C6): AU_PI_M has no equation in imports.mod');
assert(numel(strfind(fileread([mfilename('fullpath') '.m']), '''AU_PI_M''')) >= 2, ...
    ['imports ROW 2.1 (C2-C6): AU_PI_M is not in this file''s cherrypick list. aggregate() will ' ...
     'resolve it EXOGENOUS-FROM-DBASE and every wall will pass on a frozen channel. RULE 15.']);
% ======================================================================

% ======================================================================
% THE TARGET ELASTICITY — free first, then imposed (§1.-78 doctrine, unchanged).
% PASS 1, FREE on the weighted index.
% ======================================================================
% ROW OE1 (c), programme OB, register 1.-1238: the date assert. The levels regression of log M less the imposed target terms on a constant and the step, over the target's
% own rows (rangeOLS less its first quarter: dyn_ols slices ds(rangeOLS), so the (-1) of that quarter falls outside it -- oe1_probe.m SC7),
% dates from row 20 to row T-12 of those rows (oe1_probe.m rule A). The smallest sum of squares must be at oe1_break.
assert(abs(pval('au_m_abs') - 1) < 1e-15, 'imports ROW OE1: au_m_abs is not the imposed 1 at the date search');
oe1_yh = dbase.AU_YHAT_NM_DEM.data; oe1_yh = [NaN; oe1_yh(1:end-1)];
oe1_y = log(dbase.AU_M.data) - (pval('au_m_abs')*dbase.AU_IAD_L.data + pval('au_gamma_m_ne_w')*dbase.AU_RPM_NE_GAP.data ...
      + pval('au_gamma_m_e_w')*dbase.AU_RPM_E_GAP.data + pval('chi_m_cyc_w')*oe1_yh);
oe1_in = false(dbase.nobs, 1); oe1_in((find(dbase.dates == rangeOLS(1)) + 1):find(dbase.dates == rangeOLS(end))) = true;
oe1_r = find(oe1_in & isfinite(oe1_y)); assert(numel(oe1_r) > auspac_min_obs(60) && all(diff(oe1_r) == 1), 'imports ROW OE1: the target rows are not one contiguous block');
oe1_ssr = inf(dbase.nobs, 1);
for oe1_i = oe1_r(20):oe1_r(end - 12)
    oe1_X = [ones(numel(oe1_r), 1), double(oe1_r >= oe1_i)]; oe1_e = oe1_y(oe1_r) - oe1_X*(oe1_X\oe1_y(oe1_r)); oe1_ssr(oe1_i) = oe1_e'*oe1_e;
end
[~, oe1_imin] = min(oe1_ssr);
assert(oe1_imin == oe1_kb, 'imports ROW OE1: the least-squares step date on the target rows is %s, not the named %s -- re-read oe1_probe.m before changing the date', ...
       char(dbase.dates(oe1_imin)), char(oe1_break));
oe1_pn = pnames();
for oe1_j = 1:numel(oe1_pn)
    if strcmp(oe1_pn{oe1_j}, 'au_imp_tar_shift'), continue, end
    assert(isempty(strfind(oe1_pn{oe1_j}, 'au_imp_tar_shift')) && isempty(strfind('au_imp_tar_shift', oe1_pn{oe1_j})), ...
           'imports ROW OE1: au_imp_tar_shift and %s are in a SUBSTRING relation; dyn_ols resolves by substring (Check D)', oe1_pn{oe1_j});
end
dyn_ols(dbase, {}, {'AU_IMP_TARGET'}, {}, {{'au_imp_tar_const', 'au_imp_tar_shift', 'au_m_abs'}}, rangeOLS);   % ROW OE1 (c), programme OB, register 1.-1238: the step beside the constant
free_abs   = pval('au_m_abs');
free_const = pval('au_imp_tar_const');
pn         = oo_.ols.AU_IMP_TARGET.param_idxs;
ia         = find(pn == find(strcmp(M_.param_names, 'au_m_abs')), 1);
free_se    = oo_.ols.AU_IMP_TARGET.stderr(ia);
free_R2    = oo_.ols.AU_IMP_TARGET.R2;

% PASS 2, IMPOSED. au_m_abs fixed at the ruling; dyn_ols fits the constant under the
% restriction and writes back the fitted AU_M_O carrying the IMPOSED elasticity.
imposed_abs = 1.00;
M_.params(strcmp(M_.param_names, 'au_m_abs')) = imposed_abs;
dbase = dyn_ols(dbase, {'AU_IMP_TARGET', 'AU_M_O'}, {'AU_IMP_TARGET'}, {}, ...
                {{'au_imp_tar_const', 'au_imp_tar_shift'}}, rangeOLS);   % ROW OE1 (c), programme OB, register 1.-1238: the step beside the constant, the elasticity imposed
oe1_pi = find(oo_.ols.AU_IMP_TARGET.param_idxs == find(strcmp(M_.param_names, 'au_imp_tar_shift')), 1); oe1_shift_se = oo_.ols.AU_IMP_TARGET.stderr(oe1_pi);   % a SCALE (levels regression)
imp_const = pval('au_imp_tar_const');
imp_R2    = oo_.ols.AU_IMP_TARGET.R2;
assert(abs(pval('au_m_abs') - imposed_abs) < 1e-15, 'imports: the imposed elasticity did not stick');

% Perceived-law companion (standalone-only; balances the tmp/rename pair — not shipped).
dyn_ols(dbase, {}, {'AU_M_O'}, {}, {{'au_m_o_drift', 'au_m_o_ar_L1'}}, rangeOLS);

dbase.res_AU_M = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_M');

% ---- ROW E1-m (register 1.-603): R89. Both speeds fitted by OLS in the equation's own form (classical s.e., dyn_ols's convention);
% an insignificant one keeps its ported value and the other is re-fitted conditional on it. Adoption iff |t| >= 1.96.
lmE = log(dbase.AU_M(rangeOLS).data); lmL = log(dbase.AU_M(rangeOLS-1).data); lmL2 = log(dbase.AU_M(rangeOLS-2).data); gmE = pval('au_g_m')/100;
yE = (lmE - lmL) - gmE - (dbase.AU_IAD_L(rangeOLS).data - dbase.AU_IAD_L(rangeOLS-1).data - dbase.AU_G_IAD(rangeOLS).data);
XE = [dbase.AU_M_O(rangeOLS-1).data - lmL, (lmL - lmL2) - gmE];
kE = isfinite(yE) & all(isfinite(XE), 2); yE = yE(kE); XE = XE(kE, :);
bE = XE \ yE; eE = yE - XE*bE; tE = bE ./ sqrt(diag(((eE'*eE)/(numel(yE) - 2))*inv(XE'*XE)));
assert(numel(yE) > auspac_min_obs(40) && all(isfinite(tE)), 'imports ROW E1-m: the OLS did not return');
liveE = [port_m.au_ecm_pac_m; port_m.au_m_pac_L1]; sigE = abs(tE) >= 1.96; bC = bE; tC = tE;
if any(sigE) && ~all(sigE)   % the two-step: hold the insignificant speed, re-fit the other conditional on it
    j = find(sigE); i0 = find(~sigE); yC = yE - XE(:, i0)*liveE(i0); xC = XE(:, j);
    bj = xC \ yC; ej = yC - xC*bj; tj = bj / sqrt(((ej'*ej)/(numel(yC) - 1))/(xC'*xC)); bC(j) = bj; tC(j) = tj;
    sigE(j) = abs(tj) >= 1.96;
end
tagN = {'joint OLS', 'joint OLS'}; if any(abs(tE) >= 1.96) && ~all(abs(tE) >= 1.96), tagN(abs(tE) >= 1.96) = {'OLS conditional on the held speed'}; end
mTag = {sprintf('b0_m_ne, ported (ROW E1-m: %s %+.4f, t %.2f < 1.96)', tagN{1}, bC(1), tC(1)), sprintf('b1_m_ne, ported (ROW E1-m: %s %+.4f, t %.2f < 1.96)', tagN{2}, bC(2), tC(2))};
mNm = {'au_ecm_pac_m', 'au_m_pac_L1'};
for i = 1:2
    if sigE(i)
        port_m.(mNm{i}) = bC(i); set_param_value(mNm{i}, bC(i));
        mTag{i} = sprintf('ESTIMATED (ROW E1-m, R89: OLS in the equation''s form%s, t %.2f, T %d)', repmat(' conditional on the held speed', 1, ~all(sigE) && any(sigE)), tC(i), numel(yE));
    end
end
port_ok = true;
for fn = fieldnames(port_m)', port_ok = port_ok && abs(pval(fn{1}) - port_m.(fn{1})) < 1e-12; end

% How different the two demand objects actually are, measured (kept from §1.-78).
cm      = rangeOLS;
g_iad   = 100*mean(diff(dbase.AU_IAD_L(cm).data), 'omitnan');
g_abs   = 100*mean(diff(log(dbase.AU_ABS(cm).data)), 'omitnan');
nq      = numel(dbase.AU_M(cm).data);

fid = fopen('imports_block_report.txt', 'w');
fprintf(fid, 'AUSPAC imports — PRODUCTION''S GROWTH-FORM ECM on the IMPORT-CONTENT-WEIGHTED\n');
fprintf(fid, 'final-demand index, elasticity IMPOSED AT 1 (rule P64, R3; §1.-78); NOT a PAC host\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'estimation range: target constant + free-elasticity pass %s..%s\n\n', ...
        char(rangeOLS(1)), char(rangeOLS(end)));
fprintf(fid, 'WHY NOT A PAC HOST (imports.mod header): production''s import equation (au_pac.mod:3016)\n');
fprintf(fid, 'is a growth-form ECM with no forward expectation and no growth-neutrality term — the\n');
fprintf(fid, 'P58 wages class (R3 §5 amendment). The 5%% energy sub-block is FOLDED (one auspac series;\n');
fprintf(fid, 'b0_m_e/b1_m_e not carried, disclosed). TIMING is production''s (:3007): the index\n');
fprintf(fid, 'contemporaneous in the target, the output gap at (-1) — the old auspac target lagged the\n');
fprintf(fid, 'index and read the gap contemporaneously.\n\n');

fprintf(fid, '=== PORTED (READ from auspac/ported/model_object.json — never typed) ====\n');
fprintf(fid, '  %-24s = %+.10f   <- %s\n', 'au_ecm_pac_m', pval('au_ecm_pac_m'), mTag{1});   % ROW E1-m (register 1.-603)
anchor_test(fid, 'au_ecm_pac_m', bE(1), tE(1), pprod('b0_m_ne'), numel(yE), sprintf('%s..%s', char(rangeOLS(1)), char(rangeOLS(end))), 'joint OLS in the equation''s form; anchor: production b0_m_ne');   % ROW DB2.2
anchor_test(fid, 'au_m_pac_L1', bE(2), tE(2), pprod('b1_m_ne'), numel(yE), sprintf('%s..%s', char(rangeOLS(1)), char(rangeOLS(end))), 'joint OLS; anchor: production b1_m_ne');   % ROW DB2.2
fprintf(fid, '  %-24s = %+.10f   <- %s\n', 'au_m_pac_L1', pval('au_m_pac_L1'), mTag{2});   % ROW E1-m (register 1.-603)
fprintf(fid, '  %-24s = %+.10f   <- BGP rate, auspac_bgp_rate() (R69; production''s g_m NOT used; %%/q, /100 in the fraction host) [label RV1.7]\n', 'au_g_m', pval('au_g_m'));
fprintf(fid, '  %-24s = %+.10f   <- w_m_ne (ladder row 2.1: the composite AU_PI_M weight on AU_PI_M_NE; pct on pct, no bridge)\n', 'au_wm_ne', pval('au_wm_ne'));
fprintf(fid, '  %-24s = %+.10f   <- w_m_e  (ladder row 2.1: the composite AU_PI_M weight on AU_PI_M_E;  pct on pct, no bridge)\n', 'au_wm_e',  pval('au_wm_e'));
fprintf(fid, '  PORT LANDED (live values equal the port struct to 1e-12; the speeds per ROW E1-m) : %s\n', string(port_ok));
fprintf(fid, 'OLS (ROW E1-m) -- joint: EC %+.6f (t %.2f), lag %+.6f (t %.2f); after the two-step: EC %+.6f (t %.2f), lag %+.6f (t %.2f); T %d\n\n', bE(1), tE(1), bE(2), tE(2), bC(1), tC(1), bC(2), tC(2), numel(yE));
fprintf(fid, 'derived (production arithmetic on READ values — the derivation is the tag):\n');
fprintf(fid, '  %-24s = %+.10f   = SUM_i w_iad_i*g_i/100, the index''s steady HISTORY growth\n', 'AU_G_IAD (history)', g_iad_val);
fprintf(fid, '                              (varexo since S2; seam-asserted against the dbase series;\n');
fprintf(fid, '                               the deviation-form iad leg: diff(AU_IAD_L) - AU_G_IAD)\n\n');

fprintf(fid, '=== THE FREE ESTIMATE ON THE RIGHT OBJECT (kept, §1.-78 doctrine) ======\n');
fprintf(fid, '  au_m_abs FREE on the weighted index   = %+.6f  (OLS s.e. %.6f, R2 %.6f)\n', ...
        free_abs, free_se, free_R2);
fprintf(fid, '  IMPOSED (shipped)                     = %+.6f  (R2 %.6f)\n', imposed_abs, imp_R2);
fprintf(fid, '  gap                                   = %+.6f\n', free_abs - imposed_abs);
fprintf(fid, '  R2 cost of the restriction            = %+.6f\n', imp_R2 - free_R2);
fprintf(fid, '  ⚠ THE STANDARD ERROR IS NOT A TEST (levels regression of one log I(1) series\n');
fprintf(fid, '    on another; printed as a scale, not as evidence). [stated]\n\n');

fprintf(fid, '=== WHY THE TWO OBJECTS DIFFER, MEASURED (kept from §1.-78) ============\n');
fprintf(fid, '  mean growth, weighted index AU_IAD_L  = %+.4f %%/q\n', g_iad);
fprintf(fid, '  mean growth, raw absorption AU_ABS    = %+.4f %%/q\n', g_abs);
fprintf(fid, '  difference                            = %+.4f %%/q over %d quarters\n\n', ...
        g_iad - g_abs, nq);

fprintf(fid, '=== CHECK A: THE PORT IS PRODUCTION''S OWN CONSTRUCTION ================\n');
for a = 1:size(chkA,1)
    fprintf(fid, '  %-14s auspac %.16f  vs production %.16f  |diff| %.3e\n', ...
            chkA{a,1}, chkA{a,2}, pprod(chkA{a,1}), abs(chkA{a,2} - pprod(chkA{a,1})));
end
fprintf(fid, 'CHECK A worst |diff| = %.3e on %s (wall 1e-14, a BIT-LEVEL claim) : %s\n', ...
        chkA_worst, chkA_worstname, string(okA));
fprintf(fid, 'CHECK B the six auspac weights sum to %.16f (wall |.-1| < 1e-14) : %s\n', sum(W6), string(okB));
fprintf(fid, 'CHECK C .mod weights == ../iad_weights.m (the bridge''s own copy) : %s\n\n', string(okC));

fprintf(fid, 'CHECK D ib_nm+ib_m == production w_iad_ne_ib, ig == w_iad_ne_ig : %s\n', string(okD));
fprintf(fid, 'CHECK E energy weight set == production w_iad_e_* (worst %.3e on %s) : %s\n\n', ...
    chkE_worst, chkE_worstname, string(okE));

fprintf(fid, 'THE SEVEN WEIGHTS ACTUALLY SHIPPED (effective loadings of au_pac.mod:2993):\n');
wn = {'w_iad_c','w_iad_ibnm','w_iad_ibm','w_iad_ih','w_iad_g','w_iad_x','w_iad_ig'};
wd = {'household consumption', 'non-mining business inv', ...
      'mining capex', 'dwelling investment', 'government consumption', 'exports', ...
      'general-government GFCF (M5 STEP B+C: UN-FOLDED onto AU_IG)'};
for k = 1:7
    fprintf(fid, '  %-12s = %.10f   %s\n', wn{k}, pval(wn{k}), wd{k});
end
fprintf(fid, '  ⛔ ig WAS FOLDED INTO w_iad_ibnm UNTIL M5 STEP B+C, on the ground that\n');
fprintf(fid, '  "AU_IB_NM contains government-owned entities'' capital formation, §1.-75".\n');
fprintf(fid, '  [superseded] That rests on the -0.16%% demand-remainder claim refuted by\n');
fprintf(fid, '  FINDINGS_M5_GOVT_INVESTMENT.md §2: the remainder is +4.25%%, and AUSPAC''s\n');
fprintf(fid, '  investment series are PRIVATE GFCF (-20.21 $bn vs all sectors). mu_iad_ig =\n');
fprintf(fid, '  0.2633, the HIGHEST import content of the seven, was riding on dollars that\n');
fprintf(fid, '  are not in that series. AU_IG now carries it. [stated]\n\n');
fprintf(fid, 'THE ENERGY WEIGHT SET (au_pac.mod:2996 `iad_e`; AU_IAD_E_L in the dbase):\n');
en = {'c','ib_nm','ib_m','ih','g','x','ig'};
ev = [iw.e.c iw.e.ibnm iw.e.ibm iw.e.ih iw.e.g iw.e.x iw.e.ig];
for k = 1:7
    fprintf(fid, '  w_iad_e_%-6s = %.10f\n', en{k}, ev(k));
end
fprintf(fid, '  N_iad_e      = %.16f  (production %.16f)\n', iw.Ne, pprod('N_iad_e'));
fprintf(fid, '  ⭑ NEEDED NO NEW DATA. `iad_e` is an I-O-weighted sum of final-demand\n');
fprintf(fid, '  GROWTH, not an import volume — the absent energy-import volume series the\n');
fprintf(fid, '  driver held open as a possible DATA: row is an object this reads none of.\n\n');

fprintf(fid, 'estimated:\n');
fprintf(fid, '  %-24s = %+.10f\n', 'au_imp_tar_const', pval('au_imp_tar_const'));
fprintf(fid, '  %-24s = %+.10f   (ROW OE1 (c), programme OB, register 1.-1238: the level step on AU_M_SHIFT from %s; classical s.e. %.4f, a SCALE only -- a levels regression)\n', 'au_imp_tar_shift', pval('au_imp_tar_shift'), char(oe1_break), oe1_shift_se);
fprintf(fid, '  %-24s = %+.10f   (perceived law, standalone-only — not shipped)\n', 'au_m_o_drift', pval('au_m_o_drift'));
fprintf(fid, '  %-24s = %+.10f   (perceived law, standalone-only — not shipped)\n', 'au_m_o_ar_L1', pval('au_m_o_ar_L1'));
fprintf(fid, '\nimposed (disclosed):\n');
fprintf(fid, '  %-24s = %+.10f   (PRINCIPAL RULING — theory unit demand elasticity,\n', ...
        'au_m_abs', pval('au_m_abs'));
fprintf(fid, '                              production''s own beta_m_ne = 1.00 at au_pac.mod:3008)\n');
fprintf(fid, '  %-24s = %+.10f   (ROW 3.5m: = w_m_ne*gamma_m_pne, DERIVED, on AU_RPM_NE_GAP = (AU_P_M_NE_L - AU_P_QNM_L)/100)\n', ...
        'au_gamma_m_ne_w', pval('au_gamma_m_ne_w'));
fprintf(fid, '  %-24s = %+.10f   (ROW 3.5m: = w_m_e*gamma_m_pe, DERIVED, on AU_RPM_E_GAP = (AU_P_M_E_L - AU_P_QNM_L)/100)\n', ...
        'au_gamma_m_e_w', pval('au_gamma_m_e_w'));
fprintf(fid, '                              a dearer import LOWERS desired imports — production''s sign; [superseded] gamma_m_w*AU_S_GAP)\n');
fprintf(fid, '  %-24s = %+.10f   (= chi_m_cyc/w_qn_nm on AU_YHAT_NM_DEM(-1) (label corrected RV1.7; imports.mod:289); both FRACTION class,\n', ...
        'chi_m_cyc_w', pval('chi_m_cyc_w'));
fprintf(fid, '                              no /100 — production''s timing since P64)\n');

fprintf(fid, '\nP64-RETIRED objects: pac_m, the h_pac_m mint, the GN correction, the perceived\n');
fprintf(fid, 'AU_S_GAP/AU_Y_GAP laws, the AU_M_TARGET composite, the AU_M_O companion AR law —\n');
fprintf(fid, 'production has none of them on this equation.\n');
fprintf(fid, '\nSTILL SIMPLIFIED, and stated: the import VOLUME has no ENERGY counterpart (dln_m = w_m_ne*dln_m_ne\n');
fprintf(fid, '+ w_m_e*dln_m_e is folded onto one aggregate volume series; b0_m_e/b1_m_e not carried) and\n');
fprintf(fid, 'no q_iad_* within-leg intensities (zero aggregate elasticity cost — every q_iad_* is a\n');
fprintf(fid, 'derived residual pinned to average 1). [stated]\n');
fprintf(fid, '[superseded 2026-09-03, ladder row 2.1] the sentence that stood here, "no ENERGY import\n');
fprintf(fid, 'auspac (w_m_ne = 0.95/w_m_e = 0.05, one aggregate auspac series)", was FALSE for PRICES since\n');
fprintf(fid, 'PHASE C STEP 1 (§1.-264): AU_PI_M_NE and AU_PI_M_E are live, and this block now carries\n');
fprintf(fid, 'production''s composite AU_PI_M = %.4f*AU_PI_M_NE + %.4f*AU_PI_M_E (:3056), LIVE and endogenous.\n', pval('au_wm_ne'), pval('au_wm_e'));
fprintf(fid, '  ROW 2.1 CONTROLS: C2-C1 |AU_PI_M - identity| max %.3e over %d quarters; C2-C2 weights sum %.15g;\n', max(abs(c21_d)), numel(c21_d), pval('au_wm_ne') + pval('au_wm_e'));
fprintf(fid, '  C2-C5 Check D sweep PASS; C2-C6 RULE 15 PASS; C2-C9 NaN pattern == AU_PI_M_NE''s PASS.\n');
fprintf(fid, '\nIMPORTS BLOCK: PORTED\n');
fclose(fid);

cherrypick('imports', fullfile('..', 'simulation', 'estimation', 'imports'), ...
    {'AU_IMP_ECM', 'AU_IMP_TARGET', 'AU_IAD_L', 'AU_IAD_E_L', 'AU_RPM_NE_GAP', 'AU_RPM_E_GAP', ...   % ROW 3.5m: RULE 15, the two new identities; AU_IAD_E_L ROW MI6
     ... % ---- LADDER ROW 2.1: the composite import deflator. RULE 15 -- the name goes in THIS
     ... % list in the SAME EDIT as the equation. Omitted, aggregate() resolves AU_PI_M
     ... % EXOGENOUS-FROM-DBASE, Check F keeps listing it frozen, and "many legs moved" reads
     ... % as "0 legs moved" -- which is precisely the failure mode C2-C6 above asserts against.
     'AU_PI_M'}, false);

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('imports block: ported (production ECM), cherrypicked\n');
type('imports_block_report.txt');
