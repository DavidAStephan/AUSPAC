function ok = scenario_run(specfile)
% scenario_run -- the dd-form model's SCENARIO TOOL (row DH6.1, register §1.-675; R132/R136). THREE REGIMES since 2026-09-29
% (register §1.-697): `regime` 'R0' (backward; levels and deviations, bands) runs below; 'MCE' and 'HY' (forward) go to
% scenario_run_fwd.m, which publishes DEVIATIONS ONLY from the regime's own no-shock path (R9-P, §1.-314) for an announced,
% fully credible path, and walls them against the fired eps_i arm (C-EQ) and the published class table (C-CT).
%
%   zsh auspac/scenario/run_scenario.sh auspac/scenario/specs/EXAMPLE_policy_rate.json      (the shell refuses a STALE calibration)
%
% THE SPEC (JSON; every field required, none defaulted silently -- C-SPEC):
%   name, regime ('R0'|'MCE'|'HY'), H (quarters), res_carry ('rebase'|'hosts'|'none'), trend (true|false), beliefs ('partnered'|'naive'),
%   legs: [{var, instrument, mode ('delta'|'level'), path: [..], window: [q1, q2]}]   -- quarters after launch; units are the VARIABLE'S:
%         AU_I_GAP %/q (0.25 = +100 bp annualised); AU_S_GAP percent (negative = appreciation); AU_PCOM_L log (0.10 = +10 %);
%         AU_WDR_L log (0.01 = +1 %, an exogenous driver: var == instrument); AU_G via res_AU_G (a residual, log units of G).
%   bands: 'none'|'residual'|'parameter'|'both';  draws (integer);  seed (integer).
% WALLS (the report token says WALLS PASS only if all hold): S2 every leg hit to 1e-10; S3 only the named residuals (and their belief
%   partners) moved, only inside their windows; S4 finite; C-EQ a partnered one-quarter +0.25 %/q AU_I_GAP path equals the directly
%   fired eps_i arm (res_AU_I_GAP + res_bs_i_gap) to 1e-9 -- the tie between every scenario and the model's published IRFs.
% OUTPUTS auspac/scenario/out/<name>/: baseline.csv, scenario.csv (levels of the output set), deviations.csv (the class-table legs of
%   auspac/parity/shock_legs.m plus the extra objects below), bands.csv (if asked; DIAGNOSTIC), report.txt.
here = fileparts(mfilename('fullpath')); root = fileparts(here); repo = fileparts(root);
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0, 'DefaultFigureVisible', 'off');
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'model')); addpath(here);
raw = fileread(specfile); S = jsondecode(raw);
req = {'name','regime','H','res_carry','trend','beliefs','legs','bands','draws','seed'};
miss = req(~isfield(S, req)); assert(isempty(miss), 'scenario_run C-SPEC: spec %s lacks %s', specfile, strjoin(miss, ', '));
assert(any(strcmp(S.res_carry, {'rebase','hosts','none'})) && any(strcmp(S.beliefs, {'partnered','naive'})) && ...
       any(strcmp(S.bands, {'none','residual','parameter','both'})) && any(strcmp(S.regime, {'R0','MCE','HY'})), ...
       'scenario_run C-SPEC: an enumerated field has an unknown value');
L = S.legs; if ~isstruct(L), L = [L{:}]; end
for k = 1:numel(L)
    assert(all(isfield(L(k), {'var','instrument','mode','path','window'})), 'scenario_run C-SPEC: leg %d lacks a field', k);
    L(k).instr = L(k).instrument; L(k).path = L(k).path(:); L(k).window = L(k).window(:)';
end
L = rmfield(L, 'instrument');
odir = fullfile(here, 'out', S.name); if ~isfolder(odir), mkdir(odir); end
if ~strcmp(S.regime, 'R0'), ok = scenario_run_fwd(S, L, specfile, here, root, repo, odir); return, end
cd(fullfile(root, 'model')); global M_ options_ oo_ %#ok<GVMIS>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
setenv('AUSPAC_RES_CARRY', '');
H = S.H; [init, innov0, exon, last, desc] = auspac_baseline(H, struct('res_carry', S.res_carry, 'trend', logical(S.trend)));
s0 = auspac_simul_bw(init, H, innov0); rs = (last+1):(last+H);
[s1, X, info] = condition_path(init, H, innov0, exon, last, s0, L, struct('beliefs', S.beliefs));
% ---- C-EQ
ji = find(strcmp(exon, 'res_AU_I_GAP')); jp = find(strcmp(exon, 'res_bs_i_gap'));
leg1 = struct('var', 'AU_I_GAP', 'instr', 'res_AU_I_GAP', 'mode', 'delta', 'path', 0.25, 'window', [1 1]);
sc = condition_path(init, H, innov0, exon, last, s0, leg1, struct('beliefs', 'partnered'));
Xa = innov0.data; Xa(1, [ji jp]) = Xa(1, [ji jp]) + 0.25; sa = auspac_simul_bw(init, H, dseries(Xa, last+1, exon));
ceq = max(abs(sc.AU_YER(rs).data - sa.AU_YER(rs).data) ./ sa.AU_YER(rs).data) + max(abs(sc.AU_U_GAP(rs).data - sa.AU_U_GAP(rs).data));
% ---- outputs
[LEGS, ~] = shock_legs(rs); names = {}; D = [];
for k = 1:size(LEGS, 1)
    if isempty(LEGS{k, 3}), continue, end
    names{end+1} = LEGS{k, 1}; D(:, end+1) = LEGS{k, 3}(s1, s0); %#ok<AGROW>
end
ex = {'nominal_gdp_pct', @(a, b) 100*(log(a.AU_YEN(rs).data) - log(b.AU_YEN(rs).data)); ...
      'nfa_gdp_pp', @(a, b) a.AU_NFA_GDP(rs).data - b.AU_NFA_GDP(rs).data; ...
      'govt_debt_gap_pp', @(a, b) a.AU_W_G_GAP(rs).data - b.AU_W_G_GAP(rs).data; ...
      'trade_balance_gap_pp_gdp', @(a, b) a.AU_TB_GAP(rs).data - b.AU_TB_GAP(rs).data; ...
      'hours_per_worker_gap_pct', @(a, b) 100*(a.AU_H_GAP(rs).data - b.AU_H_GAP(rs).data); ...
      'participation_gap_pct', @(a, b) 100*(a.AU_LFP_GAP(rs).data - b.AU_LFP_GAP(rs).data); ...
      'employment_pct', @(a, b) 100*(log(a.AU_N(rs).data) - log(b.AU_N(rs).data)); ...
      'output_gap_pp', @(a, b) 100*(a.AU_Y_GAP(rs).data - b.AU_Y_GAP(rs).data)};
for k = 1:size(ex, 1), names{end+1} = ex{k, 1}; D(:, end+1) = ex{k, 2}(s1, s0); end %#ok<AGROW>
qlab = strings(rs); qlab = qlab(:);
writetable(array2table(D, 'VariableNames', names, 'RowNames', qlab), fullfile(odir, 'deviations.csv'), 'WriteRowNames', true);
LV = {'AU_YER','AU_HH_COR','AU_IB','AU_IH','AU_G','AU_IG','AU_X','AU_M','AU_N','AU_U','AU_U_GAP','AU_Y_GAP','AU_PI_AU','AU_I_AU','AU_S_GAP','AU_YEN','AU_NFA_GDP','AU_TB_GAP','AU_W_G_GAP','AU_W'};
lv = @(s) cell2mat(cellfun(@(v) s.(v)(rs).data, LV, 'UniformOutput', false));
writetable(array2table(lv(s0), 'VariableNames', LV, 'RowNames', qlab), fullfile(odir, 'baseline.csv'), 'WriteRowNames', true);
writetable(array2table(lv(s1), 'VariableNames', LV, 'RowNames', qlab), fullfile(odir, 'scenario.csv'), 'WriteRowNames', true);
% ---- bands (DIAGNOSTIC -- NOT GATE EVIDENCE)
btxt = '';
bcsv = fullfile(odir, 'bands.csv');
if strcmp(S.bands, 'none') && isfile(bcsv), delete(bcsv); end   % ROW DB0.5: a stale bands.csv beside a fresh bands-free report is the staleness hazard
if ~strcmp(S.bands, 'none')
    [B, btxt] = scenario_bands(S, L, init, innov0, exon, last, desc, s0, s1, rs, names, D);
    writetable(B, fullfile(odir, 'bands.csv'));
end
% ---- walls and report
S2 = all([info.leg.S2]); S3 = info.leg(1).S3; S4 = all(isfinite(D(:))); CEQ = ceq < 1e-9; ok = S2 && S3 && S4 && CEQ;
fid = fopen(fullfile(odir, 'report.txt'), 'w'); c1 = onCleanup(@() fclose(fid)); rep = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system('git hash-object consumption_joint.mod'); [~, md] = system('md5 -q consumption_joint.mod'); md = strtrim(md);
cal = fileread(fullfile(root, 'parity', 'rebase_calibration.txt')); cm = regexp(cal, 'model_md5=(\w+)', 'tokens', 'once');
ct = regexp(fileread(fullfile(root, 'probes', 'class_table_report.txt')), 'run stamp: ([^\n]+)', 'tokens', 'once');
dev = ~isempty(getenv('SCN_DEV')); verdict = ifelse_(ok, 'WALLS PASS', 'A WALL FAILED'); if dev, verdict = ['DEV RUN -- NOT A RECORD (walls ' verdict ')']; end
rep('SCENARIO %s: %s\n', S.name, verdict);
rep('run %s | model sha1 %s | consumption_joint.mod md5 %s | calibration md5 %s (%s) | class table %s\n', ...
    char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), strtrim(sha), md, cm{1}, ifelse_(strcmp(cm{1}, md), 'FRESH', 'STALE'), ct{1});
[~, sh] = system(sprintf('shasum -a 256 "%s" | cut -c1-64', fullfile(repo, specfile))); rep('spec %s sha256 %s\n', specfile, strtrim(sh));
rep('baseline (auspac_baseline, resolved): res_carry %s | res_window %d | res_decay %g | trend %d | launch %s | H %d | beliefs %s\n', ...
    desc.res_carry, desc.res_window, desc.res_decay, desc.trend, char(strings(last)), H, S.beliefs);
for k = 1:numel(L)
    rep('leg %d: %s via %s (%s) window Q%d-Q%d path %s | hit %.2e | partner %s\n', k, L(k).var, L(k).instr, L(k).mode, L(k).window, ...
        mat2str(L(k).path', 4), info.leg(k).hit, ifelse_(isempty(info.leg(k).partner), 'none', info.leg(k).partner));
end
rep('WALLS: S2 %d | S3 %d | S4 %d | C-EQ %d (%.2e) | solves %d\n', S2, S3, S4, CEQ, ceq, info.solves);
Q = [1 2 4 8 12 20 40]; Q = Q(Q <= H);
rep('\nDEVIATIONS from the baseline (class-table units)   %s   | peak (argmax |.|)\n', sprintf('%9s', strcat('Q', string(Q))));
for k = 1:numel(names)
    [~, im] = max(abs(D(:, k))); rep('  %-32s%s   | %+9.4f @Q%d\n', names{k}, sprintf('%+9.4f', D(Q, k)), D(im, k), im);
end
if ~isempty(btxt), rep('\n%s', btxt); end
rep('\nDISCLOSURES (auspac/scenario/DISCLOSURES.txt; each line is removed only by the landing that closes it)\n');
dl = splitlines(string(fileread(fullfile(here, 'DISCLOSURES.txt')))); dl = dl(~startsWith(dl, '#') & strlength(strtrim(dl)) > 0); rep('%s\n', dl{:});
fprintf('SCENARIO %s: %s -> %s\n', S.name, verdict, odir);
end
function v = ifelse_(c, a, b), if c, v = a; else, v = b; end, end
