function S = shock_defs(mode)
% shock_defs — THE SHOCK TABLE, in ONE place (rule DECISION_RULE_P41.md §1).
%
% shock_defs()              the seven stage-1 arms (UNCHANGED — shock_battery / phase_attribution)
% shock_defs('equivalence') the same seven PLUS eps_i / eps_g / eps_tot_perm for the equivalence
%                           harness (rule DECISION_RULE_P51.md §0/§4). A MODE rather than a flag
%                           column keeps every existing call site byte-identical (P51-A).
% shock_defs('class')       'equivalence''s ELEVEN PLUS eps_pQ_nm AND eps_tp (n=13 entries over 12
%                           ARMS -- eps_ustar and eps_pop_bar each contribute two arms and eps_tp
%                           is ROW 7.6's) (ROW 5.1, L43P; extended ROW 7.6): the cost-push
%                           CLASS comparator certified against auspac/ported/CURRENT_IRF_PINS.txt,
%                           not shock_index.csv. Strictly additive — shock_defs() and
%                           shock_defs('equivalence') are unaffected (P6).
%
% shock_defs('armC')        the seven PLUS eps_ustar ARM C (n=8): res_AU_USTAR through AUSPAC's
%                           ported AR(0.97) law, normalised on AU_USTAR_GAP @Q1 -- production's own
%                           object (completion workflow row W1.1). A PROBE MODE: no battery, no
%                           token and no wall calls it, so shock_defs() and shock_defs('equivalence')
%                           stay byte-identical.
%
% shock_battery.m and phase_attribution.m both need it and a duplicated table would drift:
% this repo's dominant failure mode is a second copy of a fact that stops matching the first.
%
% kind 'res'   : a one-quarter innovation in a residual column (Q1 only)
% kind 'level' : a PERMANENT perturbation of an exogenous LEVEL (all quarters)
% kind 'decay' : a perturbation decaying at a stated rate (the eps_ustar sensitivity arm)
%
% base_kind selects the certified normalisation, restated in AUSPAC objects and reproducing
% research/comparators/standard_shocks_2026-08-19/make_shock_csvs.m's OWN `base` definition. The
% target_size itself is NEVER typed — it is read from shock_index.csv at run time.
if nargin < 1, mode = ''; end
S = struct('cert', {}, 'label', {}, 'arm', {}, 'primary', {}, 'kind', {}, ...
           'exo', {}, 'base_kind', {}, 'decay', {}, 'note', {});
add = @(c,l,a,p,k,e,bk,d,n) struct('cert',c,'label',l,'arm',a,'primary',p,'kind',k, ...
                                   'exo',{e},'base_kind',bk,'decay',d,'note',n);

S(end+1) = add('eps_c', 'household consumption +1% of GDP at peak', '', true, 'res', ...
    {'res_AU_HH_COR'}, 'c_gdp_pk', NaN, ...
    'the certified base is 100*ln_C*w_c at its Q1:40 peak; w_c is a STEADY-STATE share and AUSPAC has no steady state, so the LAUNCH-QUARTER share is used — govt_shock.m''s own choice for w_gc, reused rather than reinvented');
S(end+1) = add('eps_s', '10% exchange-rate APPRECIATION', '', true, 'res', ...
    [{'res_AU_S_GAP'}, belief_partner('res_AU_S_GAP')], 'q1_AU_S_GAP', NaN, ...   % ROW B1b: + res_bs_s_gap
    'NEGATIVE = APPRECIATION, production''s convention, carried unchanged');
S(end+1) = add('eps_pibar_au', 'belief in trend inflation +1pp', '', true, 'res', ...
    {'res_AU_PIBAR'}, 'q1_AU_PIBAR', NaN, ...
    'normalised on the Q1 value of the belief itself, as production is');
S(end+1) = add('eps_ustar', 'NAIRU -1pp (ARM A: PERMANENT level shift — PRIMARY)', 'A', true, 'level', ...
    {'AU_UBAR'}, 'q1_AU_UBAR', NaN, ...
    'AUSPAC''s own convention for an exogenous level, and the only one available without importing a production parameter');
S(end+1) = add('eps_ustar', 'NAIRU -1pp (ARM B: decayed at production''s rho_ustar — SENSITIVITY, NOT A WALL)', 'B', false, 'decay', ...
    {'AU_UBAR'}, 'q1_AU_UBAR', 0.97, ...
    'rho_ustar = 0.97 READ from au_pac.mod:1220; this arm measures the size of the convention mismatch and is NOT a wall');
S(end+1) = add('eps_pop_bar', 'population +1% PERMANENT (ARM A: AU_POP_L alone — the driver §2 table''s named counterpart)', 'A', false, 'level', ...
    {'AU_POP_L'}, 'lr_AU_ELS_L', NaN, ...
    'AU_POP_L reaches AU_ELS_L through NO path, so the certified pop_lr base is expected to be exactly zero — that is prediction P-C, and a zero base is make_shock_csvs.m''s own skip criterion');
S(end+1) = add('eps_pop_bar', 'population +1% PERMANENT (ARM B: AU_POP_L + AU_NSUP_L + AU_LSUP_L — PRIMARY)', 'B', true, 'level', ...
    {'AU_POP_L','AU_NSUP_L','AU_LSUP_L'}, 'lr_AU_ELS_L', NaN, ...
    'the certified pop_lr base is defined on EFFECTIVE LABOUR (ln_Leff_cyc @Q399), and AU_LSUP_L is the only population content in AU_ELS_L');
S(end+1) = add('eps_wdr', 'world demand +1% PERMANENT', '', true, 'level', ...
    {'AU_WDR_L'}, 'lr_AU_WDR_L', NaN, ...
    'AU_WDR_L is trend-extrapolated on the baseline, so a constant addition is a permanent level shift ON TOP of the trend — the de-drifted object production''s ln_wdr_dd normalises on');

if strcmp(mode, 'equivalence') || strcmp(mode, 'class')
    % ---- the three run_parity shocks, restated on the SAME machinery (P51 §0.1) ----
    S(end+1) = add('eps_i', '100bp policy-rate tightening (1 quarter)', '', true, 'res', ...
        [{'res_AU_I_GAP'}, belief_partner('res_AU_I_GAP')], 'q1_AU_I_GAP', NaN, ...   % ROW B1b: + res_bs_i_gap
        'normalised on the Q1 policy-rate innovation itself (i_au_q1 = 0.25 %/q), monetary_irf.m''s own convention; the residual enters AU_I_GAP directly so pass 2 is exact');
    S(end+1) = add('eps_g', 'govt consumption +1% of GDP at peak', '', true, 'res', ...
        {'res_AU_G'}, 'g_gdp_pk', NaN, ...
        'the certified base is 100*ln_G*w_g at its Q1:40 peak; the LAUNCH-QUARTER share is used (govt_shock.m''s own w_gc choice)');
    S(end+1) = add('eps_tot_perm', 'commodity prices +10% PERMANENT', '', true, 'res', ...
        {'res_AU_PCOM_BAR','res_AU_PCOM_STEP'}, 'lr_AU_PCOM_L', NaN, ...   % REVIEW ROW 1.0 (register §1.-1168): a REALISED rise -- the trend AND the observed level step together. [superseded] the trend alone (news)
        'AU_PCOM_L is a random-walk LOG level (tot_parking.m), so a Q1 residual innovation IS a permanent shift; the certified pcombar base is pcom_bar @Q399 in log-points, restated as 100*dAU_PCOM_L at the horizon');
end
if strcmp(mode, 'armC')
    % ---- COMPLETION WORKFLOW ROW W1.1 (2026-09-11): ARM C, production's OWN eps_ustar object.
    % Fires res_AU_USTAR (supply.mod: AU_USTAR_GAP = au_rho_ustar*AU_USTAR_GAP(-1) + res_AU_USTAR,
    % au_rho_ustar = 0.97 = production's rho_ustar) and normalises on AU_USTAR_GAP @Q1, which is
    % make_shock_csvs.m:104's own base (u_star_gap @Q1, target -1.00). NON-PRIMARY BY CONSTRUCTION:
    % which arm SHOULD be the wall is ruling W2.2, never this file (supply.mod's P67D sentence).
    S(end+1) = add('eps_ustar', 'NAIRU -1pp (ARM C: res_AU_USTAR through the ported AR(0.97) law -- PROBE ONLY, NOT A WALL)', 'C', false, 'res', ...
        {'res_AU_USTAR'}, 'q1_AU_USTAR_GAP', NaN, ...
        'production''s own object: u_star_gap = rho_ustar*u_star_gap(-1) + eps_ustar (au_pac.mod:2714), normalised on u_star_gap @Q1 (make_shock_csvs.m:104)');
end
if strcmp(mode, 'class')
    % ---- ROW 5.1 (L43P): ONE more entry on top of 'equivalence' — the cost-push CLASS
    % comparator (SYNTHESIS §7.6(1); the term-premium half of that ask is REFUSED AT SPEC,
    % ROW_5.1.md §Object item 1 — res_AU_TP is structurally inert, no equation reads
    % AU_TP_GAP). A MODE, never a flag, so shock_defs() / shock_defs('equivalence') stay
    % BYTE-IDENTICAL to HEAD (P51-A, P6).
    % ⭐⭐⭐ ROW 7.6 (2026-09-12): eps_tp, THE TWELFTH ARM. ROW 5.1 REFUSED IT AT SPEC and the
    % refusal was correct AT THAT VINTAGE -- "res_AU_TP is structurally inert, no equation reads
    % AU_TP_GAP" (ROW_5.1.md §Object item 1). Row 7.6 lands `+ AU_TP_GAP` into AU_I10Y_GAP
    % (financial.mod:327, production's own i_10y_eh term), so the state is now READ and the arm
    % reaches the economy. ⚖ The refusal is SUPERSEDED BY THE MODEL CHANGING, not overruled.
    % CERTIFICATE: production's pin block, like eps_pQ_nm -- shock_index.csv carries no eps_tp
    % row. The pin file's own convention line reads "100bp eps_i / eps_tp = 0.25/q" and its
    % eps_tp block reads "i_10y peak +0.2500 %/q @Q1", so the normalisation base is the Q1
    % AU_I10Y_GAP and the target is PARSED from that file, never typed here.
    % ⭐ AND IT IS EXACT BY CONSTRUCTION, SO IT IS ASSERTED RATHER THAN ITERATED: res_AU_TP enters
    % AU_TP_GAP with coefficient 1 and AU_TP_GAP now enters AU_I10Y_GAP with coefficient 1, so a
    % Q1 residual of 0.25 IS 0.25 of Q1 AU_I10Y_GAP. The caller checks that rather than assuming.
    S(end+1) = add('eps_tp', '100bp term-premium shock', '', true, 'res', ...
        {'res_AU_TP'}, 'q1_AU_I10Y_GAP', NaN, ...
        ['the certificate is PRODUCTION''S PIN BLOCK auspac/ported/CURRENT_IRF_PINS.txt (the ' ...
         '''100bp term-prem eps_tp'' REGIME=0 section, target = certified i_10y Q1 = +0.2500 ' ...
         '%/q, PARSED not typed), NOT research/comparators/standard_shocks_2026-08-19/shock_index.csv, ' ...
         'which carries no eps_tp row -- a CLASS comparator against the pin file, never a ' ...
         'parity leg, exactly as eps_pQ_nm is. Reaches the economy only from ROW 7.6 onward ' ...
         '(financial.mod:327); before that AU_TP_GAP was read by no equation']);
    S(end+1) = add('eps_pQ_nm', '1pp cost-push (non-mining VA deflator)', '', true, 'res', ...
        {'res_AU_PQ_NM'}, 'q1_AU_PQ_NM_INFL', NaN, ...
        ['the certificate is PRODUCTION''S PIN BLOCK auspac/ported/CURRENT_IRF_PINS.txt (the ' ...
         '''1pp cost-push eps_pQ_nm'' REGIME=0 section, target = certified piQ Q1 = +0.6649 ' ...
         '%/q), NOT research/comparators/standard_shocks_2026-08-19/shock_index.csv, which carries no ' ...
         'eps_pQ_nm row at all — this is a CLASS comparator against the pin file, never a ' ...
         'parity leg (ROW_5.1.md §Object item 3)']);
    % ---- ROW P0.4 (2026-09-25, R93, register §1.-584): eps_eff_bar, a CLASS-ONLY arm for class_bands.txt v3's SIGN rows.
    % AUSPAC's own LR2 object (lr_probe.m: AU_EFF_L +1 %, a PERMANENT level), which is FR-BDF wp736 §5.2.7's shock (a
    % permanent +1 % level of trend labour efficiency). No certified CSV and no production pin exist for it, so it is NOT
    % normalised: the size is AUSPAC's own +1 % (class_table_probe.m's eps_eff_bar branch), and the rows are sign-only.
    % 'class' mode only, so shock_defs() and shock_defs('equivalence') stay byte-identical.
    S(end+1) = add('eps_eff_bar', 'labour efficiency +1% PERMANENT (level)', '', true, 'level', ...
        {'AU_EFF_L'}, 'none', NaN, ...
        'AUSPAC''s own LR2 size (+0.01 on the log level, lr_probe.m); FR-BDF wp736 5.2.7 is the same object; sign-only rows, R93');
elseif ~isempty(mode) && ~any(strcmp(mode, {'equivalence', 'armC'}))
    error('shock_defs: unknown mode ''%s''', mode);
end
end
