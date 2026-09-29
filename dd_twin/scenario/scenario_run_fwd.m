function ok = scenario_run_fwd(S, L, specfile, here, root, repo, odir)
% scenario_run_fwd -- the FORWARD-REGIME half of the scenario tool (register §1.-697, 2026-09-29). Called by scenario_run.m when the
% spec's `regime` is 'MCE' (full model-consistent, the perfect-foresight twin) or 'HY' (hybrid: financial markets forward, hosts
% backward). Never called directly.
%
% WHAT IT PUBLISHES (R9-P, register §1.-314): DIFFERENCES ONLY -- the conditioned solve minus the regime's OWN no-shock solve, on the
% same baseline, with that baseline disclosed. No baseline.csv / scenario.csv of levels is written, and any left from an earlier run
% of the same name is deleted. The paths are ANNOUNCED AT THE LAUNCH QUARTER AND FULLY CREDIBLE (condition_path_fwd.m's header).
%
% THE BASELINES ARE THE CLASS TABLE'S (dd_twin/probes/class_table_probe.m, the idiom copied): MCE = pf_exhibit_setup(T) (twin_baseline
% at 2T under TWIN_REBASE_SET=ref, the legs-OFF calibration pair, terminal PE derived once at 2T); HY = its own twin_baseline(2T)
% (the default pair) with build_joint_mce('hybrid', fin on) and the ramp solver. Both run with res_carry 'rebase' and trend on, so
% the spec must say so (C-SPEC); T = 200 and the published window is H <= 160 (the class table's inner window, §1.-350).
%
% WALLS: S2 every leg hit to 1e-9; S3 only the named residuals, partners and drivers moved, only inside their windows; S4 finite;
%   RELRES every solve inside the 1e-10 correctness wall (condition_path_fwd asserts it); C-EQ a conditioned one-quarter +0.25 %/q
%   AU_I_GAP path (partnered) equals the directly fired eps_i arm (res_AU_I_GAP + res_bs_i_gap) to 1e-9; C-CT that arm's GDP peak
%   equals the published class table's eps_i gdp_pct cell for this regime to its printed precision (5e-5). C-EQ ties every scenario
%   to the fired shock; C-CT ties the fired shock to the published IRF.
T = 200; H = S.H;
assert(H <= 160, 'scenario_run C-SPEC: a forward-regime scenario publishes at most 160 quarters (H = %d)', H);
assert(strcmp(S.res_carry, 'rebase') && logical(S.trend), ['scenario_run C-SPEC: the forward regimes run on the class table''s ' ...
       'baseline (res_carry ''rebase'', trend true); the spec says res_carry ''%s'', trend %d'], S.res_carry, S.trend);
assert(strcmp(S.bands, 'none'), 'scenario_run C-SPEC: bands are R0-only; a forward-regime spec must say bands ''none''');
for f = {'baseline.csv', 'scenario.csv', 'bands.csv'}, if isfile(fullfile(odir, f{1})), delete(fullfile(odir, f{1})); end, end
global M_ options_ oo_ %#ok<GVMIS,NUSED>
cd(fullfile(root, 'model')); setenv('PF_SETUP_CACHE', '1'); setenv('TWIN_RES_CARRY', '');
F = struct('T', T, 'regime', S.regime);
switch S.regime
  case 'MCE'
    S0 = pf_exhibit_setup(T);
    F.a = S0.a; F.mlP = S0.mlP; F.enames = M_.endo_names; F.xnames = S0.xnames; last = S0.last; bdesc = S0.bdesc;
    b0 = S0.fullb; b0.guess = S0.ooT0.endo_simul; [oo0, d0] = pf_solve_twin(T, S0.a, b0);
    if ~(d0.relres < 1e-10), b0.guess = S0.oo2T0.endo_simul; [oo0, d0] = pf_solve_twin(T, S0.a, b0); end
    assert(d0.relres < 1e-10, 'scenario_run_fwd: the MCE no-shock reference failed its wall (relres %.3e)', d0.relres);
    F.solve = @(a) mce_solve(T, a, S0, oo0); fwdmod = 'consumption_joint_mce.mod';
  case 'HY'
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
    options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
    enB = M_.endo_names; xnB = M_.exo_names;
    [initH, innov0H, exonH, last, bdesc] = twin_baseline(2*T);
    Binit = zeros(numel(enB), M_.maximum_lag);
    for i = 1:numel(enB), Binit(i, :) = initH{enB{i}}(last-M_.maximum_lag+1:last).data; end
    Xall = zeros(2*T, numel(xnB)); for j = 1:numel(xnB), Xall(:, j) = innov0H{xnB{j}}.data; end
    build_joint_mce(struct('mode', 'hybrid', 'fin', true));
    dynare('consumption_joint_hyb', 'nopreprocessoroutput', 'notime');
    options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
    F.a = pf_map_twin(enB, xnB, initH, last, Binit, Xall, find(strcmp(exonH, 'res_AU_I_GAP')), 0.25);
    F.mlP = F.a.mlP; F.enames = M_.endo_names; F.xnames = xnB;
    opt = struct('tolmode', 'relative', 'auxinit', true, 'accept_relres', 1e-10);
    [oo0, d0] = pf_solve_ramp(T, F.a, opt);
    assert(~isfield(d0, 'rampfail') && d0.relres < 1e-10, 'scenario_run_fwd: the HY no-shock reference failed its wall');
    F.solve = @(a) hy_solve(T, a, opt, oo0); fwdmod = 'consumption_joint_hyb.mod';
end
F.oo0 = oo0;
% ---- the scenario
[oo1, ~, info] = condition_path_fwd(F, L, struct('beliefs', S.beliefs));
% ---- C-EQ (conditioned one-quarter rate path == the fired eps_i arm) and C-CT (== the published class table)
leg1 = struct('var', 'AU_I_GAP', 'instr', 'res_AU_I_GAP', 'mode', 'delta', 'path', 0.25, 'window', [1 1]);
ooc = condition_path_fwd(F, leg1, struct('beliefs', 'partnered'));
aa = F.a; cols = [find(strcmp(F.xnames, 'res_AU_I_GAP')), find(strcmp(F.xnames, 'res_bs_i_gap'))];
aa.Xall(1, cols) = aa.Xall(1, cols) + 0.25; [ooa, da] = F.solve(aa);
iY = find(strcmp(F.enames, 'AU_YER')); iU = find(strcmp(F.enames, 'AU_U_GAP')); W = F.mlP + (1:160);
ceq = max(abs(ooc.endo_simul(iY, W) - ooa.endo_simul(iY, W)) ./ ooa.endo_simul(iY, W)) + max(abs(ooc.endo_simul(iU, W) - ooa.endo_simul(iU, W)));
gpath = 100*(log(ooa.endo_simul(iY, W)) - log(oo0.endo_simul(iY, W))); [~, qg] = max(abs(gpath)); gpk = gpath(qg);
ct = fileread(fullfile(root, 'probes', 'class_table_report.txt'));
blk = regexp(ct, '-- eps_i \(100bp[^\n]*\n(.*?)\n-- eps_g', 'tokens', 'once');
row = regexp(blk{1}, '\n\s*gdp_pct\s+\S+\s+(\S+) @Q\d+\S*\s+\S+\s+(\S+) @Q\d+\s+\S+\s+(\S+) @Q\d+', 'tokens', 'once');
ctv = str2double(row{ifelse_(strcmp(S.regime, 'MCE'), 2, 3)});
cct = abs(gpk - ctv) <= 5e-5 + 1e-12;
% ---- outputs: deviations only
DATE0 = dates('1900Q1'); rsF = DATE0:(DATE0+(T-1));
mk = @(oo) dseries(oo.endo_simul(:, F.mlP+(1:T))', DATE0, F.enames);
s1 = mk(oo1); s0 = mk(oo0);
[LEGS, ~] = shock_legs(rsF); names = {}; D = [];
for k = 1:size(LEGS, 1)
    if isempty(LEGS{k, 3}), continue, end
    names{end+1} = LEGS{k, 1}; D(:, end+1) = LEGS{k, 3}(s1, s0); %#ok<AGROW>
end
ex = {'i10y_ann_pp', @(a, b) 4*(a.AU_I10Y_GAP(rsF).data - b.AU_I10Y_GAP(rsF).data); ...
      'nominal_gdp_pct', @(a, b) 100*(log(a.AU_YEN(rsF).data) - log(b.AU_YEN(rsF).data)); ...
      'nfa_gdp_pp', @(a, b) a.AU_NFA_GDP(rsF).data - b.AU_NFA_GDP(rsF).data; ...
      'employment_pct', @(a, b) 100*(log(a.AU_N(rsF).data) - log(b.AU_N(rsF).data)); ...
      'output_gap_pp', @(a, b) 100*(a.AU_Y_GAP(rsF).data - b.AU_Y_GAP(rsF).data)};
for k = 1:size(ex, 1), names{end+1} = ex{k, 1}; D(:, end+1) = ex{k, 2}(s1, s0); end %#ok<AGROW>
D = D(1:H, :);
qlab = strings((last+1):(last+H)); qlab = qlab(:);
writetable(array2table(D, 'VariableNames', names, 'RowNames', qlab), fullfile(odir, 'deviations.csv'), 'WriteRowNames', true);
% ---- walls and report
S2 = all([info.leg.S2]); S3 = info.leg(1).S3; S4 = all(isfinite(D(:))); CEQ = ceq < 1e-9; ok = S2 && S3 && S4 && CEQ && cct;
fid = fopen(fullfile(odir, 'report.txt'), 'w'); c1 = onCleanup(@() fclose(fid)); rep = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod'); [~, md] = system('md5 -q consumption_joint.mod'); md = strtrim(md);
[~, fmd] = system(['md5 -q ' fwdmod]); fmd = strtrim(fmd);
cal = fileread(fullfile(root, 'parity', 'rebase_calibration.txt')); cm = regexp(cal, 'model_md5=(\w+)', 'tokens', 'once');
cts = regexp(ct, 'run stamp: ([^\n]+)', 'tokens', 'once');
dev = ~isempty(getenv('SCN_DEV')); verdict = ifelse_(ok, 'WALLS PASS', 'A WALL FAILED'); if dev, verdict = ['DEV RUN -- NOT A RECORD (walls ' verdict ')']; end
rep('SCENARIO %s: %s\n', S.name, verdict);
rep('run %s | model sha1 %s | consumption_joint.mod md5 %s | %s md5 %s | calibration md5 %s (%s) | class table %s\n', ...
    char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), strtrim(sha), md, fwdmod, fmd, cm{1}, ifelse_(strcmp(cm{1}, md), 'FRESH', 'STALE'), cts{1});
[~, sh] = system(sprintf('shasum -a 256 "%s" | cut -c1-64', fullfile(repo, specfile))); rep('spec %s sha256 %s\n', specfile, strtrim(sh));
rep(['REGIME %s -- DEVIATIONS ONLY (R9-P, register §1.-314): every number below is the conditioned solve minus this regime''s own ' ...
     'no-shock solve; no level is published. The path is ANNOUNCED AT %s AND FULLY CREDIBLE (perfect foresight).\n'], S.regime, char(strings(last+1)));
rep('baseline (twin_baseline at 2T, resolved): res_carry %s | res_window %d | res_decay %g | trend %d | calibration pair %s | launch %s | T %d | H %d | beliefs %s\n', ...
    bdesc.res_carry, bdesc.res_window, bdesc.res_decay, bdesc.trend, ifelse_(strcmp(S.regime, 'MCE'), 'ref (legs off)', 'default'), ...
    char(strings(last)), T, H, S.beliefs);
for k = 1:numel(L)
    rep('leg %d: %s via %s (%s) window Q%d-Q%d path %s | hit %.2e | partner %s\n', k, L(k).var, L(k).instr, L(k).mode, L(k).window, ...
        mat2str(L(k).path', 4), info.leg(k).hit, ifelse_(isempty(info.leg(k).partner), 'none', info.leg(k).partner));
end
rep('WALLS: S2 %d | S3 %d | S4 %d | RELRES max %.2e (wall 1e-10) | C-EQ %d (%.2e) | C-CT %d (GDP peak %+.4f @Q%d vs class table %+.4f) | solves %d | Newton passes %d | cond(J) %.3g\n', ...
    S2, S3, S4, max(info.worst_relres, da.relres), CEQ, ceq, cct, gpk, qg, ctv, info.solves, info.passes, info.condJ);
Q = [1 2 4 8 12 20 40]; Q = Q(Q <= H);
rep('\nDEVIATIONS from the regime''s own no-shock path (class-table units)   %s   | peak (argmax |.|)\n', sprintf('%9s', strcat('Q', string(Q))));
for k = 1:numel(names)
    [~, im] = max(abs(D(:, k))); rep('  %-32s%s   | %+9.4f @Q%d\n', names{k}, sprintf('%+9.4f', D(Q, k)), D(im, k), im);
end
rep('\nDISCLOSURES (dd_twin/scenario/DISCLOSURES.txt; each line is removed only by the landing that closes it)\n');
dl = splitlines(string(fileread(fullfile(here, 'DISCLOSURES.txt')))); dl = dl(~startsWith(dl, '#') & strlength(strtrim(dl)) > 0); rep('%s\n', dl{:});
fprintf('SCENARIO %s: %s -> %s\n', S.name, verdict, odir);
end

function [oo, d] = mce_solve(T, a, S0, oo0)
% the class table's MCE route: primary from the no-shock path, retry from the 2T-seeded path, then the per-equation fallback
b = S0.fullb; b.guess = oo0.endo_simul; [oo, d] = pf_solve_twin(T, a, b);
if ~(d.relres < 1e-10) && isfield(S0, 'oo2T0')
    b.guess = S0.oo2T0.endo_simul; [oo, d] = pf_solve_twin(T, a, b);
end
if ~(d.relres < 1e-10)
    b2 = S0.fullb; b2.guess = oo0.endo_simul; b2.pereq = 0; [oo, d] = pf_solve_pereq(T, a, b2);
end
end

function [oo, d] = hy_solve(T, a, opt, oo0)
% the class table's HY route: the ramp, then the per-equation fallback seeded with the no-shock path
[oo, d] = pf_solve_ramp(T, a, opt);
if isfield(d, 'rampfail') || ~(d.relres < 1e-10)
    b2 = opt; b2.guess = oo0.endo_simul; b2.pereq = 0; [oo, d] = pf_solve_pereq(T, a, b2);
end
end

function v = ifelse_(c, a, b), if c, v = a; else, v = b; end, end
