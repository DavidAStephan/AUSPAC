function out = prices_xcovid_nls(dbase, rangePAC, eparams_pc)
% prices_xcovid_nls -- ROW RI.G (register §1.-796; PREREG_RI_G.md): the price host's CONDITIONAL NLS (EC speed and ULC leg held at their
% ported values, ROW E1-pq) on the ex-2020Q1-2021Q4 sample, EXACTLY: one free dummy per excluded quarter absorbs that quarter's residual.
% Row LB1's device (employment_xcovid_nls.m, R153) applied to E1-pq: the dummies live ONLY in an estimation copy of prices.mod, GENERATED
% here from the block's own text (so the two cannot drift) and compiled in a temporary folder; they never reach the cherrypick or the joint
% model. The caller's globals (M_, oo_, options_) are saved and restored. Returns cL1/tL1 (the host's lag), the dummy estimates and the
% excluded quarters. A quarter outside rangePAC gets no dummy (E3 of the forecast evaluation). Every anchor is asserted exactly once.
global M_ oo_ options_
Msave = M_; osave = oo_; opsave = options_;
here = pwd; assert(isfile(fullfile(here, 'prices.mod')), 'prices_xcovid_nls: CWD must be auspac/blocks');
src = fileread(fullfile(here, 'prices.mod'));
Q = {'2020Q1','2020Q2','2020Q3','2020Q4','2021Q1','2021Q2','2021Q3','2021Q4'};
Q = Q(ismember(string(Q), string(strings(rangePAC)))); nq = numel(Q);
dn = cellfun(@(q) ['AU_D' q(3:4) q(5:6)], Q, 'UniformOutput', false);      % AU_D20Q1 ...
pn = arrayfun(@(k) sprintf('au_pdq%d', k), 1:nq, 'UniformOutput', false);
A1 = sprintf('varexo\nAU_PITAR_DEV   // ROW N3.1');
A2 = sprintf('\nparameters\n');
A3 = sprintf('  + au_pq_pac_L1*diff(log(AU_PQ_NM(-1)))\n');
for a = {A1, A2, A3}
    n = numel(strfind(src, a{1})); assert(n == 1, 'prices_xcovid_nls: anchor "%s" found %dx in prices.mod', strtrim(a{1}), n);
end
if nq > 0
src = strrep(src, A1, [sprintf('varexo\n') strjoin(dn, sprintf('\n')) sprintf('\nAU_PITAR_DEV   // ROW N3.1')]);
src = strrep(src, A2, [A2 strjoin(pn, sprintf('\n')) sprintf('\n')]);
terms = strjoin(cellfun(@(p, d) [p '*' d], pn, dn, 'UniformOutput', false), ' + ');
src = strrep(src, A3, [A3 '  + ' terms sprintf('\n')]);
ip = strfind(src, [A2 pn{1}]); jp = regexp(src(ip:end), '\n;\s*\n', 'once') + ip + 1;
src = [src(1:jp) sprintf('%s = 0;\n', pn{:}) src(jp+1:end)];
end
tmp = tempname; mkdir(tmp);
inc = regexp(src, '@#include "([^"]+)"', 'tokens');
for k = 1:numel(inc), copyfile(fullfile(here, inc{k}{1}), tmp); end
fid = fopen(fullfile(tmp, 'prices_xcovid.mod'), 'w'); fwrite(fid, src); fclose(fid);
cleanup = onCleanup(@() restore(here, tmp, Msave, osave, opsave));
cd(tmp);
dynare('prices_xcovid', 'nopreprocessoroutput', 'notime');
[tf, loc] = ismember(M_.param_names, Msave.param_names);
M_.params(tf) = Msave.params(loc(tf));
dbx = dbase;
for k = 1:nq
    x = zeros(dbx.nobs, 1); x(dbx.dates == dates(Q{k})) = 1;
    assert(sum(x) == 1, 'prices_xcovid_nls: quarter %s not on the dbase', Q{k});
    dbx.(dn{k}) = dseries(x, dbx.dates(1), dn{k});
end
pac.initialize('pac_pq');
pac.update.expectation('pac_pq');
ep = eparams_pc; for k = 1:nq, ep.(pn{k}) = 0; end
rngsave = rng;   % the caller's RNG stream continues from here; restored below so this extra fit cannot shift any later annealing draw
pac.estimate.nls('AU_PRICE_PAC', ep, dbx, rangePAC, 'annealing');
nm = oo_.pac.pac_pq.parnames; b = oo_.pac.pac_pq.estimator; t = oo_.pac.pac_pq.student;
g = @(p) b(strcmp(nm, p)); gt = @(p) t(strcmp(nm, p));
out = struct('cL1', g('au_pq_pac_L1'), 'tL1', gt('au_pq_pac_L1'), 'dummies', cellfun(g, pn), 'quarters', {Q});
out.names = nm; out.b = b; out.t = t;   % ROW MB (register §1.-1249): every estimate, so the caller can read the margin legs
assert(isscalar(out.cL1) && isfinite(out.tL1), 'prices_xcovid_nls: the ex-2020-21 conditional NLS did not return the lag');
rng(rngsave);
end

function restore(here, tmp, Msave, osave, opsave)
global M_ oo_ options_
cd(here); M_ = Msave; oo_ = osave; options_ = opsave;
if isfolder(tmp), rmdir(tmp, 's'); end
end
