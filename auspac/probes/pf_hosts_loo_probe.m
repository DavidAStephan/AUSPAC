% pf_hosts_loo_probe — LADDER ROW 4b-M9 (S4): a LEAVE-ONE-OUT over the eleven `res_carry =
% 'hosts'` constants, measuring which carried residual(s) drive the price host's PF excess.
% STAGE SPEC research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_4BM8_M9.md §1.2 (2026-09-04).
% <model-sha1: 81152876c356c591092d579de017fe671ace2b20 | AUSPAC after L29A: endo 372 (aux 66) |
%  exo 122 | param 738 | mod_sha1 6d584195df63>
%
% WHY. auspac_baseline.m carries eleven PAC-host residuals as PERMANENT constants under its
% default res_carry='hosts' (:276-314); row 4b-M5 measured that dropping the nominal pair
% ('hosts_real') removed 7.7 % of the price host's PF excess and dropping ALL ELEVEN ('none')
% removed 83.0 %, on the STALE L23B vintage (AU_PQ_NM own rate 1.3509e-2). This probe is R9's
% next measurement (§1.-292(4)): a full leave-one-out over the eleven, at the CURRENT L29A
% vintage (own rate 1.5734e-2), built PROBE-SIDE by zeroing columns of the innovation matrix
% `auspac_baseline` already returns — `auspac_baseline.m` is NOT edited, NOT re-called per row, and
% NOT recompiled per row (`pf_map_auspac.m:41` stores whatever Xall it is given as `a.Xall`, and
% the PF solve reads nothing else exogenous).
%
% NO MODEL FILE IS EDITED. This probe RULES NOTHING (§4 of the spec): it is a measurement
% feeding R9, which stays OPEN.
%
% PREDICTIONS (stated before the run, §2 of the spec; shares in %% of the CURRENT default excess):
%   M9-P1  ALL reproduces the setup's own default: gObs ~= 1.5734e-2 +/- 1e-4, to 1e-10 of
%          S.d2T0.termpe_tbl(kPQ).gObs
%   M9-P2  NONE-11 removes 72-92 %% (L23B comparator 83.0 %%, a WARNING not a wall)
%   M9-P3  PAIR removes 2-15 %% (L23B comparator 7.7 %%)
%   M9-P4  the largest single share is a REAL-side residual (res_AU_N or res_AU_HH_COR),
%          largest single >= 20 %%, both together >= 30 %%
%   M9-P5  non-additivity: |Sum(11 singles) - NONE-11| >= 5 pp
%   M9-P6  0-3 rows REFUSED/NOCONV
%   M9-P7  AU_IH's gap-drift moves on the rows that move CPI (the S3 link) -- reported, no band
%
% CONTROLS M9-C1..C7, each computed at the line noted in-line below, each printed with the
% counter-example that would make it FAIL (§3 of the spec).
%
% ⚠ R3: "each row fprintf-ed to stdout AND appended to the report as it completes" is
% implemented by closing and re-opening the report file in append mode after EVERY row, so a
% killed run (§1.-66: MATLAB segfaults at PF teardown) keeps every row already computed.
% ⚠ R4: the probe-local `opts.only` subset (§1.2) is read from a workspace variable
% `pf_hosts_loo_opts.only` (a cell array of row names) IF IT EXISTS in the caller's workspace
% before this script runs; absent that, every row runs. `ALL` is always included regardless.
%
% CWD CONTRACT: CWD = auspac/model/, run by name. MATLAB segfaults at teardown after PF runs
% (§1.-66) — judge by the report token, never the exit code.
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('auspac/probes/run_pf_hosts_loo_probe.m')"

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_hosts_loo_probe: CWD must be auspac/model');
global M_ options_ oo_ %#ok<NUSED>
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'pf_hosts_loo_probe_report.txt');

if exist('pf_hosts_loo_opts', 'var') == 1 && isfield(pf_hosts_loo_opts, 'only') && ~isempty(pf_hosts_loo_opts.only)
    onlyset = pf_hosts_loo_opts.only;
else
    onlyset = {};
end

fid = fopen(report, 'w');
fprintf(fid, 'AUSPAC PF HOSTS LOO PROBE — ladder row 4b-M9 (S4)\n');
fprintf(fid, 'STAGE SPEC research/ecb_ladder_2026-09-02/STAGE_SPEC_4BM8_M9.md §1.2\n');
fprintf(fid, 'run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fclose(fid);

% M9-C7 (start): neither .mod file may be touched by this probe -- hashes taken BEFORE any
% archive/build call.
mjfile  = fullfile(pwd, 'consumption_joint.mod');
mcefile = fullfile(pwd, 'consumption_joint_mce.mod');
[gs0a, sha_bw_before]  = system(sprintf('git hash-object %s', mjfile));
[gs0b, sha_mce_before] = system(sprintf('git hash-object %s', mcefile));
sha_bw_before = strtrim(sha_bw_before); sha_mce_before = strtrim(sha_mce_before);
assert(gs0a == 0 && gs0b == 0 && ~isempty(sha_bw_before) && ~isempty(sha_mce_before), ...
       'pf_hosts_loo_probe: could not hash the .mod files');

T  = 200; Tn = 2*T;
wcls  = round(0.25*Tn):round(0.50*Tn);
wfr   = {[0.13 0.25],[0.38 0.50],[0.63 0.75],[0.87 0.99]};
wins  = cellfun(@(f) round(f(1)*Tn):round(f(2)*Tn), wfr, 'UniformOutput', false);
wlate = round(0.75*Tn):round(0.95*Tn);

% ================================================================ one setup call
S    = pf_exhibit_setup(T, []);
nmM  = M_.endo_names;
pss  = M_.params(find(strcmp(M_.param_names, 'au_pi_ss'), 1));
gP   = pss/100;
kPQ  = find(strcmp(S.binfo.hosts, 'AU_PQ_NM'), 1);
kIH  = find(strcmp(S.binfo.hosts, 'AU_IH'), 1);
assert(~isempty(kPQ) && ~isempty(kIH), 'pf_hosts_loo_probe: AU_PQ_NM/AU_IH not both PAC hosts');

mlB = M_.maximum_lag;
Binit = zeros(numel(S.enames), mlB);
for i = 1:numel(S.enames), Binit(i,:) = S.init{S.enames{i}}(S.last-mlB+1:S.last).data; end
Xall0 = zeros(Tn, numel(S.xnames));
for j = 1:numel(S.xnames), Xall0(:,j) = S.innov0{S.xnames{j}}.data; end

% ---- M9-C4: the carry set is DISCOVERED, not typed ------------------------------------------
carrySet = {'res_AU_HH_COR','res_AU_IB_M','res_AU_IB_NM','res_AU_IH','res_AU_X', ...
            'res_AU_M','res_AU_G','res_AU_N_MKT','res_AU_PQ_NM','res_AU_W','res_AU_PQ_C'};
isres = startsWith(S.xnames, 'res_');
nonzero = false(numel(S.xnames), 1);
for j = 1:numel(S.xnames)
    if isres(j), nonzero(j) = any(Xall0(:,j) ~= 0); end
end
discovered = S.xnames(nonzero);
okC4 = numel(discovered) == 11 && isempty(setdiff(discovered, carrySet)) && isempty(setdiff(carrySet, discovered));

fid = fopen(report, 'a');
fprintf(fid, 'M9-C4 the carry set discovered from Xall0''s non-zero res_* columns: %d columns [%s]\n', numel(discovered), strjoin(discovered, ', '));
fprintf(fid, '      equals the named eleven : %s\n\n', string(okC4));
if ~okC4
    fprintf(fid, 'PF HOSTS LOO PROBE: FAIL — M9-C4: discovered carry set [%s] (%d) != the named eleven   [no share is quoted]\n', ...
            strjoin(discovered, ', '), numel(discovered));
end
fclose(fid);
% R5: M9-C2/C4 gate the BASELINE Xall0 itself, so a failure here voids every row before any PF
% solve is attempted; the script returns here (a graceful FAIL, not a MATLAB abort) rather than
% spending ~14 PF chains on a baseline already known to be wrong.
if ~okC4, type(report); return; end

% ---- M9-C2: probe-side zeroing equals the shipped res_carry options --------------------------
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
[~, innovNone, ~, ~] = auspac_baseline(Tn, struct('res_carry', 'none'));
XallNone = zeros(Tn, numel(S.xnames));
for j = 1:numel(S.xnames), XallNone(:,j) = innovNone{S.xnames{j}}.data; end
[~, innovHR, ~, ~] = auspac_baseline(Tn, struct('res_carry', 'hosts_real'));
XallHR = zeros(Tn, numel(S.xnames));
for j = 1:numel(S.xnames), XallHR(:,j) = innovHR{S.xnames{j}}.data; end
dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');
assert(M_.maximum_lead == 1, 'pf_hosts_loo_probe: the MCE variant did not recompile with leads after M9-C2''s backward detour');

pairNames = {'res_AU_W','res_AU_PQ_NM'};
colNone = ismember(S.xnames, carrySet);
colPair = ismember(S.xnames, pairNames);
XallNoneProbe = Xall0; XallNoneProbe(:, colNone) = 0;
XallHRProbe   = Xall0; XallHRProbe(:, colPair) = 0;
errNone = max(abs(XallNoneProbe(:) - XallNone(:)));
errHR   = max(abs(XallHRProbe(:) - XallHR(:)));
okC2 = errNone == 0 && errHR == 0;
fid = fopen(report, 'a');
fprintf(fid, 'M9-C2 probe-side zeroing == shipped option: NONE-11 vs auspac_baseline(''none'') max|d| = %.3e ; PAIR vs ''hosts_real'' max|d| = %.3e : %s\n\n', ...
        errNone, errHR, string(okC2));
if ~okC2
    fprintf(fid, 'PF HOSTS LOO PROBE: FAIL — M9-C2: probe-side zeroing != auspac_baseline''s own option (max|d| NONE-11 %.3e, PAIR %.3e)   [no share is quoted]\n', errNone, errHR);
end
fclose(fid);
if ~okC2, type(report); return; end

% ================================================================ the rows
singleOrder = {'res_AU_N_MKT','res_AU_HH_COR','res_AU_W','res_AU_PQ_NM','res_AU_IB_M','res_AU_IH', ...
               'res_AU_X','res_AU_M','res_AU_G','res_AU_IB_NM','res_AU_PQ_C'};
singleRows = cell(numel(singleOrder), 2);
for k = 1:numel(singleOrder)
    singleRows{k,1} = singleOrder{k};
    singleRows{k,2} = singleOrder(k);
end
rows = [{'ALL', {}}; {'NONE-11', carrySet}; {'PAIR', pairNames}; singleRows];

keep = true(size(rows,1), 1);
if ~isempty(onlyset)
    for k = 1:size(rows,1)
        keep(k) = strcmp(rows{k,1}, 'ALL') || any(strcmp(rows{k,1}, onlyset));
    end
end
rows = rows(keep, :);

R = struct('name', {}, 'dropped', {}, 'gObs', {}, 'excess', {}, 'share', {}, 'cpi', {}, ...
           'anchor', {}, 'ihgap', {}, 'relres', {}, 'status', {});
gObsALL = NaN; nRef = 0; nNoconv = 0; okC3 = true;

fid = fopen(report, 'a');
fprintf(fid, 'PER-ROW RESULTS (no recompile per row; A5 chain verbatim):\n');
fprintf(fid, '%-10s %-32s %12s %12s %9s %10s %10s %12s %10s %s\n', ...
        'row', 'dropped', 'gObs', 'excess', 'share%', 'CPI %/q', 'anchor', 'IH gapdrift', 'relres', 'status');
fclose(fid);

for r = 1:size(rows, 1)
    rowname = rows{r, 1};
    dropcols = rows{r, 2};
    Xk = Xall0;
    colidx = ismember(S.xnames, dropcols);
    Xk(:, colidx) = 0;

    % M9-C3: Xk differs from Xall0 in EXACTLY the intended columns, those columns exactly zero,
    % every other column bit-identical. isequal on sorted, column-shaped index vectors (not a
    % bare == comparison, which errors/mismatches on shape for the ALL/NONE-11/PAIR multi- or
    % zero-column rows -- the eleven singles happened to pass by accident of shape).
    diffcols = any(Xk ~= Xall0, 1);
    zerodCols = isempty(dropcols) || all(all(Xk(:, colidx) == 0));
    if isempty(dropcols)
        okC3row = ~any(diffcols) && zerodCols;
    else
        okC3row = isequal(sort(find(diffcols(:))), sort(find(colidx(:)))) && zerodCols;
    end
    if ~isempty(dropcols)
        dropstr = strjoin(dropcols, '+');
        constvals = Xall0(1, colidx);
        conststr = sprintf('%s (%s)', dropstr, strjoin(arrayfun(@(v) sprintf('%+.4e', v), constvals, 'UniformOutput', false), ', '));
    else
        conststr = '(none)';
    end

    a2 = pf_map_auspac(S.enames, S.xnames, S.init, S.last, Binit, Xk, S.ishk, S.shock);
    [~, dT2]    = pf_solve_ramp(T,  a2, struct('tolmode','relative','auxinit',true));
    [oo2s, d2s] = pf_solve_ramp(Tn, a2, struct('tolmode','relative','auxinit',true));
    Y2s = oo2s.endo_simul(:, a2.mlP+(1:Tn));
    sts = drift_stats(Y2s(find(strcmp(nmM,'AU_PQ_TARGET'),1), :), wcls, wins, wlate);
    relresRow = d2s.relres; cpiRow = NaN; anchorRow = NaN; ihgapRow = NaN; msg = '';
    try
        [oo2, d2, ~] = pf_solve_fp(Tn, a2, struct('tolmode','relative','auxinit',true,'guess',oo2s.endo_simul), S.binfo, 1e-4, 40);
        Y2 = oo2.endo_simul(:, a2.mlP+(1:Tn));
        tb2 = d2.termpe_tbl;
        gObsRow   = tb2(kPQ).gObs;               % M9-C6: read from the classifier's own table, never re-derived
        ihgapRow  = tb2(kIH).gapdrift;
        relresRow = d2.relres;
        cpiRow    = mean(100*diff(log(Y2(find(strcmp(nmM,'AU_PQ'),1), wcls(1):wcls(end)+1))));
        anchorRow = mean(Y2(find(strcmp(nmM,'AU_PIBAR'),1), wcls));
        if relresRow < 1e-10, status = 'OK'; else, status = 'NOCONV'; end
    catch ME2
        status = 'REFUSED';
        msg = ME2.message;
        gObsRow = sts.g;    % the ramp-seed fallback (:338-339 idiom)
    end
    if strcmp(status, 'REFUSED'), nRef = nRef + 1; end
    if strcmp(status, 'NOCONV'),  nNoconv = nNoconv + 1; end

    excessRow = gObsRow - gP;
    if strcmp(rowname, 'ALL')
        gObsALL = gObsRow;
        okC1 = abs(gObsRow - S.d2T0.termpe_tbl(kPQ).gObs) < 1e-10;
    end
    if strcmp(status, 'OK')
        shareRow = 100*(gObsALL - gObsRow)/(gObsALL - gP);
    else
        shareRow = NaN;   % M9-C5: a failing row's share is not quoted
    end

    newrow = struct('name', rowname, 'dropped', {conststr}, 'gObs', gObsRow, 'excess', excessRow, ...
                     'share', shareRow, 'cpi', cpiRow, 'anchor', anchorRow, 'ihgap', ihgapRow, ...
                     'relres', relresRow, 'status', status);
    R(end+1) = newrow; %#ok<SAGROW>

    linefmt = '%-10s %-32s %+12.4e %+12.4e %9s %10.4f %10.4f %+12.4e %10.3e %s\n';
    if isnan(shareRow), shstr = 'n/a'; else, shstr = sprintf('%.2f', shareRow); end
    fprintf(1, linefmt, rowname, conststr, gObsRow, excessRow, shstr, cpiRow, anchorRow, ihgapRow, relresRow, status);
    fid = fopen(report, 'a');
    fprintf(fid, linefmt, rowname, conststr, gObsRow, excessRow, shstr, cpiRow, anchorRow, ihgapRow, relresRow, status);
    fprintf(fid, '    ramp T relres %.3e (ok %s) ; ramp 2T relres %.3e (ok %s)\n', dT2.relres, string(dT2.ok), d2s.relres, string(d2s.ok));
    if ~isempty(msg)
        fprintf(fid, '    REFUSED, verbatim: %s\n', strrep(msg, newline, ' | '));
    end
    if ~okC3row
        fprintf(fid, '    M9-C3 FAILED on this row (column-set mismatch): diffcols=[%s] colidx=[%s]\n', ...
                num2str(find(diffcols(:))'), num2str(find(colidx(:))'));
    end
    fclose(fid);
    okC3 = okC3 && okC3row;
end

% ================================================================ additivity + predictions
idxNone = find(strcmp({R.name}, 'NONE-11'), 1);
idxPair = find(strcmp({R.name}, 'PAIR'), 1);
singleIdx = find(ismember({R.name}, singleOrder));
singleShares = [R(singleIdx).share];
sumSingles = sum(singleShares(~isnan(singleShares)));
shareNone11 = NaN; if ~isempty(idxNone), shareNone11 = R(idxNone).share; end
sharePair   = NaN; if ~isempty(idxPair), sharePair = R(idxPair).share; end
addgap = sumSingles - shareNone11;

if isempty(singleShares) || all(isnan(singleShares))
    maxshare = NaN; largestName = '(no single rows run/converged)';
else
    [maxshare, imax] = max(singleShares);
    largestName = R(singleIdx(imax)).name;
end
realSet = {'res_AU_N_MKT','res_AU_HH_COR'};
shareRealN = 0; if any(strcmp({R.name},'res_AU_N_MKT')), shareRealN = R(strcmp({R.name},'res_AU_N_MKT')).share; end
shareRealC = 0; if any(strcmp({R.name},'res_AU_HH_COR')), shareRealC = R(strcmp({R.name},'res_AU_HH_COR')).share; end

okP1 = okC1 && abs(gObsALL - 1.5734e-2) < 1e-4;
okP2 = ~isnan(shareNone11) && shareNone11 >= 72 && shareNone11 <= 92;
okP3 = ~isnan(sharePair) && sharePair >= 2 && sharePair <= 15;
okP4 = any(strcmp(largestName, realSet)) && maxshare >= 20 && (shareRealN + shareRealC) >= 30;
okP5 = abs(addgap) >= 5;
okP6 = (nRef + nNoconv) >= 0 && (nRef + nNoconv) <= 3;

fid = fopen(report, 'a');
fprintf(fid, '\nADDITIVITY: Sum(11 singles) = %.2f%% ; NONE-11 = %.2f%% ; additivity gap = %.2f pp\n', sumSingles, shareNone11, addgap);
fprintf(fid, 'LARGEST SINGLE: %s at %.2f%% ; res_AU_N + res_AU_HH_COR together = %.2f%%\n', largestName, maxshare, shareRealN + shareRealC);
fprintf(fid, 'REFUSED rows: %d ; NOCONV rows: %d\n', nRef, nNoconv);
fprintf(fid, 'M9-P7 (reported, no band): AU_IH gap-drift by row:\n');
for r = 1:numel(R), fprintf(fid, '    %-10s AU_IH gapdrift %+.4e  CPI %.4f %%/q\n', R(r).name, R(r).ihgap, R(r).cpi); end
fprintf(fid, '\nPREDICTIONS  M9-P1 %s | M9-P2 %s | M9-P3 %s | M9-P4 %s | M9-P5 %s | M9-P6 %s | M9-P7 reported\n', ...
        string(okP1), string(okP2), string(okP3), string(okP4), string(okP5), string(okP6));
fclose(fid);

allctrl = okC1 && okC2 && okC3 && okC4;   % M9-C5 enforced inline (a failing row's share is NaN);
                                           % M9-C6 by construction (gObs/gapdrift read from tb2,
                                           % never re-derived); M9-C7 asserted after teardown, below.

% ---- M9-C7: no model file written ------------------------------------------------------------
[gs1a, sha_bw_after]  = system(sprintf('git hash-object %s', mjfile));
[gs1b, sha_mce_after] = system(sprintf('git hash-object %s', mcefile));
sha_bw_after = strtrim(sha_bw_after); sha_mce_after = strtrim(sha_mce_after);
okC7 = gs1a == 0 && gs1b == 0 && strcmp(sha_bw_before, sha_bw_after) && strcmp(sha_mce_before, sha_mce_after);
allctrl = allctrl && okC7;

fid = fopen(report, 'a');
fprintf(fid, 'M9-C7 .mod sha1 unchanged: consumption_joint %s->%s ; consumption_joint_mce %s->%s : %s\n\n', ...
        sha_bw_before, sha_bw_after, sha_mce_before, sha_mce_after, string(okC7));
fprintf(fid, 'CONTROLS M9-C1..C7 all pass : %s\n\n', string(allctrl));

if allctrl
    fprintf(fid, ['PF HOSTS LOO PROBE: MEASURED — default excess %+.4e; largest single %s %.2f%%; ' ...
                  'NONE-11 %.2f%%; PAIR %.2f%%; sum of singles %.2f%% (additivity gap %.2f pp); ' ...
                  '%d REFUSED/%d NOCONV rows\n'], ...
            gObsALL - gP, largestName, maxshare, shareNone11, sharePair, sumSingles, addgap, nRef, nNoconv);
else
    fprintf(fid, 'PF HOSTS LOO PROBE: FAIL — a control above failed   [no share is quoted]\n');
end
fclose(fid);
type(report);

% ---------------------------------------------------------------- local functions (template idiom)
function s = drift_stats(v, wcls, wins, wlate)
    dv = diff(v);
    s.g      = mean(dv(wcls(wcls <= numel(dv))));
    s.four   = cellfun(@(w) mean(dv(w(w <= numel(dv)))), wins);
    s.spread = (max(s.four) - min(s.four)) / max(abs(mean(s.four)), eps);
    s.late   = mean(dv(wlate(wlate <= numel(dv))));
    s.tail   = mean(dv(end-19:end));
end
