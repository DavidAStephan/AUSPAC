function [didWrite, readback, note] = repin_hy_row(pinfile, measured, tol, field4)
% repin_hy_row -- ARMED, RATCHET-SAFE, IN-PLACE REPLACE of a pin file's single live `HY ` row.
%
% ⭐⭐⭐ WHY THIS EXISTS, and it closes a THREE-WAY CONTRADICTION the repo carried in writing
% (ladder row 1.2b, register §1.-374, PRINCIPAL RULING 2 of 2026-09-08):
%
%   1. `fx_q1_pos_pin.txt` / `fx_phase_pin.txt` headers:  "adjudicate, then re-pin BY HAND".
%   2. `dd_twin/aux/check_stage.py` S4:                   a changed pin row "must be written BY A
%                                                          RUN, never by a build" -- i.e. NEVER by hand.
%   3. `hyb_monetary_irf.m:528` / `:580` assert message:  "a re-pin must REPLACE, never append"
%                                                          -- while the code had NO replace path at all,
%                                                          only `fopen(...,'a')` guarded by
%                                                          `if ~any(hy_is_hy)` (first-write-only).
%
% Those three cannot all be satisfied. (1) is forbidden by (2); (3) demands an operation no line
% performed. The measured consequence, found on row 1.2b's own battery L56B: once the model moves,
% a present-but-stale HY row makes `ch2a = abs(readback - measured) < 1e-12 || ~any(hy_is_hy)` false
% on BOTH disjuncts, so C-H2 and then C-H9 go false and the HYB exhibit prints
% `VOID -- nothing is adjudicated from this run` on EVERY SUBSEQUENT BATTERY. Not one vintage: the
% exhibit goes PERMANENTLY DARK, which is this project's named dominant failure mode.
%
% ⛔ WHAT THIS IS NOT. It is NOT a widening. No wall, tolerance or ratchet is loosened, and C-H2 is
% NOT touched: after an armed re-pin the pinned field IS the measurement, so C-H2 passes ON ITS
% ORIGINAL DEFINITION. The exhibit un-VOIDs because the pin became correct and current, which is
% exactly what "the re-pin is OWED to a run" always meant -- never because a check got weaker.
%
% ⛔ FIVE REFUSALS. They cover BOTH halves of the ratchet -- the value (R2/R3) and the
% tolerance (R5) -- so an armed re-pin cannot launder a failure or widen either half:
%   R1  UNARMED (the default) -> no write. Ratchet behaviour is byte-identical to before this file
%       existed. Arming is per-file and explicit; there is no blanket "re-pin everything".
%   R2  A BREACH (measured > pinned + tol) -> ERROR. A re-pin must NEVER be usable to escape the
%       failure the ratchet exists to raise. This is the load-bearing refusal.
%   R3  An UPWARD move (measured > pinned) -> ERROR, even when it is inside tolerance. Both files
%       say "the pinned value may not GROW"; a pin that could be nudged up a little on each run is
%       not a ratchet, it is a slow leak. Only a move at-or-below the pin may be written.
%   R4  More than one live `HY ` row -> ERROR (the files' own stated invariant).
%   R5  A LOOSER tolerance -> ERROR. A ratchet is (value, tolerance) and R2/R3 guard only the
%       value; field 3 comes from the caller (for fx_q1, `2*options_.dynatol.f`, solver-derived and
%       historically variable), so without this an armed re-pin could widen the half nobody watches.
%
% ARMING.  Environment variable `DD_TWIN_REPIN`, a comma-separated list of pin file BASENAMES:
%     DD_TWIN_REPIN="fx_q1_pos_pin.txt,fx_phase_pin.txt" matlab -batch "..."
% The arming token is echoed into the report by the caller, so an armed run is undeniable in the
% artefact rather than inferable from a diff.
%
% Every non-`HY ` line -- comments, the R0/PF rows, blank lines, trailing newline -- is preserved
% byte-for-byte; only the single live HY row is rewritten, at %.12e, by the run that measured it.
%
% Controls that can be SEEN TO FAIL: dd_twin/parity/repin_hy_row_control.m exercises R1-R5 plus the
% write path on a temp copy and asserts the byte-preservation of every other line.

    didWrite = false;
    note     = '';

    [~, base, ext] = fileparts(pinfile);
    baseName = [base ext];

    % ---- R1: arming ---------------------------------------------------------------------
    armRaw = getenv('DD_TWIN_REPIN');
    armed  = false;
    if ~isempty(armRaw)
        armList = strtrim(strsplit(armRaw, ','));
        armed   = any(strcmp(armList, baseName));
    end

    txt   = fileread(pinfile);
    raw   = strsplit(txt, sprintf('\n'));
    isCom = ~cellfun('isempty', regexp(raw, '^\s*(#|$)', 'once'));
    isHY  = ~isCom & cellfun(@(l) startsWith(strtrim(l), 'HY '), raw);

    % ---- R4: the files' own invariant ----------------------------------------------------
    if sum(isHY) > 1
        error('repin_hy_row:multipleHY', ...
              '%s: %d live HY rows -- a re-pin must REPLACE, never append', baseName, sum(isHY));
    end
    if ~any(isHY)
        readback = measured;   % no row to replace; the caller's first-write branch owns this
        note     = sprintf('RE-PIN: not applicable to %s (no live HY row; first-write branch owns it)', baseName);
        return
    end

    idx    = find(isHY, 1);
    tokRow = strsplit(raw{idx}, '|');
    if numel(tokRow) ~= 4
        error('repin_hy_row:badRow', '%s: HY row must have exactly 4 fields, got %d', baseName, numel(tokRow));
    end
    pinned = str2double(tokRow{2});
    pintol = str2double(tokRow{3});
    readback = pinned;

    if ~armed
        note = sprintf(['RE-PIN: NOT ARMED for %s -- pinned %.12e held, measured %.12e. ' ...
                        'Arm with DD_TWIN_REPIN="%s" to have THE RUN write it at full precision.'], ...
                       baseName, pinned, measured, baseName);
        return
    end

    % ---- R2: never launder a breach ------------------------------------------------------
    if measured > pinned + pintol
        error('repin_hy_row:breach', ...
              ['%s: REFUSING to re-pin a BREACH -- measured %.12e > pinned %.12e + tol %.3e. ' ...
               'A re-pin may never be used to escape the failure the ratchet exists to raise.'], ...
              baseName, measured, pinned, pintol);
    end

    % ---- R3: never erode the ratchet upward ----------------------------------------------
    if measured > pinned
        error('repin_hy_row:upward', ...
              ['%s: REFUSING an UPWARD re-pin -- measured %.12e > pinned %.12e (inside tol %.3e, ' ...
               'but this file says the pinned value may not GROW). A pin nudged up each run is a ' ...
               'slow leak, not a ratchet.'], baseName, measured, pinned, pintol);
    end

    % ---- R5: A RATCHET IS (VALUE, TOLERANCE) AND R2/R3 GUARD ONLY THE VALUE ---------------
    % Found by the verifier on this row's own review. Field 3 is written FROM THE CALLER, and for
    % fx_q1 that caller is `tol = 2*options_.dynatol.f` -- a SOLVER-DERIVED quantity that has
    % varied across runs in this repo. An armed re-pin under a looser dynatol.f would write a
    % looser tolerance while R2 and R3 both passed silently, widening the ratchet through the half
    % nobody was watching. The tolerance may TIGHTEN or stay, never LOOSEN.
    % ⚠ COMPARE AT THE RESOLUTION THE FIELD IS STORED AT. Field 3 is written `%.3e`, so the value
    % read back from the file has THREE significant figures while the live `tol` (for fx_q1,
    % 2*options_.dynatol.f) carries full double precision. Comparing them raw makes an IDENTICAL
    % tolerance look loosened by rounding dust -- which is exactly what happened on this row's first
    % armed run, where R5 refused a re-pin whose tolerance had not moved at all. This is the same
    % precision-mismatch class §1.-374 recorded against fx_q1_pos_pin's own 7-s.f. artefact: A
    % COMPARISON MUST BE MADE AT THE PRECISION THE NUMBER IS STORED AT.
    tolStored = str2double(sprintf('%.3e', tol));
    if tolStored > pintol
        error('repin_hy_row:toleranceLoosened', ...
              ['%s: REFUSING to re-pin with a LOOSER tolerance -- new %.3e > pinned %.3e ' ...
               '(compared at the %%.3e resolution the field is stored at). A ratchet is ' ...
               '(value, tolerance); widening either is a widening.'], ...
              baseName, tolStored, pintol);
    end

    % ---- the write: replace ONE line + a DURABLE provenance comment ------------------------
    % ⭐⭐⭐ THE PROVENANCE MUST LIVE IN THE FILE THAT CHANGED. check_stage S4 must be able to tell
    % a run-written row from a hand-typed one, and the first two attempts both failed: hunting the
    % report's one-time "RE-PIN WRITTEN BY THIS RUN" line broke as soon as the next UNARMED battery
    % overwrote that report (too ephemeral), and accepting any report line carrying the value near
    % the word "measured" accepted a hand edit that simply COPIED the printed measurement (too
    % available -- demonstrated by the verifier, and my own negative control had only ever tried a
    % WRONG value). The durable, non-accidental record is a comment written BY THIS RUN into the
    % pin file itself, which travels with the pin forever and gives the file a re-pin history.
    % ⚠ ITS HONEST LIMIT: a determined hand could write both the row and a matching comment. S4
    % narrows that twice -- only the NEWEST provenance line counts (otherwise EVERY value the pin
    % has ever held stays hand-writable, and for these ratchets rolling BACK is an UPWARD move that
    % R3 forbids in the writer but that no hand edit ever consults), and S4 rejects a move in the
    % file's declared-forbidden direction whatever the provenance says. ⛔ EARLIER NOTES HERE CALLED
    % THE RESIDUE "a forged TIGHTENING, the harmless half". THAT WAS FALSIFIED THREE TIMES -- by a
    % header reword, by an unrecognised `| dir` token, and by simply DELETING the row -- and is
    % WITHDRAWN rather than re-hedged. In-file evidence is hand-writable by construction; what this
    % buys is that a shortcut is VISIBLE and EFFORTFUL, and no stronger claim is made.
    % ⭐⭐⭐ THE STAMP CARRIES THE DIRECTION RULE, BECAUSE PROSE CANNOT (verifier, fourth accepting
    % path). S4's direction check first read the phrase "may not GROW" out of the pin file's own
    % HEADER COMMENT -- and S4 constrains comments not at all, so rewording one phrase to "may not
    % INCREASE" disarmed the rule silently and an upward hand edit was ACCEPTED. A guard that hinges
    % on an unprinted, hand-editable string is the very defect this row removed from C-H9. So the
    % rule is written HERE, by the run. ⭐ AND `| dir` IS DEFINED AS A PROPERTY OF THE FILE, recorded
    % by whichever run writes -- NOT as "the rule this call happened to enforce". That definition is
    % what S4 consumes (it governs the row from now on), it is the only reading under which the
    % FIRST-WRITE stamp is warranted (a first write has no prior value, so no direction could have
    % been violated), and it closes the loose end the earlier wording left: R3 below enforces
    % no-grow UNCONDITIONALLY, so "the rule my R3 ran" would be a claim about this function rather
    % than about the file, and would be wrong on a future NO-SHRINK pin. ⚠ THE OBLIGATION THAT
    % DEFINITION CREATES: a pin file whose ratchet is not no-grow must not be handed to this
    % function until R3 is made file-aware. Both live files are no-grow. S4 FAILS CLOSED -- a changed
    % row whose newest stamp declares no direction, or an unrecognised one, is REJECTED.
    stamp = sprintf(['# RE-PIN %s by repin_hy_row.m (armed DD_TWIN_REPIN=%s): HY %.12e -> %.12e ' ...
                     '| tol %.3e -> %.3e | dir NO-GROW'], datestr(now, 'yyyy-mm-ddTHH:MM:SS'), ...
                    armRaw, pinned, measured, pintol, tol);
    raw = [raw(1:idx-1), {stamp}, raw(idx:end)];
    idx = idx + 1;
    raw{idx} = sprintf('HY | %.12e | %.3e | %.6e', measured, tol, field4);
    fh = fopen(pinfile, 'w');
    if fh < 0, error('repin_hy_row:open', 'cannot open %s for writing', pinfile); end
    fwrite(fh, strjoin(raw, sprintf('\n')));
    fclose(fh);

    didWrite = true;
    readback = measured;
    note     = sprintf(['RE-PIN WRITTEN BY THIS RUN (armed via DD_TWIN_REPIN=%s): %s HY row ' ...
                        '%.12e -> %.12e (a move at-or-below the pin; R2/R3 refusals cleared).'], ...
                       armRaw, baseName, pinned, measured);
end
