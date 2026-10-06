function apply_real_income_core(modpath, root)
% apply_real_income_core -- ROW IR8.2 (R185, register §1.-728; research/model_build/programmes/irf_issues_workflow_2026-10-01/PREREG_IR8_2.md). LIVE-ONLY at the
% joint level, the apply_tg_income idiom (the consumption and dwelling blocks' own estimation, history and belief companions are untouched):
%  (b) the REAL RATES the household reads in its consumption target and in house-price growth use UNDERLYING inflation, the core-CPI
%      gap AU_PI_AU_CORE - AU_PIBAR, instead of the headline AU_PI_GAP. With the nominal rate held, a fuel price LEVEL rise read as headline
%      inflation lowered the perceived real rate and RAISED consumption and dwelling investment (FINDINGS M5/M9, IR2.D1/D4);
%  (c) the IMPORT mirror of DH5.2's trading gain in the household income anchor AU_HH_OCOR_L:
%        - au_c_tg*log(1 + au_tgm_res*AU_M(-1)*(exp((AU_P_M_L(-1)-AU_P_C_L(-1))/100) - au_tgm_rp0)/AU_HH_YPOT(-1))
%      a rise in import prices relative to consumer prices lowers residents' real income. au_c_tg = 1 is the trading gain's own (IMPOSED);
%      au_tgm_res = w_iad_c, consumption's share in the import-content-weighted demand index (the model's own, CALIBRATED, disclosed);
%      au_tgm_rp0 = the LAUNCH import-to-consumer relative price, READ from data/dbase_updated.mat (the apply_tg_income launch row), so the
%      term is ZERO at the launch quarter.
% Called by build_joint.m AND build_joint_pf.m right after apply_tg_income (its anchor is the trading-gain term that function writes).
assert(nargin == 2 && isfile(modpath), 'apply_real_income_core: (modpath, root), modpath must exist');
txt = fileread(modpath);
A = {'AU_PI_GAP*au_c_tw_pi_live', '(AU_PI_AU_CORE-AU_PIBAR)*au_c_tw_pi_live';
     '(AU_I_GAP(-1)-AU_PI_GAP(-1))/100*au_alpha_ph_r', '(AU_I_GAP(-1)-(AU_PI_AU_CORE(-1)-AU_PIBAR(-1)))/100*au_alpha_ph_r';
     '-au_tg_rp0*AU_Q_M(-1))/AU_HH_YPOT(-1));', ['-au_tg_rp0*AU_Q_M(-1))/AU_HH_YPOT(-1))' ...
        '-au_c_tg*log(1+au_tgm_res*AU_M(-1)*(exp((AU_P_M_L(-1)-AU_P_C_L(-1))/100)-au_tgm_rp0)/AU_HH_YPOT(-1));']};
for k = 1:size(A, 1)
    n = numel(strfind(txt, A{k, 1}));
    assert(n == 1, 'apply_real_income_core: anchor %d must appear exactly once in %s (found %d): %s', k, modpath, n, A{k, 1});
    txt = strrep(txt, A{k, 1}, A{k, 2});
end
assert(~isempty(regexp(txt, '(?<![A-Za-z0-9_])w_iad_c\s*=', 'once')), 'apply_real_income_core: w_iad_c is not assigned by the aggregated model');
S = load(fullfile(root, 'data', 'dbase_updated.mat')); nm = cellstr(strtrim(string(S.NAMES__))); Dd = S.DATA__;
col = @(v) Dd(:, strcmp(nm, v));
k = find(isfinite(col('AU_IB_M')), 1, 'last');   % apply_tg_income's launch row
rp = exp((col('AU_P_M_L') - col('AU_P_C_L'))/100); rp0 = rp(k);
assert(isfinite(rp0) && rp0 > 0, 'apply_real_income_core: no finite launch import relative price at row %d', k);
n0 = numel(txt);
txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_tgm_res\n\tau_tgm_rp0\n')], 'once', 'lineanchors');
assert(numel(txt) > n0, 'apply_real_income_core: the parameters were not declared');
asg = sprintf(['au_tgm_res = w_iad_c;   // ROW IR8.2 (R185): consumption''s share of imports, the model''s own import-content weight (CALIBRATED)\n' ...
               'au_tgm_rp0 = %.16g;   // ROW IR8.2: launch import-to-consumer relative price exp((AU_P_M_L-AU_P_C_L)/100), READ from data/dbase_updated.mat row %d\n'], rp0, k);
n0 = numel(txt);
txt = regexprep(txt, '^model;', [asg 'model;'], 'once', 'lineanchors');
assert(numel(txt) > n0, 'apply_real_income_core: the parameters were not assigned');
fid = fopen(modpath, 'w'); assert(fid > 0, 'apply_real_income_core: cannot write %s', modpath); fwrite(fid, txt); fclose(fid);
fprintf('apply_real_income_core: %s -- core-inflation real rates; import income term, launch relative price %.6f (row %d)\n', modpath, rp0, k);
end
