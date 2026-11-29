#!/usr/bin/env python3
"""review 2026-11-29 F03: the three household balance-sheet stocks are ratios to ACTUAL nominal non-property income.

Run as: python3 F03.py <path to a joint .mod>   (edits the generated joint text in place)
F03_VARIANT=a (DEFAULT, the supported form, Tier D F03a)  only step 1, the denominator's missing leg;
F03_VARIANT=b  steps 1 and 2: NOT supported (Tier D F03b: a new R0 long-run FAIL, eps_s AU_M -0.0108 against 0.01,
and eps_s AU_HH_COR -0.0121 from -0.0109); kept for the record only.

Row HH3 (R458, register 1.-1194) defines each stock as a = A/(4*P*Y), A the nominal stock, P*Y nominal non-property
income a quarter, and Y = exp(AU_ELS_L + AU_HH_YNP): AU_HH_YNP is real income PER EFFICIENCY UNIT of labour
(AU_WB_L = log(AU_HH_DIR) - AU_ELS_L), so real income growth is d AU_HH_YNP + d AU_ELS_L. Linearised around trend
nominal growth au_hh_g:
    a = a(-1)/(1+g) - A0*(d YNP + (d ELS_L - g_real) + inflation) + A0*(nominal revaluation) + (F/(P*Y))/4
The landed laws carry d YNP only. Two legs are missing:
  1 the DENOMINATOR: d AU_ELS_L. A step in efficiency or population raises income one for one and never diluted a
    stock; the laws moved the ratios with the transitory dip of income per efficiency unit instead (wrong sign on
    impact). Added to all three laws as (diff(AU_ELS_L) - au_g_y/100): the trend real growth is inside au_hh_g.
  2 the FLOWS: AU_HH_NLF, AU_HH_IFT and log(AU_IH)-AU_ELS_L are per efficiency unit (ratios to TREND income), the
    stocks are ratios to ACTUAL income. F/(P*Y) = (flow per efficiency unit) - F0*AU_HH_YNP to first order, with
    F0/4 = A0*g/(1+g) (housing: A0*(g+dep)/(1+g)) the steady flow the law's own decay implies (CALIBRATED by the
    law's stock-flow identity, not a new data moment). Without it a permanent change of income per efficiency unit
    leaves every ratio where it was in the long run; with it the ratio moves by -A0 times the change.
INTENDED asymmetries, left as they are (apply_HH3.py v2, points a and c): liquid assets net of debt are NOMINAL
claims (eroded by total inflation, which keeps the trend-inflation arm super-neutral against the nominal interest
flows); illiquid financial assets and housing are REAL assets (their value moves with prices: no inflation leg, real
revaluation only). ECB-MC accumulates nominal levels with no price indexation and deflates once; v1 of the row did
that for illiquid assets and it was reversed for cause. No ruling is reversed by this patch.
"""
import os, re, sys

p = sys.argv[1]
t = open(p).read()
V = os.environ.get('F03_VARIANT', 'a')
assert V in ('a', 'b'), f'F03: unknown variant {V}'


def once(old, new, what):
    global t
    n = t.count(old)
    assert n == 1, f'F03: expected exactly one "{old}" ({what}), found {n}'
    t = t.replace(old, new)


for nm in ('au_g_y', 'au_hh_g', 'au_hh_dep', 'au_hh_nla0', 'au_hh_ifa0', 'au_hh_ha0'):
    assert len(re.findall(r'(?m)^' + nm + r' = [^;\n]+;', t)) == 1, f'F03: {nm} is not assigned exactly once'
assert len(re.findall(r'(?m)^\tAU_ELS_L =  ', t)) == 1, 'F03: AU_ELS_L is not an endogenous level with one equation'

ELS = '(diff(AU_ELS_L)-au_g_y/100)'   # efficiency-labour growth less trend real growth; au_g_y is PERCENT a quarter, the logs are fractions
C1 = '   // review 2026-11-29 F03: the denominator is ACTUAL income, so efficiency-labour growth (less trend, /100 bridge) dilutes the ratio'
C2 = '; the flow is converted from per efficiency unit to per unit of actual income (-F0*AU_HH_YNP, F0/4 = A0*g/(1+g))'
C = C1 + (C2 if V == 'b' else '')

# --- liquid assets net of debt (nominal claims: total inflation stays)
fl = '+AU_HH_NLF/4;' if V == 'a' else '+(AU_HH_NLF-4*au_hh_nla0*au_hh_g/(1+au_hh_g)*AU_HH_YNP)/4;'
once('\tAU_HH_NLA =  AU_HH_NLA(-1)/(1+au_hh_g)-au_hh_nla0*(AU_HH_YNP-AU_HH_YNP(-1)+diff(log(AU_PQ)))+AU_HH_NLF/4;\n',
     '\tAU_HH_NLA =  AU_HH_NLA(-1)/(1+au_hh_g)-au_hh_nla0*(AU_HH_YNP-AU_HH_YNP(-1)+' + ELS + '+diff(log(AU_PQ)))' + fl + C + '\n',
     'the liquid-assets law')

# --- illiquid financial assets (real assets: real revaluation, no inflation leg)
fl = '+AU_HH_IFT/4;' if V == 'a' else '+(AU_HH_IFT-4*au_hh_ifa0*au_hh_g/(1+au_hh_g)*AU_HH_YNP)/4;'
once('\tAU_HH_IFA =  AU_HH_IFA(-1)/(1+au_hh_g)+au_hh_ifa0*(au_fw_ve*(AU_I_COE_GAP-AU_I_COE_GAP(-1))+au_fw_vb*(AU_I10Y_GAP-AU_I10Y_GAP(-1))-(AU_HH_YNP-AU_HH_YNP(-1)))+AU_HH_IFT/4;\n',
     '\tAU_HH_IFA =  AU_HH_IFA(-1)/(1+au_hh_g)+au_hh_ifa0*(au_fw_ve*(AU_I_COE_GAP-AU_I_COE_GAP(-1))+au_fw_vb*(AU_I10Y_GAP-AU_I10Y_GAP(-1))-(AU_HH_YNP-AU_HH_YNP(-1))-' + ELS + ')' + fl + C + '\n',
     'the illiquid-assets law')

# --- housing (real asset: real house-price growth, no inflation leg)
fl = '+au_hh_sih*(log(AU_IH)-AU_ELS_L)/4;' if V == 'a' else '+(au_hh_sih*(log(AU_IH)-AU_ELS_L)-4*au_hh_ha0*(au_hh_g+au_hh_dep)/(1+au_hh_g)*AU_HH_YNP)/4;'
once('\tAU_HH_HA =  AU_HH_HA(-1)*(1-au_hh_dep)/(1+au_hh_g)+au_hh_ha0*(AU_DLN_PH-(AU_HH_YNP-AU_HH_YNP(-1)))+au_hh_sih*(log(AU_IH)-AU_ELS_L)/4;\n',
     '\tAU_HH_HA =  AU_HH_HA(-1)*(1-au_hh_dep)/(1+au_hh_g)+au_hh_ha0*(AU_DLN_PH-(AU_HH_YNP-AU_HH_YNP(-1))-' + ELS + ')' + fl + C + '\n',
     'the housing law')

open(p, 'w').write(t)
print(f'F03 (variant {V}): three household stock laws edited (efficiency-labour dilution' + (', flows on actual income' if V == 'b' else '') + ')')
