#!/usr/bin/env python3
"""apply_SP_M8.py -- ROW SP.M8 (PREREG_SP_M8.md; RULING R311, register §1.-961): the capital stocks keep their EXACT perpetual-inventory identity (pilot
WALL 7) but each is anchored to ITS OWN ABS 5204 sector stock in the last benchmark year -- June 2025 (2025Q2): AU_KB -> the market sector (k_market),
AU_KH -> dwellings (k_dwellings), AU_KB_NM -> the non-mining market sector (k_nonmining_market), data/market_sector_capital.csv -- and back-cast by the
identity's exact inverse, forward from the anchor as before; the first finite quarter is unchanged. Replaces the ONE anchor in the first quarter on ABS total
non-farm capital x fixed 2025 shares. No equation, parameter or declaration change. Usage: apply_SP_M8.py [--root <auspac>] [--dry]."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; E = {}
def rep(rel, old, new):
    s = E.get(rel) or (root / rel).read_text(encoding='utf-8'); n = s.count(old); assert n == 1, 'apply_SP_M8: %s anchor %dx: %r' % (rel, n, old[:80]); E[rel] = s.replace(old, new)
BD = 'data/build_dbase.m'
assert 'ROW SP.M8' not in (root / BD).read_text(encoding='utf-8'), 'apply_SP_M8: sentinel present'
rep(BD, "AU_KB   = pim_stock(AU_IB_M + AU_IB_NM, delta_k, (1 - sh_dw)*kabs_q);\nAU_KH   = pim_stock(AU_IH,              delta_h, sh_dw       *kabs_q);\n",
        "% ⭐ ROW SP.M8 (register §1.-961/-962, R311): each stock ANCHORED AT THE LAST BENCHMARK YEAR to its OWN ABS 5204 sector stock (June 2025 = 2025Q2;\n"
        "% data/market_sector_capital.csv, $m CVM -> $bn) and back-cast by the identity's exact inverse -- the launch level IS the data whatever the flows.\n"
        "% [superseded 2026-10-22, row SP.M8] pim_stock(..., (1 - sh_dw)*kabs_q) / (..., sh_dw*kabs_q): ONE anchor in the FIRST quarter on total non-farm\n"
        "% capital x fixed 2025 shares (business 1.23 x the market sector in 1994, dwellings 0.81).\n"
        "m8_C = readtable(fullfile(root, '..', '..', 'data', 'market_sector_capital.csv'));\n"
        "m8_a = find(mk == 2025*4 + 1, 1);   % 2025Q2, the June 2025 benchmark\n"
        "assert(~isempty(m8_a) && any(m8_C.year == 2025), 'build_dbase ROW SP.M8: no 2025Q2 panel quarter or no 2025 sector stock');\n"
        "m8_v = @(col) m8_C.(col)(m8_C.year == 2025) / M_PER_BN;\n"
        "AU_KB   = pim_stock_end(AU_IB_M + AU_IB_NM, delta_k, m8_v('k_market'), m8_a, (1 - sh_dw)*kabs_q);\n"
        "AU_KH   = pim_stock_end(AU_IH,              delta_h, m8_v('k_dwellings'), m8_a, sh_dw*kabs_q);\n")
rep(BD, "AU_KB_NM  = pim_stock(AU_IB_NM, delta_k, sh_nm*kabs_q);\n",
        "AU_KB_NM  = pim_stock_end(AU_IB_NM, delta_k, m8_v('k_nonmining_market'), m8_a, sh_nm*kabs_q);   % ROW SP.M8: anchored at June 2025\n"
        "fprintf('build_dbase ROW SP.M8: stocks anchored at 2025Q2 -- KB %.1f KH %.1f KB_NM %.1f $bn; first quarter vs the old anchor: KB %.3f KH %.3f KB_NM %.3f\\n', ...\n"
        "    AU_KB(m8_a), AU_KH(m8_a), AU_KB_NM(m8_a), AU_KB(find(isfinite(AU_KB),1))/((1-sh_dw)*kabs_q(find(isfinite(AU_KB),1))), ...\n"
        "    AU_KH(find(isfinite(AU_KH),1))/(sh_dw*kabs_q(find(isfinite(AU_KH),1))), AU_KB_NM(find(isfinite(AU_KB_NM),1))/(sh_nm*kabs_q(find(isfinite(AU_KB_NM),1))));\n")
rep(BD, "function y = align_on(src_keys, src_vals, tgt_keys)\n",
        "function K = pim_stock_end(I, delta, anchor_level_bn, ia, start_bn)\n"
        "% ⭐ ROW SP.M8 (R311): the pim_stock identity K(t) = (1-delta)K(t-1) + I(t), anchored at quarter ia to anchor_level_bn and run FORWARD from it and\n"
        "% BACKWARD by its exact inverse K(t-1) = (K(t) - I(t))/(1-delta); the first finite quarter is the old one (first quarter with both I and start_bn).\n"
        "K  = nan(size(I));\n"
        "ok = find(isfinite(I) & isfinite(start_bn));\n"
        "assert(~isempty(ok) && ia > ok(1) && all(isfinite(I(ok(1)+1:ia))), 'pim_stock_end: the anchor quarter is not inside a finite flow window');\n"
        "K(ia) = anchor_level_bn;\n"
        "for t = ia:-1:ok(1)+1, K(t-1) = (K(t) - I(t))/(1 - delta); end\n"
        "for t = ia+1:numel(I)\n"
        "    if isfinite(I(t)) && isfinite(K(t-1)), K(t) = (1 - delta)*K(t-1) + I(t); end\n"
        "end\n"
        "end\n\n"
        "function y = align_on(src_keys, src_vals, tgt_keys)\n")
rep('model/pf_termpe.m', "% a 14-quarter half-life needs ec = 0.028882, which is below EVERY live ec, and even across all\n"
     "% ten au_ecm_pac_* (four of which are no longer MCE hosts) the band tops out at 9.989 q. So the\n"
     "% old band cannot be recovered by a re-count of hosts — it needs the old SPEEDS.\n",
     "% a 14-quarter half-life needs ec = 0.028882, which is below every MCE HOST's ec; across all\n"
     "% ten au_ecm_pac_* (four of which are no longer MCE hosts) the band tops out at 15.268 q -- since ROW SP.M8 the IMPORTS\n"
     "% host, not an MCE host (au_ecm_pac_m 0.0249, adopted under R89 at t 1.96 on the re-anchored capital history; it was\n"
     "% 9.989 q [superseded 2026-10-22, row SP.M8]). So the old MCE band cannot be recovered by a re-count of hosts — it needs the old SPEEDS.\n")
if DRY: print('apply_SP_M8: DRY -- all anchors found once; %s' % ', '.join(sorted(E))); sys.exit(0)
for rel, s in E.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_M8: edited', root / rel)
