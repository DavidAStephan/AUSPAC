function ok = scenario_run_fwd(S, L, specfile, here, root, repo, odir)
% scenario_run_fwd -- the FORWARD-REGIME half of the scenario tool (register §1.-697, 2026-09-29). Called by scenario_run.m when the
% spec's `regime` is 'MCE' (full model-consistent, the perfect-foresight AUSPAC) or 'HY' (hybrid: financial markets forward, hosts
% backward). Never called directly.
%
% WHAT IT PUBLISHES (R9-P, register §1.-314): DIFFERENCES ONLY -- the conditioned solve minus the regime's OWN no-shock solve, on the
% same baseline, with that baseline disclosed. No baseline.csv / scenario.csv of levels is written, and any left from an earlier run
% of the same name is deleted. The paths are ANNOUNCED AT THE LAUNCH QUARTER AND FULLY CREDIBLE (condition_path_fwd.m's header) unless the
% spec says `credibility: surprise` (ROW DB8.1, register §1.-766): then the path is imposed as a SEQUENCE OF ONE-QUARTER SURPRISES
% (condition_path_surprise.m: K perfect-foresight problems, each launched from the realised state with only that quarter's leg value
% known), the ANNOUNCED twin is solved on the same baseline and published beside it as deviations_announced.csv, and two more walls apply:
% C-EQ-S (a one-quarter surprise equals the announced one-quarter path to 1e-9 -- the same problem by construction, the control) and
% C-SEQ (printed, no bar: the announced-minus-surprise difference on GDP, the u-gap and the rate, the forward-guidance effect).
%
% THE BASELINES ARE THE CLASS TABLE'S (auspac/probes/class_table_probe.m, the idiom copied): MCE = pf_exhibit_setup(T) (auspac_baseline
% at 2T under AUSPAC_REBASE_SET=ref, the legs-OFF calibration pair, terminal PE derived once at 2T); HY = its own auspac_baseline(2T)
% (the default pair) with build_joint_mce('hybrid', fin on) and the ramp solver. Both run with res_carry 'rebase' and trend on, so
% the spec must say so (C-SPEC); T = 200 and the published window is H <= 160 (the class table's inner window, §1.-350).
%
% WALLS: S2 every leg hit to 1e-9; S3 only the named residuals, partners and drivers moved, only inside their windows; S4 finite;
%   RELRES every solve inside the 1e-10 correctness wall (condition_path_fwd asserts it); C-EQ a conditioned one-quarter +0.25 %/q
%   AU_I_GAP path (partnered) equals the directly fired eps_i arm (res_AU_I_GAP + res_bs_i_gap) to 1e-9; C-CT that arm's GDP peak
%   equals the published class table's eps_i gdp_pct cell for this regime to its printed precision (5e-5). C-EQ ties every scenario
%   to the fired shock; C-CT ties the fired shock to the published IRF.
T = 200; H = S.H;
% ROW DB4.7 (register §1.-748): AUSPAC_FWD_T=<T> re-solves at another horizon (the terminal condition re-derived at 2T by fwd_setup) for the
% horizon-sensitivity exhibit. Such a run is DIAGNOSTIC: it writes to out/<name>_T<T>/ (never over the published report) and its first line says so.
fwdT_ = getenv('AUSPAC_FWD_T'); if ~isempty(fwdT_), T = str2double(fwdT_); assert(T >= 200 && T <= 600, 'AUSPAC_FWD_T must be 200..600'); odir = [odir sprintf('_T%d', T)]; if ~isfolder(odir), mkdir(odir); end, end
assert(H <= 160, 'scenario_run C-SPEC: a forward-regime scenario publishes at most 160 quarters (H = %d)', H);
assert(strcmp(S.res_carry, 'rebase') && logical(S.trend), ['scenario_run C-SPEC: the forward regimes run on the class table''s ' ...
       'baseline (res_carry ''rebase'', trend true); the spec says res_carry ''%s'', trend %d'], S.res_carry, S.trend);
assert(strcmp(S.bands, 'none'), 'scenario_run C-SPEC: bands are R0-only; a forward-regime spec must say bands ''none''');
for f = {'baseline.csv', 'scenario.csv', 'bands.csv'}, if isfile(fullfile(odir, f{1})), delete(fullfile(odir, f{1})); end, end
credv = 1;                                                % ROW DB8.1 / PC1: 1 announced, 0 surprise, (0,1) partial credibility
if isfield(S, 'credibility'), if isnumeric(S.credibility), credv = S.credibility; elseif strcmp(S.credibility, 'surprise'), credv = 0; end, end
surp = credv < 1; partial = surp && credv > 0;
if ~surp && isfile(fullfile(odir, 'deviations_announced.csv')), delete(fullfile(odir, 'deviations_announced.csv')); end
global M_ options_ oo_ %#ok<GVMIS,NUSED>
cd(fullfile(root, 'model'));
[F, last, bdesc, fwdmod] = fwd_setup(S.regime, T);   % the class table's baselines and solve routes, shared with optcontrol_run.m
oo0 = F.oo0;
% ---- the scenario
[oo1, aAnn, info] = condition_path_fwd(F, L, struct('beliefs', S.beliefs));
Ksurp = 0; ceqs = NaN;
if surp                                                   % ROW DB8.1: the announced solve above becomes the TWIN; the surprise sequence is published
    ooAnn = oo1;
    Ksurp = L(1).window(2); assert(Ksurp <= 16, 'scenario_run C-SPEC: a surprise sequence runs at most 16 quarters (K = %d; register §1.-766)', Ksurp);
    [oo1, info] = condition_path_surprise(F, L, struct('beliefs', S.beliefs, 'credibility', credv, 'Uann', aAnn.Xall - F.a.Xall));
end
% ---- C-EQ (conditioned one-quarter rate path == the fired eps_i arm) and C-CT (== the published class table)
leg1 = struct('var', 'AU_I_GAP', 'instr', 'res_AU_I_GAP', 'mode', 'delta', 'path', 0.25, 'window', [1 1]);
ooc = condition_path_fwd(F, leg1, struct('beliefs', 'partnered'));
if surp                                                   % C-EQ-S: the one-quarter surprise IS the one-quarter announced path (the identity control)
    oos1 = condition_path_surprise(F, leg1, struct('beliefs', 'partnered'));
    Ws = F.mlP + (1:160); iYs = find(strcmp(F.enames, 'AU_YER')); iUs = find(strcmp(F.enames, 'AU_U_GAP'));
    ceqs = max(abs(oos1.endo_simul(iYs, Ws) - ooc.endo_simul(iYs, Ws)) ./ ooc.endo_simul(iYs, Ws)) + max(abs(oos1.endo_simul(iUs, Ws) - ooc.endo_simul(iUs, Ws)));
end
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
      'total_hours_pct', @(a, b) 100*(log(a.AU_L_TOT(rsF).data) - log(b.AU_L_TOT(rsF).data)); ...   % ROW SP.C2 (R212)
      'gdp_per_hour_pct', @(a, b) 100*(a.AU_YPH_L(rsF).data - b.AU_YPH_L(rsF).data); ...           % ROW SP.C2 (R212)
      'output_gap_pp', @(a, b) 100*(a.AU_Y_GAP(rsF).data - b.AU_Y_GAP(rsF).data)};
for k = 1:size(ex, 1), names{end+1} = ex{k, 1}; D(:, end+1) = ex{k, 2}(s1, s0); end %#ok<AGROW>
[names, D] = scenario_extra_cols(S, s1, s0, rsF, names, D);   % programme RW MARTIN comparison (register 1.-1244): OPTIONAL spec field 'extra'; inert when absent
D = D(1:H, :);
qlab = strings((last+1):(last+H)); qlab = qlab(:);
writetable(array2table(D, 'VariableNames', names, 'RowNames', qlab), fullfile(odir, 'deviations.csv'), 'WriteRowNames', true);
if surp                                                   % the ANNOUNCED twin, same baseline, same columns (C-SEQ reads the difference)
    sA = mk(ooAnn); DA = zeros(T, 0);
    for k = 1:size(LEGS, 1), if ~isempty(LEGS{k, 3}), DA(:, end+1) = LEGS{k, 3}(sA, s0); end, end %#ok<AGROW>
    for k = 1:size(ex, 1), DA(:, end+1) = ex{k, 2}(sA, s0); end %#ok<AGROW>
    DA = DA(1:H, :);
    writetable(array2table(DA, 'VariableNames', names, 'RowNames', qlab), fullfile(odir, 'deviations_announced.csv'), 'WriteRowNames', true);
end
% ---- walls and report
S2 = all([info.leg.S2]); S3 = info.leg(1).S3; S4 = all(isfinite(D(:))); CEQ = ceq < 1e-9; ok = S2 && S3 && S4 && CEQ && cct;
CEQS = ~surp || ceqs < 1e-9; ok = ok && CEQS;
fid = fopen(fullfile(odir, 'report.txt'), 'w'); c1 = onCleanup(@() fclose(fid)); rep = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod'); [~, md] = system('md5 -q consumption_joint.mod'); md = strtrim(md);
[~, fmd] = system(['md5 -q ' fwdmod]); fmd = strtrim(fmd);
cal = fileread(fullfile(root, 'parity', 'rebase_calibration.txt')); cm = regexp(cal, 'model_md5=(\w+)', 'tokens', 'once');
cts = regexp(ct, 'run stamp: ([^\n]+)', 'tokens', 'once');
dev = ~isempty(getenv('SCN_DEV')); verdict = ifelse_(ok, 'WALLS PASS', 'A WALL FAILED'); if dev, verdict = ['DEV RUN -- NOT A RECORD (walls ' verdict ')']; end
if ~isempty(fwdT_), verdict = sprintf('DIAGNOSTIC T=%d (AUSPAC_FWD_T; row DB4.7) -- %s', T, verdict); end
rep('SCENARIO %s: %s\n', S.name, verdict);
rep('run %s | model sha1 %s | consumption_joint.mod md5 %s | %s md5 %s | calibration md5 %s (%s) | class table %s\n', ...
    char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), strtrim(sha), md, fwdmod, fmd, cm{1}, ifelse_(strcmp(cm{1}, md), 'FRESH', 'STALE'), cts{1});
[~, sh] = system(sprintf('shasum -a 256 "%s" | cut -c1-64', fullfile(repo, specfile))); rep('spec %s sha256 %s\n', specfile, strtrim(sh));
if partial
    rep(['REGIME %s -- DEVIATIONS ONLY (R9-P, register §1.-314): every number below is the conditioned solve minus this regime''s own ' ...
         'no-shock solve; no level is published. The path is a PARTIALLY CREDIBLE ANNOUNCEMENT, credibility %.3g, from %s (K = %d ' ...
         'one-quarter perfect-foresight problems: each quarter''s value is delivered, and agents expect %.3g x the announced instrument path for the ' ...
         'quarters still to come; 0 = a sequence of surprises, 1 = announced; register §1.-783); the ANNOUNCED twin on the same baseline is ' ...
         'deviations_announced.csv and the C-SEQ block below is their difference.\n'], S.regime, credv, char(strings(last+1)), Ksurp, credv);
elseif surp
    rep(['REGIME %s -- DEVIATIONS ONLY (R9-P, register §1.-314): every number below is the conditioned solve minus this regime''s own ' ...
         'no-shock solve; no level is published. The path is a SEQUENCE OF UNANNOUNCED SURPRISES from %s (K = %d one-quarter perfect-foresight ' ...
         'problems, each launched from the realised state of the last with only that quarter''s value known; register §1.-766); the ANNOUNCED ' ...
         'twin on the same baseline is deviations_announced.csv and the C-SEQ block below is their difference, the forward-guidance effect.\n'], ...
        S.regime, char(strings(last+1)), Ksurp);
else
    rep(['REGIME %s -- DEVIATIONS ONLY (R9-P, register §1.-314): every number below is the conditioned solve minus this regime''s own ' ...
         'no-shock solve; no level is published. The path is ANNOUNCED AT %s AND FULLY CREDIBLE (perfect foresight).\n'], S.regime, char(strings(last+1)));
end
rep('baseline (auspac_baseline at 2T, resolved): res_carry %s | res_window %d | res_decay %g | trend %d | calibration pair %s | launch %s | T %d | H %d | beliefs %s\n', ...
    bdesc.res_carry, bdesc.res_window, bdesc.res_decay, bdesc.trend, ifelse_(strcmp(S.regime, 'MCE'), 'ref (legs off)', 'default'), ...
    char(strings(last)), T, H, S.beliefs);
for k = 1:numel(L)
    rep('leg %d: %s via %s (%s) window Q%d-Q%d path %s | hit %.2e | partner %s\n', k, L(k).var, L(k).instr, L(k).mode, L(k).window, ...
        mat2str(L(k).path', 4), info.leg(k).hit, ifelse_(isempty(info.leg(k).partner), 'none', info.leg(k).partner));
end
rep('WALLS: S2 %d | S3 %d | S4 %d | RELRES max %.2e (wall 1e-10) | C-EQ %d (%.2e) | C-CT %d (GDP peak %+.4f @Q%d vs class table %+.4f) | solves %d | Newton passes %d | cond(J) %.3g%s\n', ...
    S2, S3, S4, max(info.worst_relres, da.relres), CEQ, ceq, cct, gpk, qg, ctv, info.solves, info.passes, info.condJ, ...
    ifelse_(surp, sprintf(' | C-EQ-S %d (%.2e) | K %d', CEQS, ceqs, Ksurp), ''));
if surp                                                   % C-SEQ (printed, no bar): announced minus surprise, the forward-guidance effect
    Qs = [1 4 8 12]; Qs = Qs(Qs <= H);
    rep('C-SEQ (no bar): ANNOUNCED minus %s, same conditioned levels, different expectations   %s   | max |diff| (@Q)\n', ifelse_(partial, sprintf('PARTIAL (c = %.3g)', credv), 'SURPRISE'), sprintf('%9s', strcat('Q', string(Qs))));
    for k = 1:numel(names)
        dd = DA(:, k) - D(:, k); [~, im] = max(abs(dd)); rep('  %-32s%s   | %+9.4f @Q%d\n', names{k}, sprintf('%+9.4f', dd(Qs)), dd(im), im);
    end
end
Q = [1 2 4 8 12 20 40]; Q = Q(Q <= H);
rep('\nDEVIATIONS from the regime''s own no-shock path (class-table units)   %s   | peak (argmax |.|)\n', sprintf('%9s', strcat('Q', string(Q))));
for k = 1:numel(names)
    [~, im] = max(abs(D(:, k))); rep('  %-32s%s   | %+9.4f @Q%d\n', names{k}, sprintf('%+9.4f', D(Q, k)), D(im, k), im);
end
rep('Calibrated-leg sensitivity (ROW DB2.7): the headline multipliers at 0.5x/1x/2x of the five calibrated legs are in auspac/probes/calibrated_leg_sensitivity_report.txt (DISCLOSURES line 32).\n');
rep('\nDISCLOSURES (auspac/scenario/DISCLOSURES.txt; each line is removed only by the landing that closes it)\n');
dl = splitlines(string(fileread(fullfile(here, 'DISCLOSURES.txt')))); dl = dl(~startsWith(dl, '#') & strlength(strtrim(dl)) > 0); rep('%s\n', dl{:});
fprintf('SCENARIO %s: %s -> %s\n', S.name, verdict, odir);
end

function v = ifelse_(c, a, b), if c, v = a; else, v = b; end, end
