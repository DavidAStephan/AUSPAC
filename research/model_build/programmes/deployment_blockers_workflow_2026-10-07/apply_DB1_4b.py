#!/usr/bin/env python3
"""apply_DB1_4b.py -- ROW DB1.4 re-scoped under R195 (register §1.-753; the first attempt §1.-739): (1) the seven `kind ll` gap components of
the four confirmed hosts become `kind dl` (as apply_DB1_4.py); (2) the employment host's two estimated coefficients are HELD at their record
values (au_n_pac_L1 0.7979630648079559, au_n_dy 0.2313605526606332; L169A, §1.-588) so the re-minted `pe_n_hat` regressor cannot move an
estimated value through the conditional NLS (verifier read (a) on the first attempt): employment.m gains a HOLD_N switch, ON, with the
native and conditional fits still printed as comparators and the block report tagging both coefficients HELD (R195). (3) nothing else:
the investment pairing is left as built (R195 (2c)). Anchors asserted once; sentinel 'ROW DB1.4'. Usage: apply_DB1_4b.py [--root <auspac dir>] [--dry]"""
import sys, os
root = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', '..', 'auspac')
if '--root' in sys.argv: root = sys.argv[sys.argv.index('--root') + 1]
dry = '--dry' in sys.argv
EDITS = {'consumption.mod': [('AU_I_GAP', 'pe_i_gap'), ('AU_PI_GAP', 'pe_pi_gap'), ('AU_YH_RATIO', 'pe_yh'), ('AU_TAU_PAYG_GAP', 'pe_c_tau')],
         'employment.mod': [('AU_N_HAT', 'pe_n_hat')], 'business_inv.mod': [('AU_IB_NM_HAT', 'pe_ibhat')], 'prices.mod': [('AU_PQ_HAT', 'pe_pq_hat')]}
n = 0
for f, comps in EDITS.items():
    p = os.path.join(root, 'blocks', f); s = open(p).read(); assert 'ROW DB1.4' not in s, f'sentinel in {f}'
    for comp, aux in comps:
        a = f"  component {comp};\n    auxname {aux};\n    kind ll;\n"
        b = (f"  component {comp};\n    auxname {aux};\n"
             f"    kind dl;   // ROW DB1.4 (R195, register §1.-753; first attempt §1.-739): was ll. A level member of this block's var_model; dl mints the\n"
             f"               // forecast of its future CHANGES (BDT A.74); the EC on the full target keeps its level pull (§1.-74). The ll form double-counted\n"
             f"               // the gap (S > 0 at §1.-738); the mining host's own dl form is the precedent (archive/aux/aux_business_inv_m.mod:238-245).\n")
        k = s.count(a); assert k == 1, f'anchor {comp} in {f}: {k}'; s = s.replace(a, b); n += 1
    if not dry: open(p, 'w').write(s)
# the employment hold
p = os.path.join(root, 'blocks', 'employment.m'); s = open(p).read(); assert 'HOLD_N' not in s, 'hold already present'
a1 = "L1_live = pprod('b1_n'); L1_tag = sprintf('b1_n, ported (ROW L1: conditional NLS %+.4f, t %.2f < 1.96)', cL1, tL1);\n"
a2 = "if abs(tdy) >= 1.96, dy_live = cdy; dy_tag = sprintf('ESTIMATED (ROW L1, R89: NLS conditional on the fixed EC speed, t %.2f; ROW DP5 R142: regressor dlog AU_Q_NM, market"
assert s.count(a1) == 1 and s.count(a2) == 1
s = s.replace(a1, "% ⚖ ROW DB1.4 / R195 (register §1.-753): HOLD_N holds the two estimated host coefficients at their record values (L169A, §1.-588) while the\n"
                  "%   belief hat is re-minted (`kind dl`), because the conditional NLS reads pe_n_hat as a regressor and would otherwise move an estimated\n"
                  "%   value through a specification row (verifier read (a), §1.-739). The native and conditional fits below are still computed and printed\n"
                  "%   as comparators; re-opening the estimation is its own row under R89.\n"
                  "HOLD_N = true; HOLD_L1 = 0.7979630648079559; HOLD_DY = 0.2313605526606332;\n" + a1, 1)
i = s.find(a2); j = s.find('\n', i) + 1
s = s[:j] + ("if HOLD_N\n    L1_tag = sprintf('HELD at the record value (R195, §1.-753; conditional NLS here %+.4f, t %.2f)', cL1, tL1); L1_live = HOLD_L1;\n"
             "    dy_tag = sprintf('HELD at the record value (R195, §1.-753; conditional NLS here %+.4f, t %.2f)', cdy, tdy); dy_live = HOLD_DY;\n"
             "end\n") + s[j:]
if not dry: open(p, 'w').write(s)
print(f'apply_DB1_4b: {"DRY RUN -- " if dry else ""}{n} kind switches in 4 block files; employment.m HOLD_N inserted; root {root}')
