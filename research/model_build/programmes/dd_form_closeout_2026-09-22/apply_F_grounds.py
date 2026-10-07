#!/usr/bin/env python3
"""apply_F_grounds.py -- Phase F row F.1 + the adjudication pass (close-out workflow C6, 2026-09-22; PROVISIONAL ruling R78).
Every ABSENT row whose ground was DEFERRED ('constructible, not built') gets a FINAL ground, or is built (apply_F_external.py).
DEFERRED stays in the vocabulary -- a future row may need it -- but coverage_pin.txt now ratchets its count at 0."""
import os, re, sys
R = os.path.abspath(sys.argv[1]) if len(sys.argv) > 1 else os.getcwd()
PIN = os.path.join(R, 'auspac/aux/coverage_map_pin.txt')
TAG = '[R78 2026-09-22, was DEFERRED] '
OOC_EULER = 'OUT-OF-CHARTER: ' + TAG + 'the real-rate Euler channel exists to carry alpha_c_r, which is 0 and LOAD-BEARING (CLAUDE.md closed item; bounding device B; workflow row F.7). '
OOC_REP = 'OUT-OF-CHARTER: ' + TAG + 'reporting-only in effect (read by no behavioural equation in production), SUBST at most if built, and no dd-form consumer -- no RDP table, forecast product or gate reads it. The recipe below is kept. '
GROUND = {
 'pv_r_lh_gap': OOC_EULER, 'dln_c_star_bar': OOC_EULER, 'dln_ih_star_bar': OOC_EULER,
 'ln_C_star':  'DESIGN: ' + TAG + 'an ll-form TREND LEVEL; the dd form has no such object -- the host\'s composite target carries the trend itself (gate G9). ',
 'ln_IH_star': 'DESIGN: ' + TAG + 'an ll-form TREND LEVEL; the dd form has no such object -- the host\'s composite target carries the trend itself (gate G9). ',
 'dln_wdr': 'DESIGN: ' + TAG + 'the auspac holds world demand as the exogenous LEVEL AU_WDR_L and the shock battery perturbs it directly (eps_wdr, a permanent level shift); a law on two shocks would be a second copy of an exogenous series. ',
 'ln_wdr':  'DESIGN: ' + TAG + 'the auspac holds world demand as the exogenous LEVEL AU_WDR_L and the shock battery perturbs it directly (eps_wdr, a permanent level shift); a law on two shocks would be a second copy of an exogenous series. ',
 'sup_rec_E': 'DESIGN: ' + TAG + 'the auspac has ONE GDP -- the expenditure-side level identity -- and since M1 (register 1.-510) sector output adds up to it EXACTLY through AU_Q_WEDGE; a term reconciling a supply-side GDP with an expenditure-side one has nothing to reconcile. ',
 'ln_Q_nonfarm': 'DESIGN: ' + TAG + 'since M1 the level is AU_YER - AU_Q_AG by subtraction of two levels the auspac carries; an equation would be a second copy. The GAP form AU_YHAT_NONFARM stays the PORT. ',
}
for n in ('ln_m_e_level', 'ln_m_e_eq', 'm_e_gap', 'dln_m_e'):
    GROUND[n] = 'DATA-BLOCKED: ' + TAG + 'no energy-import VOLUME series is in the repo -- data/abs_6457_mpi_fuels.csv is a PRICE index (register 1.-186(2)) [stated by this pin; ABS not searched again]. The energy import DEFLATOR AU_PI_M_E is carried. '
for n in ('pcost_nm_rel', 'dln_y_star_dw', 'ln_P', 'de_level', 'dln_x_res', 'dln_x_nonres', 'yhat_div', 'dln_prod_nf', 'ln_q_cst_rep', 'ln_q_gds_rep', 'ln_q_svc_rep', 'pi_au_trim'):
    GROUND[n] = OOC_REP
BUILT = {
 'ca_gap':  ('AU_CA_GAP',  'PORT',   'au_pac.mod:2945. ⭐ BUILT 2026-09-22 (Phase F; was ABSENT/DEFERRED): AU_TB_GAP - AU_INC_OUT_GAP, both built by N2.1. A SINK; residual-free; history by its own law (zero: both inputs are zero on history by ruling R36).'),
 'gni_gap': ('AU_GNI_GAP', 'PORT',   'au_pac.mod:2948. ⭐ BUILT 2026-09-22 (Phase F; was ABSENT/DEFERRED): 100*AU_Y_GAP + w_x_res*w_x*100*(AU_PCOM_L - au_pcom_norm) - AU_INC_OUT_GAP; the *100 bridge on the FRACTION-class output gap is visible. A SINK; residual-free.'),
 'tbn_gdp': ('AU_TBN_GDP', 'DDFORM', 'au_pac.mod:2923. ⭐ BUILT 2026-09-22 (Phase F; was ABSENT/DEFERRED): 100*(AU_SHE_X - AU_SHE_M), the EXACT nominal trade balance as a percent of nominal GDP from the M2 shares -- production\'s is the first-order share-weighted log form of the same ratio. A SINK.'),
}
out, seen = [], set()
for raw in open(PIN, encoding='utf-8'):
    if not raw.startswith('#') and '|' in raw:
        p = [x.strip() for x in raw.rstrip('\n').split('|')]
        if len(p) > 3 and p[2] == 'ABSENT' and p[3].startswith('DEFERRED:'):
            old = '|'.join(raw.rstrip('\n').split('|')[3:]).strip()[len('DEFERRED:'):].strip()
            if p[0] in BUILT:
                t, rel, note = BUILT[p[0]]; raw = '%s | %s | %s | %s\n' % (p[0], t, rel, note)
            else:
                assert p[0] in GROUND, 'no ground adjudicated for ' + p[0]
                raw = '%s |  | ABSENT | %s%s\n' % (p[0], GROUND[p[0]], old)
            seen.add(p[0])
    out.append(raw)
assert seen == set(GROUND) | set(BUILT), (set(GROUND) | set(BUILT)) ^ seen
open(PIN, 'w', encoding='utf-8').write(''.join(out)); print('re-grounded', len(seen), 'rows')
