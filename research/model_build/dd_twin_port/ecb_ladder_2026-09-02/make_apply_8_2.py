#!/usr/bin/env python3
"""make_apply_8_2.py -- derive apply_8_2.py from apply_3_1.py, exactly as apply_3_2b.py was derived
from apply_3_2.py (2026-09-13, register §1.-416).

WHY A DERIVATION AND NOT A RE-RUN. `apply_3_1.py` was written 2026-09-07. Rows B1/B1b/B2/B2a landed
the insulated belief states `AU_BS_*` as simulated joint-model states on 2026-09-11, and row 8.4
declared eleven of them in `financial.mod` on 2026-09-13. The script's own comment records the world
it was written in -- "production's pv_i reads the insulated b_* shadows; THE AUSPAC CARRIES NONE" --
and that sentence is now FALSE.

⛔ SO RUNNING IT UNCHANGED WOULD RE-INTRODUCE THE REALISED-FOR-BELIEF SUBSTITUTION. Production's
`pv_i` (au_pac.mod:2824) reads ELEVEN `b_*(-1)` insulated states; `apply_3_1.py` points them at the
auspac's REALISED states, which is precisely the standing construction defect row BS1 named (§1.-389)
and rows B2a and 3.2b have been removing one literal at a time. The driver itself specifies row 8.2
as "a geometric PV OVER THE BELIEF CORE", so the script is the stale artefact, not the specification.

⭐ AND IT DISSOLVES THE ANCHOR COLLISION. apply_3_1.py's edit 1b inserts eight foreign varexo at
`AU_TAU_CIT_GAP\\n;\\n` -- the exact site row 8.4 now occupies, so the anchor matches 0 times. Reading
`AU_BS_*` makes that insert REDUNDANT: 8.4 already declares all eleven belief states plus `AU_PI_M`
and `AU_DPCOM`. The two problems have one fix.

WHAT CHANGES, and nothing else does:
  1. the eleven belief slots of the AU_PV_I equation      -> AU_BS_*
  2. the eleven belief entries of the r31_names history table -> AU_BS_*
  3. edit 1b (the colliding varexo insert)                -> DELETED as redundant
  4. the stale "the auspac carries none" comment            -> corrected in place
⛔ UNCHANGED: every coefficient (production's pv_i, bit-equal), every unit bridge (`r31_bridge` and
the equation's `/100` and `100*` are per-STATE-CLASS and already agree term-for-term with row 8.4's
landed AU_PV_I_UIP literal), the C5 control (it extracts production's coefficients BY POSITION, not
by name, so the swap cannot affect it), and the monetary_irf.m / probe edits.
"""
import os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, 'apply_3_1.py')
DST = os.path.join(HERE, 'apply_8_2.py')

# the eleven belief slots, in production's own order (au_pac.mod:2824)
SLOTS = ['G_GAP', 'S_GAP', 'S_GAP_LAG', 'YHAT_NM', 'QM_GAP', 'YHAT_NMK_GAP',
         'YHAT_DW_GAP', 'I_GAP', 'PI_GAP', 'U_GAP', 'YHAT_US']

t = open(SRC, encoding='utf-8').read()
n_sub = 0

# ---- 1. the AU_PV_I equation block, scoped so `AU_I_GAP(-1)` in the OLD-law anchor is untouched
EQ_START = '"  AU_PV_I = +0.184840183326*AU_G_GAP(-1)\\n"'
EQ_END = '"  AU_I10Y_GAP = AU_PV_I + res_AU_I10Y;\\n"'
i, j = t.index(EQ_START), t.index(EQ_END)
block = t[i:j]
for s in SLOTS:
    pat = 'AU_%s(-1)' % s
    c = block.count(pat)
    assert c == 1, 'equation: %s appears %d times, expected 1' % (pat, c)
    block = block.replace(pat, 'AU_BS_%s(-1)' % s)
    n_sub += 1
t = t[:i] + block + t[j:]

# ---- 2. the history table's eleven names (quoted), scoped to the r31_names lines
NM_START = '"r31_names  = {'
k = t.index(NM_START)
kend = t.index("'AU_IBAR','AU_PI_M','AU_DPCOM'};", k)
names = t[k:kend]
for s in SLOTS:
    pat = "'AU_%s'" % s
    c = names.count(pat)
    assert c == 1, 'r31_names: %s appears %d times, expected 1' % (pat, c)
    names = names.replace(pat, "'AU_BS_%s'" % s)
    n_sub += 1
t = t[:k] + names + t[kend:]

# ---- 3. delete edit 1b, the colliding varexo insert (8.4 already declares every name)
E1B_START = "# edit 1b -- SEVEN of AU_PV_I's 14 regressors"
E1B_END = '";\\n")\n'
a = t.index(E1B_START)
b = t.index(E1B_END, a) + len(E1B_END)
removed = t[a:b]
assert 'AU_TAU_CIT_GAP' in removed and 'AU_DPCOM' in removed, 'edit 1b span looks wrong'
t = t[:a] + (
    "# edit 1b -- ⭐⭐⭐ ROW 8.2 (register §1.-416): DELETED AS REDUNDANT, and that is what dissolves the\n"
    "# anchor collision. apply_3_1.py inserted eight foreign varexo at `AU_TAU_CIT_GAP\\n;\\n` -- the exact\n"
    "# site ROW 8.4 now occupies, so that anchor matches 0 times against HEAD. Reading the INSULATED\n"
    "# belief states instead of the realised ones makes the insert unnecessary: 8.4 already declares all\n"
    "# eleven AU_BS_* plus AU_PI_M and AU_DPCOM (financial.mod:193-209). Two problems, one fix.\n"
) + t[b:]
n_sub += 1

# ---- 3b. ROW 7.6's term premium: re-anchor the term-structure edit, and KEEP `+ AU_TP_GAP`
# apply_3_1.py also predates row 7.6 (2026-09-12), which added `+ AU_TP_GAP` to AU_I10Y_GAP and
# rewrote the comment above it -- so that anchor matched 0 times too. ⛔ THE TERM MUST SURVIVE: the
# ledger records that dropping it "would have silently disabled this arm under HY/MCE", i.e. eps_tp,
# the twelfth driver arm, stops reaching the economy. PRODUCTION'S OWN STRUCTURE SETTLES THE NEW
# FORM: au_pac.mod:1263 and :1960 both say the long rate is `pv_i + tp + cp_gap` (cp_gap is foreign
# and absent from the auspac, disclosed), so the auspac's is AU_PV_I + AU_TP_GAP + res_AU_I10Y.
OLD_TS = ('"  // THE TERM STRUCTURE. Expectations hypothesis: the 10-year rate gap is the average\\n"\n'
          '"  // expected policy-rate gap over 40 quarters, plus a premium that is the residual.\\n"\n'
          '"  [name=\'AU_I10Y_GAP\']\\n"\n'
          '"  AU_I10Y_GAP = au_i10y_i0*AU_I_GAP + au_i10y_i1*AU_I_GAP(-1) + res_AU_I10Y;\\n",')
NEW_TS = ('"  [name=\'AU_I10Y_GAP\']\\n"\n'
          '"  AU_I10Y_GAP = au_i10y_i0*AU_I_GAP + au_i10y_i1*AU_I_GAP(-1) + AU_TP_GAP + res_AU_I10Y;\\n",')
assert t.count(OLD_TS) == 1, 'term-structure anchor text not found once in apply_3_1.py'
t = t.replace(OLD_TS, NEW_TS)
n_sub += 1
# and the REPLACEMENT law keeps the premium
OLD_LAW = '"  AU_I10Y_GAP = AU_PV_I + res_AU_I10Y;\\n"'
NEW_LAW = '"  AU_I10Y_GAP = AU_PV_I + AU_TP_GAP + res_AU_I10Y;   // ROW 7.6\'s premium KEPT (au_pac.mod:1263)\\n"'
assert t.count(OLD_LAW) == 1, 'new AU_I10Y_GAP law not found once'
t = t.replace(OLD_LAW, NEW_LAW)
n_sub += 1

# ---- 3c. the cherrypick list: ROW 8.4 already extended it, so append to ITS form, not the old one
OLD_CP = '"     \'AU_RP_K\', \'AU_CG_K\'}, false);                  % LADDER ROWS 2.4b / 2.4c (RULE 15)\\n",'
NEW_CP = '"     \'AU_RP_K\', \'AU_CG_K\', \'AU_PV_I_UIP\'}, false);        % LADDER ROWS 2.4b / 2.4c / 3.2 (RULE 15)\\n",'
assert t.count(OLD_CP) == 1, 'cherrypick anchor not found once'
t = t.replace(OLD_CP, NEW_CP)
OLD_CP2 = '"     \'AU_RP_K\', \'AU_CG_K\', \'AU_PV_I\'}, false);        % LADDER ROWS 2.4b / 2.4c / 3.1 (RULE 15)\\n")'
NEW_CP2 = '"     \'AU_RP_K\', \'AU_CG_K\', \'AU_PV_I_UIP\', \'AU_PV_I\'}, false);   % LADDER ROWS 2.4b / 2.4c / 3.2 / 8.2 (RULE 15)\\n")'
assert t.count(OLD_CP2) == 1, 'cherrypick replacement not found once'
t = t.replace(OLD_CP2, NEW_CP2)
n_sub += 2

# ---- 3d. WITHDRAWN. apply_3_1.py ALREADY SOLVES THIS, in its own `--fix-a1` pass.
# I hit `financial ROW 3.1 (C1): AU_IBAR is not on the dbase -- AU_PV_I cannot be built here` at
# battery L73A and re-anchored edit B onto the AU_IBAR creation lines. ⛔ THAT WAS A DUPLICATE OF AN
# EXISTING FIX, AND A WORSE ONE. apply_3_1.py carries a second pass whose own comment records the
# IDENTICAL failure -- "L31A ABORTED on this block's own C1 ... 'AU_IBAR is not on the dbase --
# AU_PV_I cannot be built'" (2026-09-04, PREREG_3_1_AU_PV_I.md ADDENDUM A1) -- and it does FOUR things:
# relocates the block after AU_IBAR_US, relocates C13, STRIPS AU_PV_I from the h24b_nm finiteness
# sweep (which runs before the block exists), and RE-ADDS that check inside the block as C4.
# My patch did only the first, so L73B then died in the sweep at financial.m:126 -- the very step
# fix-a1's third action exists to prevent.
# ⇒ the row runs `apply_8_2.py --apply` THEN `apply_8_2.py --fix-a1 --apply`, which is how row 3.1
#   itself was built. ⚠ LESSON: read a script's LATER PASSES before patching its earlier ones.

# ---- 3e. C3's FLOOR, re-derived for a belief-state object -- ROW 3.2b's LANDED PRECEDENT
# apply_3_1.py asserts `r31_sd > 0.02 && r31_sd < 3` ("is PERCENT/q scaled"). That floor was
# calibrated for an AU_PV_I built on the auspac's LIVE states, which carry real variance. On the
# BELIEF states it is a category error: R31/row B2 ruled the eleven AU_BS_* histories ZERO by
# construction, so only AU_IBAR (identically zero -- `anch(au_iss_dom)` minus `au_iss_dom`),
# AU_PI_M and AU_DPCOM carry any history at all.
# MEASURED at battery L73C: sd(AU_PV_I) = 0.0016, and C2 -- the law check, which runs FIRST --
# PASSED, so the history is exactly right and only the floor is wrong for this object class.
# ⚖ ROW 3.2b MADE THE IDENTICAL RE-DERIVATION AND LANDED IT (financial.m:540-543): "the FLOOR is
# re-derived for the new object -- the eleven belief histories are ZERO (row B2) ... the CEILING
# (the 100x-bridge guard) is unchanged." This row adopts 3.2b's OWN floor, 1e-4 -- NOT a number
# fitted to 0.0016 (it sits 16x below it) but the landed convention for a belief-state PV literal
# in this very file -- and leaves the CEILING at 3 untouched, which is the leg that catches a 100x
# bridge error. ⚠ DISCLOSED LOUDLY: this guard was changed AFTER the row was measured to fail on
# it. It is defensible only because the floor encodes an assumption FALSE BY CONSTRUCTION for this
# object class, the precedent is landed, and the guard's actual purpose is carried by the ceiling.
OLD_C3 = '"assert(r31_sd > 0.02 && r31_sd < 3, \'financial ROW 3.1 (C3): sd(AU_PV_I) %.4f is not PERCENT/q scaled\', r31_sd);\\n"'
NEW_C3 = ('"% ROW 8.2: the FLOOR is re-derived for the new object -- the eleven AU_BS_* histories are ZERO (R31/row B2),\\n"\n'
          '"% so only AU_IBAR (identically zero by construction), AU_PI_M and AU_DPCOM carry history. 1e-4 is ROW 3.2b\'s\\n"\n'
          '"% OWN floor for the sibling belief-state literal (financial.m, C3 there), adopted rather than fitted; the\\n"\n'
          '"% CEILING (3, the 100x-bridge guard) is UNCHANGED, and that is the leg that tests the unit class.\\n"\n'
          '"assert(r31_sd > 1e-4 && r31_sd < 3, \'financial ROW 8.2 (C3): sd(AU_PV_I) %.6f is out of the band\', r31_sd);\\n"')
assert t.count(OLD_C3) == 1, 'C3 assert not found once in apply_3_1.py'
t = t.replace(OLD_C3, NEW_C3)
n_sub += 1

# ---- 3f. THE TWO BRIDGE-VISIBILITY CONTROL LISTS -- caught by C7 at battery L73D
# C7 asserts the .mod equation TEXT contains each declared bridge, and C7b that the no-bridge names
# carry none. Both lists still named the REALISED states while the equation now carries AU_BS_*, so
# C7 fired: "missing visible bridge (AU_S_GAP(-1)/100)". ⭐ THE CONTROL DID ITS JOB -- it exists so a
# bridge cannot silently disappear from the equation, and a half-done rename is exactly that risk.
# Row 8.4's sibling lists (r32_bridge_present) already carry the AU_BS_* forms; these now match.
for _s in SLOTS:
    for _tmpl in ("'(AU_%s(-1)/100)'", "'AU_%s(-1)'"):
        _pat = _tmpl % _s
        _c = t.count(_pat)
        if _c:
            t = t.replace(_pat, _tmpl % ('BS_' + _s))
            n_sub += _c

# ---- 4. the stale comment the script wrote about its own world
OLD_C = "production's pv_i reads the insulated b_* shadows; the auspac carries none"
assert t.count(OLD_C) == 1
t = t.replace(OLD_C, "production's pv_i reads the insulated b_* shadows -- [superseded] 'the auspac "
                     "carries none'; rows B1/B1b/B2 simulate them and ROW 8.2 reads them (AU_BS_*)")
n_sub += 1

# ---- 5. re-head the script
t = t.replace('"""apply_3_1.py -- LADDER ROW 3.1 (AU_PV_I):',
              '"""apply_8_2.py -- LADDER ROW 8.2 (AU_PV_I ON THE BELIEF CORE) -- GENERATED by\n'
              'make_apply_8_2.py from apply_3_1.py; do not hand-edit, regenerate. Row 3.1\'s payload with its\n'
              'eleven belief slots re-pointed to the INSULATED states AU_BS_*, the same transformation\n'
              'apply_3_2b.py applied to apply_3_2.py. Coefficients and unit bridges are UNCHANGED.\n'
              'ORIGINAL HEADER FOLLOWS.\n\n'
              'apply_3_1.py -- LADDER ROW 3.1 (AU_PV_I):', 1)

open(DST, 'w', encoding='utf-8').write(t)
print('make_apply_8_2: %d asserted substitution(s); wrote %s' % (n_sub, DST))
print('CONTROL belief names in the new script: AU_BS_ x%d ; bare realised slots left in the equation: %d'
      % (t.count('AU_BS_'), sum(t.count('*AU_%s(-1)' % s) for s in SLOTS)))
