% nl4_e4_t0 -- Tier 0 probe for ROW NL4-E4 (research/model_build/programmes/nonlinear_scope_2026-09-26/specs/SPEC_NL4-E3_E4.md
% E4 section, second-order path-independent objects). NO MODEL CHANGE. R0 (backward) ONLY, in the
% nl4_e1_t0.m idiom.
%
% Five wedge blocks are attempted here (E4a, E4b, E4c, E4e, plus the pure-algebra K-REP/K-HOM/NEG
% triad each carries). E4d is EXPLICITLY SKIPPED on the task's own instruction: AU_D2Y_GAP (household
% debt-to-income gap) carries no /100 or *100 bridge anywhere it is read (AU_DSR_GAP's
% `au_kappa_dsr_d2y*AU_D2Y_GAP` and AU_WEALTH_GAP's `au_kappa_debt*AU_D2Y_GAP(-1)`, fiscal.mod:914,
% :945) and no comment anywhere declares whether it is PERCENT-class or FRACTION-class (contrast
% AU_TO_GAP two lines above it, whose /100 on the rate leg is explicitly flagged "PRODUCTION'S OWN").
% Whether e^{D2Y_GAP}-1 is the right nonlinear transform depends on which class it is (0.01=1pp vs
% 0.01=1%), and that cannot be established from the .mod alone -- so E4d is SKIPPED, not guessed.
%
%   E4a IAD  AU_IAD_L = Sum w_iad_j*log(D_j) (imports.mod, NO own lag, so the wedge is pure per-quarter
%            algebra). Exact: log(Sum mu_j*D_j). Reader: AU_IAD_L directly (unit weight, no
%            propagation). K-REP/K-HOM/NEG plus the imports dyn_ols Delta-const (au_ecm_pac_m).
%   E4b CPI  AU_PI_AU = Sum w*pi_j (prices.mod, a GROWTH RATE, no level object p_j exists in the
%            compiled model). Built here: p_j(t) = cumsum(pi_j(s)/100, s<=t) from the window start
%            (p_j=0 at rs(1)-1) -- the SAME Jensen-gap construction as nl4_e1_t0.m's J(x,sigma), with
%            x = [p_food,p_en,p_rent,p_core] and weights [w_food,w_en,w_rent,1-sum]. Growth wedge =
%            100*diff(J). Reader: AU_PI_GAP.
%   E4c IV_L AU_IV_L = AU_IV_GAP*exp(AU_YSTAR_L)+AU_BUF_M (supply.mod, NO own lag). AU_IV_GAP is
%            ITSELF AU_IV_STOCK-AU_IV_STOCK(-1), so the current form already equals
%            (IV_STOCK(t)-IV_STOCK(t-1))*exp(YSTAR_L(t)); the exact stock-difference form is
%            IV_STOCK(t)*exp(YSTAR_L(t))-IV_STOCK(t-1)*exp(YSTAR_L(t-1)). Algebra: wedge(t) =
%            IV_STOCK(t-1)*(exp(YSTAR_L(t))-exp(YSTAR_L(t-1))) -- the missing cross term. Reader:
%            AU_IV_L directly.
%   E4e spill AU_W's wage-Phillips-curve mining-spillover leg, au_wage_mspill (fixed, PORTED from
%            production's kappa_spill*share_n_m, wages.mod:44/:50) vs kappa_spill*(AU_N_M/AU_N)(t)
%            (time-varying, using the auspac's own compiled labour-account employment split).
%            kappa_spill=0.3908 is READ from production (dynare/au_pac.mod:1692, model_facts.py
%            confirms it is compiled there) -- it is NOT a compiled auspac parameter, so it is a
%            disclosed literal here, not a set_param_value read. Reader: diff(log(AU_W)) (the flow
%            the leg is added to -- AU_W has no separately-named growth-rate variable).
%
% ⚠ CWD CONTRACT: CWD = auspac/model, called BY NAME:
%   matlab -batch "addpath('<dynare>/matlab'); addpath('<this dir>'); nl4_e4_t0"
% NEVER run(). dseries names checked with ismember(nm, s.name), never isfield.
%
% ⚠ MATLAB SCRIPT-FUNCTION RULE: every local function used below is defined in ONE block at the
% very END of this file. Local functions take EXPLICIT ARGS ONLY -- no closures over script vars.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'nl4_e4_t0: CWD must be auspac/model');
root = fileparts(pwd); repo = fileparts(root);
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'blocks')); addpath(fullfile(root, 'data'));
global M_ options_
outdir = fileparts(mfilename('fullpath'));
out = fullfile(outdir, 'nl4_e4_t0.txt');
fid = fopen(out, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('nl4_e4_t0 | %s | SPEC_NL4-E3_E4.md E4 section | CWD=%s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), pwd);
frep('E4d SKIPPED throughout: AU_D2Y_GAP''s unit class (percent vs fraction) cannot be established from the .mod -- no visible /100 or\n');
frep('  *100 bridge on any of its terms, and no comment declares it, unlike AU_TO_GAP two lines above it in fiscal.mod. See header.\n');
frep('E4f/g/h/i are NOT probed here (spec: needs a ruling / routes to NL7-F1 / a units convention / out of scope; no T0 wedge asked).\n');
t0 = tic;

try

dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[~, sha] = system('git hash-object consumption_joint.mod'); frep('consumption_joint.mod %s\n', strtrim(sha));
pv = @(n) M_.params(find(strcmp(M_.param_names, n), 1));

% ================================================================================ E4a compiled params (READ)
wiad.c = pv('w_iad_c'); wiad.ibnm = pv('w_iad_ibnm'); wiad.ibm = pv('w_iad_ibm'); wiad.ih = pv('w_iad_ih'); wiad.g = pv('w_iad_g'); wiad.x = pv('w_iad_x'); wiad.ig = pv('w_iad_ig');
% ORCHESTRATOR FIX (first run aborted, register 1.-652): mu_iad_* are NOT compiled joint parameters (only the normalised w_iad_* reach
% the joint via cherrypick), so pv('mu_iad_c') was EMPTY. mu is recovered from w_iad_j = mu_j*w_j^prod/N as w_iad_j/w_j^prod: the
% common 1/N scale is a constant LEVEL in log(sum mu_j D_j), which the launch normalisation removes, so the wedge is unaffected.
assert(all(~isempty([wiad.c wiad.ibnm wiad.ibm wiad.ih wiad.g wiad.x wiad.ig])), 'nl4_e4_t0: w_iad_* not compiled -- STOP');
mu.c = wiad.c/pv('au_w_c'); mu.ib = wiad.ibnm/(pv('au_w_ib')*(1 - pv('au_w_ib_m'))); mu.ibm = wiad.ibm/(pv('au_w_ib')*pv('au_w_ib_m'));
mu.ih = wiad.ih/pv('au_w_ih'); mu.g = wiad.g/pv('au_w_gc'); mu.x = wiad.x/pv('au_w_x'); mu.ig = wiad.ig/pv('au_w_gi');
frep('  mu recovered as w_iad_j/w_j^prod (up to 1/N); mu_c/mu_ib ratio %.6f vs iad_weights.m 0.21548/0.313865 = %.6f (a CONTROL on the recovery)\n', mu.c/mu.ib, 0.21548/0.313865);
assert(abs(mu.c/mu.ib - 0.21548/0.313865) < 1e-6, 'nl4_e4_t0: mu recovery does not reproduce iad_weights.m ratios -- STOP');
frep('\nE4a COMPILED (READ): mu_c=%.9f mu_ib=%.9f mu_ih=%.9f mu_g=%.9f mu_x=%.9f mu_ig=%.9f om_ibm=%.9f\n', mu.c, mu.ib, mu.ih, mu.g, mu.x, mu.ig, mu.ibm);
frep('              w_iad_c=%.9f w_iad_ibnm=%.9f w_iad_ibm=%.9f w_iad_ih=%.9f w_iad_g=%.9f w_iad_x=%.9f w_iad_ig=%.9f  sum=%.9f\n', ...
     wiad.c, wiad.ibnm, wiad.ibm, wiad.ih, wiad.g, wiad.x, wiad.ig, wiad.c+wiad.ibnm+wiad.ibm+wiad.ih+wiad.g+wiad.x+wiad.ig);
assert(abs((wiad.c+wiad.ibnm+wiad.ibm+wiad.ih+wiad.g+wiad.x+wiad.ig) - 1) < 1e-9, 'nl4_e4_t0: w_iad_* do not sum to 1 -- STOP');
au_ecm_pac_m = pv('au_ecm_pac_m');
frep('au_ecm_pac_m (imports ECM PAC speed, READ) = %.10f\n', au_ecm_pac_m);

% ---- E4b compiled CPI weights (READ) ----
wcpi.food = pv('au_cpi_w_food'); wcpi.en = pv('au_cpi_w_en'); wcpi.rent = pv('au_cpi_w_rent'); wcpi.core = 1 - wcpi.food - wcpi.en - wcpi.rent;
frep('\nE4b COMPILED (READ): au_cpi_w_food=%.6f au_cpi_w_en=%.6f au_cpi_w_rent=%.6f (core=1-sum=%.6f)\n', wcpi.food, wcpi.en, wcpi.rent, wcpi.core);

% ---- E4e: kappa_spill is a PRODUCTION parameter, not compiled in the auspac (disclosed literal) ----
kappa_spill = 0.3908;   % PORT, disclosed: dynare/au_pac.mod:1692 (model_facts.py kappa_spill --prod confirms 0.3908, compiled there)
au_wage_mspill = pv('au_wage_mspill'); au_g_km = pv('au_g_km');
frep('\nE4e: kappa_spill=%.4f (PORT, production-only literal, NOT a compiled auspac parameter) au_wage_mspill=%.6f (compiled, = kappa_spill*share_n_m=0.02) au_g_km=%.6f\n', ...
     kappa_spill, au_wage_mspill, au_g_km);
assert(abs(au_wage_mspill - kappa_spill*0.02) < 1e-6, 'nl4_e4_t0: au_wage_mspill does not equal kappa_spill*0.02 -- STOP');

REQNAMES = {'AU_HH_COR','AU_IB_NM','AU_IB_M','AU_IH','AU_G','AU_X','AU_IG','AU_IAD_L', ...
            'AU_PI_AU','AU_PI_AU_FOOD','AU_PI_AU_EN','AU_PIBAR','AU_PI_Q_DW','AU_PI_AU_CORE','AU_PI_GAP', ...
            'AU_IV_STOCK','AU_IV_GAP','AU_YSTAR_L','AU_BUF_M','AU_IV_L', ...   % AU_IV_GAP added (R121 K-REP fix)
            'AU_N_M','AU_N','AU_IB_M','AU_DLN_KM','AU_W'};

% ================================================================================ ARM TABLE: 15 LR arms, READ from lr_probe.m's addA table (never typed)
frep('\n================================================================================\nARM TABLE (15 LR arms, read from auspac/probes/lr_probe.m''s addA table, never typed)\n');
CLS = shock_defs('class');
ctabf = fullfile(root, 'probes', 'class_table_report.txt');
pinfile = fullfile(repo, 'dynare', 'pins', 'CURRENT_IRF_PINS.txt');
assert(isfile(ctabf), 'nl4_e4_t0: %s not found -- run the class table probe first', ctabf);
assert(isfile(pinfile), 'nl4_e4_t0: %s not found', pinfile);
ctab = fileread(ctabf); pintxt = fileread(pinfile);
tpq = regexp(pintxt, '--\s*([0-9.]+)pp cost-push eps_pQ_nm', 'tokens', 'once'); assert(~isempty(tpq), 'nl4_e4_t0: pQ size not parsed');
ttp = regexp(pintxt, '100bp term-prem eps_tp: i_10y\s+peak\s*\+([0-9.]+) %/q @Q1', 'tokens', 'once'); assert(~isempty(ttp), 'nl4_e4_t0: tp size not parsed');

Aarm = struct('id', {}, 'wall', {}, 'exo', {}, 'kind', {}, 'size', {}, 'decay', {});
addA = @(A, id, wall, exo, kind, sz, dec) [A, struct('id', id, 'wall', wall, 'exo', {exo}, 'kind', kind, 'size', sz, 'decay', dec)];
Aarm = addA(Aarm, 'eps_pop_bar_B', 'LR1', {'AU_POP_L','AU_NSUP_L','AU_LSUP_L'}, 'level', 0.01, NaN);
Aarm = addA(Aarm, 'eps_part_bar',  'LR2', {'AU_NSUP_L','AU_LSUP_L'},            'level', 0.01, NaN);
Aarm = addA(Aarm, 'eps_hours_bar', 'LR2', {'AU_LSUP_L'},                        'level', 0.01, NaN);
Aarm = addA(Aarm, 'eps_ustar_A',   'LR2', {'AU_UBAR'},                          'level', -1,   NaN);
Aarm = addA(Aarm, 'eps_eff_bar',   'LR2', {'AU_EFF_L'},                         'level', 0.01, NaN);
tmp = {'eps_c','';'eps_i','';'eps_g','';'eps_s','';'eps_pibar_au','';'eps_ustar','B';'eps_tp','';'eps_pQ_nm',''};
for k2 = 1:size(tmp, 1)
    ix = find(strcmp({CLS.cert}, tmp{k2,1}) & strcmp({CLS.arm}, tmp{k2,2}), 1);
    assert(~isempty(ix), 'nl4_e4_t0: %s%s not in shock_defs(''class'')', tmp{k2,1}, tmp{k2,2});
    sh = CLS(ix);
    switch sh.cert
      case 'eps_tp',    sz = str2double(ttp{1});
      case 'eps_pQ_nm', sz = str2double(tpq{1}) / 100;
      otherwise,        sz = nl4e4_parse_imp(ctab, sh.cert, sh.arm);
    end
    if isempty(sh.arm), idstr = sh.cert; else, idstr = [sh.cert '_' sh.arm]; end
    Aarm = addA(Aarm, idstr, 'LR3', sh.exo, sh.kind, sz, sh.decay);
end
Aarm = addA(Aarm, 'eps_pibar_perm', 'LR4', {'AU_PITAR_DEV'}, 'level', 0.25, NaN);
Aarm = addA(Aarm, 'eps_wdr_perm',   'LR5', {'AU_WDR_L'},     'level', 0.01, NaN);
nA = numel(Aarm);
assert(nA == 15, 'nl4_e4_t0: expected 15 LR arms, built %d -- STOP', nA);
ARMTOT = struct('id', 'eps_tot_perm', 'wall', 'LR5', 'exo', {{'res_AU_PCOM_BAR'}}, 'kind', 'res', 'size', log(1.10), 'decay', NaN);
AarmAll = [Aarm, ARMTOT]; nAll = numel(AarmAll);
for kk = 1:nAll
    frep('  LRARMDEF | %-16s | wall=%-4s | kind=%-5s | size=%.8g | exo={%s}\n', AarmAll(kk).id, AarmAll(kk).wall, AarmAll(kk).kind, AarmAll(kk).size, strjoin(AarmAll(kk).exo, ','));
end

% ================================================================================ NO-SHOCK BASELINE (T=200, T=400)
frep('\n================================================================================\nNO-SHOCK BASELINE (T=200, T=400): per-block K-REP / K-HOM / NEG, and the no-shock wedge levels\n');
NS = struct();
KOK = struct('e4a', true, 'e4b', true, 'e4c', true, 'e4e', true, 'e4en', true);   % R121: a block whose reconstruction fails has NO VALID READING
for Th = [200 400]
    [initB, innov0B, exonB, lastB] = auspac_baseline(Th);
    s0 = simul_backward_model(initB, Th, innov0B);
    assert(all(ismember(REQNAMES, s0.name)), 'nl4_e4_t0: one of the required names missing from the R0 backward dseries at T=%d', Th);
    rs = (lastB + 1):(lastB + Th);
    b = e4_blocks(s0, rs, mu, wiad, wcpi, kappa_spill, au_wage_mspill, au_g_km);
    NS.(sprintf('T%d', Th)) = struct('initB', initB, 'innov0B', innov0B, 'exonB', {exonB}, 'lastB', lastB, 'rs', rs, 's0', s0, 'b', b);
    frep('--- T=%d ---\n', Th);
    % E4a K-REP/K-HOM/NEG
    georesid = max(abs(b.e4a.geo - s0.AU_IAD_L(rs).data));
    frep('  E4a K-REP: max|IAD_geo(recon) - compiled AU_IAD_L| = %.3e (bar 1e-9, solver floor) : %s\n', georesid, string(georesid < 1e-9));   % bar at the solver floor (restated before the first valid reading)
    frep('  E4a K-HOM: common log-move a=0.3 on all D_j -> Delta wedge = %.3e (bar 1e-14) : %s\n', b.e4a.khom, string(abs(b.e4a.khom) < 1e-14));
    frep('  E4a NEG (mu_c perturbed +10%%): max|Delta wedge| = %.3e (must exceed 1e-8) : FIRES=%s\n', b.e4a.neg, string(b.e4a.neg > 1e-8));
    frep('  E4a no-shock max|wedge| (loaded onto AU_IAD_L) = %.6e\n', max(abs(b.e4a.wedge)));
    % E4b K-REP/K-HOM
    pirecon = max(abs(b.e4b.pi_recon - s0.AU_PI_AU(rs).data));
    frep('  E4b K-REP: max|pi_recon(from p_j) - compiled AU_PI_AU| = %.3e (bar 1e-12) : %s\n', pirecon, string(pirecon < 1e-12));
    frep('  E4b K-HOM: common log-move a=0.3 on all p_j -> Delta J = %.3e (bar 1e-14) : %s\n', b.e4b.khom, string(abs(b.e4b.khom) < 1e-14));
    frep('  E4b no-shock max|level Jensen J| = %.6e ; max|growth wedge, loaded onto AU_PI_GAP| = %.6e\n', max(abs(b.e4b.J)), max(abs(b.e4b.wedge)));
    % E4c K-REP/K-HOM
    ivrecon = max(abs(b.e4c.lin - s0.AU_IV_L(rs).data) ./ max(abs(s0.AU_IV_L(rs).data), 1));   % RELATIVE ($bn object), solver floor
    frep('  E4c K-REP [superseded construction, R121]: max|IV_L(recon from the STOCK DIFFERENCE) - compiled AU_IV_L| = %.3e (relative, bar 1e-9) : %s\n', ivrecon, string(ivrecon < 1e-9));
    % ⚖ R121 (register 1.-657), fixed BEFORE the re-read: the construction above multiplies the stock-difference identity's solver residual
    % (~1e-9, fraction) by exp(AU_YSTAR_L) ~ 7e2, so its floor is ~7e-7 and a 1e-9 bar sits BELOW it (the run-1 miss 5.4e-7 is that floor).
    % Each identity is now checked in its OWN units, each at the unchanged 1e-9 bar:
    ivrecon2 = max(abs(b.e4c.lin_gap - s0.AU_IV_L(rs).data) ./ max(abs(s0.AU_IV_L(rs).data), 1));
    frep('  E4c K-REP1 (R121): max|IV_L(recon from the COMPILED AU_IV_GAP) - compiled AU_IV_L| = %.3e (relative, bar 1e-9) : %s\n', ivrecon2, string(ivrecon2 < 1e-9));
    frep('  E4c K-REP2 (R121): max|AU_IV_GAP - (IV_STOCK - IV_STOCK(-1))| = %.3e (fraction, bar 1e-9) : %s\n', b.e4c.dgap, string(b.e4c.dgap < 1e-9));
    KOK.e4a = KOK.e4a && georesid < 1e-9; KOK.e4b = KOK.e4b && pirecon < 1e-12; KOK.e4c = KOK.e4c && ivrecon2 < 1e-9 && b.e4c.dgap < 1e-9;
    frep('  E4c K-HOM (YSTAR_L held flat, synthetic): max|wedge| = %.3e (bar 1e-14) : %s\n', b.e4c.khom, string(b.e4c.khom < 1e-14));
    frep('  E4c no-shock max|wedge| (loaded onto AU_IV_L) = %.6e\n', max(abs(b.e4c.wedge)));
    % E4e (no pure K-HOM/NEG here: kappa_spill*(N_M/N) IS the time-varying object itself; a "common move" test is not
    % meaningful for a single-ratio object, so only K-REP-style bracket reconstruction and the no-shock wedge are printed)
    brecon = max(abs(b.e4e.bracket_recon - b.e4e.bracket));
    frep('  E4e K-REP: bracket term recomputed vs read directly, max|diff| = %.3e (bar 1e-12) : %s\n', brecon, string(brecon < 1e-12));
    frep('  E4e no-shock max|wedge| (loaded onto diff(log(AU_W))) = %.6e ; N_M/N range = [%.6f, %.6f]\n', max(abs(b.e4e.wedge)), min(b.e4e.share), max(b.e4e.share));
end

% ================================================================================ HISTORY (E4a only): Delta const over the imports dyn_ols range
frep('\n================================================================================\nHISTORY (E4a only): Delta const = -mean over the imports dyn_ols rangeOLS of (IAD_ex - IAD_geo)\n');
dbase = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
IAD_geo_h = wiad.c*log(dbase.AU_HH_COR.data) + wiad.ibnm*log(dbase.AU_IB_NM.data) + wiad.ibm*log(dbase.AU_IB_M.data) ...
          + wiad.ih*log(dbase.AU_IH.data) + wiad.g*log(dbase.AU_G.data) + wiad.x*log(dbase.AU_X.data) + wiad.ig*log(dbase.AU_IG.data);
IAD_ex_h  = log(mu.c*dbase.AU_HH_COR.data + mu.ib*dbase.AU_IB_NM.data + mu.ibm*dbase.AU_IB_M.data ...
          + mu.ih*dbase.AU_IH.data + mu.g*dbase.AU_G.data + mu.x*dbase.AU_X.data + mu.ig*dbase.AU_IG.data);
ok = find(isfinite(dbase.AU_M.data) & isfinite(dbase.AU_IAD_L.data) & isfinite(dbase.AU_P_M_NE_L.data) ...
        & isfinite(dbase.AU_P_M_E_L.data) & isfinite(dbase.AU_P_QNM_L.data) & isfinite(dbase.AU_Y_GAP.data) ...
        & isfinite(dbase.AU_YHAT_NM_DEM.data));
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));
idxOLS = find(dbase.dates == rangeOLS(1)):find(dbase.dates == rangeOLS(end));
wedge_h = IAD_ex_h - IAD_geo_h;
klaunch = find(isfinite(wedge_h), 1, 'last');   % the launch quarter (the last all-finite)
wedge_h = wedge_h - wedge_h(klaunch);            % launch-normalised, as the exact form's au_iad_lvl0 (fix, register 1.-652)
frep('launch quarter for the normalisation: %s\n', char(dbase.dates(klaunch)));
finiteOLS = idxOLS(isfinite(wedge_h(idxOLS)));
dconst = -mean(wedge_h(finiteOLS));
frep('rangeOLS = %s:%s (%d obs, %d finite); Delta const = -mean(IAD_ex-IAD_geo) = %.8f ; ecm*Delta const (au_ecm_pac_m) = %.8f\n', ...
     char(rangeOLS(1)), char(rangeOLS(end)), numel(idxOLS), numel(finiteOLS), dconst, au_ecm_pac_m*dconst);
frep('|ecm*Delta const| >= 1e-4 (spec D6: apply the RW1c launch rebase if so) : %s\n', string(abs(au_ecm_pac_m*dconst) >= 1e-4));

% ================================================================================ ARMS AT T=200 (CLOSE-LOW/BUILD rule scored here, per block)
frep('\n================================================================================\nARMS AT T=200 (control = the T=200 no-shock baseline; the CLOSE-LOW/BUILD rule is scored here, per block)\n');
blocknames = {'e4a','e4b','e4c','e4e','e4en'};
readerof = struct('e4a', 'AU_IAD_L', 'e4b', 'AU_PI_GAP', 'e4c', 'AU_IV_L', 'e4e', '', 'e4en', '');
maxratio = struct('e4a', -inf, 'e4b', -inf, 'e4c', -inf, 'e4e', -inf, 'e4en', -inf);
solved = false(1, nAll);
for kk = 1:nAll
    a = AarmAll(kk);
    [s1, why] = nl4e4_run_arm(NS.T200.initB, NS.T200.innov0B, NS.T200.exonB, NS.T200.lastB, 200, a);
    if isempty(s1)
        frep('  ARM %-16s wall=%-4s T=200 : ABSENT -- %s\n', a.id, a.wall, why);
        continue
    end
    solved(kk) = true;
    b1 = e4_blocks(s1, NS.T200.rs, mu, wiad, wcpi, kappa_spill, au_wage_mspill, au_g_km);
    for bi = 1:3   % e4a, e4b, e4c have a named reader; e4e is scored against its own flow reader below
        bn = blocknames{bi}; rn = readerof.(bn);
        dw = b1.(bn).wedge - NS.T200.b.(bn).wedge;
        readerarm = s1.(rn)(NS.T200.rs).data; reader0 = NS.T200.s0.(rn)(NS.T200.rs).data;
        dreader = readerarm - reader0;
        mxw = max(abs(dw)); mxr = max(abs(dreader)); ratio = mxw / max(mxr, eps);
        if ratio > maxratio.(bn), maxratio.(bn) = ratio; end
        frep('  ARM %-16s wall=%-4s T=200: %s max|dwedge|=%.6e  max|dreader|=%.6e  ratio=%.6e (bar 0.01) : %s\n', ...
             a.id, a.wall, bn, mxw, mxr, ratio, string(ratio < 0.01));
    end
    % e4e: reader is diff(log(AU_W)), a flow computed directly (no separate named variable)
    dw = b1.e4e.wedge - NS.T200.b.e4e.wedge;
    dlnW_arm = diff(log(s1.AU_W(NS.T200.rs(1)-1:NS.T200.rs(end)).data));
    dlnW_0   = diff(log(NS.T200.s0.AU_W(NS.T200.rs(1)-1:NS.T200.rs(end)).data));
    dreader = dlnW_arm - dlnW_0;
    mxw = max(abs(dw)); mxr = max(abs(dreader)); ratio = mxw / max(mxr, eps);
    if ratio > maxratio.e4e, maxratio.e4e = ratio; end
    frep('  ARM %-16s wall=%-4s T=200: e4e max|dwedge|=%.6e  max|dreader(diff log AU_W)|=%.6e  ratio=%.6e (bar 0.01) : %s\n', ...
         a.id, a.wall, mxw, mxr, ratio, string(ratio < 0.01));
    dwn = b1.e4en.wedge - NS.T200.b.e4en.wedge; mxwn = max(abs(dwn)); ration = mxwn / max(mxr, eps);   % R122 E4e-N, same reader
    if ration > maxratio.e4en, maxratio.e4en = ration; end
    frep('  ARM %-16s wall=%-4s T=200: e4en max|dwedge|=%.6e  ratio=%.6e (bar 0.01) : %s\n', a.id, a.wall, mxwn, ration, string(ration < 0.01));
end
frep('R0 arms solved: %d/%d (%.0f s)\n', sum(solved), nAll, toc(t0));

% ================================================================================ DECISION per block
frep('\n================================================================================\nDECISION (per block: CLOSE-LOW iff no-shock max|W| < bar in reader''s units AND every arm max|DW| < 0.01*max|D reader|)\n');
bars = struct('e4a', 1e-4, 'e4b', 1e-4, 'e4c', 1e-4, 'e4e', 1e-4, 'e4en', 1e-4);
labels = struct('e4a', 'E4a IAD', 'e4b', 'E4b CPI', 'e4c', 'E4c IV_L', 'e4e', 'E4e mining wage-spill', 'e4en', 'E4e-N wage-spill time variation');
for bi = 1:numel(blocknames)
    bn = blocknames{bi};
    wf = 'wedge'; if isfield(NS.T200.b.(bn), 'wedge_rel'), wf = 'wedge_rel'; end   % E4c: fraction of GDP (see e4_blocks)
    noshock_ok = max(abs(NS.T200.b.(bn).(wf))) < bars.(bn) && max(abs(NS.T400.b.(bn).(wf))) < bars.(bn);
    arms_ok = maxratio.(bn) < 0.01;
    frep('  %s: no-shock max|W| < %.0e at both T=200/T=400 (T200=%.3e T400=%.3e) : %s | max arm ratio = %.6e : %s\n', ...
         labels.(bn), bars.(bn), max(abs(NS.T200.b.(bn).(wf))), max(abs(NS.T400.b.(bn).(wf))), string(noshock_ok), maxratio.(bn), string(arms_ok));
    if ~KOK.(bn)
        frep('NL4-%s T0: NO VALID READING (its K-REP reconstruction failed; R121)\n', strtok(labels.(bn)));
    elseif noshock_ok && arms_ok
        frep('NL4-%s T0: CLOSE-LOW\n', strtok(labels.(bn)));
    else
        frep('NL4-%s T0: BUILD\n', strtok(labels.(bn)));
    end
end
frep('\nNL4-E4d T0: SKIPPED (unit class of AU_D2Y_GAP cannot be established from the .mod -- see header)\n');
frep('NL4-E4f/g/h/i T0: NOT PROBED (spec: needs a ruling / retire-route / units convention / out of scope)\n');

frep('\nnl4_e4_t0: DONE (%.0f s)\n', toc(t0));
fclose(fid);

catch ME
    frep('\nnl4_e4_t0: ABORTED -- %s\n', getReport(ME, 'basic', 'hyperlinks', 'off'));
    fclose(fid);
    rethrow(ME);
end

fprintf('nl4_e4_t0 -> %s\n', out);

% ============================================================================================================
% LOCAL FUNCTIONS (script-local, ALL at the end; explicit args, no closure over script variables).
% ============================================================================================================

function b = e4_blocks(s, rs, mu, wiad, wcpi, kappa_spill, au_wage_mspill, au_g_km)
% ---------------- E4a: IAD ----------------
Dc = s.AU_HH_COR(rs).data; Dibnm = s.AU_IB_NM(rs).data; Dibm = s.AU_IB_M(rs).data; Dih = s.AU_IH(rs).data;
Dg = s.AU_G(rs).data; Dx = s.AU_X(rs).data; Dig = s.AU_IG(rs).data;
geo = wiad.c*log(Dc) + wiad.ibnm*log(Dibnm) + wiad.ibm*log(Dibm) + wiad.ih*log(Dih) + wiad.g*log(Dg) + wiad.x*log(Dx) + wiad.ig*log(Dig);
ex  = log(mu.c*Dc + mu.ib*Dibnm + mu.ibm*Dibm + mu.ih*Dih + mu.g*Dg + mu.x*Dx + mu.ig*Dig);
% ORCHESTRATOR FIX (register 1.-652): the exact form carries au_iad_lvl0 so that the exact index equals the geometric one at
% the LAUNCH quarter (SPEC E4a §0), and mu is known only up to 1/N; the wedge is therefore normalised at the launch quarter.
q0 = rs(1)-1;
geo0 = wiad.c*log(s.AU_HH_COR(q0).data) + wiad.ibnm*log(s.AU_IB_NM(q0).data) + wiad.ibm*log(s.AU_IB_M(q0).data) + wiad.ih*log(s.AU_IH(q0).data) ...
     + wiad.g*log(s.AU_G(q0).data) + wiad.x*log(s.AU_X(q0).data) + wiad.ig*log(s.AU_IG(q0).data);
ex0  = log(mu.c*s.AU_HH_COR(q0).data + mu.ib*s.AU_IB_NM(q0).data + mu.ibm*s.AU_IB_M(q0).data + mu.ih*s.AU_IH(q0).data ...
     + mu.g*s.AU_G(q0).data + mu.x*s.AU_X(q0).data + mu.ig*s.AU_IG(q0).data);
wedge_a = (ex - geo) - (ex0 - geo0);
% K-HOM: scale every D_j by e^0.3 and confirm the wedge is unchanged
a = 0.3; sc = exp(a);
geoS = wiad.c*log(Dc*sc) + wiad.ibnm*log(Dibnm*sc) + wiad.ibm*log(Dibm*sc) + wiad.ih*log(Dih*sc) + wiad.g*log(Dg*sc) + wiad.x*log(Dx*sc) + wiad.ig*log(Dig*sc);
exS  = log(mu.c*Dc*sc + mu.ib*Dibnm*sc + mu.ibm*Dibm*sc + mu.ih*Dih*sc + mu.g*Dg*sc + mu.x*Dx*sc + mu.ig*Dig*sc);
khom_a = max(abs((exS-geoS) - wedge_a));
% NEG: perturb mu_c by +10% and confirm the wedge moves
muCpert = mu.c*1.1;
exPert = log(muCpert*Dc + mu.ib*Dibnm + mu.ibm*Dibm + mu.ih*Dih + mu.g*Dg + mu.x*Dx + mu.ig*Dig);
neg_a = max(abs((exPert-geo) - wedge_a));
b.e4a = struct('geo', geo, 'ex', ex, 'wedge', wedge_a, 'khom', khom_a, 'neg', neg_a);

% ---------------- E4b: CPI Lowe level Jensen ----------------
pifood = s.AU_PI_AU_FOOD(rs).data; pien = s.AU_PI_AU_EN(rs).data; pirent = s.AU_PIBAR(rs).data + s.AU_PI_Q_DW(rs).data; picore = s.AU_PI_AU_CORE(rs).data;
pfood = cumsum(pifood)/100; pen = cumsum(pien)/100; prent = cumsum(pirent)/100; pcore = cumsum(picore)/100;   % levels since window start, p(rs(1)-1)=0
wv = [wcpi.food wcpi.en wcpi.rent wcpi.core];
xmat = [pfood pen prent pcore];
J = log(exp(xmat)*wv') - xmat*wv';
pi_recon = wcpi.food*pifood + wcpi.en*pien + wcpi.rent*pirent + wcpi.core*picore;
wedge_b = 100*[0; diff(J)];   % growth wedge, percent class (visible *100 bridge back from the log/fraction Jensen gap)
% K-HOM: common log-move a=0.3 on all four legs (add a to every column) -> J unchanged
Jshift = log(exp(xmat+0.3)*wv') - (xmat+0.3)*wv';
khom_b = max(abs(Jshift - J));
b.e4b = struct('J', J, 'pi_recon', pi_recon, 'wedge', wedge_b, 'khom', khom_b);

% ---------------- E4c: IV_L ----------------
IVS = s.AU_IV_STOCK(rs(1)-1:rs(end)).data; YS = s.AU_YSTAR_L(rs(1)-1:rs(end)).data;   % length numel(rs)+1
IVSlag = IVS(1:end-1); IVScur = IVS(2:end); YSlag = YS(1:end-1); YScur = YS(2:end);
lin = (IVScur - IVSlag).*exp(YScur) + s.AU_BUF_M(rs).data;
wedge_c = IVSlag.*(exp(YScur) - exp(YSlag));
% K-HOM/synthetic: hold YSTAR_L flat (YScur := YSlag) and confirm wedge -> 0
khom_c = max(abs(IVSlag.*(exp(YSlag) - exp(YSlag))));
lin_gap = s.AU_IV_GAP(rs).data.*exp(YScur) + s.AU_BUF_M(rs).data;   % R121: the IV_L identity rebuilt from the COMPILED AU_IV_GAP
dgap = max(abs(s.AU_IV_GAP(rs).data - (IVScur - IVSlag)));                % R121: the IV_GAP identity checked in its OWN (fraction) units
b.e4c = struct('lin', lin, 'lin_gap', lin_gap, 'dgap', dgap, 'wedge', wedge_c, 'khom', khom_c);
% ORCHESTRATOR CORRECTION (before any run, register 1.-652): E4c's reader AU_IV_L is a $bn flow, so a flat 1e-4 in its own
% units would force BUILD mechanically (GDP ~ $700bn). Its NO-SHOCK bar is read on the wedge as a FRACTION OF GDP, like
% every other E4 object; the arm ratio stays in IV_L's own units (a ratio, unit-free).
b.e4c.wedge_rel = wedge_c ./ s.AU_YER(rs).data;

% ---------------- E4e: mining wage-spill ----------------
NM = s.AU_N_M(rs).data; N = s.AU_N(rs).data; share = NM ./ N;
IBM = s.AU_IB_M(rs(1)-1:rs(end)).data; dlnIBM = diff(log(IBM));
DLNKM = s.AU_DLN_KM(rs).data;
bracket = dlnIBM - au_g_km/100 - DLNKM;
bracket_recon = diff(log([s.AU_IB_M(rs(1)-1).data; s.AU_IB_M(rs).data])) - au_g_km/100 - DLNKM;   % same quantity, built a second way (K-REP)
wedge_e = (kappa_spill*share - au_wage_mspill) .* bracket;
b.e4e = struct('share', share, 'bracket', bracket, 'bracket_recon', bracket_recon, 'wedge', wedge_e);
% R122 E4e-N: the SAME kappa loading at launch (X(k)=1), carrying only the TIME VARIATION of N_M/N: wedge = m*(X-1)*bracket,
% X = (N_M/N)/(N_M/N at the launch quarter rs(1)-1, the auspac_baseline launch)
shareL = s.AU_N_M(rs(1)-1).data / s.AU_N(rs(1)-1).data;
b.e4en = struct('share', share, 'shareL', shareL, 'wedge', au_wage_mspill*(share/shareL - 1).*bracket);
end

function v = nl4e4_parse_imp(ctab, cert, arm)
if isempty(arm), pat = ['^ARM ' cert '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)'];
else,            pat = ['^ARM ' cert '\s+' arm '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)']; end
t = regexp(ctab, pat, 'tokens', 'once', 'lineanchors');
assert(~isempty(t), 'nl4_e4_t0: no ARM line for %s%s in class_table_report.txt', cert, arm);
v = str2double(t{1});
end

function s = nl4e4_shape_of(kind, decay, T)
switch kind
  case 'res',   s = [1; zeros(T-1,1)];
  case 'level', s = ones(T,1);
  case 'decay', s = decay .^ (0:T-1)';
  otherwise,    error('nl4_e4_t0: unknown kind %s', kind);
end
end

function [s1, why] = nl4e4_run_arm(initB, innov0B, exonB, lastB, T, a)
why = '';
X1 = innov0B.data;
shp = nl4e4_shape_of(a.kind, a.decay, T);
for e = 1:numel(a.exo)
    ii = find(strcmp(exonB, a.exo{e}), 1);
    if isempty(ii)
        why = sprintf('exogenous %s not in the backward exogenous set', a.exo{e});
        s1 = []; return
    end
    X1(:, ii) = X1(:, ii) + a.size * shp;
end
s1 = simul_backward_model(initB, T, dseries(X1, lastB + 1, exonB));
end
