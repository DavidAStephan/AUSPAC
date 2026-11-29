#!/usr/bin/env python3
"""review 2026-11-29 F05: the R0 expected-policy-rate sum AU_PV_I on THIS quarter's information.

Run as: python3 F05.py <path to a joint .mod>   (edits the generated joint text in place)

The stored literal is the reference's pv_i (archive/au_pac.mod:2825), minted by archive/aux/build_pv_var.m as
    pv(t) = h' z(t-1) + ibar(t-1),   h' = (1-kappa_10) e_i' (I - kappa_10 Phi)^{-1} Phi,   kappa_10 = 0.97
(the discounted sum of the expected policy-rate gap from quarter t on, on LAST quarter's belief states). So the ten-year yield
AU_I10Y_GAP = AU_PV_I + AU_TP_GAP + res does not move in the quarter of a policy-rate move. ECB-MC's long-rate expectation loads
the current states (U2_STN_E10Y_VE, the ..._0 loadings), AUSPAC's forward regimes use (1/40)*(AU_I_GAP + AU_I_GAP(+1) + ...),
and row UF's AU_PV_FRB is on current states.

The current-dated sum needs no companion matrix: (I - k Phi)^{-1} = I + k (I - k Phi)^{-1} Phi, so
    h0' = (1-k) e_i' (I - k Phi)^{-1} = (1-k) e_i' + k h'
    AU_PV_I(t) = (1-k)*AU_I_GAP(t) + k*[the stored loadings on the states at t] + (AU_IBAR(t) - au_iss_dom)
EXACT for the stored literal (the neutral-rate anchor keeps its unit loading, the closed +1 PV restriction, untouched).
All fourteen states keep their unit bridges (/100, 100*) as they stand. AU_I_GAP(t) is predetermined up to its own shock
(the rule reads lags only), so no new simultaneity with the policy rule.
F05_VARIANT=a (DEFAULT) the exact re-dating above.  F05_VARIANT=b  pure re-dating (drop the (-1), no (1-k)/k step): comparison only.
"""
import os, re, sys

p = sys.argv[1]
t = open(p).read()
V = os.environ.get('F05_VARIANT', 'a')
assert V in ('a', 'b'), f'F05: unknown variant {V}'
K = 0.97   # kappa_10, archive/au_pac.mod:1263 and archive/aux/build_pv_var.m:28 (the discount the literal was minted with)

m = re.findall(r'(?m)^\tAU_PV_I =  ([^\n]*);$', t)
assert len(m) == 1, f'F05: expected exactly one AU_PV_I equation, found {len(m)}'
rhs = m[0]
assert '//' not in rhs and '(+' not in rhs, 'F05: the AU_PV_I line is not the plain backward literal'
old_line = '\tAU_PV_I =  ' + rhs + ';'
assert t.count(old_line) == 1
ib = '+1.000000000000*(AU_IBAR(-1)-au_iss_dom)'
assert rhs.count(ib) == 1, 'F05: the neutral-rate anchor leg is not there exactly once'
assert rhs.count('+0.206162049959*AU_I_GAP(-1)') == 1, 'F05: the policy-rate loading 0.206162049959*AU_I_GAP(-1) is not there exactly once'
assert rhs.count('(-1)') == 14, f'F05: expected 14 lagged states, found {rhs.count("(-1)")}'
gap = rhs.replace(ib, '')
assert gap.count('(-1)') == 13
gap0 = gap.replace('(-1)', '')            # the thirteen gap states at t
ib0 = '+1.000000000000*(AU_IBAR-au_iss_dom)'
if V == 'a':
    new_rhs = f'{1-K:.2f}*AU_I_GAP+{K:.2f}*({gap0}){ib0}'
else:
    new_rhs = gap0 + ib0
assert '(-1)' not in new_rhs
note = ('\t// review 2026-11-29 F05: AU_PV_I on THIS quarter\'s states (was all at (-1): the ten-year yield read the policy rate a quarter late). '
        'Exact re-dating of the ported literal: h0 = (1-k)*e_i + k*h, k = kappa_10 = 0.97 (archive/aux/build_pv_var.m); '
        'the neutral-rate anchor keeps loading 1; unit bridges unchanged.\n')
tag = "\t[blockname='',name='AU_PV_I']\n"
assert t.count(tag + old_line) == 1, 'F05: the AU_PV_I tag line does not sit directly above its equation'
t = t.replace(tag + old_line, note + tag + '\tAU_PV_I =  ' + new_rhs + ';')
# the reader is untouched and must still be there once
assert len(re.findall(r'(?m)^\tAU_I10Y_GAP =  AU_PV_I\+AU_TP_GAP\+res_AU_I10Y;$', t)) == 1, 'F05: the AU_I10Y_GAP reader has moved'
open(p, 'w').write(t)
print(f'F05 variant {V}: AU_PV_I re-dated to current-quarter states (1 equation, 1 comment line)')
