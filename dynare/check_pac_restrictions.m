% check_pac_restrictions.m — PAC COINTEGRATION-RESTRICTION + NETTING GUARD
% =========================================================================
% Stage 0 of the ECB-MC alignment workflow (research/ECBMC_ALIGNMENT_FIX_WORKFLOW_2026-07-04.md,
% items S1 + S5 of ECBMC_COMPARISON_GAPS_VS_LEVELS_2026-07-04).
%
% WHY: the demand-side PAC targets keep their cointegration with the permanent [D]-class
% anchors ONLY through hand-maintained parameter restrictions (unit LR elasticity:
% a_*_y = 1 - rho_*_aux) and hand-maintained netting brackets (the frozen h-vector
% target-lag loadings must be evaluated NET of each target's persistent anchor, and the
% employment leaves must net the full labour-supply trend). Nothing else enforces these;
% a re-estimation or a new permanent driver silently breaks the long run (historical
% blow-ups: +22% permanent C overshoot, M8 permanent policy-rate wedge).
%
% Text-parse asserts only (no Dynare run; ~instant). Run:
%   /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_pac_restrictions"
% Writes dynare/check_pac_restrictions_report.txt. FAIL exits nonzero.
% =========================================================================
here = fileparts(mfilename('fullpath'));
mod  = fileread(fullfile(here,'au_pac.mod'));
fail = {}; ok = {};
num = @(pat) local_num(mod, pat);
TOL = 1e-9;

% ---------- 1. Unit-LR-elasticity restrictions (a_*_y = 1 - rho_*_aux) ----------
pairs = { ...
  'a_c_y',  'rho_c_aux',  'consumption perm-income anchor'; ...
  'a_c_yh', 'rho_c_aux',  'consumption disposable-income leg'; ...
  'a_ih_y', 'rho_ih_aux', 'housing income anchor'; ...
  'a_n_y',  'rho_n_aux',  'employment output-gap anchor (F1)'};
for i = 1:size(pairs,1)
    a  = num(['^\s*' pairs{i,1} '\s*=\s*([-\d.eE]+)\s*;']);
    r  = num(['^\s*' pairs{i,2} '\s*=\s*([-\d.eE]+)\s*;']);
    if isempty(a) || isempty(r)
        fail{end+1} = ['PARSE FAIL: ' pairs{i,1} ' / ' pairs{i,2}]; %#ok<*AGROW>
    elseif abs(a - (1 - r)) < TOL + 5e-5   % values are stored at 3-4dp; 5e-5 = printing tolerance
        ok{end+1} = sprintf('%s = %.4f == 1 - %s (%.4f)  [%s]', pairs{i,1}, a, pairs{i,2}, 1-r, pairs{i,3});
    else
        fail{end+1} = sprintf('RESTRICTION BROKEN: %s = %.6f != 1 - %s = %.6f (%s) -- cointegration with the [D] anchor is silently lost; re-impose or re-derive', ...
            pairs{i,1}, a, pairs{i,2}, 1-r, pairs{i,3});
    end
end

% ---------- 2. ib_hat algebraic form ((1-rho_ib_aux)*(...)) ----------
if ~isempty(regexp(mod, 'ib_hat\s*=\s*rho_ib_aux\*ib_hat\(-1\)\s*\+\s*\(1\s*-\s*rho_ib_aux\)\*', 'once'))
    ok{end+1} = 'ib_hat law is of the (1-rho_ib_aux)*(X) form (unit LR elasticity by construction)';
else
    fail{end+1} = 'ib_hat law NOT in (1-rho_ib_aux)*(X) form -- unit LR elasticity to ln_Leff_cyc no longer structural';
end

% ---------- 3. c-PAC netting bracket == c_hat persistent anchor ----------
% anchor from the c_hat law: the bracket multiplied by a_c_y
c_line = regexp(mod, '^\s*c_hat\s*=\s*[^\n]*$', 'match', 'once', 'lineanchors');
anch   = regexp(c_line, '\(([^()]*(?:\([^()]*\)[^()]*)*)\)\*a_c_y', 'tokens', 'once');
% netting bracket from the frozen-h literal: c_hat(-1) - ( ... )
h_line = regexp(mod, 'h_pac_c_var_c_hat_lag_1\*\(c_hat\(-1\)\s*-\s*\(([^()]*(?:\([^()]*\)[^()]*)*)\)\)', 'tokens', 'once');
if isempty(anch) || isempty(h_line)
    fail{end+1} = 'PARSE FAIL: c_hat anchor or h_pac_c netting bracket not found';
else
    norm = @(s) regexprep(s, '\s+', '');
    if strcmp(norm(anch{1}), norm(h_line{1}))
        ok{end+1} = ['c-PAC netting bracket == c_hat anchor: (' norm(anch{1}) ')'];
    else
        fail{end+1} = sprintf(['NETTING DESYNC (c-PAC): c_hat anchor "(%s)" vs h-netting bracket "(%s)" -- every permanent ' ...
            'driver added to c_hat MUST be mirrored in the h_pac_c netting (F9 pattern) or the frozen target-lag ' ...
            'loading re-creates the +22%% permanent overshoot class'], norm(anch{1}), norm(h_line{1}));
    end
end

% ---------- 4. Mining PAC netting proxy present ----------
if ~isempty(regexp(mod, 'h_pac_ib_m_var_ib_m_hat_lag_1\*\(theta_ibm_cf\*\(1-s_rent_m\)\*pcom_gap\(-1\)/100\)', 'once'))
    ok{end+1} = 'mining h-vector target-lag acts on the CYCLICAL proxy only (persistent legs get 0 PAC)';
else
    fail{end+1} = 'mining h-vector netting proxy changed/missing -- check pac_expectation_pac_ib_m target-lag term (persistent pcom_bar/ln_Leff_cyc legs must get 0 PAC)';
end

% ---------- 5. Employment leaf trend-netting complete ----------
leaves = { ...
  'ln_N_nmk', {'dln_lambdaN','dln_pop_bar','dln_emprate','dln_lfp_star','dln_h_star','nmk_trend'}; ...
  'ln_N_m',   {'dln_lambdaN','dln_pop_bar','dln_emprate','dln_lfp_star','dln_h_star'}; ...
  'ln_N_ag',  {'dln_lambdaN','dln_pop_bar','dln_emprate','dln_lfp_star','dln_h_star'}};
for i = 1:size(leaves,1)
    L = regexp(mod, ['^\s*' leaves{i,1} '\s*=\s*' leaves{i,1} '\(-1\)[^\n]*$'], 'match', 'once', 'lineanchors');
    if isempty(L)
        fail{end+1} = ['PARSE FAIL: ' leaves{i,1} ' accumulator line not found'];
        continue
    end
    miss = leaves{i,2}(~cellfun(@(t) contains(L, t), leaves{i,2}));
    if isempty(miss)
        ok{end+1} = [leaves{i,1} ' nets the full labour-supply trend set'];
    else
        fail{end+1} = sprintf('LEAF NETTING INCOMPLETE (%s): missing %s -- M8 class (a trend leg leaking into the cyclical leaf shifts u_gap/policy PERMANENTLY)', ...
            leaves{i,1}, strjoin(miss, ', '));
    end
end

% ---------- report ----------
rep = fullfile(here, 'check_pac_restrictions_report.txt');
fid = fopen(rep, 'w');
status = ternary(isempty(fail), 'PASS', 'FAIL');
fprintf(fid, 'PAC RESTRICTION + NETTING GUARD -- %s\n\n', status);
fprintf(fid, '== OK (%d) ==\n', numel(ok));   for i = 1:numel(ok),   fprintf(fid, '  + %s\n', ok{i});   end
fprintf(fid, '\n== FAIL (%d) ==\n', numel(fail)); for i = 1:numel(fail), fprintf(fid, '  ! %s\n', fail{i}); end
fclose(fid);
fprintf('\n==== PAC restriction guard: %s ====\nOK=%d FAIL=%d  report -> %s\n', status, numel(ok), numel(fail), rep);
for i = 1:numel(fail), fprintf('  ! %s\n', fail{i}); end
if ~isempty(fail), error('check_pac_restrictions:FAIL', '%d assertion(s) failed', numel(fail)); end

function v = local_num(s, pat)
    t = regexp(s, pat, 'tokens', 'once', 'lineanchors');
    if isempty(t), v = []; else, v = str2double(t{1}); end
end
function r = ternary(c, a, b), if c, r = a; else, r = b; end, end
