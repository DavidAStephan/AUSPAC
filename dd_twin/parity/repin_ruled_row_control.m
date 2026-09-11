% repin_ruled_row_control -- the controls for repin_ruled_row.m, EVERY ONE OF WHICH CAN BE SEEN TO FAIL.
%
% Ladder row 3.2 (rulings R25/R25a/R30, §1.-385/-386). Each control drives the REAL function against a
% REAL temp pin file and a temp rulings fixture, and asserts on OBSERVED behaviour: a refusal must raise
% its own identifier AND leave the file byte-identical; a declined licence must leave it byte-identical.
%
%   Q1  UNARMED -> no write, byte-identical, readback = the PINNED value
%   Q1b armed only for ANOTHER file -> no write
%   Q1c UNARMED on a MALFORMED pin file (two R0 rows) -> no write and NO ERROR (unarmed cannot fail)
%   Q2  an armed id with no row in the rulings file -> ERROR (repin_ruled_row:noRuling)
%   Q2b an armed ruling with no `[repin: ...]` token (PROSE naming the pin is not enough) -> ERROR
%   Q2c the armed ruling's token does not cover the regime (R0,PF armed, HY breached) -> no write
%   Q3  NOT a breach (inside tol) -> ERROR (repin_ruled_row:notBreach)
%   Q5  armed, TWO live R0 rows -> ERROR (repin_ruled_row:rowCount)
%   Q6  TWO armed rulings covering R0 -> ERROR (repin_ruled_row:ambiguous)
%   Q7  a STRUCK ruling row that still carries a token -> ERROR (repin_ruled_row:withdrawn)
%   Q7b an amendment whose PARENT is struck -> ERROR (repin_ruled_row:withdrawn)
%   W1  armed + breach -> ONE row + ONE stamp, fields 3/4 VERBATIM, every other line in order
%   W1b the stamp parses under check_stage S4's own rules
%   Q4  a SECOND write for R0 under the same ruling -> ERROR (repin_ruled_row:spent), byte-identical
%   W2  the same ruling on ANOTHER covered regime (PF) is still allowed -- one-shot is PER REGIME
%   W3  two rulings armed, the HY one writes HY and its stamp names IT, not R0/PF's
%   W4  an AMENDMENT with a live parent (R92a) writes, and its stamp names the amendment id
%   N   NEGATIVE CONTROL ON THE CONTROLS: a deliberately WRONG expectation is shown to fail.
%
% Run:  matlab -batch "addpath('dd_twin/parity'); repin_ruled_row_control"

fprintf('\n=== repin_ruled_row CONTROLS ===\n');
tmpd = tempname; mkdir(tmpd);
allok = true;
BASE = sprintf([ ...
    '# a pin file fixture -- comments must survive byte-for-byte\n' ...
    '# PIN-CLASS: MEASURED\n' ...
    'R0 | -4.124619347179e-02 | 2.000e-09 | 3.735000e-05\n' ...
    'PF | -4.125805429825e-02 | 1.594e-09 | 3.735000e-05\n' ...
    '# RE-PIN 2026-09-08T12:00:00 by hyb_monetary_irf.m (FIRST WRITE, no prior row): HY (none) -> -3.455934765016e-02 | tol (none) -> 1.594e-09 | dir NO-GROW\n' ...
    'HY | -3.455934765016e-02 | 1.594e-09 | 3.735000e-05\n' ...
    '# trailing comment\n']);
RUL = fullfile(tmpd, 'RULINGS.md');
fh = fopen(RUL, 'w');
fwrite(fh, sprintf(['| R | disposition | dependants |\n|---|---|---|\n' ...
    '| R99 | ONE adjudicated `FX_Q1_POS_PIN` re-pin; HY is NOT covered [repin: fx_q1_pos_pin.txt R0,PF] | 3.2 |\n' ...
    '| R98 | names `FX_Q1_POS_PIN` and fx_q1_pos_pin.txt in PROSE only, no token | - |\n' ...
    '| R96 | the HY re-pin, on its own ground [repin: fx_q1_pos_pin.txt HY] | 3.2 |\n' ...
    '| R95 | a duplicate R0 licence [repin: fx_q1_pos_pin.txt R0] | - |\n' ...
    '| R94 | ~~a reversed licence [repin: fx_q1_pos_pin.txt R0]~~ struck by §1.-999 | - |\n' ...
    '| R93 | ~~a reversed parent ruling~~ | - |\n' ...
    '| R93a | AMENDMENT of R93 [repin: fx_q1_pos_pin.txt R0] | - |\n' ...
    '| R92 | a live parent ruling, prose only | - |\n' ...
    '| R92a | AMENDMENT of R92 [repin: fx_q1_pos_pin.txt R0] | - |\n']));
fclose(fh);
P = fullfile(tmpd, 'fx_q1_pos_pin.txt');
BREACH = 1.761422e-05;
F = 'fx_q1_pos_pin.txt';
TWO = strrep(BASE, 'PF | -4.125805429825e-02', 'R0 | -4.125805429825e-02');

% ---------------------------------------------------------------- Q1 / Q1b / Q1c
mkfix(P, BASE); setenv('DD_TWIN_REPIN_RULED', '');
[w, rb] = repin_ruled_row(P, 'R0', BREACH, 'control', RUL);
ok = ~w && strcmp(fileread(P), BASE) && rb == -4.124619347179e-02;
allok = report('Q1', ok, 'UNARMED -> no write, byte-identical, readback = pinned') && allok;
allok = declines('Q1b', P, BASE, 'R99:fx_phase_pin.txt', 'R0', BREACH, RUL, 'armed only for ANOTHER file -> no write') && allok;
mkfix(P, TWO); setenv('DD_TWIN_REPIN_RULED', '');
try
    w = repin_ruled_row(P, 'R0', BREACH, 'control', RUL); ok = ~w && strcmp(fileread(P), TWO);
catch
    ok = false;
end
allok = report('Q1c', ok, 'UNARMED on a malformed pin file -> no write, NO ERROR') && allok;

% ---------------------------------------------------------------- refusals
allok = refuses('Q2',  P, BASE, ['R97:' F], 'R0', BREACH, RUL, 'repin_ruled_row:noRuling',    'armed id with no ruling row -> ERROR') && allok;
allok = refuses('Q2b', P, BASE, ['R98:' F], 'R0', BREACH, RUL, 'repin_ruled_row:rulingScope', 'ruling names the pin in PROSE, no token -> ERROR') && allok;
allok = declines('Q2c', P, BASE, ['R99:' F], 'HY', 3.735e-05, RUL, 'token [R0,PF] armed, HY breached -> no write, breach stands') && allok;
allok = refuses('Q3',  P, BASE, ['R99:' F], 'R0', -4.124619347179e-02 + 1e-9, RUL, 'repin_ruled_row:notBreach', 'inside tol (not a breach) -> ERROR') && allok;
allok = refuses('Q5',  P, TWO,  ['R99:' F], 'R0', BREACH, RUL, 'repin_ruled_row:rowCount',   'armed, TWO live R0 rows -> ERROR') && allok;
allok = refuses('Q6',  P, BASE, ['R99:' F ',R95:' F], 'R0', BREACH, RUL, 'repin_ruled_row:ambiguous', 'TWO armed rulings cover R0 -> ERROR') && allok;
allok = refuses('Q7',  P, BASE, ['R94:' F], 'R0', BREACH, RUL, 'repin_ruled_row:withdrawn', 'STRUCK ruling row still carrying a token -> ERROR') && allok;
allok = refuses('Q7b', P, BASE, ['R93a:' F], 'R0', BREACH, RUL, 'repin_ruled_row:withdrawn', 'amendment whose PARENT is struck -> ERROR') && allok;

% ---------------------------------------------------------------- W1 the write
mkfix(P, BASE); setenv('DD_TWIN_REPIN_RULED', ['R99:' F]);
[w, rb, nt] = repin_ruled_row(P, 'R0', BREACH, 'control', RUL);
A = strsplit(fileread(P), sprintf('\n')); B = strsplit(BASE, sprintf('\n'));
r0 = A(startsWith(A, 'R0 |'));
f  = strtrim(strsplit(r0{1}, '|'));
stampIdx = find(startsWith(A, '# RE-PIN ') & contains(A, '(RULED R99, R0,'));
rest = A; rest([stampIdx, find(startsWith(A, 'R0 |'))]) = [];
restB = B; restB(startsWith(B, 'R0 |')) = [];
ok = w && abs(rb - BREACH) < 1e-18 && strcmp(f{2}, sprintf('%.12e', BREACH)) && strcmp(f{3}, '2.000e-09') ...
     && strcmp(f{4}, '3.735000e-05') && numel(A) - numel(B) == 1 && numel(stampIdx) == 1 && isequal(rest, restB) ...
     && stampIdx == find(startsWith(A, 'R0 |')) - 1 && contains(nt, 'SPENT');
allok = report('W1', ok, 'armed + breach -> ONE row + ONE stamp, fields 3/4 verbatim, rest in order') && allok;

% ---------------------------------------------------------------- W1b the stamp parses under S4's rules
st = A{stampIdx}; seg = strsplit(st, '|');
ok = ~isempty(regexp(st, '^# RE-PIN \d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2} ', 'once')) ...
     && contains(seg{1}, ['-> ' f{2}]) && contains(seg{2}, ['-> ' f{3}]) ...
     && ~isempty(regexp(st, '\|\s*dir\s+NO-GROW\s*$', 'once'));
allok = report('W1b', ok, 'stamp: timestamp, -> val, -> tol, dir NO-GROW (S4''s parse)') && allok;

% ---------------------------------------------------------------- Q4 one-shot
AFTER = fileread(P);
try
    repin_ruled_row(P, 'R0', BREACH + 1, 'control', RUL); ok = false;
catch err
    ok = strcmp(err.identifier, 'repin_ruled_row:spent') && strcmp(fileread(P), AFTER);
end
allok = report('Q4', ok, 'SECOND write for R0 under R99 -> ERROR, byte-identical') && allok;

% ---------------------------------------------------------------- W2 per-regime
[w, rb] = repin_ruled_row(P, 'PF', BREACH, 'control', RUL);
ok = w && abs(rb - BREACH) < 1e-18 && numel(strsplit(fileread(P), sprintf('\n'))) == numel(A) + 1;
allok = report('W2', ok, 'same ruling on PF -> allowed (one-shot is PER REGIME)') && allok;

% ---------------------------------------------------------------- W3 the HY ruling, selected by token
mkfix(P, BASE); setenv('DD_TWIN_REPIN_RULED', ['R99:' F ',R96:' F]);
[w, rb] = repin_ruled_row(P, 'HY', BREACH, 'control', RUL);
A3 = strsplit(fileread(P), sprintf('\n'));
ok = w && abs(rb - BREACH) < 1e-18 && any(contains(A3, '(RULED R96, HY,')) && ~any(contains(A3, '(RULED R99'));
allok = report('W3', ok, 'R99+R96 armed, HY breached -> written under R96, never R99') && allok;

% ---------------------------------------------------------------- W4 an amendment with a live parent
mkfix(P, BASE); setenv('DD_TWIN_REPIN_RULED', ['R92a:' F]);
[w, rb] = repin_ruled_row(P, 'R0', BREACH, 'control', RUL);
A4 = strsplit(fileread(P), sprintf('\n'));
ok = w && abs(rb - BREACH) < 1e-18 && any(contains(A4, '(RULED R92a, R0,'));
allok = report('W4', ok, 'amendment R92a (live parent R92) -> writes, stamp names R92a') && allok;

% ---------------------------------------------------------------- N negative
neg = strcmp(f{3}, '9.999e-09');
report('N', ~neg, 'NEGATIVE: a WRONG expectation (tol 9.999e-09) is seen to FAIL');
allok = allok && ~neg;

setenv('DD_TWIN_REPIN_RULED', '');
rmdir(tmpd, 's');
fprintf('\nREPIN_RULED_ROW CONTROLS: %s\n', string(allok));
if ~allok, error('repin_ruled_row_control: a control FAILED'); end

function mkfix(p, txt)
    fh = fopen(p, 'w'); fwrite(fh, txt); fclose(fh);
end

function ok = report(tag, ok, msg)
    fprintf('  %-4s %-66s : %s\n', tag, msg, string(ok));
end

function ok = refuses(tag, P, txt, arm, regime, val, RUL, ident, msg)
    mkfix(P, txt); setenv('DD_TWIN_REPIN_RULED', arm);
    try
        repin_ruled_row(P, regime, val, 'control', RUL); ok = false;
    catch err
        ok = strcmp(err.identifier, ident) && strcmp(fileread(P), txt);
    end
    ok = report(tag, ok, msg);
end

function ok = declines(tag, P, txt, arm, regime, val, RUL, msg)
    mkfix(P, txt); setenv('DD_TWIN_REPIN_RULED', arm);
    [w, rb] = repin_ruled_row(P, regime, val, 'control', RUL);
    pinned = regexp(txt, ['(?m)^' regime ' \| ([-+0-9.e]+)'], 'tokens', 'once');
    ok = report(tag, ~w && strcmp(fileread(P), txt) && rb == str2double(pinned{1}), msg);
end
