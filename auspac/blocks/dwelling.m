% AUSPAC dwelling investment block estimation (register §1.-73 Step 4).
% Runs with CWD = auspac/blocks/, after consumption/policy/mining/business_inv.
% Cherrypicks to ../simulation/estimation/dwelling/ and re-saves dbase_updated.
% RNG seeded: pac.estimate.nls 'annealing' is stochastic.

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
dbase.AU_IH_tmp = log(dbase.AU_IH);   % the O-target block is written in logs

% Ranges DERIVED from where every input of this block is observed. Dwelling
% investment ends 2025Q4, a quarter before the consumption panel.
ok       = find(isfinite(dbase.AU_IH.data) & isfinite(dbase.AU_I_GAP.data) ...
              & isfinite(dbase.AU_YER.data) & isfinite(dbase.AU_ELS_L.data) ...
              & isfinite(dbase.AU_HD_GAP.data));   % §1.-77; +AU_HD_GAP §1.-96 — every block
                                                   % that reads a supply state must add it to
                                                   % its DERIVED range mask (README)
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));
rangePAC = (rangeOLS(1)+5):rangeOLS(end);

if isfolder(sprintf('%s/+dwelling', pwd())), rmdir('+dwelling', 's'); end
if isfolder(sprintf('%s/dwelling', pwd())), rmdir('dwelling', 's'); end

dynare('dwelling', 'nopreprocessoroutput', 'notime')

% ---- P61 (R3): production values READ from model_object.json (never typed) ------------
PJ    = jsondecode(fileread(fullfile('..', '..', 'auspac', 'ported', 'model_object.json')));
pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;
assert(pprod('b2_ih') == 0 && pprod('b_ph_ih') == 0, 'P61: a dead dwelling host leg came alive — port it.');
set_param_value('au_ih_ygap_sr', pprod('b3_ih'));

% ---- THE SHARED BELIEF CORE. Its coefficients are LITERALS generated from the compiled
% production model into belief_core_vals.inc, so they cannot drift; this asserts a sample of
% them anyway, because a generated file that stops being regenerated is exactly the staleness
% hazard AUSPAC's guards exist for.
bcsrc = belief_core_source(pprod);   % ROW BV2 (programme OB, register 1.-1238): the value make_belief_core.py EMITTED (belief_core_est.json's estimate where adopted, else the reference's)
bc_ok = abs(pval('bc_a1_i') - bcsrc('a1_i')) < 1e-12 ...
     && abs(pval('bc_beta_u_belief') - bcsrc('beta_u_belief')) < 1e-12 ...
     && abs(pval('bc_lambda_q') - bcsrc('lambda_q')) < 1e-12 ...
     && abs(pval('bc_kappa_pi_belief') - bcsrc('kappa_pi_belief')) < 1e-12 ...
     && abs(pval('bc_okun_map') - bcsrc('okun_coeff')*(bcsrc('w_okun_m')+bcsrc('w_okun_nm')+bcsrc('w_okun_nmk'))*100) < 1e-12 ...
     && abs(pval('bc_w_qn_m')   - bcsrc('w_qn_m'))   < 1e-12 ...
     && abs(pval('bc_w_qn_nm')  - bcsrc('w_qn_nm'))  < 1e-12 ...
     && abs(pval('bc_w_qn_ag')  - bcsrc('w_qn_ag'))  < 1e-12 ...
     && abs(pval('bc_w_qn_nmk') - bcsrc('w_qn_nmk')) < 1e-12 ...
     && abs(pval('bc_w_qn_dw')  - bcsrc('w_qn_dw'))  < 1e-12;
% ⭑ C7 makes the four VA weights LOAD-BEARING IN A CHERRYPICKED EQUATION (AU_IH_HAT), so they
% now reach the joint model and must sum to EXACTLY 1 -- that is what keeps a_ih_y's unit
% long-run restriction intact while the elasticity is redistributed over four states.
assert(abs(pval('bc_w_qn_m') + pval('bc_w_qn_nm') + pval('bc_w_qn_ag') ...
         + pval('bc_w_qn_nmk') + pval('bc_w_qn_dw') - 1) < 1e-12, ...
    'C7: the four-sector VA weights do not sum to 1 -- a_ih_y would no longer be a unit LR elasticity');
assert(bc_ok, 'belief core: a generated coefficient does not match the compiled production model — regenerate with make_belief_core.py');
dbase = belief_core_dbase(dbase, pprod);

% ---- THE BLOCK'S OWN TARGET LAW (production's var_ih). PORTED, not estimated.
set_param_value('au_ih_hat_rho', pprod('rho_ih_aux'));
set_param_value('au_ih_hat_y',   pprod('a_ih_y'));
% ⭑ THE RATE/INFLATION PAIR, READ FROM THE SATELLITE AND NOT FROM THE COMPILED MODEL.
% ⛔ pprod('a_ih_i') returns 0 -- the LIVE value, which is the WRONG OBJECT for a belief
% equation (the live target routes the rate through uc_h_gap; the companion has no uc_h_gap and
% carries the channel here instead). Check N adjudicates the divergence DELIBERATE:
% archive/aux/satellite_fidelity_pin.txt:57-58. Using pprod here silently re-creates the exact
% defect this port exists to fix -- see PORT_SPEC_ih.md §8.2(a).
set_param_value('au_ih_hat_i',   psat('aux_housing_inv.mod', 'a_ih_i'));
set_param_value('au_ih_hat_pi',  psat('aux_housing_inv.mod', 'a_ih_pi'));
assert(abs(pval('au_ih_hat_i')  - (-0.004966)) < 1e-12 && ...
       abs(pval('au_ih_hat_pi') -   0.003132)  < 1e-12, ...
    ['var_ih: the satellite rate/inflation pair moved. aux_housing_inv.mod:110 is the source ' ...
     'of record; re-read it and re-pin this assert deliberately.']);
% ⭑ AND THE SAME NUMBER BY A SECOND ROUTE, as a live cross-check: production's LIVE a_ih_uc
% divided by 100 and its SATELLITE a_ih_i are the SAME OBJECT (register §1.-50(a)).
% ⚠ REWRITTEN AT M6 STAGE 7 STEP B. It read `pval('a_ih_uc_w') - pval('au_ih_hat_i')`, and
% a_ih_uc_w is RETIRED: the live target no longer multiplies AU_I_GAP (percent) but
% AU_UC_H_GAP (fraction), so the loading is production's RAW a_ih_uc. The /100 that USED to
% live in the parameter now lives HERE, in the comparison, which is where it belongs -- the
% satellite's a_ih_i really is the per-PERCENT object. ⛔ The cross-check is KEPT rather than
% deleted: it is independent evidence that the two routes agree, and §1.-77's doctrine is that
% throwing away a corroborating measurement destroys evidence.
assert(abs(pprod('a_ih_uc')/100 - pval('au_ih_hat_i')) < 1e-9, ...   % R367: au_ih_uc deleted; the cross-check reads the reference's a_ih_uc
    'var_ih: a_ih_uc/100 (%.9f) and the satellite a_ih_i (%.9f) should be the same object', ...
    pprod('a_ih_uc')/100, pval('au_ih_hat_i'));
assert(abs(pval('au_ih_hat_rho') + pval('au_ih_hat_y') - 1) < 1e-12, ...
    'var_ih: rho_ih_aux + a_ih_y must be exactly 1 (unit long-run weight) — production changed shape');
% ⭐ ROW IHR (register 1.-1182; the principal, 2026-11-16: "re-open the dwellings investment volume equation reponse"). The pair above is the PORTED
% one and both asserts hold on it. It is the only place the interest rate enters the dwelling target, at a long-run -0.41 % per sustained +1 pp.
% FR-BDF, ECB-BASE and ECB-MC carry a real lending-rate user cost in the target; on Australian data in ECB-BASE's form the user cost enters at
% -1.2968 on its level, fraction p.a. (NW t -1.37; ECB-BASE's -0.16 on the log is -1.41 at the launch user cost): right-signed, the references'
% size, not identified at 5 %. CALIBRATED at that value (the theory target imposed, R440): the companion's long run carries it on the real
% cash-rate gap, a_i = (4/100) x b_uc x (1 - rho), the 4/100 bridging %/q to a fraction p.a.; a_pi = -a_i. AUSPAC_IHHAT=ported restores the port.
ihr_buc = -1.2968;
if ~strcmp(getenv('AUSPAC_IHHAT'), 'ported')
    ihr_ai = (4/100)*ihr_buc*(1 - pval('au_ih_hat_rho'));
    set_param_value('au_ih_hat_i', ihr_ai); set_param_value('au_ih_hat_pi', -ihr_ai);
    assert(abs(pval('au_ih_hat_i') - ihr_ai) < 1e-15 && abs(pval('au_ih_hat_i') + pval('au_ih_hat_pi')) < 1e-15, 'dwelling ROW IHR: the re-calibrated pair did not land');
    fprintf('dwelling ROW IHR: companion real-rate pair a_i %+.6f, a_pi %+.6f (ported -0.004966, +0.003132); long run %+.3f %% per sustained +1 pp real cash rate\n', ihr_ai, -ihr_ai, ihr_buc);
end
% AU_IH_HAT is a CONSTRUCTED companion state, so PAC's NLS needs a history: run its own law on
% the observed forcing (the AU_Q_GAP idiom). A zero series would mint a loading of exactly zero.
% ⚠ THE HISTORY MUST MATCH THE EQUATION, or the NLS reads a series the equation cannot
% generate. It now carries all three forcing legs (PORT_SPEC_ih.md §8.2(b)).
rho_ihh = pprod('rho_ih_aux'); a_ihh = pprod('a_ih_y');
ai_ihh  = pval('au_ih_hat_i'); api_ihh = pval('au_ih_hat_pi');
% ⭑ C7: the forcing is the FOUR-SECTOR COMBO, matching the equation. A history built on
% AU_Y_GAP alone would be a series the equation cannot generate.
f_ihh   = pval('bc_w_qn_m')*dbase.AU_QM_GAP.data ...
        + (pval('bc_w_qn_nm') + pval('bc_w_qn_ag'))*dbase.AU_YHAT_NM.data ...   % M5 STEP E
        + pval('bc_w_qn_nmk')*dbase.AU_YHAT_NMK_GAP.data ...
        + pval('bc_w_qn_dw')*dbase.AU_YHAT_DW_GAP.data;
fi_ihh  = dbase.AU_I_GAP.data;
fpi_ihh = dbase.AU_PI_GAP.data;
ihh     = nan(size(f_ihh));
i0      = find(isfinite(f_ihh), 1);
ihh(1:i0) = f_ihh(i0);
for t = i0+1:numel(f_ihh)
    if isfinite(f_ihh(t-1))
        ihh(t) = rho_ihh*ihh(t-1) + a_ihh*f_ihh(t-1);
        % the rate/inflation legs are guarded SEPARATELY: a non-finite i_gap or pi_au_gap early
        % in the sample must not blank the income leg that drives 97 % of this series.
        if isfinite(fi_ihh(t-1)),  ihh(t) = ihh(t) + ai_ihh*fi_ihh(t-1);  end
        if isfinite(fpi_ihh(t-1)), ihh(t) = ihh(t) + api_ihh*fpi_ihh(t-1); end
    else
        ihh(t) = ihh(t-1);
    end
end
dbase.AU_IH_HAT = dseries(ihh, dbase.dates(1), 'AU_IH_HAT');
assert(std(dbase.AU_IH_HAT.data(isfinite(dbase.AU_IH_HAT.data))) > 0, 'AU_IH_HAT has no variation');
set_param_value('au_ih_pop',     pprod('kappa_ih_pop'));

% ⭑⭑⭑ M6 STAGE 7 STEP B — the two LIVE-target loadings, READ rather than left as .mod
% literals. au_ih_uc replaces the retired a_ih_uc_w (see the assert above and dwelling.mod).
% ⭐ R367 (register §1.-1059): au_ih_uc, au_ih_ph and au_ih_pnew are DELETED (no equation read them); nothing to set.
% ⭑ M6 STAGE 7 STEP C — production's capital-gains momentum leg in the HOST (au_pac.mod:2186).
set_param_value('au_ih_ceg', pprod('c_eg'));
assert(abs(pval('au_ih_ceg') - pprod('c_eg')) < 1e-12, 'dwelling: STAGE 7C c_eg failed to set');
% ⚠ c_eg and c_eg_h are the SAME NUMBER in production (0.5481) but TWO PARAMETERS -- the same
% expected-capital-gain coefficient in the host and in uc_h_gap. They are READ SEPARATELY and
% never aliased, so a future production split propagates with no edit here. This asserts they
% currently agree, which is a fact worth knowing rather than an identity worth assuming.
if abs(pprod('c_eg') - pprod('c_eg_h')) > 1e-12
    fprintf('NOTE dwelling: production c_eg (%.6f) and c_eg_h (%.6f) have DIVERGED — they were equal when STAGE 7C was written.\n', ...
            pprod('c_eg'), pprod('c_eg_h'));
end

% ======================================================================
% ⭑⭑⭑ M6 STAGE 7 STEP A — PRODUCTION'S HOUSE-PRICE / USER-COST CHAIN.
% Pre-registered in DECISION_RULE_M6_S7A.md. READ, asserted, never typed.
% ⛔ ABOVE THE dyn_ols CALL BELOW, because dyn_ols PARSES THE .mod and any state its
% equations can reach must have a history first (§1.-194, which cost three pilot aborts).
port_hp = struct('au_rho_tau_stamp',   ... % R367: au_rho_tau_prop deleted with AU_TAU_PROP_GAP
                  pprod('rho_tau_stamp'), ...   % au_pac.mod:3352
                 'au_rho_uc_tr',     pprod('rho_uc_tr'), ...       % au_pac.mod:3441
                 'au_theta_uc',      pprod('theta_uc'), ...        % au_pac.mod:3436
                 'au_theta_stamp',   pprod('theta_stamp'), ...
                 'au_rho_ph',        pprod('rho_ph'), ...          % au_pac.mod:3205
                 'au_alpha_ph_y',    pprod('alpha_ph_y'), ...
                 'au_alpha_ph_r',    pprod('alpha_ph_r'), ...
                 'au_lambda_ph',     pprod('lambda_ph'), ...
                 'au_alpha_ph_hd',   pprod('alpha_ph_hd'), ...
                 'au_lh_anchor',     pprod('i_ss') + (1 - pprod('omega_lh'))*pprod('tp_ss') ...
                                     + pprod('spread_lh'));        % au_pac.mod:3614, DERIVED
fn_hp = fieldnames(port_hp);
for k = 1:numel(fn_hp), set_param_value(fn_hp{k}, port_hp.(fn_hp{k})); end
hpworst = 0; hpname = '';
for k = 1:numel(fn_hp)
    d = abs(pval(fn_hp{k}) - port_hp.(fn_hp{k}));
    if d > hpworst, hpworst = d; hpname = fn_hp{k}; end
end
assert(hpworst < 1e-12, 'dwelling: STAGE 7A house-price port failed, worst |diff| %.3e on %s', hpworst, hpname);

% ⛔⛔ THE THREE ZERO LEGS OF ph_eq ARE ASSERTED AGAINST THE COMPILED PRODUCTION MODEL, NOT
% ASSUMED. AU_PH_EQ omits beta_phy's three income gaps, beta_phuc's uc_h_gap and
% beta_rent_ph's p_Qdw_level -- an omission that is FAITHFUL only while those three weights
% are exactly zero. If production turns one on, AUSPAC's house-price target silently loses
% a channel and every stability and identity test still passes. This is the whole reason the
% unit is seven equations instead of twelve, so it is the assertion that carries the step.
assert(pprod('beta_phy') == 0 && pprod('beta_phuc') == 0 && pprod('beta_rent_ph') == 0, ...
    ['dwelling: ph_eq''s zero legs are NO LONGER ZERO (beta_phy %.6g, beta_phuc %.6g, ' ...
     'beta_rent_ph %.6g). AU_PH_EQ omits them and is now an INCOMPLETE port -- and the ' ...
     'omitted legs reach the fiscal sector accounts and p_Qdw_level, which are unported. ' ...
     'Re-scope STAGE 7 before proceeding.'], ...
    pprod('beta_phy'), pprod('beta_phuc'), pprod('beta_rent_ph'));

% ⭑ AND THE CONVERSE, RECORDED BECAUSE THE DRIVER AND CLAUDE.md BOTH GET IT WRONG: a_ih_uc
% is NOT zero. Driver §3.1 says to "port it zero-weighted with a live assertion that it is
% still zero"; that assertion would FAIL. au_pac.mod:2027 is `a_ih_uc = -0.4966; // ...
% (XM-H1, LIVE)`. CLAUDE.md describes Check J's FOUNDING CASE, which was true when written.
assert(pprod('a_ih_uc') ~= 0, ...
    'dwelling: a_ih_uc is 0 after all — re-read au_pac.mod:2027 and re-scope STEP B.');

% ---- HISTORIES ----------------------------------------------------------------------
nT_hp = dbase.nobs;
% The two tax-rate gaps are UNOBSERVED AR(1)s with no counterpart series, exactly like
% AU_USTP_GAP at STAGE 5: history = their steady state, which production states is 0.
% ⭐ ROW SP.M2 (register §1.-952/-953, R306): DATA -- land tax and stamp duty as rates on the household residential stock (5232), each less an
% HP(1600) trend of its own data (data/tax_rates_q.csv); the property-tax gap PER QUARTER (/4: the housing user cost is %/q / 100), the stamp gap
% an annual rate on the stock; carried flat beyond the stock's end; residuals = data minus each AR law. [superseded 2026-10-22, row SP.M2] zero.
m2_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'tax_rates_q.csv'), 'TextType', 'string'), 'tax_rates_q.csv');
m2_k = str2double(extractBefore(m2_T.date, 'Q'))*4 + str2double(extractAfter(m2_T.date, 'Q')) - 1;
m2_q1 = sscanf(char(dbase.dates(1)), '%dQ%d'); m2_kr = m2_q1(1)*4 + m2_q1(2) - 1 + (0:nT_hp-1)';
m2_c = @(col) arrayfun(@(k) h2a_pick(m2_T.(col), m2_k, k), m2_kr);
m2_pp = m2_c('prop_gap')/4; m2_sp = m2_c('stamp_gap');   % the /4 bridge visible
f2 = find(isfinite(m2_pp), 1, 'last'); m2_pp(f2+1:end) = m2_pp(f2); f2 = find(isfinite(m2_sp), 1, 'last'); m2_sp(f2+1:end) = m2_sp(f2);
assert(all(isfinite([m2_pp; m2_sp])), 'dwelling ROW SP.M2: the property-tax data do not cover the window');
dbase.AU_TAU_STAMP_GAP = dseries(m2_sp, dbase.dates(1), 'AU_TAU_STAMP_GAP');
dbase.res_AU_TAU_STAMP_GAP = dseries([0; m2_sp(2:end) - port_hp.au_rho_tau_stamp*m2_sp(1:end-1)], dbase.dates(1), 'res_AU_TAU_STAMP_GAP');
fprintf('dwelling ROW SP.M2: land tax / stamp duty on DATA -- sd %.6f / %.6f\n', std(m2_pp), std(m2_sp));

% AU_UC_TREND is DRIVEN, so its history is generated by its own ported law (§6 trap 2).
uc_rr = (dbase.AU_I_GAP.data - dbase.AU_PI_GAP.data)/100;     % the /100 is production's own
uc_f  = isfinite(uc_rr);
uc_tr = nan(nT_hp,1); uc_i0 = find(uc_f,1); uc_tr(1:uc_i0) = 0;
for t = uc_i0+1:nT_hp
    if uc_f(t-1), uc_tr(t) = port_hp.au_rho_uc_tr*uc_tr(t-1) + (1-port_hp.au_rho_uc_tr)*uc_rr(t-1);
    else,         uc_tr(t) = uc_tr(t-1); end
end
dbase.AU_UC_TREND = dseries(uc_tr, dbase.dates(1), 'AU_UC_TREND');

% ⭑⭑⭑ AU_PH_GAP — THE ONE CONSTRUCTION CHOICE IN THIS STEP, AND PRODUCTION'S OWN STEADY
% STATE IS WHAT SETTLES IT. au_pac.mod:3616 says `ph_gap = 0;  // housing prices at trend at
% SS` and :3615 says `dln_ph = 0;  // zero real housing price growth at SS`. ⇒ ph_gap IS the
% deviation of the REAL house price FROM ITS TREND, by production's own definition -- not a
% raw level. P69's data is a NOMINAL index with a strong trend (real growth ~ +0.8 %/q since
% 1993), so accumulating it raw would put a TRENDING object into a slot production defines as
% trendless: §1.-193's ln_P refusal in a new costume. The trend is therefore removed, and
% that removal is a DECLARED NORMALISATION (the M5 STEP A idiom), disclosed in the report.
% ⛔ AU_DLN_PH IS BUILT AS diff(AU_PH_GAP), NOT INDEPENDENTLY. AU_PH_GAP's equation is a
% RESIDUAL-FREE identity, so the accumulation must hold to machine precision; building the
% two separately is exactly how §6 trap 2 broke WALL 1 twice.
% ⭐ ROW SP.M10 (register §1.-942/-943, R298): the level is data/house_price_q.csv -- ABS 6416 RPPI + 6432 from 2003Q3, back-chained on the BIS
% Australian residential property price index (Q:AU:N:628) before it (data/build_house_price_q.py). [superseded 2026-10-22, row SP.M10]
% data/house_price_spliced_ext.csv, whose pre-2003Q3 segment was the undocumented data/house_price_history_long.csv.
ph_T   = auspac_cut(readtable(fullfile('..', '..', 'data', 'house_price_q.csv')), 'house_price_q.csv');   % E1 (register 1.-715)
ph_d   = datetime(ph_T.date);
ph_q   = year(ph_d)*4 + floor((month(ph_d)-1)/3);            % integer quarter index
ph_v   = log(ph_T.ph_spliced(:));
% ⛔ ALIGNED THROUGH char(dates), THE IDIOM THIS FILE ALREADY USES (see the range line in the
% report below), NOT through the dates object's internals. Positional splicing of two
% independently sourced series is EXACTLY Check Y's class -- the guard that fired on
% fiscal.m:36 -- so the join is on the DATE, and how many quarters matched is asserted.
ph_ds  = char(dbase.dates(1));                               % e.g. '1993Q2'
tk     = sscanf(ph_ds, '%dQ%d');
assert(numel(tk) == 2, 'dwelling: could not parse dbase start date "%s"', ph_ds);
t0q    = tk(1)*4 + (tk(2)-1);
ph_al  = nan(nT_hp,1);
for t = 1:nT_hp
    j = find(ph_q == t0q + (t-1), 1);
    if ~isempty(j), ph_al(t) = ph_v(j); end
end
assert(sum(isfinite(ph_al)) > auspac_min_obs(100), ...   % E1 (register 1.-715): auspac_min_obs = 100 unless AUSPAC_DATA_END
    ['dwelling: the house-price join matched only %d of %d quarters from %s -- a DATE ' ...
     'ALIGNMENT failure, not a data gap (the file carries 226 obs, 1970Q1 to 2026Q2).'], ...
    sum(isfinite(ph_al)), nT_hp, ph_ds);
ph_cpi = log(dbase.AU_PQ.data);                               % AUSPAC's CPI == AU_PQ
ph_re  = ph_al - ph_cpi;                                      % log REAL house price
ph_ok  = isfinite(ph_re);
assert(sum(ph_ok) > auspac_min_obs(100), 'dwelling: real house-price series has only %d usable obs', sum(ph_ok));
ph_idx = (1:nT_hp)';
ph_b   = [ones(sum(ph_ok),1) ph_idx(ph_ok)] \ ph_re(ph_ok);   % linear trend
ph_gp  = nan(nT_hp,1);
ph_gp(ph_ok) = ph_re(ph_ok) - ([ones(sum(ph_ok),1) ph_idx(ph_ok)] * ph_b);
% ⛔⛔ CONTROL C2, ASSERTED ON DATA BEFORE THE MODEL RUNS, AND IT MUST FAIL FOR THE RAW
% SERIES. If the de-trend were a no-op the normalisation would be decoration; this measures
% that the raw real house price carries a large per-quarter drift and the de-trended one
% does not. A comment could not have caught a no-op here.
c2_raw = ph_b(2);                                             % raw drift, log per quarter
c2_det = [ones(sum(ph_ok),1) ph_idx(ph_ok)] \ ph_gp(ph_ok);
assert(abs(c2_raw) > 1e-4, ...
    ['dwelling: CONTROL C2 DID NOT FIRE -- the raw real house price drifts only %.2e/q, so ' ...
     'the de-trend is a no-op and AU_PH_GAP needs no normalisation. K3.'], c2_raw);
assert(abs(c2_det(2)) < 1e-10, ...
    'dwelling: de-trended AU_PH_GAP still drifts %.2e/q -- the normalisation failed', c2_det(2));
dbase.AU_PH_GAP = dseries(ph_gp, dbase.dates(1), 'AU_PH_GAP');
ph_dl = [NaN; diff(ph_gp)];
dbase.AU_DLN_PH = dseries(ph_dl, dbase.dates(1), 'AU_DLN_PH');

% AU_PH_EQ and AU_UC_H_GAP are IDENTITIES -- their histories are exactly their definitions.
ph_eqh = nan(nT_hp,1);
ph_eqh(2:end) = -port_hp.au_theta_uc*uc_tr(1:end-1) ...
                - port_hp.au_theta_stamp*m2_sp(1:end-1);   % ROW SP.M2: the stamp gap is data
dbase.AU_PH_EQ = dseries(ph_eqh, dbase.dates(1), 'AU_PH_EQ');
% ⭐ R367 (register §1.-1059): AU_UC_H_GAP (and AU_TAU_PROP_GAP, its only feeder) are DELETED; their histories are no longer built.
% ⭑ KILL-3: every driven state must MOVE, or the chain is decoration.
for nmk = {'AU_UC_TREND','AU_PH_GAP','AU_DLN_PH','AU_PH_EQ'}   % R367: AU_UC_H_GAP deleted
    vv = dbase.(nmk{1}).data; vv = vv(isfinite(vv));
    assert(~isempty(vv) && std(vv) > 1e-8, 'dwelling: %s is degenerate', nmk{1});
end

% ⭐ R367: the STEP B 100x guard on AU_UC_H_GAP is RETIRED with the variable (no equation read it).
% ⭐ REVIEW ROW 4.3 (register §1.-1173; ruling R435): THE HOUSE-PRICE LAW's SPEEDS ARE ESTIMATED ON AUSTRALIAN DATA. OLS of the law as it
% ships (no constant), sample 1995Q1 on without 2020Q1-2021Q4. Persistence is ADOPTED when significant (R89's rule); the correction speed
% when it rejects the reference value it replaces. The two loadings are NOT identified by this regression (the real-rate loading is -0.02 to -0.52 across
% three samples, none significant: the cash rate responds to the housing cycle) and stay CALIBRATED, BOTH at the reference's LONG-RUN
% value (loading over speed held; the housing-demand loading since row 4.3, the real-rate loading since programme CO, 2026-11-13,
% register §1.-1174, row CO4 fallback E). The reference's impact value for the rate loading (-0.8253) paired with a sixfold slower correction
% speed had raised the rate leg's long-run effect sixfold (-1.12 to -6.8 % per +100 bp, the fit rejecting it at t +3.4); the long-run
% loading is not rejected by the fit. AUSPAC_PHR=ported keeps the reference's rate loading and leaves the rest of row 4.3 on.
% AUSPAC_PH=ported restores the four reference values.
ph4_rtxt = 'PORTED (AUSPAC_PH=ported)'; ph4_ntxt = 'the reference values are shipped (AUSPAC_PH=ported)';
ph4 = struct('rho', port_hp.au_rho_ph, 'lam', port_hp.au_lambda_ph, 'r', port_hp.au_alpha_ph_r, 'hd', port_hp.au_alpha_ph_hd, 'tag', 'PORTED (AUSPAC_PH=ported)');
ph4_t = (find(dbase.dates == dates('1995Q1')):nT_hp)'; ph4_cv = dbase.dates(ph4_t) >= dates('2020Q1') & dbase.dates(ph4_t) <= dates('2021Q4'); ph4_t = ph4_t(~ph4_cv);
ph4_hd = dbase.AU_HD_GAP.data;
ph4_y = ph_dl(ph4_t); ph4_X = [ph_dl(ph4_t-1), uc_rr(ph4_t-1), -(ph_gp(ph4_t-1) - ph_eqh(ph4_t-1)), ph4_hd(ph4_t-1)];
% ⭐ ROW PHT (2026-11-22, the review after batch TR2): target trends in the FIT only, batch TR2's method. The level gap carries the long price rise to 2003;
% with no trend the fit reads it as slow adjustment (speed 0.030, t 1.9) and finds no rate effect (+0.004). A constant, a linear trend and one that stops
% at 2003Q3 (the best-fitting kink, half-yearly grid 1999-2019) are regressors of the fit and stay out of the law. AUSPAC_PHT=notrend restores the fit before.
ph4_how = 'no trend in the fit (AUSPAC_PHT=notrend)';
if ~strcmp(getenv('AUSPAC_PHT'), 'notrend')
    ph4_kq = find(dbase.dates == dates('2003Q3')); assert(isscalar(ph4_kq), 'dwelling ROW PHT: 2003Q3 is not on the data base');
    ph4_X = [ph4_X, ones(numel(ph4_t), 1), ph4_t - 1, min(ph4_t - 1, ph4_kq)];
    ph4_how = 'ROW PHT: fitted with a constant, a linear trend and a trend that stops at 2003Q3 (regressors of the fit, not in the law)';
end
ph4_k = isfinite(ph4_y) & all(isfinite(ph4_X), 2); ph4_y = ph4_y(ph4_k); ph4_X = ph4_X(ph4_k, :);
ph4_b = ph4_X \ ph4_y; ph4_e = ph4_y - ph4_X*ph4_b; ph4_se = sqrt(diag((ph4_e'*ph4_e)/(numel(ph4_y) - size(ph4_X, 2)) * inv(ph4_X'*ph4_X))); ph4_tv = ph4_b ./ ph4_se;
assert(numel(ph4_y) > auspac_min_obs(80) && all(isfinite(ph4_tv)), 'dwelling REVIEW ROW 4.3: the house-price OLS did not return');
if ~strcmp(getenv('AUSPAC_PH'), 'ported')
    % the speed is adopted on the test AGAINST THE REFERENCE VALUE IT REPLACES (rejected at t about -9), not on its t against zero, which is
    % borderline (1.9 here; 2.0-2.4 on the full and the pre-2020 samples): a correction speed cannot be zero, and the reference's cannot stand.
    assert(abs(ph4_tv(1)) >= 1.96 && abs((ph4_b(3) - port_hp.au_lambda_ph)/ph4_se(3)) >= 1.96 && ph4_b(1) > 0 && ph4_b(1) < 1 && ph4_b(3) > 0 && ph4_b(3) < 1, ...
           'dwelling REVIEW ROW 4.3: persistence %.4f (t %.2f) or speed %.4f (t %.2f) is not a stable estimate that rejects the reference -- set AUSPAC_PH=ported and re-rule', ph4_b(1), ph4_tv(1), ph4_b(3), ph4_tv(3));
    ph4.rho = ph4_b(1); ph4.lam = ph4_b(3); ph4.hd = port_hp.au_alpha_ph_hd * ph4_b(3) / port_hp.au_lambda_ph; ph4.tag = 'ESTIMATED speeds, CALIBRATED loadings (long run held)';
    set_param_value('au_rho_ph', ph4.rho); set_param_value('au_lambda_ph', ph4.lam); set_param_value('au_alpha_ph_hd', ph4.hd);
    ph4_ntxt = 'the two speeds and the housing-demand loading are NO LONGER the reference''s';
    if ~strcmp(getenv('AUSPAC_PHR'), 'ported')
        % ROW CO4/E (programme CO, 2026-11-13, register §1.-1174): the reference's LONG-RUN rate loading at the estimated speed, as the housing-demand loading above
        ph4.r = port_hp.au_alpha_ph_r * ph4_b(3) / port_hp.au_lambda_ph;
        ph4_rlr = ph4.r; ph4_phr = ~strcmp(getenv('AUSPAC_PHR'), 'longrun');
        % ⭐ ROW PHR (register 1.-1184; ruling R446, the principal, 2026-11-17: "take -0.47"). The loading is CALIBRATED at -0.47: the largest value the
        % acceptance test below admits on this sample (the free estimate's 95 % interval reaches about -0.474) and close to the law's estimate to
        % 2019Q4 (-0.52, t -1.83). Row CO4/E's long-run value (-0.136) gave dwellings -0.35 % per +100 bp against a comparator band of -2.5..-0.64;
        % refused on battery DWF2's model by wall W3e on the consumption host; landed with programme A3's investment rows (register 1.-1187), with
        % which every forward wall but the opened price host holds. AUSPAC_PHR=longrun restores row CO4/E's value.
        if ph4_phr, ph4.r = -0.47; end
        % acceptance test: the free estimate must not reject the rescaled loading it is replaced by (predicted t +0.57 at NTL2); else the loading is not supported
        assert(abs((ph4_b(2) - ph4.r)/ph4_se(2)) < 1.96, 'dwelling REVIEW ROW CO4/E: the free real-rate estimate %.4f rejects the shipped long-run loading %.4f (t %.2f) -- set AUSPAC_PHR=ported and re-rule', ph4_b(2), ph4.r, (ph4_b(2) - ph4.r)/ph4_se(2));
        set_param_value('au_alpha_ph_r', ph4.r);
        ph4_ntxt = 'the two speeds and the housing-demand and real-rate loadings are NO LONGER the reference''s';
        ph4_rtxt = 'CALIBRATED: the reference''s long-run effect at the estimated speed, reference x speed / reference speed (ROW CO4/E, programme CO, register §1.-1174; AUSPAC_PHR=ported keeps the reference value)';
        if ph4_phr, ph4_rtxt = sprintf('CALIBRATED at -0.47 (ROW PHR, ruled in register 1.-1184, R446; landed in 1.-1187): the largest loading the block''s acceptance test admits, near the estimate to 2019Q4; row CO4/E''s long-run value was %.4f (AUSPAC_PHR=longrun restores it; AUSPAC_PHR=ported keeps the reference value)', ph4_rlr); end
    else
        ph4.tag = 'ESTIMATED speeds, CALIBRATED loadings (rate loading at the reference impact value, AUSPAC_PHR=ported)';
        ph4_rtxt = 'CALIBRATED at the reference impact value (AUSPAC_PHR=ported; not identified)';
    end
end
fprintf('dwelling REVIEW ROW 4.3 (%s): OLS T %d -- persistence %+.4f (t %.2f; reference %.4f), real rate %+.4f (t %.2f; reference %.4f, t against it %+.2f), speed %+.4f (t %.2f; reference %.4f, t against it %+.2f), housing demand %+.4f (t %.2f; reference %.4f); SHIPPED persistence %.4f, speed %.4f, real rate %.4f, housing demand %.4f\n', ...
        ph4.tag, numel(ph4_y), ph4_b(1), ph4_tv(1), port_hp.au_rho_ph, ph4_b(2), ph4_tv(2), port_hp.au_alpha_ph_r, (ph4_b(2) - port_hp.au_alpha_ph_r)/ph4_se(2), ph4_b(3), ph4_tv(3), port_hp.au_lambda_ph, (ph4_b(3) - port_hp.au_lambda_ph)/ph4_se(3), ph4_b(4), ph4_tv(4), port_hp.au_alpha_ph_hd, ph4.rho, ph4.lam, ph4.r, ph4.hd);
% the law's two roots, printed for Check ROOTS's reader (x^2 - (1 + rho - lam) x + rho)
ph4_rt = roots([1, -(1 + ph4.rho - ph4.lam), ph4.rho]);
fprintf('dwelling REVIEW ROW 4.3: house-price law roots %s (modulus %.4f / %.4f)\n', mat2str(ph4_rt.', 5), abs(ph4_rt(1)), abs(ph4_rt(2)));
% ======================================================================

% Target: constant estimated, accelerator elasticity imposed at 1 (in the .mod).
% ======================================================================
% ⭑ M6 STAGE 7 STEP F — dln_ih_1 (au_pac.mod:2816) and the dwelling-services deflator
% pi_Q_dw / p_Qdw_level (:2539/:2541). ⛔ ABOVE THE dyn_ols CALL (run-rule 11).
% ⭐ ROW DW-E (ruling R419, register §1.-1148): ESTIMATED by pdw_ols.m on the hoisted data series (dwelling_deflator.m, pilot 7a, ran the same estimator on the same series).
% [superseded 2026-11-07, ROW DW-E] struct('au_rho_pdw', pprod('rho_pdw'), 'au_phi_w_pdw', pprod('phi_w_pdw')), the ported values.
dwe_pw = dbase.AU_PIW_GAP.data; dwe_ok = find(isfinite(dwe_pw));
[dwe_rho, dwe_phi, dwe_st] = pdw_ols(dbase.AU_PI_Q_DW.data - pdw_market(dbase, pprod), dwe_pw, dwe_ok(1), dwe_ok(end), 'phi0');   % ROW R426 (ruling R426, register §1.-1157): the relative series   % RULING R420 (register §1.-1149): phi IMPOSED 0
port_fd = struct('au_rho_pdw', dwe_rho, 'au_phi_w_pdw', dwe_phi);
fnfd = fieldnames(port_fd);
for k = 1:numel(fnfd), set_param_value(fnfd{k}, port_fd.(fnfd{k})); end
fd_worst = 0;
for k = 1:numel(fnfd), fd_worst = max(fd_worst, abs(pval(fnfd{k}) - port_fd.(fnfd{k}))); end
assert(fd_worst < 1e-12, 'dwelling STEP F: port failed, worst |diff| %.3e', fd_worst);

ih_l  = log(dbase.AU_IH.data);
d_ih  = [NaN; 100*diff(ih_l)];
% pi_Q_dw generated by its OWN ported law on AU_PIW_GAP, zero innovations (the tau_PAYG idiom);
% p_Qdw_level is its exact cumulation, so the residual-free identity holds to machine precision.
pw   = dbase.AU_PIW_GAP.data;
nT_d = dbase.nobs;
pq   = nan(nT_d,1); pl = nan(nT_d,1);
okd  = find(isfinite(pw)); d0 = okd(1); d1 = okd(end);
pq(d0-1+(d0==1)) = 0; pl(d0-1+(d0==1)) = 0;
if d0 > 1, pq(d0-1) = 0; pl(d0-1) = 0; end
for t = max(d0,2):d1
    pq(t) = pval('au_rho_pdw')*pq(t-1) + pval('au_phi_w_pdw')*pw(t);
    pl(t) = pl(t-1) + pq(t);
end
[pq, pl, h2b_res_dw] = h2b_dwelling_overlay(pq, pl, pw, pval('au_rho_pdw'), pval('au_phi_w_pdw'), d0, d1, dbase, pdw_market(dbase, pprod));   % ROW SP.H2b: the data overlay
% ⭐ LADDER ROW 2.3b — CONTROL 2.3b-C2: these three series were ALREADY built at PILOT 7a by
% dwelling_deflator.m (the hoist that lets prices run before this block). The rebuild above is kept
% verbatim and must reproduce them to 1e-12 over the whole series — a coefficient changed in one
% place and not the other is caught here, and NaN patterns must agree too. Can be seen to fail.
for nm_c2 = {'AU_PI_Q_DW', 'AU_P_QDW_LEVEL'}   % R367: AU_DLN_IH_L1 deleted
    assert(any(strcmp(dbase.name, nm_c2{1})), 'dwelling ROW 2.3b (C2): %s is not on the dbase — dwelling_deflator.m did not run at 7a', nm_c2{1});
end
c2_pairs = {dbase.AU_PI_Q_DW.data, pq; dbase.AU_P_QDW_LEVEL.data, pl};   % R367: AU_DLN_IH_L1 deleted
for k_c2 = 1:size(c2_pairs, 1)
    a_c2 = c2_pairs{k_c2, 1}; b_c2 = c2_pairs{k_c2, 2};
    assert(isequal(isfinite(a_c2), isfinite(b_c2)) && max(abs(a_c2(isfinite(a_c2)) - b_c2(isfinite(b_c2)))) < 1e-12, ...
        'dwelling ROW 2.3b (C2): the hoisted deflator series %d differs from the in-block rebuild', k_c2);
end
dbase.AU_PI_Q_DW     = dseries(pq, dbase.dates(1), 'AU_PI_Q_DW');
dbase.AU_P_QDW_LEVEL = dseries(pl, dbase.dates(1), 'AU_P_QDW_LEVEL');
dbase.res_AU_PI_Q_DW = dseries(h2b_res_dw, dbase.dates(1), 'res_AU_PI_Q_DW');   % ROW SP.H2b: data minus the law
pqc = pq(isfinite(pq));
assert(std(pqc) > 1e-10, ...
    'dwelling STEP F: CONTROL — AU_PI_Q_DW has no variation (std %.3e); the pi_w_gap leg is dead', std(pqc));
fd_piqdw_std = std(pqc);
% R367: AU_DLN_IH_L1 deleted (no equation read it); its control goes with it.
% ======================================================================

dbase = dyn_ols(dbase, {'AU_DWL_TARGET', 'AU_IH_O'}, {'AU_DWL_TARGET'}, {}, ...
                {{'au_dwl_tar_const'}}, rangeOLS);

% Companion pair by SUR. Legitimate here: the O-target's growth and the real rate
% gap are genuinely different series, so the cross-equation residual covariance is
% nonsingular (the mining block's singularity was an O-target regressed on its own
% single driver — §1.-72).
% au_i_gap_ar_L1 is GONE: the shared belief core supplies AU_I_GAP with production's own
% b_i_gap law (ported coefficients), so there is no native AR speed left to estimate here.
% ⚠ AU_I_GAP IS NO LONGER ESTIMATED HERE. It is a shared-core state carrying production's
% ported b_i_gap law, and estimating a ported law would be the §1.-136 violation the whole
% programme exists to avoid.
sur(dbase, {'au_ih_o_drift', 'au_ih_o_ar_L1', 'au_hd_gap_ar_L1'}, ...
    {'AU_IH_O', 'AU_HD_GAP'}, 'AU_IH_O', true, rangeOLS);

% PAC host by NLS on the composite target.
% The host now error-corrects to the FULL composite target (§1.-74), so the target
% variable itself has to be on the database before NLS — it is an endogenous defined
% by the target equation, so equation.evaluate builds it from the pieces just fitted.
dbase = equation.evaluate(dbase, {'AU_IH_TARGET'});
% ⭐ LADDER ROW 2.3b — CONTROLS 2.3b-C3 / C4 on the LIVE target law WITH the a_ih_pnew leg, evaluated
% over the WHOLE series from the dbase (never over a range this file just wrote — §6). The dbase history
% above is the BELIEF form by design (dwelling.mod:402, the Zimic rename; Check H pins the wedge as
% ZIMIC): this control does not switch it, it MEASURES the live law with the new leg beside it.
pnew_gap = (dbase.AU_P_IH_L.data - dbase.AU_P_C_L.data)/100;                 % PERCENT - PERCENT, /100 -> FRACTION
pnew_gap_l1 = [NaN; pnew_gap(1:end-1)];
% ⭐ LADDER ROW 1.9 (T20): the live law reads its three gap legs at (-1) (dwelling.mod, production's
% :2192 timing), so this control lags the same three series -- a control must see the law the joint
% model runs (§6). Before row 1.9 the three were read contemporaneously here and in the .mod.
% ⭐ R367 (register §1.-1059): control 2.3b-C3 (the RETIRED live law with the a_ih_pnew leg) is retired with the loadings it read.
% C4 the unit-class guard (the STEP B idiom): the regressor must be FRACTION-scaled or au_ih_pnew, which is
% production's RAW coefficient on a fraction, is a 100x error.
pg_chk = pnew_gap(isfinite(pnew_gap)); ig_chk2 = dbase.AU_I_GAP.data; ig_chk2 = ig_chk2(isfinite(ig_chk2));
% ⭐ ROW SP.H2a (register §1.-917): C4 RETIRED, SELF-ASSERTING. The new-dwelling relative-price leg left the LIVE target at row SP.L2
% (dwelling.mod: AU_IH_TARGET_tmp = AU_IH_O + au_ih_hat_w*AU_IH_HAT); C3/C4 above measure that retired law. On the actual dwelling IPD (row SP.H2a) the
% relative price trends (+40 % over 1995-2026), so C4's unit heuristic fired on a leg the model does not have. If the leg ever returns, this fails and
% C4 must be restored with a trend-aware unit test. [superseded 2026-10-19, row SP.H2a] assert(std(pg_chk) < std(ig_chk2)/10, ...).
dw_live = regexp(fileread('dwelling.mod'), '(?m)^\s*AU_IH_TARGET_tmp\s*=[^;]*;', 'match', 'once');
assert(~isempty(dw_live) && ~contains(dw_live, 'au_ih_pnew'), ...
    'dwelling ROW SP.H2a: the new-dwelling relative-price leg is BACK in the live target -- restore control C4 (row 2.3b) with a trend-aware unit test');
fprintf('dwelling ROW 2.3b/SP.H2a: C3 and C4 RETIRED (R367; the leg is not in the live target; sd(gap) %.5f)\n', std(pg_chk));
dbase.res_AU_IH = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_IH');
pac.initialize('pac_ih');
pac.update.expectation('pac_ih');
pac.estimate.nls('AU_DWL_PAC', eparams_h, dbase, rangePAC, 'annealing');

% ---- the NATIVE fit (comparator), then the PORT, then the RE-MINT (§1.-143(5)) ---------
nat_ec_ih = pval('au_ecm_pac_ih'); nat_L1_ih = pval('au_ih_pac_L1'); nat_dy_ih = pval('au_ih_dy');
global oo_; nat_T_h = oo_.pac.pac_ih.student; nat_N_h = oo_.pac.pac_ih.parnames;   % ROW DB2.2: the native fit's t (vs zero), for the anchor tests in the report
% ---- ROW E1-ih (register 1.-601): R89. EC speed and dy unidentified -> imposed (b0_ih, 0); the lag re-estimated CONDITIONAL on them.
global oo_
set_param_value('au_ecm_pac_ih', pprod('b0_ih')); set_param_value('au_ih_dy', 0);
eparams_hc = rmfield(eparams_h, {'au_ecm_pac_ih', 'au_ih_dy'});
pac.update.expectation('pac_ih');
pac.estimate.nls('AU_DWL_PAC', eparams_hc, dbase, rangePAC, 'annealing');
cL1h = oo_.pac.pac_ih.estimator(strcmp(oo_.pac.pac_ih.parnames, 'au_ih_pac_L1')); tL1h = oo_.pac.pac_ih.student(strcmp(oo_.pac.pac_ih.parnames, 'au_ih_pac_L1'));
assert(isscalar(cL1h) && isfinite(tL1h), 'dwelling ROW E1-ih: the conditional NLS did not return the lag');
L1h_live = pprod('b1_ih'); L1h_tag = sprintf('b1_ih, ported (ROW E1-ih: conditional NLS %+.4f, t %.2f < 1.96; b2_ih = 0 asserted)', cL1h, tL1h);
if abs(tL1h) >= 1.96, L1h_live = cL1h; L1h_tag = sprintf('ESTIMATED (ROW E1-ih, R89: NLS conditional on the fixed EC speed and dy, t %.2f; b2_ih = 0 asserted)', tL1h); end
% ⚠ RV1.7 (2026-10-27): the two speeds below are SET AS LITERALS, the SP.L1 profile's point values (R259/R262); L1h_live / L1h_tag above are computed
% and NOT applied -- the conditional NLS of ROW E1-ih is reported, the literals are what the model runs.
% ⭐ ROW IHT (BATCH TR2, ruling R466, register §1.-1202): the speed is the PAC-consistent profile's optimum WITH A LINEAR TREND IN THE TARGET in the fit
% (ECB-MC carries a trend in its residential-investment target). The target outgrew dwelling investment by 1.1 % a year over 1996-2026, so the gap the
% no-trend profile read was not stationary and its speed was biased to zero: the optimum is 0.07 (95 % set 0.03..0.11) with no trend and 0.15
% (0.09..0.22) with it; the trend's t is -4.7 and the speed before the row is rejected (LR 8.1). The same with a dummy on each quarter of 2020-21 and
% with the short-run legs held; a kink adds nothing (close_out_2026-11-13/tools/a3/tr_pac_t0.m, evidence/a3/tr2/tr_pac_t0_dwelling.txt). The trend
% stays OUT of the law: the baseline re-bases the target at the launch ('T' mode). AUSPAC_IHT=notrend restores the speed before the row.
% [superseded 2026-11-22, ROW IHT] set_param_value('au_ecm_pac_ih', 0.05): ROW SP.L1 (R259, §1.-877), the no-trend profile (interval 0.020..0.080).
iht_ec = 0.15; iht_how = 'ROW IHT, R466: the profile with a linear target trend in the fit, 95% LR set 0.09..0.22; the no-trend speed 0.05 [superseded] rejected, LR 8.1';
if strcmp(getenv('AUSPAC_IHT'), 'notrend'), iht_ec = 0.05; iht_how = 'AUSPAC_IHT=notrend, ROW SP.L1: the no-trend profile, 95% LR interval 0.020..0.080'; end
set_param_value('au_ecm_pac_ih', iht_ec);   % ⭐ ROW IHT / ROW SP.L1: ESTIMATED, PAC-consistent profile (b0_ih 0.5397 rejected, LR 236)
set_param_value('au_ih_pac_L1',  0.20);   % ⭐ ROW SP.L1 (R259): ESTIMATED jointly (set 0.05..0.30; the E1-ih value 0.5665 rejected)
set_param_value('au_ih_dy',      0);
% ---- S9 R1 PROBE SWITCH (default OFF, asserted inert; PREREG_S9_R1_SPEED_ADJUDICATION.md) ----
% Declines the port overwrite above for this host when AUSPAC_R1_NATIVE names it, so the
% expectation re-mint below runs on the NATIVE fit and port_ok correctly goes FALSE (C-R1b).
r1_probe = r1_native('dwelling', {'au_ecm_pac_ih', nat_ec_ih; 'au_ih_pac_L1', nat_L1_ih; 'au_ih_dy', nat_dy_ih});
pac.update.expectation('pac_ih');
port_ok = abs(pval('au_ecm_pac_ih') - iht_ec) < 1e-12 && abs(pval('au_ih_pac_L1') - 0.20) < 1e-12 ...
       && pval('au_ih_dy') == 0 && abs(pval('au_ih_ygap_sr') - pprod('b3_ih')) < 1e-12 && abs(pval('au_ih_pop') - pprod('kappa_ih_pop')) < 1e-12;

try
    pac.print('pac_ih', 'AU_DWL_PAC');
    pacprint_ok = true;
catch ME_print
    pacprint_ok = false;   % expected on a composite target (print_expectations.m:442)
    fprintf('NOTE pac.print failed on the composite target: %s\n', ME_print.message);
end

fid = fopen('dwelling_block_report.txt', 'w');
fprintf(fid, 'AUSPAC dwelling investment — COMPOSITE (Design II) target\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'estimation range: target/companion %s..%s, host %s..%s (DERIVED)\n\n', ...
        char(rangeOLS(1)), char(rangeOLS(end)), char(rangePAC(1)), char(rangePAC(end)));
fprintf(fid, 'PER-BLOCK PRECONDITION (§1.-72), read off the compiled model:\n');
fprintf(fid, '  a_ih_i  = 0        a_ih_pi = 0       a_ih_u = 0       -> DEAD, not declared\n');
fprintf(fid, '  a_ih_uc = -0.4966  a_ih_hd = 0.301   a_ih_ph = 0.0434 a_ih_pnew = 0.1736 -> LIVE (all four PORTED since row 2.3b)\n');
fprintf(fid, '  verdict: DESIGN II. The live content is entirely HOUSING-SPECIFIC — the\n');
fprintf(fid, '  rate/inflation/slack legs consumption loads are all zero here, so a composite\n');
fprintf(fid, '  built by analogy with consumption would have declared the wrong components.\n\n');
fprintf(fid, '=== estimated (ROW SP.L1, R259 -- PAC-consistent concentrated NLS, h re-minted per grid point, ex-2020/21; grid optimum) ===\n');
fprintf(fid, '  %-24s = %+.10f   (%s; production b0_ih 0.5397 rejected, LR 236)\n', 'au_ecm_pac_ih', pval('au_ecm_pac_ih'), iht_how);
fprintf(fid, '  %-24s = %+.10f   (95%% LR set 0.05..0.30; the E1-ih value 0.5665 rejected; superseded E1-ih tag: %s)\n', 'au_ih_pac_L1', pval('au_ih_pac_L1'), L1h_tag);
fprintf(fid, '=== CALIBRATED (ROW SP.L1, R261) ===\n');
fprintf(fid, '  %-24s = %+.10f   <- b3_ih on diff(AU_Y_GAP), the ported value KEPT (R261): AU OLS 2.24 is mostly the mechanical part\n', 'au_ih_ygap_sr', pval('au_ih_ygap_sr'));
fprintf(fid, '                              (dwellings are inside GDP; predicted bias +1.52); dwelling-free 2SLS -4.45 (t -3.23) wrong-signed ex-2020/21,\n');
fprintf(fid, '                              -0.82 (t -1.44) full sample; ECB-BASE 0.227, FR-BDF 0.49 (SP.L1, evidence/sp_l/sp_l1_simul.txt)\n');
fprintf(fid, '=== PORTED (READ from auspac/ported/model_object.json — never typed; rule P61 under R3) ====\n');
fprintf(fid, '  %-24s = %+.10f   <- kappa_ih_pop on diff(AU_POP_L) (production: TREND dln_pop_bar — disclosed)\n', 'au_ih_pop', pval('au_ih_pop'));
fprintf(fid, '  %-24s = %+.10f   <- RETIRED: production has no GDP-growth host leg\n', 'au_ih_dy', pval('au_ih_dy'));
fprintf(fid, '  %-24s = %+.10f   <- rho_ih_aux  (var_ih own lag; rho + a_ih_y == 1 asserted)\n', 'au_ih_hat_rho', pval('au_ih_hat_rho'));
fprintf(fid, '  %-24s = %+.10f   <- a_ih_y      (the FULL income elasticity; the a_ih_y*w_qn_nm variant was REFUSED)\n', 'au_ih_hat_y', pval('au_ih_hat_y'));
fprintf(fid, '  %-24s = %+.10f   <- CALIBRATED (ROW IHR, register 1.-1182): (4/100) x b_uc x (1 - rho), b_uc -1.2968 the AU user-cost coefficient in ECB-BASE''s form (NW t -1.37); the ported satellite value was -0.004966 (AUSPAC_IHHAT=ported)\n', 'au_ih_hat_i', pval('au_ih_hat_i'));
fprintf(fid, '  %-24s = %+.10f   <- CALIBRATED (ROW IHR): minus the rate loading, so the pair is a real rate; the ported satellite value was +0.003132. pprod() returns 0 for both --\n', 'au_ih_hat_pi', pval('au_ih_hat_pi'));
fprintf(fid, '       the LIVE model retires them because it routes the rate through uc_h_gap, which the COMPANION\n');
fprintf(fid, '       does not carry. Check N adjudicates the divergence DELIBERATE (satellite_fidelity_pin.txt:57-58).\n');
fprintf(fid, 'imposed (disclosed):\n');
fprintf(fid, '  %-24s = %+.10f   the ll component''s target weight, 1 BY CONSTRUCTION (production''s companion\n', 'au_ih_hat_w', pval('au_ih_hat_w'));
fprintf(fid, '       target IS ih_hat). Written as a NAMED parameter so pilot_gate WALL 6 can read the channel.\n');
fprintf(fid, '  the FOUR-SECTOR VA WEIGHTS (C7), all READ from model_object.json by make_belief_core.py:\n');
fprintf(fid, '  %-24s = %+.10f   <- w_qn_m\n',   'bc_w_qn_m',   pval('bc_w_qn_m'));
fprintf(fid, '  %-24s = %+.10f   <- w_qn_nm\n',  'bc_w_qn_nm',  pval('bc_w_qn_nm'));
fprintf(fid, '  %-24s = %+.10f   <- w_qn_ag  (production writes (w_qn_nm + w_qn_ag); the satellites\n', 'bc_w_qn_ag', pval('bc_w_qn_ag'));
fprintf(fid, '       fold agriculture into non-mining, which is why aux_*.mod carry w_qn_nm = %.4f)\n', pval('bc_w_qn_nm')+pval('bc_w_qn_ag'));
fprintf(fid, '  %-24s = %+.10f   <- w_qn_nmk\n', 'bc_w_qn_nmk', pval('bc_w_qn_nmk'));
fprintf(fid, '  %-24s = %+.10f   <- w_qn_dw\n',  'bc_w_qn_dw',  pval('bc_w_qn_dw'));
fprintf(fid, '       sum = %.12f (asserted EXACTLY 1: a_ih_y stays a UNIT long-run elasticity)\n', ...
        pval('bc_w_qn_m')+pval('bc_w_qn_nm')+pval('bc_w_qn_ag')+pval('bc_w_qn_nmk')+pval('bc_w_qn_dw'));
fprintf(fid, '  PORT LANDED (live values equal the port struct to 1e-12; the lag per ROW E1-ih) : %s\n', string(port_ok));
if r1_probe
    fprintf(fid, ['%s S9 R1 PROBE ACTIVE — the port overwrite was DECLINED for this host, so the\n' ...
                  '  live speeds above are the block''s OWN NATIVE FIT. PROBE RUN, never a landed\n' ...
                  '  configuration; PORT LANDED reads false BY DESIGN (control C-R1b, S9 R1).\n'], char(9888));
end
fprintf(fid, 'NATIVE FIT — comparator only, re-derived from data this cycle (no "="):\n');
fprintf(fid, '  au_ecm_pac_ih native %+.10f   live %+.10f   ratio %.2fx\n', nat_ec_ih, pval('au_ecm_pac_ih'), pval('au_ecm_pac_ih')/nat_ec_ih);
fprintf(fid, '  au_ih_pac_L1  native %+.10f   live %+.10f\n', nat_L1_ih, pval('au_ih_pac_L1'));
fprintf(fid, 'CONDITIONAL NLS (ROW E1-ih) -- EC %.4f and dy 0 held: au_ih_pac_L1 %+.6f (t %.2f)\n', pprod('b0_ih'), cL1h, tL1h);
fprintf(fid, '  au_ih_dy      native %+.10f   retired 0\n', nat_dy_ih);
anchor_test(fid, 'au_ecm_pac_ih', nat_ec_ih, nat_T_h(strcmp(nat_N_h, 'au_ecm_pac_ih')), pval('au_ecm_pac_ih'), length(rangePAC), sprintf('%s..%s', char(rangePAC(1)), char(rangePAC(end))), 'NLS native fit');   % ROW DB2.2
anchor_test(fid, 'au_ih_pac_L1', nat_L1_ih, nat_T_h(strcmp(nat_N_h, 'au_ih_pac_L1')), pval('au_ih_pac_L1'), length(rangePAC), sprintf('%s..%s', char(rangePAC(1)), char(rangePAC(end))), 'NLS native fit');   % ROW DB2.2
anchor_test(fid, 'au_ih_dy', nat_dy_ih, nat_T_h(strcmp(nat_N_h, 'au_ih_dy')), pval('au_ih_dy'), length(rangePAC), sprintf('%s..%s', char(rangePAC(1)), char(rangePAC(end))), 'NLS native fit');   % ROW DB2.2
fprintf(fid, '  R367 (register §1.-1059): au_ih_uc, au_ih_ph, au_ih_pnew, a_ih_hd_w, au_c_eg_h DELETED with AU_UC_H_GAP, AU_TAU_PROP_GAP and AU_DLN_IH_L1;\n');
fprintf(fid, '  the values printed below are the FROZEN REFERENCE''s (pprod), for the record -- none is compiled.\n');
fprintf(fid, '[superseded 2026-09-03, ladder row 2.3b: all three are ported now] NOT PORTED, S-3, sized: c_eg %+.4f on dln_ph(-1), a_ih_ph %+.4f, a_ih_pnew %+.4f — no house-price /\n', pprod('c_eg'), pprod('a_ih_ph'), pprod('a_ih_pnew'));
fprintf(fid, '  IH-deflator series in AUSPAC (UP-housing); rho_ih_aux %+.4f (target AR; LR gap response %.2fx impact).\n\n', pprod('rho_ih_aux'), 1/(1-pprod('rho_ih_aux')));
fprintf(fid, 'estimated:\n');
for nm = {'au_dwl_tar_const','au_ih_o_drift','au_ih_o_ar_L1'}
    fprintf(fid, '  %-24s = %+.10f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\nimposed (disclosed):\n');
fprintf(fid, '  %-24s = %+.10f   (unit LR elasticity; production imposes a_ih_y == 1-rho_ih_aux)\n', ...
        'au_dwl_scale', pval('au_dwl_scale'));
% ⛔ §6 TRAP 14, CAUGHT IN THIS FILE'S OWN REPORT AND FIXED. This line read "(= a_ih_uc/100,
% ... the /100 is the percent/q -> fraction bridge)" -- true of the RETIRED a_ih_uc_w and FALSE
% of au_ih_uc, which is production's RAW loading because AU_UC_H_GAP is FRACTION. I substituted
% the VARIABLE and left the PROSE, printing -0.4966 under a sentence describing -0.004966.
% ⭑ The number is now DERIVED FROM THE VALUE rather than asserted beside it.
fprintf(fid, '  %-24s = %+.10f   (= production a_ih_uc RAW, no bridge: it multiplies\n', ...
        'au_ih_uc', pprod('a_ih_uc'));
fprintf(fid, '                              AU_UC_H_GAP, which is FRACTION. M6 STAGE 7 STEP B\n');
fprintf(fid, '                              retired a_ih_uc_w = %+.6f, whose /100 existed ONLY\n', pprod('a_ih_uc')/100);
fprintf(fid, '                              because it multiplied the PERCENT AU_I_GAP.)\n');
% ⛔ CHECK V CAUGHT au_ih_ph AS A SILENT PORT — a LIVE parameter reaching the joint model with
% no provenance tag in any block report. ⭑ THAT IS §1.-193's LESSON REPEATED BY THE SAME
% AUTHOR: I tagged au_ih_uc (it replaced a line that already had one) and forgot its NEW
% sibling, which had no line to inherit. The guard is the only thing that would have caught it.
fprintf(fid, '  %-24s = %+.10f   (= production a_ih_ph, RAW: AU_PH_GAP is FRACTION, as is\n', ...
        'au_ih_ph', pprod('a_ih_ph'));
fprintf(fid, '                              production''s ph_gap. PORTED at M6 STAGE 7 STEP B —\n');
fprintf(fid, '                              the house-price leg of the live dwelling target,\n');
fprintf(fid, '                              which AUSPAC had OMITTED entirely until now.)\n');
fprintf(fid, '  %-24s = %+.10f   (= production c_eg, RAW: the HOST''s capital-gains momentum\n', ...
        'au_ih_ceg', pval('au_ih_ceg'));
fprintf(fid, '                              leg c_eg*dln_ph(-1), au_pac.mod:2186. PORTED at M6\n');
fprintf(fid, '                              STAGE 7 STEP C — it was listed NOT PORTED here on the\n');
fprintf(fid, '                              ground that it "needs a house-price index"; P69\n');
fprintf(fid, '                              cleared that and STEP A built AU_DLN_PH.)\n');
fprintf(fid, '  %-24s = %+.10f   (= a_ih_hd, production''s own loading on hd_gap, NO bridge —\n', ...
        'a_ih_hd_w', pprod('a_ih_hd'));
fprintf(fid, '                              both sides FRACTION class; §1.-96)\n');
fprintf(fid, '\n(the old "comparators vs production" table is the NATIVE FIT section above since P61)\n');
if false
fprintf(fid, '  au_ecm_pac_ih vs b0_ih            : %+.4f vs +0.5397\n', pval('au_ecm_pac_ih'));
fprintf(fid, '  au_ih_pac_L1  vs b1_ih            : %+.4f vs +0.2910\n', pval('au_ih_pac_L1'));
fprintf(fid, '  au_ih_dy      vs b3_ih            : %+.4f vs +0.2179 (GDP growth vs output-gap change)\n', ...
        pval('au_ih_dy'));
end
fprintf(fid, '\nSUBSTITUTED, disclosed: AU_I_GAP (real CASH-rate gap) for production''s uc_h_gap\n');
fprintf(fid, '(a real HOUSING-LOAN-rate gap). Tighter than it looks — Australian mortgages are\n');
fprintf(fid, 'predominantly variable-rate and priced off the cash rate — but it drops the\n');
fprintf(fid, 'property-tax lever and the capital-gains term. Observed GDP stands in for\n');
fprintf(fid, 'ln_Leff_cyc as the scale driver (same substitution class as business investment).\n');
fprintf(fid, '[superseded 2026-09-03, ladder row 2.3b: hd_gap, ph_gap AND the new-dwelling relative price are ALL ported now]\n');
fprintf(fid, 'DISCLOSED ABSENCES, all LIVE in production and all needing data the bridge has not\n');
fprintf(fid, 'got: hd_gap (a_ih_hd = 0.301, dwellings per capita), ph_gap (a_ih_ph = 0.0434) and\n');
fprintf(fid, 'the new-dwelling relative price (a_ih_pnew = 0.1736). They are NOT wired at zero —\n');
fprintf(fid, 'a component over a weight AUSPAC cannot construct would be a Check-J channel.\n');
fprintf(fid, '\nFIRST LIVE POLICY-RATE CHANNEL INTO AUSPAC INVESTMENT. §1.-72 measured that no policy\n');
fprintf(fid, 'innovation could then reach investment by any path (mining sigma_ibm = 0; AU_RKB_GAP\n');
fprintf(fid, 'driven by its own residual AT THAT TIME). This component opened the first one.\n');
fprintf(fid, '⚠ CORRECTED AT §1.-97: the tail "It is NOT a term structure" [superseded] read as a\n');
fprintf(fid, 'standing claim that AUSPAC had none. §1.-74 built blocks/financial.mod — AU_RKB_GAP\n');
fprintf(fid, 'reads AU_I10Y_GAP at 0.6811 and AUSPAC HAS a term structure. Found by Check T.\n');
fprintf(fid, '\nminted PAC expectation parameters:\n');
for i = 1:numel(M_.param_names)
    nm = M_.param_names{i};
    if startsWith(nm, 'h_pac_ih') || contains(nm, 'growth_neutrality')
        fprintf(fid, '  %-52s = %+.16f\n', nm, M_.params(i));
    end
end
incp = fullfile('dwelling','model','pac-expectations','pac_ih-expression.inc');
if isfile(incp), fprintf(fid, '\nunrolled PAC expectation:\n%s\n', fileread(incp)); end
fprintf(fid, '\npac.print on the composite target succeeded: %s\n', string(pacprint_ok));
fprintf(fid, '\n§1.-77 — THE SCALE DRIVER IS NOW EFFECTIVE TREND LABOUR SUPPLY. Until then this\n');
fprintf(fid, 'block''s own comment said "matching production''s ln_Leff_cyc(-1)" while the\n');
fprintf(fid, 'equation read observed GDP — a comment claiming a port that had not been made.\n');
fprintf(fid, 'Production: ih_hat = rho*ih_hat(-1) + ln_Leff_cyc(-1)*a_ih_y + ... with\n');
fprintf(fid, 'a_ih_y = 1 - rho_ih_aux = 0.3010 EXACTLY, a unit long-run elasticity\n');
fprintf(fid, '(au_pac.mod:2192). ⚠ Production is explicit about why it is the EXOGENOUS labour\n');
fprintf(fid, 'trend and NOT capital-inclusive potential: "housing chased its own capital ->\n');
fprintf(fid, '+1.43 overshoot". AUSPAC honours that distinction — dwelling reads AU_ELS_L,\n');
fprintf(fid, 'business investment reads AU_YSTAR_L, exactly as production splits them.\n');
% §1.-96: the two persistences of the scarcity gap, side by side. The PERCEIVED one is
% estimated here; the REALIZED one is production's rho_hd, ported into supply.mod. They
% are different objects and the gap between them is REPORTED, never assumed away.
Chd = load(fullfile('..', 'data', 'supply_calib.mat'));
fprintf(fid, '\nTHE SCARCITY GAP (§1.-96), perceived vs realized persistence:\n');
fprintf(fid, '  au_hd_gap_ar_L1 = %+.10f   PERCEIVED (estimated here, a speed)\n', pval('au_hd_gap_ar_L1'));
fprintf(fid, '  au_rho_hd       = %+.10f   REALIZED  (ported, au_pac.mod:2533, a theory persistence)\n', Chd.au_rho_hd);
fprintf(fid, '  a_ih_hd_w       = %+.10f   the loading, RAW and lagged — production''s own\n', pprod('a_ih_hd'));
fprintf(fid, '    (a_ih_hd = 0.301, au_pac.mod:2192). FRACTION class both sides, so NO /100\n');
fprintf(fid, '    bridge — and NEITHER does au_ih_uc = %+.6f any more: at M6 STAGE 7 STEP B\n', pprod('a_ih_uc'));
fprintf(fid, '    PERCENT. Two ll components, two unit classes, each bridge at its own weight.\n');
fprintf(fid, '  [superseded 2026-09-03, ladder row 2.3a; and a_ih_ph half of it since M6 STAGE 7 STEP B] this read:\n');
fprintf(fid, '    "NOT ported, and why: a_ih_ph (0.0434, house-price gap) and a_ih_pnew (0.1736, new-dwelling\n');
fprintf(fid, '    relative price) need a house-price index and an IH deflator, and NEITHER exists anywhere in\n');
fprintf(fid, '    data/". a_ih_ph IS ported (STEP B, au_ih_ph on AU_PH_GAP); the IH deflator now EXISTS as a MODEL\n');
fprintf(fid, '    object (prices.mod [IH]: AU_P_IH_L, AU_P_C_L -- generated by production''s laws, no data needed,\n');
fprintf(fid, '    the pi_ib idiom). [superseded 2026-09-03, row 2.3b] "a_ih_pnew stays absent for an ORDERING reason only": the\n');
fprintf(fid, '    block now runs at PILOT 7d after prices (the deflator history hoisted to 7a) and a_ih_pnew IS PORTED.\n');
fprintf(fid, '    a_ih_i/a_ih_pi/a_ih_u are 0 in the live model — DEAD, and\n');
fprintf(fid, '    declaring any of them would be the Check-J invented-weight failure mode.\n');

fprintf(fid, '\nDWELLING BLOCK: PORTED\n');

fprintf(fid, '\nM6 STAGE 7 STEP A — PRODUCTION''S HOUSE-PRICE / USER-COST CHAIN, PORTED\n');
fprintf(fid, '(au_pac.mod :3205 :3210 :3352 :3428 :3432 :3436 :3441). READ from\n');
fprintf(fid, 'auspac/ported/model_object.json, asserted to 1e-12, never typed:\n');
for nmh = fn_hp'
    fprintf(fid, '  %-24s = %+.10f\n', nmh{1}, pval(nmh{1}));
end
fprintf(fid, '  worst |auspac - production| = %.3e   (au_lh_anchor is DERIVED from\n', hpworst);
fprintf(fid, '  production''s own SS expression at au_pac.mod:3614, not typed)\n');
fprintf(fid, '  ⭐ REVIEW ROW 4.3 (register §1.-1173): %s (%s).\n', ph4_ntxt, ph4.tag);
fprintf(fid, '    OLS of the house-price law as it ships, 1995Q1 on without 2020Q1-2021Q4, T %d:\n', numel(ph4_y));
fprintf(fid, '    %s\n', ph4_how);
fprintf(fid, '    persistence   %+.4f (t %.2f)   reference %.4f   shipped %.4f  ESTIMATED\n', ph4_b(1), ph4_tv(1), port_hp.au_rho_ph, pval('au_rho_ph'));
fprintf(fid, '    speed         %+.4f (t %.2f)   reference %.4f (t against it %+.2f)   shipped %.4f  ESTIMATED\n', ph4_b(3), ph4_tv(3), port_hp.au_lambda_ph, (ph4_b(3) - port_hp.au_lambda_ph)/ph4_se(3), pval('au_lambda_ph'));
fprintf(fid, '    real rate     free estimate %+.4f (t %.2f; not identified)   reference %.4f (t against it %+.2f)   shipped %.4f (t against it %+.2f)  %s\n', ph4_b(2), ph4_tv(2), port_hp.au_alpha_ph_r, (ph4_b(2) - port_hp.au_alpha_ph_r)/ph4_se(2), pval('au_alpha_ph_r'), (ph4_b(2) - pval('au_alpha_ph_r'))/ph4_se(2), ph4_rtxt);
fprintf(fid, '    housing demand %+.4f (t %.2f)  reference %.4f (t against it %+.2f)   shipped %.4f  CALIBRATED: the reference''s long-run loading (t of the fit against it %+.2f)\n', ph4_b(4), ph4_tv(4), port_hp.au_alpha_ph_hd, (ph4_b(4) - port_hp.au_alpha_ph_hd)/ph4_se(4), pval('au_alpha_ph_hd'), (ph4_b(4) - pval('au_alpha_ph_hd'))/ph4_se(4));
fprintf(fid, '    law roots %s (modulus %.4f / %.4f)\n', mat2str(ph4_rt.', 5), abs(ph4_rt(1)), abs(ph4_rt(2)));
fprintf(fid, '  ⭐ SEVEN EQUATIONS, NOT TWELVE, AND THE REASON IS MEASURED: beta_phy,\n');
fprintf(fid, '  beta_phuc and beta_rent_ph are ALL EXACTLY ZERO in the compiled model, so\n');
fprintf(fid, '  ph_eq reduces to -theta_uc*uc_trend(-1) - theta_stamp*tau_stamp_gap(-1) and\n');
fprintf(fid, '  the block''s whole dependency on the fiscal sector accounts, on uc_h_gap and\n');
fprintf(fid, '  on p_Qdw_level VANISHES. A scan that reads the equation TEXT calls this a\n');
fprintf(fid, '  five-row simultaneous block; reading the VALUES makes it a chain. All three\n');
fprintf(fid, '  zeros are ASSERTED against the compiled production model above.\n');
fprintf(fid, '  ⛔ a_ih_uc = %+.4f — NOT ZERO. The M6 driver §3.1 and CLAUDE.md both say it\n', pprod('a_ih_uc'));
fprintf(fid, '  is 0 and instruct porting uc_h_gap "zero-weighted with a live assertion that\n');
fprintf(fid, '  it is still zero"; THAT ASSERTION WOULD FAIL. au_pac.mod:2027 tags it\n');
fprintf(fid, '  "XM-H1, LIVE". CLAUDE.md records Check J''s FOUNDING CASE, true when written.\n');
fprintf(fid, '  ⚠ INERT IN THIS PASS BY DESIGN: nothing reads these seven until STEP B [superseded] NL7-F2 2026-09-27: STEP B landed, all seven now read\n');
fprintf(fid, '  repoints the LIVE dwelling target from its AU_I_GAP substitute onto\n');
fprintf(fid, '  AU_UC_H_GAP and adds the a_ih_ph*AU_PH_GAP leg. The inertness IS the control.\n');
fprintf(fid, '  ⭑ DECLARED NORMALISATION on AU_PH_GAP: production defines ph_gap as the\n');
fprintf(fid, '  deviation from TREND (au_pac.mod:3616 "housing prices at trend at SS", :3615\n');
fprintf(fid, '  "zero real housing price growth at SS"), while P69''s series is a NOMINAL\n');
fprintf(fid, '  index. History = log(ph) - log(AU_PQ), LINEARLY DE-TRENDED; AU_DLN_PH is built\n');
fprintf(fid, '  as diff(AU_PH_GAP) so the residual-free accumulator identity holds exactly.\n');
fprintf(fid, '  CONTROL C2 (on data, before the model runs): raw real drift %+.5f log/q,\n', c2_raw);
fprintf(fid, '  de-trended drift %+.2e log/q — the de-trend is load-bearing, not decoration.\n', c2_det(2));
fprintf(fid, '  ⚠ DISCLOSED, NOT GATED: sd(AU_DLN_PH) = %.5f. The ported law has effective\n', std(ph_dl(isfinite(ph_dl))));
fprintf(fid, '  root 1-lambda_ph = %.3f (half-life ~%.1f q) while the de-trended house-price\n', ...
        1-pval('au_lambda_ph'), log(0.5)/log(1-pval('au_lambda_ph')));   % REVIEW ROW 4.3: the shipped speed
fprintf(fid, '  gap has decade-long swings, so res_AU_DLN_PH is EXPECTED to be large. That is\n');
fprintf(fid, '  an honest statement about the object, not a failed port: production carries\n');
fprintf(fid, '  eps_ph precisely because production does not explain it either.\n');

fclose(fid);

% ⚠ THE COMPOSITE TARGET'S OWN EQUATION MUST BE CHERRYPICKED EXPLICITLY (§1.-74).
% The pe_* component auxiliaries come across automatically with the host, but the
% target equation does not — and since the host now error-corrects to the target
% variable, omitting it leaves the joint model DECLARING that variable with no
% equation to define it.
fid_fd = fopen('dwelling_block_report.txt', 'a');
fprintf(fid_fd, '\n=== M6 STAGE 7 STEP F: dln_ih_1, pi_Q_dw, p_Qdw_level (rho ESTIMATED since ROW DW-E, R419; phi IMPOSED 0, R420; pdw_ols.m) ===\n');
fprintf(fid_fd, '  %-24s = %+.16g   <- ESTIMATED (R426: on the dwelling price RELATIVE to the market VA price; NW t %.2f; n %d; the ported rho_pdw %.4f, superseded)\n', 'au_rho_pdw', pval('au_rho_pdw'), dwe_st.t(2), dwe_st.n, pprod('rho_pdw'));
fprintf(fid_fd, '  %-24s = %+.16g   <- IMPOSED 0 (R420, register §1.-1149: the unrestricted estimate %.4f, NW t %.2f, is the wrong sign at the 5 %% edge; the ported %.4f, superseded)\n', 'au_phi_w_pdw', pval('au_phi_w_pdw'), dwe_st.u.b(3), dwe_st.u.t(3), pprod('phi_w_pdw'));
fprintf(fid_fd, '  (the regression constant %+.4f %%/q is the history''s relative-price drift; it is NOT in the law, so the projection keeps balanced growth)\n', dwe_st.b(1));
fprintf(fid_fd, '  CONTROLS: std(AU_PI_Q_DW) = %.6e > 0 (AU_DLN_IH_L1 deleted, R367).\n', fd_piqdw_std);
fprintf(fid_fd, '  ⚠ INERT AND SAID SO: ph_eq''s beta_rent_ph is EXACTLY ZERO, so nothing in AUSPAC\n');
fprintf(fid_fd, '  reads the dwelling deflator today. Carried because the object is real and cheap.\n');
fprintf(fid_fd, '\nDWELLING BLOCK: PORTED\n');   % re-emitted last: run_step.sh reads `tail -1`
fclose(fid_fd);

cherrypick('dwelling', fullfile('..', 'simulation', 'estimation', 'dwelling'), ...
    {'AU_DWL_PAC', 'AU_DWL_TARGET', 'AU_IH_TARGET_LIVE', 'AU_IH_HAT', ...
     ... % ---- M6 STAGE 7 STEP A: the house-price / user-cost chain ----
     'AU_TAU_STAMP_GAP', 'AU_UC_TREND', 'AU_PH_EQ', ...   % R367: AU_TAU_PROP_GAP, AU_UC_H_GAP, AU_DLN_IH_L1 deleted
     'AU_DLN_PH', 'AU_PH_GAP', ...
     ... % ---- M6 STAGE 7 STEP F ----
     'AU_PI_Q_DW', 'AU_P_QDW_LEVEL'}, false);   % the LIVE target via Zimic rename, never the belief form; AU_IH_HAT because its companion law is its ONLY law (the AU_YH_RATIO case) — a state left out here is resolved exogenous-from-dbase and the channel is dead

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('dwelling block: estimated, cherrypicked\n');
type('dwelling_block_report.txt');
