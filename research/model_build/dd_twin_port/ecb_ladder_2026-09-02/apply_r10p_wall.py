#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""apply_r10p_wall.py -- RULING R10-P (register §1.-319), extended per STAGE_SPEC_3_1_3_2_JOINT_v2.md
§1 SCRIPT 1's finding that `fx_ok` is FIVE live predicates, not two:
  W1 auspac/parity/monetary_irf.m:345      auspac R0 (the parity record; PIN row `R0`)
  W2 auspac/parity/pf_monetary_irf.m:274   auspac PF (the parity record; PIN row `PF`)
  W3 auspac/probes/fragility_probe.m:77    `all(sg(1:12)<=0)`, sign leg 9 of every Monte-Carlo
                                             draw (prose at :73,91,95) -- RECORDS, does not gate
  W4 auspac/probes/convention_irf_probe.m:67-68  `fx0`/`fx1` feeding pre-registered P-I3
                                             (prose at :69) -- a dated, already-run comparison
  W5 auspac/probes/rb3a_probe.m:314        `fx12 = all(dS1 <= 0);` -- a KILL at :318
                                             (`kill = 'K7-preview'`): under the JOINT stage's
                                             Q1 = +4.43e-03 an un-edited rb3a ABORTS the battery

ALL FIVE take PRODUCTION'S OWN GATE FORM (`min(window)<0 && mean(window)<0 && trough<=FX_WIN=12`,
check_bk_var.m:180, commit 4d184af1) ANDed with the site's OWN peak/sign leg, UNCHANGED where one
already exists (W1 `auspac_s_peak<0`, W2 `irf.S(qs)<0`; production's 2026-08-10 predicate, commit
886c6c37) or folded in inline where none did (W3 `pkof(sg)<0`, W4/W5 the site's own peak<0 term),
ANDed with positives-in-Q1-Q12 confined to Q1 (`isempty(pos) || isequal(pos,1)`, itself a WALL).
The strict `all(window<=0)` predicate is RETAINED as a printed diagnostic at every site, never
gating again. The Q1 positive-dust RATCHET (`auspac/aux/fx_q1_pos_pin.txt`, one row per regime)
applies ONLY at W1/W2 -- the parity record the ratchet was built to guard; W3/W4/W5 print the
diagnostic and use the corrected predicate but carry no pin row (a Monte-Carlo sweep, a dated
convention comparison, and a preview-kill respectively are not the parity record).

Ground: production's own `s_gap(Q1)` on `eps_i` measured `+3.735e-05` (M1 run 6,
ADJUDICATION_M1_RUN6_AND_MEMO_R10.md) -- POSITIVE, which falsifies the strict predicate against
the very model the auspac certifies against. See ADJUDICATION_M1_RUN6_AND_MEMO_R10.md §(B) for the
ruling; MECHANICS here are final per the coordinator's confirmation (the W1/W2 comment text is
the coordinator's own wording, verbatim). Wall-only battery tag: L34W.

SIX FILES TOUCHED, each anchor asserted EXACTLY ONCE:
  auspac/parity/monetary_irf.m      -- W1: the R0 wall + Q1 diagnostics + pin (row `R0`)
  auspac/parity/pf_monetary_irf.m   -- W2: the PF wall + Q1 diagnostics + pin (row `PF`)
  auspac/probes/fragility_probe.m   -- W3: RE-IMPLEMENTS the strict predicate as one of nine
                                         per-draw sign legs; replaced with the same production-
                                         window FORM (no pin/ratchet -- see above).
  auspac/probes/convention_irf_probe.m -- W4: RE-IMPLEMENTS the strict predicate twice (`fx0`,
                                         `fx1`, feeding `pI3`); replaced with the same form for
                                         both conventions (no pin/ratchet, same reasoning).
  auspac/probes/rb3a_probe.m        -- W5: RE-IMPLEMENTS the strict predicate as `fx12`, a KILL
                                         condition; replaced with the same form over the FULL
                                         simulated path (T=200) windowed to Q1-12 for the trough,
                                         matching production's fx_tq idiom (no pin/ratchet).
  auspac/aux/fx_q1_pos_pin.txt      -- NEW tracked ratchet file (not gitignored: it is a
                                         ratchet, per the idiom of kappa_live_pin.txt /
                                         zero_loaded_pin.txt). Created empty-of-rows by this
                                         script with its header only; the R0/PF rows are
                                         written by monetary_irf.m / pf_monetary_irf.m on their
                                         OWN first run (never typed here).

DRY RUN by default (prints the diff summary only); `--apply` writes. Idempotent: a re-run
after `--apply` is a no-op (the `new` string is already present, `sub()` skips it).
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))

MON = os.path.join(REPO, 'auspac', 'parity', 'monetary_irf.m')
PF = os.path.join(REPO, 'auspac', 'parity', 'pf_monetary_irf.m')
FRAG = os.path.join(REPO, 'auspac', 'probes', 'fragility_probe.m')
CONV = os.path.join(REPO, 'auspac', 'probes', 'convention_irf_probe.m')
RB3A = os.path.join(REPO, 'auspac', 'probes', 'rb3a_probe.m')
PIN = os.path.join(REPO, 'auspac', 'aux', 'fx_q1_pos_pin.txt')

APPLY = '--apply' in sys.argv


def sub(s, old, new, marker=None):
    # IDEMPOTENT (apply_4a_b4b_b7.py idiom): if `new` (or, when the wall and its embedded
    # reader can independently be fixed/unfixed, a stable `marker` substring of `new` that
    # survives either state) is already present, this is a re-run on an already-applied file
    # -- NOOP. TWO-STATE idempotency (2026-09-05, the L34R restore-and-reapply defect): a
    # `marker` lets the caller assert "this edit already landed" without requiring the WHOLE
    # `new` text to match byte-for-byte, so a wall applied by one apply and a reader fixed by
    # a LATER, separate sub() call both still read as NOOP here instead of racing to find an
    # `old` anchor that is now truly absent (0 times) and aborting. Only a file that still
    # carries `old` gets touched, and `old` must still occur EXACTLY ONCE.
    check = marker if marker is not None else new
    if check in s:
        return s
    n = s.count(old)
    assert n == 1, f'anchor found {n} times, expected exactly once: {old[:90]!r}'
    return s.replace(old, new)


mon = open(MON, encoding='utf-8').read()
pf = open(PF, encoding='utf-8').read()
frag = open(FRAG, encoding='utf-8').read()
conv = open(CONV, encoding='utf-8').read()
rb3a = open(RB3A, encoding='utf-8').read()

n_anchors = 0

# ==================================================================================================
# monetary_irf.m -- (1) global options_ so options_.dynatol.f is readable after auspac_baseline
# sets it; (2) the R0 wall itself, replaced in place, old predicate kept as a comment + a printed
# diagnostic; (3) the Q1 dust ratchet against auspac/aux/fx_q1_pos_pin.txt, row `R0`.
# ==================================================================================================

mon = sub(mon,
"""T = 60;
[init, innov0, exon, last, bdesc] = auspac_baseline(T);
sim0 = simul_backward_model(init, T, innov0);""",
"""T = 60;
global options_   % R10-P (§1.-319): options_.dynatol.f is set inside auspac_baseline (global
                  % M_ options_); declared here so the Q1 ratchet's tolerance can read it below.
[init, innov0, exon, last, bdesc] = auspac_baseline(T);
sim0 = simul_backward_model(init, T, innov0);""")
n_anchors += 1

mon = sub(mon,
"""fx_ok = all(irf_s(1:min(12,numel(irf_s))) <= 0) && auspac_s_peak < 0;
relS = abs(auspac_s_peak - ll_s_peak) / abs(ll_s_peak);
frep('\\nAUSPAC R0 exchange rate (AU_S_GAP; NEGATIVE = APPRECIATION, production''s convention):\\n');
frep('  peak %+.6f %% @Q%d against a certified %+.4f %% @Q%d\\n', ...
     auspac_s_peak, auspac_s_peak_q, ll_s_peak, ll_s_q);
frep('  path Q1/Q2/Q4/Q8/Q12              = %+.6f / %+.6f / %+.6f / %+.6f / %+.6f %%\\n', ...
     irf_s(1), irf_s(2), irf_s(4), irf_s(8), irf_s(12));
frep('WALL P15 fx_ok — the AUD APPRECIATES on a tightening over Q1-Q12 (s_gap <= 0 throughout,\\n');
frep('        peak negative). This is production''s own gate leg, ported the day the block\\n');
frep('        existed rather than after a wrong sign survived a re-pin cycle : %s\\n', string(fx_ok));
if ~fx_ok, allpass = false; t1_ok = false; end   % TIER 1 STRUCTURAL""",
"""% R10-P §1.-319: a Q1-ONLY relaxation of the auspac's own wall to production's window form
% (check_bk_var.m:180, 4d184af1); Q2–Q12 strict; auspac_s_peak<0 load-bearing; the auspac carries
% NO fx_phase ratchet (candidate row 4a-B8).
% [superseded 2026-09-05, R10-P] old predicate, kept below as a printed diagnostic, never
% gating again:
%   fx_ok = all(irf_s(1:min(12,numel(irf_s))) <= 0) && auspac_s_peak < 0;
FX_WIN = 12;                                     % production's window, check_bk_var.m:170
sw = irf_s(1:min(FX_WIN, numel(irf_s)));
[~, fx_tq] = min(irf_s);                         % trough quarter over the whole path (production's fx_tq idiom)
pos = find(sw > 0);
fx_strict = all(sw <= 0);                        % the OLD predicate -- PRINTED, never gating again
fx_ok = (min(sw) < 0) && (mean(sw) < 0) && (fx_tq <= FX_WIN) && (auspac_s_peak < 0) && ...
        (isempty(pos) || isequal(pos, 1));
relS = abs(auspac_s_peak - ll_s_peak) / abs(ll_s_peak);
frep('\\nAUSPAC R0 exchange rate (AU_S_GAP; NEGATIVE = APPRECIATION, production''s convention):\\n');
frep('  peak %+.6f %% @Q%d against a certified %+.4f %% @Q%d\\n', ...
     auspac_s_peak, auspac_s_peak_q, ll_s_peak, ll_s_q);
frep('  path Q1/Q2/Q4/Q8/Q12              = %+.6f / %+.6f / %+.6f / %+.6f / %+.6f %%\\n', ...
     irf_s(1), irf_s(2), irf_s(4), irf_s(8), irf_s(12));
frep('WALL P15 fx_ok — the AUD APPRECIATES on a tightening over Q1-Q12 (s_gap <= 0 throughout,\\n');
frep('        peak negative). This is production''s own gate leg, ported the day the block\\n');
frep('        existed rather than after a wrong sign survived a re-pin cycle : %s\\n', string(fx_ok));
frep('  fx_ok (R10-P §1.-319: production''s window form + auspac_s_peak<0 + positives confined\\n');
frep('  to Q1) : %s\\n', string(fx_ok));
frep('  strict all(irf_s(1:12)<=0) [diagnostic, not gating] : %s ; irf_s(1) = %+.3e ;\\n', ...
     string(fx_strict), irf_s(1));
m1_report = fullfile(repo, 'research', 'model_build/dd_twin_port/ecb_ladder_2026-09-02', 'm1_prestage_report_RUN6.txt');
m1_txt = fileread(m1_report);
tokm1 = regexp(m1_txt, 's_gap path Q1\\.\\.Q4 = ([-+0-9.eE]+)', 'tokens', 'once');
assert(~isempty(tokm1), 'monetary_irf: production Q1 s_gap not found in m1_prestage_report_RUN6.txt');
prod_s_q1 = str2double(tokm1{1});
frep('  production s_gap(Q1) REGIME=0 = %+.3e (M1 run 6, research/model_build/dd_twin_port/ecb_ladder_2026-09-02/\\n', prod_s_q1);
frep('  m1_prestage_report_RUN6.txt)\\n');
frep('  pos quarters in Q1..Q12 = [%s]\\n', num2str(pos(:)'));
tol = 2*options_.dynatol.f;                      % READ from the solver, never typed
pinfile_q1 = fullfile(root, 'aux', 'fx_q1_pos_pin.txt');
if ~isfile(pinfile_q1)
    pfh = fopen(pinfile_q1, 'w');
    fprintf(pfh, ['# fx_q1_pos_pin.txt -- R10-P (register §1.-319) ratchet on the auspac''s Q1 FX\\n' ...
                  '# positive dust, monetary_irf.m''s R0 leg and pf_monetary_irf.m''s PF leg.\\n' ...
                  '# Ratchet: the value may not GROW past pinned+tol. Shrink -> RE-PIN candidate\\n' ...
                  '# (printed, never auto-rewritten -- adjudicate, then re-pin).\\n' ...
                  '# Production s_gap(Q1) on eps_i, REGIME=0 (M1 run 6): +3.735e-05.\\n' ...
                  '# Format: regime | auspac_q1_value | tol | production_q1_value\\n']);
    fprintf(pfh, 'R0 | %.12e | %.3e | %.6e\\n', irf_s(1), tol, prod_s_q1);
    fclose(pfh);
    frep('FX_Q1_POS_PIN: WRITTEN (first pin) -- irf_s(1) = %+.6e, tol = %.3e\\n', irf_s(1), tol);
else
    pintxt = fileread(pinfile_q1);
    tokp = regexp(pintxt, 'R0 \\| ([-+0-9.eE]+) \\| ([-+0-9.eE]+)', 'tokens', 'once');
    if isempty(tokp)
        pfh = fopen(pinfile_q1, 'a');
        fprintf(pfh, 'R0 | %.12e | %.3e | %.6e\\n', irf_s(1), tol, prod_s_q1);
        fclose(pfh);
        frep('FX_Q1_POS_PIN: WRITTEN (first R0 pin, appended) -- irf_s(1) = %+.6e, tol = %.3e\\n', irf_s(1), tol);
    else
        pinned = str2double(tokp{1}); pintol = str2double(tokp{2});
        if irf_s(1) > pinned + pintol
            fx_ok = false;
            frep('FX_Q1_POS_PIN: BREACHED -- irf_s(1) = %+.6e > pinned %+.6e + tol %.3e (fx_ok = false)\\n', ...
                 irf_s(1), pinned, pintol);
        elseif irf_s(1) < pinned - pintol
            frep('FX_Q1_POS_PIN: RE-PIN candidate -- irf_s(1) = %+.6e < pinned %+.6e (shrunk; not rewritten)\\n', ...
                 irf_s(1), pinned);
        else
            frep('FX_Q1_POS_PIN: HOLDS -- irf_s(1) = %+.6e within pinned %+.6e +/- tol %.3e\\n', ...
                 irf_s(1), pinned, pintol);
        end
    end
end
if ~fx_ok, allpass = false; t1_ok = false; end   % TIER 1 STRUCTURAL""", marker="""fx_strict = all(sw <= 0);                        % the OLD predicate -- PRINTED, never gating again""")
n_anchors += 1
# separate anchor: the FX_Q1_POS_PIN READER fix alone (L34A defect) -- applies whether the
# wall step above just ran (fresh tree) or NOOP'd (wall already present from an earlier
# battery/apply); NOOPs in turn once the reader itself is already fixed.
mon = sub(mon,
"""    pintxt = fileread(pinfile_q1);
    tokp = regexp(pintxt, 'R0 \\| ([-+0-9.eE]+) \\| ([-+0-9.eE]+)', 'tokens', 'once');
""",
"""    pintxt = fileread(pinfile_q1);
    % ⚠ FIX (L34A defect): the naive regexp matched a `R0 |` token INSIDE a `#`-prefixed
    % HISTORY comment line (e.g. after a stage superseded the live row and left the old value
    % behind as a restated comment, per this repo's [superseded] convention) and read a STALE
    % pin as if it were live. Strip comment/blank lines FIRST, then parse only what remains.
    raw_lines = strsplit(pintxt, sprintf('\\n'));
    is_comment = ~cellfun('isempty', regexp(raw_lines, '^\\s*(#|$)', 'once'));
    live_lines = raw_lines(~is_comment);
    live_txt = strjoin(live_lines, sprintf('\\n'));
    row_hits = regexp(live_lines, '^\\s*\\w+\\s*\\|', 'once');
    frep('FX_Q1_POS_PIN reader: %d comment lines skipped, live rows found = %d\\n', ...
         sum(is_comment), sum(~cellfun('isempty', row_hits)));
    tokp = regexp(live_txt, 'R0 \\| ([-+0-9.eE]+) \\| ([-+0-9.eE]+)', 'tokens', 'once');
""")
n_anchors += 1

# ==================================================================================================
# pf_monetary_irf.m -- (1) options_ added to the existing `global M_` line; (2) the PF wall,
# identical Q1-only scope, its own report lines and its own `PF` pin row.
# ==================================================================================================

pf = sub(pf,
"""S = pf_exhibit_setup(T, @pf_mon_bw);
global M_""",
"""S = pf_exhibit_setup(T, @pf_mon_bw);
global M_ options_   % R10-P (§1.-319): options_.dynatol.f is set inside auspac_baseline (called
                     % from pf_exhibit_setup), read below for the Q1 ratchet's tolerance.""")
n_anchors += 1

pf = sub(pf,
"""% fx_ok, production's own sign leg, on the PF path
fx = irf.S(1:12);
[~, qs] = max(abs(irf.S(W)));
fx_ok = all(fx <= 0) && irf.S(qs) < 0;
frep('WALL fx_ok — the AUD APPRECIATES on a tightening over Q1-12 in the FORWARD regime\\n');
frep('  (s_gap <= 0 throughout, peak negative): %s   [path Q1/Q2/Q4/Q8/Q12 = %+.4f/%+.4f/%+.4f/%+.4f/%+.4f]\\n', ...
     string(fx_ok), irf.S(1), irf.S(2), irf.S(4), irf.S(8), irf.S(12));
if ~fx_ok, allpass = false; t1_ok = false; end   % TIER 1 STRUCTURAL""",
"""% fx_ok, production's own sign leg, on the PF path
fx = irf.S(1:12);
[~, qs] = max(abs(irf.S(W)));
% R10-P §1.-319: a Q1-ONLY relaxation of the auspac's own wall to production's window form
% (check_bk_var.m:180, 4d184af1); Q2–Q12 strict; auspac_s_peak<0 load-bearing (here irf.S(qs)<0,
% the PF analogue); the auspac carries NO fx_phase ratchet (candidate row 4a-B8).
% [superseded 2026-09-05, R10-P] old predicate, kept below as a printed diagnostic, never
% gating again:
%   fx_ok = all(fx <= 0) && irf.S(qs) < 0;
FX_WIN = 12;                                     % production's window, check_bk_var.m:170
[~, fx_tq] = min(irf.S);                         % trough quarter over the whole path (production's fx_tq idiom)
pos = find(fx > 0);
fx_strict = all(fx <= 0);                        % the OLD predicate -- PRINTED, never gating again
fx_ok = (min(fx) < 0) && (mean(fx) < 0) && (fx_tq <= FX_WIN) && (irf.S(qs) < 0) && ...
        (isempty(pos) || isequal(pos, 1));
frep('WALL fx_ok — the AUD APPRECIATES on a tightening over Q1-12 in the FORWARD regime\\n');
frep('  (s_gap <= 0 throughout, peak negative): %s   [path Q1/Q2/Q4/Q8/Q12 = %+.4f/%+.4f/%+.4f/%+.4f/%+.4f]\\n', ...
     string(fx_ok), irf.S(1), irf.S(2), irf.S(4), irf.S(8), irf.S(12));
frep('  fx_ok (R10-P §1.-319: production''s window form + irf.S(qs)<0 + positives confined\\n');
frep('  to Q1) : %s\\n', string(fx_ok));
frep('  strict all(fx<=0) [diagnostic, not gating] : %s ; fx(1) = %+.3e ;\\n', string(fx_strict), fx(1));
m1_report = fullfile(repo, 'research', 'model_build/dd_twin_port/ecb_ladder_2026-09-02', 'm1_prestage_report_RUN6.txt');
m1_txt = fileread(m1_report);
tokm1 = regexp(m1_txt, 's_gap path Q1\\.\\.Q4 = ([-+0-9.eE]+)', 'tokens', 'once');
assert(~isempty(tokm1), 'pf_monetary_irf: production Q1 s_gap not found in m1_prestage_report_RUN6.txt');
prod_s_q1 = str2double(tokm1{1});
frep('  production s_gap(Q1) REGIME=0 = %+.3e (M1 run 6, research/model_build/dd_twin_port/ecb_ladder_2026-09-02/\\n', prod_s_q1);
frep('  m1_prestage_report_RUN6.txt)\\n');
frep('  pos quarters in Q1..Q12 = [%s]\\n', num2str(pos(:)'));
tol = 2*options_.dynatol.f;                      % READ from the solver, never typed
pinfile_q1 = fullfile(root, 'aux', 'fx_q1_pos_pin.txt');
if ~isfile(pinfile_q1)
    pfh = fopen(pinfile_q1, 'w');
    fprintf(pfh, ['# fx_q1_pos_pin.txt -- R10-P (register §1.-319) ratchet on the auspac''s Q1 FX\\n' ...
                  '# positive dust, monetary_irf.m''s R0 leg and pf_monetary_irf.m''s PF leg.\\n' ...
                  '# Ratchet: the value may not GROW past pinned+tol. Shrink -> RE-PIN candidate\\n' ...
                  '# (printed, never auto-rewritten -- adjudicate, then re-pin).\\n' ...
                  '# Production s_gap(Q1) on eps_i, REGIME=0 (M1 run 6): +3.735e-05.\\n' ...
                  '# Format: regime | auspac_q1_value | tol | production_q1_value\\n']);
    fprintf(pfh, 'PF | %.12e | %.3e | %.6e\\n', fx(1), tol, prod_s_q1);
    fclose(pfh);
    frep('FX_Q1_POS_PIN: WRITTEN (first pin) -- fx(1) = %+.6e, tol = %.3e\\n', fx(1), tol);
else
    pintxt = fileread(pinfile_q1);
    tokp = regexp(pintxt, 'PF \\| ([-+0-9.eE]+) \\| ([-+0-9.eE]+)', 'tokens', 'once');
    if isempty(tokp)
        pfh = fopen(pinfile_q1, 'a');
        fprintf(pfh, 'PF | %.12e | %.3e | %.6e\\n', fx(1), tol, prod_s_q1);
        fclose(pfh);
        frep('FX_Q1_POS_PIN: WRITTEN (first PF pin, appended) -- fx(1) = %+.6e, tol = %.3e\\n', fx(1), tol);
    else
        pinned = str2double(tokp{1}); pintol = str2double(tokp{2});
        if fx(1) > pinned + pintol
            fx_ok = false;
            frep('FX_Q1_POS_PIN: BREACHED -- fx(1) = %+.6e > pinned %+.6e + tol %.3e (fx_ok = false)\\n', ...
                 fx(1), pinned, pintol);
        elseif fx(1) < pinned - pintol
            frep('FX_Q1_POS_PIN: RE-PIN candidate -- fx(1) = %+.6e < pinned %+.6e (shrunk; not rewritten)\\n', ...
                 fx(1), pinned);
        else
            frep('FX_Q1_POS_PIN: HOLDS -- fx(1) = %+.6e within pinned %+.6e +/- tol %.3e\\n', ...
                 fx(1), pinned, pintol);
        end
    end
end
if ~fx_ok, allpass = false; t1_ok = false; end   % TIER 1 STRUCTURAL""", marker="""fx_strict = all(fx <= 0);                        % the OLD predicate -- PRINTED, never gating again""")
n_anchors += 1
# separate anchor: the FX_Q1_POS_PIN READER fix alone (L34A defect), same two-state idiom as mon.
pf = sub(pf,
"""    pintxt = fileread(pinfile_q1);
    tokp = regexp(pintxt, 'PF \\| ([-+0-9.eE]+) \\| ([-+0-9.eE]+)', 'tokens', 'once');
""",
"""    pintxt = fileread(pinfile_q1);
    % ⚠ FIX (L34A defect): the naive regexp matched a `PF |` token INSIDE a `#`-prefixed
    % HISTORY comment line (e.g. after a stage superseded the live row and left the old value
    % behind as a restated comment, per this repo's [superseded] convention) and read a STALE
    % pin as if it were live. Strip comment/blank lines FIRST, then parse only what remains.
    raw_lines = strsplit(pintxt, sprintf('\\n'));
    is_comment = ~cellfun('isempty', regexp(raw_lines, '^\\s*(#|$)', 'once'));
    live_lines = raw_lines(~is_comment);
    live_txt = strjoin(live_lines, sprintf('\\n'));
    row_hits = regexp(live_lines, '^\\s*\\w+\\s*\\|', 'once');
    frep('FX_Q1_POS_PIN reader: %d comment lines skipped, live rows found = %d\\n', ...
         sum(is_comment), sum(~cellfun('isempty', row_hits)));
    tokp = regexp(live_txt, 'PF \\| ([-+0-9.eE]+) \\| ([-+0-9.eE]+)', 'tokens', 'once');
""")
n_anchors += 1

# ==================================================================================================
# fragility_probe.m -- RE-IMPLEMENTS the strict predicate inline as one of nine per-draw sign
# legs (`all(sg(1:12) <= 0)`). Replaced with the SAME production-window FORM, no pin (a
# Monte-Carlo sweep over +/-10% parameter perturbations is not the parity record R10-P's
# ratchet was built for; the comment says so).
# ==================================================================================================

frag = sub(frag,
"""            % the parity-1 TIER 1 sign walls, all eight, plus fx_ok's Q1-Q12 leg
            pkof = @(x) x(find(abs(x) == max(abs(x)), 1));
            signs = [pkof(c) < 0, pkof(ib) < 0, pkof(ih) < 0, pkof(pqi) < 0, ...
                     pkof(ug) > 0, pkof(n) < 0, pkof(i10) > 0, pkof(sg) < 0, ...
                     all(sg(1:12) <= 0)];""",
"""            % the parity-1 TIER 1 sign walls, all eight, plus fx_ok's Q1-Q12 leg. R10-P
            % (§1.-319, 2026-09-05): the ninth leg RE-IMPLEMENTED the strict `all(<=0)`
            % predicate the two parity scripts no longer gate on; replaced with the SAME
            % production-window form (check_bk_var.m:180) they now carry. No pin/ratchet here
            % -- this is a +/-10% Monte-Carlo sweep, not the parity record the ratchet guards.
            % [superseded 2026-09-05] old ninth leg: `all(sg(1:12) <= 0)`.
            pkof = @(x) x(find(abs(x) == max(abs(x)), 1));
            sg_w = sg(1:12); [~, sg_tq] = min(sg); sg_pos = find(sg_w > 0);
            fx_ok_leg = (min(sg_w) < 0) && (mean(sg_w) < 0) && (sg_tq <= 12) && (pkof(sg) < 0) && ...
                        (isempty(sg_pos) || isequal(sg_pos, 1));
            signs = [pkof(c) < 0, pkof(ib) < 0, pkof(ih) < 0, pkof(pqi) < 0, ...
                     pkof(ug) > 0, pkof(n) < 0, pkof(i10) > 0, pkof(sg) < 0, ...
                     fx_ok_leg];""")
n_anchors += 1

# ==================================================================================================
# convention_irf_probe.m -- RE-IMPLEMENTS the strict predicate twice, `fx0`/`fx1`, feeding the
# pre-registered prediction `pI3`. Replaced with the SAME form for both conventions. No pin here
# either -- this is a dated, already-adjudicated convention comparison, not the parity record.
# ==================================================================================================

conv = sub(conv,
"""fx0 = all(IRF{1}.SGAP(1:12) <= 0);
fx1 = all(IRF{2}.SGAP(1:12) <= 0);
frep('\\n§3 THE fx_ok GATE LEG (a WALL, not a comparator): AU_S_GAP <= 0 throughout Q1-Q12\\n');
frep('  none  : %s (max over Q1-12 = %+.6f)\\n', string(fx0), max(IRF{1}.SGAP(1:12)));
frep('  hosts : %s (max over Q1-12 = %+.6f)\\n', string(fx1), max(IRF{2}.SGAP(1:12)));""",
"""% R10-P (§1.-319, 2026-09-05): fx0/fx1 RE-IMPLEMENTED the strict `all(<=0)` predicate the two
% parity scripts no longer gate on; replaced with the SAME production-window form
% (check_bk_var.m:180) for both conventions. No pin/ratchet here -- this is a dated,
% already-adjudicated convention comparison, not the parity record the ratchet guards.
% [superseded 2026-09-05] old form:
%   fx0 = all(IRF{1}.SGAP(1:12) <= 0);
%   fx1 = all(IRF{2}.SGAP(1:12) <= 0);
fx_ok_r10p = @(sgap) (min(sgap(1:12)) < 0) && (mean(sgap(1:12)) < 0) && ...
    (find(sgap == min(sgap), 1) <= 12) && (sgap(find(abs(sgap) == max(abs(sgap)), 1)) < 0) && ...
    (isempty(find(sgap(1:12) > 0, 1)) || isequal(find(sgap(1:12) > 0), 1));
fx0 = fx_ok_r10p(IRF{1}.SGAP);
fx1 = fx_ok_r10p(IRF{2}.SGAP);
frep('\\n§3 THE fx_ok GATE LEG (a WALL, not a comparator): production''s window form (R10-P,\\n');
frep('  §1.-319) -- min/mean(Q1-12) < 0, trough <= Q12, peak < 0, positives confined to Q1\\n');
frep('  none  : %s (max over Q1-12 = %+.6f)\\n', string(fx0), max(IRF{1}.SGAP(1:12)));
frep('  hosts : %s (max over Q1-12 = %+.6f)\\n', string(fx1), max(IRF{2}.SGAP(1:12)));""")
n_anchors += 1

# ==================================================================================================
# rb3a_probe.m -- W5: RE-IMPLEMENTS the strict predicate as `fx12`, which KILLS the battery at
# :318 (`kill = 'K7-preview'`) when false. `dS1` was already windowed to Q1-12 at the source
# (`mlP+1:mlP+12`), so the trough-over-the-whole-path idiom needs the FULL T=200 simulation
# first (`dS1_full`), matching production's fx_tq exactly; the Q1-12 slice is then taken from
# that for min/mean/strict, same as W1-W4. No pin/ratchet (a preview-kill, not the parity record).
# ==================================================================================================

rb3a = sub(rb3a,
"""fx12 = NaN;
if k5
    dS1 = (ooT1.endo_simul(iS, mlP+1:mlP+12) - ooT0.endo_simul(iS, mlP+1:mlP+12));
    fx12 = all(dS1 <= 0);
end
frep('   §11.1 ruled property — the 10y RISES on a tightening (impact AND peak > 0) : %s\\n', string(s11));
frep('   fx_ok preview — s_gap <= 0 over Q1-12 on the k=1 shock : %s (walled in §6.2)\\n\\n', tf_or_na(fx12));""",
"""% R10-P §1.-319 (extended to W5, STAGE_SPEC_3_1_3_2_JOINT_v2.md §1 SCRIPT 1): fx12
% RE-IMPLEMENTED the strict `all(<=0)` predicate as a KILL condition (:318 below); replaced
% with the SAME production-window form (check_bk_var.m:180) the two parity scripts now carry,
% including a peak<0 term (no separate peak leg existed at this site to fold in unchanged).
% No pin/ratchet here -- this is a preview kill, not the parity record the ratchet guards.
% [superseded 2026-09-05] old form:
%   dS1 = (ooT1.endo_simul(iS, mlP+1:mlP+12) - ooT0.endo_simul(iS, mlP+1:mlP+12));
%   fx12 = all(dS1 <= 0);
fx12 = NaN; fx12_strict = NaN;
if k5
    dS1_full = (ooT1.endo_simul(iS, mlP+1:mlP+T) - ooT0.endo_simul(iS, mlP+1:mlP+T));
    dS1 = dS1_full(1:12);
    [~, fx1_tq] = min(dS1_full);              % trough over the WHOLE path (production's fx_tq idiom)
    fx1_pos = find(dS1 > 0);
    fx1_peak = dS1_full(find(abs(dS1_full) == max(abs(dS1_full)), 1));
    fx12_strict = all(dS1 <= 0);              % the OLD predicate -- PRINTED, never gating again
    fx12 = (min(dS1) < 0) && (mean(dS1) < 0) && (fx1_tq <= 12) && (fx1_peak < 0) && ...
           (isempty(fx1_pos) || isequal(fx1_pos, 1));
end
frep('   §11.1 ruled property — the 10y RISES on a tightening (impact AND peak > 0) : %s\\n', string(s11));
frep('   fx_ok preview (R10-P §1.-319: production''s window form + peak<0 + positives\\n');
frep('   confined to Q1) — s_gap over Q1-12 on the k=1 shock : %s (walled in §6.2)\\n', tf_or_na(fx12));
frep('   strict all(dS1(1:12)<=0) [diagnostic, not gating] : %s\\n\\n', tf_or_na(fx12_strict));""")
n_anchors += 1

print(f'[apply_r10p_wall] {n_anchors} anchors substituted across 5 existing files '
      f'(monetary_irf.m x3 [global, wall, reader -- each independently two-state idempotent], '
      f'pf_monetary_irf.m x3 [same], fragility_probe.m x1, convention_irf_probe.m x1, '
      f'rb3a_probe.m x1) + 1 new tracked pin file')

PIN_HEADER = (
"# fx_q1_pos_pin.txt -- R10-P (register §1.-319) ratchet on the auspac's Q1 FX positive\n"
"# dust. Guards monetary_irf.m's R0 leg and pf_monetary_irf.m's PF leg (fx_ok's Q1-only\n"
"# relaxation to production's window form, check_bk_var.m:180 / commit 4d184af1); the\n"
"# load-bearing auspac_s_peak<0 / irf.S(qs)<0 legs are UNCHANGED (production's 2026-08-10\n"
"# predicate, commit 886c6c37).\n"
"#\n"
"# Ratchet, not a threshold: the pinned value may not GROW past pinned+tol. A SHRINK is\n"
"# printed as a RE-PIN candidate and never auto-rewritten -- adjudicate, then re-pin by hand.\n"
"# tol = 2*options_.dynatol.f, read from the solver at run time by both scripts, never typed.\n"
"#\n"
"# Ground (M1 run 6, ADJUDICATION_M1_RUN6_AND_MEMO_R10.md, §(A)): production's own\n"
"# s_gap(Q1) on eps_i, REGIME=0 = +3.735e-05 -- POSITIVE, which falsified the auspac's old\n"
"# strict all(sw<=0) predicate against the very model it certifies against.\n"
"#\n"
"# Format: regime | auspac_q1_value | tol | production_q1_value\n"
"# Rows R0 / PF are written by monetary_irf.m / pf_monetary_irf.m on their OWN first run\n"
"# after this apply -- never typed here.\n"
)

if APPLY:
    open(MON, 'w', encoding='utf-8').write(mon)
    open(PF, 'w', encoding='utf-8').write(pf)
    open(FRAG, 'w', encoding='utf-8').write(frag)
    open(CONV, 'w', encoding='utf-8').write(conv)
    open(RB3A, 'w', encoding='utf-8').write(rb3a)
    if os.path.exists(PIN):
        print(f'[note] {PIN} already exists -- header left untouched, not overwritten')
    else:
        open(PIN, 'w', encoding='utf-8').write(PIN_HEADER)
        print('WRITTEN (new file, header only)', PIN)
    print('WRITTEN', MON, PF, FRAG, CONV, RB3A)
else:
    if os.path.exists(PIN):
        print(f'[note] {PIN} already exists on disk (dry run does not check its contents)')
    else:
        print(f'[note] dry run would WRITE (new file, header only): {PIN}')
    print('DRY RUN -- nothing written. Re-run with --apply.')
