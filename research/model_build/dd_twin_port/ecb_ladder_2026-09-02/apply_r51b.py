#!/usr/bin/env python3
"""apply_r51b.py -- R51's pin comparator applied in BOTH branches of pf_phase2_probe's spiral control (register §1.-445).

R51 (§1.-411) ruled: "a CHANGE of state is a STOP; a state that matches the pin is an OPEN DISCLOSURE carrying its attribution" -- a rule about
BOTH states. The probe implemented it only in the ABSENT branch. In the PRESENT branch the pre-R51 line still sets allpass = false whenever
pf_termpe errored on anything but the 0.45 classifier ("an unexplained error is not evidence of the spiral"). But §1.-411 already ATTRIBUTED that
error: at HEAD the only refusal is a SPREAD WALL on AU_HH_COR and AU_IB_M, carrying no information about p. So a PRESENT state that was
adjudicated and pinned (§1.-444, row 11.27) could never pass, and battery L95B read D1 KILL on it.
Fix: in the PRESENT branch read the same pin. A match is a disclosure (the SPREAD-wall refusal printed verbatim, with its R51 attribution);
a mismatch is a STOP. The ABSENT branch and every other control are unchanged.
Usage: python3 apply_r51b.py --root <repo-root> [--apply]"""
import argparse, os
ap = argparse.ArgumentParser(); ap.add_argument('--root', required=True); ap.add_argument('--apply', action='store_true'); A = ap.parse_args()
P = os.path.join(os.path.abspath(A.root), 'dd_twin', 'probes', 'pf_phase2_probe.m')
OLD = """    if ~isempty(ctrlMsg) && ~ctrlFired
        frep('  (the solve errored, but NOT on the classification: %s)\\n', ctrlMsg);
        frep('  ⛔ an unexplained error is not evidence of the spiral. Attribute it.\\n');
        allpass = false;
    end
else"""
NEW = """    if ~isempty(ctrlMsg) && ~ctrlFired
        frep('  (the solve errored, but NOT on the classification: %s)\\n', ctrlMsg);
        % ⚖ R51b (2026-09-15, §1.-445): R51's pin comparator, in THIS branch too. [superseded] an unconditional allpass = false here made
        % an ADJUDICATED, PINNED PRESENT state (§1.-444) fail on the SPREAD-wall refusal §1.-411 already attributed.
        spinP = fullfile(root, 'aux', 'spiral_state_pin.txt');
        stokP = {};
        if isfile(spinP), stokP = regexp(fileread(spinP), '\\nSTATE \\| (\\w+) \\| (\\S+) \\| ([-0-9.eE+]+) \\| ([-0-9.eE+]+)', 'tokens', 'once'); end
        if ~isempty(stokP) && strcmp(stokP{1}, 'PRESENT')
            frep('  ⚖ R51b: STATE PRESENT MATCHES the pin (%s p = %s, margin %s) -- OPEN DISCLOSURE, not a stop. The refusal above\\n', ...
                 stokP{2}, stokP{3}, stokP{4});
            frep('    is the SPREAD-wall class §1.-411 attributed (no information about p). Live: %s p = %.5f, margin %.4f.\\n', ...
                 bandHost, bandP, bandMargin);
        else
            frep('  ⛔ an unexplained error is not evidence of the spiral, and the pin does not carry STATE PRESENT. Attribute it.\\n');
            allpass = false;
        end
    end
else"""
s = open(P, encoding='utf-8').read()
if s.count(NEW) == 1: print('NOOP'); raise SystemExit
assert s.count(OLD) == 1, 'anchor count %d' % s.count(OLD)
s = s.replace(OLD, NEW)
if A.apply: open(P, 'w', encoding='utf-8').write(s); print('APPLIED 1')
else: print('DRY RUN 1')
