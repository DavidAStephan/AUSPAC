#!/usr/bin/env python3
"""ROW N1.0b OPTION (B) — PRINCIPAL RULING, 2026-09-19. The auspac's forward efficiency trend is
DERIVED from its own history ('full') instead of IMPOSED at the RBA assumption ('rba').

Principal: "do the (b) i dont care about the assumption, that's something to worry about when we
have a fully built model." The point of (B) is that the de-drifting constants au_g_* and the trend
projection must AGREE; which of the two moves is, at this stage, an implementation choice.

  python3 .../apply_N1_0b_B.py --root <tree> [--revert]
"""
import argparse, sys, pathlib

EDITS = [
 ('auspac/parity/auspac_baseline.m',
  "    G_PROD_RBA = 0.175 / 100;          % 0.7 %/yr, RBA long-run productivity assumption\n    effreg = 'rba';",
  "    G_PROD_RBA = 0.175 / 100;          % 0.7 %/yr, RBA long-run productivity assumption\n"
  "    % ⭐⭐ ROW N1.0b OPTION (B), PRINCIPAL RULING 2026-09-19 (register §1.-465). DEFAULT FLIPPED\n"
  "    % 'rba' -> 'full': the forward efficiency drift is DERIVED from AU_EFF_L's own history rather\n"
  "    % than IMPOSED at the RBA's 0.175 %/q. WHY: the baseline's linear drift is the DISAGREEMENT\n"
  "    % between this projection and the typed au_g_* (ROW N1.6) -- AU_K_DW_G's fixed point is\n"
  "    % growth(AU_IH) - au_g_ih/100, and a 0.19 %/q gap parked it at -0.0019, which then entered the\n"
  "    % ACCUMULATING AU_Q_NM_DEM_L every quarter. Option (A) moved au_g_* to 0.556 and needs ~12\n"
  "    % exceptions carved into the production-seam bulk ports; (B) moves the projection to ~0.7324,\n"
  "    % close to the typed 0.75, in ONE place. ⚠ The RBA assumption is thereby SET ASIDE, not settled:\n"
  "    % the principal ruled it 'something to worry about when we have a fully built model'.\n"
  "    % ⚠ 0.7324 is NOT 0.75, so this SHRINKS the disagreement ~10x rather than removing it.\n"
  "    % 'rba' and 'terminal' remain available as sensitivity modes, unchanged.\n"
  "    effreg = 'full';"),
 ('auspac/blocks/auspac_bgp_rate.m',
  "%   eff_regime  the efficiency convention. DEFAULT 'rba' (the RBA assumption, IMPOSED).\n%               Pass the alternative explicitly to read AU_EFF_L's own history instead.",
  "%   eff_regime  the efficiency convention, in auspac_baseline's own vocabulary. DEFAULT 'full'\n"
  "%               (AU_EFF_L's own history), matching auspac_baseline's default since ROW N1.0b (B).\n"
  "%               Pass 'rba' to impose the RBA assumption instead."),
 ('auspac/blocks/auspac_bgp_rate.m',
  "if nargin < 2 || isempty(eff_regime), eff_regime = 'rba'; end",
  "if nargin < 2 || isempty(eff_regime), eff_regime = 'full'; end"),
 ('auspac/blocks/auspac_bgp_rate.m',
  "  case 'derived'\n    det.g_EFF = drift('AU_EFF_L');\n    det.eff_source = 'derived from AU_EFF_L history';",
  "  case 'full'\n    det.g_EFF = drift('AU_EFF_L');\n    det.eff_source = 'derived from AU_EFF_L''s own history (auspac_baseline ''full'')';"),
]

def main():
    ap = argparse.ArgumentParser(); ap.add_argument('--root', required=True); ap.add_argument('--revert', action='store_true')
    a = ap.parse_args(); touched = {}
    pairs = [(f, b, x) for f, x, b in EDITS] if a.revert else EDITS
    for i, (rel, old, new) in enumerate(pairs, 1):
        p = pathlib.Path(a.root) / rel
        s = touched.get(p, p.read_text())
        n = s.count(old)
        if n != 1: sys.exit(f'apply_N1_0b_B: anchor {i} ({rel}) matched {n} times (expected 1) — REFUSING.')
        touched[p] = s.replace(old, new)
    for p, s in touched.items(): p.write_text(s)
    print(f'apply_N1_0b_B: {"REVERTED" if a.revert else "APPLIED"} {len(EDITS)}/{len(EDITS)} anchors across {len(touched)} files')

if __name__ == '__main__': main()
