#!/usr/bin/env python3
"""apply_W1_1_armC.py -- completion workflow row W1.1 (research/model_build/dd_twin_port/lean/ROW_W1.1.md): ARM C.

Adds ARM C to auspac/parity/shock_defs.m as a NEW MODE ('armC', the seven arms plus one) and its
normalisation base 'q1_AU_USTAR_GAP' to auspac/parity/shock_base_of.m. A MODE, never a flag, so
shock_defs() and shock_defs('equivalence') stay BYTE-IDENTICAL for every battery call site (P41/P51-A).

⛔ REBUILT 2026-09-11. WORKFLOW_dd_twin_COMPLETION_2026-09-08.md §G says a script of this name was
"written and dry-runs clean, deliberately unapplied" at research/model_build/dd_twin_port/ecb_ladder_2026-09-02/. It is NOT on
disk and was NEVER committed (`git log --all -- '*apply_W1_1*'` is empty). This one is written fresh
from the two anchors the handover named (shock_defs.m + shock_base_of.m).

Idempotent; every anchor asserted to occur EXACTLY once; `--dry-run` writes nothing.
"""
import os, sys

REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', '..'))
SD = os.path.join(REPO, 'auspac', 'parity', 'shock_defs.m')
SB = os.path.join(REPO, 'auspac', 'parity', 'shock_base_of.m')
DRY = '--dry-run' in sys.argv

EDITS = {
    SD: [
        ("% shock_battery.m and phase_attribution.m both need it and a duplicated table would drift:",
         "% shock_defs('armC')        the seven PLUS eps_ustar ARM C (n=8): res_AU_USTAR through the auspac's\n"
         "%                           ported AR(0.97) law, normalised on AU_USTAR_GAP @Q1 -- production's own\n"
         "%                           object (completion workflow row W1.1). A PROBE MODE: no battery, no\n"
         "%                           token and no wall calls it, so shock_defs() and shock_defs('equivalence')\n"
         "%                           stay byte-identical.\n"
         "%\n"
         "% shock_battery.m and phase_attribution.m both need it and a duplicated table would drift:"),
        ("\nif strcmp(mode, 'class')\n",
         "\nif strcmp(mode, 'armC')\n"
         "    % ---- COMPLETION WORKFLOW ROW W1.1 (2026-09-11): ARM C, production's OWN eps_ustar object.\n"
         "    % Fires res_AU_USTAR (supply.mod: AU_USTAR_GAP = au_rho_ustar*AU_USTAR_GAP(-1) + res_AU_USTAR,\n"
         "    % au_rho_ustar = 0.97 = production's rho_ustar) and normalises on AU_USTAR_GAP @Q1, which is\n"
         "    % make_shock_csvs.m:104's own base (u_star_gap @Q1, target -1.00). NON-PRIMARY BY CONSTRUCTION:\n"
         "    % which arm SHOULD be the wall is ruling W2.2, never this file (supply.mod's P67D sentence).\n"
         "    S(end+1) = add('eps_ustar', 'NAIRU -1pp (ARM C: res_AU_USTAR through the ported AR(0.97) law -- PROBE ONLY, NOT A WALL)', 'C', false, 'res', ...\n"
         "        {'res_AU_USTAR'}, 'q1_AU_USTAR_GAP', NaN, ...\n"
         "        'production''s own object: u_star_gap = rho_ustar*u_star_gap(-1) + eps_ustar (au_pac.mod:2714), normalised on u_star_gap @Q1 (make_shock_csvs.m:104)');\n"
         "end\n"
         "if strcmp(mode, 'class')\n"),
        ("elseif ~isempty(mode) && ~strcmp(mode, 'equivalence')",
         "elseif ~isempty(mode) && ~any(strcmp(mode, {'equivalence', 'armC'}))"),
    ],
    SB: [
        ("  case 'q1_AU_UBAR'\n",
         "  case 'q1_AU_USTAR_GAP'\n"
         "    % ARM C (completion workflow row W1.1): production normalises eps_ustar on u_star_gap @Q1\n"
         "    % (make_shock_csvs.m:104); the auspac's ported counterpart is AU_USTAR_GAP. Read BACK off the\n"
         "    % simulated path, never trusted from the innovation.\n"
         "    b = s1.AU_USTAR_GAP(rs).data(1) - s0.AU_USTAR_GAP(rs).data(1);\n"
         "  case 'q1_AU_UBAR'\n"),
    ],
}

for path, edits in EDITS.items():
    t = open(path, encoding='utf-8').read()
    for old, new in edits:
        if new in t:
            print('  already applied: %s :: %s' % (os.path.basename(path), old.strip()[:60]))
            continue
        n = t.count(old)
        assert n == 1, 'ANCHOR %r occurs %d times in %s (must be exactly once)' % (old.strip()[:60], n, path)
        t = t.replace(old, new)
        print('  anchor OK: %s :: %s' % (os.path.basename(path), old.strip()[:60]))
    if not DRY:
        open(path, 'w', encoding='utf-8').write(t)
print('apply_W1_1_armC: %s' % ('DRY RUN -- nothing written' if DRY else 'APPLIED'))
