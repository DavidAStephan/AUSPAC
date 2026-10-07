#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""apply_4a_b8_fx_phase.py -- LADDER ROW 4a-B8 (Phase 4a INSTRUMENT, a wall; register §1.-326).
Ports production's `fx_phase_ok` |hump|/|trough| ratchet (check_bk_var.m:173-181,
check_bk.m:118-137) to the auspac's two FX parity legs (W1 monetary_irf.m R0, W2
pf_monetary_irf.m PF), pinned at the AUSPAC'S OWN measured ratio (never at production's
0.929477/0.769819/0.371863 -- those are printed for comparator context only, per
STAGE_SPEC_4A_B8_FX_PHASE_RATCHET.md §4 "NOT PROPOSED, SAID PLAINLY").

No .mod, no equation, no parameter, no cherrypick list, no history. Two files touched, one
anchor each (each asserted EXACTLY ONCE), plus one new tracked pin file (header only --
rows R0/PF are written by monetary_irf.m / pf_monetary_irf.m on their OWN first run).

fx_ratio = max(hump,0) / max(|trough|,eps), hump = max and trough = min OVER THE WHOLE
path (T=60 for W1's irf_s, T=200 for W2's irf.S) -- NOT the Q1-12 fx_ok window. Fresh
variable names throughout (`phtxt`/`phtok`, not `pintxt`/`tokp`): `pintxt` is already
clobbered inside both files' existing FX_Q1_POS_PIN reader block (monetary_irf.m:395,
pf_monetary_irf.m:315); this stage's block must not deepen that collision.

DRY RUN by default (prints the diff summary only); `--apply` writes. Prereg:
PREREG_4A_B8_FX_PHASE_RATCHET.md.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))
MON = os.path.join(REPO, 'auspac', 'parity', 'monetary_irf.m')
PF = os.path.join(REPO, 'auspac', 'parity', 'pf_monetary_irf.m')
PIN = os.path.join(REPO, 'auspac', 'aux', 'fx_phase_pin.txt')

APPLY = '--apply' in sys.argv


def sub(s, old, new):
    n = s.count(old)
    assert n == 1, f'anchor found {n} times, expected exactly once: {old[:90]!r}'
    return s.replace(old, new)


mon = open(MON, encoding='utf-8').read()
pf = open(PF, encoding='utf-8').read()

n_anchors = 0

# ==================================================================================================
# PIN FILE HEADER -- written directly by this script (apply_r10p_wall.py idiom for
# fx_q1_pos_pin.txt), not by the ported scripts: the header states the object, the ratchet
# direction, the PORTed tolerance and production's three ratios BEFORE any row exists. Rows
# R0/PF are appended by monetary_irf.m / pf_monetary_irf.m on their own first run.
# ==================================================================================================

PIN_HEADER = (
"# fx_phase_pin.txt -- ladder row 4a-B8 (register §1.-326) ratchet on the auspac's\n"
"# |hump|/|trough| FX PHASE ratio, ported from production's fx_phase_ok\n"
"# (check_bk_var.m:173-181, check_bk.m:118-137). Guards monetary_irf.m's R0 leg and\n"
"# pf_monetary_irf.m's PF leg. A SEPARATE file from fx_q1_pos_pin.txt on purpose: both\n"
"# existing readers do `regexp(live_txt,'R0 \\| ...','once')`, which takes the FIRST live\n"
"# R0 row -- a second R0 row in the same file (a different object, a different tolerance,\n"
"# a different ratchet ground) is a live-row ambiguity no assert would catch.\n"
"#\n"
"# Object: fx_ratio = max(hump,0) / max(|trough|,eps); hump = max and trough = min OVER\n"
"# THE WHOLE path (NOT the Q1-12 window -- that window belongs to fx_ok, not this\n"
"# ratchet). fx_ratio is dimensionless (a ratio of two `%` numbers) -- no unit-class\n"
"# bridge needed, the one instrument in this ladder with no /100 question.\n"
"#\n"
"# Ratchet, not a threshold: the pinned value may not GROW past pinned+tol. A SHRINK is\n"
"# printed as a RE-PIN candidate and never auto-rewritten -- adjudicate, then re-pin by hand.\n"
"#\n"
"# FX_PHASE_TOL = 0.02 is a PORT, typed from check_bk_var.m:176 / check_bk.m:120 --\n"
"# production's own tolerance, not derived and not tuned.\n"
"#\n"
"# Production's own three ratios, for comparator context ONLY (each is a WALL on its own\n"
"# gate_ok, never a target for the auspac's pin -- the auspac's FEER leg is unported, so its\n"
"# pin is EXPECTED to differ):\n"
"#   R0 (check_bk_var.m:175, gate_ok at check_bk_var.m:198): 0.929477\n"
"#   R2 (check_bk.m:119,     gate_ok at check_bk.m:143):     0.769819\n"
"#   R1 (check_bk.m:119,     gate_ok at check_bk.m:143):     0.371863\n"
"#\n"
"# Format: regime | auspac_ratio | tol | production_ratio\n"
"# Rows R0 / PF are written by monetary_irf.m / pf_monetary_irf.m on their OWN first run\n"
"# after this apply -- never typed here.\n"
)

# ==================================================================================================
# E1 -- monetary_irf.m, R0 leg. Anchor grep-verified EXACTLY ONCE at :428.
# ==================================================================================================

mon = sub(mon,
"""if ~fx_ok, allpass = false; t1_ok = false; end   % TIER 1 STRUCTURAL""",
"""% ROW 4a-B8 (register §1.-326): port production's fx_phase_ok |hump|/|trough| ratchet
% (check_bk_var.m:173-181) to the auspac's R0 parity leg, pinned at the AUSPAC'S OWN measured
% ratio. hump = max and trough = min OVER THE WHOLE irf_s (T=60) -- NOT the Q1-12 window,
% which belongs to fx_ok, not this ratchet. fx_ratio is dimensionless (a ratio of two `%`
% numbers) -- no unit-class bridge needed, the one instrument in the ladder with no /100
% question.
[fxp_trough, fxp_tq] = min(irf_s); [fxp_hump, fxp_hq] = max(irf_s);
fxp_ratio = max(fxp_hump, 0) / max(abs(fxp_trough), eps);
frep('  fx_phase full path irf_s(1:%d) = [%s]\\n', numel(irf_s), sprintf('%.6e ', irf_s));
FX_PHASE_TOL = 0.02;  % PORT, typed from check_bk_var.m:176 -- production's own tolerance
% C5 self-test (printed, NEVER gates): a synthetic path with hump = 1.05 x |trough| must
% return FALSE against both a 0-pin and production's own 0.929477 pin -- if it returns
% true the instrument is wrong (STAGE_SPEC_4A_B8_FX_PHASE_RATCHET.md §3 C5).
fxp_test_path = [-1 -0.5 1.05];
fxp_test_hump = max(max(fxp_test_path), 0); fxp_test_trough = max(abs(min(fxp_test_path)), eps);
fxp_test_ratio = fxp_test_hump / fxp_test_trough;
frep('  C5 self-test [-1 -0.5 1.05] -> ratio %.6f ; vs 0-pin: %s ; vs 0.929477-pin: %s\\n', ...
     fxp_test_ratio, string(fxp_test_ratio <= 0 + FX_PHASE_TOL), ...
     string(fxp_test_ratio <= 0.929477 + FX_PHASE_TOL));
fxp_pinfile = fullfile(root, 'aux', 'fx_phase_pin.txt');
if ~isfile(fxp_pinfile)
    phh = fopen(fxp_pinfile, 'w');
    fprintf(phh, ['# fx_phase_pin.txt -- ladder row 4a-B8 (register §1.-326) ratchet on the auspac''s\\n' ...
                  '# |hump|/|trough| FX PHASE ratio, ported from production''s fx_phase_ok\\n' ...
                  '# (check_bk_var.m:173-181, check_bk.m:118-137). See the file header written by\\n' ...
                  '# apply_4a_b8_fx_phase.py for the full provenance.\\n' ...
                  '# Format: regime | auspac_ratio | tol | production_ratio\\n']);
    fprintf(phh, 'R0 | %.12e | %.3e | %.6e\\n', fxp_ratio, FX_PHASE_TOL, 0.929477);
    fclose(phh);
    fxp_pinned = fxp_ratio; fxp_pintol = FX_PHASE_TOL; fx_phase_ok = true;
    frep('FX_PHASE_PIN: WRITTEN (first pin) -- fxp_ratio = %.6f, tol = %.3e\\n', fxp_ratio, FX_PHASE_TOL);
else
    phtxt = fileread(fxp_pinfile);
    ph_raw = strsplit(phtxt, sprintf('\\n'));
    ph_is_comment = ~cellfun('isempty', regexp(ph_raw, '^\\s*(#|$)', 'once'));
    ph_live_lines = ph_raw(~ph_is_comment);
    frep('FX_PHASE_PIN reader: %d comment lines skipped, live rows found = %d\\n', ...
         sum(ph_is_comment), numel(ph_live_lines));
    ph_is_r0 = cellfun(@(l) startsWith(strtrim(l), 'R0 '), ph_live_lines);
    assert(sum(ph_is_r0) <= 1, 'fx_phase_pin.txt: %d live R0 rows -- a re-pin must REPLACE, never append', sum(ph_is_r0));
    ph_row = '';
    ph_matches = ph_live_lines(ph_is_r0);
    if ~isempty(ph_matches), ph_row = ph_matches{1}; end
    if isempty(ph_row)
        phh = fopen(fxp_pinfile, 'a');
        fprintf(phh, 'R0 | %.12e | %.3e | %.6e\\n', fxp_ratio, FX_PHASE_TOL, 0.929477);
        fclose(phh);
        fxp_pinned = fxp_ratio; fxp_pintol = FX_PHASE_TOL; fx_phase_ok = true;
        frep('FX_PHASE_PIN: WRITTEN (first R0 pin, appended) -- fxp_ratio = %.6f, tol = %.3e\\n', ...
             fxp_ratio, FX_PHASE_TOL);
    else
        phtok = strsplit(ph_row, '|');
        assert(numel(phtok) == 4, 'fx_phase_pin.txt: R0 row must have exactly 4 fields, got %d', numel(phtok));
        fxp_pinned = str2double(phtok{2}); fxp_pintol = str2double(phtok{3});
        if fxp_ratio > fxp_pinned + fxp_pintol
            fx_phase_ok = false;
            frep('FX_PHASE_PIN: BREACHED -- fxp_ratio = %.6f > pinned %.6f + tol %.3e (fx_phase_ok = false)\\n', ...
                 fxp_ratio, fxp_pinned, fxp_pintol);
        elseif fxp_ratio < fxp_pinned - fxp_pintol
            fx_phase_ok = true;
            frep('FX_PHASE_PIN: RE-PIN candidate -- fxp_ratio = %.6f < pinned %.6f (shrunk; not rewritten)\\n', ...
                 fxp_ratio, fxp_pinned);
        else
            fx_phase_ok = true;
            frep('FX_PHASE_PIN: HOLDS -- fxp_ratio = %.6f within pinned %.6f +/- tol %.3e\\n', ...
                 fxp_ratio, fxp_pinned, fxp_pintol);
        end
    end
end
frep('  fx_phase hump    = %+.6f %% @Q%d\\n', fxp_hump, fxp_hq);
frep('  fx_phase trough  = %+.6f %% @Q%d\\n', fxp_trough, fxp_tq);
frep('  fx_phase ratio   = %.6f\\n', fxp_ratio);
frep('  fx_phase pin     = %.6f (tol %.3e)\\n', fxp_pinned, fxp_pintol);
frep('  fx_phase verdict = %s\\n', string(fx_phase_ok));
frep('  production ratios: R0 0.929477 / R2 0.769819 / R1 0.371863 (check_bk_var.m:175, check_bk.m:119)\\n');
if ~fx_ok || ~fx_phase_ok, allpass = false; t1_ok = false; end   % TIER 1 STRUCTURAL""")
n_anchors += 1

# ==================================================================================================
# E2 -- pf_monetary_irf.m, PF leg. Anchor grep-verified EXACTLY ONCE at :348. Same block over
# irf.S (T=200), pin row `PF`, plus the extra W=1:60 diagnostic (the gate stays on the FULL path).
# ==================================================================================================

pf = sub(pf,
"""if ~fx_ok, allpass = false; t1_ok = false; end   % TIER 1 STRUCTURAL""",
"""% ROW 4a-B8 (register §1.-326): port production's fx_phase_ok |hump|/|trough| ratchet
% (check_bk_var.m:173-181) to the auspac's PF parity leg, pinned at the AUSPAC'S OWN measured
% ratio. hump = max and trough = min OVER THE WHOLE irf.S (T=200) -- NOT the Q1-12 window,
% which belongs to fx_ok, not this ratchet. fx_ratio is dimensionless -- no unit-class
% bridge needed.
[fxp_trough, fxp_tq] = min(irf.S); [fxp_hump, fxp_hq] = max(irf.S);
fxp_ratio = max(fxp_hump, 0) / max(abs(fxp_trough), eps);
frep('  fx_phase full path irf.S(1:%d) = [%s]\\n', numel(irf.S), sprintf('%.6e ', irf.S));
FX_PHASE_TOL = 0.02;  % PORT, typed from check_bk_var.m:176 -- production's own tolerance
% Disclosed exposure (§1 E2): PF's Q61-200 is terminal-condition tail, so a hump there
% would be pinned as if structural. THE GATE IS ON THE FULL PATH (fidelity to production's
% own definition); the pre-registered window W=1:60 is recomputed and printed BESIDE it,
% never gating.
[fxpw_trough, ~] = min(irf.S(W)); [fxpw_hump, ~] = max(irf.S(W));
fxp_ratio_w = max(fxpw_hump, 0) / max(abs(fxpw_trough), eps);
% C5 self-test (printed, NEVER gates): a synthetic path with hump = 1.05 x |trough| must
% return FALSE against both a 0-pin and production's own 0.929477 pin -- if it returns
% true the instrument is wrong (STAGE_SPEC_4A_B8_FX_PHASE_RATCHET.md §3 C5).
fxp_test_path = [-1 -0.5 1.05];
fxp_test_hump = max(max(fxp_test_path), 0); fxp_test_trough = max(abs(min(fxp_test_path)), eps);
fxp_test_ratio = fxp_test_hump / fxp_test_trough;
frep('  C5 self-test [-1 -0.5 1.05] -> ratio %.6f ; vs 0-pin: %s ; vs 0.929477-pin: %s\\n', ...
     fxp_test_ratio, string(fxp_test_ratio <= 0 + FX_PHASE_TOL), ...
     string(fxp_test_ratio <= 0.929477 + FX_PHASE_TOL));
fxp_pinfile = fullfile(root, 'aux', 'fx_phase_pin.txt');
if ~isfile(fxp_pinfile)
    phh = fopen(fxp_pinfile, 'w');
    fprintf(phh, ['# fx_phase_pin.txt -- ladder row 4a-B8 (register §1.-326) ratchet on the auspac''s\\n' ...
                  '# |hump|/|trough| FX PHASE ratio, ported from production''s fx_phase_ok\\n' ...
                  '# (check_bk_var.m:173-181, check_bk.m:118-137). See the file header written by\\n' ...
                  '# apply_4a_b8_fx_phase.py for the full provenance.\\n' ...
                  '# Format: regime | auspac_ratio | tol | production_ratio\\n']);
    fprintf(phh, 'PF | %.12e | %.3e | %.6e\\n', fxp_ratio, FX_PHASE_TOL, 0.929477);
    fclose(phh);
    fxp_pinned = fxp_ratio; fxp_pintol = FX_PHASE_TOL; fx_phase_ok = true;
    frep('FX_PHASE_PIN: WRITTEN (first pin) -- fxp_ratio = %.6f, tol = %.3e\\n', fxp_ratio, FX_PHASE_TOL);
else
    phtxt = fileread(fxp_pinfile);
    ph_raw = strsplit(phtxt, sprintf('\\n'));
    ph_is_comment = ~cellfun('isempty', regexp(ph_raw, '^\\s*(#|$)', 'once'));
    ph_live_lines = ph_raw(~ph_is_comment);
    frep('FX_PHASE_PIN reader: %d comment lines skipped, live rows found = %d\\n', ...
         sum(ph_is_comment), numel(ph_live_lines));
    ph_is_pf = cellfun(@(l) startsWith(strtrim(l), 'PF '), ph_live_lines);
    assert(sum(ph_is_pf) <= 1, 'fx_phase_pin.txt: %d live PF rows -- a re-pin must REPLACE, never append', sum(ph_is_pf));
    ph_row = '';
    ph_matches = ph_live_lines(ph_is_pf);
    if ~isempty(ph_matches), ph_row = ph_matches{1}; end
    if isempty(ph_row)
        phh = fopen(fxp_pinfile, 'a');
        fprintf(phh, 'PF | %.12e | %.3e | %.6e\\n', fxp_ratio, FX_PHASE_TOL, 0.929477);
        fclose(phh);
        fxp_pinned = fxp_ratio; fxp_pintol = FX_PHASE_TOL; fx_phase_ok = true;
        frep('FX_PHASE_PIN: WRITTEN (first PF pin, appended) -- fxp_ratio = %.6f, tol = %.3e\\n', ...
             fxp_ratio, FX_PHASE_TOL);
    else
        phtok = strsplit(ph_row, '|');
        assert(numel(phtok) == 4, 'fx_phase_pin.txt: PF row must have exactly 4 fields, got %d', numel(phtok));
        fxp_pinned = str2double(phtok{2}); fxp_pintol = str2double(phtok{3});
        if fxp_ratio > fxp_pinned + fxp_pintol
            fx_phase_ok = false;
            frep('FX_PHASE_PIN: BREACHED -- fxp_ratio = %.6f > pinned %.6f + tol %.3e (fx_phase_ok = false)\\n', ...
                 fxp_ratio, fxp_pinned, fxp_pintol);
        elseif fxp_ratio < fxp_pinned - fxp_pintol
            fx_phase_ok = true;
            frep('FX_PHASE_PIN: RE-PIN candidate -- fxp_ratio = %.6f < pinned %.6f (shrunk; not rewritten)\\n', ...
                 fxp_ratio, fxp_pinned);
        else
            fx_phase_ok = true;
            frep('FX_PHASE_PIN: HOLDS -- fxp_ratio = %.6f within pinned %.6f +/- tol %.3e\\n', ...
                 fxp_ratio, fxp_pinned, fxp_pintol);
        end
    end
end
frep('  fx_phase hump          = %+.6f %% @Q%d\\n', fxp_hump, fxp_hq);
frep('  fx_phase trough        = %+.6f %% @Q%d\\n', fxp_trough, fxp_tq);
frep('  fx_phase ratio (full T=200, GATES)   = %.6f\\n', fxp_ratio);
frep('  fx_phase ratio (W=1:60, printed only, does NOT gate) = %.6f\\n', fxp_ratio_w);
frep('  fx_phase pin           = %.6f (tol %.3e)\\n', fxp_pinned, fxp_pintol);
frep('  fx_phase verdict       = %s\\n', string(fx_phase_ok));
fxpw_verdict = (fxp_ratio_w <= fxp_pinned + fxp_pintol);
if fxpw_verdict ~= fx_phase_ok
    frep('  DISCLOSURE: full-path verdict (%s) and W=1:60 verdict (%s) DIFFER -- adjudication\\n', ...
         string(fx_phase_ok), string(fxpw_verdict));
    frep('  item, ruling R18 (STAGE_SPEC_4A_B8_FX_PHASE_RATCHET.md §1 E2)\\n');
end
frep('  production ratios: R0 0.929477 / R2 0.769819 / R1 0.371863 (check_bk_var.m:175, check_bk.m:119)\\n');
if ~fx_ok || ~fx_phase_ok, allpass = false; t1_ok = false; end   % TIER 1 STRUCTURAL""")
n_anchors += 1

print(f'[apply_4a_b8_fx_phase] {n_anchors} anchors substituted across 2 files '
      f'(monetary_irf.m x1 R0 leg, pf_monetary_irf.m x1 PF leg) + 1 new tracked pin file')

if APPLY:
    open(MON, 'w', encoding='utf-8').write(mon)
    open(PF, 'w', encoding='utf-8').write(pf)
    if os.path.exists(PIN):
        print(f'[note] {PIN} already exists -- header left untouched, not overwritten')
    else:
        open(PIN, 'w', encoding='utf-8').write(PIN_HEADER)
        print('WRITTEN (new file, header only)', PIN)
    print('WRITTEN', MON, PF)
else:
    if os.path.exists(PIN):
        print(f'[note] {PIN} already exists on disk (dry run does not check its contents)')
    else:
        print(f'[note] dry run would WRITE (new file, header only): {PIN}')
    print('DRY RUN -- nothing written. Re-run with --apply.')
