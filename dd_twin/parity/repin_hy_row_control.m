% repin_hy_row_control -- the controls for repin_hy_row.m, EVERY ONE OF WHICH CAN BE SEEN TO FAIL.
%
% Ladder row 1.2b (§1.-374, principal ruling 2). The row that motivated repin_hy_row.m paid FOUR
% over-claims to its verifier, one of them "a control that reads nothing from the model is not a
% control" and another "a remedy with no line that performs it". So each control below drives the
% REAL function against a REAL temp pin file and asserts on its OBSERVED behaviour; C2/C3/C4 assert
% that the function REFUSES, and each is run in a form where a missing refusal would be visible.
%
%   C1  UNARMED  -> no write, file byte-identical, readback = the PINNED value (not the measurement)
%   C2  BREACH   -> ERROR raised (identifier repin_hy_row:breach), file byte-identical
%   C3  UPWARD (inside tol) -> ERROR raised (repin_hy_row:upward), file byte-identical
%   C4  TWO live HY rows    -> ERROR raised (repin_hy_row:multipleHY), file byte-identical
%   C5  ARMED + downward    -> WRITES; the HY row carries the measurement at %.12e AND every other
%                              non-HY line (comments, R0, PF) survives byte-for-byte and IN ORDER,
%                              and EXACTLY ONE line is added -- the provenance comment
%   C5b provenance: an armed write adds a durable '# RE-PIN ... -> <new>' line to the pin file
%   C5c a PRE-EXISTING provenance line is left byte-identical (C5's keep() cannot see this)
%   C5d the stamp declares '| dir NO-GROW' -- the rule R3 enforced, so S4 need not read prose
%   C7  LOOSER tolerance -> ERROR (repin_hy_row:toleranceLoosened); C8 a TIGHTER one is allowed
%   C6  NEGATIVE CONTROL ON THE CONTROLS: a deliberately WRONG expectation is shown to fail, so a
%       reader can see these asserts are capable of firing at all.
%
% Run:  matlab -batch "addpath('dd_twin/parity'); repin_hy_row_control"

fprintf('\n=== repin_hy_row CONTROLS ===\n');
root = fileparts(mfilename('fullpath'));
tmpd = tempname; mkdir(tmpd);
allok = true;

BASE = sprintf([ ...
    '# a pin file fixture -- comments must survive byte-for-byte\n' ...
    '# second comment line\n' ...
    'R0 | 1.000000000000e+00 | 2.000e-02 | 9.294770e-01\n' ...
    'PF | 2.000000000000e+00 | 2.000e-02 | 9.294770e-01\n' ...
    'HY | 5.000000000000e-01 | 2.000e-02 | 9.294770e-01\n' ...
    '# trailing comment\n']);

function p = mkfix(tmpd, name, txt)
    p = fullfile(tmpd, name);
    fh = fopen(p, 'w'); fwrite(fh, txt); fclose(fh);
end

function ok = report(tag, ok, msg)
    fprintf('  %-4s %-58s : %s\n', tag, msg, string(ok));
end

% ---------------------------------------------------------------- C1 UNARMED -> no write
setenv('DD_TWIN_REPIN', '');
p = mkfix(tmpd, 'fx_q1_pos_pin.txt', BASE);
[dw, rb, ~] = repin_hy_row(p, 0.40, 2.0e-2, 0.929477);
c1 = ~dw && abs(rb - 0.50) < 1e-15 && isequal(fileread(p), BASE);
allok = allok && report('C1', c1, 'UNARMED: no write, readback = PINNED (0.50), file identical');

% ---------------------------------------------------------------- C2 BREACH -> refuse
setenv('DD_TWIN_REPIN', 'fx_q1_pos_pin.txt');
p = mkfix(tmpd, 'fx_q1_pos_pin.txt', BASE);
c2 = false;
try
    repin_hy_row(p, 0.90, 2.0e-2, 0.929477);          % 0.90 > 0.50 + 0.02  => BREACH
catch ME
    c2 = strcmp(ME.identifier, 'repin_hy_row:breach') && isequal(fileread(p), BASE);
end
allok = allok && report('C2', c2, 'BREACH armed: REFUSES (repin_hy_row:breach), file identical');

% ---------------------------------------------------------------- C3 UPWARD inside tol -> refuse
p = mkfix(tmpd, 'fx_q1_pos_pin.txt', BASE);
c3 = false;
try
    repin_hy_row(p, 0.51, 2.0e-2, 0.929477);          % 0.51 > 0.50 but inside tol => EROSION
catch ME
    c3 = strcmp(ME.identifier, 'repin_hy_row:upward') && isequal(fileread(p), BASE);
end
allok = allok && report('C3', c3, 'UPWARD inside tol: REFUSES (repin_hy_row:upward), file identical');

% ---------------------------------------------------------------- C4 two live HY rows -> refuse
TWO = strrep(BASE, '# trailing comment', 'HY | 6.000000000000e-01 | 2.000e-02 | 9.294770e-01');
p = mkfix(tmpd, 'fx_q1_pos_pin.txt', TWO);
c4 = false;
try
    repin_hy_row(p, 0.40, 2.0e-2, 0.929477);
catch ME
    c4 = strcmp(ME.identifier, 'repin_hy_row:multipleHY') && isequal(fileread(p), TWO);
end
allok = allok && report('C4', c4, 'TWO live HY rows: REFUSES (repin_hy_row:multipleHY)');

% ---------------------------------------------------------------- C5 armed + downward -> writes
p = mkfix(tmpd, 'fx_q1_pos_pin.txt', BASE);
[dw, rb, note] = repin_hy_row(p, 0.43, 2.0e-2, 0.929477);
after = fileread(p);
wrote_val = ~isempty(regexp(after, 'HY \| 4\.300000000000e-01 \| 2\.000e-02 \| 9\.294770e-01', 'once'));
% EVERY non-HY line survives byte-for-byte AND IN ORDER, and EXACTLY ONE line is added (the
% provenance comment). Positional equality is no longer the right test -- the '# RE-PIN' line is
% inserted above the row -- so compare the two sequences with the HY and RE-PIN lines removed.
lb = strsplit(BASE, sprintf('\n')); la = strsplit(after, sprintf('\n'));
keep = @(c) c(~cellfun(@(l) startsWith(strtrim(l), 'HY ') || startsWith(strtrim(l), '# RE-PIN '), c));
others = isequal(keep(lb), keep(la));
c5 = dw && wrote_val && others && abs(rb - 0.43) < 1e-15 && numel(la) == numel(lb) + 1;
allok = allok && report('C5', c5, 'ARMED downward: WRITES %.12e, other lines byte-identical, +1 line');
fprintf('       note: %s\n', note);

% ---------------------------------------------------------------- C5b provenance comment written
prov = ~isempty(regexp(after, '^# RE-PIN .* -> 4\.300000000000e-01', 'lineanchors', 'once'));
allok = allok && report('C5b', prov, 'ARMED: a run-written "# RE-PIN ... -> <new>" line is added');

% ---------------------------------------------------------------- C5c pre-existing provenance intact
% ⚠ C5's keep() strips ALL '# RE-PIN ' lines from both sides, so a MODIFICATION of a pre-existing
% provenance line would be invisible to it -- and that line is exactly the artefact check_stage S4
% now trusts. Assert it explicitly on a fixture that already carries one.
WITHPROV = strrep(BASE, 'HY | 5.000000000000e-01', ...
    ['# RE-PIN 2026-01-01T00:00:00 by repin_hy_row.m (armed X): HY 9.000000000000e-01 -> ' ...
     '5.000000000000e-01 | tol 2.000e-02 -> 2.000e-02' newline 'HY | 5.000000000000e-01']);
p = mkfix(tmpd, 'fx_q1_pos_pin.txt', WITHPROV);
repin_hy_row(p, 0.44, 2.0e-2, 0.929477);
afterP = fileread(p);
c5c = contains(afterP, '# RE-PIN 2026-01-01T00:00:00 by repin_hy_row.m (armed X): HY 9.000000000000e-01 -> 5.000000000000e-01 | tol 2.000e-02 -> 2.000e-02');
allok = allok && report('C5c', c5c, 'a PRE-EXISTING provenance line is left byte-identical');

% ---------------------------------------------------------------- C5d the stamp DECLARES the rule
% ⭐ THE DIRECTION RULE MUST BE A FACT THE RUN ESTABLISHES, NOT PROSE. check_stage S4 first read
% "may not GROW" out of the pin file's own header -- which S4 does not constrain -- so rewording it
% to "may not INCREASE" disarmed the rule silently and an upward hand edit was accepted. R3 above IS
% the no-grow rule, so the stamp records what was actually enforced, and S4 fails closed without it.
c5d = ~isempty(regexp(after, '# RE-PIN .* \| dir NO-GROW', 'once'));
allok = allok && report('C5d', c5d, 'the stamp DECLARES "| dir NO-GROW", the rule R3 enforced');

% ---------------------------------------------------------------- C7 LOOSER tolerance -> refuse
% ⭐ A RATCHET IS (VALUE, TOLERANCE) AND R2/R3 GUARD ONLY THE VALUE. Field 3 comes from the caller
% (for fx_q1, 2*options_.dynatol.f -- solver-derived and historically variable in this repo), so
% without R5 an armed re-pin could widen the half nobody was watching while R2/R3 passed silently.
p = mkfix(tmpd, 'fx_q1_pos_pin.txt', BASE);
c7 = false;
try
    repin_hy_row(p, 0.43, 5.0e-2, 0.929477);          % value fine, tolerance 0.02 -> 0.05
catch ME
    c7 = strcmp(ME.identifier, 'repin_hy_row:toleranceLoosened') && isequal(fileread(p), BASE);
end
allok = allok && report('C7', c7, 'LOOSER tolerance: REFUSES (repin_hy_row:toleranceLoosened)');

% ---------------------------------------------------------------- C8 a TIGHTER tolerance is allowed
p = mkfix(tmpd, 'fx_q1_pos_pin.txt', BASE);
[dw8, ~, ~] = repin_hy_row(p, 0.43, 1.0e-2, 0.929477);
c8 = dw8 && ~isempty(regexp(fileread(p), 'HY \| 4\.300000000000e-01 \| 1\.000e-02', 'once'));
allok = allok && report('C8', c8, 'TIGHTER tolerance: ALLOWED (a ratchet may tighten)');

% ---------------------------------------------------------------- C6 the controls can fail
c6bad = isequal(fileread(p), BASE);   % MUST be false: C5 just changed the file
c6 = ~c6bad;
allok = allok && report('C6', c6, 'NEGATIVE: a deliberately wrong expectation is FALSE (asserts fire)');

setenv('DD_TWIN_REPIN', '');
rmdir(tmpd, 's');
fprintf('\nREPIN_HY_ROW CONTROLS: %s\n\n', string(allok));
assert(allok, 'repin_hy_row_control: at least one control FAILED');
