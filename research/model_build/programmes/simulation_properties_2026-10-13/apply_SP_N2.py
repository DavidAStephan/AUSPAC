#!/usr/bin/env python3
"""apply_SP_N2.py -- ROW SP.N2 (R351/R352, register §1.-1042/-1043; PREREG_SP_NK.md; SCOPE_SP_N2_BELIEF_STATES.md candidate B; doctrine R272): the 12 insulated belief states AU_BS_* get a DATA history instead of ZERO (ROW B2, R31).
Each belief state = the dbase history of the live gap it is a belief about (the 9-pair map b2_history_probe.m:27-28 used): YHAT_NM, S_GAP, QM_GAP, YHAT_NMK_GAP, YHAT_DW_GAP, I_GAP, PI_GAP, U_GAP, YHAT_US; the two lag states are
EXACT lags (AU_BS_S_GAP_LAG(t) = AU_BS_S_GAP(t-1), AU_BS_I_GAP_LAG likewise); AU_BS_G_GAP STAYS ZERO (its counterpart AU_G_GAP is the frozen state, M5/CLOSED, frozen_states_pin.txt:34 -- not reopened). The NaN pattern is kept
(never filled). The companion is untouched: no equation, coefficient, bridge, read or declaration changes (the closed item "the insulated belief VAR"); calibrateresiduals solves res_bs_* (= data minus law, the companion's
innovations on data) and the forward baseline zeroes every res_*. Edits (behind AUSPAC_N2_BS, default ON; '0' = the zero fill = control C0):
  * blocks/consumption.m : the ROW B2 zero fill becomes the counterpart map (class asserted against belief_state_decl.inc's class column and a sd plausibility band per class), P1 (isequaln pairs, exact lags, G zero), and P1c
                           (the AU_PV_YH history's NaN pattern equals the zero-state pattern -- first-finite dates unchanged). The superseded ROW B2 comment is kept and restated.
  * blocks/financial.m   : P1 again on the FINAL dbase (7c-ii, before the AU_PV_I / AU_PV_I_UIP histories read it -- a later writer of a counterpart would make the copy stale); the stale prose at the C3 floors of ROW 3.1/8.2 (:417),
                           of ROW 3.2 (:534-537) and ROW 3.2b (:609) restated (`[superseded]`), nothing deleted. The asserted bands (1e-4, 3) and (1e-4, 6) are unchanged: Tier 0 sd(AU_PV_I) 0.055 -> 0.157, sd(AU_PV_I_UIP) 0.059 -> 0.213.
No declaration / equation / cherrypick change (no new equation, no new parameter, no new varexo). model/consumption_joint.mod should be BYTE-IDENTICAL for this row alone (P2). Independent of SP.N1/SP.KS anchors (consumption.m and
financial.m are edited by none of them); N1 changes the dbase QM/NMK/DW gap histories, and this row maps those beliefs BY NAME so they follow automatically (the scope's risk 4). ORDER of application: N2, N1, KS.
Usage: apply_SP_N2.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_N2: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
CM, FN = 'blocks/consumption.m', 'blocks/financial.m'
for rel in (CM, FN): assert 'ROW SP.N2' not in (root / rel).read_text(encoding='utf-8'), 'apply_SP_N2: sentinel present in ' + rel

MAP = r"""n2_map = {'AU_BS_YHAT_NM',       'AU_YHAT_NM',       'fraction'; ...
          'AU_BS_S_GAP',         'AU_S_GAP',         'percent'; ...
          'AU_BS_QM_GAP',        'AU_QM_GAP',        'fraction'; ...
          'AU_BS_YHAT_NMK_GAP',  'AU_YHAT_NMK_GAP',  'fraction'; ...
          'AU_BS_YHAT_DW_GAP',   'AU_YHAT_DW_GAP',   'fraction'; ...
          'AU_BS_I_GAP',         'AU_I_GAP',         'percent'; ...
          'AU_BS_PI_GAP',        'AU_PI_GAP',        'percent'; ...
          'AU_BS_U_GAP',         'AU_U_GAP',         'percent'; ...
          'AU_BS_YHAT_US',       'AU_YHAT_US',       'percent'};   % belief state, live counterpart, declared unit class (belief_state_decl.inc's class column)
"""

# ---------------- consumption.m : the histories ----------------
rep(CM, r"""bs_names = belief_state_arrival('', 'belief_state_decl.inc');   % names only, from the DECLARATION file
for k = 1:numel(bs_names)
    assert(~ismember(bs_names{k}, dbase.name), 'ROW B2: %s already has a dbase series', bs_names{k});
    dbase.(bs_names{k}) = dseries(zeros(dbase.nobs, 1), dbase.dates(1), bs_names{k});
end
fprintf('ROW B2: %d AU_BS_* histories set to ZERO on dbase (%s..%s), before AU_PV_YH''s history reads them\n', ...
        numel(bs_names), char(dbase.dates(1)), char(dbase.dates(end)));
""", r"""% ⭐⭐⭐ ROW SP.N2 (R351/R352, register §1.-1042/-1043; PREREG_SP_NK.md; SCOPE_SP_N2_BELIEF_STATES.md candidate B; doctrine R272 -- HISTORY = ACTUAL DATA): THE BELIEF STATES' HISTORY IS THE DATA HISTORY OF THE GAP EACH IS A BELIEF
% ABOUT. [superseded 2026-10-27, row SP.N2] the ZERO paragraph above (R31/R34: a certificate-style start, the scored legs being IRF DIFFERENCES; it never considered the LAUNCH, where AU_BS_*(launch) enters the Q1 PV literals and
% decays by the companion). Insulation is a property of the FORWARD law (what the companion reads), and the history does not touch it: no equation, coefficient, bridge or read of the companion changes (P2: the generated
% belief_state_*.inc and the joint's AU_BS_*/AU_PV_* lines are byte-identical). The 9 counterparts are the live gaps below (the b2_history_probe.m:27-28 map); the two lag states are exact lags; AU_BS_G_GAP STAYS ZERO -- its
% counterpart AU_G_GAP is the frozen state (M5/CLOSED, auspac/aux/frozen_states_pin.txt), which this row does not reopen. The NaN pattern is kept (never filled). calibrateresiduals then solves res_bs_* = state minus law
% (the companion's innovations on data) and the forward baseline zeroes every res_*. AUSPAC_N2_BS=0 keeps the ZERO fill (control C0: AU_PV_YH/I/I_UIP equal the record, Tier 0 2.8e-17).
n2_on = ~strcmp(getenv('AUSPAC_N2_BS'), '0');
""" + MAP + r"""bs_names = belief_state_arrival('', 'belief_state_decl.inc');   % names only, from the DECLARATION file
n2_h = struct();
for k = 1:numel(bs_names)
    assert(~ismember(bs_names{k}, dbase.name), 'ROW B2: %s already has a dbase series', bs_names{k});
    n2_h.(bs_names{k}) = zeros(dbase.nobs, 1);
end
if n2_on
    n2_decl = fileread('belief_state_decl.inc');
    assert(all(ismember(n2_map(:,1), bs_names)), 'ROW SP.N2: a mapped belief state is not one of the 12 declared AU_BS_* names');
    for k = 1:size(n2_map, 1)
        n2_b = n2_map{k,1}; n2_c = n2_map{k,2}; n2_u = n2_map{k,3};
        assert(ismember(n2_c, dbase.name), 'ROW SP.N2: the live counterpart %s of %s is not on the dbase', n2_c, n2_b);
        n2_t = regexp(n2_decl, ['(?m)^' n2_b '\s*//\s*\S+\s+(\w+)'], 'tokens', 'once');
        assert(~isempty(n2_t) && strcmp(n2_t{1}, n2_u), 'ROW SP.N2: %s is declared class %s in belief_state_decl.inc, the map says %s', n2_b, strjoin(n2_t, ''), n2_u);
        n2_x = dbase.(n2_c).data; n2_s = std(n2_x(isfinite(n2_x)));
        % the unit-class guard (a 100x bridge error is the seam that bites): a FRACTION gap is log points (sd of order 0.001-0.05), a PERCENT gap is of order 0.1-20
        if strcmp(n2_u, 'fraction'), assert(n2_s > 1e-4 && n2_s < 0.1, 'ROW SP.N2: %s (fraction) has sd %.6f -- a unit-class error?', n2_c, n2_s);
        else,                        assert(n2_s > 0.05 && n2_s < 100, 'ROW SP.N2: %s (percent) has sd %.6f -- a unit-class error?', n2_c, n2_s); end
        n2_h.(n2_b) = n2_x;
    end
    n2_h.AU_BS_S_GAP_LAG = [NaN; n2_h.AU_BS_S_GAP(1:end-1)];
    n2_h.AU_BS_I_GAP_LAG = [NaN; n2_h.AU_BS_I_GAP(1:end-1)];
end
for k = 1:numel(bs_names)
    dbase.(bs_names{k}) = dseries(n2_h.(bs_names{k}), dbase.dates(1), bs_names{k});
end
if n2_on
    % ⭐ CONTROL SP.N2-P1 (offline mirror: tools/sp_n2_tier0.py variant B; re-run on the FINAL dbase in financial.m): the nine states are EXACTLY their counterparts (isequaln), the lags exact, G zero.
    for k = 1:size(n2_map, 1)
        assert(isequaln(dbase.(n2_map{k,1}).data, dbase.(n2_map{k,2}).data), 'ROW SP.N2 (P1): %s is not identical to %s', n2_map{k,1}, n2_map{k,2});
    end
    assert(isequaln(dbase.AU_BS_S_GAP_LAG.data, [NaN; dbase.AU_BS_S_GAP.data(1:end-1)]) && isequaln(dbase.AU_BS_I_GAP_LAG.data, [NaN; dbase.AU_BS_I_GAP.data(1:end-1)]), 'ROW SP.N2 (P1): a lag state is not the exact lag');
    assert(~any(dbase.AU_BS_G_GAP.data), 'ROW SP.N2 (P1): AU_BS_G_GAP is not zero (M5/CLOSED freeze)');
    n2_la = find(isfinite(dbase.AU_BS_U_GAP.data), 1, 'last');
    fprintf('ROW SP.N2: %d AU_BS_* histories = their live counterparts'' dbase histories, 2 exact lags, AU_BS_G_GAP zero (M5/CLOSED) (%s..%s); launch %s: YHAT_NM %+.5f S_GAP %+.3f I_GAP %+.4f PI_GAP %+.4f U_GAP %+.4f YHAT_US %+.4f QM %+.5f NMK %+.5f DW %+.5f -- before AU_PV_YH''s history reads them\n', ...
            numel(bs_names), char(dbase.dates(1)), char(dbase.dates(end)), char(dbase.dates(n2_la)), dbase.AU_BS_YHAT_NM.data(n2_la), dbase.AU_BS_S_GAP.data(n2_la), dbase.AU_BS_I_GAP.data(n2_la), dbase.AU_BS_PI_GAP.data(n2_la), ...
            dbase.AU_BS_U_GAP.data(n2_la), dbase.AU_BS_YHAT_US.data(n2_la), dbase.AU_BS_QM_GAP.data(n2_la), dbase.AU_BS_YHAT_NMK_GAP.data(n2_la), dbase.AU_BS_YHAT_DW_GAP.data(n2_la));
else
    fprintf('ROW B2: %d AU_BS_* histories set to ZERO on dbase (%s..%s), before AU_PV_YH''s history reads them (AUSPAC_N2_BS=0)\n', ...
            numel(bs_names), char(dbase.dates(1)), char(dbase.dates(end)));
end
""")

# P1c: the PV history's NaN pattern equals the zero-state pattern
rep(CM, "dbase.AU_PV_YH = dseries(pv_data, dbase.dates(1), 'AU_PV_YH');\n",
r"""dbase.AU_PV_YH = dseries(pv_data, dbase.dates(1), 'AU_PV_YH');
% ⭐ CONTROL SP.N2-P1c (R352): the belief histories change VALUES, never the history's SUPPORT -- the AU_PV_YH NaN pattern (first-finite date, no filling) equals the pattern the zero belief states give.
n2_pv0 = zeros(size(dbase.AU_YH_RATIO.data));
for k = 1:size(pv_hist,1)
    kk = strcmp(pv_written(:,1), pv_hist{k,1}); xk = dbase.(pv_hist{k,2}).data;
    if strncmp(pv_hist{k,2}, 'AU_BS_', 6), xk = zeros(size(xk)); end
    n2_pv0 = n2_pv0 + pv_written{kk,2} * pv_hist{k,3} * [NaN; xk(1:end-1)];
end
assert(isequal(isfinite(n2_pv0), isfinite(pv_data)), 'ROW SP.N2 (P1c): the AU_PV_YH NaN pattern differs from the zero-belief pattern -- a belief counterpart is NaN where the record was finite');
fprintf('consumption ROW SP.N2 (P1c): AU_PV_YH finite from %s, %d finite quarters, same support as the zero-belief history\n', char(dbase.dates(find(isfinite(pv_data), 1))), nnz(isfinite(pv_data)));
""")

# ---------------- financial.m : P1 on the final dbase ----------------
rep(FN, "% ⭑⭑⭑ LADDER ROW 3.1 (2026-09-04, PREREG_3_1_AU_PV_I.md): AU_PV_I, production's belief-companion\n",
r"""% ⭐ CONTROL SP.N2-P1 on the FINAL dbase (R352, register §1.-1043; PREREG_SP_NK.md): consumption.m (step 3) copied each live gap into its belief state; any block that ran between (policy, supply, mining, business_inv,
% employment, prices, fiscal_cit_history) must NOT have rewritten a counterpart, or the copy is stale and AU_PV_I / AU_PV_I_UIP below would be built from beliefs that no longer describe the data. Asserted here, before they read it.
% AUSPAC_N2_BS=0 asserts instead that every belief state is still ZERO (the record).
n2f_on = ~strcmp(getenv('AUSPAC_N2_BS'), '0');
n2f_map = {'AU_BS_YHAT_NM','AU_YHAT_NM'; 'AU_BS_S_GAP','AU_S_GAP'; 'AU_BS_QM_GAP','AU_QM_GAP'; 'AU_BS_YHAT_NMK_GAP','AU_YHAT_NMK_GAP'; 'AU_BS_YHAT_DW_GAP','AU_YHAT_DW_GAP'; ...
           'AU_BS_I_GAP','AU_I_GAP'; 'AU_BS_PI_GAP','AU_PI_GAP'; 'AU_BS_U_GAP','AU_U_GAP'; 'AU_BS_YHAT_US','AU_YHAT_US'};
if n2f_on
    for n2f_k = 1:size(n2f_map, 1)
        assert(isequaln(dbase.(n2f_map{n2f_k,1}).data, dbase.(n2f_map{n2f_k,2}).data), 'financial ROW SP.N2 (P1, final dbase): %s no longer equals its counterpart %s -- a later block rewrote it', n2f_map{n2f_k,1}, n2f_map{n2f_k,2});
    end
    assert(isequaln(dbase.AU_BS_S_GAP_LAG.data, [NaN; dbase.AU_BS_S_GAP.data(1:end-1)]) && isequaln(dbase.AU_BS_I_GAP_LAG.data, [NaN; dbase.AU_BS_I_GAP.data(1:end-1)]), 'financial ROW SP.N2 (P1, final dbase): a lag state is not the exact lag');
    assert(~any(dbase.AU_BS_G_GAP.data), 'financial ROW SP.N2 (P1, final dbase): AU_BS_G_GAP is not zero');
    fprintf('financial ROW SP.N2 (P1, final dbase): the nine belief states equal their live counterparts, the lags are exact, AU_BS_G_GAP is zero\n');
else
    for n2f_k = 1:size(n2f_map, 1), assert(~any(dbase.(n2f_map{n2f_k,1}).data), 'financial ROW SP.N2 (C0): %s is not zero', n2f_map{n2f_k,1}); end
end
% ⭑⭑⭑ LADDER ROW 3.1 (2026-09-04, PREREG_3_1_AU_PV_I.md): AU_PV_I, production's belief-companion
""")

# ---------------- financial.m : stale prose restated ----------------
rep(FN, "% CEILING (3, the 100x-bridge guard) is UNCHANGED, and that is the leg that tests the unit class.\n",
r"""% CEILING (3, the 100x-bridge guard) is UNCHANGED, and that is the leg that tests the unit class.
% [superseded 2026-10-27, row SP.N2 (R352, register §1.-1043)] "the eleven AU_BS_* histories are ZERO (R31/row B2), so only AU_IBAR, AU_PI_M and AU_DPCOM carry history": ten of the eleven belief states now carry the DATA
% history of the live gap they are beliefs about (consumption.m, ROW SP.N2; AU_BS_G_GAP alone stays zero, M5/CLOSED), so sd(AU_PV_I) is 0.055 -> 0.157 on the record sample (Tier 0), far inside this band. The floor and the ceiling are unchanged
% and still test what they were written to test (a dead literal below, a 100x bridge error above).
""")
rep(FN, "% construction) and the realised foreign/price terms -- ROW 3.2b --\n",
r"""% construction) and the realised foreign/price terms -- ROW 3.2b --
% [superseded 2026-10-27, row SP.N2 (R352)] "(ZERO, row B2's construction)": the AU_BS_* histories are now the live gaps' data histories, AU_BS_G_GAP alone zero (consumption.m, ROW SP.N2); the literal is still built by ITS OWN LAW on them.
""")
rep(FN, "% scale (printed next line); the CEILING (6, the 100x-bridge guard) is unchanged.\n",
r"""% scale (printed next line); the CEILING (6, the 100x-bridge guard) is unchanged.
% [superseded 2026-10-27, row SP.N2 (R352)] "the eleven belief histories are ZERO (row B2), so only the contemporaneous US gap, AU_PI_US_GAP, AU_PI_M and AU_DPCOM carry history": the belief histories are now data (G alone zero), sd(AU_PV_I_UIP) is
% 0.059 -> 0.213 on the record sample (Tier 0); the band (1e-4, 6) is unchanged.
""")
if DRY: print('apply_SP_N2: DRY -- all anchors found once; %s' % ', '.join(sorted(E)))
else:
    for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_N2: edited', root / rel)
