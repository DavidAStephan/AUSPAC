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
% 2026-07-27 restructure defect, found 2026-08-01: this read fullfile(here,'au_pac.mod'),
% which after the move resolved to dynare/gates/au_pac.mod -- a file that does not exist --
% so the gate threw on its first line of real work and has not run since. The committed
% report was frozen at its last pre-restructure run and printed b0_ih=0.2974 against a live
% 0.5397. Same class as run_ops_layer.m (register §1.-0.6 item 1); a sweep of every
% self-locating script under dynare/ found these two and no others, which closes that
% section's open "other scripts may carry the same defect" worry.
% au_pac.mod is the PARENT of this folder; self-locating (not bare) so it survives a move.
mod  = fileread(fullfile(here,'..','au_pac.mod'));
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

% ---------- 6. b0 in (0,1) for every PAC-block error-correction speed (C5, 2026-07-11) ----------
% AUDIT_FINDINGS.md Finding 5 / item iii: a mechanical sanity floor -- a mis-transcribed re-pin
% (sign flip, decimal-point slip, or an accidental >1 speed) is a determinacy/plausibility bug the
% cointegration-restriction checks above cannot see (they check RATIOS between two params, not the
% params' own ranges). Covers all 6 PAC-block EC speeds (5 headline + the thin mining leg).
b0_blocks = { 'b0_c', 'consumption'; 'b0_ih', 'household investment'; 'b0_n', 'employment (non-mining)'; ...
              'b0_pQ', 'VA price (non-mining)'; 'b0_ib', 'business investment (non-mining)'; 'b0_ibm', 'business investment (mining)' };
for i = 1:size(b0_blocks,1)
    nm = b0_blocks{i,1};
    v = num(['^\s*' nm '\s*=\s*([-\d.eE]+)\s*;']);
    if isempty(v)
        fail{end+1} = ['PARSE FAIL: ' nm];
    elseif v > 0 && v < 1
        ok{end+1} = sprintf('%s = %.4f in (0,1)  [%s EC speed]', nm, v, b0_blocks{i,2});
    else
        fail{end+1} = sprintf('b0 OUT OF (0,1): %s = %.6f (%s) -- an EC speed outside (0,1) is either non-stabilising (>=1) or wrong-signed (<=0)', ...
            nm, v, b0_blocks{i,2});
    end
end

% ---------- 7. kappa_c_gn mint freshness vs current b0_c pin (C5, 2026-07-11) ----------
% AUDIT_FINDINGS.md Finding 5 / item iii ("b0+SigmaAR+omega+GN=1 ... any diff is a live bug found
% cheaply"). kappa_pac_ib/kappa_pac_ih are LIVE Dynare parameter expressions (recomputed every
% build from b0_ib/b0_ih + the aux persistences -- see the kappa_pac_ib/kappa_pac_ih lines below
% this block in au_pac.mod) and so cannot drift; nothing to check there. kappa_c_gn is different:
% it is a hand-pasted LITERAL minted once (2026-06-20) from a `pac.print` run of the OFFLINE
% aux_consumption_dd.mod, and does NOT auto-update when b0_c is re-pinned. This check compares the
% live au_pac.mod literal against a CACHED regen (dynare/aux/kappa_c_gn_regen.txt, produced by
% dynare/aux/regen_kappa_c_gn.m -- a full Dynare compile, so it is NOT re-run here to keep this
% script's "no Dynare run, ~instant" design). If the cache is missing this WARNS (does not FAIL)
% and tells you how to generate it, mirroring patch_hpac.m's "missing .inc -- run regen_hpac.m
% first" convention.
kappa_line = num('^\s*kappa_c_gn\s*=\s*([-\d.eE]+)\s*;');
% SECOND instance of the 2026-07-27 restructure defect (found 2026-08-01 when the fix above
% let this file run again): this resolved to dynare/gates/aux/, so the leg SKIPPED silently
% and the guard reported 16/17 instead of 17/17. That is the leg that exists BECAUSE
% kappa_c_gn once sat 18.3% stale for three weeks -- it had been inert for five days.
% Exposure was bounded: .githooks/pre-commit Checks B and C cover the same desync on the
% correct path, so nothing could actually have been committed stale.
cache_path = fullfile(here, '..', 'aux', 'kappa_c_gn_regen.txt');
if isempty(kappa_line)
    fail{end+1} = 'PARSE FAIL: kappa_c_gn';
elseif exist(cache_path, 'file') ~= 2
    fprintf('\n  [WARN] kappa_c_gn freshness check SKIPPED -- no cache at %s\n', cache_path);
    fprintf('         run: matlab -sd dynare/aux -batch "regen_kappa_c_gn"   (then re-run this check)\n');
else
    cache_txt = fileread(cache_path);
    regen_tok = regexp(cache_txt, 'kappa_c_gn_regen\s*=\s*([-\d.eE]+);', 'tokens', 'once');
    b0_used_tok = regexp(cache_txt, 'b0_c=([-\d.eE]+)', 'tokens', 'once');
    live_b0_c = num('^\s*b0_c\s*=\s*([-\d.eE]+)\s*;');
    if isempty(regen_tok)
        fail{end+1} = ['PARSE FAIL: kappa_c_gn_regen.txt at ' cache_path];
    else
        kappa_regen = str2double(regen_tok{1});
        b0_used = NaN; if ~isempty(b0_used_tok), b0_used = str2double(b0_used_tok{1}); end
        b0_stale = ~isempty(live_b0_c) && ~isnan(b0_used) && abs(live_b0_c - b0_used) > 1e-6;
        if b0_stale
            fail{end+1} = sprintf(['KAPPA_C_GN MINT-SOURCE STALE: live au_pac.mod b0_c=%.6f but the regen cache ' ...
                'was minted off b0_c=%.6f (aux_consumption_dd.mod out of sync -- re-run regen_kappa_c_gn.m ' ...
                'after re-syncing its b0_c to the live pin, THEN re-run this check)'], live_b0_c, b0_used);
        elseif abs(kappa_line - kappa_regen) < 1e-9
            ok{end+1} = sprintf('kappa_c_gn = %.10f matches fresh regen (b0_c=%.4f) -- no drift', kappa_line, b0_used);
        else
            fail{end+1} = sprintf(['KAPPA_C_GN STALE: au_pac.mod literal = %.10f but a fresh mint at the CURRENT b0_c ' ...
                'pin (%.4f) gives %.10f (%+.1f%% relative) -- kappa_c_gn was minted 2026-06-20 against a b0_c since ' ...
                're-pinned (2026-07-03); re-splice the fresh value into au_pac.mod:~4103 (orchestrator decision -- ' ...
                'NOT applied automatically by this check)'], kappa_line, b0_used, kappa_regen, 100*(kappa_regen-kappa_line)/abs(kappa_line));
        end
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
