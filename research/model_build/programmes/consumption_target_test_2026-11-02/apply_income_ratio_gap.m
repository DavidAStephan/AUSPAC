function apply_income_ratio_gap(modpath, root)
% apply_income_ratio_gap -- TEST ROW CT (register §1.-1118, not landed): the consumption target's income ratio reads ACTUAL real after-tax household income, the
% FR-BDF form c* = const + ybar + PV(yH - ybar) + a(r gap), in GAP form on the DB5.3 pattern. AU_YH_RATIO = AU_YH_DIS_REP - X_AU_YHREF when au_cty_on = 1.
% X_AU_YHREF on the projection is the all-terms-off no-shock path (auspac_baseline), on history DIS_REP minus the record's ratio, so the law holds on history.
% Real wealth (au_ctw_on): the wealth leg loses the consumer price relative to the VA price, its deviation from the no-shock path; relative, so nominal neutrality holds.
assert(nargin == 2 && isfile(modpath), 'apply_income_ratio_gap: (modpath, root)');
txt = fileread(modpath);
tok = regexp(txt, '(?m)^(\s*AU_YH_RATIO\s*=\s*)(.*?);\s*$', 'tokens'); assert(numel(tok) == 1, 'apply_income_ratio_gap: AU_YH_RATIO law found %d times', numel(tok));
old = [tok{1}{1} tok{1}{2} ';']; new = [tok{1}{1} '(1-au_cty_on)*(' tok{1}{2} ')+au_cty_on*(AU_YH_DIS_REP-X_AU_YHREF);'];
assert(numel(strfind(txt, old)) == 1, 'apply_income_ratio_gap: the law text moved'); txt = strrep(txt, old, new);
anc = 'au_c_w*AU_WEALTH_GAP(-1)'; assert(numel(strfind(txt, anc)) == 1, 'apply_income_ratio_gap: the wealth leg found %d times', numel(strfind(txt, anc)));
txt = strrep(txt, anc, [anc '-au_ctw_on*au_c_w*((AU_P_C_L(-1)+AU_P_STAR_L(-1)+AU_PADJ_C(-1)-AU_P_QNM_L(-1))/100-X_AU_PCREF)']);
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_cty_on\n\tau_ctw_on\n')], 'once', 'lineanchors'); assert(numel(txt) > n0);
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_YHREF\n\tX_AU_PCREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0);
n0 = numel(txt); txt = regexprep(txt, '(au_tgm_on = 1;[^\n]*\n)', ['$1' sprintf('au_cty_on = 1;   // TEST ROW CT: the income ratio on actual income\nau_ctw_on = 0;   // TEST ROW CT: the real-wealth leg\n')], 'once'); assert(numel(txt) > n0);
fid = fopen(modpath, 'w'); assert(fid > 0); fwrite(fid, txt); fclose(fid);
dbp = fullfile(root, 'data', 'dbase_updated.mat'); db = dseries(dbp);
y = db.AU_YH_DIS_REP.data - db.AU_YH_RATIO.data; y(~isfinite(y)) = 0;
rp = (db.AU_P_C_L.data + db.AU_P_STAR_L.data + db.AU_PADJ_C.data - db.AU_P_QNM_L.data)/100; rf = [rp(1); rp(1:end-1)]; rf(~isfinite(rf)) = 0;
db.X_AU_YHREF = dseries(y, db.dates(1), 'X_AU_YHREF'); db.X_AU_PCREF = dseries(rf, db.dates(1), 'X_AU_PCREF');
db.save(fullfile(root, 'data', 'dbase_updated'), 'mat');
fprintf('apply_income_ratio_gap: %s\n', modpath);
end
