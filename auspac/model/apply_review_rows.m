function apply_review_rows(modpath, root)
% apply_review_rows -- the joint-level rows of the 2026-11-10 dynamics review (ruling R434; register §1.-1167 on;
% research/audits_reviews/dynamics_review_2026-11-10/REVIEW_AND_FIX_PLAN.md). SHARED by build_joint.m and build_joint_pf.m, called LAST
% (after apply_tg_income / apply_import_income_gap, whose text it edits). Every anchor is asserted exactly once; a second call fails.
%
% ROW 2.1 (finding E1). The two R0 financial present values read the LIVE policy-rate gap in place of the insulated belief copy, as the
%   PAC hosts' expectation terms already do: the R0 long rate and exchange rate now see the rule's own response. The belief VAR's laws
%   are untouched. (The forward builders replace both equations; build_joint_mce.m's patterns still match.)
% ROW 1.4 (finding A2). The household target counts the PUBLIC share of the commodity trading gain (company tax + royalties on mining
%   income, au_chi_cit_gos + au_chi_roy_vn), which measured disposable income does not carry and the fiscal rule returns to no one:
%   apply_tg_income's term is switched back on (au_c_tg = 1) with au_tg_res = that share. [superseded] au_tg_res = 1 - au_phi_fo, the
%   resident owners' share, which IS in measured property income since ROW CT. The import mirror keeps its own switch, au_c_tgm = 0:
%   measured real income is deflated by consumer prices and already carries cheaper imports.
assert(nargin >= 1 && isfile(modpath), 'apply_review_rows: modpath must exist');
txt = fileread(modpath);
% ---- ROW 2.1
lines = regexp(txt, '\n', 'split'); n21 = 0;
for i = 1:numel(lines)
    if ~isempty(regexp(lines{i}, '^\s*AU_PV_I(_UIP)?\s*=', 'once'))
        assert(numel(strfind(lines{i}, 'AU_BS_I_GAP(-1)')) == 1, 'apply_review_rows ROW 2.1: %s does not read AU_BS_I_GAP(-1) exactly once', strtrim(lines{i}(1:min(end,20))));
        lines{i} = strrep(lines{i}, 'AU_BS_I_GAP(-1)', 'AU_I_GAP(-1)'); n21 = n21 + 1;
    end
end
assert(n21 == 2, 'apply_review_rows ROW 2.1: expected AU_PV_I and AU_PV_I_UIP, found %d', n21);
txt = strjoin(lines, newline);
% ---- ROW 1.4
a1 = 'au_c_tg = 0;'; assert(numel(strfind(txt, a1)) == 1, 'apply_review_rows ROW 1.4: au_c_tg assignment');
txt = strrep(txt, a1, 'au_c_tg = 1;   // REVIEW ROW 1.4 (R434): the public share of the trading gain. [superseded] 0 (ROW CT)   //');
a2 = 'au_tg_res = 1 - au_phi_fo;'; assert(numel(strfind(txt, a2)) == 1, 'apply_review_rows ROW 1.4: au_tg_res assignment');
assert(~isempty(regexp(txt, '(?<![A-Za-z0-9_])au_chi_cit_gos\s*=', 'once')) && ~isempty(regexp(txt, '(?<![A-Za-z0-9_])au_chi_roy_vn\s*=', 'once')), 'apply_review_rows ROW 1.4: the tax shares are not assigned');
txt = strrep(txt, a2, 'au_tg_res = au_chi_cit_gos + au_chi_roy_vn;   // REVIEW ROW 1.4: company tax + royalties. [superseded] 1 - au_phi_fo   //');
a3 = '-au_tgm_on*au_c_tg*log('; assert(numel(strfind(txt, a3)) == 1, 'apply_review_rows ROW 1.4: the import-mirror term');
txt = strrep(txt, a3, '-au_tgm_on*au_c_tgm*log(');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_c_tgm\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_c_tgm not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_c_tgm = 0;   // REVIEW ROW 1.4: the import mirror off (measured real income carries cheaper imports)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_c_tgm not assigned');
% ---- ROW 4.4 (findings P4, E2): the business user cost's rate input is 0.25 cash rate + 0.75 ten-year yield at the SAME total loading -- the
% archived reference's split (its cash-rate leg was never ported). Tier D (R0 + MCE): MCE business investment per +100 bp -0.33 -> -0.42 %,
% per +100 bp of term premium -0.56 -> -0.42 %; R0 monetary cell unchanged (belief-led, finding E2 stays open).
a4 = 'AU_RKB_GAP =  AU_I10Y_GAP*au_rkb_i10y+'; assert(numel(strfind(txt, a4)) == 1, 'apply_review_rows ROW 4.4: the AU_RKB_GAP rate leg');
txt = strrep(txt, a4, 'AU_RKB_GAP =  (au_rkb_wcash*AU_I_GAP+(1-au_rkb_wcash)*AU_I10Y_GAP)*au_rkb_i10y+');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_rkb_wcash\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_rkb_wcash not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_rkb_wcash = 0.25;   // REVIEW ROW 4.4: CALIBRATED, the archived reference''s cash-rate share of the business cost of debt\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_rkb_wcash not assigned');
% ---- ROW GM (register §1.-1170; reopens R321, R197's control): MARKET POTENTIAL READS THE LABOUR THE MARKET SECTOR HAS. The non-mining market
% sector's potential AU_QN_NM_L is a CES in TOTAL effective labour AU_ELS_L, so heads the non-market, mining and farm sectors take from the market
% sector left its potential unchanged: a sustained rise in government spending raised GDP one for one for ever with no labour-market, price or
% policy-rate response (measured on C1F1: output gap +1.04 pp at Q99, unemployment +0.01 pp, policy rate 0.00). The labour input now carries the
% market sector's share of trend heads, in GAP form against its own no-shock path (the DB5.3 / DW1 construction): X_AU_NMSREF(t) is the reference
% log share of quarter t-1, the realised share on history (written to dbase_updated here, so the term is ZERO on history and no estimate or
% inverted residual moves) and auspac_baseline's own term-off no-shock path on the projection (so the term is ZERO on the no-shock path).
lines = regexp(txt, '\n', 'split'); ngm = 0;
for i = 1:numel(lines)
    if ~isempty(regexp(lines{i}, '^\s*AU_QN_NM_L\s*=', 'once'))
        assert(numel(strfind(lines{i}, 'AU_ELS_L')) == 2, 'apply_review_rows ROW GM: AU_QN_NM_L does not read AU_ELS_L exactly twice');
        lines{i} = strrep(lines{i}, 'AU_ELS_L', '(AU_ELS_L+au_gm_on*(AU_NSTAR_MKT_L(-1)-AU_NSTAR_L(-1)-X_AU_NMSREF))'); ngm = ngm + 1;
    end
end
assert(ngm == 1, 'apply_review_rows ROW GM: expected one AU_QN_NM_L equation, found %d', ngm);
txt = strjoin(lines, newline);
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_gm_on\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_gm_on not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_NMSREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_NMSREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_gm_on = 1;   // REVIEW ROW GM: market potential reads the market share of trend heads, gap form (auspac_baseline sets 0 for one no-shock simulation to read X_AU_NMSREF)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_gm_on not assigned');
if nargin >= 2 && ~isempty(root)
    dbp = fullfile(root, 'data', 'dbase_updated.mat'); db = dseries(dbp);
    assert(any(strcmp(db.name, 'AU_NSTAR_MKT_L')) && any(strcmp(db.name, 'AU_NSTAR_L')), 'apply_review_rows ROW GM: dbase_updated carries no market trend heads (build_sector_layer has not run)');
    gsh = db.AU_NSTAR_MKT_L.data - db.AU_NSTAR_L.data; gi = find(isfinite(gsh), 1); assert(~isempty(gi), 'apply_review_rows ROW GM: the market share has no history');
    gref = [gsh(1); gsh(1:end-1)]; gref(1:gi) = gsh(gi); gref(~isfinite(gref)) = gsh(gi);   % X(t) = share(t-1); quarters before the share's history hold its first value
    db.X_AU_NMSREF = dseries(gref, db.dates(1), 'X_AU_NMSREF'); db.save(fullfile(root, 'data', 'dbase_updated'), 'mat');
    fprintf('apply_review_rows ROW GM: X_AU_NMSREF history written to dbase_updated (%d rows, last %.6f)\n', numel(gref), gref(end));
end
% ---- ROW GN (register §1.-1170): NON-MARKET EMPLOYMENT FOLLOWS NON-MARKET OUTPUT ONE FOR ONE IN THE LONG RUN. The sector's heads read its output
% at the ported au_n_q_nmk (0.25), which on Australian data is a one-year elasticity: the heads follow a smoothed output at 0.96 (t 13.5; smoothing
% 0.95 a quarter) and the current quarter adds nothing. With 0.25 for ever a permanent rise in government output needed a quarter of the labour.
% The long-run elasticity is IMPOSED 1 (labour-intensive services at unchanged productivity; the free estimate is 0.96), the smoothing ESTIMATED
% 0.95 (grid, least squares with the long run imposed), the first-quarter response stays au_n_q_nmk. GAP form, as ROW GM: AU_NMK_XS is the smoothed
% log output per effective worker (its history written here), X_AU_NMKXREF its previous-quarter reference (history: the realised value;
% projection: the term-off no-shock path), so the term is zero on history and on the no-shock path and AU_NADJ_NMK's history is unchanged.
agn = 'AU_NLEAF_NMK =  au_n_q_nmk*(log(AU_Q_NMK)-AU_ELS_L-AU_NMKS)+AU_NADJ_NMK;';
assert(numel(strfind(txt, agn)) == 1, 'apply_review_rows ROW GN: the AU_NLEAF_NMK equation');
txt = strrep(txt, agn, ['AU_NLEAF_NMK =  au_n_q_nmk*(log(AU_Q_NMK)-AU_ELS_L-AU_NMKS)+au_gn_on*(1-au_n_q_nmk)*(AU_NMK_XS(-1)-X_AU_NMKXREF)+AU_NADJ_NMK;' newline newline ...
      sprintf('\t[blockname='''',name=''AU_NMK_XS'']') newline sprintf('\tAU_NMK_XS =  au_gn_rho*AU_NMK_XS(-1)+(1-au_gn_rho)*(log(AU_Q_NMK)-AU_ELS_L-AU_NMKS);')]);
n0 = numel(txt); txt = regexprep(txt, '^var\n', ['var' newline sprintf('\tAU_NMK_XS\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: AU_NMK_XS not declared');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_gn_on\n\tau_gn_rho\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_gn_* not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_NMKXREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_NMKXREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf(['au_gn_on = 1;   // REVIEW ROW GN: the long-run unit elasticity of non-market heads, gap form (auspac_baseline sets 0 for one no-shock simulation)\n' ...
      'au_gn_rho = 0.95;   // REVIEW ROW GN: ESTIMATED (grid; least squares on the heads'' history with the long-run elasticity imposed 1)\n']) 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_gn_* not assigned');
if nargin >= 2 && ~isempty(root)
    dbp = fullfile(root, 'data', 'dbase_updated.mat'); db = dseries(dbp);
    gx = log(db.AU_Q_NMK.data) - db.AU_ELS_L.data - db.AU_NMKS.data; gi = find(isfinite(gx), 1); assert(~isempty(gi), 'apply_review_rows ROW GN: non-market output has no history');
    gxs = nan(size(gx)); gxs(1:gi) = gx(gi);
    for gt = gi+1:numel(gx), if isfinite(gx(gt)), gxs(gt) = 0.95*gxs(gt-1) + 0.05*gx(gt); else, gxs(gt) = gxs(gt-1); end, end
    db.AU_NMK_XS = dseries(gxs, db.dates(1), 'AU_NMK_XS'); db.X_AU_NMKXREF = dseries([gxs(1); gxs(1:end-1)], db.dates(1), 'X_AU_NMKXREF'); db.save(fullfile(root, 'data', 'dbase_updated'), 'mat');
    fprintf('apply_review_rows ROW GN: AU_NMK_XS and X_AU_NMKXREF histories written to dbase_updated (last %.6f)\n', gxs(end));
end
% ---- ROW GA (register §1.-1171): THE EQUILIBRIUM REAL EXCHANGE RATE READS PUBLIC ABSORPTION. After a sustained rise in government consumption the
% output gap stayed open (+0.72 pp at 25 years on D1L1): the rule is proportional, inflation is anchored, and the equilibrium real rate read
% commodity prices and world demand but not home absorption, so the real rate rose 0.28 % and exports fell 0.18 %. AU_S_BAR now also reads
% AU_ABS_L, the smoothed excess of government consumption over its target (log(AU_G) - AU_G_O) times its GDP share, the home twin of AU_FEER_L:
% more public absorption of home output needs a stronger real rate to make room. au_ga_theta is CALIBRATED (not identified on history: the
% excess is small and trendless there): 3.7 % of real appreciation per 1 % of GDP, the value at which GDP returns to its no-shock path after
% a sustained rise (Tier D; 2.47, the size the world-demand term implies, leaves +0.16 %). au_ga_sh is the share of government
% consumption in GDP (0.228 in the launch quarter); au_ga_rho is au_rho_wdrcap's value. GAP form, as ROWS GM and GN: X_AU_GAREF is the same-quarter reference of the
% excess (history: the realised value; projection: the term-off no-shock path), so AU_ABS_L is zero on history and on the no-shock path.
aga = '-100*au_theta_feer*AU_FEER_L;';
assert(numel(strfind(txt, aga)) == 1 && ~isempty(regexp(txt, 'AU_S_BAR =  [^\n]*-100\*au_theta_feer\*AU_FEER_L;', 'once')), 'apply_review_rows ROW GA: the AU_S_BAR equation');
txt = strrep(txt, aga, ['-100*au_theta_feer*AU_FEER_L-au_ga_on*100*au_ga_theta*AU_ABS_L;' newline newline ...
      sprintf('\t[blockname='''',name=''AU_ABS_L'']') newline sprintf('\tAU_ABS_L =  au_ga_rho*AU_ABS_L(-1)+(1-au_ga_rho)*au_ga_sh*(log(AU_G)-AU_G_O-X_AU_GAREF);')]);
n0 = numel(txt); txt = regexprep(txt, '^var\n', ['var' newline sprintf('\tAU_ABS_L\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: AU_ABS_L not declared');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_ga_on\n\tau_ga_theta\n\tau_ga_rho\n\tau_ga_sh\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_ga_* not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_GAREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_GAREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf(['au_ga_on = 1;   // REVIEW ROW GA: the equilibrium real exchange rate reads public absorption, gap form (auspac_baseline sets 0 for one no-shock simulation)\n' ...
      'au_ga_theta = 3.7;   // REVIEW ROW GA: CALIBRATED (not identified on history); %% of real appreciation per 1 %% of GDP of government consumption above target\n' ...
      'au_ga_rho = 0.9;   // REVIEW ROW GA: CALIBRATED, the value of au_rho_wdrcap\n' ...
      'au_ga_sh = 0.2233;   // REVIEW ROW GA: the share of government consumption in GDP (0.228 in the launch quarter)\n']) 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_ga_* not assigned');
% ---- ROW 2.3 (finding E3; register 1.-1172). R0 and HY project household income with a fixed weight (0.57) on the current income-ratio gap; MCE's
% forward recursion gives a PERMANENT change weight 1, so long-run consumption depended on the regime (home supply arms 0.96-0.97 in R0 and HY
% against 0.91-0.92 in MCE). AU_YHP is a slow average of the income-ratio gap (au_yp_rho 0.95, CALIBRATED: the discount factor of MCE's own
% recursion; not identified on history, where the gap is the record's small proxy); the present value counts it at the remaining weight 1 - w, so
% a sustained change in income is counted in full and a transitory one at w, as before. GAP form: AU_YH_RATIO is already a gap on the
% projection (ROW CT), zero on the no-shock path, but on history it is the record's ratio; X_AU_YHPREF is that history (and zero on the
% projection, auspac_baseline), so AU_YHP is zero on history and on the no-shock path and the replication wall holds. The MCE builder replaces
% the whole AU_PV_YH equation, so the term exists in R0 and HY only.
lines = regexp(txt, '\n', 'split'); iyh = find(~cellfun(@isempty, regexp(lines, '^\s*AU_PV_YH\s*=.*;\s*$', 'once')));
assert(numel(iyh) == 1, 'apply_review_rows ROW 2.3: expected exactly one AU_PV_YH equation, found %d', numel(iyh));
wyh = regexp(lines{iyh}, '^\s*AU_PV_YH =  AU_YH_RATIO\(-1\)\*([0-9.]+)', 'tokens', 'once'); assert(~isempty(wyh), 'apply_review_rows ROW 2.3: the weight on AU_YH_RATIO(-1)');
assert(str2double(wyh{1}) > 0 && str2double(wyh{1}) < 1, 'apply_review_rows ROW 2.3: the income weight %s is not in (0,1)', wyh{1});
lines{iyh} = [regexprep(lines{iyh}, ';\s*$', '') '+au_yp_on*(1-' wyh{1} ')*AU_YHP(-1);' newline newline sprintf('\t[blockname='''',name=''AU_YHP'']') newline sprintf('\tAU_YHP =  au_yp_rho*AU_YHP(-1)+(1-au_yp_rho)*(AU_YH_RATIO-X_AU_YHPREF);')];
txt = strjoin(lines, newline);
n0 = numel(txt); txt = regexprep(txt, '^var\n', ['var' newline sprintf('\tAU_YHP\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: AU_YHP not declared');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_yp_on\n\tau_yp_rho\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_yp_on not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_YHPREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_YHPREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf(['au_yp_on = 1;   // REVIEW ROW 2.3: the income expectation counts a sustained change in the income ratio in full (auspac_baseline sets 0 for one no-shock pass)\n' ...
      'au_yp_rho = 0.95;   // REVIEW ROW 2.3: CALIBRATED, the discount factor of the MCE income recursion\n']) 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_yp_on not assigned');
% ---- ROW 2.2 (finding E2; register 1.-1172). NO edit to the joint: the row lives in the blocks (financial.m imposes au_rkb_i10y = 1 - ar;
% business_inv.m mints the expectation weights on a belief user-cost law whose cash-rate loading is the reduced form of the live law). That
% block runs before the financial block and so carries the loading as a literal; this is the check that the literal still is the reduced form.
rkbb_ship = 0.0442;
tk = regexp(txt, '(?<![A-Za-z0-9_])au_rkb_i10y\s*=\s*([0-9.eE+-]+)\s*;', 'tokens', 'once'); assert(~isempty(tk), 'apply_review_rows ROW 2.2: au_rkb_i10y assignment');
wk = regexp(txt, 'AU_PV_I =  [^\n]*?([0-9.]+)\*AU_I_GAP\(-1\)', 'tokens', 'once'); assert(~isempty(wk), 'apply_review_rows ROW 2.2: the AU_PV_I weight on AU_I_GAP(-1)');
rkbb_rf = str2double(tk{1}) * (0.25 + 0.75 * str2double(wk{1}));
if ~strcmp(getenv('AUSPAC_RKBR'), 'record') && isempty(getenv('AUSPAC_RKBB'))
    assert(abs(rkbb_rf - rkbb_ship) <= 0.10 * rkbb_ship, 'apply_review_rows ROW 2.2: the live law''s reduced form is %.4f, business_inv.m ships %.4f (more than 10 %% apart): re-derive the literal', rkbb_rf, rkbb_ship);
end
fprintf('apply_review_rows ROW 2.2: reduced form of the live user-cost law %.4f (au_rkb_i10y %s, expected-long-rate weight %s); business_inv.m ships %.4f\n', rkbb_rf, tk{1}, wk{1}, rkbb_ship);
% ---- ROW 4.1 (finding D1; register 1.-1173). The consumption target's real rate deflated the policy-rate gap by SAME-QUARTER headline CPI
% inflation, so a price spike (fuel, a cost push) RAISED the target. As ROW DW1 did for the dwelling real rates, the term reads EXPECTED
% inflation in gap form: AU_BS_PI_GAP plus the no-shock wedge X_AU_PIWEDGE (the realised wedge on history, apply_dwelling_expected_inflation
% writes it; the all-terms-off no-shock path on the projection, auspac_baseline), under its own gate au_cei_on. Full MCE reads the
% model-consistent expectation instead (build_joint_mce.m); HY keeps this form.
a41 = '+AU_PI_GAP*au_c_tw_pi_live+'; assert(numel(strfind(txt, a41)) == 1 && ~isempty(regexp(txt, 'AU_HH_TARGET =  [^\n]*\+AU_PI_GAP\*au_c_tw_pi_live\+', 'once')), 'apply_review_rows ROW 4.1: the AU_HH_TARGET inflation term');
txt = strrep(txt, a41, '+(au_cei_on*(AU_BS_PI_GAP+X_AU_PIWEDGE)+(1-au_cei_on)*AU_PI_GAP)*au_c_tw_pi_live+');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_cei_on\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_cei_on not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_cei_on = 1;   // REVIEW ROW 4.1: the consumption target''s real rate reads EXPECTED inflation, gap form (auspac_baseline sets 0 for one no-shock pass)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_cei_on not assigned');
assert(isempty(regexp(txt, '^\tX_AU_PIWEDGE\n', 'once', 'lineanchors')), 'apply_review_rows ROW 4.1: X_AU_PIWEDGE is already declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_PIWEDGE\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_PIWEDGE not declared');
% ---- ROW BW (found by the bulk-price arm of row 0.3; register 1.-1173). The resource export deflator reads the world bulk price wedge
% AU_PBULK_W (programme XD) and the mining VA price did not, so a rise in the wedge raised export receipts with no mining income behind
% them and the whole gain landed in residual MARKET gross operating surplus (+3.0 % for a 10 % wedge), then in household income. The mining
% VA price now reads the wedge's deviation from its reference path at the commodity price's own coefficients. Gap form: AU_PBW_DEV is zero
% on history (X_AU_PBWREF is AU_PBULK_W's own history) and on the no-shock path (auspac_baseline copies AU_PBULK_W's projection), so no
% estimate, residual or history moves. NOT estimated: the law's history attributes the wedge to its residual.
abw = '+res_AU_PI_Q_M;'; assert(numel(strfind(txt, abw)) == 1 && ~isempty(regexp(txt, 'AU_PI_Q_M =  au_pqm_rho\*AU_PI_Q_M\(-1\)\+au_pqm_alpha0\*', 'once')), 'apply_review_rows ROW BW: the AU_PI_Q_M equation');
txt = strrep(txt, abw, ['+au_bw_on*100*(au_pqm_alpha0*(AU_PBW_DEV-AU_PBW_DEV(-1))+au_pqm_alpha1*(AU_PBW_DEV(-1)-AU_PBW_DEV(-2)))+res_AU_PI_Q_M;' newline newline ...
      sprintf('\t[blockname='''',name=''AU_PBW_DEV'']') newline sprintf('\tAU_PBW_DEV =  AU_PBULK_W-X_AU_PBWREF;')]);
% The foreign owners' income (ROW NF) reads the same price: without it the wedge's receipts accumulated in net foreign assets (+27 % of GDP
% for a permanent 10 % wedge under ROW TB) with nothing paid out. Same share and weight as the commodity price's own term.
afo = 'AU_INC_OUT_GAP =  au_phi_fo*au_wqn_m*(100*(AU_PCOM_AUD_EQ-au_pcom_aud_norm)+100*AU_QM_GAP)'; assert(numel(strfind(txt, afo)) == 1, 'apply_review_rows ROW BW: the AU_INC_OUT_GAP equation');
txt = strrep(txt, afo, 'AU_INC_OUT_GAP =  au_phi_fo*au_wqn_m*(100*(AU_PCOM_AUD_EQ-au_pcom_aud_norm)+au_bw_on*100*AU_PBW_DEV+100*AU_QM_GAP)');
n0 = numel(txt); txt = regexprep(txt, '^var\n', ['var' newline sprintf('\tAU_PBW_DEV\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: AU_PBW_DEV not declared');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_bw_on\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_bw_on not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_PBWREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_PBWREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_bw_on = 1;   // REVIEW ROW BW: the mining VA price reads the world bulk price wedge (deviation from its reference path)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_bw_on not assigned');
% ---- ROW TB (finding A6, the part that moves dynamics; register 1.-1173). Net foreign assets accumulated AU_TB_GAP, the distance of exports
% and imports from their TARGETS, not the trade balance: after a +1 % consumption shock the nominal trade balance (AU_TBN_GDP, the sector
% layer's exports less imports over GDP) falls 0.3 % of GDP for two years while AU_TB_GAP RISES 0.09, so net foreign assets rose and the
% R0 real exchange rate's external-balance leg pulled the wrong way. The accumulation and the current-account gap now read AU_TB_EFF: the
% target-distance object plus the DEVIATION of (nominal trade balance - target-distance object) from its reference path. Gap form
% (X_AU_TBNREF: the realised difference on history; the all-terms-off no-shock path on the projection; gate au_tbn_on), so no residual,
% history or no-shock path moves, and a shock moves net foreign assets by the nominal trade balance. The income-outflow law is untouched
% (ROW NF's commodity-receipts term stays).
atb1 = 'AU_NFA_GDP =  AU_TB_GAP+AU_NFA_GDP(-1)'; atb2 = 'AU_CA_GAP =  AU_TB_GAP-AU_INC_OUT_GAP;';
assert(numel(strfind(txt, atb1)) == 1 && numel(strfind(txt, atb2)) == 1, 'apply_review_rows ROW TB: the AU_NFA_GDP / AU_CA_GAP equations');
assert(~isempty(regexp(txt, '(?<![A-Za-z0-9_])AU_TBN_GDP\s*=', 'once')), 'apply_review_rows ROW TB: AU_TBN_GDP has no equation (the sector layer is not in this joint)');
txt = strrep(txt, atb1, 'AU_NFA_GDP =  AU_TB_EFF+AU_NFA_GDP(-1)');
txt = strrep(txt, atb2, ['AU_CA_GAP =  AU_TB_EFF-AU_INC_OUT_GAP;' newline newline sprintf('\t[blockname='''',name=''AU_TB_EFF'']') newline sprintf('\tAU_TB_EFF =  AU_TB_GAP+au_tbn_on*(AU_TBN_GDP-AU_TB_GAP-X_AU_TBNREF);')]);
n0 = numel(txt); txt = regexprep(txt, '^var\n', ['var' newline sprintf('\tAU_TB_EFF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: AU_TB_EFF not declared');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_tbn_on\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_tbn_on not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_TBNREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_TBNREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_tbn_on = 1;   // REVIEW ROW TB: net foreign assets accumulate the nominal trade balance, gap form (auspac_baseline sets 0 for one no-shock pass)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_tbn_on not assigned');
% ---- ROW KD (finding L7; register 1.-1173). The market VA price target is the wage over trend labour productivity AU_PROD_LAB (efficiency and
% trend hours), which leaves out capital deepening: when capital per efficiency unit of labour rises, potential output per hour rises and
% the price target did not fall, so the labour share fell. The target now also subtracts AU_KDEEP, the capital-deepening part of potential
% output per efficiency unit of labour (AU_YSTAR_L - AU_ELS_L, the CES term), as a deviation from its reference path, lagged one quarter.
% Gap form (X_AU_KDREF: the realised term on history; the all-terms-off no-shock path on the projection; gate au_kd_on), so the price
% host's target history and estimates do not move.
akd = 'AU_PQ_O =  res_AU_PQ_O+log(AU_W)+au_pq_c0-AU_PROD_LAB;'; assert(numel(strfind(txt, akd)) == 1, 'apply_review_rows ROW KD: the AU_PQ_O equation');
txt = strrep(txt, akd, ['AU_PQ_O =  res_AU_PQ_O+log(AU_W)+au_pq_c0-AU_PROD_LAB-au_kd_on*AU_KDEEP(-1);' newline newline ...
      sprintf('\t[blockname='''',name=''AU_KDEEP'']') newline sprintf('\tAU_KDEEP =  AU_YSTAR_L-AU_ELS_L-X_AU_KDREF;')]);
n0 = numel(txt); txt = regexprep(txt, '^var\n', ['var' newline sprintf('\tAU_KDEEP\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: AU_KDEEP not declared');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_kd_on\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_kd_on not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_KDREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_KDREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_kd_on = 1;   // REVIEW ROW KD: the market VA price target reads capital deepening, gap form (auspac_baseline sets 0 for one no-shock pass)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_kd_on not assigned');
if nargin >= 2 && ~isempty(root)
    dbp = fullfile(root, 'data', 'dbase_updated.mat'); db = dseries(dbp);
    gax = log(db.AU_G.data) - db.AU_G_O.data; gax(~isfinite(gax)) = 0;
    gsh = db.AU_G.data ./ db.AU_YER.data; gsh = gsh(isfinite(gsh));
    fprintf('apply_review_rows ROW GA: government consumption over GDP, last quarter %.4f, last four %.4f (au_ga_sh 0.2233)\n', gsh(end), mean(gsh(end-3:end)));
    yhx = db.AU_YH_RATIO.data; yhx(~isfinite(yhx)) = 0;   % REVIEW ROW 2.3: the income-ratio history is the reference, so AU_YHP is zero on history
    db.AU_YHP = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_YHP'); db.X_AU_YHPREF = dseries(yhx, db.dates(1), 'X_AU_YHPREF');
    assert(any(strcmp(db.name, 'X_AU_PIWEDGE')), 'apply_review_rows ROW 4.1: dbase_updated carries no X_AU_PIWEDGE history (apply_dwelling_expected_inflation has not run)');
    assert(all(ismember({'AU_PBULK_W', 'AU_YSTAR_L', 'AU_ELS_L'}, db.name)), 'apply_review_rows ROWS BW/KD: dbase_updated lacks AU_PBULK_W, AU_YSTAR_L or AU_ELS_L');
    bwx = db.AU_PBULK_W.data; kdx = db.AU_YSTAR_L.data - db.AU_ELS_L.data; kdx(~isfinite(kdx)) = 0;   % REVIEW ROWS BW, KD: each reference is the realised series, so both deviations are zero on history
    db.AU_PBW_DEV = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_PBW_DEV'); db.X_AU_PBWREF = dseries(bwx, db.dates(1), 'X_AU_PBWREF');
    db.AU_KDEEP = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_KDEEP'); db.X_AU_KDREF = dseries(kdx, db.dates(1), 'X_AU_KDREF');
    assert(all(ismember({'AU_TBN_GDP', 'AU_TB_GAP'}, db.name)), 'apply_review_rows ROW TB: dbase_updated lacks AU_TBN_GDP or AU_TB_GAP');
    tbx = db.AU_TBN_GDP.data - db.AU_TB_GAP.data; tbg = db.AU_TB_GAP.data; tbx(~isfinite(tbx)) = 0;   % REVIEW ROW TB: AU_TB_EFF equals AU_TB_GAP on history
    db.AU_TB_EFF = dseries(tbg, db.dates(1), 'AU_TB_EFF'); db.X_AU_TBNREF = dseries(tbx, db.dates(1), 'X_AU_TBNREF');
    fprintf('apply_review_rows ROWS 4.1/BW/KD/TB: reference histories written (bulk wedge last %.4f, capital deepening last %.4f, trade-balance difference last %.4f)\n', bwx(end), kdx(end), tbx(end));
    db.AU_ABS_L = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_ABS_L'); db.X_AU_GAREF = dseries(gax, db.dates(1), 'X_AU_GAREF'); db.save(fullfile(root, 'data', 'dbase_updated'), 'mat');
    fprintf('apply_review_rows ROW GA: AU_ABS_L (zero) and X_AU_GAREF histories written to dbase_updated (last %.6f)\n', gax(end));
end
fid = fopen(modpath, 'w'); assert(fid > 0, 'apply_review_rows: cannot write %s', modpath); fwrite(fid, txt); fclose(fid);
fprintf('apply_review_rows: %s -- rows 2.1, 1.4, 4.4, GM, GN, GA, 2.3, 2.2 (check), 4.1, BW, TB and KD applied\n', modpath);
end
