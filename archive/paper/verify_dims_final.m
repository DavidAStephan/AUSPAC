% verify_dims_final.m -- FINAL VERIFIER live serial compile, DEFAULT build (no -D flags).
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -sd archive -batch "verify_dims_final"
addpath('/Applications/MATLAB_R2026a.app/toolbox/local');
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
clear oo_ M_ options_;
dynare au_pac.mod nograph
outdir = fullfile('..','research','paper_rdp/rdp_fix_2026-07-31','_verifier');
if ~exist(outdir,'dir'); mkdir(outdir); end
fid = fopen(fullfile(outdir,'dims_live.txt'),'w');
fprintf(fid,'endo_nbr=%d\n', M_.endo_nbr);
fprintf(fid,'exo_nbr=%d\n', M_.exo_nbr);
fprintf(fid,'param_nbr=%d\n', M_.param_nbr);
fprintf(fid,'orig_endo_nbr=%d\n', M_.orig_endo_nbr);
fprintf(fid,'aux_vars=%d\n', numel(M_.aux_vars));
fprintf(fid,'eq_nbr=%d\n', M_.eq_nbr);
fprintf(fid,'exo_det_nbr=%d\n', M_.exo_det_nbr);
fclose(fid);
% names
writecell(cellstr(M_.endo_names), fullfile(outdir,'endo_names.txt'));
writecell(cellstr(M_.exo_names),  fullfile(outdir,'exo_names.txt'));
% params: name<TAB>value
pn = cellstr(M_.param_names);
fid = fopen(fullfile(outdir,'params_live.tsv'),'w');
for i=1:numel(pn)
    fprintf(fid,'%s\t%.10g\n', pn{i}, M_.params(i));
end
fclose(fid);
fprintf('DIMS %d %d %d (orig %d, aux %d)\n', M_.endo_nbr, M_.exo_nbr, M_.param_nbr, M_.orig_endo_nbr, numel(M_.aux_vars));
