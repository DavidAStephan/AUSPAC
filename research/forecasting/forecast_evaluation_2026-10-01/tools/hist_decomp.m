function hist_decomp()
% hist_decomp -- E6 / P3 of the dd forecast evaluation (PREREG §13, R159): the R0 historical shock decomposition of 2019Q1..launch on the
% record launch. CWD = <clone>/auspac/model. Re-simulates the window from data initial conditions with the inverted residuals of each
% SUBSET of the seven groups of P3_GROUPS.txt switched on (the others zero over the window; every non-residual exogenous held at its
% data path), all 2^7 = 128 subsets, and writes v(S) for CPI year-ended inflation, GDP year-ended growth and the unemployment rate to
% FE_OUT/decomp_vS.csv. decomp.py computes the one-at-a-time and Shapley contributions from it (MATLAB-free).
% WALL D1: the all-on subset reproduces the data (the inversion) to 1e-6; WALL D2: every subset simulates and is finite.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'hist_decomp: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'blocks'));
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0, 'DefaultFigureVisible', 'off');
global M_ options_ oo_ %#ok<GVMIS,NUSED>
fe = fileparts(fileparts(mfilename('fullpath'))); out = getenv('FE_OUT'); if isempty(out), out = fullfile(fe, 'results', 'decomp'); end
if ~isfolder(out), mkdir(out); end
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
setenv('AUSPAC_RES_CARRY', '');
[~, ~, ~, last, desc] = auspac_baseline(8, struct('res_carry', 'rebase', 'trend', true));
R = desc.residuals;
db = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
drop = intersect(db.name, R.name); for k = 1:numel(drop), db{drop{k}} = []; end
db = equation.evaluate(db, pe_eval_names());
db = db(dates('1994Q1'):last);
[db, ~] = checkdatabaseforinversion(db((R.dates(1) - 2):last), M_);
full = merge(db, R);
innov = full{M_.exo_names{:}};
allv = [setdiff(M_.exo_names, R.name); M_.endo_names]; dm = full{allv{:}};
st = dates('2019Q1'); n = length(st:last);
gl = splitlines(strtrim(string(fileread(fullfile(fe, 'P3_GROUPS.txt'))))); gl = gl(~startsWith(gl, '#'));
gp = split(gl, ','); rname = cellstr(gp(:, 1)); rgrp = cellstr(gp(:, 2));
GR = {'demand', 'supply', 'foreign', 'commodity', 'policy', 'fiscal', 'beliefs'};
X0 = innov(st:last).data; en = innov.name;
% POST-HOC SENSITIVITY (NOT pre-registered; FE_DECOMP_BASE=mean): a group switched OFF holds each residual at its PRE-WINDOW mean
% (first inverted quarter .. 2018Q4) instead of zero, so standing level wedges carried by the residuals stay in the base path.
OFF = zeros(1, numel(en)); basemode = getenv('FE_DECOMP_BASE'); if isempty(basemode), basemode = 'zero'; end
if strcmp(basemode, 'mean')
    Xp = innov(R.dates(1):(st-1)).data; isr = startsWith(en, 'res_'); OFF(isr) = mean(Xp(:, isr), 1, 'omitnan');
end
missing = setdiff(rname, en); assert(isempty(missing), 'hist_decomp: residuals of P3_GROUPS.txt not in the model: %s', strjoin(missing, ', '));
unassigned = setdiff(en(startsWith(en, 'res_')), rname); assert(isempty(unassigned), 'hist_decomp: residuals with no group: %s', strjoin(unassigned, ', '));
gcol = cellfun(@(g) find(ismember(en, rname(strcmp(rgrp, g)))), GR, 'UniformOutput', false);
ic = dm(firstobservedperiod(dm):st-1);
hq = (st-4):last; nh = length(hq);
pq0 = db.AU_PQ((st-4):(st-1)).data; y0 = db.AU_YER((st-4):(st-1)).data;
V = zeros(128, n, 3); t0 = tic;
for mask = 0:127
    X = X0;
    for g = 1:7, if ~bitget(mask, g), X(:, gcol{g}) = repmat(OFF(gcol{g}), n, 1); end, end
    s = simul_backward_model(ic, n, dseries(X, st, en));
    pq = [pq0; s.AU_PQ(st:last).data]; y = [y0; s.AU_YER(st:last).data]; u = s.AU_U(st:last).data;
    V(mask+1, :, 1) = 100*(pq(5:end)./pq(1:end-4) - 1);
    V(mask+1, :, 2) = 100*(y(5:end)./y(1:end-4) - 1);
    V(mask+1, :, 3) = u;
    assert(all(isfinite(V(mask+1, :, :)), 'all'), 'hist_decomp WALL D2: subset %d is not finite', mask);
end
pqd = db.AU_PQ(hq).data; yd = db.AU_YER(hq).data; ud = db.AU_U(st:last).data;
D = [100*(pqd(5:end)./pqd(1:end-4) - 1), 100*(yd(5:end)./yd(1:end-4) - 1), ud];
d1 = max(abs(squeeze(V(128, :, :)) - D), [], 'all');
lab = strings(st:last); lab = string(lab(:));
fid = fopen(fullfile(out, 'decomp_vS.csv'), 'w');
fprintf(fid, 'mask,var,%s\n', strjoin(lab, ','));
vn = {'CPI_YE', 'GDP_YE', 'U'};
for mask = 0:127, for v = 1:3, fprintf(fid, '%d,%s,%s\n', mask, vn{v}, strjoin(compose('%.12g', V(mask+1, :, v)), ',')); end, end
for v = 1:3, fprintf(fid, 'data,%s,%s\n', vn{v}, strjoin(compose('%.12g', D(:, v)'), ',')); end
fclose(fid);
fid = fopen(fullfile(out, 'decomp_walls.txt'), 'w');
[~, sha] = system('git hash-object consumption_joint.mod');
fprintf(fid, 'base mode (switched-off residuals): %s\n', basemode);
fprintf(fid, 'hist_decomp | %s | model sha1 %s | window %s..%s (%d q) | groups %s | 128 subsets in %.0f s\n', ...
        char(datetime('now'), 'yyyy-MM-dd HH:mm:ss'), strtrim(sha), char(st), char(last), n, strjoin(GR, ','), toc(t0));
fprintf(fid, 'WALL D1 all-on reproduces the data (CPI YE, GDP YE, U): max |diff| %.3e : %d\n', d1, d1 < 1e-6);
fprintf(fid, 'WALL D2 every subset finite: 1\nDECOMP_DONE %s\n', ifelse(d1 < 1e-6, 'WALLS PASS', 'A WALL FAILED'));
fclose(fid);
fprintf('hist_decomp: D1 %.3e -> %s\n', d1, out);
end
function v = ifelse(c, a, b), if c, v = a; else, v = b; end, end
