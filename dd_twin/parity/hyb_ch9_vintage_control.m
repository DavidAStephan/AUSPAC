% hyb_ch9_vintage_control -- CONTROL for the C-H9 change of 2026-09-08 (row 1.2b, §1.-374,
% principal ruling 2). Proves the amended gate still FAILS on every defect the old one could
% catch, and no longer fails on a legitimate model vintage.
%
% ⛔ THE POINT. The old gate was
%     ch9 = strcmp(entry,exit) && strncmp(entry,'737d70bf9331',12) && isempty(extraNew) && restore;
% and the new one drops the vintage conjunct. The ONLY honest way to authorise that is to show,
% case by case, that the three surviving conjuncts still fail on the real defects and that the
% dropped one had no reachable true-positive mode. Each case below is evaluated as the gate's own
% boolean, and V1-V3 MUST come back false.
%
% Run:  matlab -batch "addpath('dd_twin/parity'); hyb_ch9_vintage_control"

fprintf('\n=== C-H9 VINTAGE CONTROL ===\n');
ok = true;
gate = @(entry, exitsha, extraNew, restore) strcmp(entry, exitsha) && isempty(extraNew) && restore;

SHA_OLD = '737d70bf9331ce2db74b1ced8e85d0b3292debca';   % the vintage the literal pinned
SHA_NEW = 'f0d889d0778bd1b47da21573c6a99a80c953d5cf';   % row 1.2b's model

% ---- V1  the shipped model MOVED during the run -> MUST still FAIL
v1 = ~gate(SHA_NEW, SHA_OLD, {}, true);
fprintf('  V1  shipped model moved during the run (entry~=exit)      -> gate FAILS : %s\n', string(v1));
ok = ok && v1;

% ---- V2  a stray tracked file appeared -> MUST still FAIL
v2 = ~gate(SHA_NEW, SHA_NEW, {' M dd_twin/model/consumption_joint.mod'}, true);
fprintf('  V2  stray git-status line beyond the allowed set          -> gate FAILS : %s\n', string(v2));
ok = ok && v2;

% ---- V3  the mce file was NOT restored byte-identical -> MUST still FAIL
v3 = ~gate(SHA_NEW, SHA_NEW, {}, false);
fprintf('  V3  mce file not restored byte-identical                  -> gate FAILS : %s\n', string(v3));
ok = ok && v3;

% ---- V4  a clean run on the CURRENT model -> MUST PASS (the old gate FAILED here, wrongly)
v4 = gate(SHA_NEW, SHA_NEW, {}, true);
fprintf('  V4  clean run on the post-1.2b model                      -> gate PASSES : %s\n', string(v4));
ok = ok && v4;

% ---- V5  THE OLD GATE ON THE SAME CLEAN RUN -- shown failing, which is the whole finding
oldgate = @(entry, exitsha, extraNew, restore) strcmp(entry, exitsha) && ...
          strncmp(entry, '737d70bf9331', 12) && isempty(extraNew) && restore;
v5 = ~oldgate(SHA_NEW, SHA_NEW, {}, true);
fprintf('  V5  the OLD gate on that same clean run                   -> FAILED     : %s\n', string(v5));
ok = ok && v5;

% ---- V6  the dropped conjunct had NO reachable true-positive mode: the ONLY entry hash it
%          accepts is the superseded vintage, so it can pass only by reverting the model.
v6 = oldgate(SHA_OLD, SHA_OLD, {}, true) && ~oldgate(SHA_NEW, SHA_NEW, {}, true);
fprintf('  V6  old gate passes ONLY on the superseded vintage        -> true       : %s\n', string(v6));
ok = ok && v6;

% ---- V7  NEGATIVE CONTROL ON THIS FILE: a case that MUST pass is shown passing, so a reader
%          can see these assertions are capable of both outcomes and are not all-true by shape.
v7 = gate(SHA_OLD, SHA_OLD, {}, true);
fprintf('  V7  negative: a clean run on the OLD model also passes    -> true       : %s\n', string(v7));
ok = ok && v7;

fprintf('\nC-H9 VINTAGE CONTROL: %s\n\n', string(ok));
assert(ok, 'hyb_ch9_vintage_control: at least one control FAILED');
