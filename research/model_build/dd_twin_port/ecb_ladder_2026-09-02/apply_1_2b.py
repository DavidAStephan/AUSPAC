#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""apply_1_2b.py -- LADDER ROW 1.2b (T4, second half): INVENTORIES ENTER THE GDP IDENTITY.

⭐ THE DESIGN FILED AT PREREG_1_2A_GDP_IDENTITY_IG.md §0 OVER-SCOPES BY TWO TERMS, and reading
production settles it rather than a preference. That §0 says "the three inventory terms"
(AU_IV_GAP, AU_IV_AG, AU_IV_M). Production's GDP identity carries ONE:

  au_pac.mod:2552  ln_Q = w_qn_m*ln_Q_m + w_qn_nm*ln_QN_nm + yhat_nm_dem + w_qn_nmk*ln_Q_nmk
                          + w_qn_dw*ln_Q_dw + iv_gap + w_qn_ag*ln_Q_ag
  au_pac.mod:3747  "iv_gap is a DIRECT TERM in the GDP identity ln_Q" (the report-only tag was
                   REMOVED 2026-08-12)

and the exclusion of iv_ag / iv_m is not an omission: iv_ag = chi_ivag*(...)*yhat_ag_gap while
ln_Q_ag = ln_QN_ag + yhat_ag_gap (:2511), and iv_m is proportional to q_m_gap while
ln_Q_m = ln_QN_m + q_m_gap (:2440) -- the SAME gaps. Adding them to the GDP identity would
DOUBLE-COUNT the farm and mining cycles. They belong to the EXPENDITURE-GROWTH object yhat_dom
(:3110), which the twin already reproduces at supply.mod's AU_YHAT_DOM. ⇒ this row ports ONE
term; the other two are already where production puts them.

⚠ PRODUCTION TICKET, NOT AN EDIT (dynare/ is read-only): au_pac.mod:1635's comment still says
iv_gap is "Wired report-only into yhat_E/sd_gap", which :3747 contradicts. P12's class.

WHAT IT BUILDS
  A. supply.mod   -- mint AU_IV_L, the $bn inventories flow, with a VISIBLE unit bridge:
                       AU_IV_L = AU_IV_GAP * exp(AU_YSTAR_L)
                     AU_IV_GAP is a flow/GDP SHARE (fraction class); AU_YSTAR_L is log POTENTIAL
                     in AU_YER's own units (build_dbase.m:722 defines AU_Y_GAP = log(AU_YER) -
                     AU_YSTAR_L), so exp() is the $bn scale. POTENTIAL, not AU_YER, so the
                     identity stays non-simultaneous.
  B. model.inc    -- + AU_IV_L in AU_YER and in AU_ABS (inventories are domestic absorption too).
  C. build_dbase  -- AU_IV_L's history from the SAME two series, and AU_REST_DEM netted by it, so
                     WALL 2 holds BY CONSTRUCTION exactly as row 1.2a's netting did.
  D. the decomposers that list the identity's components BY NAME gain it: phase_attribution.m's
     AU_YER node (its residual is P4's control) and fiscal.m's remainder print.

⛔ WHAT THIS CHANGES, SAID BEFORE THE RUN: a NEW FEEDBACK LOOP, and production has the same one --
   AU_Y_GAP(-1) -> AU_IV_STOCK (au_psi_iv = 0.1978) -> AU_IV_GAP -> AU_YER -> AU_Y_GAP, an
   inventory ACCELERATOR at a one-quarter lag. Every leg will move and clause 3 is a real risk.
   Production being determinate with it is the FIDELITY case, not a prediction that the twin is.

USAGE:  python3 research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_1_2b.py [--apply]
"""
import os, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))))
SUP  = os.path.join(ROOT, 'dd_twin', 'blocks', 'supply.mod')
INC  = os.path.join(ROOT, 'dd_twin', 'simulation', 'identities', 'model.inc')
DBM  = os.path.join(ROOT, 'dd_twin', 'data', 'build_dbase.m')
PHA  = os.path.join(ROOT, 'dd_twin', 'parity', 'phase_attribution.m')
FIS  = os.path.join(ROOT, 'dd_twin', 'blocks', 'fiscal.m')
SUM  = os.path.join(ROOT, 'dd_twin', 'blocks', 'supply.m')
APPLY = '--apply' in sys.argv
n = {}


def sub(path, s, old, new):
    c = s.count(old)
    assert c == 1, f'{os.path.basename(path)}: anchor found {c} times, expected exactly once: {old[:90]!r}'
    n[path] = n.get(path, 0) + 1
    return s.replace(old, new)


sup = open(SUP, encoding='utf-8').read()
inc = open(INC, encoding='utf-8').read()
dbm = open(DBM, encoding='utf-8').read()
pha = open(PHA, encoding='utf-8').read()
fis = open(FIS, encoding='utf-8').read()
sum_ = open(SUM, encoding='utf-8').read()

# ---- A1 declare -------------------------------------------------------------------------------
sup = sub(SUP, sup, "AU_IV_M\nAU_YHAT_DOM\n", "AU_IV_M\nAU_IV_L\nAU_YHAT_DOM\n")

# ---- A2 the equation --------------------------------------------------------------------------
sup = sub(SUP, sup,
"""          + au_chi_ivmcap*(au_w_qn_m - au_chi_xsup*au_eta_xm*au_w_x*au_w_x_res*au_mn_xres_c)*AU_QNM_CYC;

  // [D5] the expenditure-side domestic gap (au_pac.mod:3110).""",
"""          + au_chi_ivmcap*(au_w_qn_m - au_chi_xsup*au_eta_xm*au_w_x*au_w_x_res*au_mn_xres_c)*AU_QNM_CYC;

  // [D4b] LADDER ROW 1.2b -- THE $bn INVENTORIES FLOW, so changes in inventories reach AU_YER.
  // ⭑ PRODUCTION'S GDP IDENTITY CARRIES iv_gap AND ONLY iv_gap (au_pac.mod:2552; :3747 "iv_gap
  //   is a DIRECT TERM in the GDP identity ln_Q"). iv_ag and iv_m are NOT in it, and that is
  //   deliberate: iv_ag is a netted transform of yhat_ag_gap, which ln_Q_ag ALREADY carries
  //   (:2511), and iv_m of q_m_gap, which ln_Q_m ALREADY carries (:2440) -- putting them in the
  //   identity would DOUBLE-COUNT the farm and mining cycles. Both stay where production puts
  //   them, in the expenditure-GROWTH object AU_YHAT_DOM below.
  // ⛔ UNITS, VISIBLE (CLAUDE.md's two-class rule): AU_IV_GAP is a flow as a SHARE OF GDP
  //   (fraction class); AU_YSTAR_L is LOG POTENTIAL in AU_YER's own units (build_dbase.m:722
  //   defines AU_Y_GAP = log(AU_YER) - AU_YSTAR_L). exp(AU_YSTAR_L) is therefore the $bn scale.
  //   POTENTIAL and not AU_YER, so the identity stays NON-SIMULTANEOUS: the loop it closes runs
  //   AU_Y_GAP(-1) -> AU_IV_STOCK -> AU_IV_GAP -> AU_YER -> AU_Y_GAP, at a one-quarter lag.
  [name='AU_IV_L']
  AU_IV_L = AU_IV_GAP*exp(AU_YSTAR_L);

  // [D5] the expenditure-side domestic gap (au_pac.mod:3110).""")

# ---- B the identity ---------------------------------------------------------------------------
inc = sub(INC, inc,
"AU_YER = AU_HH_COR + AU_IB_M + AU_IB_NM + AU_IH + AU_X - AU_M + AU_G + AU_IG + AU_REST_DEM + res_AU_YER;",
"AU_YER = AU_HH_COR + AU_IB_M + AU_IB_NM + AU_IH + AU_X - AU_M + AU_G + AU_IG + AU_IV_L + AU_REST_DEM + res_AU_YER;   // + AU_IV_L at ladder row 1.2b (production's ln_Q carries iv_gap, au_pac.mod:2552)")
inc = sub(INC, inc,
"AU_ABS = AU_HH_COR + AU_IB_M + AU_IB_NM + AU_IH + AU_G + AU_IG + AU_REST_DEM + res_AU_ABS;",
"AU_ABS = AU_HH_COR + AU_IB_M + AU_IB_NM + AU_IH + AU_G + AU_IG + AU_IV_L + AU_REST_DEM + res_AU_ABS;   // stockbuilding is domestic absorption too (row 1.2b)")

# ---- C the history ----------------------------------------------------------------------------
dbm = sub(DBM, dbm,
"AU_IV_STOCK = IVS;  AU_IV_GAP = IVG;  AU_IV_AG = IVA;  AU_IV_M = IVM;",
"""AU_IV_STOCK = IVS;  AU_IV_GAP = IVG;  AU_IV_AG = IVA;  AU_IV_M = IVM;
% ---- LADDER ROW 1.2b: the $bn inventories flow, and the remainder netted by it -----------------
% The unit bridge is the SAME one supply.mod's [D4b] carries: AU_IV_GAP is a flow as a share of
% GDP, exp(AU_YSTAR_L) is potential in AU_YER's units. fin() (NaN -> 0) is used on BOTH sides so
% the series and the netting agree observation for observation before the M5 STEP D family
% launches at k0 -- AU_REST_DEM must stay finite over the whole sample, and an unnetted head
% would make the identity hold on one window and not the other.
AU_IV_L     = fin(AU_IV_GAP) .* exp(AU_YSTAR_L);
AU_REST_DEM = AU_REST_DEM - AU_IV_L;   % row 1.2a netted AU_IG here in one line; same mechanism,
                                       % so WALL 2 stays EXACT BY CONSTRUCTION (res_AU_YER == 0).""")
dbm = sub(DBM, dbm,
"         'AU_IV_STOCK', 'AU_IV_GAP', 'AU_IV_AG', 'AU_IV_M', 'AU_YHAT_DOM', 'AU_YHAT_NM', 'AU_EPS_Q'};",
"         'AU_IV_STOCK', 'AU_IV_GAP', 'AU_IV_AG', 'AU_IV_M', 'AU_IV_L', 'AU_YHAT_DOM', 'AU_YHAT_NM', 'AU_EPS_Q'};")
dbm = sub(DBM, dbm,
"                 AU_IV_STOCK AU_IV_GAP AU_IV_AG AU_IV_M AU_YHAT_DOM AU_YHAT_NM AU_EPS_Q], q1, names);",
"                 AU_IV_STOCK AU_IV_GAP AU_IV_AG AU_IV_M AU_IV_L AU_YHAT_DOM AU_YHAT_NM AU_EPS_Q], q1, names);")

# ---- D the decomposers ------------------------------------------------------------------------
pha = sub(PHA, pha,
"""    eqtxt = 'AU_YER = C+IB_M+IB_NM+IH+X-M+G+IG+REST+res   (identities/model.inc; +IG at ladder row 1.2a)';
    NM = {'AU_HH_COR','AU_IB_M','AU_IB_NM','AU_IH','AU_X','AU_M','AU_G','AU_IG'};
    SG = [        +1,       +1,        +1,     +1,    +1,    -1,   +1,    +1];""",
"""    eqtxt = 'AU_YER = C+IB_M+IB_NM+IH+X-M+G+IG+IV_L+REST+res   (identities/model.inc; +IG at row 1.2a, +IV_L at row 1.2b)';
    NM = {'AU_HH_COR','AU_IB_M','AU_IB_NM','AU_IH','AU_X','AU_M','AU_G','AU_IG','AU_IV_L'};
    SG = [        +1,       +1,        +1,     +1,    +1,    -1,   +1,    +1,        +1];""")
pha = sub(PHA, pha,
"    K = numel(NM);                                  % seven unit-weighted components",
"    K = numel(NM);                                  % unit-weighted components (9 since row 1.2b)")

fis = sub(FIS, fis,
"'  AU_REST_DEM (the remainder after C, IB_M, IB_NM, IH, X-M, G and, from ladder row 1.2a, IG) = %+.4f %% of GDP at %s\\n'",
"'  AU_REST_DEM (the remainder after C, IB_M, IB_NM, IH, X-M, G, IG (row 1.2a) and IV_L (row 1.2b)) = %+.4f %% of GDP at %s\\n'")

# ---- E supply.m's cherrypick set (RULE 15): a new endogenous must be written to the block's .inc
sum_ = sub(SUM, sum_,
"     'AU_IV_STOCK', 'AU_IV_GAP', 'AU_IV_AG', 'AU_IV_M', 'AU_YHAT_DOM', ...",
"     'AU_IV_STOCK', 'AU_IV_GAP', 'AU_IV_AG', 'AU_IV_M', 'AU_IV_L', 'AU_YHAT_DOM', ...")

for path, s in ((SUP, sup), (INC, inc), (DBM, dbm), (PHA, pha), (FIS, fis), (SUM, sum_)):
    print(f'  {os.path.relpath(path, ROOT):48s} {n.get(path, 0)} anchor(s)')
if APPLY:
    for path, s in ((SUP, sup), (INC, inc), (DBM, dbm), (PHA, pha), (FIS, fis), (SUM, sum_)):
        open(path, 'w', encoding='utf-8').write(s)
    print('WRITTEN')
else:
    print('DRY RUN -- nothing written. Re-run with --apply.')
