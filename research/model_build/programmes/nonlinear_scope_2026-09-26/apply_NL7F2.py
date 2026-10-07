#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""apply_NL7F2.py -- ROW NL7-F2, the hygiene row: mark STALE "UNWIRED"/"nothing reads" prose as
[superseded] in place (never delete, never reword the surviving claim -- restate and append,
exactly as CLAUDE.md's convention requires), and fix one stale REPORT LABEL
(employment.m:266 said "on AU_Y_GAP"; employment.mod:326 reads AU_YHAT_NM_DEM).

Every anchor below is asserted to occur EXACTLY ONCE (sub() below). Edits are COMMENTS and
report/print strings only -- no code, no assert CONDITION is touched (an assert MESSAGE string
is touched twice, mining.m and prices.m, both because the message itself carries the stale
phrase, per the row's own rule). DRY RUN by default; --apply to write. --root <path> retargets
the whole edit set at a clone (e.g. a scratch rsync of auspac/) instead of the real tree --
apply scripts write where their path points, so the real tree is untouched unless --root names it.

Sentinel: this script refuses to run a second time against the same tree -- every edited file
would already carry the literal token 'NL7-F2' this run stamps into its FIRST anchor, so a
second run's SENTINEL check aborts before any anchor is touched.

Each site was individually re-verified against the compiled joint model, auspac/model/
consumption_joint.mod (via check_auspac_claims.py's own parse_joint()/readers_of()), NOT assumed
from the inventory that named it -- one inventory site (consumption.mod:75) was found still
TRUE and SCOPED on re-check and is skipped; see the apply's own report for the reasoning.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
APPLY = '--apply' in sys.argv
ROOT_ARG = None
for i, a in enumerate(sys.argv):
    if a == '--root' and i + 1 < len(sys.argv):
        ROOT_ARG = sys.argv[i + 1]

if ROOT_ARG:
    REPO = os.path.abspath(ROOT_ARG)
else:
    REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))

B = os.path.join(REPO, 'auspac', 'blocks')
MINING_MOD  = os.path.join(B, 'mining.mod')
MINING_M    = os.path.join(B, 'mining.m')
SUPPLY_MOD  = os.path.join(B, 'supply.mod')
SUPPLY_M    = os.path.join(B, 'supply.m')
DWELLING_MOD = os.path.join(B, 'dwelling.mod')
DWELLING_M   = os.path.join(B, 'dwelling.m')
CONSUMPTION_MOD = os.path.join(B, 'consumption.mod')
PRICES_MOD  = os.path.join(B, 'prices.mod')
PRICES_M    = os.path.join(B, 'prices.m')
FISCAL_MOD  = os.path.join(B, 'fiscal.mod')
FISCAL_M    = os.path.join(B, 'fiscal.m')
FINANCIAL_M = os.path.join(B, 'financial.m')
EMPLOYMENT_M = os.path.join(B, 'employment.m')

FILES = [MINING_MOD, MINING_M, SUPPLY_MOD, SUPPLY_M, DWELLING_MOD, DWELLING_M,
         CONSUMPTION_MOD, PRICES_MOD, PRICES_M, FISCAL_MOD, FISCAL_M, FINANCIAL_M,
         EMPLOYMENT_M]

DATE = '2026-09-27'


ANCHOR_COUNT = [0]


def sub(s, old, new, path):
    n = s.count(old)
    assert n == 1, 'anchor found %d times in %s, expected exactly once: %r' % (n, path, old[:100])
    ANCHOR_COUNT[0] += 1
    return s.replace(old, new)


# ---- SENTINEL: refuse a second run ---------------------------------------------------------
for p in FILES:
    if not os.path.isfile(p):
        sys.exit('apply_NL7F2: missing file %s -- wrong --root?' % p)
    if 'NL7-F2' in open(p, encoding='utf-8').read():
        sys.exit('apply_NL7F2: SENTINEL -- %s already carries NL7-F2. Refusing a second run.' % p)

texts = {p: open(p, encoding='utf-8').read() for p in FILES}

# ================================================================================================
# mining.mod / mining.m -- AU_KM_L (read by AU_NLEAF_M, supply.mod:694) and the three foreign
# price levels AU_P_OIL_USD_L / AU_P_FUEL_USD_L / AU_PCM_F_L (read by AU_P_OIL_AUD_L /
# AU_P_FUEL_AUD_L / AU_PCM_AUD_L, prices.mod). Every "UNWIRED" claim below was scoped to
# mining.mod ONLY -- the structural CONTROLs it backs (8b-C2, B1-C2) still correctly assert "no
# reader IN THIS FILE" and are UNCHANGED; only the surrounding prose overclaimed globally.
# ================================================================================================
mining_mod = texts[MINING_MOD]
mining_mod = sub(mining_mod,
"  // ⛔ PORTED UNWIRED: production's reader is ln_QN_m (:2462), which is still UNADJUDICATED and\n",
"  // ⛔ PORTED UNWIRED: production's reader is ln_QN_m (:2462), which is still UNADJUDICATED and "
"[superseded] NL7-F2 2026-09-27: AU_KM_L IS now read in the joint model, cross-block, by AU_NLEAF_M "
"(supply.mod:694) -- ln_QN_m itself remains unadjudicated, so\n", MINING_MOD)
texts[MINING_MOD] = mining_mod

mining_m = texts[MINING_M]
mining_m = sub(mining_m,
'% is UNWIRED), so only its increments carry meaning. ⛔ Built here, ABOVE the dyn_ols call\n',
'% is UNWIRED). [superseded] NL7-F2 2026-09-27: AU_KM_L is now read cross-block by AU_NLEAF_M '
'(supply.mod) -- unwired WITHIN mining.mod only, so only its increments carry meaning here. '
'⛔ Built here, ABOVE the dyn_ols call\n', MINING_M)
mining_m = sub(mining_m,
'% ⭐ CONTROL 8b-C2 -- UNWIRED, asserted STRUCTURALLY (trap 40), on code lines only (trap 22).\n',
'% ⭐ CONTROL 8b-C2 -- UNWIRED WITHIN mining.mod, asserted STRUCTURALLY (trap 40), on code '
'lines only (trap 22). [superseded] NL7-F2 2026-09-27: AU_KM_L IS read cross-block by AU_NLEAF_M '
'(supply.mod); this control only ever asserted no reader IN THIS FILE.\n', MINING_M)
mining_m = sub(mining_m,
'    \'(offending line: "%s"). It is ported UNWIRED -- its production reader ln_QN_m is in a later wave.\'], ...\n',
'    \'(offending line: "%s"). It is ported UNWIRED -- its production reader ln_QN_m is in a '
'later wave. [superseded] NL7-F2 ' + DATE + ': AU_KM_L now has a cross-block reader, AU_NLEAF_M '
'(supply.mod); this message describes mining.mod-internal wiring only.\'], ...\n', MINING_M)
mining_m = sub(mining_m,
"fprintf('STAGE 8b mining: AU_KM_L accumulated (std %.4f), UNWIRED\\n', std(b8_km));\n",
"fprintf('STAGE 8b mining: AU_KM_L accumulated (std %.4f), UNWIRED within mining.mod "
"[superseded] NL7-F2 " + DATE + ": cross-block reader AU_NLEAF_M exists\\n', std(b8_km));\n",
MINING_M)
mining_m = sub(mining_m,
'% ⭐ CONTROL B1-C2 -- UNWIRED, asserted STRUCTURALLY on code lines only (the 8b-C2 pattern).\n',
'% ⭐ CONTROL B1-C2 -- UNWIRED WITHIN mining.mod, asserted STRUCTURALLY on code lines only '
'(the 8b-C2 pattern). [superseded] NL7-F2 2026-09-27: all three now have cross-block readers -- '
'AU_P_OIL_USD_L/AU_P_FUEL_USD_L/AU_PCM_F_L are read by AU_P_OIL_AUD_L/AU_P_FUEL_AUD_L/'
'AU_PCM_AUD_L (prices.mod); this control only ever asserted no reader IN THIS FILE.\n',
MINING_M)
mining_m = sub(mining_m,
'        \'(offending line: "%s"). All three are ported UNWIRED and the tranche predicts \' ...\n',
'        \'(offending line: "%s"). All three are ported UNWIRED [superseded] NL7-F2 ' + DATE +
': all now have cross-block readers in prices.mod (AU_P_OIL_AUD_L/AU_P_FUEL_AUD_L/'
'AU_PCM_AUD_L); this control only asserts no reader IN mining.mod. and the tranche predicts \' '
'...\n', MINING_M)
mining_m = sub(mining_m,
"fprintf('B1 mining: 3 foreign price levels accumulated, UNWIRED (oil std %.4f)\\n', ...\n",
"fprintf('B1 mining: 3 foreign price levels accumulated, UNWIRED within mining.mod "
"[superseded] NL7-F2 " + DATE + ": cross-block readers exist in prices.mod (oil std %.4f)\\n', "
"...\n", MINING_M)
mining_m = sub(mining_m,
"fprintf(fid, '  CONTROL B1-C2 (all three UNWIRED, structural, code lines only)              : PASS\\n');\n",
"fprintf(fid, '  CONTROL B1-C2 (all three UNWIRED within mining.mod, structural, code lines "
"only) [superseded] NL7-F2 " + DATE + ": cross-block readers now exist in prices.mod : PASS\\n');\n",
MINING_M)
texts[MINING_M] = mining_m

# ================================================================================================
# supply.mod / supply.m -- AU_KB_NM/AU_WDR_DD/AU_WDR_CAP/AU_QN_NM_L (M5 STEP A, now all read,
# supply.mod:553/supply.m:424); AU_KDW_L (now read by AU_Q_DW, simulation/identities/model.inc,
# the other three of its four-item tranche still genuinely unread, supply.m:669); AU_Q_NMK_DEM_L
# (now read by AU_YHAT_NMK_DEM, fiscal.mod:1068, supply.m:865).
# ================================================================================================
supply_mod = texts[SUPPLY_MOD]
supply_mod = sub(supply_mod,
'  // ADDITIVE ONLY: nothing above changes, and NOTHING IN THE AUSPAC READS THESE FOUR YET.\n',
'  // ADDITIVE ONLY: nothing above changes, and NOTHING IN THE AUSPAC READS THESE FOUR YET. '
'[superseded] NL7-F2 2026-09-27: all four (AU_KB_NM, AU_WDR_DD, AU_WDR_CAP, AU_QN_NM_L) are now read '
"-- AU_QN_NM_L by AU_YHAT_NM_DEM (M5 STEP B+C), and AU_KB_NM/AU_WDR_DD/AU_WDR_CAP feed "
'AU_QN_NM_L\'s own law.\n', SUPPLY_MOD)
texts[SUPPLY_MOD] = supply_mod

supply_m = texts[SUPPLY_M]
supply_m = sub(supply_m,
"fprintf(fid, '  ⛔ NOTHING READS AU_QN_NM_L YET. It is built for M5 STEP B (yhat_nm_dem);\\n');\n",
"fprintf(fid, '  ⛔ NOTHING READS AU_QN_NM_L YET. [superseded] NL7-F2 " + DATE + ": "
"AU_YHAT_NM_DEM (supply.mod) now reads it, M5 STEP B+C, 114/136 legs moved. It is built for "
"M5 STEP B (yhat_nm_dem);\\n');\n", SUPPLY_M)
supply_m = sub(supply_m,
'% ⭐ CONTROL 8b-C2 -- all four UNWIRED, asserted STRUCTURALLY (trap 40).\n',
'% ⭐ CONTROL 8b-C2 -- all four UNWIRED WITHIN supply.mod, asserted STRUCTURALLY (trap 40). '
'[superseded] NL7-F2 2026-09-27: AU_KDW_L now has a cross-block reader, AU_Q_DW '
'(simulation/identities/model.inc); AU_DLN_YSTAR_DW_REP/AU_YHAT_NONFARM/AU_Q_DIV_L remain '
'genuinely unread.\n', SUPPLY_M)
supply_m = sub(supply_m,
'% ⭐ CONTROL 8b2-C2 -- UNWIRED, asserted STRUCTURALLY (trap 40), on CODE LINES ONLY (trap 22).\n',
'% ⭐ CONTROL 8b2-C2 -- UNWIRED WITHIN supply.mod, asserted STRUCTURALLY (trap 40), on CODE '
'LINES ONLY (trap 22). [superseded] NL7-F2 2026-09-27: AU_Q_NMK_DEM_L now has a cross-block reader, '
'AU_YHAT_NMK_DEM (fiscal.mod:1068).\n', SUPPLY_M)
texts[SUPPLY_M] = supply_m

# ================================================================================================
# dwelling.mod / dwelling.m -- the seven M6 STEP-B states (AU_TAU_PROP_GAP, AU_TAU_STAMP_GAP,
# AU_UC_TREND, AU_PH_EQ, AU_DLN_PH, AU_PH_GAP, AU_UC_H_GAP): STEP B landed and repointed the LIVE
# dwelling target onto AU_UC_H_GAP/AU_PH_GAP, so all seven are now read.
# ================================================================================================
dwelling_mod = texts[DWELLING_MOD]
dwelling_mod = sub(dwelling_mod,
'// ⚠ INERT IN THIS PASS BY DESIGN: nothing reads these seven until STEP B repoints the LIVE\n',
'// ⚠ INERT IN THIS PASS BY DESIGN: nothing reads these seven until STEP B repoints the LIVE '
'[superseded] NL7-F2 2026-09-27: STEP B landed -- all seven (AU_TAU_PROP_GAP, AU_TAU_STAMP_GAP, '
'AU_UC_TREND, AU_PH_EQ, AU_DLN_PH, AU_PH_GAP, AU_UC_H_GAP) are now read, e.g. AU_IH_TARGET '
'reads AU_UC_H_GAP and AU_PH_GAP.\n', DWELLING_MOD)
texts[DWELLING_MOD] = dwelling_mod

dwelling_m = texts[DWELLING_M]
dwelling_m = sub(dwelling_m,
"fprintf(fid, '  ⚠ INERT IN THIS PASS BY DESIGN: nothing reads these seven until STEP B\\n');\n",
"fprintf(fid, '  ⚠ INERT IN THIS PASS BY DESIGN: nothing reads these seven until STEP B "
"[superseded] NL7-F2 " + DATE + ": STEP B landed, all seven now read\\n');\n", DWELLING_M)
texts[DWELLING_M] = dwelling_m

# ================================================================================================
# consumption.mod -- the twelve AU_BS_* insulated belief states: ROW B2 wired the eleven b_* PV
# slots onto them, so 11 of 12 are now read (AU_BS_I_GAP_LAG alone remains unread).
# consumption.mod:75 (AU_S_GAP/AU_S_GAP_LAG/AU_PIBAR "no reader ... IN THE CORE") is RE-VERIFIED
# TRUE and SCOPED (already pinned SCOPED at auspac_claims_pin.txt:503-505) -- skipped, not edited.
# ================================================================================================
consumption_mod = texts[CONSUMPTION_MOD]
consumption_mod = sub(consumption_mod,
'// so the JOINT model carries belief states a PV literal can read. At B1 nothing reads them.\n',
'// so the JOINT model carries belief states a PV literal can read. At B1 nothing reads them. '
'[superseded] NL7-F2 2026-09-27: ROW B2 wired the eleven b_* slots to read AU_BS_* (consumption.m); 11 '
'of 12 AU_BS_* states are now read by AU_PV_YH/AU_PV_I/AU_PV_I_UIP.\n', CONSUMPTION_MOD)
texts[CONSUMPTION_MOD] = consumption_mod

# ================================================================================================
# prices.mod / prices.m -- STAGE 1 (AU_PI_Q_M/AU_P_QM_L), STAGE 2 (AU_PI_AU_EN/AU_PI_AU_FOOD),
# STAGE 3a/3b (AU_PI_C/AU_PI_AU_CORE/AU_PI_AU, and AU_CPI/AU_PQ's repoint onto AU_PI_AU),
# AU_P_STAR_L (now read by 21 downstream prices), the T13 government-deflator cascade (3 of 4
# now read, AU_GN_L alone unread), and AU_P_IB_L (the ECM leg IS written, not dropped).
# ================================================================================================
prices_mod = texts[PRICES_MOD]
prices_mod = sub(prices_mod,
'// ⛔ INERT BY CONSTRUCTION, AND THAT IS THE DESIGN: nothing reads either object yet. The\n',
'// ⛔ INERT BY CONSTRUCTION, AND THAT IS THE DESIGN: nothing reads either object yet. '
'[superseded] NL7-F2 2026-09-27: AU_PI_Q_M is now read by AU_P_QM_L, which is read by AU_VN_M. The\n', PRICES_MOD)
prices_mod = sub(prices_mod,
'// ⛔ INERT BY CONSTRUCTION: nothing reads AU_PI_AU_EN or AU_PI_AU_FOOD yet. The aggregate pi_au\n',
'// ⛔ INERT BY CONSTRUCTION: nothing reads AU_PI_AU_EN or AU_PI_AU_FOOD yet. [superseded] '
'NL7-F2 2026-09-27: STAGE 3 landed -- both are now read by AU_PI_AU (STAGE 3a), beside their own level '
'accumulators. The aggregate pi_au\n', PRICES_MOD)
prices_mod = sub(prices_mod,
'// ⛔ PURELY ADDITIVE: AU_CPI is NOT touched, so nothing live reads any of these three and the\n',
'// ⛔ PURELY ADDITIVE: AU_CPI is NOT touched, so nothing live reads any of these three and '
'the [superseded] NL7-F2 2026-09-27, STAGE 3b: AU_CPI (AU_PQ) now reads AU_PI_AU -- all three are '
'live.\n', PRICES_MOD)
prices_mod = sub(prices_mod,
"  // nothing reads AU_PI_C until STAGE 3b flips AU_CPI. Recorded so 3b's attribution names BOTH\n",
"  // nothing reads AU_PI_C until STAGE 3b flips AU_CPI. [superseded] NL7-F2 " + DATE + ": STAGE "
"3b landed -- AU_CPI/AU_PQ now reads AU_PI_AU, which reads AU_PI_AU_CORE, which reads AU_PI_C. "
"Recorded so 3b's attribution names BOTH\n", PRICES_MOD)
prices_mod = sub(prices_mod,
'  // ⛔ PORTED UNWIRED, and it will STAY unwired for a reason worth naming: its only production\n',
'  // ⛔ PORTED UNWIRED, and it will STAY unwired for a reason worth naming: its only '
'production [superseded] NL7-F2 2026-09-27: AU_P_STAR_L now has 21 readers in the joint model (e.g. '
'AU_PI_IB, AU_PI_C, AU_PI_AU_FOOD) -- the SUBST ruling on pQ_level does not block cross-block '
'reads elsewhere.\n', PRICES_MOD)
prices_mod = sub(prices_mod,
"  // chain is PORTED UNWIRED -- nothing reads any of the four -- which is the tranche's own\n",
"  // chain is PORTED UNWIRED -- nothing reads any of the four -- which is the tranche's own "
"[superseded] NL7-F2 " + DATE + ": 3 of 4 are now read (AU_PI_W_NMK by AU_PI_G, AU_PI_G by "
"AU_PI_C/AU_P_QG_L, AU_P_QG_L by AU_GN_L/AU_EN_G/AU_EN_IG/AU_VN_NMK); AU_GN_L alone remains "
"unread.\n", PRICES_MOD)
texts[PRICES_MOD] = prices_mod

prices_m = texts[PRICES_M]
prices_m = sub(prices_m,
'% contemporaneously. ⛔ INERT BY CONSTRUCTION -- nothing reads either object yet (the consumer\n',
'% contemporaneously. ⛔ INERT BY CONSTRUCTION -- nothing reads either object yet '
'[superseded] NL7-F2 2026-09-27: AU_PI_Q_M is now read by AU_P_QM_L (prices.mod), which AU_VN_M reads '
'in turn. (the consumer\n', PRICES_M)
prices_m = sub(prices_m,
'% ⛔ INERT BY CONSTRUCTION: nothing reads AU_PI_AU_EN or AU_PI_AU_FOOD. STAGE 3 is the aggregate.\n',
'% ⛔ INERT BY CONSTRUCTION: nothing reads AU_PI_AU_EN or AU_PI_AU_FOOD. [superseded] NL7-F2 '
'2026-09-27: STAGE 3 landed -- both are now read by AU_PI_AU. STAGE 3 is the aggregate.\n',
PRICES_M)
prices_m = sub(prices_m,
"fprintf(fid, '  ⛔ INERT BY CONSTRUCTION: nothing reads AU_PI_AU_EN or AU_PI_AU_FOOD. The aggregate\\n');\n",
"fprintf(fid, '  ⛔ INERT BY CONSTRUCTION: nothing reads AU_PI_AU_EN or AU_PI_AU_FOOD. "
"[superseded] NL7-F2 " + DATE + ": both now read by AU_PI_AU. The aggregate\\n');\n", PRICES_M)
prices_m = sub(prices_m,
'% ⛔ PURELY ADDITIVE AND THEREFORE INERT: AU_CPI is NOT touched, so nothing live reads any of\n',
'% ⛔ PURELY ADDITIVE AND THEREFORE INERT: AU_CPI is NOT touched, so nothing live reads any '
'of [superseded] NL7-F2 2026-09-27, STAGE 3b: AU_CPI/AU_PQ now reads AU_PI_AU -- all three are live.\n', PRICES_M)
prices_m = sub(prices_m,
"fprintf(fid, '  ⛔ PURELY ADDITIVE AND THEREFORE INERT: AU_CPI is NOT touched, so nothing live\\n');\n",
"fprintf(fid, '  ⛔ PURELY ADDITIVE AND THEREFORE INERT: AU_CPI is NOT touched, so nothing "
"live [superseded] NL7-F2 " + DATE + ", STAGE 3b: AU_CPI/AU_PQ now reads AU_PI_AU.\\n');\n",
PRICES_M)
prices_m = sub(prices_m,
"fprintf(fid, '  ⛔ PORTED UNWIRED: nothing live reads either object -- AU_P_IB_L''s only production\\n');\n",
"fprintf(fid, '  ⛔ PORTED UNWIRED: nothing live reads either object -- AU_P_IB_L''s only "
"production [superseded] NL7-F2 " + DATE + ": AU_P_IB_L now has readers (AU_IBN_L, AU_RP_K, "
"AU_EN_IB, AU_PI_IB) -- the ECM leg is written, not dropped.\\n');\n", PRICES_M)
prices_m = sub(prices_m,
"fprintf(fid, '  ⛔ PORTED UNWIRED: nothing live reads either. AU_P_STAR_L will stay that way --\\n');\n",
"fprintf(fid, '  ⛔ PORTED UNWIRED: nothing live reads either. [superseded] NL7-F2 " + DATE +
": AU_P_STAR_L now has 21 cross-block readers. AU_P_STAR_L will stay that way --\\n');\n",
PRICES_M)
prices_m = sub(prices_m,
"     'AU_PI_IB is PARTIAL and the only reason AU_P_IB_L has no reader. Re-pin pi_ib PORT.']);\n",
"     'AU_PI_IB is PARTIAL and the only reason AU_P_IB_L has no reader. [superseded] NL7-F2 " +
DATE + ": AU_P_IB_L now has readers (AU_IBN_L, AU_RP_K, AU_EN_IB, AU_PI_IB) via the ECM leg. "
"Re-pin pi_ib PORT.']);\n", PRICES_M)
prices_m = sub(prices_m,
"fprintf(['T13 prices: the government-deflator cascade built UNWIRED. C1 law %.3e (wall 1e-12); ' ...\n",
"fprintf(['T13 prices: the government-deflator cascade built UNWIRED. [superseded] NL7-F2 " +
DATE + ": 3 of 4 now read (AU_GN_L alone unread). C1 law %.3e (wall 1e-12); ' ...\n", PRICES_M)
prices_m = sub(prices_m,
"fprintf(fid, '  wage host the coverage pin adjudicates PARTIAL. In the AUSPAC it is PORTED UNWIRED\\n');\n",
"fprintf(fid, '  wage host the coverage pin adjudicates PARTIAL. In the AUSPAC it is PORTED "
"UNWIRED [superseded] NL7-F2 " + DATE + ": 3 of 4 now read, AU_GN_L alone unread.\\n');\n",
PRICES_M)
prices_m = sub(prices_m,
"fprintf(fid, '  -- nothing reads any of the four -- which is the tranche''s own prediction, not a\\n');\n",
"fprintf(fid, '  -- nothing reads any of the four -- [superseded] NL7-F2 " + DATE + ": "
"AU_PI_W_NMK/AU_PI_G/AU_P_QG_L now read; only AU_GN_L unread -- which is the tranche''s own "
"prediction, not a\\n');\n", PRICES_M)
texts[PRICES_M] = prices_m

# ================================================================================================
# fiscal.mod / fiscal.m -- TRANCHE B1 (four: AU_POT_TREND, AU_NMK_RESID, AU_DLN_G_REP,
# AU_G_DEM_GAP) -- AU_NMK_RESID alone now read (AU_QN_NMK_L); ITEM D's chain (AU_EPS_NMK,
# AU_QN_NMK_L, AU_YHAT_NMK_DEM, AU_Q_NMK_L, AU_DLN_Q_NMK) -- three now read each other/AU_Q_NMK,
# AU_EPS_NMK and AU_DLN_Q_NMK remain unread; and the REVERSE case at fiscal.mod:1119, where ROW
# IG6 REMOVED [D2]'s + w_qn_nmk*eps_nmk leg, so "it is read by [D2]" is now FALSE.
# ================================================================================================
fiscal_mod = texts[FISCAL_MOD]
fiscal_mod = sub(fiscal_mod,
'// ---- M6 STAGE 8 DEEP PUSH, TRANCHE B1: four INERT ports (nothing live reads them yet).\n',
'// ---- M6 STAGE 8 DEEP PUSH, TRANCHE B1: four INERT ports (nothing live reads them yet). '
'[superseded] NL7-F2 2026-09-27: AU_NMK_RESID is now read by AU_QN_NMK_L; AU_POT_TREND/AU_DLN_G_REP/'
'AU_G_DEM_GAP remain genuinely unread.\n', FISCAL_MOD)
fiscal_mod = sub(fiscal_mod,
'  // [B1] ⭐ M6 STAGE 8 DEEP PUSH, TRANCHE B1 — FOUR INERT PORTS. Nothing live reads any\n',
'  // [B1] ⭐ M6 STAGE 8 DEEP PUSH, TRANCHE B1 — FOUR INERT PORTS. Nothing live reads any '
'[superseded] NL7-F2 2026-09-27: AU_NMK_RESID is now read by AU_QN_NMK_L; the other three remain '
'unread.\n', FISCAL_MOD)
fiscal_mod = sub(fiscal_mod,
"  // ⭑ NONE OF THE SIX IS READ BY ANYTHING LIVE. That is the tranche's whole prediction.\n",
"  // ⭑ NONE OF THE SIX IS READ BY ANYTHING LIVE. [superseded] NL7-F2 " + DATE + ": "
"AU_QN_NMK_L, AU_YHAT_NMK_DEM and AU_Q_NMK_L are now read (each other, and AU_Q_NMK); "
"AU_EPS_NMK and AU_DLN_Q_NMK remain unread. That is the tranche's whole prediction.\n",
FISCAL_MOD)
fiscal_mod = sub(fiscal_mod,
'  // ⚠ AU_EPS_NMK [D0] STAYS, and that was CHECKED not assumed: it is read by [D2], and its own\n',
'  // ⚠ AU_EPS_NMK [D0] STAYS, and that was CHECKED not assumed: it is read by [D2], '
"[superseded] NL7-F2 2026-09-27, ROW IG6: [D2]'s + w_qn_nmk*eps_nmk leg was REMOVED (register 1.-555); "
'AU_EPS_NMK now has NO reader in the joint model. and its own\n', FISCAL_MOD)
texts[FISCAL_MOD] = fiscal_mod

fiscal_m = texts[FISCAL_M]
fiscal_m = sub(fiscal_m,
'% ⭑ THE PREDICTION THESE FOUR SHARE: nothing live reads any of them, so 0 of 136 parity legs\n',
'% ⭑ THE PREDICTION THESE FOUR SHARE: nothing live reads any of them, [superseded] NL7-F2 '
'2026-09-27: AU_NMK_RESID is now read by AU_QN_NMK_L; the other three remain unread. so 0 of 136 '
'parity legs\n', FISCAL_M)
fiscal_m = sub(fiscal_m,
"fprintf(fid, '  ⛔ PORTED UNWIRED, DELIBERATELY: no live auspac equation reads any of the four, so\\n');\n",
"fprintf(fid, '  ⛔ PORTED UNWIRED, DELIBERATELY: no live auspac equation reads any of the "
"four, [superseded] NL7-F2 " + DATE + ": AU_NMK_RESID now read by AU_QN_NMK_L; the other three "
"remain unread. so\\n');\n", FISCAL_M)
fiscal_m = sub(fiscal_m,
"% ⭑ THE PREDICTION THESE SIX SHARE with item C's two: nothing live reads any of them, so 0 of\n",
"% ⭑ THE PREDICTION THESE SIX SHARE with item C's two: nothing live reads any of them, "
"[superseded] NL7-F2 " + DATE + ": AU_QN_NMK_L/AU_YHAT_NMK_DEM/AU_Q_NMK_L now read each other "
"and AU_Q_NMK; AU_EPS_NMK and AU_DLN_Q_NMK remain unread. so 0 of\n", FISCAL_M)
fiscal_m = sub(fiscal_m,
"fprintf(fid, '  ⛔ PORTED UNWIRED, DELIBERATELY: no live auspac equation reads any of the five, so\\n');\n",
"fprintf(fid, '  ⛔ PORTED UNWIRED, DELIBERATELY: no live auspac equation reads any of the "
"five, [superseded] NL7-F2 " + DATE + ": three of the five now read each other/AU_Q_NMK; "
"AU_EPS_NMK and AU_DLN_Q_NMK remain unread. so\\n');\n", FISCAL_M)
texts[FISCAL_M] = fiscal_m

# ================================================================================================
# financial.m -- AU_I_US: the auspac DOES carry pv_i_uip, as AU_PV_I_UIP, which reads AU_I_US.
# The stale phrase is on the SECOND line of this two-line fprintf sentence (financial.m:1286);
# the inventory's line 1281 is where the sentence NAMES AU_I_US, one line before the phrase.
# ================================================================================================
financial_m = texts[FINANCIAL_M]
financial_m = sub(financial_m,
"fprintf(fid, '  (its reader pv_i_uip is a belief-VAR literal the auspac does not carry) and\\n');\n",
"fprintf(fid, '  (its reader pv_i_uip is a belief-VAR literal the auspac does not carry) "
"[superseded] NL7-F2 " + DATE + ": the auspac DOES carry it, as AU_PV_I_UIP, which reads "
"AU_I_US. and\\n');\n", FINANCIAL_M)
texts[FINANCIAL_M] = financial_m

# ================================================================================================
# employment.m:266 -- the LABEL FIX (not a [superseded] claim -- a plain wrong-name correction).
# employment.mod:326's au_n_ygap_sr coefficient multiplies AU_YHAT_NM_DEM, not AU_Y_GAP.
# ================================================================================================
employment_m = texts[EMPLOYMENT_M]
employment_m = sub(employment_m,
"fprintf(fid, '  %-24s = %+.10f   <- b5_n / w_qn_nm on AU_Y_GAP (both fraction; aggregate->non-mining)\\n', 'au_n_ygap_sr', pval('au_n_ygap_sr'));\n",
"fprintf(fid, '  %-24s = %+.10f   <- b5_n / w_qn_nm on AU_YHAT_NM_DEM (both fraction; "
"aggregate->non-mining)\\n', 'au_n_ygap_sr', pval('au_n_ygap_sr'));\n", EMPLOYMENT_M)
texts[EMPLOYMENT_M] = employment_m

# ================================================================================================
print('NL7-F2: %d anchors across %d files (dry run unless --apply)' % (ANCHOR_COUNT[0], len(FILES)))
for p in FILES:
    print('  ', os.path.relpath(p, REPO))

if APPLY:
    for p in FILES:
        with open(p, 'w', encoding='utf-8') as fh:
            fh.write(texts[p])
    print('WRITTEN', len(FILES), 'files under', REPO)
else:
    print('DRY RUN -- nothing written. Re-run with --apply.')
