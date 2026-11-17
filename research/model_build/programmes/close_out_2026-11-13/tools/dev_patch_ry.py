"""dev_patch_ry.py -- Tier D patch (2026-11-16): row RY, the rest of review row 1.3 (audit-2 finding F4, its royalties part, = A9).
Residents' share of the mining surplus reaches household property income gross of royalties, while the government books the
royalties (AU_REV_RES_GAP) and, since row TR, pays them to households through transfers: the residents' royalties are counted
twice. Company tax is NOT netted again (the payout ratio already nets average company tax; FINDINGS.md, the re-read of
2026-11-15). The sizing form takes the residents' royalties out of the distributable share inside AU_PROPN, measured from the
budget's own launch ratio au_vnm_y0 (AU_REV_RES_GAP's reference), so it shifts the level; the dev tier reads deviations from the
variant's own no-shock path. The landing form is gap form (tools/apply_RY.py).
Usage (run_dev.sh DEV_PATCH): python3 dev_patch_ry.py <joint.mod>"""
import sys
p = sys.argv[1]; t = open(p, encoding='utf-8').read()
old = 'exp(AU_PROPADJ + (AU_SH_DIST - au_sh_dist0)/au_sh_dist0)*AU_VA_DIST'
ry = '(1-au_phi_fo)*au_chi_roy_vn*(AU_VN_M(-1)/AU_YEN(-1)-au_vnm_y0)*AU_YEN/AU_VA_DIST'
new = 'exp(AU_PROPADJ + (AU_SH_DIST - %s - au_sh_dist0)/au_sh_dist0)*AU_VA_DIST' % ry
assert t.count(old) == 1, 'RY: the payout term occurs %d times' % t.count(old)
i = t.index(old); ln = t[t.rfind('\n', 0, i) + 1:i]
assert ln.lstrip().startswith('AU_PROPN ='), 'RY: the payout term is not on the AU_PROPN line'
t = t.replace(old, new); print('RY applied')
open(p, 'w', encoding='utf-8').write(t)
