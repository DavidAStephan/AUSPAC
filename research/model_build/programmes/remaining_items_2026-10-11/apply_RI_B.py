#!/usr/bin/env python3
"""apply_RI_B.py -- ROW RI.B (PREREG_RI_B.md): the forward UIP present value in every FIN-ON forward build (MCE and HY) loses its
slow anchor term. AU_PV_I_UIP = (1-b)*(diff - AU_PV_ANCHOR_UIP) + b*AU_PV_I_UIP(+1)  ->  (1-b)*diff + b*AU_PV_I_UIP(+1).
AU_PV_ANCHOR_UIP stays DECLARED and DEFINED but UNREAD by the PV -- disclosed, not deleted (the AU_PV_ANCHOR_U precedent,
build_joint_mce.m ROW N2.2g), so the forward models' variable set and every solver map are unchanged. R0 (consumption_joint.mod)
is not touched: the R0 law is the belief-core literal, which this generator replaces only in the forward builds.
Usage: python3 apply_RI_B.py [--root <auspac dir>] [--dry]. One edit in auspac/model/build_joint_mce.m, anchored once; refuses a second run.
"""
import argparse, os, sys
ap = argparse.ArgumentParser(); ap.add_argument('--root', default=os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', '..', 'auspac'))
ap.add_argument('--dry', action='store_true'); a = ap.parse_args()
p = os.path.join(os.path.abspath(a.root), 'model', 'build_joint_mce.m')
s = open(p, encoding='utf-8').read()
if 'ROW RI.B' in s: sys.exit('apply_RI_B: sentinel ROW RI.B already present in %s -- refusing a second run' % p)
old = "    lines{hitu} = sprintf('\\tAU_PV_I_UIP =  (1-%.16g)*(%s-AU_PV_ANCHOR_UIP)+%.16g*AU_PV_I_UIP(+1);', beta_uip, diffu, beta_uip);\n"
n = s.count(old); assert n == 1, 'apply_RI_B: anchor found %dx in %s' % (n, p)
new = ("    % ⭐ ROW RI.B (2026-10-11, register §1.-790, PREREG_RI_B.md): the UIP PV prices the rate differential WITHOUT the slow anchor. The\n"
       "    % reference's rho_pv_anchor = 0.995 (half-life ~138 q) exists to extract PARKED components under permanent shocks; on the dd model the\n"
       "    % differential is already net of the inflation target (AU_I_AU = AU_I_GAP + AU_IBAR + AU_PITAR_EFF) and parks at <= 0.003 pp_ann on the\n"
       "    % walled permanent arms (LR1/LR2/LR4), while under a transitory shock the anchor's memory WAS the forward RER's late tail (126-153 per cent of\n"
       "    % the RER at Q100-Q190 under W2's +100 bp; RER late/peak 4.8e-2) and absorbed 10-30 per cent of the cyclical FX pricing by Q8-Q20 (RI.B\n"
       "    % evidence ri_b_mce_legs_*). AU_PV_ANCHOR_UIP stays DEFINED but UNREAD BY THE PV -- disclosed, not deleted (AU_PV_ANCHOR_U precedent).\n"
       "    lines{hitu} = sprintf('\\tAU_PV_I_UIP =  (1-%.16g)*%s+%.16g*AU_PV_I_UIP(+1);', beta_uip, diffu, beta_uip);\n")
s2 = s.replace(old, new)
if a.dry: print('apply_RI_B: DRY -- would edit %s (1 anchor)' % p); sys.exit(0)
open(p, 'w', encoding='utf-8').write(s2); print('apply_RI_B: edited %s (1 anchor, sentinel ROW RI.B)' % p)
