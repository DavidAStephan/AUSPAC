#!/usr/bin/env python3
"""apply_dead_rebase.py --root <tree> -- programme CO, the dead launch re-bases in auspac/parity/auspac_baseline.m (register 1.-1174, item (ii)).
Row WP3 (R423/R424) retired the exogenous AU_RW_REB on purpose (a launch re-base would shift the markup gap's zero). The real-wage re-base
(ROW RW1/RW1c/L3) and the price-target re-base (ROW RW1b) are both guarded on that name, so neither has run since. This script DELETES the two
blocks, their two initialisers and their two launch-state consumers, and leaves ONE assertion that AU_RW_REB is absent, so a revival is a
visible decision. No behaviour changes (the code was unreachable). --root is REQUIRED (the directory that contains auspac/)."""
import argparse, sys
from pathlib import Path
ap = argparse.ArgumentParser(); ap.add_argument('--root', required=True); a = ap.parse_args()
p = Path(a.root).expanduser().resolve() / 'auspac' / 'parity' / 'auspac_baseline.m'
L = p.read_text(encoding='utf-8').split('\n')
if any('ROW CO-RB' in l for l in L): sys.exit('REFUSED: already applied')
def find(prefix):
    i = [k for k, l in enumerate(L) if l.startswith(prefix)]; assert len(i) == 1, (prefix, len(i)); return i[0]
# (1) the two blocks: from the ROW RW1 comment to the `end` that closes the price-level block
i0 = find('    % ROW RW1 (register 1.-559) (the principal\'s ruling (1), register 1.-557): the REAL-WAGE LEVEL ANCHOR joins the rebase.')
i1 = find('    % ⭐⭐ ROW SP.LD2a (R343, register §1.-1021; PREREG_SP_LD2a.md)')
blk = L[i0:i1]
assert blk[-1] == '    end' and sum(l.startswith("    jrw = find(strcmp(exon, 'AU_RW_REB'), 1);") for l in blk) == 1 and sum('if ~isempty(jpo) && ~isempty(jrw)' in l for l in blk) == 1, 'the block is not the two guarded re-bases'
new = ["    % ROW CO-RB (programme CO, register 1.-1174, 2026-11-14): the real-wage re-base (ROW RW1/RW1c, its launch-state shift ROW L3) and the price-target",
       "    % re-base (ROW RW1b) are DELETED. Both were guarded on the exogenous AU_RW_REB, which row WP3 (R423/R424) retired because a launch re-base",
       "    % shifts the markup gap's zero; neither had run since. Reviving either is a ruling, so the absence is asserted, not assumed.",
       "    assert(isempty(find(strcmp(exon, 'AU_RW_REB'), 1)), 'auspac_baseline ROW CO-RB: AU_RW_REB is compiled again -- its launch re-bases were deleted (register 1.-1174); restore them by ruling, not by accident');"]
L[i0:i1] = new
# (2) the initialisers
for pre in ('rwshift = 0;   % ROW L3 (RW1d, register 1.-596)', 'pqshift = 0;   % ROW RW1b: the price target'):
    del L[find(pre)]
# (3) the launch-state consumers
j0 = find('if pqshift ~= 0   % ROW RW1b'); assert L[j0 + 2] == 'end'; del L[j0:j0 + 3]
j1 = find('if rwshift ~= 0   % ROW L3 (RW1d, register 1.-596)'); assert L[j1 + 4] == 'end' and 'dynamic_set_auxiliary_series' in L[j1 + 3]; del L[j1:j1 + 5]
t = '\n'.join(L)
import re
code = '\n'.join(l.split('%')[0] for l in L)   # code only: a surviving MENTION in a comment (tgtshift's "the pqshift pattern") is history
for w in ('rwshift', 'pqshift', 'jrw', 'jpo'):
    assert not re.search(r'\b' + w + r'\b', code), 'a reader of %s survives' % w
p.write_text(t, encoding='utf-8'); print('apply_dead_rebase: %s -- two re-base blocks, two initialisers and two consumers deleted; one absence assertion added' % p)
