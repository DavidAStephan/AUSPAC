#!/usr/bin/env python3
"""review 2026-11-29 F10 -- six minor consistency items; four are patched, two are left (not defects in the dynamics).

Run as:  python3 F10.py <path to a joint .mod>     (edits the generated joint text in place)

F10_ITEMS (environment, default "2,3,5,6") chooses the edits, so one script serves the joint run and any separate run.

  1  LEFT.   au_phi_lfp = 0.5 in AU_U_GAP. PORTED and CALIBRATED: archive/au_pac.mod:2043 ("W3.2 CALIBRATED ... small-effect participation
             re-activation"), supply.m:211 ports it and supply.m:254 asserts 0.5; supply.mod:740 discloses it as "production's half-weight on
             participation, a disclosed hybrid". AU_LFP_GAP is read by AU_U_GAP only, so the weight is not an accounting weight: it scales the
             discouraged-worker loop gain G = au_phi_lfp*au_alpha_lfp_u/(1-au_rho_lfp) = -0.5 (register "red herring" note, U = -N_LEVEL/(1-G)).
             A weight of 1 would make AU_LFP_GAP the literal participation gap but doubles the gain (unemployment's response to employment falls
             from 1/1.5 to 1/2): a behavioural change against a calibrated, disclosed value (N2.2b ruled the parameter out as a lever). Offered
             as F10_ITEMS=1 (au_phi_lfp = 1) for a read only; NOT in the default.
  2  PATCH.  au_g_km (0.550825) -> the model's balanced-growth rate au_g_y = au_g_ib (0.553681). The mining investment target grows with
             AU_ELS_L (au_ibm_leff = 1), so AU_DLN_KM settles at (g_y - g_km)/100 = +2.86e-5 a quarter and AU_QNM_CYC integrates it for ever.
             The two rates are the same object (RBA 0.175 + trend labour supply growth) derived from two reads of AU_LSUP_L: the "derivation
             seam" register 1.-225 disclosed. PARAMETER-LEVEL APPROXIMATION: the pilot must derive au_g_km from auspac_bgp_rate in mining.m and
             wages.m and rebuild the AU_DLN_KM / AU_KM_L history in build_dbase.m with it (the SP.DN3 seam assert holds them to 1e-12).
  3  PATCH.  AU_YHAT_NM nets mining capex as -au_ldsh_ibm*diff(log(AU_IB_M)): the reference's dln_ib_m was DE-DRIFTED growth
             (archive/au_pac.mod:2278, :2399-2403), the dd form's diff(log(AU_IB_M)) carries the trend. Every other leg nets AU_G_QNM/100.
             Level only: AU_YHAT_NM's resting value moves from -au_ldsh_ibm*g/(1-au_rho_ynm) = -2.2e-4 to 0.
  4  LEFT.   AU_L_TOT = AU_N*exp(AU_HRS_TR_L + AU_H_GAP) is right: AU_HRS_TR_L + AU_H_GAP is the ALL-SECTOR hours per worker (identities
             model.inc:173, "aggregate hours per worker"); AU_HMKT_REL_L is the MARKET sector's hours relative to that average (row SP.H4) and
             belongs in AU_N_MKT and AU_LSTAR_MKT_L only.
  5  PATCH.  AU_ABS gains + AU_C_RDEV (rent consumption of the dwelling gap's shock, row IGDW): it is consumption, and AU_YER carries it, so
             AU_ABS = AU_YER - AU_X + AU_M (build_dbase.m:418, the history's definition) fails by AU_C_RDEV in a dwelling-shock arm.
             REPORTING ONLY: no equation of the joint reads AU_ABS; AU_C_RDEV is 0 on history and on every no-shock path.
  6  PATCH.  AU_HH_YNP reads a new au_dis_tax_np = sf_k - (w_l/(w_l+w_t))*au_alpha_wth_payg = -0.70 + 0.853333*0.4 = -0.358667 in place of
             au_dis_tax (-0.396785, derived for the THREE-way aggregate, labour share 0.758037: fiscal.m ROW TX1). On the two-way aggregate
             the labour leg carries 0.853333*(-0.4), so the total loading was -0.738118, not row TX1's after-tax scale -0.70 (R229).
             DERIVED, not estimated. The pilot must set it in fiscal.m beside au_dis_tax.
UNIT CLASSES: AU_YHAT_NM is FRACTION and AU_G_QNM is PERCENT a quarter: the /100 bridge is visible. au_g_km is PERCENT a quarter (read /100).
"""
import os, re, sys

p = sys.argv[1]
t = open(p).read()
items = {s.strip() for s in os.environ.get('F10_ITEMS', '2,3,5,6').split(',') if s.strip()}
assert items <= {'1', '2', '3', '5', '6'}, f'F10: F10_ITEMS may hold 1, 2, 3, 5, 6 (item 4 has no edit), got {sorted(items)}'

def once(old, new, what):
    global t
    n = t.count(old)
    assert n == 1, f'F10: anchor for {what} matches {n} times (expected exactly 1): {old!r}'
    t = t.replace(old, new)
    print(f'F10: {what}')

def val(n):
    m = re.findall(r'^' + n + r' = ([-+0-9.eE]+);', t, re.M)
    assert len(m) == 1, f'F10: {n} has {len(m)} literal assignment lines (expected 1)'
    return m[0]

# ---------------------------------------------------------------- item 1 (NOT default: a read only)
if '1' in items:
    once('au_phi_lfp = 0.5;',
         'au_phi_lfp = 1;   // review 2026-11-29 F10 item 1 (READ ONLY, not proposed): the exact u = 1 - N/LF weight; [superseded] 0.5, ported and calibrated',
         'item 1: au_phi_lfp 0.5 -> 1 (read only)')

# ---------------------------------------------------------------- item 2: the mining capital trend = the balanced-growth rate
if '2' in items:
    gy, gib, gkm = val('au_g_y'), val('au_g_ib'), val('au_g_km')
    assert gy == gib, f'F10: au_g_y ({gy}) and au_g_ib ({gib}) differ: the item was written for one balanced-growth rate'
    # the literal, not the name: au_g_km's assignment line comes BEFORE au_g_y's, so a reference by name would read an unset parameter
    once(f'au_g_km = {gkm};',
         f'au_g_km = {gy};   // review 2026-11-29 F10 item 2: = au_g_y = au_g_ib (PERCENT a quarter), so AU_DLN_KM rests at zero and AU_QNM_CYC does not drift; [superseded] {gkm}',
         f'item 2: au_g_km {gkm} -> {gy}')

# ---------------------------------------------------------------- item 3: the mining-capex leg of AU_YHAT_NM de-trended like every other leg
if '3' in items:
    once('\tAU_YHAT_NM =  au_rho_ynm*AU_YHAT_NM(-1)+AU_EPS_Q+AU_YHAT_DOM-diff(log(AU_IB_M))*au_ldsh_ibm;',
         '\tAU_YHAT_NM =  au_rho_ynm*AU_YHAT_NM(-1)+AU_EPS_Q+AU_YHAT_DOM-(diff(log(AU_IB_M))-AU_G_QNM/100)*au_ldsh_ibm;'
         '   // review 2026-11-29 F10 item 3: the mining-capex leg nets the trend AU_G_QNM/100 (PERCENT to FRACTION) like every leg of AU_YHAT_DOM; the reference netted de-drifted growth',
         'item 3: AU_YHAT_NM mining-capex leg de-trended')

# ---------------------------------------------------------------- item 5: absorption carries the rent delivery AU_C_RDEV, as AU_YER does
if '5' in items:
    once('\tAU_ABS =  AU_HH_COR + AU_IB_M + AU_IB_NM + AU_IB_AG*exp(AU_GSC) + AU_IH + AU_G + AU_IG + AU_IV_L + AU_REST_DEM*exp(AU_GSC) + res_AU_ABS;',
         '\tAU_ABS =  AU_HH_COR + AU_IB_M + AU_IB_NM + AU_IB_AG*exp(AU_GSC) + AU_IH + AU_G + AU_IG + AU_IV_L + AU_REST_DEM*exp(AU_GSC) + res_AU_ABS + AU_C_RDEV;'
         '   // review 2026-11-29 F10 item 5: rent consumption of the dwelling shock is absorption (AU_YER carries it), so AU_ABS = AU_YER - AU_X + AU_M holds',
         'item 5: AU_ABS gains AU_C_RDEV')

# ---------------------------------------------------------------- item 6: the tax loading of non-property income re-derived on its own weights
if '6' in items:
    assert 'au_dis_tax_np' not in t, 'F10: au_dis_tax_np already exists in the joint'
    wl, wt, wp = float(val('au_w_sav_l')), float(val('au_w_sav_t')), float(val('au_w_sav_p'))
    aw, dt = float(val('au_alpha_wth_payg')), float(val('au_dis_tax'))
    sf_k = dt + wl/(wl + wt + wp)*aw                       # row TX1's after-tax scale, recovered from the model's own values
    assert abs(sf_k - (-0.70)) < 1e-9, f'F10: au_dis_tax does not carry the after-tax scale -0.70 on the three-way weights (got {sf_k:.9f})'
    dnp = sf_k - wl/(wl + wt)*aw                           # the same derivation on the two-way (labour + transfers) weights
    print(f'F10: item 6: total PAYG loading of AU_HH_YNP {dt + wl/(wl + wt)*aw:+.6f} -> {dnp + wl/(wl + wt)*aw:+.6f} (labour share {wl/(wl + wt):.6f})')
    once('\tau_dis_tax\n', '\tau_dis_tax\n\tau_dis_tax_np\n', 'item 6: declared au_dis_tax_np')
    once(f'au_dis_tax = {val("au_dis_tax")};\n',
         f'au_dis_tax = {val("au_dis_tax")};\n'
         f'au_dis_tax_np = {dnp:.16g};   // review 2026-11-29 F10 item 6: sf_k -0.70 less the TWO-way labour share {wl/(wl + wt):.6f} x au_alpha_wth_payg {aw:g} (DERIVED, not estimated)\n',
         f'item 6: assigned au_dis_tax_np = {dnp:.16g}')
    once('\tAU_HH_YNP =  log((au_w_sav_l*exp(AU_WT_H_REAL_GAP)+au_w_sav_t*exp(AU_TR_H_REAL_GAP))/(au_w_sav_l+au_w_sav_t))+AU_TAU_PAYG_GAP*au_dis_tax;',
         '\tAU_HH_YNP =  log((au_w_sav_l*exp(AU_WT_H_REAL_GAP)+au_w_sav_t*exp(AU_TR_H_REAL_GAP))/(au_w_sav_l+au_w_sav_t))+AU_TAU_PAYG_GAP*au_dis_tax_np;'
         '   // review 2026-11-29 F10 item 6: the payable-tax leg on the two-way weights, so the total loading is the after-tax scale -0.70 (was -0.738 with au_dis_tax)',
         'item 6: AU_HH_YNP reads au_dis_tax_np')

open(p, 'w').write(t)
print(f'F10: DONE, items {sorted(items)}')
