#!/usr/bin/env python3
"""check_belief_fidelity.py -- CHECK B, the BELIEF-LAYER fidelity measure (M2).

WHY THIS EXISTS. M2 ports the belief layer. Nothing scored it. TOTALGAP could not:
2026-08-25 measured a business-investment belief vector made SUBSTANTIALLY more like
production's -- ib_hat absent -> 0.97x, u_gap 1.92x -> 1.16x, i_gap 1.58x -> 1.06x, the
accelerator's sign repaired -- while DEFECT went 25 -> 29 and TOTALGAP 99 -> 102, and
across three distinct belief vectors NOT ONE new DEFECT was a leg of the block being
ported (DECISION_RULE_M2.md 13.1). A metric that moves the wrong way when fidelity
improves cannot drive the work.

WHAT IT MEASURES. Production REGIME=0's PAC expectations are FROZEN LITERALS:
    pac_expectation_pac_c = h_pac_c_constant + h_pac_c_var_<state>_lag_k * <state>(-k) + ...
AUSPAC's joint model carries the SAME applied form, but reaches it through Design II
components:
    diff(log(HOST)) = ... + w_1*pe_a + w_2*pe_b + ...,   pe_j = h_j_const + h_j_var_S*S(-1) + ...
so AUSPAC's EFFECTIVE loading on a state is  sum_j w_j * h_j(S).  This compares that,
state by state, against production's literal -- a DIRECT, per-coefficient test of the
belief port that owes nothing to a simulation.

  file:line on both sides:  production archive/au_pac.mod (READ-ONLY);
                            auspac auspac/model/consumption_joint.mod (generated, tracked).

STATED LIMITS -- read these before quoting a number.
  1. A LOADING IS NOT A VARIANCE CONTRIBUTION. Check J carries the same limit. A state
     with a small h and a large, persistent variance can matter more than its ratio says.
  2. RATIOS ARE UNSTABLE WHERE PRODUCTION'S OWN h IS ~0. Anything below H_FLOOR is
     reported but excluded from the block score, and the exclusion is printed.
  3. SIGN IS THE ROBUST READING; MAGNITUDE DEPENDS ON THE BRIDGE. Every unit bridge is
     declared in BRIDGE below with its derivation. A wrong bridge moves a magnitude but
     CANNOT create or remove a sign disagreement, because every bridge is positive.
  4. IT SCORES THE VECTOR, NOT THE MODEL. A perfect score here means AUSPAC's agents
     forecast as production's do. It says nothing about the live equations they feed.
"""
import json, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PROD = os.path.join(ROOT, 'archive', 'au_pac.mod')
AUSPAC = os.path.join(ROOT, 'auspac', 'model', 'consumption_joint.mod')
PIN  = os.path.join(ROOT, 'auspac', 'aux', 'belief_fidelity_pin.txt')
VERD = os.path.join(ROOT, 'auspac', 'aux', 'belief_fidelity_verdicts.txt')
RESYNC = os.path.join(ROOT, 'auspac', 'aux', 'prod_h_resync.json')

# production PAC block <-> AUSPAC host equation. AUSPAC's h-parameter family is derived
# from the host's pe_* names, never assumed.
# ⛔⛔ COMPARATOR STATUS -- THE 2026-08-26 RULING, AND IT IS THE MOST IMPORTANT LINE IN THIS FILE.
# Check B scores AUSPAC against production's FROZEN h_pac_<block>_* literals. In REGIME=0,
# PRODUCTION'S DEFAULT, only THREE blocks actually read those literals:
#     c      au_pac.mod:2127     pQ_nm  au_pac.mod:2207     ib_m   au_pac.mod:2395
# The other three use the ANALYTICAL kappa form and production calls their h-vectors DORMANT in
# its own words (au_pac.mod:2246-2249): "the h_pac_n_nm_* parameters stay DECLARED, ASSIGNED and
# REGENERATED ... as the DORMANT omega record -- exactly the standing convention for the ib/ih
# kappa blocks, whose h_pac_ih_* and h_pac_ib_nm_* vectors are likewise dormant-but-regenerated".
#     ib_nm  au_pac.mod:2226     ih     au_pac.mod:2181     n_nm   au_pac.mod:2250
# ⛔ WORSE FOR ih: the dormant vector is minted at the WRONG DISCOUNT, and production's OWN guard
# said so in advance -- satellite_fidelity_pin.txt:60 (Check N): "b0_ih ... sets the discount
# delta=(1-b0)*beta_pac. The satellite is at the PRE-PROMOTION 0.2974 while the live model runs
# 0.5397 ... If h_pac_ih is ever revived, THIS MUST BE SYNCED FIRST or the vector is minted at
# the wrong discount." CHECK B REVIVED IT. The consequence is measured, not hypothetical: the ih
# port's "2.58x overshoot" that reverted it was THE DISCOUNT, not the model -- regenerate at the
# live b0_ih and h(ih_hat) = 0.32951324, AUSPAC's number to 8 s.f.
#
# ⇒ A DORMANT block is MEASURED and PRINTED but NEITHER RATCHETED NOR AVERAGED into the headline.
# This is not a weakening. Scoring against an object production does not run can neither pass nor
# fail a port honestly, and it has already reverted a CORRECT one. A guard that says "I cannot
# score this" is worth more than one that scores the wrong thing.
# ⭑ THE ROUTE BACK, and it is Check N's own instruction: recompute the comparator from
# production's COMPILED values at the LIVE b0_*, read-only (no production run). Until that is
# built, these three blocks have no acceptance test and no port should be scored on them.
LIVE, DORMANT, RESYNCED = 'LIVE', 'DORMANT', 'DORM-RESYNC'

def load_resync(path=None):
    """production's h-vectors REGENERATED at its own LIVE PAC coefficients.

    ⭑ THE 2026-08-26 RULING (register §1.-176) IS OPTION (a) RESYNC. auspac/aux/regen_prod_h.py
    reimplements Dynare's hVectors.m in pure Python and reproduces production's SIX committed
    frozen vectors to a worst 8.3e-17 at the satellite's own coefficients -- so it may then be
    re-run at the LIVE coefficients to give the three DORMANT blocks a comparator that is at
    least arithmetically correct.

    ⛔ THE INSTRUMENT GUARDS ITSELF. A block whose validation did not reproduce the frozen
    literal is REFUSED, not used: this whole ruling exists because a fidelity metric was
    compared against the wrong object once already (driver §5.2). No file, or a stale one, and
    the three blocks simply stay DORMANT and unratcheted -- the pre-ruling behaviour.
    """
    try:
        R = json.load(open(path or RESYNC))
    except Exception:
        return {}, 'absent -- the three blocks stay DORMANT and unratcheted'
    ok, bad = {}, []
    for b, d in R.items():
        w = d.get('validate_worst_abs_diff')
        if w is None or not (abs(w) < 1e-12):
            bad.append(f'{b} (validate {w})'); continue
        ok[b] = d
    note = f'{len(ok)} block(s) validated < 1e-12'
    if bad: note += f'; REFUSED {", ".join(bad)}'
    return ok, note
BLOCKS = [
    ('c',      'AU_HH_COR', 'consumption',         LIVE,    'frozen h read at au_pac.mod:2127'),
    ('ib_nm',  'AU_IB_NM',  'business investment', DORMANT, 'REGIME=0 runs kappa_pac_ib, au_pac.mod:2226'),
    ('ih',     'AU_IH',     'housing investment',  DORMANT, 'REGIME=0 runs kappa_pac_ih, au_pac.mod:2181; vector minted at b0_ih 0.2974 vs live 0.5397'),
    ('n_nm',   'AU_L_MKT',  'employment',          DORMANT, 'REGIME=0 runs kappa_pac_n, au_pac.mod:2250; ROW IG5: AUSPAC host is MARKET employment; ROW SP.C3: market TOTAL HOURS since R212'),
    # ⭐⭐⭐ PQ1 2026-09-01: THE HOST IS AU_PQ_NM. It was AU_PQ until the split moved the price PAC
    # equation onto the VA deflator. ⛔ THE STALE MAP DID NOT ERROR — IT SILENTLY SCORED THE WRONG
    # EQUATION. host_components() below parses `diff(log(<host>)) = ...`, and after the split
    # `diff(log(AU_PQ))` still matches something: the NEW CPI law, which carries no pe_* component
    # at all. So Check B reported "REPRODUCED weight FELL 88.55% -> 0.00%, right-signed states
    # 11 -> 0" — a catastrophic-looking regression that was entirely an instrument defect.
    # ⚠ A guard that resolves to the wrong object and returns a PLAUSIBLE number is worse than one
    # that crashes. Recorded here because the next host move will have the same shape.
    # ⚠ HOST_BRIDGE below is UNCHANGED and still correct: AUSPAC's host is still a log-difference
    # (FRACTION) and production's pQ_level_nm is still PERCENT, so the 100x bridge still applies.
    ('pQ_nm',  'AU_PQ_NM',  'VA price',            LIVE,    'frozen h read at au_pac.mod:2207'),
    ('ib_m',   'AU_IB_M',   'mining investment',   LIVE,    'frozen h read at au_pac.mod:2395'),
]

# ⭑ HOST-UNIT BRIDGE. Check B compares a loading ON THE HOST EQUATION, so the two sides must be
# in the same class. pQ_nm is the ONE block of the six whose production host is PERCENT --
# pQ_level_nm (au_pac.mod:2211) carries + pi_ss_au = 0.625 %/q -- while AUSPAC's host is
# diff(log(AU_PQ)), FRACTION. The other five production hosts are log/fraction (ln_c_level,
# ln_ib_level_nm, ln_ih_level, ln_n_level_nm, ln_ib_m_level), so this is keyed on the block and
# applies to pQ_nm alone. Without it Check B read pQ_nm's loadings 100x SMALL: i_gap's ratio
# moves 0.0076 -> 0.763, INSIDE the ok band.
# ⚠ THIS RAISES THE pQ_nm BASELINE BEFORE ANY PORT LANDS. That is an INSTRUMENT correction, not
# a gain, and the pin records it as one.
HOST_BRIDGE = {'pQ_nm': 100.0}

# AUSPAC state -> production state. A NAME MATCH IS A HYPOTHESIS; each of these was checked
# against both .mod files. Unmapped names are reported, never silently dropped.
STATE = {
    # ⭑⭑⭑ M5 STEP E. THIS EDIT IS BECAUSE THE OBJECT GENUINELY CHANGED, NOT TO KEEP A SCORE,
    # and the driver (§2.4) requires that distinction to be stated here rather than assumed.
    # AUSPAC's companion member was AU_Y_GAP -- its AGGREGATE gap -- standing in for
    # production's var_yhat_nm. M5 STEP E renamed the member to AU_YHAT_NM and bound it to the
    # LIVE yhat_nm built at STEP D (au_pac.mod:2278, supply.mod:592). The RIGHT-HAND SIDE of
    # this row is UNCHANGED: it mapped to 'yhat_nm' before and maps to 'yhat_nm' now, so the
    # measurement is the same measurement and the score cannot move by this edit alone.
    # ⛔ AU_Y_GAP gets NO entry: after the split it is not a companion member at all. If it
    # ever reappears on AUSPAC side, the unmapped-name report must surface it, not silence.
    'AU_YHAT_NM': 'yhat_nm', 'AU_I_GAP': 'i_gap', 'AU_I_GAP_LAG': 'i_gap_lag',
    'AU_PI_GAP': 'pi_au_gap', 'AU_U_GAP': 'u_gap', 'AU_YH_RATIO': 'yh_ratio_hat',
    'AU_TAU_PAYG_GAP': 'tau_PAYG_gap', 'AU_RKB_GAP': 'rKB_hat', 'AU_PIW_GAP': 'pi_w_gap',
    'AU_IB_M_O': 'ib_m_hat',
    # Each block's OWN TARGET STATE, where ~70 % of the belief layer's weight lives. These
    # appear only once a block ports its target law as an EQUATION (production's var_ih /
    # var_ib / ...). ⚠ Before this map existed they reported as EXTRA and the block's largest
    # single loading was scored as MISSING -- caught by reading the output, 2026-08-26.
    # The COMMODITY trio. Production's h_pac_ib_m_* puts ALL of its non-target weight here
    # (pcom_bar 0.97 %, dln_pcom 0.80 %, pcom_gap 0.62 %) and c / pQ_nm carry dln_pcom too.
    # Before this map existed they reported as EXTRA on AUSPAC side and MISSING on
    # production's -- the same defect the block-target states below were added to fix.
    # ⚠ ADDED 2026-08-26 AFTER A GAP IN MY OWN FIX. The `yhat_us` BRIDGE was added below to close
    # the compensating pair with the shared core's missing /100 -- but with no STATE entry the
    # bridge was UNREACHABLE and the pair was NOT closed. A bridge without a mapping is dead code
    # that reads as a fix. Both states carry real production weight (pQ_nm yhat_us +0.00208,
    # g_gap +0.00192; c +0.00108 / +0.00081), well above H_FLOOR.
    'AU_YHAT_US': 'yhat_us',
    # ⛔ NO BRIDGE ENTRY FOR THIS ONE. dln_pop_bar is FRACTION (production's own
    # `stderr 0.0005 // -> fraction`, au_pac.mod:4215) and so is AU_DPOP_BAR, so a *100
    # here would move the ratio from ~1.0 to ~100 -> verdict `scale` -> n_nm's REPRODUCED
    # loses 54.7 PERCENTAGE POINTS while every wall stays green. Three independent
    # derivations agree (PORT_SPEC_n_nm.md §2 Term 3).
    'AU_DPOP_BAR': 'dln_pop_bar',
    # ⭑ M3 STAGE B (register §1.-177). ⛔⛔ `AU_QM_GAP` HAD NO ENTRY, so the SAME STATE was
    # counted TWICE IN OPPOSITE DIRECTIONS: `EXTRA` on AUSPAC side and `q_m_gap` MISSING on
    # production's. Adding it is an INSTRUMENT CORRECTION and is recorded as one, never as a
    # gain. It was masked because AU_QM_GAP minted exactly 0.000000 in every block -- it was
    # read by NO core equation until STAGE B un-collapsed the four-sector combination.
    'AU_QM_GAP': 'q_m_gap',
    'AU_YHAT_NMK_GAP': 'yhat_nmk_gap',
    'AU_YHAT_DW_GAP': 'yhat_dw_gap',
    'AU_G_GAP':   'g_gap',
    'AU_PCOM_BAR': 'pcom_bar',
    'AU_PCOM_GAP': 'pcom_gap',
    'AU_DPCOM':    'dln_pcom',
    'AU_IH_HAT': 'ih_hat',
    'AU_IB_NM_HAT': 'ib_hat',
    'AU_HH_TARGET': 'c_hat',
    'AU_L_HAT': 'n_hat',   # ROW SP.C3: the hours host's hat carries production's n_hat
    'AU_PQ_HAT': 'piQ_hat',
    # ⭑⭑⭑ M4 STEP B (DECISION_RULE_M4B.md B2). ⛔⛔ THESE FOUR HAD NO ENTRY, so each was counted
    # TWICE IN OPPOSITE DIRECTIONS -- `EXTRA` on AUSPAC side and MISSING on production's. That
    # is the EXACT instrument defect M3 STAGE B corrected for AU_QM_GAP, still live in four more
    # places (FINDINGS_M3_STAGE_C.md §3 measured the cost of fixing it and DEFERRED it to M4).
    # ⭑ THIS IS AN INSTRUMENT CORRECTION AND IS RECORDED AS ONE, NEVER AS A GAIN.
    # ⭑ It lands WITH the pi_m port and not before, because pi_m is what gives these states a
    # reader: until M4 STEP B they minted EXACTLY ZERO and the rows would have scored INERT.
    'AU_S_GAP':     's_gap',
    'AU_S_GAP_LAG': 's_gap_lag',
    'AU_PIBAR':     'pibar_au',
    'AU_PI_M':      'pi_m',
    # ⭑⭑⭑ M6 STAGE 7 STEP D. pQ_nm's LAST missing state (4.84 % of |h|).
    # ⛔ NO BRIDGE, and the ground is stronger than "both the same class": AUSPAC's history is
    # generated by iterating PRODUCTION'S OWN live law (au_pac.mod:3345) on AU_Y_GAP with zero
    # innovations (prices.m), and AU_Y_GAP is FRACTION exactly as production's yhat_au is. So the
    # series is in production's units for tau_GST_gap WHATEVER THOSE UNITS ARE -- the construction
    # is unit-class COVARIANT and the bridge is 1.0 by derivation, not by assumption.
    # ⚠⚠ AND THIS ROW CANNOT BE USED TO SETTLE THAT CLASS. The h-loading is a function of the
    # COMPANION'S COEFFICIENT MATRIX, not its data: the mint already reproduced the frozen literal
    # at |d| 3.1e-17 (pQ_nm_design2_mint.txt:44) before AUSPAC had the state at all, and
    # build_joint copies mint values verbatim. So this slot reads 1.000 for ANY unit class chosen
    # for the history. It tests WIRING, not UNITS -- Check F's founding lesson (§1.-190, "Check B
    # compares COEFFICIENTS, never asked what the model can MOVE") one level up. The driver that
    # commissioned this row proposed exactly that ratio as the 100x test; it is WITHDRAWN in
    # research/model_build/dd_twin_port/dd_twin_m6_2026-08-29/PREREG_M6_S7D_TAU_GST.md §1.1.
    'AU_TAU_GST_GAP': 'tau_GST_gap',
}

# Unit bridges, each DERIVED and stated. comparable_auspac_h = h_eff * bridge.
#   u_gap    production FRACTION, AUSPAC AU_U_GAP PERCENT  -> x100 (two-unit-class doctrine)
#   rKB_hat  production is uc_k_gap/uc_k_ss, AUSPAC AU_RKB_GAP is PERCENT-per-quarter, and
#            sigma_nm_w = -sigma_nm/uc_k_ss reproduces production's -sigma_nm*rKB_hat only
#            if AU_RKB_GAP = uc_k_ss*rKB_hat. So the bridge is uc_k_ss, NEVER 100 -- the
#            P67C bridge (register 1.-163), and getting this wrong is a 40x error.
#   pcom_*   production's commodity states are PERCENT -- au_pac.mod:3085 writes the visible
#            b_us_pcom*(100*yhat_us) into dln_pcom, and :4194 declares eps_pcom "stderr 6.4933
#            ... percent". AUSPAC's are FRACTION: AU_PCOM_L = log(pcom) (build_dbase.m:147)
#            and AU_DPCOM = diff(AU_PCOM_L) (:640). Both hosts are log/fraction, so an AUSPAC
#            loading on a fraction state equals 100x production's on the percent one, and the
#            comparable AUSPAC h is e*0.01. ⚠ The SAME class error was found live in the shared
#            core on 2026-08-26 (belief_core_eqns.inc was missing this bridge entirely).
#   yhat_us  AUSPAC AU_YHAT_US is PERCENT (build_dbase.m:312, "US output gap, percent"); production's
#            yhat_us is FRACTION (au_pac.mod:3085 writes the visible 100*yhat_us). Same derivation
#            as u_gap -> x100.
#            ⭑⭑⭑ THIS IS HALF OF A COMPENSATING PAIR AND MUST NOT BE FIXED ALONE. The shared core
#            was ALSO missing its /100 on this state (belief_core_eqns.inc, bc_delta and
#            bc_psi_qm_wd_belief), making AUSPAC's internal transmission 100x too STRONG while
#            this omission made the reported comparison 100x too SMALL -- they CANCELLED in the
#            printed ratio, so `yhat_us ratio 1.0 ok` would have described a model 100x wrong.
#            Both were fixed in the same change, 2026-08-26. Fixing either alone is worse than
#            fixing neither, because it makes a correct model read as broken.
#   s_gap    ⭑⭑⭑ M4 STEP B, AND IT IS THE OTHER HALF OF A COMPENSATING PAIR -- the same class
#            as `yhat_us` above, and it must NEVER be added without the /100 that
#            belief_core_eqns.inc's var_pi_m carries (nor that /100 without this).
#            Production's s_gap is FRACTION (CLAUDE.md's own unit table). AUSPAC's AU_S_GAP
#            is PERCENT: build_dbase.m:603-604 builds it as -(100*log(twi) - mean), and
#            shock_index.csv normalises a 10 % appreciation to target_size -10.0000 on
#            q1_AU_S_GAP against production's impulse_R0 -0.094184 on the SAME object -- -10
#            vs -0.094, the two unit classes side by side. Same derivation as u_gap -> x100.
#            ⚠ belief_core_decl.inc LABELLED BOTH `fraction` until M4 STEP B. It was inert only
#            because no core equation read the state, which is what var_pi_m changes.
#            ⛔ NO entry for pibar_au or pi_m: PERCENT on both sides.
BRIDGE_CONST = {'u_gap': ('x100', 100.0),
                's_gap': ('x100', 100.0),
                's_gap_lag': ('x100', 100.0),
                'yhat_us': ('x100', 100.0),
                'pcom_bar': ('x0.01', 0.01),
                'pcom_gap': ('x0.01', 0.01),
                'dln_pcom': ('x0.01', 0.01)}
BRIDGE_PARAM = {'rKB_hat': ('x uc_k_ss', 'au_uc_k_ss')}

H_FLOOR = 1e-4          # |production h| below this -> reported, excluded from the score
RATIO_OK = (0.5, 2.0)   # "ok" band on the magnitude ratio


def params(txt):
    return {m.group(1): float(m.group(2))
            for m in re.finditer(r'^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(-?[\d.]+(?:[eE][-+]?\d+)?)\s*;', txt, re.M)}


def host_components(auspac, host):
    """(auxname -> weight) for one host: parses `+w*pe_x` / `+pe_x` off the host equation."""
    m = re.search(r'^\s*diff\(log\(' + host + r'\)\)\s*=(.*)$', auspac, re.M)
    if not m:
        return None, None
    rhs = m.group(1)
    comps = {}
    for t in re.finditer(r'[+\-]\s*(?:([A-Za-z_][A-Za-z0-9_]*)\s*\*\s*)?(pe_[A-Za-z0-9_]+)\b', rhs):
        comps[t.group(2)] = t.group(1)          # None means weight 1
    for t in re.finditer(r'\b(pac_expectation_[A-Za-z0-9_]+)\b', rhs):
        comps[t.group(1)] = None
    return comps, rhs


def comp_loadings(auspac, aux):
    """state -> h, read off the pe_* (or pac_expectation_*) defining equation."""
    m = re.search(r'^\s*' + aux + r'\s*=(.*?);\s*$', auspac, re.M | re.S)
    if not m:
        return {}
    out = {}
    for t in re.finditer(r'([A-Za-z_][A-Za-z0-9_]*)\s*\*\s*(?:diff\()?([A-Za-z_][A-Za-z0-9_]*)', m.group(1)):
        pname, var = t.group(1), t.group(2)
        if not pname.startswith('h_pac_'):
            continue
        sm = re.match(r'h_pac_.+?_var_(.+)_lag_\d+$', pname)
        out.setdefault(sm.group(1) if sm else var, []).append(pname)
    # F1b form (BGP1, 2026-08-31): production's OWN REGIME=0 mining equation feeds the -b0
    # own-target slot a SCALED state -- h*(theta_ibm_cf*(1-s_rent_m)*pcom_level(-1)/100) at
    # au_pac.mod:2396, "the COMMODITY COMPONENT of the target ... NOT the full ib_m_hat" --
    # and AUSPAC's patched joint carries the analogous bracketed form
    # h*(au_ibm_cf_load*(1-au_s_rent_m)*AU_PCOM_L(-1)). The slot is attributed by its
    # PARAMETER NAME; the bracket is production's state substitution, not a different loading,
    # so the effective coefficient stays the h literal itself.
    for t in re.finditer(r'(h_pac_[A-Za-z0-9_]+_var_[A-Za-z0-9_]+_lag_\d+)\s*\*\s*\(', m.group(1)):
        pname = t.group(1)
        sm = re.match(r'h_pac_.+?_var_(.+)_lag_\d+$', pname)
        out.setdefault(sm.group(1) if sm else pname, []).append(pname)
    return out


def verdicts():
    """Check J's pattern: a hand-adjudicated EXPECTED/OPEN verdict per known defect, so open
    work reads as EXPECTED and only a NEW defect turns the guard red. EXPECTED licenses
    nothing -- it must name the milestone that pays it."""
    out = {}
    if not os.path.exists(VERD):
        return out
    for ln in open(VERD):
        if ln.startswith('#') or not ln.strip():
            continue
        p = [x.strip() for x in ln.split('|')]
        if len(p) >= 3:
            out[p[0]] = (p[1], p[2])
    return out


def main():
    prod_txt, auspac_txt = open(PROD).read(), open(AUSPAC).read()
    VD = verdicts()
    RS, rs_note = load_resync()
    expected_hits = []
    P, T = params(prod_txt), params(auspac_txt)
    findings, rows_all = [], []

    print("==== CHECK B -- belief-layer fidelity: AUSPAC's EFFECTIVE h vs production's FROZEN LITERALS ====")
    print("     production archive/au_pac.mod (READ-ONLY) | auspac auspac/model/consumption_joint.mod")
    print("     A LOADING IS NOT A VARIANCE CONTRIBUTION (Check J's limit). Sign is the robust reading.\n")

    print(f"     RESYNC (register §1.-176, ruling (a)): {rs_note}\n")

    summary = []
    for pkey, host, label, status, cite in BLOCKS:
        pl = {}
        for k, v in P.items():
            m = re.match(r'h_pac_' + pkey + r'_var_(.+)_lag_(\d+)$', k)
            if m:
                pl[m.group(1)] = v
        # ⭑ THE RESYNC. For a DORMANT block whose regeneration validated, the comparator becomes
        # production's OWN h REGENERATED AT ITS LIVE PAC COEFFICIENTS. It is still a DORMANT
        # object -- REGIME=0 runs kappa_pac_*, not these numbers -- so it is ratcheted separately
        # and NEVER folded into MEAN(LIVE). What the resync buys is that the block now has an
        # acceptance test that is arithmetically correct.
        if status == DORMANT and pkey in RS:
            d = RS[pkey]
            drift = d.get('param_drift') or []
            pl = {k: v for k, v in d['h_regen_live'].items() if k in pl}
            status = RESYNCED
            cite = ('regenerated at LIVE ' +
                    (', '.join(f"{x['name']} {x['satellite']:g}->{x['live']:g}" for x in drift)
                     if drift else 'coefficients -- IDENTICAL to the satellite, resync is a NO-OP')
                    + f" | validate {d['validate_worst_abs_diff']:.1e}")
        if not pl:
            findings.append(f"production block {pkey}: no frozen literals found -- the parse is wrong, not the model")
            continue
        comps, rhs = host_components(auspac_txt, host)
        if comps is None:
            findings.append(f"auspac host {host}: equation not found in the joint model")
            continue

        eff = {}
        for aux, wname in comps.items():
            w = 1.0 if wname is None else T.get(wname)
            if w is None:
                findings.append(f"{host}: component weight `{wname}` has no value in the joint model")
                continue
            for st, pnames in comp_loadings(auspac_txt, aux).items():
                eff[st] = eff.get(st, 0.0) + w * sum(T.get(p, 0.0) for p in pnames)

        hbr = HOST_BRIDGE.get(pkey, 1.0)
        tot = sum(abs(v) for v in pl.values())
        # PRESENT   production weight on states AUSPAC CARRIES  (state presence)
        # REPRODUCED production weight on states AUSPAC carries RIGHT-SIGNED and within 2x
        # These are DIFFERENT CLAIMS and are never summed (register 1.-171(3): "an equation
        # being PRESENT and production being REPRODUCED are different claims"). Mining is the
        # standing example -- 97.6% PRESENT, 0.0% REPRODUCED, because its loading is exactly 0.
        carried, repro, scored, agree, rows = 0.0, 0.0, 0, 0, []
        for tst, e in sorted(eff.items()):
            pst = STATE.get(tst)
            if pst is None or pst not in pl:
                rows.append((tst, None, e, None, None, 'EXTRA' if pst is None else 'not-in-prod'))
                continue
            br, bval = '-', 1.0
            if pst in BRIDGE_CONST:
                br, bval = BRIDGE_CONST[pst]
            elif pst in BRIDGE_PARAM:
                br, pn = BRIDGE_PARAM[pst]
                bval = T.get(pn)
                if bval is None:
                    findings.append(f"{host}: bridge parameter `{pn}` absent -- cannot compare {pst}")
                    continue
            ec, pv = e * bval * hbr, pl[pst]
            carried += abs(pv)
            if abs(pv) >= H_FLOOR:
                # ⭑ AN ADJUDICATED `INERT` IS EXCLUDED FROM THE SIGN COUNTS ALTOGETHER, and this
                # fixes a defect in R3's OWN implementation. `agree` increments only on
                # `pv*ec > 0`; an INERT has ec == 0.0, so it landed in `disagree = scored - agree`
                # WHATEVER its verdict, and the verdicts file -- consulted only to relabel the row
                # -- never reached the ratchet. R3 states "open work reads as EXPECTED and only a
                # NEW defect turns the guard red"; the code did not implement that. Measured
                # 2026-08-26: pv=-0.126900, ec=0.0 gave scored 1, agree 0, disagree 1.
                # ⛔ THIS EXTENDS TO `INERT` ONLY. `scale`, `SIGN` and a REPRODUCED-fall get NO
                # adjudication path, deliberately: an INERT channel is STRUCTURALLY ABSENT and its
                # verdict must name the milestone that builds it, whereas excusing a WRONG-SIGNED
                # loading would be a licence for a defect that is present and wrong -- which the
                # charter forbids (a row may record only an IMPOSSIBILITY, never a preference).
                # ⭑⭑ WIDENED 2026-08-26 (register §1.-176; PRINCIPAL RULED, and it CHANGES WHAT
                # THIS TIER SCORES ON, which is why it is a ruling and not an edit).
                # Previously only an EXACTLY-ZERO loading could be adjudicated out of the sign
                # counts. It now extends to a loading BELOW H_FLOOR -- the very threshold this
                # checker already uses to decide a PRODUCTION loading is too small to score.
                # ⭑ THE ARGUMENT: an AUSPAC loading of -4.8e-5 against production's +6.2e-4 is a
                # WIRED-BUT-WEIGHTLESS channel (Check J's class), not an inverted one. Counting
                # it as a "sign disagreement" asserts AUSPAC has the channel BACKWARDS when
                # what it has is a channel that barely exists. Applying the floor to only ONE
                # side of the comparison was the asymmetry.
                # ⛔ IT STILL LICENSES NOTHING. It fires ONLY on an explicit EXPECTED row in
                # belief_fidelity_verdicts.txt, and that row must name the milestone that pays
                # it. Without the row a below-floor state counts exactly as before -- NC6.
                # ⛔ AND IT STILL DOES NOT EXTEND TO `scale` OR TO A REPRODUCED FALL. A state
                # excluded here is NOT counted as reproduced either; it is removed from the
                # denominator, not moved into the numerator.
                # ⚠ MEASURED SCOPE AT THE TIME OF THE RULING, so the widening cannot be quoted
                # as bigger than it was: across ALL SIX blocks exactly TWO states are eligible,
                # both in ib_nm (AU_G_GAP and AU_YHAT_US), and only ONE has a verdicts row.
                key = f"{pkey}/{pst}"
                vrow = VD.get(key, ('OPEN', 'not adjudicated'))
                weightless = (ec == 0.0) or (abs(ec) < H_FLOOR)
                adjudicated_inert = weightless and vrow[0] == 'EXPECTED'
                if not adjudicated_inert:
                    scored += 1
                    if pv * ec > 0:
                        agree += 1
                elif ec != 0.0:
                    expected_hits.append((key, VD[key][1]))
                if ec == 0.0:
                    v = 'INERT'
                    key = f"{pkey}/{pst}"
                    verdict = VD.get(key, ('OPEN', 'not adjudicated'))[0]
                    msg = (f"{key}: AUSPAC carries the state but its loading is EXACTLY ZERO "
                           f"against production's {pv:+.6f} -- wired and weightless (Check J's class)")
                    if verdict == 'EXPECTED':
                        v = 'INERT(exp)'
                        expected_hits.append((key, VD[key][1]))
                    else:
                        findings.append(msg)
                elif pv * ec < 0:
                    v = 'SIGN'
                else:
                    v = 'ok' if RATIO_OK[0] < ec / pv < RATIO_OK[1] else 'scale'
                    if v == 'ok':
                        repro += abs(pv)
            else:
                v = 'below-floor'
            rows.append((tst, pst, ec, pv, ec / pv if pv else None, v))

        missing = [s for s in pl if s not in {STATE.get(t) for t in eff} and abs(pl[s]) >= H_FLOOR]
        cov = 100.0 * carried / tot if tot else 0.0
        rep = 100.0 * repro / tot if tot else 0.0
        sa = 100.0 * agree / scored if scored else 0.0
        summary.append((pkey, label, cov, agree, scored, sa, len(missing), rep, status, cite)); rows_all.append((pkey, rows, missing))

        badge = ('' if status == LIVE else
                 '   ⚖ DORMANT, RESYNCED -- ratcheted separately, NOT in MEAN(LIVE)'
                 if status == RESYNCED else '   ⛔ DORMANT COMPARATOR -- report-only')
        print(f"--- h_pac_{pkey}_*  ({label}; auspac host {host}){badge} ---")
        print(f"    comparator: {cite}")
        if hbr != 1.0:
            print(f"    host-unit bridge x{hbr:g} applied (production host PERCENT, auspac host FRACTION)")
        print(f"    {'auspac state':18}{'production':16}{'auspac EFF':>13}{'production h':>14}{'ratio':>9}  verdict")
        for tst, pst, ec, pv, r, v in rows:
            mark = ' <-- SIGN DISAGREES' if v == 'SIGN' else ''
            if pst is None:
                print(f"    {tst:18}{'(auspac-only)':16}{ec:>13.6f}{'':>14}{'':>9}  {v}{mark}")
            else:
                rs = f"{r:>9.2f}" if r is not None else f"{'n/a':>9}"
                print(f"    {tst:18}{pst:16}{ec:>13.6f}{pv:>14.6f}{rs}  {v}{mark}")
        if missing:
            sm = sorted(missing, key=lambda s: -abs(pl[s]))
            print(f"    MISSING {len(missing)} production state(s), worth {100*sum(abs(pl[s]) for s in missing)/tot:.1f}% of |h|:")
            print(f"      " + ", ".join(f"{s} ({100*abs(pl[s])/tot:.2f}%)" for s in sm[:6]) + (" ..." if len(sm) > 6 else ""))
        print(f"    STATES PRESENT {cov:.1f}% of production's |h|  |  ** REPRODUCED {rep:.1f}% **"
              f" (right sign AND within 2x)  |  SIGN {agree}/{scored}"
              f"{f' ({sa:.0f}%)' if scored else ''}\n")

    print("==== SUMMARY ====")
    print(f"  {'block':10}{'states present':>16}{'REPRODUCED':>13}{'sign':>10}{'missing':>10}  comparator")
    for pkey, label, cov, agree, scored, sa, nm, rep, status, cite in summary:
        print(f"  {pkey:10}{cov:>15.1f}%{rep:>12.1f}%{f'{agree}/{scored}':>10}{nm:>10}  {status}")
    live = [x for x in summary if x[8] == LIVE]
    dorm = [x for x in summary if x[8] == DORMANT]
    resy = [x for x in summary if x[8] == RESYNCED]
    la = sum(x[3] for x in live); ls = sum(x[4] for x in live)
    lw = sum(x[2] for x in live) / len(live) if live else 0
    lr = sum(x[7] for x in live) / len(live) if live else 0
    print(f"  {'MEAN(LIVE)':10}{lw:>15.1f}%{lr:>12.1f}%{f'{la}/{ls}':>10}{sum(x[6] for x in live):>10}  <== THE FIDELITY NUMBER")
    if resy:
        ra = sum(x[3] for x in resy); rs_ = sum(x[4] for x in resy)
        rw = sum(x[2] for x in resy) / len(resy)
        rr = sum(x[7] for x in resy) / len(resy)
        print(f"  {'MEAN(RESYNC)':10}{rw:>15.1f}%{rr:>12.1f}%{f'{ra}/{rs_}':>10}{sum(x[6] for x in resy):>10}"
              f"  <== the DORMANT three, ratcheted separately")
    if dorm or resy:
        aw = sum(x[2] for x in summary) / len(summary)
        ar = sum(x[7] for x in summary) / len(summary)
        print(f"  {'(all six)':10}{aw:>15.1f}%{ar:>12.1f}%{'':>10}{'':>10}  memo only -- NOT the acceptance number")
    if dorm:
        print(f"  ⛔ {len(dorm)} block(s) DORMANT ({', '.join(x[0] for x in dorm)}): production REGIME=0 runs the")
        print("     analytical kappa_pac_* form, not these literals (au_pac.mod:2246-2249 calls them")
        print("     'dormant-but-regenerated'). They are MEASURED and PRINTED but NEITHER RATCHETED")
        print("     NOR AVERAGED, and they have NO acceptance test until the comparator is recomputed")
        print("     at the live b0_* (satellite_fidelity_pin.txt:60 -- Check N's own instruction).")
    if resy:
        print(f"  ⚖ {len(resy)} block(s) DORMANT-RESYNCED ({', '.join(x[0] for x in resy)}): the comparator is")
        print("     production's OWN h REGENERATED at production's LIVE PAC coefficients")
        print("     (auspac/aux/regen_prod_h.py, validated < 1e-12 against the frozen literals).")
        print("     ⚠ STILL DORMANT: REGIME=0 runs the analytical kappa_pac_* form, so a perfect")
        print("     score here is NOT evidence that production's live expectation is reproduced.")
        print("     They are RATCHETED (they now have an arithmetically correct acceptance test)")
        print("     but are NEVER averaged into MEAN(LIVE), which stays the headline fidelity number.")
    print("  ** REPRODUCED is the fidelity number. STATES PRESENT is not -- mining is 97.6% present")
    print("     and 0.0% reproduced, because it carries the state with a loading of exactly zero.")

    # ---- ratchet -------------------------------------------------------------------
    print("\n==== ADJUDICATED (belief_fidelity_verdicts.txt) -- EXPECTED, never suppressed ====")
    if expected_hits:
        for k, why in expected_hits:
            print(f"  EXPECTED  {k}")
            print(f"            {why[:150]}{'...' if len(why) > 150 else ''}")
        print(f"  {len(expected_hits)} adjudicated defect(s) -- counted, printed, and NOT failing the guard.")
        print("  ⚠ EXPECTED licenses nothing: each row names the milestone that pays it.")
    else:
        print("  none")

    print("\n==== RATCHET (belief_fidelity_pin.txt) ====")
    if not os.path.exists(PIN):
        print("  NO PIN -- writing the current measurement as the baseline. Re-run to ratchet.")
        with open(PIN, 'w') as f:
            f.write("# belief_fidelity_pin.txt -- the CHECK B ratchet.\n"
                    "# Weight carried must not FALL and sign agreement must not FALL, per block.\n"
                    "# FORMAT  <block> | <REPRODUCED_pct> | <sign_agree> | <sign_scored>\n"
                    "# The sign ratchet is on COUNTS: agreeing must not fall, disagreeing must not rise.\n"
                    "# A RATIO would penalise adding states (ih: 1/1 -> 4/5 is four right-signed where there was one).\n")
            for pkey, label, cov, agree, scored, sa, nm, rep, status, cite in summary:
                if status == DORMANT:
                    f.write(f"# {pkey} DORMANT -- not ratcheted ({cite})\n")
                    continue
                f.write(f"{pkey} | {rep:.10f} | {agree} | {scored}\n")
    else:
        pin = {}
        for ln in open(PIN):
            if ln.startswith('#') or not ln.strip():
                continue
            p = [x.strip() for x in ln.split('|')]
            pin[p[0]] = (float(p[1]), int(p[2]), int(p[3]))
        for pkey, label, cov, agree, scored, sa, nm, rep, status, cite in summary:
            if status == DORMANT:
                print(f"  {pkey:10} DORMANT -- measured, printed, NOT ratcheted ({cite})")
                continue
            if pkey not in pin:
                # Print the exact line rather than the bare complaint: the pin stores 10 decimals
                # (a 4-decimal pin once made `ih 1.13% -> 1.13%` a FALSE POSITIVE), so a
                # hand-transcribed baseline is a rounding bug waiting to happen.
                findings.append(f"block {pkey} is not in the pin -- adjudicate it, then add:  "
                                f"{pkey} | {rep:.10f} | {agree} | {scored}")
                continue
            pc, pa, ps = pin[pkey]
            # TOL is absolute in PERCENTAGE POINTS and must exceed the pin's own write
            # precision, or the guard fires on its own rounding. It did: a 4-decimal pin made
            # `ih 1.13% -> 1.13%` a FALSE POSITIVE. The pin now stores 10 decimals and the
            # tolerance is 1e-8 pp -- far below any move that could matter.
            if rep < pc - 1e-8:
                findings.append(f"{pkey}: REPRODUCED weight FELL {pc:.2f}% -> {rep:.2f}%")
            # ⚠ RATCHET ON COUNTS, NOT ON THE RATIO. A ratio penalises ADDING states: `ih` went
            # from 1/1 to 4/5 -- four right-signed loadings where there had been one -- and the
            # ratio "fell" 100 % -> 80 %. The monotone quantities are: the number of AGREEING
            # states must not FALL, and the number of DISAGREEING states must not RISE. Both
            # must hold, so a block cannot pass by adding ten wrong-signed states either.
            disagree, pdis = scored - agree, ps - pa
            if agree < pa:
                findings.append(f"{pkey}: right-signed states FELL {pa} -> {agree}")
            elif disagree > pdis:
                findings.append(f"{pkey}: wrong-signed states ROSE {pdis} -> {disagree} "
                                f"(right-signed {pa} -> {agree})")
            else:
                tag = '' if status == LIVE else '   [DORMANT-RESYNC: ratcheted, not in MEAN(LIVE)]'
                print(f"  {pkey:10} reproduced {pc:.2f}% -> {rep:.2f}%   sign {pa}/{ps} -> {agree}/{scored}{tag}")

    # ---- negative controls ---------------------------------------------------------
    print("\n==== NEGATIVE CONTROLS (each must behave as stated) ====")
    nc1 = host_components(auspac_txt, 'AU_NOT_A_HOST')[0] is None
    print(f"  NC1 a bogus host name is not found                       : {nc1}")
    nc2 = bool(host_components(auspac_txt, 'AU_HH_COR')[0])
    print(f"  NC2 a real host name IS found, with components           : {nc2}")
    nc3 = comp_loadings(auspac_txt, 'pe_not_a_component') == {}
    print(f"  NC3 a bogus component yields no loadings                 : {nc3}")
    # NC4/NC5 guard the RESYNC itself. The whole §1.-176 ruling exists because a fidelity metric
    # was compared against the wrong object, so the replacement comparator must prove it REFUSES a
    # broken one rather than quietly scoring with it.
    import tempfile
    bad = dict(json.load(open(RESYNC))) if os.path.exists(RESYNC) else {}
    for b in bad: bad[b] = dict(bad[b], validate_worst_abs_diff=1.0)
    with tempfile.NamedTemporaryFile('w', suffix='.json', delete=False) as fh:
        json.dump(bad, fh); tmp = fh.name
    nc4 = (load_resync(tmp)[0] == {}) if bad else True
    os.unlink(tmp)
    print(f"  NC4 a resync that FAILED validation is refused, not used : {nc4}")
    nc5 = load_resync(os.path.join(ROOT, 'no_such_resync.json'))[0] == {}
    print(f"  NC5 a missing resync file leaves the blocks DORMANT      : {nc5}")
    # NC6/NC7 guard the BELOW-FLOOR widening: it must do nothing without an explicit row.
    _wl = lambda ec, verd: ((ec == 0.0) or (abs(ec) < H_FLOOR)) and verd == 'EXPECTED'
    nc6 = not _wl(-4.8e-5, 'OPEN')          # below floor, NOT adjudicated -> still counted
    print(f"  NC6 a below-floor state with NO verdicts row still counts : {nc6}")
    nc7 = (not _wl(-4.8e-3, 'EXPECTED')) and _wl(-4.8e-5, 'EXPECTED')
    print(f"  NC7 an ABOVE-floor state is NOT excused, even if EXPECTED : {nc7}")
    if not (nc1 and nc2 and nc3 and nc4 and nc5 and nc6 and nc7):
        findings.append("a negative control did not behave as stated -- the instrument is not measuring")

    print()
    if findings:
        for f in findings:
            print("  X " + f)
        print(f"\nCHECK B: FAIL ({len(findings)} finding(s))")
        return 1
    print("CHECK B: PASS")
    return 0


if __name__ == '__main__':
    sys.exit(main())
