#!/usr/bin/env python3
"""ROW N1.0b / PRINCIPAL RULING R69 (register 1.-464) — WIRE the typed growth constants
au_g_* to the AUSPAC's own derived BGP (auspac_bgp_rate) instead of production's g_*.

Seven sites across five block builders. Every anchor asserted EXACTLY ONCE.
  python3 .../apply_N1_0b_wire.py --root <tree> [--revert]
"""
import argparse, sys, pathlib

HDR = ("%% ROW N1.0b (PRINCIPAL RULING R69, register §1.-464): the auspac's OWN balanced-growth rate.\n"
       "%% Production's g_* is a DIFFERENT economy's number (g_prod+g_pop = 0.75); the auspac projects on the\n"
       "%% RBA's long-run productivity assumption plus its own derived labour supply. Carrying production's\n"
       "%% here while auspac_baseline's gder projected on the auspac's own parked AU_K_DW_G at -0.0019 and put a\n"
       "%% LINEAR drift into the accumulating AU_Q_NM_DEM_L (ROW N1.6). DERIVED, NEVER TYPED.\n")

EDITS = [
 # 1. business_inv
 ('auspac/blocks/business_inv.m',
  "set_param_value('au_g_ib', pprod('g_ib'));\nassert(abs(pval('au_g_ib') - pprod('g_ib')) < 1e-12, ...\n    'business_inv STEP L1: au_g_ib did not land production''s g_ib.');",
  HDR.replace('%%','%') +
  "g_bgp_n10b = auspac_bgp_rate();\nset_param_value('au_g_ib', g_bgp_n10b);\nassert(abs(pval('au_g_ib') - g_bgp_n10b) < 1e-12, ...\n    'business_inv STEP L1: au_g_ib did not land the auspac''s derived BGP rate (ROW N1.0b / R69).');"),
 # 2. exports (five entries in one struct)
 ('auspac/blocks/exports.m',
  "    'au_g_x',       pprod('g_x'), ...",
  "    'au_g_x',       auspac_bgp_rate(), ...   % ROW N1.0b / R69: the auspac's own BGP, not production's g_x"),
 ('auspac/blocks/exports.m',
  "    'au_g_c',       pprod('g_c'), ...\n    'au_g_ib',      pprod('g_ib'), ...\n    'au_g_ih',      pprod('g_ih'), ...\n    'au_g_g',       pprod('g_g'), ...",
  "    'au_g_c',       auspac_bgp_rate(), ...   % ROW N1.0b / R69 (four entries): the auspac's own BGP\n    'au_g_ib',      auspac_bgp_rate(), ...\n    'au_g_ih',      auspac_bgp_rate(), ...\n    'au_g_g',       auspac_bgp_rate(), ..."),
 # 3. fiscal port_g
 ('auspac/blocks/fiscal.m',
  "port_g = struct('au_ecm_pac_g', pprod('b0_g'), 'au_g_pac_L1', pprod('rho_g'), 'au_g_g', pprod('g_g'));",
  "port_g = struct('au_ecm_pac_g', pprod('b0_g'), 'au_g_pac_L1', pprod('rho_g'), 'au_g_g', auspac_bgp_rate());   % ROW N1.0b / R69: au_g_g is the auspac's own BGP"),
 # 4. imports
 ('auspac/blocks/imports.m',
  "    'au_g_m',       pprod('g_m'), ...",
  "    'au_g_m',       auspac_bgp_rate(), ...   % ROW N1.0b / R69: the auspac's own BGP, not production's g_m"),
 # 5. fiscal b1map — third column names the SOURCE so the assert stays meaningful
 ('auspac/blocks/fiscal.m',
  "b1map = {'g_y','au_g_y'; 'g_g','au_g_g'; 'rho_nt','au_rho_nt'};\nb1worst = 0; b1worstname = '';\nfor k = 1:size(b1map, 1)\n    set_param_value(b1map{k,2}, pprod_e(b1map{k,1}));\n    d = abs(pval(b1map{k,2}) - pprod_e(b1map{k,1}));",
  "% ROW N1.0b / R69: a THIRD column names each entry's SOURCE. The growth rates take the auspac's own\n% derived BGP; everything else stays production's, and the worst-diff assert below still checks that\n% each landed the source it was supposed to.\nb1map = {'g_y','au_g_y','bgp'; 'g_g','au_g_g','bgp'; 'rho_nt','au_rho_nt','prod'};\nb1worst = 0; b1worstname = '';\nfor k = 1:size(b1map, 1)\n    if strcmp(b1map{k,3}, 'bgp'), b1tgt = auspac_bgp_rate(); else, b1tgt = pprod_e(b1map{k,1}); end\n    set_param_value(b1map{k,2}, b1tgt);\n    d = abs(pval(b1map{k,2}) - b1tgt);"),
 # 6. fiscal d8map
 ('auspac/blocks/fiscal.m',
  "d8map = {'rho_nmk','au_rho_nmk'; 'beta_nmk_xed','au_beta_nmk_xed'; 'beta_nmk_c','au_beta_nmk_c'; ...\n         'w_qn_nmk','au_w_qn_nmk'; 'kappa_qk_g','au_kappa_qk_g'; 'g_y','au_g_y'};",
  "% ROW N1.0b / R69: g_y takes the auspac's own derived BGP (third column), the rest stay production's.\nd8map = {'rho_nmk','au_rho_nmk','prod'; 'beta_nmk_xed','au_beta_nmk_xed','prod'; 'beta_nmk_c','au_beta_nmk_c','prod'; ...\n         'w_qn_nmk','au_w_qn_nmk','prod'; 'kappa_qk_g','au_kappa_qk_g','prod'; 'g_y','au_g_y','bgp'};"),
 # 7. supply l2map
 ('auspac/blocks/supply.m',
  "l2map = {'delta_k','au_delta_k'; 'g_y','au_g_y'; 'g_ib','au_g_ib'};\nl2worst = 0; l2worstname = '';\nfor k = 1:size(l2map,1)\n    set_param_value(l2map{k,2}, pprod(l2map{k,1}));\n    d = abs(pval(l2map{k,2}) - pprod(l2map{k,1}));",
  "% ROW N1.0b / R69: the growth rates take the auspac's own derived BGP (third column names the source);\n% delta_k stays production's. The worst-diff control below is unchanged in meaning.\nl2map = {'delta_k','au_delta_k','prod'; 'g_y','au_g_y','bgp'; 'g_ib','au_g_ib','bgp'};\nl2worst = 0; l2worstname = '';\nfor k = 1:size(l2map,1)\n    if strcmp(l2map{k,3}, 'bgp'), l2tgt = auspac_bgp_rate(); else, l2tgt = pprod(l2map{k,1}); end\n    set_param_value(l2map{k,2}, l2tgt);\n    d = abs(pval(l2map{k,2}) - l2tgt);"),
]

def main():
    ap = argparse.ArgumentParser(); ap.add_argument('--root', required=True); ap.add_argument('--revert', action='store_true')
    a = ap.parse_args(); touched = {}
    pairs = [(f, b, x) for f, x, b in EDITS] if a.revert else EDITS
    for i, (rel, old, new) in enumerate(pairs, 1):
        p = pathlib.Path(a.root) / rel
        s = touched.get(p, p.read_text())
        n = s.count(old)
        if n != 1: sys.exit(f'apply_N1_0b_wire: anchor {i} ({rel}) matched {n} times (expected 1) — REFUSING.')
        touched[p] = s.replace(old, new)
    for p, s in touched.items(): p.write_text(s)
    print(f'apply_N1_0b_wire: {"REVERTED" if a.revert else "APPLIED"} {len(EDITS)}/{len(EDITS)} anchors across {len(touched)} files')

if __name__ == '__main__': main()
