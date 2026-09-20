#!/usr/bin/env python3
"""ROW N2.2a2 -- the wage block's fifth candidate, measured. MATLAB-free.

N2.2a's own stated gap: "NONE of the four channels fixes the real wage ... N2.2b needs a FIFTH
candidate on the WAGE BLOCK", and naming one without a measurement is that row's kill clause.

Usage: python3 n22a2_wage_block_measure.py [report] [model-dir]
"""
import sys, math, os, re, hashlib

REP = sys.argv[1] if len(sys.argv) > 1 else 'dd_twin/probes/lr_neutrality_report.txt'
MDL = sys.argv[2] if len(sys.argv) > 2 else 'dd_twin/model'
TOL = 0.010

d = {}
for ln in open(REP):
    s = ln.strip()
    if not s.startswith('LRROW'): continue
    f = [x.strip() for x in s.split('|')]
    if len(f) >= 12 and f[1] == 'LR3':
        d.setdefault((f[2], f[3]), {})[f[4]] = (float(f[8]), float(f[10]), f[11])
arms = sorted({a for a, _ in d})

print("=" * 90)
print("T1 -- real_wage (= AU_RW_L) on every LR3 arm x 3 regimes: WHERE does it fail?")
print("=" * 90)
print(f"{'arm':<15}" + "".join(f"{r+' Q200':>13}{'':>7}" for r in ('R0', 'HY', 'MCE')))
print("-" * 90)
nf = dict.fromkeys(('R0', 'HY', 'MCE'), 0)
for a in arms:
    line = f"{a:<15}"
    for r in ('R0', 'HY', 'MCE'):
        v = d.get((a, r), {}).get('real_wage')
        if v:
            bad = not v[2].startswith('PASS')
            nf[r] += bad
            line += f"{v[1]:>13.4f}{('FAIL' if bad else 'pass'):>7}"
        else:
            line += f"{'-':>20}"
    print(line)
print("-" * 90)
print("FAIL: " + "   ".join(f"{r} {nf[r]}/8" for r in ('R0', 'HY', 'MCE')))
print("=> the real wage is a MCE-ONLY failure. (Contrast AU_W_G_GAP, N2.3: R0 2 / HY 3 / MCE 6.)\n")

print("=" * 90)
print("T2 -- the gearing, and why NO WAGE COEFFICIENT can be the fix")
print("=" * 90)
src = open(os.path.join(MDL, 'consumption_joint.mod')).read()
def par(p):
    m = re.search(rf'^\s*{p}\s*=\s*([-\d.eE+]+)\s*;', src, re.M)
    return float(m.group(1)) if m else float('nan')
kap, ecm = par('au_w_kappa'), par('au_ecm_pac_w')
print(f"   wage eqn fixed point (all diffs -> 0):   rw* * au_ecm_pac_w = -au_w_kappa * pv* / 100")
print(f"   au_w_kappa = {kap} , au_ecm_pac_w = {ecm}")
print(f"   => rw* = -{kap/ecm/100:.2f} * pv*     <-- a x{kap/ecm/100:.1f} AMPLIFIER of the wage-slack PV\n")
print("   BOTH sides of that ratio are LOCKED:")
print("     au_ecm_pac_w = 0.055  == production lambda_rw_lvl, a CLAUDE.md CLOSED ITEM (do not re-litigate)")
print("     au_w_kappa   = 289.8781 == production kappa_w, a PINNED NORMALISATION guarded by")
print("                    Tier-3 Leg D (asserts kappa_w * lambda_companion = 34.32, 1% band)")
print("   => the wage block cannot be retuned. The fifth candidate is NOT a wage coefficient.\n")

print("=" * 90)
print("T3 -- the ONLY regime-varying input: AU_PV_U, and the MCE-only anchor behind it")
print("=" * 90)
for f in ('consumption_joint', 'consumption_joint_hyb', 'consumption_joint_mce'):
    t = open(os.path.join(MDL, f + '.mod')).read()
    m = re.search(r"name='AU_W'\]\s*\n(.*)", t)
    h = hashlib.md5(m.group(1).strip().encode()).hexdigest()[:12] if m else 'n/a'
    anch = t.count("name='AU_PV_ANCHOR_U'")
    print(f"   {f:<26} AU_W eqn md5 {h}   AU_PV_ANCHOR_U eqn: {anch}")
print("   => the WAGE EQUATION is byte-identical across regimes; the ANCHOR exists in MCE ONLY.\n")
print("   MCE:  AU_PV_U        = 0.02*(au_pvu_live*(AU_U_GAP-X_AU_UREF)/100 - AU_PV_ANCHOR_U) + 0.98*AU_PV_U(+1)")
print("         AU_PV_ANCHOR_U = 0.995*AU_PV_ANCHOR_U(-1) + 0.005*au_pvu_live*(AU_U_GAP-X_AU_UREF)/100")
print("   R0/HY: AU_PV_U is a FROZEN 14-term backward PV literal over lagged states (no anchor).\n")

print(f"{'rho':>8}{'half-life q':>13}{'extracted by Q200':>20}")
for r in (0.995, 0.99, 0.985, 0.98, 0.95, 0.90):
    print(f"{r:>8.3f}{math.log(2)/-math.log(r):>13.1f}{1-r**200:>19.1%}")
print("\n   production rho_pv_anchor = 0.995 (au_pac.mod:1938), CALIBRATED + disclosed:")
print("     (a) 'slow enough to leave <=40q cyclical pricing intact'   -> half-life >> 40 q")
print("     (b) 'parked components FULLY EXTRACTED at any fixed point' -> a t->infinity argument")
print("   ⚠ R70 makes Q200 the ONLY scoreable horizon, where (b) is 63.3% true, not true.")
print("   ⚠ >=95% extraction by Q200 needs half-life <= 46 q, which COLLIDES with (a).\n")

print("=" * 90)
print("T4 -- cross-arm check of the u-gap referencing (SUGGESTIVE, not a pre-registered test)")
print("=" * 90)
def fit(P):
    X = [p[0] for p in P]; Y = [p[1] for p in P]; n = len(X)
    mx = sum(X)/n; my = sum(Y)/n
    b1 = sum((a-mx)*(b-my) for a, b in zip(X, Y))/sum((a-mx)**2 for a in X); b0 = my-b1*mx
    ssr = sum((b-(b0+b1*a))**2 for a, b in zip(X, Y)); sst = sum((b-my)**2 for b in Y)
    return b0, b1, 1-ssr/sst, n
P = [(d[(a,'MCE')]['AU_U_GAP'][1], d[(a,'MCE')]['real_wage'][1]) for a in arms
     if 'AU_U_GAP' in d.get((a,'MCE'), {})]
Q = [(d[(a,'MCE')]['AU_U_GAP'][1], d[(a,'MCE')]['real_wage'][1]) for a in arms
     if a != 'eps_pibar_au' and 'AU_U_GAP' in d.get((a,'MCE'), {})]
for lbl, S in (('all 8 arms', P), ('excl. eps_pibar_au', Q)):
    b0, b1, r2, n = fit(S)
    print(f"   {lbl:<22} real_wage = {b0:+.5f} {b1:+.2f}*U_GAP   R2 = {r2:.4f}  (n={n})")
print("\n   ⚠ eps_pibar_au is the ONLY LR3 arm that shocks the inflation anchor, which reaches the")
print("     wage equation through a SEPARATE term (au_w_anchor*AU_PIBAR/100) and shifts AU_PQ")
print("     permanently (+1.96%) -- a second channel the other seven arms do not have.")
print("   ⚠ That mechanism is real, but the exclusion was PROMPTED BY THE RESIDUAL, not registered")
print("     in advance. R2 = 0.87 is SUGGESTIVE CORROBORATION, NOT a confirmed attribution.")
print("   The structural case does not rest on it: everything else in the chain is byte-identical")
print("   across regimes and locked, and the anchor is the one MCE-only, unlocked object.")
