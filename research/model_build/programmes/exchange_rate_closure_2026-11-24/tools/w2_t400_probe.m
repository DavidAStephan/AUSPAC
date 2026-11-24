% w2_t400_probe -- PROGRAMME SW, option (a) (the principal 2026-11-25): wall W2's construction (pf_gates_auspac.m:110-138, jumper reversion under the
% transitory +100 bp) READ at T = 400, the horizon production walled it at (@Q395/T400). A MEASUREMENT, not a wall: pf_gates_auspac and its bar are
% untouched. pf_exhibit_setup(200) already solves the 2T = 400 no-shock path and derives PESTAR there, and row EM's reference is attached at exactly
% 400 quarters (pf_emref_attach), so the no-shock path below is that path re-solved and the shocked one shares its terminal condition.
% Windows: Q186-190 (the gate's, as a T = 400 path sees them), Q386-390 (the same distance from the terminal as the gate's) and Q391-395 (production's).
%   cd <repo>; $AUSPAC_MATLAB -batch "run('research/model_build/programmes/exchange_rate_closure_2026-11-24/tools/w2_t400_probe.m')"
repo = fileparts(fileparts(fileparts(fileparts(fileparts(fileparts(mfilename('fullpath')))))));
addpath(fullfile(repo, 'auspac')); addpath(auspac_paths('dynare')); dynare_config; set(0, 'DefaultFigureVisible', 'off');
root = fullfile(repo, 'auspac');
for f = {'', 'probes', 'parity', 'gates', 'model'}, addpath(fullfile(root, f{1})); end
out = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'evidence', 'w2_t400_report.txt');
try
    cd(fullfile(root, 'model'));
    S = pf_exhibit_setup(200);
    global M_ %#ok<GVMIS,TLEV>
    N = 2*200;
    b0 = S.fullb; b0.guess = S.oo2T0.endo_simul;
    [ooC, dC] = pf_solve_auspac(N, S.a, b0);
    bs = S.fullb; bs.shock = true; bs.guess = ooC.endo_simul;
    [ooS, dS] = pf_solve_auspac(N, S.a, bs);
    fid = fopen(out, 'w');
    fprintf(fid, 'W2 AT T = 400 (programme SW option (a); a measurement, the wall is unchanged) | %s | joint %s\n', datestr(now, 'yyyy-mm-dd HH:MM:SS'), M_.fname);
    fprintf(fid, 'no-shock relres %.3e | shocked relres %.3e (wall 1e-10)\n', dC.relres, dS.relres);
    fprintf(fid, '%-24s %-11s %-11s %-11s %-11s\n', 'PE state', 'peak', 'Q186-190', 'Q386-390', 'Q391-395');
    W = {186:190, 386:390, 391:395}; worst = zeros(1, 3);
    for k = 1:numel(S.a.ipe)
        dev = ooS.endo_simul(S.a.ipe(k), S.mlP+(1:N)) - ooC.endo_simul(S.a.ipe(k), S.mlP+(1:N));
        pk = max(abs(dev)); if pk < 1e-8, continue; end
        r = cellfun(@(w) mean(abs(dev(w))) / pk, W); worst = max(worst, r);
        fprintf(fid, '%-24s %-11.3e %-11.3e %-11.3e %-11.3e\n', M_.endo_names{S.a.ipe(k)}, pk, r);
    end
    fprintf(fid, 'WORST ratio (wall 1e-2): Q186-190 %.3e | Q386-390 %.3e | Q391-395 %.3e\n', worst);
    fprintf(fid, 'W2 T400 PROBE: DONE\n'); fclose(fid);
    fprintf('%s', fileread(out));
catch ME
    fprintf('W2 T400 PROBE: ABORTED\n%s\n', getReport(ME, 'extended', 'hyperlinks', 'off'));
end
