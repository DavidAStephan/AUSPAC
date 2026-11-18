function out = employment_xcovid_nls(dbase, rangePAC, eparams_c)
% employment_xcovid_nls -- ROW LB1 (MW5.1, R153, register §1.-708): the market employment host's CONDITIONAL NLS (EC speed held at
% b0_n, the ROW L1 design) on the ex-2020Q1-2021Q4 sample, EXACTLY: one free dummy per excluded quarter absorbs that quarter's residual.
% The dummies live ONLY in an estimation copy of this block's model, GENERATED here from employment.mod's own text (so the two cannot
% drift) and compiled in a temporary folder; they never reach the cherrypick or the joint model. The caller's globals (M_, oo_,
% options_) are saved and restored, so the block continues on its own model with the estimates returned here.
% Called by employment.m right after the full-sample conditional NLS (kept as the comparator). Returns cL1/tL1/cdy/tdy (the host's lag
% and growth legs), the eight dummy estimates, and the excluded quarters. The generator asserts every anchor exactly once.
global M_ oo_ options_
Msave = M_; osave = oo_; opsave = options_;
here = pwd; assert(isfile(fullfile(here, 'employment.mod')), 'employment_xcovid_nls: CWD must be auspac/blocks');
src = fileread(fullfile(here, 'employment.mod'));
Q = {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'};
% E3 of the forecast evaluation (register §1.-715): a quarter OUTSIDE the estimation range rangePAC (an origin before 2021Q4) gets NO
% dummy -- it has no residual to absorb -- instead of failing the assert below. With all eight inside (every record vintage) the
% generated model and the estimate are unchanged: same names, same order, same text.
Q = Q(ismember(string(Q), string(strings(rangePAC)))); nq = numel(Q);
dn = cellfun(@(q) ['AU_D' q(3:4) q(5:6)], Q, 'UniformOutput', false);      % AU_D20Q1 ...
pn = arrayfun(@(k) sprintf('au_dq%d', k), 1:nq, 'UniformOutput', false);
A1 = 'AU_LSTAR_MKT_L   // ROW IG5';   % ROW LDY (programme A3): was the AU_Y_GAP declaration, which the row removed
A2 = sprintf('parameters\n');
A3 = '  + au_l_dy*diff(AU_YHAT_NM_DEM)';   % ROW LDY (programme A3): the host leg's text
for a = {A1, A2, A3}
    n = numel(strfind(src, a{1})); assert(n == 1, 'employment_xcovid_nls: anchor "%s" found %dx in employment.mod', strtrim(a{1}), n);
end
if nq > 0   % E3: no quarter in range = the block's own model, estimated on the same range
src = strrep(src, A1, [strjoin(dn, sprintf('\n')) sprintf('\n') A1]);
src = strrep(src, A2, [A2 strjoin(pn, sprintf('\n')) sprintf('\n')]);
terms = strjoin(cellfun(@(p, d) [p '*' d], pn, dn, 'UniformOutput', false), ' + ');
src = strrep(src, A3, ['  + ' terms sprintf('\n') A3]);
% initialise the dummy parameters right after the parameters block closes (the first ';' line after the declaration)
ip = strfind(src, [A2 pn{1}]); jp = regexp(src(ip:end), '\n;\s*\n', 'once') + ip + 1;
src = [src(1:jp) sprintf('%s = 0;\n', pn{:}) src(jp+1:end)];
end
tmp = tempname; mkdir(tmp);
inc = regexp(src, '@#include "([^"]+)"', 'tokens');
for k = 1:numel(inc), copyfile(fullfile(here, inc{k}{1}), tmp); end
fid = fopen(fullfile(tmp, 'employment_xcovid.mod'), 'w'); fwrite(fid, src); fclose(fid);
cleanup = onCleanup(@() restore(here, tmp, Msave, osave, opsave));
cd(tmp);
dynare('employment_xcovid', 'nopreprocessoroutput', 'notime');
% the estimation copy starts from the CALLER's parameter values (the ported and OLS-estimated ones), matched by name
[tf, loc] = ismember(M_.param_names, Msave.param_names);
M_.params(tf) = Msave.params(loc(tf));
dbx = dbase;
for k = 1:nq
    x = zeros(dbx.nobs, 1); x(dbx.dates == dates(Q{k})) = 1;
    assert(sum(x) == 1, 'employment_xcovid_nls: quarter %s not on the dbase', Q{k});
    dbx.(dn{k}) = dseries(x, dbx.dates(1), dn{k});
end
pac.initialize('pac_l');
pac.update.expectation('pac_l');
ep = eparams_c; for k = 1:nq, ep.(pn{k}) = 0; end
pac.estimate.nls('AU_HRS_PAC', ep, dbx, rangePAC, 'annealing');
nm = oo_.pac.pac_l.parnames; b = oo_.pac.pac_l.estimator; t = oo_.pac.pac_l.student;
g = @(p) b(strcmp(nm, p)); gt = @(p) t(strcmp(nm, p));
% R378: the EC leg too, when the caller frees it (empty on the conditional design, where EC is held)
out = struct('cL1', g('au_l_pac_L1'), 'tL1', gt('au_l_pac_L1'), 'cdy', g('au_l_dy'), 'tdy', gt('au_l_dy'), 'cEC', g('au_ecm_pac_l'), 'tEC', gt('au_ecm_pac_l'), ...
             'dummies', cellfun(g, pn), 'quarters', {Q});
assert(isscalar(out.cL1) && isscalar(out.cdy) && isfinite(out.tL1) && isfinite(out.tdy), ...
       'employment_xcovid_nls: the ex-2020-21 conditional NLS did not return both legs');
end

function restore(here, tmp, Msave, osave, opsave)
global M_ oo_ options_
cd(here); M_ = Msave; oo_ = osave; options_ = opsave;
if isfolder(tmp), rmdir(tmp, 's'); end
end
