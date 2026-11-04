#!/usr/bin/env python3
"""make_w3e_dump.py -- W3e diagnosis (register §1.-1129): write tools/w3e_dump_gates.m, a copy of the LIVE auspac/gates/pf_gates_auspac.m that
(1) writes its report to evidence/ instead of gates/, and (2) after the W3E-R solves dumps, for the T* = 320 pair the wall scores (permanent +10 %
commodity trend vs its grown control), every endogenous variable's permanent-minus-control deviation and the control level, quarter by quarter,
plus M_.params, and the witness pair's deviation (T* + 60 = 380) for the late-window check. Nothing else differs, so its solves are the gate's own. Run with W3E_DUMP=<prefix>; analyse with w3e_legs.py."""
import pathlib
H = pathlib.Path(__file__).resolve().parent; R = H.parents[4]
t = (R/'auspac'/'gates'/'pf_gates_auspac.m').read_text()
def rep(t, old, new):
    assert t.count(old) == 1, 'make_w3e_dump: anchor found %d times: %r' % (t.count(old), old[:80]); return t.replace(old, new)
t = rep(t, "report = fullfile(root, 'gates', 'pf_gates_auspac_report.txt');", "report = [getenv('W3E_DUMP') '_gates_report.txt'];   % W3e diagnosis copy: never the live report")
dump = r"""
% ---- W3e diagnosis dump (make_w3e_dump.py, register §1.-1129): the T* pair the wall scores
w3dpre = getenv('W3E_DUMP'); w3qq = S.mlP + (1:W3R_T);
w3DV = w3sol{1,3}(:, w3qq) - w3sol{1,2}(:, w3qq); w3CL = w3sol{1,2}(:, w3qq);
for w3f = {{'_dev.csv', w3DV}, {'_ctl.csv', w3CL}}
    fh = fopen([w3dpre w3f{1}{1}], 'w'); fprintf(fh, 'name'); fprintf(fh, ',q%d', 1:W3R_T); fprintf(fh, '\n');
    for w3i = 1:size(w3f{1}{2}, 1), fprintf(fh, '%s', M_.endo_names{w3i}); fprintf(fh, ',%.12e', w3f{1}{2}(w3i, :)); fprintf(fh, '\n'); end
    fclose(fh);
end
w3qw = S.mlP + (1:W3R_TW); w3DW = w3sol{2,3}(:, w3qw) - w3sol{2,2}(:, w3qw);   % the witness pair (T* + 60), the gate's own second solve
fh = fopen([w3dpre '_dev_witness.csv'], 'w'); fprintf(fh, 'name'); fprintf(fh, ',q%d', 1:W3R_TW); fprintf(fh, '\n');
for w3i = 1:size(w3DW, 1), fprintf(fh, '%s', M_.endo_names{w3i}); fprintf(fh, ',%.12e', w3DW(w3i, :)); fprintf(fh, '\n'); end; fclose(fh);
fh = fopen([w3dpre '_params.csv'], 'w'); for w3i = 1:numel(M_.param_names), fprintf(fh, '%s,%.12e\n', M_.param_names{w3i}, M_.params(w3i)); end; fclose(fh);
fprintf('W3E DUMP: WRITTEN %s_{dev,ctl,params}.csv (T* %d, %d endogenous)\n', w3dpre, W3R_T, size(w3DV, 1));
"""
t = rep(t, "w3sol(end+1, :) = {W3R_T, w3sol{1, 2}, w3or.endo_simul};          % rows: 1 = T*, 2 = witness, 3 = NC-R\n",
           "w3sol(end+1, :) = {W3R_T, w3sol{1, 2}, w3or.endo_simul};          % rows: 1 = T*, 2 = witness, 3 = NC-R\n" + dump)
(H/'w3e_dump_gates.m').write_text(t)
print('make_w3e_dump: wrote', H/'w3e_dump_gates.m')
