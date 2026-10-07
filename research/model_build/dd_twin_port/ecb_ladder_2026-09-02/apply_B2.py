#!/usr/bin/env python3
"""apply_B2.py -- ROW B2 (register §1.-392): RE-POINT THE TWO LANDED PV LITERALS ONTO THE BELIEF STATES.

AU_PV_YH (consumption.mod, read by AU_HH_TARGET_LIVE; stage 8a / T16) and AU_PV_U (wages.mod, read by the wage
curve; row 4a-B3) carry production's pv_yh / pv_u_gap coefficients on eleven BELIEF slots, applied until now to
the auspac's LIVE states (row BS1, §1.-389). This re-points each belief slot onto its AU_BS_* state (row B1, §1.-390):
a pure NAME substitution -- every coefficient byte-identical, every bridge unchanged, because each AU_BS_* state
carries the belief core's class. The REALISED terms production itself reads stay live: yh_ratio_hat
(AU_YH_RATIO), dln_pcom (AU_DPCOM), pi_m (AU_PI_M).
Every edit is an exact string whose occurrence count is ASSERTED before anything is written. `--check` writes nothing.
"""
import os, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))))
BELIEF = ['AU_YHAT_NM', 'AU_U_GAP', 'AU_YHAT_DW_GAP', 'AU_QM_GAP', 'AU_YHAT_US', 'AU_YHAT_NMK_GAP', 'AU_G_GAP',
          'AU_I_GAP', 'AU_PI_GAP', 'AU_S_GAP_LAG', 'AU_S_GAP']
BS = lambda n: 'AU_BS_' + n[3:]

PV_YH_OLD = """  AU_PV_YH = +0.153374953520*AU_YH_RATIO(-1)
           + 0.047939909352*AU_YHAT_NM(-1)
           - 0.033395127595*(AU_U_GAP(-1)/100)
           + 0.022209168407*AU_YHAT_DW_GAP(-1)
           + 0.007222000817*AU_QM_GAP(-1)
           + 0.006295684247*(AU_YHAT_US(-1)/100)
           + 0.005754057174*AU_YHAT_NMK_GAP(-1)
           + 0.004584151597*AU_G_GAP(-1)
           - 0.001728858060*AU_I_GAP(-1)
           + 0.000202790341*AU_PI_GAP(-1)
           - 0.000246045400*(AU_S_GAP_LAG(-1)/100)
           + 0.000046643678*(AU_S_GAP(-1)/100)
           + 0.000001455582*(100*AU_DPCOM(-1));"""
PV_U_OLD = """  AU_PV_U = -0.002509161331*AU_G_GAP(-1)
          - 0.000009974103*(AU_S_GAP(-1)/100)
          + 0.000119938592*(AU_S_GAP_LAG(-1)/100)
          - 0.016875699368*AU_YHAT_NM(-1)
          - 0.000238230171*AU_QM_GAP(-1)
          - 0.000363464884*AU_YHAT_NMK_GAP(-1)
          - 0.000580137262*AU_YHAT_DW_GAP(-1)
          + 0.001151323567*AU_I_GAP(-1)
          - 0.000092105146*AU_PI_GAP(-1)
          + 0.063269927274*(AU_U_GAP(-1)/100)
          - 0.001616209902*(AU_YHAT_US(-1)/100)
          - 0.000002229259*(AU_PI_M(-1) - au_pi_ss)
          - 0.000000694578*(100*AU_DPCOM(-1));"""


def repoint(block):
    """AU_X(-1) -> AU_BS_X(-1) for the eleven belief slots only, asserting each is hit exactly once."""
    out = block
    for n in sorted(BELIEF, key=len, reverse=True):          # AU_S_GAP_LAG before AU_S_GAP
        tok = n + '(-1)'
        assert out.count(tok) >= 1, f'belief slot {n} absent'
        out = out.replace('*' + tok, '*' + BS(n) + '(-1)').replace('(' + tok, '(' + BS(n) + '(-1)')
    for n in BELIEF:
        assert out.count(BS(n) + '(-1)') == 1, f'{n}: re-pointed {out.count(BS(n) + "(-1)")} times'
        assert (n + '(-1)') not in out.replace(BS(n) + '(-1)', ''), f'{n}: a live read survives'
    return out


PV_YH_NEW = repoint(PV_YH_OLD)
PV_U_NEW = repoint(PV_U_OLD)

YH_NOTE_OLD = """  // ⛔ THE STATES READ ARE LIVE, NOT BELIEF -- INHERITED, NOT INTRODUCED. Production's pv_yh
  // reads the insulated b_* states; the auspac's joint model carries none (Design II keeps the
  // core mint-only, Check C NC4). So this equation reads the auspac's LIVE states of the same
  // name -- which is EXACTLY what the collapse it replaces already did (au_c_tw_*_live multiply
  // live joint states). The port inherits the substitution rather than creating it, and it is
  // why coverage_map_pin.txt adjudicates this row PARTIAL and COVERAGE does NOT move."""
YH_NOTE_NEW = """  // [superseded 2026-09-11, ROW B2 §1.-392] "THE STATES READ ARE LIVE, NOT BELIEF -- INHERITED, NOT
  // INTRODUCED": true from T16 until row B1 (§1.-390) put production's insulated belief VAR into the
  // joint model as AU_BS_*. ⭐⭐⭐ ROW B2: the eleven BELIEF slots now read those states, slot for slot,
  // every coefficient and bridge byte-identical; the three REALISED terms production itself reads
  // (yh_ratio_hat -> AU_YH_RATIO, dln_pcom -> AU_DPCOM; pi_m unwritten as above) stay live. The
  // realised-for-belief substitution row BS1 (§1.-389) found here is REMOVED, not worked around."""
U_NOTE_OLD = """  // THE LIVE-VS-BELIEF SUBSTITUTION IS INHERITED, NOT INTRODUCED -- exactly what AU_PV_YH
  // already does (consumption.mod:639-644): production's pv_u_gap reads the insulated b_*
  // shadows; the auspac carries none (Design II, Check C NC4), so AU_PV_U reads the auspac's
  // LIVE states of the same name."""
U_NOTE_NEW = """  // [superseded 2026-09-11, ROW B2 §1.-392] "THE LIVE-VS-BELIEF SUBSTITUTION IS INHERITED, NOT
  // INTRODUCED ... AU_PV_U reads the auspac's LIVE states of the same name": true until row B1
  // (§1.-390). ⭐⭐⭐ ROW B2: the eleven BELIEF slots read production's insulated belief states AU_BS_*
  // (cherrypicked from consumption.mod), slot for slot, coefficients and bridges byte-identical; the
  // REALISED pi_m (AU_PI_M) and dln_pcom (AU_DPCOM) terms production itself reads stay live."""
WAGES_DECL_OLD = """AU_U_GAP
AU_G_GAP
AU_S_GAP
AU_S_GAP_LAG
AU_YHAT_NM
AU_QM_GAP
AU_YHAT_NMK_GAP
AU_YHAT_DW_GAP
AU_I_GAP
AU_PI_GAP
AU_YHAT_US
AU_PI_M"""
WAGES_DECL_NEW = """// ⭐ ROW B2 (§1.-392): AU_PV_U's eleven belief slots read the AU_BS_* belief states (endogenous in the joint
// model, cherrypicked from consumption.mod) -- varexo HERE, the established cross-block idiom. The eleven live
// names they replace are read by no other equation of this block, so they leave the declaration with them.
AU_BS_U_GAP
AU_BS_G_GAP
AU_BS_S_GAP
AU_BS_S_GAP_LAG
AU_BS_YHAT_NM
AU_BS_QM_GAP
AU_BS_YHAT_NMK_GAP
AU_BS_YHAT_DW_GAP
AU_BS_I_GAP
AU_BS_PI_GAP
AU_BS_YHAT_US
AU_PI_M"""

C_HIST_OLD = """            'b_yhat_nm',     'AU_YHAT_NM',      1      ; ...
            'b_u_gap',       'AU_U_GAP',        1/100  ; ...   % auspac PERCENT / prod FRACTION
            'b_yhat_dw_gap', 'AU_YHAT_DW_GAP',  1      ; ...
            'b_q_m_gap',     'AU_QM_GAP',       1      ; ...
            'b_yhat_us',     'AU_YHAT_US',      1/100  ; ...   % auspac PERCENT / prod FRACTION
            'b_yhat_nmk_gap','AU_YHAT_NMK_GAP', 1      ; ...
            'b_g_gap',       'AU_G_GAP',        1      ; ...
            'b_i_gap',       'AU_I_GAP',        1      ; ...
            'b_pi_au_gap',   'AU_PI_GAP',       1      ; ...
            'b_s_gap_lag',   'AU_S_GAP_LAG',    1/100  ; ...   % auspac PERCENT / prod FRACTION
            'b_s_gap',       'AU_S_GAP',        1/100  ; ...   % auspac PERCENT / prod FRACTION"""
C_HIST_NEW = """            'b_yhat_nm',     'AU_BS_YHAT_NM',      1      ; ...   % ROW B2: the eleven b_* slots read AU_BS_*
            'b_u_gap',       'AU_BS_U_GAP',        1/100  ; ...   % auspac PERCENT / prod FRACTION
            'b_yhat_dw_gap', 'AU_BS_YHAT_DW_GAP',  1      ; ...
            'b_q_m_gap',     'AU_BS_QM_GAP',       1      ; ...
            'b_yhat_us',     'AU_BS_YHAT_US',      1/100  ; ...   % auspac PERCENT / prod FRACTION
            'b_yhat_nmk_gap','AU_BS_YHAT_NMK_GAP', 1      ; ...
            'b_g_gap',       'AU_BS_G_GAP',        1      ; ...
            'b_i_gap',       'AU_BS_I_GAP',        1      ; ...
            'b_pi_au_gap',   'AU_BS_PI_GAP',       1      ; ...
            'b_s_gap_lag',   'AU_BS_S_GAP_LAG',    1/100  ; ...   % auspac PERCENT / prod FRACTION
            'b_s_gap',       'AU_BS_S_GAP',        1/100  ; ...   % auspac PERCENT / prod FRACTION"""
C_EARLY_OLD = "pv_data = zeros(size(dbase.AU_YH_RATIO.data));"
C_EARLY_NEW = """% ---- ⭐⭐⭐ ROW B2 (register §1.-392): the AU_BS_* HISTORIES, set HERE because AU_PV_YH's history (next
% lines) now reads them. ZERO -- the certificate's own construction: production's certified IRFs are
% state-space recursions from zero (make_shock_csvs.m:94-96, every b_* at its SS 0), and the auspac's scored
% objects are IRF DIFFERENCES, so a belief history enters only through the baseline's nonlinearity; ROW B2's
% dry-run probe measured that sensitivity (ROW_B2.md). calibrateresiduals then solves each res_bs_* so the
% states stay on their zero history, and the forward baseline zeroes every res_*.
bs_names = belief_state_arrival('', 'belief_state_decl.inc');   % names only, from the DECLARATION file
for k = 1:numel(bs_names)
    assert(~ismember(bs_names{k}, dbase.name), 'ROW B2: %s already has a dbase series', bs_names{k});
    dbase.(bs_names{k}) = dseries(zeros(dbase.nobs, 1), dbase.dates(1), bs_names{k});
end
fprintf('ROW B2: %d AU_BS_* histories set to ZERO on dbase (%s..%s), before AU_PV_YH''s history reads them\\n', ...
        numel(bs_names), char(dbase.dates(1)), char(dbase.dates(end)));
pv_data = zeros(size(dbase.AU_YH_RATIO.data));"""
C_LATE_OLD = """% HISTORIES: ZERO. A new endogenous state needs a dbase series or auspac_baseline's inversion aborts.
% ⚠ ZERO IS ACCEPTABLE AT B1 ONLY BECAUSE NOTHING READS THESE STATES: calibrateresiduals then solves each
% res_bs_* so the state stays on its zero history, and the forward baseline zeroes every res_*. Production's
% b_* are unobserved; its certified IRFs are deviations from a steady state where every b_* = 0
% (au_pac.mod:3899-3901). What history a READING row needs is its own question (B1b/B2), not this row's.
for k = 1:numel(bs_names)
    assert(~ismember(bs_names{k}, dbase.name), 'ROW B1: %s already has a dbase series', bs_names{k});
    dbase.(bs_names{k}) = dseries(zeros(dbase.nobs, 1), dbase.dates(1), bs_names{k});
end
fprintf('ROW B1: %d AU_BS_* histories set to ZERO on dbase (%s..%s) -- read by nothing at B1\\n', ...
        numel(bs_names), char(dbase.dates(1)), char(dbase.dates(end)));
"""
C_LATE_NEW = """% [superseded 2026-09-11, ROW B2] the AU_BS_* zero histories were set HERE at B1, when nothing read them; ROW B2
% moved them ABOVE AU_PV_YH's history, which now reads them. The arrival assert above stays here (post-cherrypick).
"""
ARR_OLD = """assert(numel(names) == 12, 'belief_state_arrival: expected 12 AU_BS_* declarations in %s, found %d', ...
       declfile, numel(names));"""
ARR_NEW = """assert(numel(names) == 12, 'belief_state_arrival: expected 12 AU_BS_* declarations in %s, found %d', ...
       declfile, numel(names));
if isempty(incdir), return; end   % ROW B2: names only (consumption.m sets the histories before cherrypick)"""
W_MAP_OLD = """    {'AU_G_GAP','AU_S_GAP','AU_S_GAP_LAG','AU_YHAT_NM','AU_QM_GAP','AU_YHAT_NMK_GAP','AU_YHAT_DW_GAP', ...
     'AU_I_GAP','AU_PI_GAP','AU_U_GAP','AU_YHAT_US','AU_PI_M','AU_DPCOM'});
r4b3_bridgemap = containers.Map( ...
    {'AU_G_GAP','AU_S_GAP','AU_S_GAP_LAG','AU_YHAT_NM','AU_QM_GAP','AU_YHAT_NMK_GAP','AU_YHAT_DW_GAP', ...
     'AU_I_GAP','AU_PI_GAP','AU_U_GAP','AU_YHAT_US','AU_PI_M','AU_DPCOM'}, ..."""
W_MAP_NEW = """    {'AU_BS_G_GAP','AU_BS_S_GAP','AU_BS_S_GAP_LAG','AU_BS_YHAT_NM','AU_BS_QM_GAP','AU_BS_YHAT_NMK_GAP','AU_BS_YHAT_DW_GAP', ...
     'AU_BS_I_GAP','AU_BS_PI_GAP','AU_BS_U_GAP','AU_BS_YHAT_US','AU_PI_M','AU_DPCOM'});   % ROW B2: belief slots -> AU_BS_*
r4b3_bridgemap = containers.Map( ...
    {'AU_BS_G_GAP','AU_BS_S_GAP','AU_BS_S_GAP_LAG','AU_BS_YHAT_NM','AU_BS_QM_GAP','AU_BS_YHAT_NMK_GAP','AU_BS_YHAT_DW_GAP', ...
     'AU_BS_I_GAP','AU_BS_PI_GAP','AU_BS_U_GAP','AU_BS_YHAT_US','AU_PI_M','AU_DPCOM'}, ..."""
W_C7_OLD = """r4b3_c7_bridges = [~isempty(strfind(r4b3_eqtxt, 'AU_S_GAP(-1)/100')), ~isempty(strfind(r4b3_eqtxt, 'AU_S_GAP_LAG(-1)/100')), ...
                   ~isempty(strfind(r4b3_eqtxt, 'AU_U_GAP(-1)/100')), ~isempty(strfind(r4b3_eqtxt, 'AU_YHAT_US(-1)/100')), ..."""
W_C7_NEW = """r4b3_c7_bridges = [~isempty(strfind(r4b3_eqtxt, 'AU_BS_S_GAP(-1)/100')), ~isempty(strfind(r4b3_eqtxt, 'AU_BS_S_GAP_LAG(-1)/100')), ...
                   ~isempty(strfind(r4b3_eqtxt, 'AU_BS_U_GAP(-1)/100')), ~isempty(strfind(r4b3_eqtxt, 'AU_BS_YHAT_US(-1)/100')), ...   % ROW B2"""

EDITS = [
    ('auspac/blocks/consumption.mod', YH_NOTE_OLD, YH_NOTE_NEW),
    ('auspac/blocks/consumption.mod', PV_YH_OLD, PV_YH_NEW),
    ('auspac/blocks/wages.mod', U_NOTE_OLD, U_NOTE_NEW),
    ('auspac/blocks/wages.mod', PV_U_OLD, PV_U_NEW),
    ('auspac/blocks/wages.mod', WAGES_DECL_OLD, WAGES_DECL_NEW),
    ('auspac/blocks/consumption.m', C_HIST_OLD, C_HIST_NEW),
    ('auspac/blocks/consumption.m', C_EARLY_OLD, C_EARLY_NEW),
    ('auspac/blocks/consumption.m', C_LATE_OLD, C_LATE_NEW),
    ('auspac/blocks/belief_state_arrival.m', ARR_OLD, ARR_NEW),
    ('auspac/blocks/wages.m', W_MAP_OLD, W_MAP_NEW),
    ('auspac/blocks/wages.m', W_C7_OLD, W_C7_NEW),
]


def main():
    check = '--check' in sys.argv
    txt = {}
    for f, old, new in EDITS:
        t = txt.setdefault(f, open(os.path.join(ROOT, f)).read())
        c = t.count(old)
        assert c == 1, f'{f}: anchor occurs {c} time(s), expected 1: {old[:80]!r}'
        assert new not in t, f'{f}: replacement already present'
    print(f'apply_B2: {len(EDITS)} anchors asserted in {len(txt)} files')
    print('  AU_PV_YH re-pointed:\n' + PV_YH_NEW)
    print('  AU_PV_U re-pointed:\n' + PV_U_NEW)
    if check:
        return 0
    for f, old, new in EDITS:
        txt[f] = txt[f].replace(old, new)
    for f, t in txt.items():
        open(os.path.join(ROOT, f), 'w').write(t)
    print('apply_B2: applied')
    return 0


if __name__ == '__main__':
    sys.exit(main())
