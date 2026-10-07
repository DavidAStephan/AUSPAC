% mw3_save_model_residual -- step 1 of the CS1 EXACT ROUTE (R154, register §1.-708). Writes the model's own consumption residual history
% (res_AU_HH_COR from auspac_baseline's calibrateresiduals on the live joint model) to $MW_RES_CSV (quarter,value). A temporary copy of
% auspac/parity/auspac_baseline.m, GENERATED from the tree's file with one save line after `dbase_full = merge(dbase, residuals);`, is put
% first on the path; the tree's file is never edited. CWD = auspac/model; called by name. Step 2: tools/mw3_cs1_exact_route.py.
assert(isfile(fullfile(pwd,'consumption_joint.mod'))); r = fileparts(pwd);
out = getenv('MW_RES_CSV'); assert(~isempty(out), 'set MW_RES_CSV');
src = fileread(fullfile(r, 'parity', 'auspac_baseline.m')); anc = sprintf('dbase_full = merge(dbase, residuals);\n');
assert(numel(strfind(src, anc)) == 1, 'mw3_save_model_residual: anchor not found exactly once in auspac_baseline.m');
hook = sprintf(['rr_ = residuals.res_AU_HH_COR; fid_ = fopen(''%s'', ''w''); for k_ = 1:numel(rr_.data), ' ...
                'fprintf(fid_, ''%%s,%%.12g\\n'', char(rr_.dates(k_)), rr_.data(k_)); end; fclose(fid_);\n'], out);
tmp = tempname; mkdir(tmp); fid = fopen(fullfile(tmp, 'auspac_baseline.m'), 'w'); fwrite(fid, strrep(src, anc, [anc hook])); fclose(fid);
addpath(r); addpath(fullfile(r,'parity')); addpath(fullfile(r,'blocks')); addpath(tmp);   % tmp LAST added = FIRST on the path
global M_ options_
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
auspac_baseline(40);
rmpath(tmp); rmdir(tmp, 's'); fprintf('MW3 residual written: %s\n', out);
