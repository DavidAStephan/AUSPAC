% w1_only -- WALL W1 ALONE (guess-independence of the forward no-shock solve), outside the PF battery (programme CO, 2026-11-14).
% A light battery (R418) does not run the forward gates, and W1 once failed unseen after two light landings (register 1.-1174, ROW CO-W1).
% This is the W1 block of auspac/gates/pf_gates_auspac.m, statement for statement, WITHOUT its phase-2 precondition and WITHOUT writing the
% gate report: it prints to stdout and to the file named by W1_OUT. NOT a battery leg and not a token the scoreboard reads; a READ.
%   cd auspac/model; PF_SETUP_CACHE=1 W1_OUT=<file> $AUSPAC_MATLAB -batch "addpath('<repo>/research/.../tools'); w1_only"
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'w1_only: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(auspac_paths('dynare')); dynare_config; set(0, 'DefaultFigureVisible', 'off');
addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'gates')); addpath(fullfile(root, 'model'));
outf = getenv('W1_OUT'); assert(~isempty(outf), 'w1_only: W1_OUT is required'); t0 = tic;
T = 200;
S = pf_exhibit_setup(T);
[ooC, dC] = pf_solve_ramp(T, S.a, S.fullb);
b100 = S.fullb; b100.guess = S.ooT0.endo_simul(:, 1:S.mlP+100+S.a.mldP);
[oo100, d100] = pf_solve_auspac(100, S.a, b100);
bW = S.fullb;
if d100.ok || d100.relres < 1e-10, bW.guess = pf_grow_continue(oo100.endo_simul, S.mlP, 100, T, S.a.mldP); end
[ooW, dW] = pf_solve_auspac(T, S.a, bW);
okw1solve = dC.relres < 1e-10 && dW.relres < 1e-10;
w1dev = 0;
for i = 1:size(ooC.endo_simul, 1)
    xc = ooC.endo_simul(i, S.mlP+(1:100)); xw = ooW.endo_simul(i, S.mlP+(1:100));
    w1dev = max(w1dev, max(abs(xc - xw)) / max(1, max(abs(xw))));
end
w1 = okw1solve && w1dev <= 1e-8;
sha = strtrim(evalc('system(''git hash-object consumption_joint.mod'');'));
L = {sprintf('W1 ONLY (tools/w1_only.m) | %s | joint %s | T = %d | %.0f s', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), sha(1:min(12, end)), T, toc(t0)), ...
     sprintf('  ramp-A solve: converged %s, rel resid %.2e | chain-B (via T=100): %s, %.2e | T=100 seed: %s, %.2e', string(dC.ok), dC.relres, string(dW.ok), dW.relres, string(d100.ok), d100.relres), ...
     sprintf('  worst relative A-vs-B deviation over Q1-100 = %.3e (wall 1e-8)', w1dev)};
if isfield(dW, 'flatfp'), L{end+1} = sprintf('  generic flat terminal: %d variable(s): %s', dW.nflatfp, strjoin(cellstr(dW.flatfp), ', ')); end
L{end+1} = sprintf('W1 ONLY: %s', string(w1));
fid = fopen(outf, 'w'); fprintf(fid, '%s\n', L{:}); fclose(fid); fprintf('%s\n', L{:});
