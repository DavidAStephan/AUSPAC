% irf_prepost.m -- bitwise pre/post oo_.irfs comparison for main-session au_pac.mod edits.
% DESIGN_SPEC_v2 W3.1/W3.3 (research/model_build/accounting_identities/nominal_pq_golive_2026-08-03, edits E1-E4). Two modes:
%   IRF_PREPOST_MODE=save     compile + the .mod's own stoch_simul(order=1, irf=200) and SAVE
%                             oo_.irfs as the PRE-EDIT baseline (run BEFORE applying E1-E4);
%   IRF_PREPOST_MODE=compare  recompile on the edited .mod and compare field-by-field against
%                             the saved baseline. PASS iff the field sets are identical and every
%                             field outside the two families share_Qnm_nom_* / share_VA_sum_nom_*
%                             is either BITWISE identical (isequal) or within NOISE_TOL; the two
%                             families are EXPECTED to change (E2 is a bug fix to exactly those
%                             two reporting variables; each family must show at least one changed
%                             field, and new peaks are reported).
% NOISE TIER (adjudicated 2026-08-03, amending DESIGN_SPEC_v2 W3.3's strict-bitwise criterion):
% E1 adds share_Qag_nom(-1), a NEW predetermined state (0 occurrences pre-edit), so Dynare's
% state ordering / QZ arithmetic reorders and every downstream field picks up machine-eps
% noise -- measured max 3.97e-12, concentrated in I(1) price-level accumulators integrating
% eps over H=200 (core gaps/inflation at 1e-15..1e-17). Strict bitwise identity is therefore
% unattainable FOR ANY edit that resizes the state vector, and is replaced by NOISE_TOL=1e-9:
% three orders above the measured noise ceiling, six below economic signal. A transcription
% error in piQ would move piQ/pi_* readers at O(1e-3)+ and still FAILs loudly. The report
% classifies every field: bitwise / noise(<NOISE_TOL) / FAIL(>=NOISE_TOL), with top offenders.
% Run (repo convention, CWD = archive/ so the compile finds au_pac.mod):
%   IRF_PREPOST_MODE=save    /Applications/MATLAB_R2026a.app/bin/matlab -sd archive -batch "irf_prepost"
%   IRF_PREPOST_MODE=compare /Applications/MATLAB_R2026a.app/bin/matlab -sd archive -batch "irf_prepost"
% Baseline + report are self-locating (written next to this file in diagnostics/).

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
here     = fileparts(mfilename('fullpath'));
basefile = fullfile(here, 'irf_prepost_baseline.mat');
repfile  = fullfile(here, 'irf_prepost_report.txt');

mode = getenv('IRF_PREPOST_MODE');
assert(ismember(mode, {'save','compare'}), 'irf_prepost: set IRF_PREPOST_MODE=save|compare');

[st, modsha] = system('shasum -a 1 au_pac.mod');
if st == 0, modsha = strtok(modsha); else, modsha = 'unknown'; end

dynare au_pac.mod -DREGIME=0 nograph

irfs = oo_.irfs;
assert(~isempty(fieldnames(irfs)), 'irf_prepost: oo_.irfs is empty -- did stoch_simul run?');

if strcmp(mode, 'save')
    stamp = datestr(now, 'yyyy-mm-dd HH:MM:SS');
    save(basefile, 'irfs', 'modsha', 'stamp');
    fprintf('\n[irf_prepost] SAVED pre-edit baseline: %d oo_.irfs fields, mod sha1 %s -> %s\n', ...
            numel(fieldnames(irfs)), modsha, basefile);
    return
end

% ---- compare mode ----
B = load(basefile);
EXPECT_FAM = {'share_Qnm_nom_', 'share_VA_sum_nom_'};   % the two E2-affected reporting families

L = {}; ok = true;
L{end+1} = sprintf('===== irf_prepost COMPARE =====');
L{end+1} = sprintf('baseline: mod sha1 %s (saved %s)   current: mod sha1 %s', B.modsha, B.stamp, modsha);

fn0 = sort(fieldnames(B.irfs)); fn1 = sort(fieldnames(irfs));
if ~isequal(fn0, fn1)
    ok = false;
    L{end+1} = sprintf('FAIL: field sets differ (baseline-only: %s | current-only: %s)', ...
                       strjoin(setdiff(fn0, fn1)', ','), strjoin(setdiff(fn1, fn0)', ','));
end

NOISE_TOL = 1e-9;   % see header: state-resize FP-reordering tier; measured noise ceiling 3.97e-12
nsame = 0; nnoise = 0; noise_max = 0; noise_d = []; noise_f = {}; famchanged = zeros(1, numel(EXPECT_FAM)); bad = {}; fam_same = {};
common = intersect(fn0, fn1);
for k = 1:numel(common)
    f = common{k};
    a = B.irfs.(f); b = irfs.(f);
    fi = find(cellfun(@(p) strncmp(f, p, length(p)), EXPECT_FAM), 1);
    if isequal(a, b)
        if isempty(fi), nsame = nsame + 1; else, fam_same{end+1} = f; end %#ok<AGROW>
    else
        d = max(abs(b(:) - a(:)));
        if isempty(fi)
            if d < NOISE_TOL
                nnoise = nnoise + 1;
                noise_max = max(noise_max, d);
                noise_d(nnoise) = d; noise_f{nnoise} = f; %#ok<AGROW>
            else
                bad{end+1} = sprintf('%s  max|diff| %.3e', f, d); %#ok<AGROW>
            end
        else
            famchanged(fi) = famchanged(fi) + 1;
            pkb = b(find(abs(b) == max(abs(b)), 1)); pka = a(find(abs(a) == max(abs(a)), 1));
            L{end+1} = sprintf('  expected-change %-36s new peak %+.6g (was %+.6g), max|diff| %.3e', ...
                               f, pkb, pka, d); %#ok<AGROW>
        end
    end
end
if ~isempty(bad)
    ok = false;
    L{end+1} = sprintf('FAIL: %d field(s) differ OUTSIDE the expected families ABOVE NOISE_TOL=%.0e (order-1 inertness violated):', numel(bad), NOISE_TOL);
    for k = 1:numel(bad), L{end+1} = ['    ' bad{k}]; end %#ok<AGROW>
end
if nnoise > 0
    L{end+1} = sprintf('noise tier: %d field(s) differ below NOISE_TOL=%.0e (max %.3e) -- FP reordering from the E1 state resize (share_Qag_nom(-1) new predetermined state), not economics', ...
                       nnoise, NOISE_TOL, noise_max);
    [~, si] = sort(noise_d, 'descend'); topn = min(10, nnoise);
    L{end+1} = sprintf('  top-%d noise offenders (I(1) accumulators integrating eps over H expected here):', topn);
    for k = 1:topn, L{end+1} = sprintf('    %-40s %.3e', noise_f{si(k)}, noise_d(si(k))); end %#ok<AGROW>
end
for fi = 1:numel(EXPECT_FAM)
    if famchanged(fi) == 0
        ok = false;
        L{end+1} = sprintf('FAIL: expected-to-change family %s* shows NO changed field (E2 not applied?)', EXPECT_FAM{fi}); %#ok<AGROW>
    end
end
if ~isempty(fam_same)
    L{end+1} = sprintf('note: %d expected-family field(s) bitwise-identical (zero-response shocks; informational): %s', ...
                       numel(fam_same), strjoin(fam_same, ', '));
end
L{end+1} = sprintf('bitwise-identical fields outside the expected families: %d / %d common', nsame, numel(common));
L{end+1} = sprintf('expected-family fields changed: share_Qnm_nom_* %d, share_VA_sum_nom_* %d', famchanged(1), famchanged(2));
if ok && nnoise == 0
    L{end+1} = 'OVERALL: PASS (strict bitwise identity outside the expected families)';
elseif ok
    L{end+1} = 'OVERALL: PASS (order-1 inert to numerical precision: noise tier engaged, see header)';
else
    L{end+1} = 'OVERALL: FAIL';
end

txt = strjoin(L, newline);
fid = fopen(repfile, 'w'); fprintf(fid, '%s\n', txt); fclose(fid);
fprintf('\n%s\n', txt);
assert(ok, 'irf_prepost: FAIL -- see %s', repfile);
