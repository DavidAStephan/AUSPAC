#!/usr/bin/env python3
"""apply_SP_D1.py -- ROW SP.D1 (R217, PREREG_SP_D1.md; register §1.-816): government spending OUT of households' permanent income.
AU_HH_YPOT loses its '- w_nm_g*AU_G' term and the block loses the parameter w_nm_g (read by nothing else; au_w_nm_g is a different
parameter). blocks/consumption.mod (equation, declaration, initial value) and blocks/consumption.m (port, history law, retired-law control,
report lines). Usage: python3 apply_SP_D1.py [--root <auspac dir>] [--dry]. Anchors asserted once; refuses a second run (sentinel ROW SP.D1)."""
import sys, pathlib
HERE = pathlib.Path(__file__).resolve().parent
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else HERE.parents[3] / 'auspac'
DRY = '--dry' in sys.argv; EDITS = {}
def load(rel):
    if rel not in EDITS: EDITS[rel] = (root / rel).read_text(encoding='utf-8')
    return EDITS[rel]
def rep(rel, old, new, count=1):
    s = load(rel); n = s.count(old); assert n == count, 'apply_SP_D1: %s: anchor %dx (want %d): %r' % (rel, n, count, old[:90]); EDITS[rel] = s.replace(old, new)
D, M = 'blocks/consumption.mod', 'blocks/consumption.m'
assert 'ROW SP.D1' not in load(D), 'apply_SP_D1: sentinel present -- refusing a second run'

rep(D, "  AU_HH_YPOT = exp(AU_YSTAR_L)*(1 - phi_fo_w_qn_m*(exp(AU_QNM_CYC - au_ypot_qk*(AU_ELS_L - AU_QM_TREND - au_elsqmt_launch)) - 1)) - w_nm_g*AU_G;   // ROW NL4-E2d",
       "  // ⭐ ROW SP.D1 (R217, register §1.-816): government spending is NO LONGER netted from permanent income. P52 subtracted w_nm_g*AU_G\n"
       "  // (production's own-production share of G), so a TEMPORARY G shock entered as a PERMANENT income loss and carried ~80 % of fiscal\n"
       "  // crowding-out of consumption (SP.D, §1.-814/-815; AU data, exploratory: households do not net it; FR-BDF and ECB-BASE do not).\n"
       "  AU_HH_YPOT = exp(AU_YSTAR_L)*(1 - phi_fo_w_qn_m*(exp(AU_QNM_CYC - au_ypot_qk*(AU_ELS_L - AU_QM_TREND - au_elsqmt_launch)) - 1));   // ROW NL4-E2d; ROW SP.D1")
rep(D, "\nw_nm_g\nphi_fo_w_qn_m\n", "\nphi_fo_w_qn_m\n")
rep(D, "\nw_nm_g = 0.58;\n", "\n")
rep(D, "\nAU_YSTAR_L\nAU_G\nAU_NSTAR_L", "\nAU_YSTAR_L\nAU_NSTAR_L")   # AU_G was read only by AU_HH_YPOT here (strict preprocessing rejects an unused exogenous); the joint keeps it from fiscal
rep(D, "  // potential (the CES, supply block) less government OWN-PRODUCTION output\n  // (w_nm_g = production's non-market VA content of G). Units: $bn, as AU_G.",
       "  // potential (the CES, supply block) [superseded ROW SP.D1: no longer less government OWN-PRODUCTION output,\n  // w_nm_g removed]. Units: $bn, as AU_G.")

rep(M, "port.w_nm_g                 = pprod('w_nm_g');\n",
       "% ROW SP.D1 (R217, §1.-816): w_nm_g is NO LONGER ported -- government spending is out of permanent income.\n")
rep(M, " - port.w_nm_g*dbase.AU_G.data, dbase.dates(1), 'AU_HH_YPOT');   % ROW NL4-E2d: law = history",
       ", dbase.dates(1), 'AU_HH_YPOT');   % ROW NL4-E2d: law = history; ROW SP.D1: no G term")
rep(M, "n42d_lin = exp(dbase.AU_YSTAR_L.data).*(1 - port.phi_fo_w_qn_m*qrel) - port.w_nm_g*dbase.AU_G.data;",
       "n42d_lin = exp(dbase.AU_YSTAR_L.data).*(1 - port.phi_fo_w_qn_m*qrel);   % ROW SP.D1: no G term")
rep(M, "fprintf(fid, '   public GFCF in AUSPAC. The base is exp(AU_YSTAR_L) - w_nm_g*AU_G, read LAGGED.\\n');",
       "fprintf(fid, '   public GFCF in AUSPAC. The base is exp(AU_YSTAR_L) net of the mining slice, read LAGGED; ROW SP.D1 (R217):\\n');\n"
       "fprintf(fid, '   government spending is NOT netted (P52 subtracted w_nm_g*AU_G; removed).\\n');")
rep(M, "fprintf(fid, '   Auspac own-production share at launch: w_nm_g*G/Y* = %.4f (production 0.1154).\\n', ...\n"
       "        port.w_nm_g * dbase.AU_G.data(find(isfinite(dbase.AU_G.data),1,'last')) / exp(dbase.AU_YSTAR_L.data(find(isfinite(dbase.AU_YSTAR_L.data),1,'last'))));\n", "")

if DRY: print('apply_SP_D1: DRY -- all anchors found once; %d files: %s' % (len(EDITS), ', '.join(sorted(EDITS)))); sys.exit(0)
for rel, s in EDITS.items(): (root / rel).write_text(s, encoding='utf-8'); print('apply_SP_D1: edited', root / rel)
