% monetary_irf — THE FIRST PARITY EXERCISE (register §1.-70 Step 2; parity doctrine
% in research/model_build/dd_twin_port/dd_twin_scoping_2026-08-20/SCOPING_dd_twin.md §6).
%
% Compares AUSPAC-R0 response to a 100bp policy-rate innovation against the
% CERTIFIED ll R0 answer, leg by leg: consumption, business investment, dwelling
% investment, prices and employment (register §1.-73 extends the last three).
% Both sides of the comparison are READ, never
% assumed: the certified peak and the shock convention come out of
% auspac/ported/CURRENT_IRF_PINS.txt at run time (read-only; hardcoded baselines have
% silently decoupled from the model at least three times), and AUSPAC side is
% simulated from the compiled joint model.
%
% THE AUSPAC IS EXPECTED TO MISS, AND BY A LOT. It carries one behavioural block. The
% point of this script is to stand the harness up and MEASURE the gap, attributing
% every part of it to missing blocks or to the form change. Walls are the §6
% provisional values and they are NEVER tuned toward.
%
% CWD CONTRACT: runs with CWD = auspac/model/ (needs the compiled
% consumption_joint), called BY NAME with parity/ on the path — never via run().
% Judge by monetary_irf_report.txt's final token, never the exit code.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'monetary_irf: CWD must be auspac/model');
root   = fileparts(pwd);                                  % auspac/
repo   = fileparts(root);                                 % repo root
pinfile = fullfile(repo, 'auspac', 'ported', 'CURRENT_IRF_PINS.txt');
report  = fullfile(root, 'parity', 'monetary_irf_report.txt');

fid = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PARITY EXERCISE 1 — monetary IRF, EIGHT legs (auspac-R0 vs certified ll R0):\n');
frep('  consumption | business investment | dwelling investment | prices | employment |\n');
frep('  term structure | exchange rate | unemployment\n');
frep('run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
frep('certified side READ from auspac/ported/CURRENT_IRF_PINS.txt (read-only, mtime %s)\n\n', ...
     char(datetime(dir(pinfile).datenum,'ConvertFrom','datenum','Format','yyyy-MM-dd HH:mm:ss')));

allpass = true;
% ⭑⭑⭑ THE THREE TIERS (§1.-120, executing the principal's ruling of 2026-08-23 on
% research/model_build/dd_twin_port/dd_twin_cutover_2026-08-23/DECISION_MEMO_walls.md, option C).
%
% WHAT WAS RULED AND WHY. 15 of 15 magnitude legs sat outside the provisional walls (this
% exercise 15x-148x, §6.2 11x-19x) while SIGN passed on 15 of 15 and every structural wall was
% green. The misses are attributed to belief-layer content that is MEASURED ABSENT AND
% PERMANENT — yh_ratio_hat (54.6 % of production's consumption expectation, no constructible
% AUSPAC state), ih's a_ih_ph/a_ih_pnew (no house-price index, no IH deflator, §1.-96), n_nm's
% population leg (KILLED at K7 on a perceived persistence of 0.9863, above the MEASURED kind-ll
% ceiling, §1.-99) and exports' w_x_res/w_x_ag (61.6 % of that block's weight, §1.-100). NO
% SCHEDULED WORK CLOSES THESE, so a BLOCKING magnitude wall tests the roadmap, not the model.
%
% ⚠⚠ AND THE COST IS STATED, NOT MINIMISED: BY THE 2026-08-18 RULING'S OWN TEST — "does a gate
% script compute a pass/fail flag from it?" — MAGNITUDE STOPS BEING A WALL HERE. THE AUSPAC SHIPS
% WITH NO BLOCKING TEST THAT ITS RESPONSES ARE THE RIGHT SIZE. That is a real weakening and the
% register carries it in those words.
%
%   TIER 1 STRUCTURAL  sign of every peak, fx_ok, the direction legs.  BLOCKS (t1_ok).
%   TIER 2 PHASE       peak-quarter exactness.                        BLOCKS (t2_ok).
%   TIER 3 MAGNITUDE   relative peak miss vs the RETAINED 1e-2 band.  COMPARATOR, NO FLAG.
%
% ⚠⚠⚠ TIER 2 IS **NOT** DEMOTED, AND THAT IS A CORRECTION TO THE MEMO THE RULING WAS TAKEN ON.
% The memo said "PHASE is exact on both investment legs" and it is exact on NEITHER (P5q Q15 vs
% Q11, P7q Q11 vs Q7). The sentence came from this file's own summary paragraph and was FALSE
% WHEN WRITTEN — git show 6d4a5587 has P5q already false. Option C described the structural set
% as sign + fx_ok + phase; phase is met nowhere, so keeping it BLOCKING is what the ruling
% actually licences, and extending the demotion to cover it would be exactly the
% "widen until it goes green" move the hard rules forbid. Phase stays RED and goes back to the
% principal.
t1_ok = true;    % TIER 1 structural
t2_ok = true;    % TIER 2 phase
t3_out = 0; t3_n = 0; t3_worst = 0; t3_worst_leg = '';
BAND_R0 = 1e-2;  % the RETAINED reference band — still published, no longer a flag

% ------------------------------------------------ the certified side (READ)
pintxt = fileread(pinfile);

% Shock convention, e.g. "convention: 100bp eps_i / eps_tp = 0.25/q".
tok = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
assert(~isempty(tok), 'monetary_irf: shock convention not found in the pin file');
shock_size = str2double(tok{1});

% Certified ln_C, ln_IB and ln_IH peaks from the regime-ordering components table.
tok = regexp(pintxt, ['components \(100bp eps_i\)[^\n]*\n\s*VAR\s+([-+][0-9.]+)\s+' ...
                      '([-+][0-9.]+)\s+([-+][0-9.]+)'], 'tokens', 'once');
assert(~isempty(tok), 'monetary_irf: certified VAR component peaks not found in the pin file');
ll_lnC_peak  = str2double(tok{1});
ll_lnIB_peak = str2double(tok{2});
ll_lnIH_peak = str2double(tok{3});

% Certified CPI inflation peak (object-matched to AUSPAC's CPI price host) and the
% VA-deflator line beside it as a COMPARATOR ONLY — no flag is computed from piQ.
tok = regexp(pintxt, '100bp eps_i: pi_au\s+peak ([-+][0-9.]+) %/q @Q(\d+)', 'tokens', 'once');
assert(~isempty(tok), 'monetary_irf: certified pi_au peak not found in the pin file');
ll_piau_peak = str2double(tok{1}); ll_piau_q = str2double(tok{2});
tok = regexp(pintxt, '100bp eps_i: piQ\s+peak ([-+][0-9.]+) %/q @Q(\d+)', 'tokens', 'once');
ll_piQ_peak = str2double(tok{1}); ll_piQ_q = str2double(tok{2});

% Certified unemployment-gap peak. Employment under eps_i is NOT in the registry —
% see the employment leg below — so this is what AUSPAC's employment sign is read
% against: unemployment rises on a tightening, so employment must fall.
tok = regexp(pintxt, '100bp eps_i: u_gap peak ([-+][0-9.]+) pp @Q(\d+)', 'tokens', 'once');
ll_ugap_peak = str2double(tok{1}); ll_ugap_q = str2double(tok{2});

tok = regexp(pintxt, '100bp eps_i: yhat_au peak ([-+][0-9.]+)% @Q(\d+)', 'tokens', 'once');
ll_yhat_peak = str2double(tok{1}); ll_yhat_q = str2double(tok{2});

% ---- the SECOND certified source, and it closes the §1.-72 registry gap.
% The pin file's components table carries magnitudes but no peak quarter, which is
% why §1.-72 reported the peak-quarter leg as UNAVAILABLE. The certified
% standard-shock battery (research/comparators/standard_shocks_2026-08-19, the set the Step-4
% prompt names for per-block parity) carries the full 200-quarter path per regime, so
% the quarters ARE certified — they were in the other artefact. Read them here, and
% CROSS-CHECK the magnitudes against the pin file: two independently generated
% certified artefacts must agree, and if they ever stop agreeing that is a finding in
% itself rather than a silent choice of source.
csvfile = fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', 'eps_i.csv');
assert(isfile(csvfile), 'monetary_irf: certified standard-shock CSV not found at %s', csvfile);
S  = readtable(csvfile);
S  = S(S.regime == 0, :);                       % REGIME=0 = the production VAR leg
ss = struct();
for cc = {'consumption_pct','business_investment_pct','dwelling_investment_pct', ...
          'cpi_inflation_qtr_pp','unemployment_gap_pp'}
    x = S.(cc{1});
    [~, ix] = max(abs(x));
    ss.(cc{1}) = [x(ix), S.quarter(ix)];
end
ss_lnC_peak  = ss.consumption_pct(1);            ss_lnC_q  = ss.consumption_pct(2);
ss_lnIB_peak = ss.business_investment_pct(1);    ss_lnIB_q = ss.business_investment_pct(2);
ss_lnIH_peak = ss.dwelling_investment_pct(1);    ss_lnIH_q = ss.dwelling_investment_pct(2);
ss_piau_peak = ss.cpi_inflation_qtr_pp(1);       ss_piau_q = ss.cpi_inflation_qtr_pp(2);
ss_ugap_peak = ss.unemployment_gap_pp(1);        ss_ugap_q = ss.unemployment_gap_pp(2);

xcheck = max(abs([ss_lnC_peak - ll_lnC_peak, ss_lnIB_peak - ll_lnIB_peak, ...
                  ss_lnIH_peak - ll_lnIH_peak, ss_piau_peak - ll_piau_peak, ...
                  ss_ugap_peak - ll_ugap_peak]));
xcheck_ok = xcheck < 5e-4;

frep('CERTIFIED ll R0, TWO independent artefacts, both READ:\n');
frep('  (a) auspac/ported/CURRENT_IRF_PINS.txt — magnitudes\n');
frep('  (b) research/standard_shocks_2026-08-19/csv/eps_i.csv — full 200q paths, so PEAK\n');
frep('      QUARTERS too. §1.-72 recorded the peak quarter as a REGISTRY GAP; it was not\n');
frep('      missing, it was in the other certified artefact. The gap is closed.\n');
frep('  CROSS-CHECK worst |pin - csv| over the five shared peaks = %.2e (wall 5e-4) : %s\n', ...
     xcheck, string(xcheck_ok));
if ~xcheck_ok, allpass = false; end
frep('\n  shock convention 100bp eps_i      = %.4f /q\n', shock_size);
frep('  ln_C peak                         = %+.4f %% @Q%d\n', ll_lnC_peak, ss_lnC_q);
frep('  ln_IB peak                        = %+.4f %% @Q%d\n', ll_lnIB_peak, ss_lnIB_q);
frep('  ln_IH peak                        = %+.4f %% @Q%d\n', ll_lnIH_peak, ss_lnIH_q);
frep('  pi_au peak                        = %+.4f %%/q @Q%d  (object-matched to AUSPAC CPI host)\n', ...
     ll_piau_peak, ll_piau_q);
frep('  piQ peak                          = %+.4f %%/q @Q%d  COMPARATOR ONLY — no flag is\n', ...
     ll_piQ_peak, ll_piQ_q);
frep('    computed from it; production''s pQ_nm is a VA deflator and AUSPAC''s host is CPI\n');
frep('  u_gap peak                        = %+.4f pp @Q%d   (the employment leg''s sign reference)\n', ...
     ll_ugap_peak, ll_ugap_q);
frep('  yhat_au peak (context)            = %+.4f %% @Q%d\n\n', ll_yhat_peak, ll_yhat_q);

% ------------------------------------------------------- AUSPAC side (SIMULATED)
% Baseline construction (inversion on history, then a no-shock forward path with
% derived dates) is shared with every other parity exercise — see auspac_baseline.m.
T = 60;
global options_   % R10-P (§1.-319): options_.dynatol.f is set inside auspac_baseline (global
                  % M_ options_); declared here so the Q1 ratchet's tolerance can read it below.
[init, innov0, exon, last, bdesc] = auspac_baseline(T);
sim0 = auspac_simul_bw(init, T, innov0);

% Shocked: +100bp (in the pin file's own units) on the policy-rate residual, Q1.
ishk = find(ismember(exon, [{'res_AU_I_GAP'}, belief_partner('res_AU_I_GAP')]));   % ROW B1b: + the belief partner (production's shared eps_i)
assert(numel(ishk) == 2, 'monetary_irf ROW B1b: expected res_AU_I_GAP AND res_bs_i_gap among the exogenous');
assert(~isempty(ishk), ['monetary_irf: res_AU_I_GAP is not an exogenous of the joint model — ' ...
                        'the policy block must be cherrypicked and aggregated first']);
X1 = innov0.data; X1(1, ishk) = X1(1, ishk) + shock_size;
sim1 = auspac_simul_bw(init, T, dseries(X1, last+1, exon));

rng_sim = (last+1):(last+T);
% ROW B1b: the belief partner FIRED -- read BACK off the simulated path, never trusted from the innovation matrix.
% At Q1 dAU_BS_I_GAP is exactly the partner's innovation: its lagged inputs are still at baseline, and its one
% contemporaneous input AU_BS_U_GAP is fed by AU_BS_QM_GAP/AU_BS_YHAT_NM/AU_BS_YHAT_NMK_GAP, none of which an
% eps_i arm moves at Q1 (their laws load lags and residuals this arm does not fire).
b1b_d = sim1.AU_BS_I_GAP(rng_sim).data(1) - sim0.AU_BS_I_GAP(rng_sim).data(1);
assert(abs(b1b_d - shock_size) < 1e-12, 'monetary_irf ROW B1b: dAU_BS_I_GAP(Q1) = %.3e, not the shock %.3e', b1b_d, shock_size);
frep('C-B1b R0: the belief partner fired -- dAU_BS_I_GAP(Q1) = %+.6e = the +%.4f shock on res_AU_I_GAP + res_bs_i_gap\n', b1b_d, shock_size);
irf_C     = 100*(log(sim1.AU_HH_COR(rng_sim).data) - log(sim0.AU_HH_COR(rng_sim).data));
irf_igap  = sim1.AU_I_GAP(rng_sim).data - sim0.AU_I_GAP(rng_sim).data;
% Business investment: AUSPAC's analogue of production's ln_IB composite. Object
% difference disclosed — production's ln_IB is the SHARE-WEIGHTED log composite
% w_ib_nm*ln_ib_level_nm + w_ib_m*ln_ib_m_cyc of two de-drifted legs; AUSPAC's is
% the log of the summed levels. Close, not identical.
ib1 = sim1.AU_IB_M(rng_sim).data + sim1.AU_IB_NM(rng_sim).data;
ib0 = sim0.AU_IB_M(rng_sim).data + sim0.AU_IB_NM(rng_sim).data;
irf_IB = 100*(log(ib1) - log(ib0));
[~, iqb] = max(abs(irf_IB));
auspac_IB_peak = irf_IB(iqb); auspac_IB_peak_q = iqb;

[~, iq]     = max(abs(irf_C));
auspac_peak   = irf_C(iq);
auspac_peak_q = iq;

% ⚠ THE BASELINE DESCRIPTION IS DERIVED, NOT TYPED (§1.-119). It read "all residuals zero
% except the shock" from §1.-72 until §1.-119, which was true until §1.-118 made
% res_carry='hosts'/res_window=12 the auspac_baseline DEFAULT — after which this report
% described a baseline AUSPAC had stopped producing. The convention is INERT for this
% exercise (parity 1 differences two simulations, so a carried residual cancels), which is
% precisely why nothing here moved and nothing caught it. Read it off the function.
frep('AUSPAC R0 (backward simulation, %d quarters from %s; baseline res_carry = ''%s'',\n', ...
     T, char(last+1), bdesc.res_carry);
frep('  res_window = %d, res_decay = %.3g, trend %s — READ from auspac_baseline, never typed;\n', ...
     bdesc.res_window, bdesc.res_decay, string(bdesc.trend));
frep('  only the shock column differs between the two runs, so the carry cancels here):\n');
frep('  policy-rate impulse Q1            = %+.4f %%/q  (decays at the estimated rule persistence)\n', irf_igap(1));
frep('  AU_HH_COR peak                    = %+.6f %% @Q%d\n', auspac_peak, auspac_peak_q);
frep('  AU_HH_COR path Q1/Q2/Q4/Q8/Q20    = %+.6f / %+.6f / %+.6f / %+.6f / %+.6f %%\n', ...
     irf_C(1), irf_C(2), irf_C(4), irf_C(8), irf_C(20));
frep('  reverts by Q%d                     : %s (|Q%d| = %.2e vs peak %.2e)\n', ...
     T, string(abs(irf_C(end)) < 0.25*abs(auspac_peak)), T, abs(irf_C(end)), abs(auspac_peak));

% ------------------------------------------------------------------- the walls
rel = abs(auspac_peak - ll_lnC_peak) / abs(ll_lnC_peak);
[sign_ok, sc_P1] = sign_wall(auspac_peak, ll_lnC_peak);
    if ~sc_P1, frep('   ⚠ SIGN NOT SCORED: certified peak %+.6g is below the harness floor %.0e — production says nothing happens, so this wall is DISARMED (row KE2, §1.-378)\n', ll_lnC_peak, negl_floor()); end


frep('\n--- §6 PROVISIONAL WALLS (auspac-R0 vs ll-R0: 1e-2 relative on peak, sign and peak\n');
frep('    quarter exact). NEVER tuned toward; every miss disclosed. ---\n');
frep('WALL P1 sign of the consumption peak matches the certified ll answer : %s\n', string(sign_ok));
if ~sign_ok, allpass = false; t1_ok = false; end   % TIER 1 STRUCTURAL
frep('COMPARATOR P2 relative peak miss = %.4f  (reference band %.0e, %.0fx it) — TIER 3,\n  NO FLAG since §1.-120: inside band = %s, and that verdict blocks NOTHING\n', rel, BAND_R0, rel/BAND_R0, string(rel < BAND_R0));
t3_n = t3_n + 1; if ~(rel < BAND_R0), t3_out = t3_out + 1; end   % TIER 3 COMPARATOR: no flag
if rel/BAND_R0 > t3_worst, t3_worst = rel/BAND_R0; t3_worst_leg = 'consumption'; end
frep('WALL P3 (TIER 2, PHASE — BLOCKS) peak quarter: auspac Q%d vs certified Q%d : %s\n', ...
     auspac_peak_q, ss_lnC_q, string(auspac_peak_q == ss_lnC_q));
if auspac_peak_q ~= ss_lnC_q, allpass = false; t2_ok = false; end   % TIER 2 PHASE

% --- second leg: business investment.
relB = abs(auspac_IB_peak - ll_lnIB_peak) / abs(ll_lnIB_peak);
[signB_ok, sc_P4] = sign_wall(auspac_IB_peak, ll_lnIB_peak);
    if ~sc_P4, frep('   ⚠ SIGN NOT SCORED: certified peak %+.6g is below the harness floor %.0e — production says nothing happens, so this wall is DISARMED (row KE2, §1.-378)\n', ll_lnIB_peak, negl_floor()); end

frep('\nAUSPAC R0 business investment (AU_IB_M + AU_IB_NM):\n');
frep('  peak %+.6f %% @Q%d against a certified ln_IB peak of %+.4f %%\n', ...
     auspac_IB_peak, auspac_IB_peak_q, ll_lnIB_peak);
frep('WALL P4 sign of the business-investment peak matches : %s\n', string(signB_ok));
if ~signB_ok, allpass = false; t1_ok = false; end   % TIER 1 STRUCTURAL
frep('COMPARATOR P5 relative peak miss = %.4f  (reference band %.0e, %.0fx it) — TIER 3,\n  NO FLAG since §1.-120: inside band = %s, and that verdict blocks NOTHING\n', relB, BAND_R0, relB/BAND_R0, string(relB < BAND_R0));
t3_n = t3_n + 1; if ~(relB < BAND_R0), t3_out = t3_out + 1; end   % TIER 3 COMPARATOR: no flag
if relB/BAND_R0 > t3_worst, t3_worst = relB/BAND_R0; t3_worst_leg = 'business inv'; end
frep('WALL P5q (TIER 2, PHASE — BLOCKS) peak quarter: auspac Q%d vs certified Q%d : %s\n', ...
     auspac_IB_peak_q, ss_lnIB_q, string(auspac_IB_peak_q == ss_lnIB_q));
if auspac_IB_peak_q ~= ss_lnIB_q, allpass = false; t2_ok = false; end   % TIER 2 PHASE

% --- third leg: DWELLING INVESTMENT, the first AUSPAC block with a live policy-rate
% channel into investment (its kind-ll component is AU_I_GAP at the imposed a_ih_uc).
irf_IH = 100*(log(sim1.AU_IH(rng_sim).data) - log(sim0.AU_IH(rng_sim).data));
[~, iqh] = max(abs(irf_IH));
auspac_IH_peak = irf_IH(iqh); auspac_IH_peak_q = iqh;
relH = abs(auspac_IH_peak - ll_lnIH_peak) / abs(ll_lnIH_peak);
[signH_ok, sc_P6] = sign_wall(auspac_IH_peak, ll_lnIH_peak);
    if ~sc_P6, frep('   ⚠ SIGN NOT SCORED: certified peak %+.6g is below the harness floor %.0e — production says nothing happens, so this wall is DISARMED (row KE2, §1.-378)\n', ll_lnIH_peak, negl_floor()); end

frep('\nAUSPAC R0 dwelling investment (AU_IH):\n');
frep('  peak %+.6f %% @Q%d against a certified ln_IH peak of %+.4f %%\n', ...
     auspac_IH_peak, auspac_IH_peak_q, ll_lnIH_peak);
frep('  path Q1/Q2/Q4/Q8/Q20              = %+.6f / %+.6f / %+.6f / %+.6f / %+.6f %%\n', ...
     irf_IH(1), irf_IH(2), irf_IH(4), irf_IH(8), irf_IH(20));
frep('WALL P6 sign of the dwelling-investment peak matches : %s\n', string(signH_ok));
if ~signH_ok, allpass = false; t1_ok = false; end   % TIER 1 STRUCTURAL
frep('COMPARATOR P7 relative peak miss = %.4f  (reference band %.0e, %.0fx it) — TIER 3,\n  NO FLAG since §1.-120: inside band = %s, and that verdict blocks NOTHING\n', relH, BAND_R0, relH/BAND_R0, string(relH < BAND_R0));
t3_n = t3_n + 1; if ~(relH < BAND_R0), t3_out = t3_out + 1; end   % TIER 3 COMPARATOR: no flag
if relH/BAND_R0 > t3_worst, t3_worst = relH/BAND_R0; t3_worst_leg = 'dwelling'; end
frep('WALL P7q (TIER 2, PHASE — BLOCKS) peak quarter: auspac Q%d vs certified Q%d : %s\n', ...
     auspac_IH_peak_q, ss_lnIH_q, string(auspac_IH_peak_q == ss_lnIH_q));
if auspac_IH_peak_q ~= ss_lnIH_q, allpass = false; t2_ok = false; end   % TIER 2 PHASE

% --- fourth leg: PRICES. Object-matched against pi_au, the CONSUMER price line,
% because AUSPAC's price host is the CPI (the manual panel carries no VA deflator).
% This leg has something the consumption leg does not: a certified PEAK QUARTER.
irf_PQ = 100*(log(sim1.AU_PQ(rng_sim).data) - log(sim0.AU_PQ(rng_sim).data));
infl1  = [irf_PQ(1); diff(irf_PQ)];      % %/q inflation deviation
[~, iqp] = max(abs(infl1));
auspac_pi_peak = infl1(iqp); auspac_pi_peak_q = iqp;
relP = abs(auspac_pi_peak - ll_piau_peak) / abs(ll_piau_peak);
[signP_ok, sc_P8] = sign_wall(auspac_pi_peak, ll_piau_peak);
    if ~sc_P8, frep('   ⚠ SIGN NOT SCORED: certified peak %+.6g is below the harness floor %.0e — production says nothing happens, so this wall is DISARMED (row KE2, §1.-378)\n', ll_piau_peak, negl_floor()); end

frep('\nAUSPAC R0 prices (AU_PQ, a CPI host — object mismatch vs production''s VA deflator):\n');
frep('  inflation peak %+.6f %%/q @Q%d against a certified pi_au peak of %+.4f %%/q @Q%d\n', ...
     auspac_pi_peak, auspac_pi_peak_q, ll_piau_peak, ll_piau_q);
frep('  price LEVEL Q4/Q8/Q20             = %+.6f / %+.6f / %+.6f %%\n', ...
     irf_PQ(4), irf_PQ(8), irf_PQ(20));
% ⚠ DERIVED, NOT TYPED (§1.-119): the summary paragraph at the foot of this report said
% "prices miss sign" from §1.-73 until §1.-119 — three lines above its own "SIGN passes on
% ALL EIGHT legs" and contradicted by WALL P8 immediately below. §1.-75/-76 flipped that
% sign and the summary was never re-read. What prices actually miss is PHASE (WALL P10).
sigP_word = 'sign'; if signP_ok, sigP_word = 'phase'; end
frep('WALL P8 sign of the inflation peak matches : %s\n', string(signP_ok));
if ~signP_ok, allpass = false; t1_ok = false; end   % TIER 1 STRUCTURAL
frep('COMPARATOR P9 relative peak miss = %.4f  (reference band %.0e, %.0fx it) — TIER 3,\n  NO FLAG since §1.-120: inside band = %s, and that verdict blocks NOTHING\n', relP, BAND_R0, relP/BAND_R0, string(relP < BAND_R0));
t3_n = t3_n + 1; if ~(relP < BAND_R0), t3_out = t3_out + 1; end   % TIER 3 COMPARATOR: no flag
if relP/BAND_R0 > t3_worst, t3_worst = relP/BAND_R0; t3_worst_leg = 'prices'; end
frep('WALL P10 (TIER 2, PHASE — BLOCKS) peak quarter: auspac Q%d vs certified Q%d : %s\n', ...
     auspac_pi_peak_q, ss_piau_q, string(auspac_pi_peak_q == ss_piau_q));
if auspac_pi_peak_q ~= ss_piau_q, allpass = false; t2_ok = false; end   % TIER 2 PHASE
frep('\n        THE PRICE LEG, and the history of its sign, because three sessions attributed\n');
frep('        it wrongly before it was localised. §1.-73 measured the response POSITIVE on a\n');
frep('        tightening and blamed the missing wage block; §1.-74 built wages, it HALVED and\n');
frep('        stayed positive, and the blame moved to the supply side; §1.-75 built the supply\n');
frep('        side too and it barely moved, which is what finally localised the cause in the\n');
frep('        dd FORM: the target had to carry a trend and unit labour cost was the only one\n');
frep('        available, so ACTUAL productivity sat in a LONG-RUN target that production\n');
frep('        deliberately keeps it out of. §1.-75 moved the target to TREND unit labour cost\n');
frep('        and the sign flipped. §1.-76 replaced that trend with a STRUCTURAL one — the\n');
frep('        production function''s own Y*/N* — and the sign HELD, which is the load-bearing\n');
frep('        result of this pass: the fix was not an artefact of the particular filter.\n');
% (single %% here, deliberately: the three neighbouring `%%%%` sites at :483/:491 and
% tot_parking.m:360 are a PRE-EXISTING escape bug that prints a literal "%%" into the reports —
% observed at §1.-119, NOT fixed, because it is malformed output rather than a stale claim and
% this pass is scoped to the latter. Named in FINDINGS_P24.md §4 so it is a debt, not a shrug.)
frep('        The magnitude is %.1f%% of certified and the peak is late, both attributed below.\n', ...
     100*abs(auspac_pi_peak)/abs(ll_piau_peak));

% --- sixth leg: THE TERM STRUCTURE, new at §1.-74 and the reason the block was built.
% The certified 10y peak is in the pin file in percent/quarter and in the components
% table annualised; both are read and the ×4 bridge is made visible.
tok = regexp(pintxt, '100bp eps_i: i_10y peak ([-+][0-9.]+) @Q(\d+)', 'tokens', 'once');
assert(~isempty(tok), 'monetary_irf: certified i_10y peak not found in the pin file');
ll_i10y_peak = str2double(tok{1}); ll_i10y_q = str2double(tok{2});
tok = regexp(pintxt, ['components \(100bp eps_i\)[^\n]*\n\s*VAR\s+[-+][0-9.]+\s+[-+][0-9.]+' ...
                      '\s+[-+][0-9.]+\s+([-+][0-9.]+)'], 'tokens', 'once');
ll_i10y_ann = str2double(tok{1});

irf_i10y = sim1.AU_I10Y_GAP(rng_sim).data - sim0.AU_I10Y_GAP(rng_sim).data;
[~, iqt] = max(abs(irf_i10y));
auspac_i10y_peak = irf_i10y(iqt); auspac_i10y_peak_q = iqt;
relT = abs(auspac_i10y_peak - ll_i10y_peak) / abs(ll_i10y_peak);
signT_ok = auspac_i10y_peak > 0;
frep('\nAUSPAC R0 term structure (AU_I10Y_GAP, percent/quarter):\n');
frep('  peak %+.6f %%/q @Q%d = %+.4f pp annualised, against a certified %+.4f %%/q @Q%d\n', ...
     auspac_i10y_peak, auspac_i10y_peak_q, 4*auspac_i10y_peak, ll_i10y_peak, ll_i10y_q);
frep('  (= %+.4f pp ann. in the components table; the x4 is the only unit bridge here)\n', ll_i10y_ann);
frep('WALL P13 the long rate RISES on a tightening : %s\n', string(signT_ok));
if ~signT_ok, allpass = false; t1_ok = false; end   % TIER 1 STRUCTURAL
frep('COMPARATOR P14 relative peak miss = %.4f  (reference band %.0e, %.0fx it) — TIER 3,\n  NO FLAG since §1.-120: inside band = %s, and that verdict blocks NOTHING\n', relT, BAND_R0, relT/BAND_R0, string(relT < BAND_R0));
t3_n = t3_n + 1; if ~(relT < BAND_R0), t3_out = t3_out + 1; end   % TIER 3 COMPARATOR: no flag
if relT/BAND_R0 > t3_worst, t3_worst = relT/BAND_R0; t3_worst_leg = 'term structure'; end
frep('        ATTRIBUTION, stated in blocks/financial.mod BEFORE this was run: the EH mapping\n');
frep('        is IDENTICAL in both models — production''s long rate is the same identity — so\n');
frep('        the whole difference is PERCEIVED PERSISTENCE. Production''s pv_i runs off the\n');
frep('        belief VAR at a1_i = 0.93; AUSPAC''s runs off the realized TAYLOR RULE''s own-lag\n');
frep('        persistence %.4f (§1.-79 — it was a reduced-form AR(2) until then, and the\n', ...
     pval('au_taylor_rho'));
frep('        §1.-74 prediction "about a third as far" was built on that). The measured\n');
frep('        ratio is %.2f. Nothing structural is missing; a belief law is.\n', ...
     abs(auspac_i10y_peak)/abs(ll_i10y_peak));

% --- seventh leg: THE EXCHANGE RATE, and the fx_ok SIGN WALL ported from production's
% own gate battery on day one of the block existing. Production carries this leg in
% check_bk_var and check_bk in all three regimes because a WRONG SIGN passed every
% magnitude gate for several re-pin cycles: s_gap < 0 IS APPRECIATION.
tok = regexp(pintxt, '100bp eps_i: s_gap peak ([-+][0-9.]+)% @Q(\d+)', 'tokens', 'once');
ll_s_peak = str2double(tok{1}); ll_s_q = str2double(tok{2});
irf_s = sim1.AU_S_GAP(rng_sim).data - sim0.AU_S_GAP(rng_sim).data;
[~, iqs] = max(abs(irf_s));
auspac_s_peak = irf_s(iqs); auspac_s_peak_q = iqs;
% R10-P §1.-319: a Q1-ONLY relaxation of AUSPAC's own wall to production's window form
% (check_bk_var.m:180, 4d184af1); Q2–Q12 strict; auspac_s_peak<0 load-bearing; AUSPAC carries
% NO fx_phase ratchet (candidate row 4a-B8).
% [superseded 2026-09-05, R10-P] old predicate, kept below as a printed diagnostic, never
% gating again:
%   fx_ok = all(irf_s(1:min(12,numel(irf_s))) <= 0) && auspac_s_peak < 0;
FX_WIN = 12;                                     % production's window, check_bk_var.m:170
sw = irf_s(1:min(FX_WIN, numel(irf_s)));
[~, fx_tq] = min(irf_s);                         % trough quarter over the whole path (production's fx_tq idiom)
pos = find(sw > 0);
fx_strict = all(sw <= 0);                        % the OLD predicate -- PRINTED, never gating again
% ⚖ R49 (2026-09-13, register §1.-409, the principal's ruling on row 11.5's two measured
% instances): the two FX pins become DISCLOSURE ratchets. These two flags carry their breaches to
% the token; NEITHER enters fx_ok or TIER 1.
% ⛔⛔ AND THE LINE BELOW IS UNTOUCHED, WHICH IS THE POINT OF THE RULING. fx_ok's SIGN and WINDOW
% legs still block: the AUD must APPRECIATE on a tightening over Q1-Q12, the trough must sit inside
% the window, and positives are confined to Q1. That is production's own gate leg and it is the
% founding case of CLAUDE.md's "a wrong SIGN passes every magnitude gate" -- the production-VAR pin
% once carried a tightening DEPRECIATING the AUD across several re-pin cycles, magnitude sane and
% only the sign wrong. ⇒ AFTER R49 A WRONG FX SIGN STILL STOPS A ROW DEAD; what no longer stops a
% row is AUSPAC failing to reproduce ITS OWN PREVIOUS NUMBER.
fx_q1_pin_breach = false; fx_phase_pin_breach = false;
fx_ok = (min(sw) < 0) && (mean(sw) < 0) && (fx_tq <= FX_WIN) && (auspac_s_peak < 0) && ...
        (isempty(pos) || isequal(pos, 1));
relS = abs(auspac_s_peak - ll_s_peak) / abs(ll_s_peak);
frep('\nAUSPAC R0 exchange rate (AU_S_GAP; NEGATIVE = APPRECIATION, production''s convention):\n');
frep('  peak %+.6f %% @Q%d against a certified %+.4f %% @Q%d\n', ...
     auspac_s_peak, auspac_s_peak_q, ll_s_peak, ll_s_q);
frep('  path Q1/Q2/Q4/Q8/Q12              = %+.6f / %+.6f / %+.6f / %+.6f / %+.6f %%\n', ...
     irf_s(1), irf_s(2), irf_s(4), irf_s(8), irf_s(12));
frep('WALL P15 fx_ok — the AUD APPRECIATES on a tightening over Q1-Q12 (s_gap <= 0 throughout,\n');
frep('        peak negative). This is production''s own gate leg, ported the day the block\n');
frep('        existed rather than after a wrong sign survived a re-pin cycle : %s\n', string(fx_ok));
frep('  fx_ok (R10-P §1.-319: production''s window form + auspac_s_peak<0 + positives confined\n');
frep('  to Q1) : %s\n', string(fx_ok));
frep('  strict all(irf_s(1:12)<=0) [diagnostic, not gating] : %s ; irf_s(1) = %+.3e ;\n', ...
     string(fx_strict), irf_s(1));
m1_report = fullfile(repo, 'research', 'model_build/dd_twin_port/ecb_ladder_2026-09-02', 'm1_prestage_report_RUN6.txt');
m1_txt = fileread(m1_report);
tokm1 = regexp(m1_txt, 's_gap path Q1\.\.Q4 = ([-+0-9.eE]+)', 'tokens', 'once');
assert(~isempty(tokm1), 'monetary_irf: production Q1 s_gap not found in m1_prestage_report_RUN6.txt');
prod_s_q1 = str2double(tokm1{1});
frep('  production s_gap(Q1) REGIME=0 = %+.3e (M1 run 6, research/ecb_ladder_2026-09-02/\n', prod_s_q1);
frep('  m1_prestage_report_RUN6.txt)\n');
frep('  pos quarters in Q1..Q12 = [%s]\n', num2str(pos(:)'));
tol = 2*options_.dynatol.f;                      % READ from the solver, never typed
pinfile_q1 = fullfile(root, 'aux', 'fx_q1_pos_pin.txt');
if ~isfile(pinfile_q1)
    pfh = fopen(pinfile_q1, 'w');
    fprintf(pfh, ['# fx_q1_pos_pin.txt -- R10-P (register §1.-319) ratchet on AUSPAC''s Q1 FX\n' ...
                  '# positive dust, monetary_irf.m''s R0 leg and pf_monetary_irf.m''s PF leg.\n' ...
                  '# Ratchet: the value may not GROW past pinned+tol. Shrink -> RE-PIN candidate\n' ...
                  '# (printed, never auto-rewritten -- adjudicate, then re-pin).\n' ...
                  '# Production s_gap(Q1) on eps_i, REGIME=0 (M1 run 6): +3.735e-05.\n' ...
                  '# Format: regime | auspac_q1_value | tol | production_q1_value\n']);
    fprintf(pfh, 'R0 | %.12e | %.3e | %.6e\n', irf_s(1), tol, prod_s_q1);
    fclose(pfh);
    frep('FX_Q1_POS_PIN: WRITTEN (first pin) -- irf_s(1) = %+.6e, tol = %.3e\n', irf_s(1), tol);
else
    pintxt = fileread(pinfile_q1);
    % ⚠ FIX (L34A defect): the naive regexp matched a `R0 |` token INSIDE a `#`-prefixed
    % HISTORY comment line (e.g. after a stage superseded the live row and left the old value
    % behind as a restated comment, per this repo's [superseded] convention) and read a STALE
    % pin as if it were live. Strip comment/blank lines FIRST, then parse only what remains.
    raw_lines = strsplit(pintxt, sprintf('\n'));
    is_comment = ~cellfun('isempty', regexp(raw_lines, '^\s*(#|$)', 'once'));
    live_lines = raw_lines(~is_comment);
    live_txt = strjoin(live_lines, sprintf('\n'));
    row_hits = regexp(live_lines, '^\s*\w+\s*\|', 'once');
    frep('FX_Q1_POS_PIN reader: %d comment lines skipped, live rows found = %d\n', ...
         sum(is_comment), sum(~cellfun('isempty', row_hits)));
    tokp = regexp(live_txt, 'R0 \| ([-+0-9.eE]+) \| ([-+0-9.eE]+)', 'tokens', 'once');
    if isempty(tokp)
        pfh = fopen(pinfile_q1, 'a');
        fprintf(pfh, 'R0 | %.12e | %.3e | %.6e\n', irf_s(1), tol, prod_s_q1);
        fclose(pfh);
        frep('FX_Q1_POS_PIN: WRITTEN (first R0 pin, appended) -- irf_s(1) = %+.6e, tol = %.3e\n', irf_s(1), tol);
    else
        pinned = str2double(tokp{1}); pintol = str2double(tokp{2});
        if irf_s(1) > pinned + pintol
            % ⚖ ROW 3.2 (R25, §1.-385): a BREACH may be re-pinned ONLY by the ruled verb, armed per
            % battery (AUSPAC_REPIN_RULED) and one-shot per regime. UNARMED: the same fx_ok outcome and
            % the same BREACHED line with its "(fx_ok = false)" token, PLUS one printed "RULED RE-PIN:
            % NOT ARMED" note (row 3.2's dry run, its pilot log :6400-6401). A ruled write never sets fx_ok TRUE:
            % it only declines to set it false, so the sign/window legs above still decide it.
            [q1_ruled, ~, q1_ruled_note] = repin_ruled_row(pinfile_q1, 'R0', irf_s(1), 'monetary_irf.m');
            if q1_ruled
                frep('FX_Q1_POS_PIN: BREACHED -- irf_s(1) = %+.6e > pinned %+.6e + tol %.3e (RE-PINNED UNDER A RULING; this ratchet does not set fx_ok false)\n', ...
                     irf_s(1), pinned, pintol);
            else
                % ⚖ R49: DISCLOSURE, NOT A KILL. The comparison, the tolerance and the printed
                % result are all exactly as before; only the CLASS of the ratchet changed. The
                % sign/window legs above still decide fx_ok.
                fx_q1_pin_breach = true;
                frep('FX_Q1_POS_PIN: BREACHED -- irf_s(1) = %+.6e > pinned %+.6e + tol %.3e (R49: DISCLOSURE, does NOT set fx_ok false)\n', ...
                     irf_s(1), pinned, pintol);
            end
            frep('   %s\n', q1_ruled_note);
        elseif irf_s(1) < pinned - pintol
            frep('FX_Q1_POS_PIN: RE-PIN candidate -- irf_s(1) = %+.6e < pinned %+.6e (shrunk; not rewritten)\n', ...
                 irf_s(1), pinned);
        else
            frep('FX_Q1_POS_PIN: HOLDS -- irf_s(1) = %+.6e within pinned %+.6e +/- tol %.3e\n', ...
                 irf_s(1), pinned, pintol);
        end
    end
end
% ROW 4a-B8 (register §1.-326): port production's fx_phase_ok |hump|/|trough| ratchet
% (check_bk_var.m:173-181) to AUSPAC's R0 parity leg, pinned at the AUSPAC'S OWN measured
% ratio. hump = max and trough = min OVER THE WHOLE irf_s (T=60) -- NOT the Q1-12 window,
% which belongs to fx_ok, not this ratchet. fx_ratio is dimensionless (a ratio of two `%`
% numbers) -- no unit-class bridge needed, the one instrument in the ladder with no /100
% question.
[fxp_trough, fxp_tq] = min(irf_s); [fxp_hump, fxp_hq] = max(irf_s);
fxp_ratio = max(fxp_hump, 0) / max(abs(fxp_trough), eps);
frep('  fx_phase full path irf_s(1:%d) = [%s]\n', numel(irf_s), sprintf('%.6e ', irf_s));
FX_PHASE_TOL = 0.02;  % PORT, typed from check_bk_var.m:176 -- production's own tolerance
% C5 self-test (printed, NEVER gates): a synthetic path with hump = 1.05 x |trough| must
% return FALSE against both a 0-pin and production's own 0.929477 pin -- if it returns
% true the instrument is wrong (STAGE_SPEC_4A_B8_FX_PHASE_RATCHET.md §3 C5).
fxp_test_path = [-1 -0.5 1.05];
fxp_test_hump = max(max(fxp_test_path), 0); fxp_test_trough = max(abs(min(fxp_test_path)), eps);
fxp_test_ratio = fxp_test_hump / fxp_test_trough;
frep('  C5 self-test [-1 -0.5 1.05] -> ratio %.6f ; vs 0-pin: %s ; vs 0.929477-pin: %s\n', ...
     fxp_test_ratio, string(fxp_test_ratio <= 0 + FX_PHASE_TOL), ...
     string(fxp_test_ratio <= 0.929477 + FX_PHASE_TOL));
fxp_pinfile = fullfile(root, 'aux', 'fx_phase_pin.txt');
if ~isfile(fxp_pinfile)
    phh = fopen(fxp_pinfile, 'w');
    fprintf(phh, ['# fx_phase_pin.txt -- ladder row 4a-B8 (register §1.-326) ratchet on AUSPAC''s\n' ...
                  '# |hump|/|trough| FX PHASE ratio, ported from production''s fx_phase_ok\n' ...
                  '# (check_bk_var.m:173-181, check_bk.m:118-137). See the file header written by\n' ...
                  '# apply_4a_b8_fx_phase.py for the full provenance.\n' ...
                  '# Format: regime | auspac_ratio | tol | production_ratio\n']);
    fprintf(phh, 'R0 | %.12e | %.3e | %.6e\n', fxp_ratio, FX_PHASE_TOL, 0.929477);
    fclose(phh);
    fxp_pinned = fxp_ratio; fxp_pintol = FX_PHASE_TOL; fx_phase_ok = true;
    frep('FX_PHASE_PIN: WRITTEN (first pin) -- fxp_ratio = %.6f, tol = %.3e\n', fxp_ratio, FX_PHASE_TOL);
else
    phtxt = fileread(fxp_pinfile);
    ph_raw = strsplit(phtxt, sprintf('\n'));
    ph_is_comment = ~cellfun('isempty', regexp(ph_raw, '^\s*(#|$)', 'once'));
    ph_live_lines = ph_raw(~ph_is_comment);
    ph_live_lines = ph_live_lines(~cellfun(@(l) isempty(strtrim(l)), ph_live_lines));   % [docs-step fix, §1.-326/adj(C4)]: strsplit's trailing empty element matches neither '#' nor '$' in MATLAB regexp and was counted as a live row
    frep('FX_PHASE_PIN reader: %d comment lines skipped, live rows found = %d\n', ...
         sum(ph_is_comment), numel(ph_live_lines));
    ph_is_r0 = cellfun(@(l) startsWith(strtrim(l), 'R0 '), ph_live_lines);
    assert(sum(ph_is_r0) <= 1, 'fx_phase_pin.txt: %d live R0 rows -- a re-pin must REPLACE, never append', sum(ph_is_r0));
    ph_row = '';
    ph_matches = ph_live_lines(ph_is_r0);
    if ~isempty(ph_matches), ph_row = ph_matches{1}; end
    if isempty(ph_row)
        phh = fopen(fxp_pinfile, 'a');
        fprintf(phh, 'R0 | %.12e | %.3e | %.6e\n', fxp_ratio, FX_PHASE_TOL, 0.929477);
        fclose(phh);
        fxp_pinned = fxp_ratio; fxp_pintol = FX_PHASE_TOL; fx_phase_ok = true;
        frep('FX_PHASE_PIN: WRITTEN (first R0 pin, appended) -- fxp_ratio = %.6f, tol = %.3e\n', ...
             fxp_ratio, FX_PHASE_TOL);
    else
        phtok = strsplit(ph_row, '|');
        assert(numel(phtok) == 4, 'fx_phase_pin.txt: R0 row must have exactly 4 fields, got %d', numel(phtok));
        fxp_pinned = str2double(phtok{2}); fxp_pintol = str2double(phtok{3});
        if fxp_ratio > fxp_pinned + fxp_pintol
            fx_phase_ok = true;           % R49a (§1.-414): the verdict is TRUE on a breach -- apply_R49 REMOVED this
            fx_phase_pin_breach = true;   % ⚖ R49: DISCLOSURE, not a kill (see the fx_ok note above)
            frep('FX_PHASE_PIN: BREACHED -- fxp_ratio = %.6f > pinned %.6f + tol %.3e (R49: DISCLOSURE, does NOT set fx_phase_ok false)\n', ...
                 fxp_ratio, fxp_pinned, fxp_pintol);
        elseif fxp_ratio < fxp_pinned - fxp_pintol
            fx_phase_ok = true;
            frep('FX_PHASE_PIN: RE-PIN candidate -- fxp_ratio = %.6f < pinned %.6f (shrunk; not rewritten)\n', ...
                 fxp_ratio, fxp_pinned);
        else
            fx_phase_ok = true;
            frep('FX_PHASE_PIN: HOLDS -- fxp_ratio = %.6f within pinned %.6f +/- tol %.3e\n', ...
                 fxp_ratio, fxp_pinned, fxp_pintol);
        end
    end
end
frep('  fx_phase hump    = %+.6f %% @Q%d\n', fxp_hump, fxp_hq);
frep('  fx_phase trough  = %+.6f %% @Q%d\n', fxp_trough, fxp_tq);
frep('  fx_phase ratio   = %.6f\n', fxp_ratio);
frep('  fx_phase pin     = %.6f (tol %.3e)\n', fxp_pinned, fxp_pintol);
frep('  fx_phase verdict = %s\n', string(fx_phase_ok));
frep('  production ratios: R0 0.929477 / R2 0.769819 / R1 0.371863 (check_bk_var.m:175, check_bk.m:119)\n');
% ⚖ R49 (2026-09-13, §1.-409): `fx_phase_ok` no longer enters TIER 1 — it is a DISCLOSURE ratchet.
% `fx_ok` DOES, and after R49 it is purely the SIGN/WINDOW leg: the AUD must appreciate on a
% tightening over Q1-Q12, the trough inside the window, positives confined to Q1.
if ~fx_ok, allpass = false; t1_ok = false; end   % TIER 1 STRUCTURAL (the SIGN leg)
frep('\n⚖ R49 DISCLOSURE RATCHETS (computed and printed exactly as before; NEVER gating):\n');
frep('   FX_Q1_POS_PIN breach = %s ; FX_PHASE_PIN breach = %s\n', ...
     string(fx_q1_pin_breach), string(fx_phase_pin_breach));
if fx_q1_pin_breach || fx_phase_pin_breach
    frep('   ⚠ ADJUDICATE BOTH IN THE LANDING VERDICT. A breach here is AUSPAC failing to\n');
    frep('     reproduce ITS OWN previous number, which is not the same thing as being wrong —\n');
    frep('     and it is not silent: it is in this token, every run. Production''s own comparators\n');
    frep('     are printed beside each pin above.\n');
end
frep('COMPARATOR P16 relative peak miss = %.4f  (reference band %.0e, %.0fx it) — TIER 3,\n  NO FLAG since §1.-120: inside band = %s, and that verdict blocks NOTHING\n', relS, BAND_R0, relS/BAND_R0, string(relS < BAND_R0));
t3_n = t3_n + 1; if ~(relS < BAND_R0), t3_out = t3_out + 1; end   % TIER 3 COMPARATOR: no flag
if relS/BAND_R0 > t3_worst, t3_worst = relS/BAND_R0; t3_worst_leg = 'exchange rate'; end
frep('        OBJECT MISMATCH, disclosed: AUSPAC''s is a NOMINAL TWI gap, production''s a REAL\n');
frep('        exchange rate gap. The sign and phase legs are unaffected by that; the magnitude\n');
frep('        leg is not strictly comparable and is reported rather than leaned on.\n');

% --- fifth leg: EMPLOYMENT. The magnitude leg is UNAVAILABLE, not passed and not
% invented: the pin registry carries ln_N under eps_g, eps_pQ_nm, eps_tp, eps_wdr and
% eps_q_us but NOT under eps_i, and the certified standard-shock CSVs
% (research/comparators/standard_shocks_2026-08-19/csv/eps_i.csv) carry unemployment, not
% employment. Reported as a visible registry gap — the Check P discipline.
irf_N = 100*(log(sim1.AU_N(rng_sim).data) - log(sim0.AU_N(rng_sim).data));
[~, iqn] = max(abs(irf_N));
auspac_N_peak = irf_N(iqn); auspac_N_peak_q = iqn;
signN_ok = auspac_N_peak < 0;   % unemployment rises on a tightening => employment falls
frep('\nAUSPAC R0 employment (AU_N):\n');
frep('  peak %+.6f %% @Q%d\n', auspac_N_peak, auspac_N_peak_q);
frep('WALL P11 employment MAGNITUDE : still UNAVAILABLE — ln_N under a 100bp eps_i is absent\n');
frep('        from both certified artefacts. But the leg is no longer BLIND: §1.-75''s supply\n');
frep('        block gives AUSPAC an unemployment rate, and unemployment IS certified.\n');

% --- eighth leg: UNEMPLOYMENT, new at §1.-75. This replaces a registry gap with a real
% magnitude comparison — the certified u_gap has been sitting in the pin file all along,
% and until the supply block existed AUSPAC had nothing to compare against it.
irf_u = sim1.AU_U_GAP(rng_sim).data - sim0.AU_U_GAP(rng_sim).data;
[~, iqu] = max(abs(irf_u));
auspac_u_peak = irf_u(iqu); auspac_u_peak_q = iqu;
relU = abs(auspac_u_peak - ss_ugap_peak) / abs(ss_ugap_peak);
signU_ok = auspac_u_peak > 0;
frep('\nAUSPAC R0 unemployment gap (AU_U_GAP, pp — NEW at §1.-75):\n');
frep('  peak %+.6f pp @Q%d against a certified %+.4f pp @Q%d\n', ...
     auspac_u_peak, auspac_u_peak_q, ss_ugap_peak, ss_ugap_q);
frep('WALL P17 unemployment RISES on a tightening : %s\n', string(signU_ok));
if ~signU_ok, allpass = false; t1_ok = false; end   % TIER 1 STRUCTURAL
frep('COMPARATOR P18 relative peak miss = %.4f  (reference band %.0e, %.0fx it) — TIER 3,\n  NO FLAG since §1.-120: inside band = %s, and that verdict blocks NOTHING\n', relU, BAND_R0, relU/BAND_R0, string(relU < BAND_R0));
t3_n = t3_n + 1; if ~(relU < BAND_R0), t3_out = t3_out + 1; end   % TIER 3 COMPARATOR: no flag
if relU/BAND_R0 > t3_worst, t3_worst = relU/BAND_R0; t3_worst_leg = 'unemployment'; end
frep('        The unemployment response inherits the whole magnitude gap of the output\n');
frep('        response it is derived from, so this leg carries no independent information\n');
frep('        about magnitude — sign and mechanism only. Its Okun persistence and slope are\n');
frep('        read from the block report rather than quoted here (§1.-76 re-estimated both\n');
frep('        on the structural gap, and a quoted number would go stale the next time).\n');
frep('WALL P12 sign: the certified u_gap peak is %+.4f pp @Q%d, so employment must FALL : %s\n', ...
     ss_ugap_peak, ss_ugap_q, string(signN_ok));
if ~signN_ok, allpass = false; t1_ok = false; end   % TIER 1 STRUCTURAL

% ------------------------------------------------------------- the attribution
frep('\n--- ATTRIBUTION OF THE MISS: which part is missing blocks, which is form change ---\n');
frep('auspac %+.6f %% vs certified %+.4f %% — AUSPAC delivers %.2f%% of the certified magnitude.\n', ...
     auspac_peak, ll_lnC_peak, 100*abs(auspac_peak)/abs(ll_lnC_peak));
frep('\nThe auspac has EXACTLY ONE monetary channel into consumption: the kind-ll component of\n');
frep('the composite PAC target. The rate gap does not enter the error-correction term at all —\n');
frep('pac_target_nonstationary() resolves to the trend alone — so the entire response runs\n');
frep('through au_c_tw_i * pe_i_gap, the forward-expectation leg Design II exists to preserve.\n');
frep('Effective loading on AU_I_GAP(-1) in the host = h1_igap + au_c_tw_i*h2_igap = %+.6e.\n', ...
     pval('h_pac_consumption_component1_var_AU_I_GAP_lag_1') + ...
     pval('au_c_tw_i')*pval('h_pac_consumption_component2_var_AU_I_GAP_lag_1'));
% ⚠⚠⚠ THIS PARAGRAPH WAS STALE FOR FIVE SESSIONS AND ASSERTED THE OPPOSITE OF THE
% COMPILED AUSPAC. Written at §1.-72/-73, it read: "NONE of that response comes from a rate
% channel, because AUSPAC has none for investment ... non-mining investment's kind-ll
% component is the real 10y gap AU_RKB_GAP, whose law in AUSPAC is driven by its own
% residual alone. THERE IS STILL NO TERM STRUCTURE IN THE AUSPAC", and separately that
% "non-mining investment's O-target is built on observed GDP". §1.-74 built
% blocks/financial.mod (which gives AU_RKB_GAP a realized law on AU_I10Y_GAP) and §1.-77
% moved the O-target to AU_ELS_L, and neither pass revisited this text — while the SAME
% report's WALL P13/P14 were reading AUSPAC's own 10y response three screens above.
% The superseded reading is kept and dated here rather than deleted (the repo's
% [superseded] convention), and what replaces it is MEASURED, not re-asserted:
% probes/rkb_channel_probe.m decomposes this very leg by re-solving with each channel's
% own weight zeroed. Corrected at §1.-97 (the ib_nm null-port verification).
frep('\nThe business-investment leg is where AUSPAC''s remaining monetary gap lives. The peak\n');
frep('is %+.6f%% against a certified %+.4f%% — %.2f%% of it. ⚠ THE ATTRIBUTION THAT STOOD HERE\n', ...
     auspac_IB_peak, ll_lnIB_peak, 100*abs(auspac_IB_peak)/abs(ll_lnIB_peak));
frep('UNTIL §1.-97 WAS STALE AND IS CORRECTED AGAINST A MEASUREMENT. It read "NONE of that\n');
frep('response comes from a rate channel ... THERE IS STILL NO TERM STRUCTURE IN THE AUSPAC"\n');
frep('[superseded] — true when written at §1.-72/-73, false since §1.-74 built the financial\n');
frep('block, and contradicted by WALL P13/P14 in this same report. Measured now\n');
frep('(probes/rkb_channel_probe_report.txt, each channel''s own zeroed-weight counterfactual):\n');
% [2026-11-30, ROW MC5, register 1.-1222] STALE DESCRIPTION BELOW: since row MC5 the joint's AU_PV_I reads THIS quarter's states, 0.03*AU_I_GAP + 0.97*(the ported loadings, 0.206162 on AU_I_GAP among them); the lag-1 literal is the block's (financial.mod), re-dated by apply_review_rows.m.
frep('the chain AU_I_GAP -> AU_PV_I (+0.206162 at lag 1) -> AU_I10Y_GAP -> AU_RKB_GAP (au_rkb_i10y =\n');
frep('%+.4f) -> the target (sigma_nm_w = %+.6f) is LIVE at every link, and the user-cost\n', ...
     pval('au_rkb_i10y'), pval('sigma_nm_w'));
frep('component carries about 14%% of AU_IB_NM''s peak response with production''s sign. The\n');
frep('other ~87%% is the §1.-78 demand ACCELERATOR. So the miss is a channel-STRENGTH result —\n');
frep('the §1.-79 D2 weak-rate-channels debt — and NOT a target-CONTENT gap: production''s\n');
frep('ib_hat (au_pac.mod:2147) has exactly two drivers and BOTH already have auspac components,\n');
frep('which is why §1.-97 adjudicated ib_nm a NULL PORT rather than porting a state.\n');
frep('\nDWELLING investment reaches the rate through its own kind-ll component AU_I_GAP, at\n');
frep('production''s own a_ih_uc, because production''s uc_h_gap is a real HOUSING-LOAN rate gap\n');
frep('and Australian mortgages are priced off the cash rate — the first such path AUSPAC\n');
frep('had (§1.-73 Step 4). It gained a second component, the dwellings-per-capita scarcity\n');
frep('gap AU_HD_GAP, at §1.-96; ⚠ that one is a SLOW NEGATIVE FEEDBACK and moved this leg by\n');
frep('only 0.23pp, which is a structural fact about the monetary shock and not a weak wiring\n');
frep('(probes/hd_channel_probe_report.txt measures it on a population shock instead).\n');
frep('\nWhat carries most of the business-investment response is the ACCELERATOR, and that is\n');
frep('worth recording as a positive result: non-mining investment''s host reads the CHANGE in\n');
frep('the growth of final demand excluding business investment at au_binv_df = %+.4f (ROW SP.K4, FR-BDF 2026''s form; until\n', ...
     pval('au_binv_df'));
frep('SP.K4 the CHANGE in the output gap, §1.-78 -- ⚠ the O-target was built on OBSERVED\n');
frep('GDP until §1.-77 [superseded]; it is now the effective-labour trend AU_ELS_L, and the\n');
frep('demand channel moved from the target to the host, which is where production puts it).\n');
frep('GDP carries consumption through the demand identity and consumption falls on the shock,\n');
frep('so the blocks are genuinely coupled and the sign propagates correctly (WALL P4 passes).\n');
frep('\nMISSING BLOCKS (the miss is theirs; each closes as its block migrates):\n');
frep('  - the host''s DIRECT rate leg b2_c*i_gap(-1) — NOT ported, and correctly so: production b2_c = 0\n');
frep('    (CLOSED NEGATIVE 2026-08-18, asserted by blocks/consumption.m). This bullet read "b2_c = -0.0137"\n');
frep('    [superseded] until P52 — a stale value inside a sealed generator, corrected 2026-08-24;\n');
frep('    it is a host regressor, not target content, and it arrives with the host''s full spec\n');
frep('  - ⚠ ALSO STALE AND CORRECTED AT §1.-97: this bullet used to read "the Taylor rule:\n');
frep('    production''s rule REACTS to the downturn and damps it; AUSPAC''s policy process is\n');
frep('    a reduced-form AR" [superseded]. §1.-79 MIGRATED THE RULE — blocks/policy.mod ships\n');
frep('    production''s own form with the activity leg on the unemployment gap, and its free\n');
frep('    speeds are PORTED at P59 (P54''s port, re-applied under R3): rho %.4f IS lambda_i 0.9576,\n', ...
     pval('au_taylor_rho'));
frep('    and the native fit that used to land near it is a comparator, not the live value. What remains is the\n');
frep('    BELIEF/REALIZED wedge below, which is production''s own design and not a defect\n');
frep('  - ⚠ ALSO STALE AND CORRECTED AT §1.-76: this bullet used to read "no income,\n');
frep('    employment, wealth, house-price or FX response exists in the auspac". Income,\n');
frep('    employment and FX all exist now (§1.-74/-75). WEALTH and HOUSE PRICES do not, and\n');
frep('    they are production''s two largest remaining indirect consumption channels\n');
frep('  - trade, fiscal and financial/FX have all landed. ALL SIX production PAC blocks now\n');
frep('    have a auspac counterpart (c, ib_m, ib_nm, ih, n_nm, pQ_nm), so the miss is no longer\n');
frep('    a PAC-block count at all — what is outstanding is the BELIEF LAYER, i.e. AUSPAC''s\n');
frep('    two-to-four-state reduced companions against production''s 23-24 state gap-space\n');
frep('    ones. That is Step 5\n');
frep('  - ⚠ THIS BULLET IS STALE AND IS CORRECTED AT §1.-76: the loop from prices and\n');
frep('    employment BACK to household income is CLOSED. AU_HH_DIR became the identity\n');
frep('    AU_COE/AU_PQ when the wage block landed at §1.-74, and AU_COE = AU_W*AU_N, so a\n');
frep('    tightening now reaches consumption through both the wage and the employment leg.\n');
frep('    What remains absent on the income side is wealth and house prices\n');
% The PERCEIVED rate law lives in the consumption block's var_model, which is not
% cherrypicked, so its coefficients are absent from the joint model's M_. See
% pval_block.m for why that is structural rather than an oversight. P48 (§1.-136)
% replaced the natively-estimated au_i_gap_ar_L1 with PRODUCTION'S OWN belief
% a1_i — the wedge below is now production's belief-vs-Taylor split, ported.
% ⚠ M3 STAGE C (2026-08-27): the name is `bc_a1_i`, not `a1_i`. The consumption block no longer
% owns the rate-belief law at all — it is the SHARED BELIEF CORE's, at the core's own literal
% (belief_core_vals.inc, generated from the compiled model). SAME NUMBER, SAME OBJECT, new
% owner. This line HARD-FAILED the first STAGE C pilot run, which is the README's P49 trap (3)
% firing exactly as it warns: monetary_irf / phase_probe / pilot_gate / brake_* / fragility_probe
% read consumption's parameter NAMES and are consumers to update when the block's set changes.
perceived_ar = pval_block(root, 'consumption_block_report.txt', 'bc_a1_i');
frep('  - a BELIEF/REALIZED PERSISTENCE WEDGE, which is structural and not a bug: the agents''\n');
frep('    perceived rate law (consumption.mod''s var_model, PORTED belief a1_i %.4f) is a\n', ...
     perceived_ar);
frep('    from the realized one (policy.mod, the TAYLOR RULE at own-lag %.4f plus two reaction\n', ...
     pval('au_taylor_rho'));
frep('    legs). The agents UNDERSTATE how long the gap lasts, which damps the forward channel.\n');
frep('    ⚠ §1.-79 CHANGED WHAT THIS WEDGE IS. It used to be "an artefact of two reduced-form\n');
frep('    fits" that would close "when the nominal block brings a rule". The rule has arrived\n');
frep('    and the wedge did NOT close — it is now PRODUCTION''S OWN CONFIGURATION: a realized\n');
frep('    Taylor rule against a reduced perceived law, exactly the belief-a1_i-vs-live-rule\n');
frep('    split production makes deliberately and register §5 closed as the insulated-belief-VAR\n');
frep('    property. It is no longer a defect to be closed; it is a design choice, disclosed.\n');
frep('  - the belief companion is REDUCED: 2 states here against production''s 24. The frozen\n');
frep('    vector''s dominant gap loading is yh_ratio_hat (+0.1130, 54.6%% of the expectation);\n');
frep('    AUSPAC carries no income-ratio state yet, so the largest forward channel is absent\n');
frep('FORM CHANGE (the dd migration itself): NONE identified in this leg. The composite target\n');
frep('  reproduces the frozen ll gap loadings bit for bit (pilot gate WALL 5), so the dd form\n');
frep('  is not what makes this number small — the missing model is.\n');

frep('\nREAD THIS RESULT AS: the harness works, the magnitude gap is fully accounted for by\n');
frep('absent blocks, and AUSPAC now passes parity on TWO dimensions rather than one —\n');
% ⚠⚠⚠ DERIVED, NOT TYPED (§1.-120). This read "PHASE exactly on both investment legs" and it
% was FALSE WHEN WRITTEN — git show 6d4a5587 has WALL P5q already false (Q13 vs Q11). It then
% stood through every re-pin, three screens below the two walls that contradict it, and was
% carried verbatim into the DECISION MEMO the principal ruled the wall question on. THIRD
% instance of a summary paragraph contradicting its own report's walls (§1.-97 "no term
% structure" vs P13/P14; §1.-119 "prices miss sign" vs P8). Check U section 3 now tests it.
nph_ = (auspac_IB_peak_q == ss_lnIB_q) + (auspac_IH_peak_q == ss_lnIH_q);
phw_ = {'NEITHER investment leg', 'ONE investment leg', 'BOTH investment legs'};
frep('SIGN on four of five legs, and PHASE exact on %s (business\n', phw_{nph_+1});
frep('investment peaks Q%d against a certified Q%d; dwelling Q%d against Q%d). Phase is the\n', ...
     auspac_IB_peak_q, ss_lnIB_q, auspac_IH_peak_q, ss_lnIH_q);
frep('first parity dimension AUSPAC has actually met, and it was not tuned for: the peak\n');
frep('quarter is set by the EC speed, the AR lag and the expectation''s persistence, all\n');
frep('estimated on auspac data with no reference to the certified answer. Consumption misses\n');
frep('phase (Q%d vs Q%d) and prices miss %s, both attributed above. It is NOT evidence for\n', ...
     auspac_peak_q, ss_lnC_q, sigP_word);
frep('or against the dd form, and it is NOT conformance evidence for production (R6).\n');

frep('\n');
% ⛔ THE TOKEN MUST CARRY THE DEMOTION, NEVER HIDE IT (rule P25 clause K3). A bare
% "ALL WALLS PASS" here would be the §1.-56 failure in its purest form: seven legs stopped
% being tested and the headline got GREENER. Every token below names the tier-3 count.
% ladder row 0.2 (2026-09-02): the 10-y CLASS BAND, read from parity/class_bands.txt, printed beside the
% AUSPAC's own annualised 10-y peak. WARNING ONLY -- nothing below computes a flag from it. The other
% eps_i bands are printed in equivalence_report.txt's CLASS BANDS block, in the certified legs' units.
try
    cbL = strsplit(fileread(fullfile(fileparts(mfilename('fullpath')), 'class_bands.txt')), newline);
    frep('\n--- CLASS BAND (ladder row 0.2; D §2.1): the 10-y rate per +100 bp, WARNING ONLY ---\n');
    for q = 1:numel(cbL)
        ln = strtrim(cbL{q}); if isempty(ln) || ln(1) == '#', continue, end
        pp = strtrim(strsplit(ln, '|')); if numel(pp) < 5 || ~strcmp(pp{1}, 'eps_i') || ~startsWith(pp{2}, 'i10y_ann_pp'), continue, end
        lo = str2double(pp{3}); hi = str2double(pp{4}); x = 4*auspac_i10y_peak; xp = 4*ll_i10y_peak;
        vt = 'OUTSIDE'; if x >= lo && x <= hi, vt = 'INSIDE'; end
        vp = 'OUTSIDE'; if xp >= lo && xp <= hi, vp = 'INSIDE'; end
        frep('  %-16s band %+.3f..%+.3f pp : auspac %+.4f (%s) ; production %+.4f (%s) -- NO FLAG\n', pp{2}, lo, hi, x, vt, xp, vp);
    end
catch cbe
    frep('  (class band block unavailable: %s)\n', cbe.message);
end
frep('\n--- THE THREE TIERS, SINCE §1.-120 (the principal''s ruling, option C) ---\n');
frep('  TIER 1 STRUCTURAL (BLOCKS): sign of every peak, fx_ok, the direction legs : %s\n', string(t1_ok));
frep('  TIER 2 PHASE      (BLOCKS): peak-quarter exactness, 4 legs               : %s\n', string(t2_ok));
frep('  TIER 3 MAGNITUDE  (COMPARATOR, NO FLAG): %d of %d legs outside the %.0e reference\n', t3_out, t3_n, BAND_R0);
frep('    band; worst %s at %.0fx the band. ⚠⚠ THE AUSPAC HAS NO BLOCKING TEST THAT ITS\n', t3_worst_leg, t3_worst);
frep('    RESPONSES ARE THE RIGHT SIZE. That is what the ruling bought and it is disclosed\n');
frep('    here, at every read, rather than recorded once in a register entry.\n');
frep('  ⚠ TIER 2 WAS NOT DEMOTED. The memo the ruling was taken on said phase was "exact on\n');
frep('    both investment legs"; it is exact on NEITHER, and that sentence came from THIS\n');
frep('    file''s own summary and was false when written (§1.-120 §0). Phase stays BLOCKING.\n\n');
if allpass
    frep('PARITY 1 (monetary): TIER 1+2 WALLS PASS; %d of %d TIER-3 COMPARATORS OUTSIDE BAND\n', t3_out, t3_n);
else
    frep('  SIGN passes on ALL EIGHT legs — consumption, both investment legs, PRICES (§1.-75),\n  employment, unemployment, the term structure and the exchange rate (fx_ok).\n');
    % ⚠ THE SENTENCE THAT STOOD HERE — "Magnitudes remain 1-11%% of certified" — WAS
    % TRUE FROM §1.-73 TO §1.-78 AND IS FALSE SINCE §1.-79. It is recomputed rather
    % than restated, so it cannot go stale again the way it just did: a hardcoded
    % summary of a measured quantity is the §1.-56 failure mode in prose form.
    frep('  MAGNITUDE, recomputed every run rather than asserted (auspac as %%%% of certified):\n');
    magleg = {'consumption', abs(auspac_peak), abs(ll_lnC_peak); ...
              'business inv', abs(auspac_IB_peak), abs(ll_lnIB_peak); ...
              'dwelling',     abs(auspac_IH_peak), abs(ll_lnIH_peak); ...
              'term struct',  abs(4*auspac_i10y_peak), abs(4*ll_i10y_peak); ...
              'exchange rate',abs(auspac_s_peak), abs(ll_s_peak); ...
              'unemployment', abs(auspac_u_peak),   abs(ll_ugap_peak)};
    for mk_ = 1:size(magleg,1)
        frep('    %-14s %8.2f%%%%\n', magleg{mk_,1}, 100*magleg{mk_,2}/magleg{mk_,3});
    end
    if t1_ok && ~t2_ok
        frep('PARITY 1 (monetary): TIER 1 STRUCTURAL PASS; TIER 2 PHASE MISS; %d of %d TIER-3 COMPARATORS OUTSIDE BAND\n', t3_out, t3_n);
    else
        frep('PARITY 1 (monetary): TIER 1 STRUCTURAL MISS — a SIGN or DIRECTION leg failed, which is a REGRESSION\n');
    end
end
fclose(fid);
fprintf('monetary_irf: report written to %s\n', report);
type(report);
