function apply_import_income_gap(modpath, root)
% apply_import_income_gap -- ROW DB5.3 (ruling R202, register §1.-772; SCOPE_DB5_3.md; parent IR8.2's term (c), reverted §1.-730). The IMPORT
% mirror of DH5.2's trading gain in the household income anchor AU_HH_OCOR_L, in GAP form: the real-income loss when import prices rise
% against consumer prices RELATIVE TO THEIR OWN NO-SHOCK PATH,
%     - au_tgm_on*au_c_tg*log(1 + au_tgm_res*AU_M(-1)*(exp((AU_P_M_L(-1)-AU_P_C_L(-1))/100) - exp(X_AU_RPREF))/AU_HH_YPOT(-1))
% X_AU_RPREF (exogenous, new) is the REFERENCE log relative price for the previous quarter: on history the realised (AU_P_M_L(-1)-AU_P_C_L(-1))/100,
% written into data/dbase_updated.mat here, so the term is ZERO on history (the inverted residual res_AU_HH_OCOR is unchanged); on the
% projection auspac_baseline fills it from its own no-shock path with the term switched off (au_tgm_on = 0), so the term is ZERO on the
% no-shock path BY CONSTRUCTION (C-Q1 = 0) and a scenario that leaves the reference column alone reads only its own relative-price deviation.
% IR8.2's level form normalised the price at the launch quarter and drifted on the projection (C-Q1 failed, DP2c class); this form cannot.
%   au_c_tg   = 1, the trading gain's own, IMPOSED (DH5.2; not re-typed here)
%   au_tgm_res = w_iad_c, consumption's share in the import-content-weighted demand index, the model's own (CALIBRATED, IR8.2/R187)
%   au_tgm_on = 1 (the gate auspac_baseline turns off for one simulation to read the reference)
% Called by build_joint.m AND build_joint_pf.m right after apply_tg_income (its anchor is the trading-gain term that function writes).
assert(nargin == 2 && isfile(modpath), 'apply_import_income_gap: (modpath, root), modpath must exist');
txt = fileread(modpath);
anc = '-au_tg_rp0*AU_Q_M(-1))/AU_HH_YPOT(-1));';
assert(numel(strfind(txt, anc)) == 1, 'apply_import_income_gap: the trading-gain term must end exactly once in %s (found %d)', modpath, numel(strfind(txt, anc)));
assert(~contains(txt, 'X_AU_RPREF'), 'apply_import_income_gap: %s already carries the term', modpath);
txt = strrep(txt, anc, ['-au_tg_rp0*AU_Q_M(-1))/AU_HH_YPOT(-1))' ...
      '-au_tgm_on*au_c_tg*log(1+au_tgm_res*AU_M(-1)*(exp((AU_P_M_L(-1)-AU_P_C_L(-1))/100)-exp(X_AU_RPREF))/AU_HH_YPOT(-1));']);
assert(~isempty(regexp(txt, '(?<![A-Za-z0-9_])w_iad_c\s*=', 'once')), 'apply_import_income_gap: w_iad_c is not assigned by the aggregated model');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_tgm_res\n\tau_tgm_on\n')], 'once', 'lineanchors');
assert(numel(txt) > n0, 'apply_import_income_gap: the parameters were not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_RPREF\n')], 'once', 'lineanchors');
assert(numel(txt) > n0, 'apply_import_income_gap: varexo X_AU_RPREF was not declared');
asg = sprintf(['au_tgm_res = w_iad_c;   // ROW DB5.3 (R202): consumption''s share of imports, the model''s own import-content weight (CALIBRATED, IR8.2/R187)\n' ...
               'au_tgm_on = 1;   // ROW DB5.3: the import-income gap term ON (auspac_baseline sets 0 for one no-shock simulation to read X_AU_RPREF)\n']);
n0 = numel(txt); txt = regexprep(txt, '^model;', [asg 'model;'], 'once', 'lineanchors');
assert(numel(txt) > n0, 'apply_import_income_gap: the parameters were not assigned');
fid = fopen(modpath, 'w'); assert(fid > 0, 'apply_import_income_gap: cannot write %s', modpath); fwrite(fid, txt); fclose(fid);
% ---- the reference's HISTORY in the database: the realised previous-quarter relative price (term zero on history)
dbp = fullfile(root, 'data', 'dbase_updated.mat');
db = dseries(dbp); rp = (db.AU_P_M_L.data - db.AU_P_C_L.data)/100;
ref = [rp(1); rp(1:end-1)];                           % X_AU_RPREF(t) = RP(t-1); the first row repeats (before every inversion window)
ref(~isfinite(ref)) = 0;                              % quarters with no price history: the term's inputs are not finite there either
db.X_AU_RPREF = dseries(ref, db.dates(1), 'X_AU_RPREF');
db.save(fullfile(root, 'data', 'dbase_updated'), 'mat');
fprintf('apply_import_income_gap: %s -- import-income gap term; X_AU_RPREF history written to dbase_updated (%d rows, last %.6f)\n', modpath, numel(ref), ref(end));
end
