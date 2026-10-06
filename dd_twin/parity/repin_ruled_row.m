function [didWrite, readback, note] = repin_ruled_row(pinfile, regime, measured, caller, rulingsFile)
% repin_ruled_row -- THE RULED VERB: a ONE-SHOT, run-written re-pin of a BREACHED ratchet row, licensed
% by a named, LIVE ruling in PROVISIONAL_RULINGS.md whose machine SCOPE TOKEN covers that exact file and
% regime -- and by nothing else.
%
% ⭐⭐⭐ WHY IT EXISTS (ladder row 3.2, rulings R25/R25a/R30, register §1.-385/-386). repin_hy_row.m is the
% only re-pin path, and it REFUSES exactly this operation -- a breach (R2) and an upward move (R3) --
% which is right for a routine re-pin and makes a RULED one impossible without a hand edit. check_stage
% S4 forbids the hand edit ("written BY A RUN, never by a build"), and the lesson of row 5.4 is standing:
% when a ruled operation has no verb, ADD THE VERB -- never hand-edit the guarded artefact.
%
% ⛔ WHAT THIS IS NOT. It is NOT a widening and NOT a second repin_hy_row: it refuses every move that is
% not a breach (a move inside the ratchet belongs to repin_hy_row.m), it never touches the tolerance
% or the production field (both copied VERBATIM), and it is spent after one write per regime.
%
% ⭐ THE SCOPE IS A TOKEN, NOT PROSE. A ruling licenses a re-pin only through a machine token in its
% own row, `[repin: <pin basename> <REGIME>[,<REGIME>...]]`. R25's row names HY in its PROSE (to say HY
% is NOT covered), so a prose match would license exactly the regime the ruling excludes -- the
% fail-open class check_stage S4 paid for at design v4 (§1.-375). Unknown or absent token = no licence.
% The rulings file is APPEND-ONLY, so a token for an EXISTING ruling lives in an appended AMENDMENT row
% `| <id><letter> |` (R25a for R25), and the amendment is void if its PARENT is struck.
% ⛔ A REVERSED RULING IS STRUCK THROUGH, never deleted (that file's own protocol), so a struck or
% WITHDRAWN row -- the ruling's or its parent's -- licenses nothing (found by the verifier on row 3.2:
% `| R25 | ~~...~~ |` still carried a matchable token).
%
% REFUSALS, each driven by repin_ruled_row_control.m and each able to be seen to fail:
%   Q1  UNARMED (the default), or armed only for other files -> no write, NEVER an error (an unarmed
%       battery must not be able to fail inside this function, whatever the pin file looks like).
%   Q2  an armed ruling id has NO row `| <id> |` (or its amendment's parent has none) -> ERROR.
%   Q2b an armed ruling's row carries no `[repin: <this file> ...]` token -> ERROR.
%   Q2c no armed ruling's token covers THIS regime -> no write; the BREACH STANDS.
%   Q3  NOT A BREACH (measured <= pinned + tol) -> ERROR. The ruling licenses a breach, nothing else.
%   Q4  the covering ruling is SPENT for this regime (a `(RULED <id>, <regime>,` stamp is already in
%       the file) -> ERROR. One-shot: a ruling cannot launder the NEXT breach.
%   Q5  armed, and not exactly ONE live row for the regime, or a row without 4 fields -> ERROR.
%   Q6  TWO armed rulings cover the same regime -> ERROR (ambiguous licence).
%   Q7  the ruling's row, or its amendment's parent row, is STRUCK (`~~`) or WITHDRAWN -> ERROR.
%
% ARMING.  DD_TWIN_REPIN_RULED="<id>:<pin basename>[,<id>:<pin basename>...]", e.g.
%     DD_TWIN_REPIN_RULED="R25a:fx_q1_pos_pin.txt,R30:fx_q1_pos_pin.txt" zsh dd_twin/run_step.sh <TAG>
% The caller prints the returned note into its report, so an armed run is undeniable in the artefact.
%
% THE STAMP. One comment line directly above the rewritten row, in the form check_stage S4 parses:
%   # RE-PIN <ts> by <caller> (RULED <id>, <regime>, adjudicated UP re-pin of a BREACH -- one-shot):
%     <regime> <old> -> <new> | tol <t> -> <t> | dir NO-GROW
% `dir NO-GROW` is the file's rule GOING FORWARD and is deliberately unchanged: S4 would reject this
% upward move if it ever saw it as a BUILD diff, which is correct -- a build may never do this; a
% run under a ruling may, and the landing commit carries that run's token (Check PP).

    didWrite = false;
    note     = '';
    readback = NaN;
    [~, b, e] = fileparts(pinfile);
    baseName = [b e];
    if nargin < 5 || isempty(rulingsFile)
        repo = fileparts(fileparts(fileparts(mfilename('fullpath'))));
        rulingsFile = fullfile(repo, 'research', 'model_build/dd_twin_port/ecb_ladder_2026-09-02', 'PROVISIONAL_RULINGS.md');
    end

    txt   = fileread(pinfile);
    raw   = strsplit(txt, sprintf('\n'));
    isCom = ~cellfun('isempty', regexp(raw, '^\s*(#|$)', 'once'));
    isReg = ~isCom & cellfun(@(l) startsWith(strtrim(l), [regime ' ']), raw);
    if sum(isReg) == 1
        tok0 = strsplit(raw{find(isReg, 1)}, '|');
        if numel(tok0) == 4, readback = str2double(tok0{2}); end
    end

    % ---- Q1: arming, FIRST -- unarmed this function cannot raise --------------------------
    arm = strtrim(getenv('DD_TWIN_REPIN_RULED'));
    if isempty(arm)
        note = sprintf('RULED RE-PIN: NOT ARMED -- %s %s pinned %.12e held (DD_TWIN_REPIN_RULED unset)', ...
                       baseName, regime, readback);
        return
    end
    pairs = strtrim(strsplit(arm, ','));
    ids = {};
    for k = 1:numel(pairs)
        pp = strsplit(pairs{k}, ':');
        if numel(pp) ~= 2 || isempty(regexp(strtrim(pp{1}), '^R\d+[a-z]?$', 'once'))
            error('repin_ruled_row:badArming', ...
                  'DD_TWIN_REPIN_RULED entries must be "<R-id>:<pin basename>", got "%s"', pairs{k});
        end
        if strcmp(strtrim(pp{2}), baseName), ids{end+1} = strtrim(pp{1}); end %#ok<AGROW>
    end
    if isempty(ids)
        note = sprintf('RULED RE-PIN: armed (%s) for no ruling on %s -- %s pinned %.12e held', ...
                       arm, baseName, regime, readback);
        return
    end

    % ---- Q5: armed -- exactly one well-formed live row for the regime -----------------------
    if sum(isReg) ~= 1
        error('repin_ruled_row:rowCount', '%s: %d live %s rows -- a ruled re-pin REPLACES exactly one', ...
              baseName, sum(isReg), regime);
    end
    idx = find(isReg, 1);
    tok = strsplit(raw{idx}, '|');
    if numel(tok) ~= 4
        error('repin_ruled_row:badRow', '%s: %s row must have exactly 4 fields, got %d', baseName, regime, numel(tok));
    end
    pinned   = str2double(tok{2});
    pintol   = str2double(tok{3});
    readback = pinned;

    % ---- Q2 / Q2b / Q2c / Q6 / Q7: live rulings, a token, and ONE covers the regime --------
    rl = strsplit(fileread(rulingsFile), sprintf('\n'));
    rowOf  = @(id) rl(startsWith(rl, ['| ' id ' |']));
    struck = @(r) contains(r, '~~') || ~isempty(regexpi(r, 'WITHDRAWN', 'once'));
    cover = {};
    for k = 1:numel(ids)
        row = rowOf(ids{k});
        if numel(row) ~= 1
            error('repin_ruled_row:noRuling', '%s: %d rows "| %s |" in %s -- a ruled re-pin needs exactly one ruling', ...
                  baseName, numel(row), ids{k}, rulingsFile);
        end
        if struck(row{1})
            error('repin_ruled_row:withdrawn', '%s: ruling %s is STRUCK or WITHDRAWN -- it licenses nothing', baseName, ids{k});
        end
        if ~isempty(regexp(ids{k}, '[a-z]$', 'once'))          % an amendment: its parent must be live too
            parent = ids{k}(1:end-1);
            prow = rowOf(parent);
            if numel(prow) ~= 1
                error('repin_ruled_row:noRuling', '%s: amendment %s has %d parent rows "| %s |"', ...
                      baseName, ids{k}, numel(prow), parent);
            end
            if struck(prow{1})
                error('repin_ruled_row:withdrawn', '%s: amendment %s is VOID -- its parent %s is STRUCK or WITHDRAWN', ...
                      baseName, ids{k}, parent);
            end
        end
        tokS = regexp(row{1}, ['\[repin:\s*' regexptranslate('escape', baseName) '\s+([A-Z0-9,]+)\]'], 'tokens', 'once');
        if isempty(tokS)
            error('repin_ruled_row:rulingScope', ['%s: ruling %s carries no `[repin: %s <REGIMES>]` scope token ' ...
                  '-- prose licenses nothing'], baseName, ids{k}, baseName);
        end
        if any(strcmp(strsplit(tokS{1}, ','), regime)), cover{end+1} = ids{k}; end %#ok<AGROW>
    end
    if isempty(cover)
        note = sprintf(['RULED RE-PIN: armed ruling(s) %s do NOT cover %s %s -- the BREACH STANDS, pinned ' ...
                        '%.12e held'], strjoin(ids, ','), baseName, regime, pinned);
        return
    end
    if numel(cover) > 1
        error('repin_ruled_row:ambiguous', '%s %s: armed rulings %s ALL cover this regime -- one licence, not two', ...
              baseName, regime, strjoin(cover, ','));
    end
    rid = cover{1};

    % ---- Q3: a breach, and only a breach ---------------------------------------------------
    if ~(measured > pinned + pintol)
        error('repin_ruled_row:notBreach', ['%s %s: measured %.12e is NOT a breach of pinned %.12e + tol %.3e ' ...
              '-- a ruled re-pin licenses a BREACH only; a move inside the ratchet belongs to repin_hy_row.m'], ...
              baseName, regime, measured, pinned, pintol);
    end

    % ---- Q4: one-shot per regime -----------------------------------------------------------
    spent = ~cellfun('isempty', regexp(raw, ['^\s*#\s*RE-PIN .*\(RULED ' rid ', ' regime ','], 'once'));
    if any(spent)
        error('repin_ruled_row:spent', '%s: ruling %s is SPENT for %s -- it re-pinned this row once already', ...
              baseName, rid, regime);
    end

    % ---- the write: ONE stamp + ONE replaced row; fields 3 and 4 verbatim -----------------
    t3 = strtrim(tok{3}); t4 = strtrim(tok{4});
    stamp  = sprintf(['# RE-PIN %s by %s (RULED %s, %s, adjudicated UP re-pin of a BREACH -- one-shot): ' ...
                      '%s %.12e -> %.12e | tol %s -> %s | dir NO-GROW'], ...
                     datestr(now, 'yyyy-mm-ddTHH:MM:SS'), caller, rid, regime, regime, pinned, measured, t3, t3);
    newRow = sprintf('%s | %.12e | %s | %s', regime, measured, t3, t4);
    raw = [raw(1:idx-1), {stamp, newRow}, raw(idx+1:end)];
    fh = fopen(pinfile, 'w'); fwrite(fh, strjoin(raw, sprintf('\n'))); fclose(fh);

    back = strsplit(fileread(pinfile), sprintf('\n'));
    bRow = back(~cellfun('isempty', regexp(back, ['^\s*' regime ' \|'], 'once')));
    assert(numel(bRow) == 1, 'repin_ruled_row: read-back found %d %s rows', numel(bRow), regime);
    bt = strsplit(bRow{1}, '|');
    readback = str2double(bt{2});
    didWrite = true;
    note = sprintf(['RULED RE-PIN WRITTEN BY THIS RUN (%s): %s %s %.12e -> %.12e ; tol %s and production field ' ...
                    'unchanged ; one-shot -- %s is now SPENT for %s'], rid, baseName, regime, pinned, measured, t3, rid, regime);
end
