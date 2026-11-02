function apply_tg_income(modpath, root)
% apply_tg_income -- ROW DH5.2 (2026-09-28, register 1.-674; ruling R135; research/model_build/programmes/dd_form_deployment_hardening_2026-09-28/PREREG_DH5.md).
% The household O-target's income anchor reads POTENTIAL private income (P52), a GDP concept: a pure terms-of-trade gain cannot reach it,
% and a permanent +10 % commodity trend LOWERED consumption (DH5.1). This adds the residents' real trading gain, LIVE-ONLY at the joint
% level (the AU_PV_YH idiom -- the consumption block's own estimation and history are untouched):
%   + au_c_tg*log(1 + au_tg_res*(AU_VN_M(-1)/P_C(-1) - au_tg_rp0*AU_Q_M(-1))/AU_HH_YPOT(-1)),  P_C = exp((AU_P_C_L+AU_P_STAR_L+AU_PADJ_C)/100)
% au_tg_res = 1 - au_phi_fo (the resident share, the model's own); au_c_tg = 1 IMPOSED (the anchor's unit income elasticity);
% au_tg_rp0 = the launch relative price AU_VN_M/(AU_Q_M*P_C), READ from data/dbase_updated.mat (launch = last finite AU_IB_M), so the
% term is ZERO at the launch quarter and the projection starts where the block's history ends.
assert(nargin == 2 && isfile(modpath), 'apply_tg_income: (modpath, root), modpath must exist');
txt = fileread(modpath);
anc = 'au_hh_ypot*log(AU_HH_YPOT(-1));';
assert(numel(strfind(txt, anc)) == 1, 'apply_tg_income: the income-anchor term must appear exactly once in %s (found %d)', modpath, numel(strfind(txt, anc)));
S = load(fullfile(root, 'data', 'dbase_updated.mat')); nm = cellstr(strtrim(string(S.NAMES__))); Dd = S.DATA__;
col = @(v) Dd(:, strcmp(nm, v));
k = find(isfinite(col('AU_IB_M')), 1, 'last');
pc = exp((col('AU_P_C_L') + col('AU_P_STAR_L') + col('AU_PADJ_C'))/100); rp = col('AU_VN_M')./(col('AU_Q_M').*pc);
rp0 = rp(k); assert(isfinite(rp0) && rp0 > 0, 'apply_tg_income: no finite launch relative price at row %d', k);
live = ['au_hh_ypot*log(AU_HH_YPOT(-1))+au_c_tg*log(1+au_tg_res*(AU_VN_M(-1)/exp((AU_P_C_L(-1)+AU_P_STAR_L(-1)+AU_PADJ_C(-1))/100)' ...
        '-au_tg_rp0*AU_Q_M(-1))/AU_HH_YPOT(-1));'];
txt = strrep(txt, anc, live);
assert(~isempty(regexp(txt, '(?<![A-Za-z0-9_])au_phi_fo\s*=', 'once')), 'apply_tg_income: au_phi_fo is not assigned by the aggregated model');
n0 = numel(txt);
txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_c_tg\n\tau_tg_res\n\tau_tg_rp0\n')], 'once', 'lineanchors');
assert(numel(txt) > n0, 'apply_tg_income: the parameters were not declared');
asg = sprintf(['au_c_tg = 0;   // ROW CT (R404, register §1.-1119): off, AU_YH_DIS_REP carries the terms of trade; was 1 (ROW DH5.2, R135)\n' ...
               'au_tg_res = 1 - au_phi_fo;   // ROW DH5.2: the RESIDENT share of mining value added, the model''s own\n' ...
               'au_tg_rp0 = %.16g;   // ROW DH5.2: launch relative price AU_VN_M/(AU_Q_M*P_C), READ from data/dbase_updated.mat row %d\n'], rp0, k);
n0 = numel(txt);
txt = regexprep(txt, '^model;', [asg 'model;'], 'once', 'lineanchors');
assert(numel(txt) > n0, 'apply_tg_income: the parameters were not assigned');
fid = fopen(modpath, 'w'); assert(fid > 0, 'apply_tg_income: cannot write %s', modpath); fwrite(fid, txt); fclose(fid);
fprintf('apply_tg_income: %s -- launch relative price %.6f (row %d)\n', modpath, rp0, k);
end
