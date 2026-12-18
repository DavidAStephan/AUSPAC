function apply_review_rows(modpath, root)
if isempty(which('auspac_min_obs')), addpath(root); end   % programme RW OOS re-run (register 1.-1244): the count walls below take auspac_min_obs (E1, register 1.-715)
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
% a sustained rise (Tier D; 2.47, the size the world-demand term implies, leaves +0.16 %) [superseded 2026-11-14, row GA2: 3.7 was that value while households paid
% only about half of the stabiliser; ROW GA2 (ROW FC1 in blocks/fiscal.m makes them pay it in full, so consumption does most of the crowding out) re-calibrates it under
% the same rule on the same control arm: 1.2 leaves GDP -0.006 % at 25 years (3.7 leaves -0.31 %, 2.47 -0.16 %, 0 +0.14 % and still falling)]. au_ga_sh is the share of government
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
      'au_ga_theta = 0;   // ROW EM (R471, 2026-11-24): ZERO, the spread integral closes the public-absorption arm (stages/S3E.md) [superseded] 1.8; REVIEW ROW GA: CALIBRATED (not identified on history); %% of real appreciation per 1 %% of GDP of government consumption above target; ROW GA5 (programme A3, R448 and R452): re-calibrated under the same rule on the model with the investment rows IKN, IQ and IY [superseded] 1.7 (ROW GA4), 1.0 (ROW GA3), 1.2 (ROW GA2)\n' ...
      'au_ga_rho = 0.9;   // REVIEW ROW GA: CALIBRATED, the value of au_rho_wdrcap\n' ...
      'au_ga_sh = 0.2233;   // REVIEW ROW GA: the share of government consumption in GDP (0.228 in the launch quarter)\n']) 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_ga_* not assigned');
% ---- ROW AB (2026-11-24, register §1.-1205, ruling R470): THE EQUILIBRIUM REAL EXCHANGE RATE'S COMMODITY RESPONSE GETS A SECOND, SLOWER PART. After a
% permanent commodity rise the model kept a standing unemployment gap (-0.064 pp at 100 years in R0 on RVL1) and the target-anchored wage law turned it into
% standing inflation, which forward wall W3e reads (R468; research/model_build/programmes/close_out_2026-11-13/ROW_AB_EXCHANGE_RATE_REVIEW_2026-11-24.md).
% The direct part au_theta_rer_com stays as ported, on impact; the second part reads the change of the commodity TREND since the launch, smoothed at
% au_pcib_rho (a three-year half-life, CALIBRATED): AU_S_BAR ... - 100*au_pcib_theta*AU_PCIB_L. au_pcib_theta is CALIBRATED by a stated rule: the value at
% which the R0 unemployment gap's deviation after a permanent +10 per cent commodity rise is zero over Q361-Q400 (tools/a3/solved_level_probe.m, the solved
% long-run level; 0.211 with the foreign-asset leg off, row AB2). The trend is a random walk with no add-factor in the projection and no other shock moves
% it, so both states are zero on history and on the no-shock path and no other shock's response changes through them. [superseded 2026-11-29, ROW MC1, register 1.-1222] "The mining slot is NOT netted:
% mining reads the whole commodity part of the equilibrium rate, the direct part and this one": the mining companion does not forecast this part, so ROW MC1 nets it from the
% expectation slot; mining still follows it through the error-correction term, which reads AU_IB_M_O.
for ab_n = {'au_pcib_theta', 'au_pcib_rho', 'AU_PCIB_L', 'AU_PCDV_L', 'res_AU_PCDV_L'}
    assert(isempty(regexp(txt, ['(?<![A-Za-z0-9_])' ab_n{1} '(?![A-Za-z0-9_])'], 'once')), 'apply_review_rows ROW AB: the name %s already exists in the joint', ab_n{1});
end
aab = '-au_ga_on*100*au_ga_theta*AU_ABS_L;';
assert(numel(strfind(txt, aab)) == 1 && ~isempty(regexp(txt, 'AU_S_BAR =  [^\n]*-au_ga_on\*100\*au_ga_theta\*AU_ABS_L;', 'once')), 'apply_review_rows ROW AB: the AU_S_BAR equation');
txt = strrep(txt, aab, ['-au_ga_on*100*au_ga_theta*AU_ABS_L-100*au_pcib_theta*AU_PCIB_L;' newline newline ...
      sprintf('\t[blockname='''',name=''AU_PCIB_L'']') newline sprintf('\tAU_PCIB_L =  au_pcib_rho*AU_PCIB_L(-1)+(1-au_pcib_rho)*AU_PCDV_L;') newline newline ...
      sprintf('\t[blockname='''',name=''AU_PCDV_L'']') newline sprintf('\tAU_PCDV_L =  AU_PCDV_L(-1)+AU_PCOM_BAR-AU_PCOM_BAR(-1)+res_AU_PCDV_L;')]);
n0 = numel(txt); txt = regexprep(txt, '^var\n', ['var' newline sprintf('\tAU_PCIB_L\n\tAU_PCDV_L\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW AB: the two states not declared');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_pcib_theta\n\tau_pcib_rho\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW AB: au_pcib_* not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tres_AU_PCDV_L\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW AB: res_AU_PCDV_L not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf(['au_pcib_theta = 0;   // ROW EM (R471, 2026-11-24): ZERO, the spread integral closes the commodity arm (stages/S3E.md) [superseded] 0.211; REVIEW ROW AB: CALIBRATED by the solved-level rule (R0 unemployment gap zero at 100 years after a permanent commodity rise); real appreciation per 1 of log commodity trend, the slower part\n' ...
      'au_pcib_rho = 0.944;   // REVIEW ROW AB: CALIBRATED, the speed of the slower part (a three-year half-life)\n']) 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW AB: au_pcib_* not assigned');
% ---- ROW AU2.G3 (2026-11-15, audit 2: research/model_build/programmes/close_out_2026-11-13/evidence/audit2/FINDINGS.md): THE MINING EXPECTATION'S TARGET SLOT NETS THE PUBLIC-ABSORPTION PART OF AU_S_BAR. The slot of pac_expectation_pac_mining (mining.m, BGP1 patch) holds the A$ commodity component the
% companion forecasts: AU_S_BAR(-1)/100 with the FEER part netted by +au_theta_feer*AU_FEER_L(-1) (row MF). Row GA then added -au_ga_on*100*au_ga_theta*AU_ABS_L to AU_S_BAR, a target driver the
% companion does not carry, so the slot kept it: R0 and HY mining followed 57 % of that part of the target (government consumption +1 % of GDP: mining target -1.19 %, R0 and HY -0.68 %). The slot now
% nets it the same way: AU_S_BAR(-1)/100 carries -au_ga_on*au_ga_theta*AU_ABS_L(-1), so the term to add is +au_ga_on*au_ga_theta*AU_ABS_L(-1). It reaches mining through the EC, as the FEER part does.
g3_old = '+au_theta_feer*AU_FEER_L(-1)))'; g3_new = '+au_theta_feer*AU_FEER_L(-1)+au_ga_on*au_ga_theta*AU_ABS_L(-1)))';
g3_at = strfind(txt, g3_old);
assert(numel(g3_at) == 1, 'apply_review_rows ROW AU2.G3: expected exactly one "%s" in the joint, found %d', g3_old, numel(g3_at));
g3_nl = find(txt(1:g3_at) == newline, 1, 'last'); if isempty(g3_nl), g3_nl = 0; end
assert(~isempty(regexp(txt(g3_nl+1:g3_at-1), '^\s*pac_expectation_pac_mining\s*=', 'once')), 'apply_review_rows ROW AU2.G3: the anchor is not on the pac_expectation_pac_mining line');
txt = strrep(txt, g3_old, g3_new);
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
% ---- ROW CO3 (programme CO, 2026-11-13, register §1.-1174; persistence only): business_inv.m now mints the companion's user-cost persistence at the live law's own
% au_rkb_ar_L1 (read from the previous compiled object, because that block runs before financial.m). This is the check that what it minted is still this joint's value.
% The block reports the value and its source on a line "au_rkb_ar_L1 is now <value> = the live law ..." (or "= rho_rKB_aux, PORTED" under AUSPAC_BIRK=ported). The check is an
% ERROR if the line is missing or from before this row (re-run the pilot, not PILOT_REUSE; AUSPAC_BIRK_NOCHECK=1 downgrades only that case to a warning), if the report and
% this build disagree on AUSPAC_BIRK=ported, or if the minted value differs from the joint's au_rkb_ar_L1 by 1e-6 or more.
brk_env = strcmp(getenv('AUSPAC_BIRK'), 'ported');
brk_j = regexp(txt, '(?m)^au_rkb_ar_L1\s*=\s*([-+0-9.eE]+)\s*;', 'tokens', 'once'); assert(~isempty(brk_j), 'apply_review_rows ROW CO3: au_rkb_ar_L1 assignment');
brk_f = fullfile(fileparts(mfilename('fullpath')), '..', 'blocks', 'business_inv_block_report.txt');
brk_r = ''; if isfile(brk_f), brk_r = fileread(brk_f); end
brk_m = regexp(brk_r, 'au_rkb_ar_L1 is now ([-+0-9.eE]+) = (the live law|rho_rKB_aux, PORTED)', 'tokens', 'once');
if isempty(brk_m)
    brk_msg = 'apply_review_rows ROW CO3: business_inv_block_report.txt carries no "au_rkb_ar_L1 is now <value> = ..." line from this row, so the companion user-cost persistence cannot be checked -- re-run the pilot (a full run of the business_inv block, not PILOT_REUSE)';
    if strcmp(getenv('AUSPAC_BIRK_NOCHECK'), '1'), fprintf('%s\n   WARNING only because AUSPAC_BIRK_NOCHECK=1\n', brk_msg); else, error('%s', brk_msg); end
else
    brk_rep = strncmp(brk_m{2}, 'rho_rKB_aux', 11);
    brk_lab = {'the live law', 'PORTED (AUSPAC_BIRK=ported)'}; brk_lab2 = {'unset', 'ported'};
    assert(brk_rep == brk_env, 'apply_review_rows ROW CO3: business_inv_block_report.txt says the block ran with %s but this build has AUSPAC_BIRK %s -- re-run the business_inv block under the same setting', brk_lab{brk_rep + 1}, brk_lab2{brk_env + 1});
    if ~brk_env
        assert(abs(str2double(brk_m{1}) - str2double(brk_j{1})) < 1e-6, 'apply_review_rows ROW CO3: business_inv.m minted the companion user-cost persistence at %s, this joint''s live au_rkb_ar_L1 is %s -- re-run the business_inv block (the first pilot on a new data vintage stops here; a second pilot after the model-object export follows)', brk_m{1}, brk_j{1});
        fprintf('apply_review_rows ROW CO3: companion user-cost persistence %s = the joint''s live au_rkb_ar_L1 %s\n', brk_m{1}, brk_j{1});
    else
        fprintf('apply_review_rows ROW CO3: AUSPAC_BIRK=ported in both the block and this build (companion persistence %s)\n', brk_m{1});
    end
end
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
% ROW MC11 (2026-11-30, register 1.-1227; review finding F11, the consumption leg). THE INFLATION EXPECTATION TERM READS THE LEG THE TARGET READS. pe_pi_gap forecasts the CHANGES of the target's
% inflation leg from the companion's states (kind dl); since row 4.1 that leg is expected inflation, AU_BS_PI_GAP + X_AU_PIWEDGE, but the term's OWN-STATE loading still read measured inflation
% AU_PI_GAP(-1). The own state is re-pointed at the same gated leg, a quarter earlier. The loading's value is unchanged: the companion's inflation law carries the belief law's own root
% (lambda_pi 0.2578, blocks/consumption_design2.mod). On history and on the no-shock path the wedge makes the two objects equal, so the residual's history and the baseline do not change.
% MCE replaces the term by its recursion and does not read this line; R0 and HY do. Tier D: evidence/F13_dev.out (ecbmc_review_fixes_2026-11-29).
mc11_old = 'h_pac_consumption_component3_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1)'; mc11_at = strfind(txt, mc11_old); assert(numel(mc11_at) == 1, 'apply_review_rows ROW MC11: the own-state loading occurs %d times', numel(mc11_at));
mc11_nl = find(txt(1:mc11_at) == newline, 1, 'last'); assert(~isempty(regexp(txt(mc11_nl+1:mc11_at-1), '^\s*pe_pi_gap\s*=', 'once')), 'apply_review_rows ROW MC11: the loading is not on the pe_pi_gap line');
txt = strrep(txt, mc11_old, 'h_pac_consumption_component3_var_AU_PI_GAP_lag_1*(au_cei_on*(AU_BS_PI_GAP(-1)+X_AU_PIWEDGE_L)+(1-au_cei_on)*AU_PI_GAP(-1))');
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
% ---- ROW CO8.E1 (research/model_build/programmes/close_out_2026-11-13/specs/CO8_SPEC.md; finding A6, review row 1.3 proper). The foreign owners'
% income read a fixed weight (au_phi_fo*au_wqn_m) times the A$ commodity price at the equilibrium real rate, the bulk wedge and the mining output
% gap, gross of tax. It now moves with the sector layer's mining surplus: the foreign share of AU_GOS_M net of company tax and royalties, booked
% on the objects and timing AU_REV_RES_GAP uses, so the foreign, government and resident claims on a mining surplus sum to it. Gap form
% (X_AU_OWNREF: the realised difference on history; the all-terms-off no-shock path on the projection; gate au_own_on): no residual, history or
% no-shock path moves. Reopens SP.H5R's equilibrium-rate owners' leg (R288/R289) under R435, carrying its LR3 eps_pibar_au NFA test.
aow = 'AU_INC_OUT_GAP =  au_phi_fo*au_wqn_m*(100*(AU_PCOM_AUD_EQ-au_pcom_aud_norm)+au_bw_on*100*AU_PBW_DEV+100*AU_QM_GAP)';
aoe = '-AU_NFA_GDP(-1)*au_chi_nfa_i*(au_i_ss+au_tp_ss)/100+res_AU_INC_OUT_GAP;';
arv = 'AU_REV_RES_GAP =  100*au_chi_cit_gos*(AU_GOS_M/AU_YEN-au_gosm_y0)+100*au_chi_roy_vn*(AU_VN_M(-1)/AU_YEN(-1)-au_vnm_y0);';
assert(numel(strfind(txt, [aow aoe])) == 1, 'apply_review_rows ROW CO8.E1: the AU_INC_OUT_GAP equation');
assert(numel(strfind(txt, arv)) == 1 && numel(strfind(txt, 'AU_GOS_M =  AU_VN_M - AU_COE_M;')) == 1, 'apply_review_rows ROW CO8.E1: the resource-revenue law or the mining surplus moved (the shares must book the same objects)');
txt = strrep(txt, [aow aoe], ['AU_INC_OUT_GAP =  AU_OWN_GAP+au_own_on*(AU_OWN_N-AU_OWN_GAP-X_AU_OWNREF)' aoe newline newline ...
      sprintf('\t[blockname='''',name=''AU_OWN_GAP'']') newline ...
      sprintf('\tAU_OWN_GAP =  au_phi_fo*au_wqn_m*(100*(AU_PCOM_AUD_EQ-au_pcom_aud_norm)+au_bw_on*100*AU_PBW_DEV+100*AU_QM_GAP);') newline newline ...
      sprintf('\t[blockname='''',name=''AU_OWN_N'']') newline ...
      sprintf('\tAU_OWN_N =  100*au_phi_fo*((1-au_chi_cit_gos)*AU_GOS_M/AU_YEN-au_chi_roy_vn*AU_VN_M(-1)/AU_YEN(-1));')]);
n0 = numel(txt); txt = regexprep(txt, '^var\n', ['var' newline sprintf('\tAU_OWN_GAP\n\tAU_OWN_N\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: AU_OWN_GAP / AU_OWN_N not declared');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_own_on\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_own_on not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_OWNREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_OWNREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_own_on = 1;   // ROW CO8.E1: the owners'' income on the nominal layer, gap form (auspac_baseline sets 0 for one no-shock pass)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_own_on not assigned');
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
% ---- ROW A1 (audit 2, register 1.-1178). The consumption target is FR-BDF's c* = a0 + PV(yH - ybar) + ybar + a1*(real-rate gap) (wp736 eq. 59-60;
% ECB-BASE eq. B.45 and ECB-MC's DE_HH_EDIR have the same form on potential output): the present value of the RATIO of real household disposable
% income to long-run output, plus that long-run output. The add-back is household potential AU_HH_YPOT, but the income ratio's legs are taken from the
% efficiency-labour trend AU_ELS_L (AU_WB_L, AU_PROP_H_REAL_GAP), so the target moved with (log AU_HH_YPOT - AU_ELS_L), capital per efficiency unit and
% the foreign-owned mining correction, on top of actual income. The ratio now subtracts AU_HYDEEP, that difference as a deviation from its reference
% path, so the ratio is to the object that is added back and the long-run target is actual income. Gap form (X_AU_HYREF: the realised term on history;
% the all-terms-off no-shock path on the projection; gate au_hy_on), so the host's target history, its estimates and the no-shock path do not move.
ahy = '+au_cty_on*(AU_YH_DIS_REP-X_AU_YHREF);'; assert(numel(strfind(txt, ahy)) == 1, 'apply_review_rows ROW A1: the income-ratio term');
ihy = strfind(txt, ahy); lhy = txt(find(txt(1:ihy) == newline, 1, 'last')+1:ihy); assert(startsWith(strtrim(lhy), 'AU_YH_RATIO ='), 'apply_review_rows ROW A1: the term is not on the AU_YH_RATIO line');
txt = strrep(txt, ahy, ['+au_cty_on*(AU_YH_DIS_REP-X_AU_YHREF-au_hy_on*AU_HYDEEP);' newline newline ...
      sprintf('\t[blockname='''',name=''AU_HYDEEP'']') newline sprintf('\tAU_HYDEEP =  log(AU_HH_YPOT)-AU_ELS_L-X_AU_HYREF;')]);
n0 = numel(txt); txt = regexprep(txt, '^var\n', ['var' newline sprintf('\tAU_HYDEEP\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: AU_HYDEEP not declared');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_hy_on\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_hy_on not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_HYREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_HYREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_hy_on = 1;   // ROW A1: the household income ratio is taken from household potential, the object the target adds back (FR-BDF form), gap form (auspac_baseline sets 0 for one no-shock pass)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_hy_on not assigned');
% ---- ROW TR (audit 2, finding F3; register 1.-1179). The budget pays the public share of a commodity windfall (company tax and royalties) out through
% its stabiliser, but the household transfer law netted the resource-driven part of the stabiliser out (AU_TAU_G_GAP - AU_TAU_G_RES, ported) and the
% consumption target carried an add-on instead (review row 1.4), which scales consumption by the gain over POTENTIAL OUTPUT: about 55 cents in the dollar,
% the rest of the booked payout reaching no account. EMMA and AUS-M return a public windfall through the budget's instrument, so through measured household
% income; the reference models' consumption targets carry measured income only. Transfers now read the WHOLE stabiliser and the target's add-on is held on
% its reference path. Gap form (X_AU_TGRREF, the resource-driven stabiliser, and X_AU_TGXREF, the add-on: the realised series on history, the all-terms-off
% no-shock path on the projection; gate au_trx_on), so history, the estimates and the no-shock path do not move.
atr = '(AU_TAU_G_GAP(-1)-AU_TAU_G_RES(-1))/au_tau_G_ss'; assert(numel(strfind(txt, atr)) == 2, 'apply_review_rows ROW TR: the netted stabiliser must occur twice (AU_TR_H_FISC and AU_TR_H_REAL_GAP)');
assert(~isempty(regexp(txt, 'AU_TR_H_FISC =  [^\n]*\(AU_TAU_G_GAP\(-1\)-AU_TAU_G_RES\(-1\)\)/au_tau_G_ss', 'once')) && ~isempty(regexp(txt, 'AU_TR_H_REAL_GAP =  [^\n]*\(AU_TAU_G_GAP\(-1\)-AU_TAU_G_RES\(-1\)\)/au_tau_G_ss', 'once')), 'apply_review_rows ROW TR: the netted stabiliser is not on the two transfer lines');
txt = strrep(txt, atr, '(AU_TAU_G_GAP(-1)-AU_TAU_G_RES(-1)+au_trx_on*(AU_TAU_G_RES(-1)-X_AU_TGRREF(-1)))/au_tau_G_ss');
atg = 'log(1+au_tg_res*(AU_VN_M(-1)/exp((AU_P_C_L(-1)+AU_P_STAR_L(-1)+AU_PADJ_C(-1))/100)-au_tg_rp0*AU_Q_M(-1))/AU_HH_YPOT(-1))';
assert(numel(strfind(txt, ['+au_c_tg*' atg])) == 1, 'apply_review_rows ROW TR: the target''s trading-gain term');
itg = strfind(txt, ['+au_c_tg*' atg]); ltg = txt(find(txt(1:itg) == newline, 1, 'last')+1:itg); assert(startsWith(strtrim(ltg), 'AU_HH_OCOR_L ='), 'apply_review_rows ROW TR: the term is not on the AU_HH_OCOR_L line');
txt = strrep(txt, ['+au_c_tg*' atg], '+au_c_tg*((1-au_trx_on)*AU_TGAIN+au_trx_on*X_AU_TGXREF)');
itg = strfind(txt, '+au_c_tg*((1-au_trx_on)*AU_TGAIN+au_trx_on*X_AU_TGXREF)'); etg = itg + find(txt(itg:end) == newline, 1) - 1;   % the newline that ends the AU_HH_OCOR_L line
txt = [txt(1:etg-1) newline newline sprintf('\t[blockname='''',name=''AU_TGAIN'']') newline sprintf('\tAU_TGAIN =  ') atg ';' txt(etg:end)];
n0 = numel(txt); txt = regexprep(txt, '^var\n', ['var' newline sprintf('\tAU_TGAIN\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: AU_TGAIN not declared');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_trx_on\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_trx_on not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_TGRREF\n\tX_AU_TGXREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_TGRREF / X_AU_TGXREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_trx_on = 1;   // ROW TR: household transfers read the whole budget stabiliser and the target''s trading-gain add-on is held on its reference path, gap form (auspac_baseline sets 0 for one no-shock pass)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_trx_on not assigned');
% ---- ROW C2 (audit 2, finding C2; register 1.-1179). The foreign owners' income (ROW CO8.E1) was paid on the mining surplus GROSS of depreciation. It is paid
% on the surplus net of depreciation: au_delta_k_m times the mining capital stock of the quarter before at the business-investment price (EMMA's and AUS-M's
% owners are paid out of income net of depreciation). Switch au_owd_on (0 restores the gross form). The owners' reference path is filled from this equation.
aod = '(1-au_chi_cit_gos)*AU_GOS_M/AU_YEN-au_chi_roy_vn*AU_VN_M(-1)/AU_YEN(-1));'; assert(numel(strfind(txt, aod)) == 1, 'apply_review_rows ROW C2: the owners'' income term');
iod = strfind(txt, aod); lod = txt(find(txt(1:iod) == newline, 1, 'last')+1:iod); assert(startsWith(strtrim(lod), 'AU_OWN_N ='), 'apply_review_rows ROW C2: the term is not on the AU_OWN_N line');
assert(~isempty(regexp(txt, '(?<![A-Za-z0-9_])au_delta_k_m\s*=\s*[-0-9.eE+]+\s*;', 'once')), 'apply_review_rows ROW C2: au_delta_k_m is not a numeric literal in the joint');
txt = strrep(txt, aod, '(1-au_chi_cit_gos)*(AU_GOS_M-au_owd_on*au_delta_k_m*exp(AU_KM_L(-1)+(AU_P_IB_L+AU_P_STAR_L+AU_PADJ_IB)/100))/AU_YEN-au_chi_roy_vn*AU_VN_M(-1)/AU_YEN(-1));');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_owd_on\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_owd_on not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_owd_on = 1;   // ROW C2: the foreign owners are paid on the mining surplus net of depreciation (0: gross, the form before the row)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_owd_on not assigned');
% ---- BATCH FI (register 1.-1181): two income flows the budget or the external account books and no private account paid or received.
fpl = regexp(txt, '\n\tAU_PROPN =  [^\n]*;', 'match'); assert(numel(fpl) == 1, 'apply_review_rows BATCH FI: the AU_PROPN line occurs %d times', numel(fpl));
fsr = 'AU_GOS_DIST/(AU_GOS_DIST+au_phi_fo*AU_GOS_M)';   % the resident owners' share of the distributable surplus
% ---- ROW CT. A change in company tax (au_w_bG_cit*AU_TAU_CIT_GAP of GDP in the budget) is paid by owners: resident owners out of household property
% income, in proportion to their share of the distributable surplus, and the foreign owners of mining out of their income, the rest. Before the row no
% account paid it, so a company-tax rise RAISED consumption through the budget's stabiliser. Gap form (X_AU_CITREF: the realised tax gap on history, the
% no-shock path on the projection; gate au_cti_on), so history, the estimates and the no-shock path do not move.
fct = 'au_cti_on*au_w_bG_cit*(AU_TAU_CIT_GAP-X_AU_CITREF)';
fpl = regexp(txt, '\n\tAU_PROPN =  [^\n]*;', 'match', 'once'); txt = strrep(txt, fpl, [fpl(1:end-1) ' - AU_YEN*' fct '*' fsr ';']);
fon = '-au_chi_roy_vn*AU_VN_M(-1)/AU_YEN(-1));'; assert(numel(strfind(txt, fon)) == 1, 'apply_review_rows ROW CT: the end of the owners'' income line');
ion = strfind(txt, fon); lon = txt(find(txt(1:ion) == newline, 1, 'last')+1:ion); assert(startsWith(strtrim(lon), 'AU_OWN_N ='), 'apply_review_rows ROW CT: the term is not on the AU_OWN_N line');
txt = strrep(txt, fon, [fon(1:end-1) '-100*' fct '*(1-' fsr ');']);
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_cti_on\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_cti_on not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_CITREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_CITREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_cti_on = 1;   // ROW CT: a change in company tax is paid by owners, residents out of property income and the foreign owners of mining out of theirs, gap form (0: paid by no account, the form before the row)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_cti_on not assigned');
% ---- ROW RY (register 1.-1182; the rest of review row 1.3, audit-2 finding F4's royalties part). Residents' share of the mining surplus reached
% household property income gross of royalties, which the budget books and pays to households through transfers: counted twice. The residents'
% share of the change in royalties comes out of the distributable share that sets the payout. Gap form (X_AU_RYREF: the realised royalty base on
% history, the no-shock path on the projection; gate au_ry_on), so history, the estimates and the no-shock path do not move.
rpo = '(AU_SH_DIST - au_sh_dist0)/au_sh_dist0'; assert(numel(strfind(txt, rpo)) == 1, 'apply_review_rows ROW RY: the payout term occurs %d times', numel(strfind(txt, rpo)));
irp = strfind(txt, rpo); lrp = txt(find(txt(1:irp) == newline, 1, 'last')+1:irp); assert(startsWith(strtrim(lrp), 'AU_PROPN ='), 'apply_review_rows ROW RY: the payout term is not on the AU_PROPN line');
txt = strrep(txt, rpo, '(AU_SH_DIST - au_ry_on*(1-au_phi_fo)*au_chi_roy_vn*(AU_VN_M(-1)/AU_YEN(-1)-X_AU_RYREF)*AU_YEN/AU_VA_DIST - au_sh_dist0)/au_sh_dist0');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_ry_on\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_ry_on not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_RYREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_RYREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_ry_on = 1;   // ROW RY: residents'' property income moves with their share of the mining surplus net of royalties, gap form (0: gross of royalties, the form before the row)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_ry_on not assigned');
% ---- ROW IHK (candidate, programme CO 2026-11-16 night). The dwelling-investment target is a flow target: after a period of low building nothing
% rebuilds the stock but depreciation. A stock term in the target, gap form (X_AU_KHREF: the realised log stock a quarter earlier on history, the
% no-shock path on the projection; gate au_ihk_on), so history, the estimates and the no-shock path do not move. au_ih_k CALIBRATED, not identified.
ikl = regexp(txt, '\n\tAU_IH_TARGET =  [^\n]*;', 'match'); assert(numel(ikl) == 1, 'apply_review_rows ROW IHK: the AU_IH_TARGET line occurs %d times', numel(ikl));
txt = strrep(txt, ikl{1}, [ikl{1}(1:end-1) '-au_ihk_on*au_ih_k*(log(AU_KH(-1))-AU_ELS_L(-1)-X_AU_KHREF);']);
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_ihk_on\n\tau_ih_k\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_ihk_on / au_ih_k not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_KHREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_KHREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_ihk_on = 1;   // ROW IHK: the dwelling-investment target carries the dwelling stock, gap form (0: a flow target, the form before the row)\n') ...
      sprintf('au_ih_k = 1.5;   // ROW IHK: CALIBRATED, the target''s loading on the log dwelling stock (the data''s point value about 1.5, not identified)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: the ROW IHK parameters not assigned');
% ---- ROW DW (register 1.-1182; audit-2 finding F5 = A2). The gross operating surplus of dwellings owned by persons reached no household account,
% while rent is inside the consumption the target explains; ABS 5206 Table 20 puts it at 13 % of gross disposable income. A fourth income leg,
% AU_DWH_REAL (dwelling value added at consumption prices over the property leg's real trend), weighted au_w_sav_d: the data's share over the last
% eight quarters, read here from the raw workbook. Gap form (X_AU_DWHREF, X_AU_YHDREF; gate au_dwi_on): history, the estimates and the no-shock
% path do not move. The leg enters DISPOSABLE income as a whole: its deviations are (1-s) x the three-leg disposable income (wages, transfers
% with the stabiliser's part, property income and the tax leg, all scaled alike) + s x the dwelling leg. A first form scaled the pre-tax aggregate
% only and left the stabiliser's add-back and the tax leg unscaled (audit 3, part D, finding 5; register 1.-1184).
dwf = fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'data', 'abs_rba', 'abs_5206_household_income.xlsx');
assert(isfile(dwf), 'apply_review_rows ROW DW: the household income account workbook is missing: %s', dwf);
dwc = readcell(dwf, 'Sheet', 'Data1'); dwid = string(dwc(10, :)); dwj = find(dwid == "A2303373F", 1); dwg = find(dwid == "A2302939L", 1);
assert(~isempty(dwj) && ~isempty(dwg), 'apply_review_rows ROW DW: A2303373F or A2302939L is not in Table 20');
dwa = dwc(11:end, dwj); dwb = dwc(11:end, dwg); dwn = cellfun(@(x) isnumeric(x) && isscalar(x), dwa) & cellfun(@(x) isnumeric(x) && isscalar(x), dwb);
dwr = cell2mat(dwa(dwn))./cell2mat(dwb(dwn)); dwr = dwr(isfinite(dwr)); assert(numel(dwr) >= 8, 'apply_review_rows ROW DW: fewer than eight quarters of the dwelling share');
dww = mean(dwr(end-7:end)); assert(dww > 0.05 && dww < 0.25, 'apply_review_rows ROW DW: the dwelling share %.4f is implausible', dww);
fprintf('apply_review_rows ROW DW: au_w_sav_d = %.6f (GOS of dwellings owned by persons over gross disposable income, ABS 5206 A2303373F / A2302939L SA, mean of the last eight quarters)\n', dww);
dwl = regexp(txt, '\n\tAU_YH_DIS_REP =  [^\n]*;', 'match'); assert(numel(dwl) == 1, 'apply_review_rows ROW DW: the AU_YH_DIS_REP line occurs %d times', numel(dwl)); dwl = dwl{1};
dwh = [newline sprintf('\t') 'AU_YH_DIS_REP =  ']; assert(startsWith(dwl, dwh), 'apply_review_rows ROW DW: the AU_YH_DIS_REP line has another head');
dwx = dwl(numel(dwh)+1:end-1); dws = 'au_dwi_on*au_w_sav_d/(au_w_sav_p+au_w_sav_l+au_w_sav_t+au_w_sav_d)';
txt = strrep(txt, dwl, [dwh dwx ' + ' dws '*((AU_DWH_REAL-X_AU_DWHREF)-(' dwx '-X_AU_YHDREF));' newline newline sprintf('\t[blockname='''',name=''AU_DWH_REAL'']') newline ...
      sprintf('\t') 'AU_DWH_REAL =  log(AU_VN_DW)-(AU_P_C_L+AU_P_STAR_L+AU_PADJ_C)/100-AU_NSTAR_L-AU_EFF_L-AU_LSUP_L+AU_NSUP_L;']);
sgl = regexp(txt, '\n\tAU_S_H_GAP =  [^\n]*;', 'match'); assert(numel(sgl) == 1, 'apply_review_rows ROW DW: the AU_S_H_GAP line occurs %d times', numel(sgl));
txt = strrep(txt, sgl{1}, [sgl{1}(1:end-1) '+au_dwi_on*au_w_sav_d*(AU_DWH_REAL-X_AU_DWHREF);']);
n0 = numel(txt); txt = regexprep(txt, '^var\n', ['var' newline sprintf('\tAU_DWH_REAL\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: AU_DWH_REAL not declared');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_dwi_on\n\tau_w_sav_d\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_dwi_on / au_w_sav_d not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_DWHREF\n\tX_AU_YHDREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: the ROW DW references not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_dwi_on = 1;   // ROW DW: household income counts the operating surplus of dwellings owned by persons, gap form (0: it reaches no account, the form before the row)\n') ...
      sprintf('au_w_sav_d = %.12g;   // ROW DW: CALIBRATED from data, GOS of dwellings owned by persons over gross disposable income (ABS 5206 A2303373F / A2302939L, SA, mean of the last eight quarters)\n', dww) 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: the ROW DW parameters not assigned');
% ---- ROW CW (programme A3, audit 3 finding 7; ruling R448). The consumption host's wage-and-transfer leg read the change of a gap whose TREND steps
% on a permanent labour-supply or efficiency shock, so consumption fell although no income fell. The leg now reads actual real labour-income growth
% less the trend growth of the no-shock path (FR-BDF 2026 eq. 35: growth less a smooth trend growth): the trend's own change is added back, less its
% reference. Gap form (X_AU_DELSREF = the lagged change of AU_ELS_L; gate au_cwg_on). AU_ELS_L reads only exogenous variables, so on every temporary
% shock the term is zero.
cwl = regexp(txt, '\n\tdiff\(log\(AU_HH_COR\)\) =  [^\n]*;', 'match'); assert(numel(cwl) == 1, 'apply_review_rows ROW CW: the AU_HH_COR host occurs %d times', numel(cwl)); cwl = cwl{1};
cwo = 'alpha_c_wb*diff(AU_WT_H_REAL_GAP(-1))'; assert(numel(strfind(cwl, cwo)) == 1, 'apply_review_rows ROW CW: the wage leg occurs %d times in the host', numel(strfind(cwl, cwo)));
txt = strrep(txt, cwl, strrep(cwl, cwo, 'alpha_c_wb*(diff(AU_WT_H_REAL_GAP(-1))+au_cwg_on*(diff(AU_ELS_L(-1))-X_AU_DELSREF))'));
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_cwg_on\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_cwg_on not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_DELSREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_DELSREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_cwg_on = 1;   // ROW CW: the consumption wage leg nets the trend step (0: the change of the gap, the form before the row)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_cwg_on not assigned');
% ---- ROW GK (programme A3, audit 3 finding 10; ruling R448). The government-consumption target cumulated non-market potential growth, of which
% au_kappa_qk_g is public-capital growth, while aggregate potential excludes public capital: public investment raised the government-consumption
% target and nothing else. The target's deviations now follow aggregate potential growth (FR-BDF, ECB-BASE: government consumption tied to long-run
% output): the wedge between the two growth rates is held on its reference path. Gap form (X_AU_GKREF; gate au_gk_on).
gkl = regexp(txt, '\n\tAU_QN_GC_TARGET =  [^\n]*;', 'match'); assert(numel(gkl) == 1, 'apply_review_rows ROW GK: the AU_QN_GC_TARGET line occurs %d times', numel(gkl)); gkl = gkl{1};
assert(contains(gkl, 'AU_YSTAR_NMK_G*au_chi_gnmk') && contains(gkl, 'diff(AU_YSTAR_L)*(1-au_chi_gnmk)'), 'apply_review_rows ROW GK: the target line is not the form the row was written for');
txt = strrep(txt, gkl, [gkl(1:end-1) '-au_gk_on*au_chi_gnmk*(AU_YSTAR_NMK_G-diff(AU_YSTAR_L)-X_AU_GKREF);']);
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_gk_on\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_gk_on not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_GKREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_GKREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_gk_on = 1;   // ROW GK: the government-consumption target follows aggregate potential in deviations (0: non-market potential, public capital included, the form before the row)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_gk_on not assigned');
% ---- ROW UIP (programme A3, audit 3 finding 11; ruling R448). R0's exchange-rate present value is a frozen literal minted on the reference's US
% rule, where the US gap was a fraction; the live rule reads it in percent (row RV2.2), so the literal's US leg priced a hundredth of the rule
% the model simulates. The missing part is added in gap form (X_AU_BSYUSREF = the lagged belief US gap; gate au_uipus_on); its loading is DERIVED
% from the live rule's coefficients. The forward regimes replace this equation, so they do not read the term.
upl = regexp(txt, '\n\tAU_PV_I_UIP =  [^\n]*;', 'match'); assert(numel(upl) == 1, 'apply_review_rows ROW UIP: the AU_PV_I_UIP law occurs %d times', numel(upl)); upl = upl{1};
assert(numel(strfind(upl, 'AU_BS_YHAT_US(-1)/100*0.058182156220')) == 1, 'apply_review_rows ROW UIP: the literal''s US-gap loading is not the one the split was derived from');   % ROW BV2 (set A): re-typed from BV_literals_A.json
bv_usl = regexp(txt, '\n\tAU_BS_YHAT_US =  ([^\n]*)\+res_bs_yhat_us;', 'tokens'); assert(numel(bv_usl) == 1, 'apply_review_rows ROW BV2: the belief US-gap law occurs %d times', numel(bv_usl));   % ROW BV2 (programme OB, register 1.-1238): the belief US-gap root is READ from its law; twelve sites typed 0.8954
bv_rs = strrep(strrep(bv_usl{1}{1}, 'AU_BS_YHAT_US(-1)*', ''), '*AU_BS_YHAT_US(-1)', ''); bv_root = str2double(bv_rs); bv_vr = regexp(fileread(fullfile(fileparts(fileparts(modpath)), 'blocks', 'belief_core_vals.inc')), '(?m)^bc_lambda_q_us_belief\s*=\s*([-+0-9.eE]+)\s*;', 'tokens', 'once');
assert(isfinite(bv_root) && bv_root > 0 && bv_root < 1 && ~isempty(bv_vr) && abs(str2double(bv_vr{1}) - bv_root) < 1e-12, 'apply_review_rows ROW BV2 (ROW UIP): the belief US-gap law %s is not an AR(1) in the generated root bc_lambda_q_us_belief', bv_usl{1}{1});
txt = strrep(txt, upl, [upl(1:end-1) '+au_uipus_on*au_uip_us_x*(AU_BS_YHAT_US(-1)-X_AU_BSYUSREF);']);
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_uipus_on\n\tau_uip_us_x\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_uipus_on / au_uip_us_x not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_BSYUSREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_BSYUSREF not declared');
bv_uipc_s = '0.294788007862'; bv_uipc = 0.08*(0.5*0.92*0.0131/((1-0.92*0.6529)*(1-0.92*bv_root)) + 0.5*(1/(1-0.92*bv_root)-1));   % ROW BV2: the reference rule leg of the literal US loading (0.5, 0.5 on the reference companion US block; bv_pv.m), re-derived on the root
assert(abs(bv_uipc - str2double(bv_uipc_s)) < 1e-11, 'apply_review_rows ROW BV2 (ROW UIP): the typed constant %s is not the reference-rule leg %.12f at the root %s', bv_uipc_s, bv_uipc, bv_rs);
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_uipus_on = 1;   // ROW UIP: the R0 exchange-rate present value prices the live US rule (0: the frozen literal alone)\n') sprintf('au_uip_us_x = -(0.08)*(au_alpha_i_us*(0.92*au_kappa_pi_us/((1-0.92*au_lambda_pi_us)*(1-0.92*%s)))+au_beta_i_us*(1/(1-0.92*%s)-1))+%s/100;   // ROW UIP: DERIVED, the live rule US leg per percent of gap less the part the literal carries\n', bv_rs, bv_rs, bv_uipc_s) 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_uipus_on / au_uip_us_x not assigned');
% ---- ROW IKN (programme A3, audit 3 finding 3; ruling R448). The business-investment target scaled on trend efficiency labour, which carries no
% capital; the references scale on output (FR-BDF wp736 eq. 63; ECB-BASE K* = s_K*Y/UC). The capital part of non-mining market potential (the CES
% term of AU_QN_NM_L on the non-mining stock, a quarter earlier) joins the scale at au_inv_kn (IMPOSED 1). Gap form (X_AU_KNMREF; gate au_inv_kn_on).
ikn = regexp(txt, '\n\tAU_IB_NM_O =  [^\n]*;', 'match'); assert(numel(ikn) == 1, 'apply_review_rows ROW IKN: the AU_IB_NM_O line occurs %d times', numel(ikn)); ikn = ikn{1};
assert(contains(ikn, 'au_binv_scale*AU_ELS_L(-1)'), 'apply_review_rows ROW IKN: the scale line is not the form the row was written for');
assert(contains(txt, 'au_ces_sigma/(au_ces_sigma-1)*log(1-au_ces_alpha+au_ces_alpha*exp((au_ces_sigma-1)/au_ces_sigma*(log(AU_KB_NM)-') && contains(txt, '-au_ces_kl0_nm)))'), 'apply_review_rows ROW IKN: AU_QN_NM_L no longer carries the CES term this row copies');
txt = strrep(txt, ikn, [ikn(1:end-1) '+au_inv_kn_on*au_inv_kn*(au_ces_sigma/(au_ces_sigma-1)*log(1-au_ces_alpha+au_ces_alpha*exp((au_ces_sigma-1)/au_ces_sigma*(log(AU_KB_NM(-1))-AU_ELS_L(-1)-au_ces_kl0_nm)))-X_AU_KNMREF);']);
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_inv_kn_on\n\tau_inv_kn\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_inv_kn_on / au_inv_kn not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_KNMREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_KNMREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_inv_kn_on = 1;   // ROW IKN: the business-investment scale carries the capital part of market potential, gap form (0: trend efficiency labour alone, the form before the row)\n') sprintf('au_inv_kn = 1;   // ROW IKN: IMPOSED, the references'' unit scale on output (the data''s free loading does not reject it)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_inv_kn_on / au_inv_kn not assigned');
% ---- ROW IQ (programme A3, audit 3 finding 2; ruling R448). Non-mining business capital had no stock term: the target was a flow target and the
% host's q pull is wired at zero (R242/R248). The gap AU_Q_GAP (the stock against the desired stock, the user cost inside it) enters the TARGET at
% au_binv_k (CALIBRATED: the data's point is 0.36, s.e. 0.46, not identified; at that point forward wall W2 and the consumption host of W3e fail, so the
% value is taken inside the window the walls admit, 0.75, by the rule of register 1.-1187). Gap form (X_AU_QREF: the realised gap a quarter earlier; gate au_inv_k_on).
iql = regexp(txt, '\n\tAU_IB_NM_TARGET =  [^\n]*;', 'match'); assert(numel(iql) == 1, 'apply_review_rows ROW IQ: the AU_IB_NM_TARGET line occurs %d times', numel(iql)); iql = iql{1};
iqk = regexp(txt, '(?m)^au_binv_kacc\s*=\s*([-+0-9.eE]+)\s*;', 'tokens', 'once'); assert(~isempty(iqk) && str2double(iqk{1}) == 0, 'apply_review_rows ROW IQ: au_binv_kacc is not zero -- the host q pull would double the stock term');
assert(numel(regexp(txt, '\n\tAU_Q_GAP =  AU_ELS_L-AU_RKB_GAP\*au_theta_kq/au_uc_k_ss-log\(AU_KB_NM\)-au_q_gap_launch;', 'match')) == 1, 'apply_review_rows ROW IQ: the AU_Q_GAP law is not the form the row was written for');
txt = strrep(txt, iql, [iql(1:end-1) '+au_inv_k_on*au_binv_k*(AU_Q_GAP(-1)-X_AU_QREF);']);
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_inv_k_on\n\tau_binv_k\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_inv_k_on / au_binv_k not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_QREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_QREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_inv_k_on = 1;   // ROW IQ: the business-investment target carries the q gap (the stock against the desired stock), gap form (0: a flow target, the form before the row)\n') sprintf('au_binv_k = 0.75;   // ROW IQ: CALIBRATED, the target''s loading on the q gap (the data''s point 0.36, s.e. 0.46: not identified; forward walls W2 and W3e fail at that point, the value is the walls'' window, register 1.-1187)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_inv_k_on / au_binv_k not assigned');
% ---- ROW IY (programme A3, audit 3 finding 1; ruling R448). The two investment companions read AU_YHAT_NM, a filter of demand GROWTH that forgets
% a level gap; they read the LEVEL market gap AU_YHAT_NM_DEM/au_w_qn_nm in its place (the hours companion's object since review row 3.1). Gap form on
% the difference of the two objects (X_AU_GNMREF: the realised difference a quarter earlier; gate au_inv_y_on). The expectation vectors are not re-minted.
iyb = regexp(txt, '\n\tAU_IB_NM_HAT =  [^\n]*;', 'match'); assert(numel(iyb) == 1, 'apply_review_rows ROW IY: the AU_IB_NM_HAT line occurs %d times', numel(iyb)); iyb = iyb{1};
assert(contains(iyb, '(1-rho_ib_aux_w)*(AU_YHAT_NM(-1)+AU_RKB_GAP(-1)*sigma_nm_w)'), 'apply_review_rows ROW IY: the business companion is not the form the row was written for');
txt = strrep(txt, iyb, [iyb(1:end-1) '+au_inv_y_on*(1-rho_ib_aux_w)*(AU_YHAT_NM_DEM(-1)/au_w_qn_nm-AU_YHAT_NM(-1)-X_AU_GNMREF);']);
% (the dwelling companion keeps the demand-growth state: with the level gap in it, dwelling investment after a permanent commodity rise loses its class sign in MCE; dev tier INVF1b, 2026-11-18)
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_inv_y_on\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_inv_y_on not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_GNMREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_GNMREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_inv_y_on = 1;   // ROW IY: the investment companions read the LEVEL market gap, gap form (0: the demand-growth filter AU_YHAT_NM, the form before the row)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_inv_y_on not assigned');
% ---- ROW FQ (audit 2 finding C1; register entry of the landing). The FEER's relative-supply term is measured against AU_QM_TREND, which is
% also mining capacity, so a mining-capacity step entered the equilibrium rate one for one. A gap-form term reads the step at au_feer_qm instead
% (X_AU_QMREF: AU_QM_TREND's own path, so the term is zero on history, on every no-shock path and on every arm that leaves mining capacity alone; gate au_feer_qm_on).
fql = regexp(txt, '\n\tAU_FEER_L =  [^\n]*;', 'match'); assert(numel(fql) == 1, 'apply_review_rows ROW FQ: the AU_FEER_L line occurs %d times', numel(fql)); fql = fql{1};
assert(endsWith(fql, '-(AU_ELS_L-AU_QM_TREND-AU_ELSQ_BAR));'), 'apply_review_rows ROW FQ: the FEER line is not the form the row was written for');
txt = strrep(txt, fql, [fql(1:end-2) '-au_feer_qm_on*(1-au_feer_qm)*(AU_QM_TREND-X_AU_QMREF));']);
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_feer_qm_on\n\tau_feer_qm\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_feer_qm_on / au_feer_qm not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_QMREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_QMREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_feer_qm_on = 1;   // ROW FQ: the FEER reads a mining-capacity step at au_feer_qm, gap form (0: at one, the form before the row)\n') sprintf('au_feer_qm = 0.186;   // ROW FQ: the FEER''s weight on a mining-capacity step (0: relative supply only; the resource-export effect runs through the trade balance and net foreign assets)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_feer_qm_on / au_feer_qm not assigned');
% ---- ROW HH3 (ruling R458, the principal 2026-11-20; the household framework review, tools/a3/apply_HH3L.py). The household account and three
% balance-sheet stocks as model objects; the consumption target reads the stocks (au_hh3_on) and disposable income is non-property income
% (au_hh_np), both in GAP FORM (references X_AU_HH*REF): history, the estimates and the no-shock path do not move.
% Stated limit: the account objects carry a zero history (deviation objects; their levels are not data-launched).
h3t = regexp(txt, '\n\tAU_HH_TARGET =  [^\n]*;', 'match'); assert(numel(h3t) == 1, 'apply_review_rows ROW HH3: the AU_HH_TARGET line occurs %d times', numel(h3t)); h3t = h3t{1};
assert(count(h3t, '+au_c_w*AU_WEALTH_GAP(-1)') == 1, 'apply_review_rows ROW HH3: the target''s wealth term is not the form the row was written for');
txt = strrep(txt, h3t, strrep(h3t, '+au_c_w*AU_WEALTH_GAP(-1)', '+au_c_w*AU_WEALTH_GAP(-1)+au_hh3_on*(au_hh_gn*(AU_HH_NLA(-1)-X_AU_HHNREF)+au_hh_gi*(AU_HH_IFA(-1)-X_AU_HHIREF)+au_hh_gh*(AU_HH_HA(-1)-X_AU_HHHREF)-au_c_w*(AU_WEALTH_GAP(-1)-X_AU_HHWREF))'));
h3d = regexp(txt, '\n\tAU_YH_DIS_REP =  [^\n]*;', 'match'); assert(numel(h3d) == 1, 'apply_review_rows ROW HH3: the AU_YH_DIS_REP line occurs %d times', numel(h3d)); h3d = h3d{1};
h3h = [newline sprintf('\t') 'AU_YH_DIS_REP =  ']; assert(startsWith(h3d, h3h) && count(h3d, 'X_AU_YHDREF') == 1, 'apply_review_rows ROW HH3: the AU_YH_DIS_REP line is not row DW''s form');
h3r = regexp(txt, '\n\t(\w+) =  [^\n]*[^\w]AU_YH_INC_AGG[^\w]', 'tokens'); h3r = cellfun(@(c) c{1}, h3r, 'UniformOutput', false);
assert(isequal(unique(h3r), {'AU_YH_DIS_REP'}), 'apply_review_rows ROW HH3: AU_YH_INC_AGG is read outside AU_YH_DIS_REP (the income switch was written for one reader): %s', strjoin(h3r, ', '));
h3x = h3d(numel(h3h)+1:end-1);
txt = strrep(txt, h3d, [h3h h3x ' + au_hh_np*((AU_HH_YNP-X_AU_HHYREF)-(' h3x '-X_AU_HHDREF));']);
h3w = regexp(txt, '\n\tAU_WEALTH_GAP =  [^\n]*;', 'match'); assert(numel(h3w) == 1, 'apply_review_rows ROW HH3: the AU_WEALTH_GAP line occurs %d times', numel(h3w));
for h3v = {'AU_WT_H_REAL_GAP', 'AU_TR_H_REAL_GAP', 'AU_PROP_H_REAL_GAP', 'AU_DWH_REAL', 'AU_I_DEP_GAP', 'AU_I_LH', 'AU_DLN_PH', 'AU_I_COE_GAP', 'AU_I10Y_GAP', 'AU_PQ', 'AU_PITAR_EFF', 'AU_ELS_L'}
    assert(~isempty(regexp(txt, ['\n\t' h3v{1} '\n'], 'once')), 'apply_review_rows ROW HH3: %s is not declared in the joint', h3v{1});
end
% ROW MC3 (2026-11-29, review of the code against ECB-MC, finding F03; register 1.-1222). THE THREE STOCK LAWS BELOW DILUTE BY THE GROWTH OF ACTUAL INCOME.
% Each stock is a ratio to nominal non-property income, and real income is exp(AU_ELS_L + AU_HH_YNP) (AU_HH_YNP is per efficiency unit), so the dilution term
% of each law carries (diff(AU_ELS_L) - au_g_y/100) beside the change of AU_HH_YNP: FRACTION, the /100 bridges au_g_y (PERCENT a quarter); the trend part is
% already in au_hh_g. [superseded 2026-11-29] the change of AU_HH_YNP alone: a step in efficiency, population or the NAIRU never diluted a stock. Tier D F03a
% (R0, T 200): no new long-run FAIL row, consumption at Q200 unchanged, NFA/GDP after a population step -1.34 -> -0.74. The inflation asymmetry (liquid
% assets nominal, the other two real; apply_HH3.py v2) is intended and kept. The history builder below carries the same term.
% ROW MC6 (the same review, finding F10 item 6). AU_HH_YNP's payable-tax leg reads au_dis_tax_np, row TX1's after-tax scale -0.70 (R229) re-derived on the
% TWO-way weights of this aggregate (labour, transfers): sf_k - (w_l/(w_l+w_t))*au_alpha_wth_payg. DERIVED, not estimated. [superseded 2026-11-29] au_dis_tax,
% derived for the three-way aggregate, which put the total loading at -0.738.
assert(~isempty(regexp(txt, '(?m)^au_g_y = [-+0-9.eE]+;', 'once')), 'apply_review_rows ROW MC3: au_g_y is not a literal assignment in the joint');
assert(isempty(regexp(txt, 'au_dis_tax_np', 'once')), 'apply_review_rows ROW MC6: au_dis_tax_np already exists in the joint');
mc6_p = @(n) str2double(regexp(txt, ['(?m)^' n ' = ([-+0-9.eE]+);'], 'tokens', 'once')); mc6_v = cellfun(mc6_p, {'au_w_sav_l', 'au_w_sav_t', 'au_w_sav_p', 'au_alpha_wth_payg', 'au_dis_tax'});
assert(all(isfinite(mc6_v)), 'apply_review_rows ROW MC6: a weight, au_alpha_wth_payg or au_dis_tax is not a literal in the joint');
mc6_sf = mc6_v(5) + mc6_v(1)/sum(mc6_v(1:3))*mc6_v(4); assert(abs(mc6_sf - (-0.70)) < 1e-9, 'apply_review_rows ROW MC6: au_dis_tax does not carry the after-tax scale -0.70 on the three-way weights (%.9f)', mc6_sf);
mc6_np = mc6_sf - mc6_v(1)/(mc6_v(1) + mc6_v(2))*mc6_v(4);
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_dis_tax_np\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW MC6: au_dis_tax_np not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_dis_tax_np = %.16g;   // ROW MC6 (register 1.-1222): DERIVED, the after-tax scale -0.70 less the two-way labour share %.6f x au_alpha_wth_payg\n', mc6_np, mc6_v(1)/(mc6_v(1) + mc6_v(2))) 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW MC6: au_dis_tax_np not assigned');
txt = strrep(txt, h3w{1}, [h3w{1} newline newline sprintf('\t[blockname='''',name=''AU_HH_YNP'']') newline sprintf('\t') 'AU_HH_YNP =  log((au_w_sav_l*exp(AU_WT_H_REAL_GAP)+au_w_sav_t*exp(AU_TR_H_REAL_GAP))/(au_w_sav_l+au_w_sav_t))+AU_TAU_PAYG_GAP*au_dis_tax_np;' ...
       newline newline sprintf('\t[blockname='''',name=''AU_HH_IFT'']') newline sprintf('\t') 'AU_HH_IFT =  au_hh_ssup*AU_WT_H_REAL_GAP+au_hh_simp*AU_PROP_H_REAL_GAP;' ...
       newline newline sprintf('\t[blockname='''',name=''AU_HH_RL'']') newline sprintf('\t') 'AU_HH_RL =  AU_HH_RL(-1)+au_hh_kl*(AU_I_LH-AU_HH_RL(-1));' ...
       newline newline sprintf('\t[blockname='''',name=''AU_HH_RD'']') newline sprintf('\t') 'AU_HH_RD =  AU_HH_RD(-1)+au_hh_kd*(AU_I_DEP_GAP+AU_PITAR_EFF-AU_HH_RD(-1));' ...
       newline newline sprintf('\t[blockname='''',name=''AU_HH_NLF'']') newline sprintf('\t') 'AU_HH_NLF =  AU_HH_YNP+au_hh_sdiv*AU_PROP_H_REAL_GAP+au_hh_sdw*AU_DWH_REAL+4*au_hh_dd*AU_HH_RD/100-4*au_hh_dl*AU_HH_RL/100-au_hh_sc*(log(AU_HH_COR)-AU_ELS_L)-au_hh_sih*(log(AU_IH)-AU_ELS_L)-au_hh_ssup*AU_WT_H_REAL_GAP;' ...
       newline newline sprintf('\t[blockname='''',name=''AU_HH_NLA'']') newline sprintf('\t') 'AU_HH_NLA =  AU_HH_NLA(-1)/(1+au_hh_g)-au_hh_nla0*(AU_HH_YNP-AU_HH_YNP(-1)+(diff(AU_ELS_L)-au_g_y/100)+diff(log(AU_PQ)))+AU_HH_NLF/4;' ...
       newline newline sprintf('\t[blockname='''',name=''AU_HH_IFA'']') newline sprintf('\t') 'AU_HH_IFA =  AU_HH_IFA(-1)/(1+au_hh_g)+au_hh_ifa0*(au_fw_ve*(AU_I_COE_GAP-AU_I_COE_GAP(-1))+au_fw_vb*(AU_I10Y_GAP-AU_I10Y_GAP(-1))-(AU_HH_YNP-AU_HH_YNP(-1))-(diff(AU_ELS_L)-au_g_y/100))+AU_HH_IFT/4;' ...
       newline newline sprintf('\t[blockname='''',name=''AU_HH_HA'']') newline sprintf('\t') 'AU_HH_HA =  AU_HH_HA(-1)*(1-au_hh_dep)/(1+au_hh_g)+au_hh_ha0*(AU_DLN_PH-(AU_HH_YNP-AU_HH_YNP(-1))-(diff(AU_ELS_L)-au_g_y/100))+au_hh_sih*(log(AU_IH)-AU_ELS_L)/4;']);
n0 = numel(txt); txt = regexprep(txt, '^var\n', ['var' newline sprintf('\tAU_HH_YNP\n\tAU_HH_IFT\n\tAU_HH_RL\n\tAU_HH_RD\n\tAU_HH_NLF\n\tAU_HH_NLA\n\tAU_HH_IFA\n\tAU_HH_HA\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: AU_HH_YNP / AU_HH_IFT / AU_HH_RL / AU_HH_RD / AU_HH_NLF / AU_HH_NLA / AU_HH_IFA / AU_HH_HA not declared');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_hh3_on\n\tau_hh_np\n\tau_hh_gn\n\tau_hh_gi\n\tau_hh_gh\n\tau_hh_sc\n\tau_hh_sih\n\tau_hh_sdiv\n\tau_hh_simp\n\tau_hh_sdw\n\tau_hh_ssup\n\tau_hh_dl\n\tau_hh_dd\n\tau_hh_kl\n\tau_hh_kd\n\tau_hh_nla0\n\tau_hh_ifa0\n\tau_hh_ha0\n\tau_hh_g\n\tau_hh_dep\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_hh3_on / au_hh_np / au_hh_gn / au_hh_gi / au_hh_gh / au_hh_sc / au_hh_sih / au_hh_sdiv / au_hh_simp / au_hh_sdw / au_hh_ssup / au_hh_dl / au_hh_dd / au_hh_kl / au_hh_kd / au_hh_nla0 / au_hh_ifa0 / au_hh_ha0 / au_hh_g / au_hh_dep not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_HHNREF\n\tX_AU_HHIREF\n\tX_AU_HHHREF\n\tX_AU_HHYREF\n\tX_AU_HHWREF\n\tX_AU_HHDREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_HHNREF / X_AU_HHIREF / X_AU_HHHREF / X_AU_HHYREF / X_AU_HHWREF / X_AU_HHDREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_hh3_on = 1;   // ROW HH3 (R458): 1 = the consumption target reads the three household stocks in place of the wealth gap, gap form (0: the form before the row)\n') sprintf('au_hh_np = 1;   // ROW HH3 (R458): 1 = disposable income is NON-PROPERTY income (property income and the dwelling surplus out), gap form (0: the form before the row)\n') sprintf('au_hh_gn = 0.0095;   // ROW HH3: propensity on liquid assets net of debt over annual income (CALIBRATED at the wealth sensitivity before the row; the RBA state-panel values fail wall W3e)\n') sprintf('au_hh_gi = 0.0095;   // ROW HH3: propensity on illiquid financial assets (CALIBRATED as au_hh_gn; the RBA state-panel 0.035 fails wall W3e)\n') sprintf('au_hh_gh = 0.0095;   // ROW HH3: propensity on housing (CALIBRATED as au_hh_gn; the RBA state-panel 0.024 fails wall W3e)\n') sprintf('au_hh_sc = 1.083;   // ROW HH3: consumption over non-property income (data share, latest eight quarters)\n') sprintf('au_hh_sih = 0.168;   // ROW HH3: household capital formation over non-property income (data share, ABS 5232 Table 33)\n') sprintf('au_hh_sdiv = 0.039;   // ROW HH3: dividends over non-property income (data share)\n') sprintf('au_hh_simp = 0.124;   // ROW HH3: imputed interest over non-property income (data share); accrues to illiquid assets\n') sprintf('au_hh_sdw = 0.171;   // ROW HH3: the dwelling surplus over non-property income (data share)\n') sprintf('au_hh_ssup = 0.10;   // ROW HH3: employer contributions to illiquid assets over labour income (CALIBRATED, the statutory rate)\n') sprintf('au_hh_dl = 2.501;   // ROW HH3: household liabilities over ANNUAL non-property income, 2026Q2 (ABS 5232 Table 35)\n') sprintf('au_hh_dd = 1.429;   // ROW HH3: currency and deposits over annual non-property income, 2026Q2\n') sprintf('au_hh_kl = 0.155;   // ROW HH3: ESTIMATED speed of the effective rate on liabilities toward the mortgage rate (s.e. 0.023; long run one imposed)\n') sprintf('au_hh_kd = 0.121;   // ROW HH3: ESTIMATED speed of the effective rate on deposits toward the deposit rate (s.e. 0.026, on the cash rate; long run one imposed)\n') sprintf('au_hh_nla0 = -1.072;   // ROW HH3: liquid assets net of debt over annual non-property income, 2026Q2\n') sprintf('au_hh_ifa0 = 5.006;   // ROW HH3: illiquid financial assets over annual non-property income, 2026Q2\n') sprintf('au_hh_ha0 = 8.654;   // ROW HH3: residential land and dwellings over annual non-property income, 2026Q2\n') sprintf('au_hh_g = 0.013;   // ROW HH3: trend nominal income growth a quarter (CALIBRATED, the 2000-2019 mean)\n') sprintf('au_hh_dep = 0.002;   // ROW HH3: depreciation of the housing stock a quarter (CALIBRATED)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_hh3_on / au_hh_np / au_hh_gn / au_hh_gi / au_hh_gh / au_hh_sc / au_hh_sih / au_hh_sdiv / au_hh_simp / au_hh_sdw / au_hh_ssup / au_hh_dl / au_hh_dd / au_hh_kl / au_hh_kd / au_hh_nla0 / au_hh_ifa0 / au_hh_ha0 / au_hh_g / au_hh_dep not assigned');
% ---- ROW CO7 (programme CO, register 1.-1174; the farm-harvest finding of 1.-1173). Farm output is a supply process, the farm export
% host ships a harvest with a lag (R414: impact au_xag_a, EC au_ecm_xag) and farm-held inventories are exogenous (R414), so the part of a
% harvest not yet shipped landed in residual MARKET output (-0.35 % at Q1 for a 10 % harvest; Check SEC S6 -0.82 per $ of farm VA). In
% the ABS data it sits in TOTAL inventories on impact -- 0.56 per $ (t 2.49), mostly NON-FARM (0.46; farm-held 0.10), which FS2 did not
% read (farm-held only). AU_S_AGS is that in-transit stock: farm output less the farm VA content of farm exports (au_ags_cx, Check IOA's
% alpha_xag), net of its reference ratio scaled by trend efficiency, drawn down at au_ags_d; its change AU_IV_AGS enters inventories.
% Farm exports do NOT read it (FS2: the stock term is wrong-signed). Gap form (X_AU_AGSREF: the realised ratio on history; the
% all-terms-off no-shock path on the projection; gate au_ags_on), so no history, estimate or no-shock path moves.
% ROW AF1.a (2026-11-14): cx_co7 is COMPUTED here, not typed. It is Check IOA's alpha_xag (xiA*ag_xag*basis_xag, auspac/aux/check_io_account.py account()) evaluated on the LAUNCH
% quarter of the history: the quarter auspac_baseline launches the simulation from, which io_account_probe.m writes as quarter 0 of its base arm (S6 holds the joint's au_ags_cx to it at
% 1e-6). The data are the demand legs and AU_Q_AG of dbase_updated.mat at its last observed quarter; the labour-tax rates tl are the au_tlsp_* assignments of the joint text being edited;
% the tax, farm-content and rent-share coefficients are data/io_bridge_coefficients.csv (the file Check IOA reads). [superseded] cx_co7 = 0.515450, typed from the dump's quarter 1,
% which moves with every landing (0.515560 on TXL1: the wall missed). d_co7: tools/co7_t0.py (evidence/co7_t0.txt).
assert(nargin >= 2 && ~isempty(root), 'apply_review_rows ROW AF1.a: root is required -- au_ags_cx is computed from data/dbase_updated.mat');
af_cf = readtable(fullfile(fileparts(root), 'data', 'io_bridge_coefficients.csv'), 'TextType', 'string');   % root is auspac/; the bridge is the repo-level data/ (as nmk_io_contents.m reads it)
af_v = @(k) af_cf.value(find(af_cf.coefficient == k, 1));
af_k = {'s_crent_val', 'tax_c', 'tax_cnr', 'tax_ibx', 'tax_ih', 'tax_g', 'tax_gi', 'tax_xoth', 'tax_xres', 'tax_xag', 'ag_c', 'ag_cnr', 'ag_ibx', 'ag_ih_io', 'ag_g', 'ag_gi_io', 'ag_xoth', 'ag_xres', 'ag_xag'};
for k = 1:numel(af_k), assert(nnz(af_cf.coefficient == af_k{k}) == 1 && isfinite(af_v(af_k{k})), 'apply_review_rows ROW AF1.a: %s is not exactly once in io_bridge_coefficients.csv', af_k{k}); end
af_s = af_v('s_crent_val'); af_rent = @(n) (af_v([n '_c']) - (1 - af_s)*af_v([n '_cnr']))/af_s;   % the rent leg, the bridge's own split (Check IOA's rent())
af_tn = {'cnr', 'crent', 'ibx', 'ih', 'gc', 'gi', 'x'}; af_t = zeros(1, numel(af_tn));
for k = 1:numel(af_tn)
    af_tk = regexp(txt, ['(?<![A-Za-z0-9_])au_tlsp_' af_tn{k} '\s*=\s*([-0-9.eE+]+)\s*;'], 'tokens');
    assert(numel(af_tk) == 1, 'apply_review_rows ROW AF1.a: au_tlsp_%s is not exactly one numeric assignment in the joint (found %d)', af_tn{k}, numel(af_tk));
    af_t(k) = str2double(af_tk{1}{1});
end
% the ten legs, in Check IOA's order: cnr crent ibnm ibm ih g gi xnr xres xag (tl: the TLS rate of each; ibnm and ibm share au_tlsp_ibx, xnr / xres / xag share au_tlsp_x)
af_tl = af_t([1 2 3 3 4 5 6 7 7 7]);
af_tx = [af_v('tax_cnr') af_rent('tax') af_v('tax_ibx') af_v('tax_ibx') af_v('tax_ih') af_v('tax_g') af_v('tax_gi') af_v('tax_xoth') af_v('tax_xres') af_v('tax_xag')];
af_ag = [af_v('ag_cnr') af_rent('ag') af_v('ag_ibx') af_v('ag_ibx') af_v('ag_ih_io') af_v('ag_g') af_v('ag_gi_io') af_v('ag_xoth') af_v('ag_xres') af_v('ag_xag')];
af_bas = (1 - af_tl)./(1 - af_tx);   % the bridge is per basic-price $, the components are purchasers'-price volumes
af_db = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
af_ib = 'AU_IB_NM'; if any(strcmp(af_db.name, 'AU_IB')), af_ib = 'AU_IB'; end   % mirrors check_io_account.legs(): AU_IB - AU_IB_M when AU_IB exists, else AU_IB_NM
af_n = {'AU_HH_COR', 'AU_C_RENT_K', 'AU_IB_M', af_ib, 'AU_IH', 'AU_G', 'AU_IG', 'AU_X_NR', 'AU_X_RES', 'AU_X_AG', 'AU_Q_AG'};
assert(all(ismember(af_n, af_db.name)), 'apply_review_rows ROW AF1.a: dbase_updated lacks a demand leg or AU_Q_AG');
af_H = zeros(af_db.nobs, numel(af_n)); for k = 1:numel(af_n), af_H(:, k) = af_db{af_n{k}}.data; end
af_r = find(all(isfinite(af_H), 2), 1, 'last'); assert(~isempty(af_r), 'apply_review_rows ROW AF1.a: no quarter of dbase_updated has every demand leg and AU_Q_AG');
af_h = af_H(af_r, :); af_ibnm = af_h(4); if strcmp(af_ib, 'AU_IB'), af_ibnm = af_h(4) - af_h(3); end
af_F = [af_h(1) - af_h(2), af_h(2), af_ibnm, af_h(3), af_h(5:10)];
cx_co7 = (af_h(11)/sum(af_ag.*af_bas.*af_F))*af_ag(end)*af_bas(end);   % xiA*ag_xag*basis_xag
assert(isfinite(cx_co7) && cx_co7 >= 0.45 && cx_co7 <= 0.60, 'apply_review_rows ROW AF1.a: the computed farm export content au_ags_cx = %g is outside the plausible [0.45, 0.60] (typed 0.515450 at CO7): read the launch-quarter legs before building', cx_co7);
fprintf('apply_review_rows ROW AF1.a: au_ags_cx = %.6f computed on the launch quarter %s of the history (Check IOA S6 holds the dump quarter 0 to it at 1e-6)\n', cx_co7, char(af_db.dates(af_r)));
d_co7 = 0.480509;   % d_co7: tools/co7_t0.py (evidence/co7_t0.txt)
aco7 = 'AU_IV_L =  AU_IV_STOCK*exp(AU_YSTAR_L)-AU_IV_STOCK(-1)*exp(AU_YSTAR_L(-1))+AU_BUF_M+AU_IV_FARM;';
assert(numel(strfind(txt, aco7)) == 1, 'apply_review_rows ROW CO7: the AU_IV_L equation');
txt = strrep(txt, aco7, ['AU_IV_L =  AU_IV_STOCK*exp(AU_YSTAR_L)-AU_IV_STOCK(-1)*exp(AU_YSTAR_L(-1))+AU_BUF_M+AU_IV_FARM+AU_IV_AGS;' newline newline ...
      sprintf('\t[blockname='''',name=''AU_S_AGS'']') newline sprintf('\tAU_S_AGS =  (1-au_ags_d)*AU_S_AGS(-1)+au_ags_on*(AU_Q_AG-au_ags_cx*AU_X_AG-exp(AU_ELS_L)*X_AU_AGSREF);') newline newline ...
      sprintf('\t[blockname='''',name=''AU_IV_AGS'']') newline sprintf('\tAU_IV_AGS =  AU_S_AGS-AU_S_AGS(-1);')]);
n0 = numel(txt); txt = regexprep(txt, '^var\n', ['var' newline sprintf('\tAU_S_AGS\n\tAU_IV_AGS\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: AU_S_AGS / AU_IV_AGS not declared');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_ags_on\n\tau_ags_d\n\tau_ags_cx\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_ags_* not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_AGSREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: X_AU_AGSREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_ags_on = 1;   // REVIEW ROW CO7: the unshipped harvest goes to an in-transit stock, gap form (auspac_baseline sets 0 for one no-shock pass)\n') ...
      sprintf('au_ags_d = %.16g;   // REVIEW ROW CO7: the stock''s draw-down speed, CALIBRATED at the diagonal-weight fit with omega = 1 imposed; weakly identified, 0.48 to 0.81 by procedure (tools/co7_t0.py)\n', d_co7) ...
      sprintf('au_ags_cx = %.16g;   // REVIEW ROW CO7: farm VA per $ of farm exports = Check IOA alpha_xag on the launch quarter, COMPUTED in this build (ROW AF1.a; asserted there, S6)\n', cx_co7) 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_ags_* not assigned');
% ---- ROW CO2 (programme CO, 2026-11-13, register §1.-1174; finding E7, variant (iii)). The consumption income expectation pe_yh forecasts the
% companion's income ratio y_t under the companion's AR(rho_yh_aux), but the host's target counts the LIVE leg AU_PV_YH (w*y(-1) + (1-w)*AU_YHP(-1), ROW 2.3), which
% is known a quarter ahead and whose permanent part is not expected to revert. In a sustained change of the ratio that left R0 consumption at
% 1 + h_y/a0 = 0.786 of the target's move where MCE gives 1. The correction is ROW 2.3's own decomposition (P is the household's estimate of permanent
% income, so E dP = 0 and the transitory part y - P is expected to be gone next quarter): pe* = d0*dPV + d1*w*(P(-1) - y(-1)), d0 and d1 the PAC weights of
% the shipped host (d0 = a0), less the shipped term h_y*y(-1); it is added INSIDE pe_yh's own equation, so the MCE builder (which drops au_c_tw_yh*pe_yh from
% the host and keeps the pe equation as reporting-only) never reads it, and HY (which keeps the host term) does. GAP form: AU_YHD = AU_YH_RATIO - X_AU_YHPREF
% (ROW 2.3's reference, already declared) is zero on history and on the no-shock path, as AU_YHP is. The four coefficients are COMPUTED here from this joint's own
% assignments and Dynare's hVectors (a white-noise state and its lag give h = (d0-d1, -d0)); their long-run sum cancels h_y exactly. AUSPAC_CYX=ported restores
% the shipped expectation (au_cyx_on = 0). auspac_baseline sets au_cyx_on = 0 for the reference pass, as for au_yp_on (the ratio is not a gap there).
if isempty(which('hVectors')), cx_pth = fullfile(fileparts(which('dynare')), 'pac-tools'); assert(isfolder(cx_pth), 'apply_review_rows ROW CO2: hVectors (Dynare pac-tools) is not on the path'); addpath(cx_pth); end
cx_v = @(nm) str2double(regexp(txt, ['(?m)^' nm '\s*=\s*([-+0-9.eE]+)\s*;'], 'tokens', 'once'));
cx_a0 = cx_v('au_ecm_pac_consumption'); cx_a1 = cx_v('au_hh_cor_pac_L1'); cx_hy = cx_v('h_pac_consumption_component4_var_AU_YH_RATIO_lag_1'); cx_rho = cx_v('rho_yh_aux'); cx_w = str2double(wyh{1});
cx_on1 = cx_v('au_yp_on'); assert(numel([cx_a0 cx_a1 cx_hy cx_rho cx_w cx_on1]) == 6 && all(isfinite([cx_a0 cx_a1 cx_hy cx_rho cx_w])) && cx_on1 == 1, 'apply_review_rows ROW CO2: the consumption host inputs, or au_yp_on == 1, are not in the joint');
cx_PJ = jsondecode(fileread(fullfile(fileparts(mfilename('fullpath')), '..', 'ported', 'model_object.json')));
cx_beta = cx_PJ.param(find(strcmp({cx_PJ.param.name}, 'beta_pac'), 1)).value;   % the host's discount factor (consumption.m asserts au_beta_discount_consumption equals it)
cx_chk = hVectors([cx_a0; cx_a1; cx_beta], cx_rho, 'var', 'dl', 1);
assert(abs(cx_chk - cx_hy) < 1e-10, 'apply_review_rows ROW CO2: hVectors gives %.12g for the shipped income expectation, the joint carries %.12g -- the weights are not the ones that minted the host', cx_chk, cx_hy);
cx_h = hVectors([cx_a0; cx_a1; cx_beta], [0 0; 1 0], 'var', 'dl', 2); cx_d0 = -cx_h(2); cx_d1 = cx_d0 - cx_h(1);
assert(abs(cx_d0 - cx_a0) < 1e-12, 'apply_review_rows ROW CO2: d0 %.12g is not the error-correction speed %.12g', cx_d0, cx_a0);
cx_y1 = cx_w*(cx_d0 - cx_d1) - cx_hy; cx_y2 = -cx_d0*cx_w; cx_p1 = cx_d0*(1 - cx_w) + cx_d1*cx_w; cx_p2 = -cx_d0*(1 - cx_w);
assert(abs((cx_y1 + cx_y2 + cx_p1 + cx_p2) + cx_hy) < 1e-12, 'apply_review_rows ROW CO2: the long-run property (sum of the correction + h_y = 0) failed');
fprintf('apply_review_rows ROW CO2: PAC weights d0 %.8f d1 %.8f; coefficients y1 %.8f y2 %.8f p1 %.8f p2 %.8f (patch_co2.py printed 0.03508066 -0.06835659 0.11060753 -0.05164341 at the record)\n', cx_d0, cx_d1, cx_y1, cx_y2, cx_p1, cx_p2);
cx_a = 'h_pac_consumption_component4_var_AU_PI_M_lag_1*AU_PI_M(-1);';
assert(numel(strfind(txt, cx_a)) == 1, 'apply_review_rows ROW CO2: the pe_yh equation end');
txt = strrep(txt, cx_a, ['h_pac_consumption_component4_var_AU_PI_M_lag_1*AU_PI_M(-1)' ...
      '+au_cyx_on*(au_cyx_y1*AU_YHD(-1)+au_cyx_y2*AU_YHD(-2)+au_cyx_p1*AU_YHP(-1)+au_cyx_p2*AU_YHP(-2));']);
cx_b = 'AU_YHP =  au_yp_rho*AU_YHP(-1)+(1-au_yp_rho)*(AU_YH_RATIO-X_AU_YHPREF);';
assert(numel(strfind(txt, cx_b)) == 1, 'apply_review_rows ROW CO2: the AU_YHP equation');
txt = strrep(txt, cx_b, [cx_b newline newline sprintf('\t[blockname='''',name=''AU_YHD'']') newline sprintf('\tAU_YHD =  AU_YH_RATIO-X_AU_YHPREF;')]);
n0 = numel(txt); txt = regexprep(txt, '^var\n', ['var' newline sprintf('\tAU_YHD\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: AU_YHD not declared');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_cyx_on\n\tau_cyx_y1\n\tau_cyx_y2\n\tau_cyx_p1\n\tau_cyx_p2\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_cyx_* not declared');
cx_on = double(~strcmp(getenv('AUSPAC_CYX'), 'ported'));
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf(['au_cyx_on = %d;   // ROW CO2 (programme CO): the income expectation forecasts the live income leg AU_PV_YH, gap form (AUSPAC_CYX=ported: 0; auspac_baseline sets 0 for one no-shock pass)\n' ...
      'au_cyx_y1 = %.16g;   // ROW CO2: coefficient on AU_YHD(-1), computed from this joint (w*(d0-d1) - h_y)\n' ...
      'au_cyx_y2 = %.16g;   // ROW CO2: coefficient on AU_YHD(-2), -d0*w\n' ...
      'au_cyx_p1 = %.16g;   // ROW CO2: coefficient on AU_YHP(-1), d0*(1-w) + d1*w\n' ...
      'au_cyx_p2 = %.16g;   // ROW CO2: coefficient on AU_YHP(-2), -d0*(1-w)\n'], cx_on, cx_y1, cx_y2, cx_p1, cx_p2) 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows: au_cyx_* not assigned');
% ---- ROW EM (2026-11-24, register §1.-1206, ruling R471): THE EMMA / AUS-M CLOSURE (research/model_build/programmes/exchange_rate_closure_2026-11-24,
% stages/S2N.md and S3E.md). The equilibrium real exchange rate was the model's only long-run clearing device and carried per-shock legs (rows GA, AB),
% because UIP is weak here (au_s_uip 0.0185) and the rule cannot deliver a permanent real-rate change (long-run inflation coefficient 1.019; the wage law
% anchors 0.72 on the target, a straight long-run trade-off of -0.234 %/q per pp). EMMA (Treasury) and AUS-M (Murphy) instead pin the real rate to the
% world rate and close external balance through wealth in consumption. TWO PARTS:
% (a) EMMA's backward exchange rate (references/emma/15.finblock.prg, dlog(rtwi) = 0.25*rnsp1y/100 + 0.75*d(rnsp1y)/100 + ...): AU_S_BAR gains AU_SEI_L, an
%     integral of the policy-rate spread over the world rate. It keeps moving until the rate is back at its neutral, and by the rule's long run that
%     closes the unemployment and inflation gaps on every permanent demand shock (EM1: TOT, WDR, GOV and the consumption target, no per-shock leg).
%     au_em_a 1.0 and au_em_b 3.0 are EMMA's coefficients in %/q units (CALIBRATED: EMMA's). A positive spread appreciates (AU_S_BAR + = depreciation).
% (b) AUS-M's wealth closure (private wealth VMZ nets foreign liabilities): the consumption target reads NFA's shortfall from its anchor, AU_NFD_L, at
%     au_c_nfa 0.0197 (2026-11-25, the principal: NFA enters ONE private-net-worth aggregate, AUS-M VMZ, at the household stocks' common loading
%     au_hh_gn 0.0095 rescaled from annual non-property income to GDP, x 2.076; CALIBRATED; [superseded] 0.20, a separate MPC of 0.10 on NFA, which
%     left slow NFA cycles that failed walls W2 and W3e at EML2 and EMB1). The visible /400 bridges % of QUARTERLY GDP to a fraction
%     of ANNUAL GDP. It REOPENS the closed kappa_nfa = 0 (register §5) under the principal's word of 2026-11-24 (programme SW, EM2). financial.m sets
%     au_theta_nfa to the accounting dilution 0.0118 in the same row.
% GAP form, as row GA: X_AU_SPREF and X_AU_NFREF are the same-quarter spread and the previous quarter's NFA gap on the all-terms-off no-shock path
% (auspac_baseline; gates au_em_on, au_nfw_on) and the realised values on history, so the three states are zero on history and on the no-shock path.
% The mining slot nets AU_SEI_L (row AU2.G3's doctrine: the companion does not forecast it). Rows GA and AB keep their code at zero weight.
for em_n = {'au_em_on', 'au_em_a', 'au_em_b', 'au_nfw_on', 'au_c_nfa', 'AU_SPR', 'AU_SEI_L', 'AU_NFD_L', 'X_AU_SPREF', 'X_AU_NFREF'}
    assert(isempty(regexp(txt, ['(?<![A-Za-z0-9_])' em_n{1} '(?![A-Za-z0-9_])'], 'once')), 'apply_review_rows ROW EM: the name %s already exists in the joint', em_n{1});
end
aem = '-100*au_pcib_theta*AU_PCIB_L;';
assert(numel(strfind(txt, aem)) == 1 && ~isempty(regexp(txt, 'AU_S_BAR =  [^\n]*-100\*au_pcib_theta\*AU_PCIB_L;', 'once')), 'apply_review_rows ROW EM: the AU_S_BAR equation');
txt = strrep(txt, aem, ['-100*au_pcib_theta*AU_PCIB_L+au_em_on*AU_SEI_L;' newline newline ...
      sprintf('\t[blockname='''',name=''AU_SPR'']') newline sprintf('\tAU_SPR =  AU_I_GAP-(AU_I_US-AU_IBAR_US)-X_AU_SPREF;') newline newline ...
      sprintf('\t[blockname='''',name=''AU_SEI_L'']') newline sprintf('\tAU_SEI_L =  AU_SEI_L(-1)-au_em_a*AU_SPR-au_em_b*(AU_SPR-AU_SPR(-1));') newline newline ...
      sprintf('\t[blockname='''',name=''AU_NFD_L'']') newline sprintf('\tAU_NFD_L =  AU_NFA_BAR(-1)-AU_NFA_GDP(-1)-X_AU_NFREF;')]);
aew = '+au_c_w*AU_WEALTH_GAP(-1)+au_hh3_on*';
assert(numel(strfind(txt, aew)) == 1 && ~isempty(regexp(txt, 'AU_HH_TARGET =  [^\n]*\+au_c_w\*AU_WEALTH_GAP\(-1\)\+au_hh3_on\*', 'once')), 'apply_review_rows ROW EM: the consumption target');
txt = strrep(txt, aew, '+au_c_w*AU_WEALTH_GAP(-1)-au_nfw_on*au_c_nfa*AU_NFD_L/400+au_hh3_on*');
aeg = '+au_ga_on*au_ga_theta*AU_ABS_L(-1)))';
aeg_at = strfind(txt, aeg); assert(numel(aeg_at) == 1, 'apply_review_rows ROW EM: expected exactly one "%s" (row AU2.G3) in the joint, found %d', aeg, numel(aeg_at));
aeg_nl = find(txt(1:aeg_at) == newline, 1, 'last'); if isempty(aeg_nl), aeg_nl = 0; end
assert(~isempty(regexp(txt(aeg_nl+1:aeg_at-1), '^\s*pac_expectation_pac_mining\s*=', 'once')), 'apply_review_rows ROW EM: the netting anchor is not on the pac_expectation_pac_mining line');
txt = strrep(txt, aeg, '+au_ga_on*au_ga_theta*AU_ABS_L(-1)-au_em_on*AU_SEI_L(-1)/100))');
n0 = numel(txt); txt = regexprep(txt, '^var\n', ['var' newline sprintf('\tAU_SPR\n\tAU_SEI_L\n\tAU_NFD_L\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW EM: the three states not declared');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_em_on\n\tau_em_a\n\tau_em_b\n\tau_nfw_on\n\tau_c_nfa\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW EM: au_em_*, au_nfw_on, au_c_nfa not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_SPREF\n\tX_AU_NFREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW EM: the references not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf(['au_em_on = 1;   // ROW EM (R471): the spread integral in the equilibrium real exchange rate, gap form (auspac_baseline sets 0 for one no-shock simulation)\n' ...
      'au_em_a = 1.0;   // ROW EM: CALIBRATED, EMMA''s 0.25 per annual point of spread a quarter, in %%/q units (%% of real rate per %%/q of spread)\n' ...
      'au_em_b = 3.0;   // ROW EM: CALIBRATED, EMMA''s 0.75 on the change of the spread, in %%/q units\n' ...
      'au_nfw_on = 1;   // ROW EM (R471): net foreign wealth in the consumption target, gap form (auspac_baseline sets 0 for one no-shock simulation)\n' ...
      'au_c_nfa = 0.0197;   // ROW EM (2026-11-25, the principal: NFA in ONE private-net-worth aggregate, AUS-M VMZ): the household stocks'' common loading au_hh_gn 0.0095 (per unit of annual non-property income) x nominal GDP / non-property income 2.076 (ABS 5206 / hh_account_q.csv, 2026Q2: 743.7 / 358.2 $bn); [superseded] 0.2 (a separate MPC of 0.10 on NFA). Stated limit: the household-financed part of NFA is also in AU_HH_NLA (no sector split of the foreign position)\n']) 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW EM: the parameters not assigned');
% ---- ROW EU (2026-11-25, register §1.-1208, ruling R475, the principal: "1. use 1.0; 2. real spread for a real exchange rate ...; 3. once 1, 2 done
% move onto landing"): THE EXCHANGE RATE's EXPECTATION IS EXPLICIT (programme SW, stages/S4.md sections 4 to 9). Row EM copied EMMA's backward equation,
% whose jump coefficient (3 quarters of spread) is a hard-coded expectation for EMMA's own rule, and whose level term read the REALISED policy rate. An
% integral returns to zero only when the cumulated sum of what it reads is zero, so a policy shock (the rule's residual) had to be repaid by an equal
% cumulated easing: after +100 bp the real rate was still 1.1 % appreciated at ten years and the price level 1.27 % lower for good (register §1.-1207).
% THREE PARTS, on top of row EM:
% (a) THE CLOSURE READS THE RULE's RATE. AU_I_SYS is the policy rule's own equation without its residual (written FROM the rule's line, so it follows the
%     rule); AU_SPR reads it at weight au_em_s = 1. For every shock that does not move the rule's residual AU_I_SYS and AU_I_GAP deviate alike.
% (b) THE HARD-CODED JUMP GOES: au_em_b = 0.
% (c) UIP WITH AN EXPLICIT EXPECTATION OF THE REAL RATE-GAP SPREAD, at 1.0 of the discounted (0.92) expected sum. The gap law keeps its ported nominal
%     leg (-au_s_uip*100*AU_PV_I_UIP); the increment enters in GAP FORM, so history, the gap law's estimate and the no-shock path are unchanged:
%         AU_RUX   = (au_ru_k - au_s_uip)*AU_PV_I_UIP - au_ru_k*AU_PV_PID,     au_ru_k = (1 - au_s_rho)/(1 - 0.92)/100   (DERIVED: 1.0 of the sum)
%         AU_S_GAP = ... - au_ru_on*100*(AU_RUX - X_AU_RUREF)
%     AU_PV_PID is the discounted expected inflation-gap differential, EX-ANTE (home less US, quarter t+j+1). R0: the belief layer's forecast, an
%     h-vector from the reference's belief companion by build_pv_var.m's own construction (0.08 * e'(I - 0.92*Phi)^-1 * Phi^2 on the lagged states;
%     scratch build of 2026-11-25, whose control reproduced the stored AU_PV_I_UIP literal to 12 digits; the same names and unit bridges as that
%     literal, AU_I_GAP(-1) for the rate state as row 2.1). MCE and HY: build_joint_mce replaces the law by the forward recursion on
%     AU_PI_GAP_TAR(+1) - AU_PI_US_GAP(+1) (the gap to the TARGET, the object AU_I_GAP is net of). Stated limit: the US inflation leg of the literal
%     is the reference's (the correction of row UIP for the live US rule is not made on it).
for eu_n = {'au_em_s', 'au_ru_on', 'au_ru_k', 'AU_I_SYS', 'AU_PV_PID', 'AU_RUX', 'X_AU_RUREF'}
    assert(isempty(regexp(txt, ['(?<![A-Za-z0-9_])' eu_n{1} '(?![A-Za-z0-9_])'], 'once')), 'apply_review_rows ROW EU: the name %s already exists in the joint', eu_n{1});
end
eu_rule = sprintf('\tAU_I_GAP =  au_taylor_rho*AU_I_GAP(-1)+au_taylor_pi_r*AU_PI_GAP_TAR(-1)+au_taylor_u_r*AU_U_GAP(-1)+res_AU_I_GAP;');
assert(numel(strfind(txt, eu_rule)) == 1, 'apply_review_rows ROW EU: the policy rule is not the line the shadow rate is written from');
eu_sys = strrep(strrep(eu_rule, 'AU_I_GAP', 'AU_I_SYS'), '+res_AU_I_SYS;', ';'); assert(~contains(eu_sys, 'res_'), 'apply_review_rows ROW EU: the shadow rate kept a residual');
% ROW BV2 (set A): eu_pid re-typed from BV_literals_A.json (bv_pv.m on the re-estimated core)
eu_pid = [sprintf('\tAU_PV_PID =  0.073457547277*AU_BS_G_GAP(-1)+0.068837591991*AU_BS_S_GAP(-1)/100-0.147432885487*AU_BS_S_GAP_LAG(-1)/100+0.677069191843*AU_BS_YHAT_NM(-1)') ...
          '+0.116667034863*AU_BS_QM_GAP(-1)+0.061120472813*AU_BS_YHAT_NMK_GAP(-1)+0.283852810419*AU_BS_YHAT_DW_GAP(-1)-0.024020841505*AU_I_GAP(-1)' ...
          '+0.011704244711*AU_BS_PI_GAP(-1)+0.412715573545*AU_BS_U_GAP(-1)/100+0.141257721704*AU_BS_YHAT_US(-1)/100-0.085398297156*AU_PI_US_GAP(-1)' ...
          '+0.001240739793*(AU_PI_M(-1)-au_pi_ss)+0.000643105508*100*AU_DPCOM(-1);'];
eu_a = sprintf('\tAU_SPR =  AU_I_GAP-(AU_I_US-AU_IBAR_US)-X_AU_SPREF;'); assert(numel(strfind(txt, eu_a)) == 1, 'apply_review_rows ROW EU: the spread of row EM');
txt = strrep(txt, eu_a, [sprintf('\tAU_SPR =  au_em_s*AU_I_SYS+(1-au_em_s)*AU_I_GAP-(AU_I_US-AU_IBAR_US)-X_AU_SPREF;') newline newline ...
      sprintf('\t[blockname='''',name=''AU_I_SYS'']') newline eu_sys newline newline ...
      sprintf('\t[blockname='''',name=''AU_PV_PID'']') newline eu_pid newline newline ...
      sprintf('\t[blockname='''',name=''AU_RUX'']') newline sprintf('\tAU_RUX =  (au_ru_k-au_s_uip)*AU_PV_I_UIP-au_ru_k*AU_PV_PID;')]);
eu_g = '+au_s_nfa*100*AU_NFA_BAR(-1)+res_AU_S_GAP;';
assert(numel(strfind(txt, eu_g)) == 1 && ~isempty(regexp(txt, 'AU_S_GAP =  [^\n]*-au_s_uip\*100\*AU_PV_I_UIP[^\n]*\+au_s_nfa\*100\*AU_NFA_BAR\(-1\)\+res_AU_S_GAP;', 'once')), 'apply_review_rows ROW EU: the gap law');
txt = strrep(txt, eu_g, '+au_s_nfa*100*AU_NFA_BAR(-1)-au_ru_on*100*(AU_RUX-X_AU_RUREF)+res_AU_S_GAP;');
eu_b = 'au_em_b = 3.0;'; assert(numel(strfind(txt, eu_b)) == 1, 'apply_review_rows ROW EU: au_em_b assignment');
txt = strrep(txt, eu_b, 'au_em_b = 0;   // ROW EU (R475): the hard-coded jump is replaced by the UIP expectation; [superseded] 3.0   //');
n0 = numel(txt); txt = regexprep(txt, '^var\n', ['var' newline sprintf('\tAU_I_SYS\n\tAU_PV_PID\n\tAU_RUX\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW EU: the three variables not declared');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_em_s\n\tau_ru_on\n\tau_ru_k\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW EU: the parameters not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_RUREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW EU: the reference not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf(['au_em_s = 1;   // ROW EU (R475): the closure reads the rule''s rate AU_I_SYS (0: the realised rate, row EM as landed)\n' ...
      'au_ru_on = 1;   // ROW EU (R475): the real-rate UIP increment, gap form (auspac_baseline sets 0 for one no-shock simulation)\n' ...
      'au_ru_k = (1-au_s_rho)/(1-0.92)/100;   // ROW EU (R475): DERIVED, the gap law''s UIP loading at 1.0 of the discounted (0.92) expected sum of the real rate-gap spread\n']) 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW EU: the parameters not assigned');
% ---- ROW UF (2026-11-26, programme SW stage S11, register §1.-1210, rulings R478-R482 PROVISIONAL; the principal: "implement the entire
% recommended workflow ... dont pause for review"): THE TWO-PART EXCHANGE-RATE CLOSURE (research/model_build/programmes/
% exchange_rate_closure_2026-11-24, stages S6-S11). Rows EM and EU closed the long run with an integral of the spread. An integral returns to
% zero only when the cumulated sum of what it reads is zero, so it pinned the PRICE LEVEL after every temporary shock (S6), which an inflation
% targeter does not do. Every constant-equilibrium form (FR-BDF, ECB-BASE, the gap law alone) fails the permanent shocks in every regime (S9).
% R0 HERE (the forward regimes in build_joint_mce ROW UF): FR-BDF's real exchange rate (wp736 eq. 105, FR-BDF 2026's t|t dating) around legs
% in the permanent drivers, the integral off:
% (a) AU_S_GAP = (1-au_frb_on)*[row EU's gap law] + au_frb_on*(au_fr_rho*AU_S_GAP(-1) - (1-au_fr_rho)*au_frs_on*(AU_PV_FRB - X_AU_FRBREF))
%     + AU_S_PREM: PARTIAL ADJUSTMENT at the gap law's estimated persistence au_s_rho toward 1.0 of the sum (row EU's real-UIP structure;
%     loading 1 with no adjustment failed forward walls W1 and W3e at chains UF3-UF6, stages/S11.md), GAP form (X_AU_FRBREF is
%     the sum's realised value on history and its no-shock path's own on the projection, auspac_baseline), so history and the no-shock path
%     carry no sum and the premium's history is AU_S_GAP - au_s_rho*AU_S_GAP(-1). AU_PV_FRB is the belief layer's expected real short-rate spread, DISCOUNTED at
%     0.92 (below), on THIS quarter's states (uf_t: tools/gen_uf_pv.m, a scratch build of the reference companion by build_pv_var.m's
%     construction with its three near-unit-root anchors removed; CONTROLS: the stored AU_PV_I_UIP and AU_PV_PID literals reproduced to 5e-13,
%     and stage S9's undiscounted row at beta = 1 to 6e-13, evidence/UF_r0_literals_controls.txt). [superseded] this read "Loading 1, no
%     partial adjustment (FR-BDF's form)": that is FR-BDF's own form, and the law now adjusts partially (au_fr_rho = au_s_rho, above; register §1.-1210).
%     AU_S_PREM = au_frb_on*au_sp_rho*AU_S_PREM(-1) + res_AU_S_GAP is the risk premium, AR(1), so a residual persists in the premium beside the
%     gap's own partial adjustment; au_sp_rho ESTIMATED on the premium's history (the root block). au_frb_on = 0 restores
%     row EU's law exactly (AU_S_PREM is then res_AU_S_GAP).
% (b) AU_S_BAR's legs, each zero on history and on the no-shock path, CALIBRATED on R0's OWN internal balance (S10 §6: legs copied from another
%     closure's endpoints missed by 0.10-0.15 and left a permanent residual): public absorption au_ga_theta (row GA's leg); the commodity
%     trend's slower part au_pcib_theta (row AB's; the ported direct part au_theta_rer_com and AU_S_BAR's history are untouched); NEW private
%     demand, AU_PDS = the consumption target's own shift (the target less the rest of its equation) net of X_AU_PDREF (the realised shift on
%     history, the residual's own projection on the no-shock path, auspac_baseline); NEW world demand, AU_FEERW_L = the FEER's world-demand
%     part on the FEER's own smoothing (zero on history by its law, financial.m ROW N4.2), which corrects FEER's world-demand response (one
%     coefficient cannot serve world demand and home supply, S10 §6).
% (c) THE INTEGRAL LEAKY: AU_SEI_L = au_em_lk*AU_SEI_L(-1) - ..., au_em_lk 0.98, on row EU's spread (the rule's rate, au_em_s 1). MEASURED NEED
%     (chains UF7, UF8, evidence/UF_diag_cons.txt): with fixed legs alone the level the economy needs drifts while mining capital and NFA
%     adjust; the policy rate parks (+0.004) and NFA falls at a near-constant rate for a hundred quarters, which failed forward wall W3e on
%     the consumption host. The leaky integral tracks that drift and leaks back to zero at balance, so the legs keep the long-run level and
%     the price level is not pinned (a pure integral pins it, stages/S6.md).
% (d) THE MINING SLOT nets the two new legs as it nets FEER, public absorption and the integral (rows MF, GA, EM).
uf_ga = 2.15959; uf_pcib = 0.185552; uf_pd = 1.06434; uf_wd = 0.100268;   % ROW UF: the legs, CALIBRATED on R0's own internal balance at Q1000, two points per leg (tools/uf_legs.sh, evidence/UF_legs1_chain.out; stages/S11.md §3)
% THE SUM IS DISCOUNTED at the model's UIP discount 0.92 (beta_uip, archive/au_pac.mod:1293; the 0.92 of the stored AU_PV_I_UIP and AU_PV_PID
% literals): SUM(t) = sum_{j>=0} 0.92^j E_t[(i - i*)(t+j) - (pi - pi*)(t+j+1)]. MEASURED NEED (chain UF3, evidence/UF3_pf_gates.txt): FR-BDF's
% UNDISCOUNTED sum, model-consistent in the forward regimes, failed forward walls W1 (the grown no-shock solve diverged) and W3e (the horizon
% witness moved 0.78): it accumulates any spread not exactly zero over the whole horizon (+76.6 at Q1 on the forward no-shock path). With
% the discount, R0's belief literal and build_joint_mce's recursion AU_PV_FRB = x + 0.92*AU_PV_FRB(+1) are the same object.
% ROW MC2 (2026-11-29, review finding F02; register 1.-1222): THE TWO US LOADINGS FOLLOW THE US RULE'S INFLATION COEFFICIENT (financial.m imposes au_alpha_i_us 1.5,
% the Taylor principle). Both were minted on the ported 0.5 (tools/gen_uf_pv.m); closed forms on the US block's own laws (beta 0.92, lambda = au_lambda_pi_us,
% kappa = au_kappa_pi_us, the belief US-gap root bv_root): AU_PI_US_GAP (lambda - 0.92*alpha)/(1 - 0.92*lambda); AU_BS_YHAT_US the stored loading plus
% -100*(alpha - 0.5)*0.92^2*kappa/((1-0.92*lambda)*(1-0.92*bv_root)) (the *100 puts a per-PERCENT loading on the /100 form; the live rule reads the gap in percent,
% row RV2.2). CONTROL: at alpha 0.5 the first formula reproduces the stored +0.483056704697 to 5e-13. NOT FIXED HERE: the stored US output-gap loading itself was
% minted on the reference's fraction-gap rule and prices about a hundredth of the live rule's output-gap leg (open, register 1.-1222).
mc2_p = @(n) str2double(regexp(txt, ['(?m)^' n '\s*=\s*([-+0-9.eE]+)\s*;'], 'tokens', 'once')); mc2_al = mc2_p('au_alpha_i_us'); mc2_lam = mc2_p('au_lambda_pi_us'); mc2_kap = mc2_p('au_kappa_pi_us');
assert(all(isfinite([mc2_al mc2_lam mc2_kap])), 'apply_review_rows ROW MC2: au_alpha_i_us, au_lambda_pi_us or au_kappa_pi_us is not a literal in the joint');
assert(abs(mc2_lam - 0.6529) < 1e-12 && abs(mc2_kap - 0.0131) < 1e-12, 'apply_review_rows ROW MC2: the US inflation law is not the one the stored loadings were minted on');
assert(isfinite(bv_root) && bv_root > 0 && bv_root < 1, 'apply_review_rows ROW MC2: the belief US-gap root (read at ROW UIP, ROW BV2) is not in (0, 1)');
assert(numel(strfind(txt, sprintf('\tAU_I_US =  AU_IBAR_US+AU_PI_US_GAP(-1)*au_alpha_i_us+AU_YHAT_US(-1)*au_beta_i_us+res_AU_I_US;'))) == 1, 'apply_review_rows ROW MC2: the US rule is not the form the loadings are derived on');
mc2_fpi = @(a) (mc2_lam - 0.92*a)/(1 - 0.92*mc2_lam); mc2_fy = @(a) -100*(a - 0.5)*0.92^2*mc2_kap/((1 - 0.92*mc2_lam)*(1 - 0.92*bv_root));
assert(abs(mc2_fpi(0.5) - 0.483056704697) < 5e-13, 'apply_review_rows ROW MC2: CONTROL failed, the closed form does not reproduce the stored loading at 0.5');
if ~strcmp(getenv('AUSPAC_MC2'), 'record'), assert(abs(mc2_al - 1.5) < 1e-12, 'apply_review_rows ROW MC2: au_alpha_i_us is %.4f, the block was to impose 1.5', mc2_al); end
% ROW MC9 (2026-11-30, register 1.-1226): THE US OUTPUT-GAP LOADING IS RE-DERIVED ON THE LIVE US LAWS. The stored -2.037272256055 was minted on the reference's US rule (0.5 on a FRACTION gap,
% archive/aux/build_pv_var.m) and priced a small part of the live rule's output-gap leg (au_beta_i_us on the gap in PERCENT, row RV2.2). Closed form per percent of the belief US gap y (root bv_root),
% on SUM's timing (this quarter's states; the current US rate is the explicit term): the rule's gap leg -0.92*beta/(1-0.92*bv_root), plus US inflation's response to the gap net of the rule's response
% to that inflation, kappa*(1-0.92^2*alpha)/((1-0.92*lambda)*(1-0.92*bv_root)); *100 puts it on the /100 form. Its alpha derivative is mc2_fy's (asserted). No standard shock moves the belief US gap,
% so the class panel does not change (Tier D, evidence/F12_dev.out); the history of the sum (X_AU_FRBREF) is rebuilt from this table, so the term stays zero on history.
mc9_be = mc2_p('au_beta_i_us'); assert(isfinite(mc9_be), 'apply_review_rows ROW MC9: au_beta_i_us is not a literal in the joint');
mc9_fy = 100*(-0.92*mc9_be/(1 - 0.92*bv_root) + mc2_kap*(1 - 0.92^2*mc2_al)/((1 - 0.92*mc2_lam)*(1 - 0.92*bv_root)));
mc9_f5 = 100*(-0.92*mc9_be/(1 - 0.92*bv_root) + mc2_kap*(1 - 0.92^2*0.5)/((1 - 0.92*mc2_lam)*(1 - 0.92*bv_root)));
mc9_y = 1; mc9_p = 0; mc9_i = 0; mc9_s = 0;   % CONTROL (2026-12-01, review finding 3: the earlier control compared the formula with itself): the discounted sum by brute force
for mc9_j = 0:4000, mc9_pn = mc2_lam*mc9_p + mc2_kap*mc9_y; mc9_s = mc9_s + 0.92^mc9_j*(mc9_pn - mc9_i); mc9_i = mc9_be*mc9_y + mc2_al*mc9_p; mc9_y = bv_root*mc9_y; mc9_p = mc9_pn; end
assert(abs(100*mc9_s - mc9_fy) < 1e-8, 'apply_review_rows ROW MC9: CONTROL failed, the closed form %.9f is not the brute-force discounted sum %.9f', mc9_fy, 100*mc9_s);
% ROW RV104 (RDP review 2026-12-02, comment 104; register 1.-1236): the twelve TYPED loadings below were minted (gen_uf_pv.m) on the belief-VAR laws pinned in
% aux/uf_belief_rows_pin.txt; nothing re-minted them if a law changed. ASSERTED here: the joint carries exactly those lines.
rv104_pin = regexp(fileread(fullfile(fileparts(fileparts(modpath)), 'aux', 'uf_belief_rows_pin.txt')), '(?m)^AU_BS_\w+ =  [^\n]*;$', 'match');
assert(numel(rv104_pin) == 10, 'apply_review_rows ROW RV104: the belief-row pin carries %d laws, expected 10', numel(rv104_pin));
for rv104_k = 1:numel(rv104_pin)
    assert(numel(strfind(txt, [sprintf('\t') rv104_pin{rv104_k}])) == 1, 'apply_review_rows ROW RV104: the belief law %s is not the one the AU_PV_FRB loadings were minted on -- re-mint them (gen_uf_pv.m) and re-cut aux/uf_belief_rows_pin.txt', strtok(rv104_pin{rv104_k}));
end
uf_t = { ...   % name, kind ('lev' | 'd100' = NAME/100 | 'pim' = (AU_PI_M-au_pi_ss) | 'x100' = 100*NAME), loading of SUM on THIS quarter's state (evidence/UF_r0_literals.txt, tools/gen_uf_pv.m)
    'AU_BS_G_GAP', 'lev', 2.157146122264; ...   % ROW BV2 (set A); [superseded] 2.094509348596
    'AU_BS_S_GAP', 'd100', -0.495036529377; ...   % ROW BV2 (set A); [superseded] -0.337781017609
    'AU_BS_S_GAP_LAG', 'd100', 1.060244291484; ...   % ROW BV2 (set A); [superseded] 1.211789400674
    'AU_BS_YHAT_NM', 'lev', 13.842492733874; ...   % ROW BV2 (set A); [superseded] 12.967013075982
    'AU_BS_QM_GAP', 'lev', -1.094668514647; ...   % ROW BV2 (set A); [superseded] -1.289191363060
    'AU_BS_YHAT_NMK_GAP', 'lev', -0.622630995297; ...   % ROW BV2 (set A); [superseded] -0.786599900937
    'AU_BS_YHAT_DW_GAP', 'lev', -2.338305717808; ...   % ROW BV2 (set A); [superseded] -3.593448582921
    'AU_I_GAP', 'lev', 6.219814409647; ...   % ROW BV2 (set A); [superseded] 6.240296825252
    'AU_BS_PI_GAP', 'lev', 0.147275730122; ...   % ROW BV2 (set A); [superseded] 0.012963261464
    'AU_BS_U_GAP', 'd100', -106.866125856184; ...   % ROW BV2 (set A); [superseded] -94.858752352689
    'AU_BS_YHAT_US', 'd100', mc9_fy; ...   % ROW MC9: on the live US laws and the belief root bv_root (ROW BV2; -115.088559310983 at the reference root 0.8954); [superseded] -17.792622685325 (ROW MC2: the stored -2.037272256055 + mc2_fy)
    'AU_PI_US_GAP', 'lev', mc2_fpi(mc2_al); ...   % ROW MC2: -1.820790720503 at 1.5; [superseded] +0.483056704697 at the ported 0.5
    'AU_PI_M', 'pim', -0.020991611061; ...   % ROW BV2 (set A); [superseded] -0.023992028999
    'AU_DPCOM', 'x100', -0.007626423966};   % ROW BV2 (set A); [superseded] -0.007332508113
uf_x = struct('lev', '%s', 'd100', '%s/100', 'pim', '(%s-au_pi_ss)', 'x100', '100*%s');   % the same transforms the root block applies to the histories
uf_s = '';
for uf_j = 1:size(uf_t, 1)
    uf_s = [uf_s sprintf('%+.12f*', uf_t{uf_j, 3}) sprintf(uf_x.(uf_t{uf_j, 2}), uf_t{uf_j, 1})]; %#ok<AGROW>
end
if startsWith(uf_s, '+'), uf_s = uf_s(2:end); end
for uf_n = {'au_frb_on', 'au_frs_on', 'au_fr_rho', 'au_em_lk', 'au_sp_rho', 'au_pd_on', 'au_pd_theta', 'au_wd_on', 'au_wd_theta', 'AU_S_PREM', 'AU_PV_FRB', 'AU_PDS', 'AU_FEERW_L', 'X_AU_PDREF', 'X_AU_FRBREF'}
    assert(isempty(regexp(txt, ['(?<![A-Za-z0-9_])' uf_n{1} '(?![A-Za-z0-9_])'], 'once')), 'apply_review_rows ROW UF: the name %s already exists in the joint', uf_n{1});
end
uf_g = regexp(txt, '(?m)^\tAU_S_GAP =  ([^\n]*)\+res_AU_S_GAP;$', 'tokens');
assert(numel(uf_g) == 1 && contains(uf_g{1}{1}, '-au_ru_on*100*(AU_RUX-X_AU_RUREF)'), 'apply_review_rows ROW UF: the gap law (row EU''s) is not the line this row wraps');
uf_old = sprintf('\tAU_S_GAP =  %s+res_AU_S_GAP;', uf_g{1}{1}); assert(numel(strfind(txt, uf_old)) == 1, 'apply_review_rows ROW UF: the gap law occurs more than once');
txt = strrep(txt, uf_old, [sprintf('\tAU_S_GAP =  (1-au_frb_on)*(%s)+au_frb_on*(au_fr_rho*AU_S_GAP(-1)-(1-au_fr_rho)*au_frs_on*(AU_PV_FRB-X_AU_FRBREF)-au_stc_on*au_s_tot*(AU_PCOM_L-AU_PCOM_BAR))+AU_S_PREM;', uf_g{1}{1}) newline newline ...
      sprintf('\t[blockname='''',name=''AU_PV_FRB'']') newline sprintf('\tAU_PV_FRB =  %s-(AU_I_US-AU_IBAR_US);', uf_s) newline newline ...
      sprintf('\t[blockname='''',name=''AU_S_PREM'']') newline sprintf('\tAU_S_PREM =  au_frb_on*au_sp_rho*AU_S_PREM(-1)+res_AU_S_GAP;')]);
uf_oc = regexp(txt, '(?m)^\tAU_HH_OCOR_L =  res_AU_HH_OCOR\+([^\n]*);$', 'tokens');
assert(numel(uf_oc) == 1 && ~contains(uf_oc{1}{1}, 'res_AU_HH_OCOR'), 'apply_review_rows ROW UF: the consumption target is not the line the private-demand leg reads');
uf_b = '-100*au_pcib_theta*AU_PCIB_L+au_em_on*AU_SEI_L;';
assert(numel(strfind(txt, uf_b)) == 1 && ~isempty(regexp(txt, 'AU_S_BAR =  [^\n]*-100\*au_pcib_theta\*AU_PCIB_L\+au_em_on\*AU_SEI_L;', 'once')), 'apply_review_rows ROW UF: the AU_S_BAR equation');
assert(~isempty(regexp(txt, 'AU_FEER_L =  au_rho_wdrcap\*AU_FEER_L\(-1\)\+\(1-au_rho_wdrcap\)\*\(AU_WDR_DD-AU_WDR_DD_BAR-', 'once')), 'apply_review_rows ROW UF: the FEER''s world-demand part is not AU_WDR_DD-AU_WDR_DD_BAR on its own smoothing');
txt = strrep(txt, uf_b, ['-100*au_pcib_theta*AU_PCIB_L+au_em_on*AU_SEI_L-au_pd_on*100*au_pd_theta*AU_PDS+au_wd_on*100*au_wd_theta*AU_FEERW_L;' newline newline ...
      sprintf('\t[blockname='''',name=''AU_PDS'']') newline sprintf('\tAU_PDS =  AU_HH_OCOR_L-(%s)-X_AU_PDREF;', uf_oc{1}{1}) newline newline ...
      sprintf('\t[blockname='''',name=''AU_FEERW_L'']') newline sprintf('\tAU_FEERW_L =  au_rho_wdrcap*AU_FEERW_L(-1)+(1-au_rho_wdrcap)*(AU_WDR_DD-AU_WDR_DD_BAR);')]);
uf_m = '-au_em_on*AU_SEI_L(-1)/100))';
uf_m_at = strfind(txt, uf_m); assert(numel(uf_m_at) == 1, 'apply_review_rows ROW UF: expected exactly one "%s" (row EM''s netting) in the joint, found %d', uf_m, numel(uf_m_at));
uf_m_nl = find(txt(1:uf_m_at) == newline, 1, 'last'); assert(~isempty(regexp(txt(uf_m_nl+1:uf_m_at-1), '^\s*pac_expectation_pac_mining\s*=', 'once')), 'apply_review_rows ROW UF: the netting anchor is not on the pac_expectation_pac_mining line');
txt = strrep(txt, uf_m, '-au_em_on*AU_SEI_L(-1)/100+au_pd_on*au_pd_theta*AU_PDS(-1)-au_wd_on*au_wd_theta*AU_FEERW_L(-1)))');
uf_lk = sprintf('\tAU_SEI_L =  AU_SEI_L(-1)-au_em_a*AU_SPR-au_em_b*(AU_SPR-AU_SPR(-1));');
assert(numel(strfind(txt, uf_lk)) == 1, 'apply_review_rows ROW UF: the integral''s line (rows EM, EU)');
txt = strrep(txt, uf_lk, sprintf('\tAU_SEI_L =  au_em_lk*AU_SEI_L(-1)-au_em_a*AU_SPR-au_em_b*(AU_SPR-AU_SPR(-1));'));
for uf_r = {            {'au_ga_theta = 0;', sprintf('au_ga_theta = %.6g;   // ROW UF (R479): CALIBRATED on R0''s own internal balance (stages/S11.md); [superseded] 0 (ROW EM)   //', uf_ga)}, ...
            {'au_pcib_theta = 0;', sprintf('au_pcib_theta = %.6g;   // ROW UF (R479): CALIBRATED on R0''s own internal balance (stages/S11.md); ROW OE3 (register 1.-1238): the long-run total with au_theta_rer_com, 0.3996, is not rejected by the levels regression of the real TWI on the real commodity price (0.404, NW s.e. 0.039; DOLS 0.424, NW t against the total +0.68; programme OB evidence/OE3_P.txt); the split between the two parts stays calibrated; [superseded] 0 (ROW EM)   //', uf_pcib)}}
    assert(numel(strfind(txt, uf_r{1}{1})) == 1, 'apply_review_rows ROW UF: the assignment "%s" occurs %d times', uf_r{1}{1}, numel(strfind(txt, uf_r{1}{1})));
    txt = strrep(txt, uf_r{1}{1}, uf_r{1}{2});
end
% ROW UF step 2 (R480 PROVISIONAL, stages/S11.md): THE HOUSEHOLD STOCKS' PROPENSITIES at the RBA state-panel values (register §1.-1194: row HH3
% set them aside on 2026-11-20 because they failed forward wall W3e, before R473 re-pointed W3e's control), the foreign-wealth loading with
% them (the 2026-11-25 one-aggregate ruling: au_c_nfa = au_hh_gn x 2.076). The lever on NFA's slow settling (stages/S10.md §3, §7). Kept only
% if the forward walls pass; 'hh3' restores HH3's calibration.
uf_w = 'hh3';   % R480 (2026-11-26, chain UF6): the RBA values FAILED W3e again, on three hosts (IB_NM, IH, PQ_NM rho 1.00000), as at row HH3
if strcmp(uf_w, 'rba')
    for uf_r = {{'au_hh_gn = 0.0095;', 'au_hh_gn = 0.035;   // ROW UF (R480): the RBA state-panel value (register §1.-1194); [superseded] 0.0095 (HH3)   //'}, ...
                {'au_hh_gi = 0.0095;', 'au_hh_gi = 0.035;   // ROW UF (R480): the RBA state-panel value (register §1.-1194); [superseded] 0.0095 (HH3)   //'}, ...
                {'au_hh_gh = 0.0095;', 'au_hh_gh = 0.024;   // ROW UF (R480): the RBA state-panel value (register §1.-1194); [superseded] 0.0095 (HH3)   //'}, ...
                {'au_c_nfa = 0.0197;', 'au_c_nfa = 0.07266;   // ROW UF (R480): au_hh_gn 0.035 x 2.076, the one-aggregate ruling of 2026-11-25; [superseded] 0.0197   //'}}
        assert(numel(strfind(txt, uf_r{1}{1})) == 1, 'apply_review_rows ROW UF: the assignment "%s" occurs %d times', uf_r{1}{1}, numel(strfind(txt, uf_r{1}{1})));
        txt = strrep(txt, uf_r{1}{1}, uf_r{1}{2});
    end
end
n0 = numel(txt); txt = regexprep(txt, '^var\n', ['var' newline sprintf('\tAU_S_PREM\n\tAU_PV_FRB\n\tAU_PDS\n\tAU_FEERW_L\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW UF: the four variables not declared');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_frb_on\n\tau_frs_on\n\tau_fr_rho\n\tau_em_lk\n\tau_sp_rho\n\tau_pd_on\n\tau_pd_theta\n\tau_wd_on\n\tau_wd_theta\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW UF: the parameters not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_PDREF\n\tX_AU_FRBREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW UF: the references not declared');
% ROW ST (2026-12-01, register 1.-1229; the principal: "add your recommendation of putting the comm price term back to the workflow"). THE COMMODITY-CYCLE LEG
%     OF THE GAP LAW, -au_s_tot*(AU_PCOM_L-AU_PCOM_BAR), sat only in row EU's branch, so row UF (au_frb_on 1) took it to zero weight without a ruling on it:
%     after a +10 % commodity price held eight quarters the real exchange rate appreciated 0.16 % at most (1.51 % before row UF). It is restored INSIDE row
%     UF's branch (the line above), at the ported value (au_s_tot = beta_s_tot x 100 x 100 = 3, the reference's closed value), under the switch au_stc_on.
%     The premium's history carries the leg (the root block), so the equation holds on history; au_sp_rho is re-estimated on that history. No standard
%     shock moves the commodity gap (Tier D evidence/F17a.out: 0 of 403 cells, R0 and MCE). The MCE generator's edit of this line is unchanged.
assert(numel(regexp(txt, '(?m)^au_s_tot\s*=\s*[-+0-9.eE]+\s*;')) == 1, 'apply_review_rows ROW ST: au_s_tot is not a literal assignment in the joint');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_stc_on\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW ST: au_stc_on not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_stc_on = 1;   // ROW ST: the commodity-cycle leg of the exchange-rate gap law inside row UF''s branch (0: off, as from row UF to batch MD)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW ST: au_stc_on not assigned');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_frb_on = 1;   // ROW UF (R478): 1 = FR-BDF''s real-spread sum (discounted at 0.92) on this quarter''s beliefs (0: row EU''s gap law)\n') ...
      sprintf('au_frs_on = 1;   // ROW UF (R478): the sum, GAP form (auspac_baseline sets 0 for one no-shock simulation)\n') ...
      'au_em_lk = 0.98;   // ROW UF (R478): CALIBRATED, the integral''s LEAK (half-life 34 quarters, inside W3e''s bar 0.99288); 1 = the pure integral of rows EM/EU' newline ...
      'au_fr_rho = au_s_rho;   // ROW UF (R478): PARTIAL ADJUSTMENT at the gap law''s PORTED persistence (the reference''s rho_s, financial_block_report.txt; native fit 0.866; label corrected by ROW OE3, register 1.-1238); MEASURED NEED: loading 1 with none failed forward walls W1 and W3e (chains UF3-UF6)' newline ...
      'au_sp_rho = __UF_SP_RHO__;   // ROW UF (R478): ESTIMATED, the risk premium''s AR(1) on its history (OLS through the origin; the root block)' newline ...
      sprintf('au_pd_on = 1;   // ROW UF (R479): the private-demand leg, gap form\n') ...
      sprintf('au_pd_theta = %.6g;   // ROW UF (R479): CALIBRATED on R0''s own internal balance (stages/S11.md), %% of real appreciation per 1 %% shift of the consumption target\n', uf_pd) ...
      sprintf('au_wd_on = 1;   // ROW UF (R479): the world-demand correction of the FEER leg\n') ...
      sprintf('au_wd_theta = %.6g;   // ROW UF (R479): CALIBRATED on R0''s own internal balance (stages/S11.md), %% of real depreciation per 1 %% of world demand, net of the FEER''s\n', uf_wd) 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW UF: the parameters not assigned');
% ---- ROW XN (programme XN, register §1.-1214; the principal 2026-11-27: "a3 then a2 then b1", and on A3's fix "Model fix";
% research/model_build/programmes/export_level_nfa_2026-11-27/FINDINGS.md). Three parts, each behind its own switch:
% (A3) THE THREE EXOGENOUS DEMAND LEVELS SCALE WITH EFFICIENCY AND LABOUR SUPPLY. AU_REST_DEM, AU_IB_AG and AU_IV_FARM are exogenous levels
%   auspac_baseline projects at the efficiency-labour trend; a LEVEL shift of AU_EFF_L or AU_LSUP_L left them on that path, so after a global
%   efficiency rise demand fell short (an unemployment gap of +0.003 pp with the exchange rate held) and the closure depreciated 0.09 %
%   (evidence/XA1.txt, XA2.txt: with the three scaled and no closure the global arm ends exactly neutral). Every read in the model is now
%   X*exp(AU_GSC), AU_GSC = au_gsc_on*(AU_EFF_L + AU_LSUP_L - X_AU_GSCREF), X_AU_GSCREF = the two exogenous' own sum (history here, projection
%   in auspac_baseline, set before innov0 as row FQ's reference): zero on history, on every no-shock path and on every arm that leaves
%   efficiency and labour supply alone. The NAIRU does not scale them (the baseline's own growth rule).
% (A2) THE WORLD-DEMAND LEG READS WORLD DEMAND NET OF HOME SUPPLY, the FEER's own argument (au_wdn_on). Row UF's leg read world demand alone and
%   depreciated 0.10 % on a global shock; with A3 the global arms then end exactly neutral and the home-supply arms' unemployment gap falls
%   from -0.0019 to -0.00005 pp, the world-demand and demand arms unchanged (evidence/XA3.txt). au_wd_theta (R479) is unchanged.
% (B1) FRB/US's NET-FOREIGN-ASSET TERM in AU_S_BAR: REMOVED with row LG (R489, the principal 2026-11-27: "stick to following ecb-base/ausm/emma.
%   Neutral is fixed"). On at 0.02 it failed wall W3e (chain XN3; strip XS1 with it off passes); it landed switched off at XNL1 and its code
%   went with row LG's build (register §1.-1215). The record of the term is FINDINGS.md and evidence/XB2.txt, XB3.txt, XN3_*, XS1_*.
for xn_n = {'au_gsc_on', 'au_wdn_on', 'au_nfx_on', 'au_nfx_k', 'AU_GSC', 'X_AU_GSCREF'}   % the two B1 names stay in the list: they must not come back unseen
    assert(isempty(regexp(txt, ['(?<![A-Za-z0-9_])' xn_n{1} '(?![A-Za-z0-9_])'], 'once')), 'apply_review_rows ROW XN: the name %s already exists in the joint', xn_n{1});
end
xn_m0 = regexp(txt, '(?m)^model;$', 'once'); xn_m1 = regexp(txt, '(?m)^end;$'); xn_m1 = xn_m1(end); assert(~isempty(xn_m0) && xn_m1 > xn_m0, 'apply_review_rows ROW XN: the model block');
xn_mod = txt(xn_m0:xn_m1-1);
for xn_v = {{'AU_REST_DEM', 2}, {'AU_IB_AG', 7}, {'AU_IV_FARM', 1}}
    xn_re = ['(?<![A-Za-z0-9_])' xn_v{1}{1} '(?![A-Za-z0-9_\(])'];   % the ( ESCAPED: MATLAB's engine matches nothing with a bare ( in this class (the XN1 pilot's abort)
    assert(numel(regexp(xn_mod, xn_re)) == xn_v{1}{2}, 'apply_review_rows ROW XN (A3): %s is read %d times in the model block, expected %d', xn_v{1}{1}, numel(regexp(xn_mod, xn_re)), xn_v{1}{2});
    xn_mod = regexprep(xn_mod, xn_re, [xn_v{1}{1} '*exp(AU_GSC)']);
end
txt = [txt(1:xn_m0-1) xn_mod txt(xn_m1:end)];
xn_f = regexp(txt, '(?m)^\tAU_FEER_L =  au_rho_wdrcap\*AU_FEER_L\(-1\)\+\(1-au_rho_wdrcap\)\*\(([^\n]*)\);$', 'tokens');
assert(numel(xn_f) == 1 && startsWith(xn_f{1}{1}, 'AU_WDR_DD-AU_WDR_DD_BAR-'), 'apply_review_rows ROW XN (A2): the FEER''s argument is not world demand net of home supply');
xn_w = sprintf('\tAU_FEERW_L =  au_rho_wdrcap*AU_FEERW_L(-1)+(1-au_rho_wdrcap)*(AU_WDR_DD-AU_WDR_DD_BAR);');
assert(numel(strfind(txt, xn_w)) == 1, 'apply_review_rows ROW XN (A2): row UF''s world-demand leg');
txt = strrep(txt, xn_w, sprintf('\tAU_FEERW_L =  au_rho_wdrcap*AU_FEERW_L(-1)+(1-au_rho_wdrcap)*((1-au_wdn_on)*(AU_WDR_DD-AU_WDR_DD_BAR)+au_wdn_on*(%s));', xn_f{1}{1}));
xn_e = regexp(txt, '(?m)^end;$'); xn_e = xn_e(end);
txt = [txt(1:xn_e-1) sprintf('\t[blockname='''',name=''AU_GSC'']\n\tAU_GSC =  au_gsc_on*(AU_EFF_L+AU_LSUP_L-X_AU_GSCREF);\n\n') txt(xn_e:end)];
n0 = numel(txt); txt = regexprep(txt, '^var\n', ['var' newline sprintf('\tAU_GSC\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW XN: AU_GSC not declared');
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_GSCREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW XN: X_AU_GSCREF not declared');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_gsc_on\n\tau_wdn_on\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW XN: the parameters not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_gsc_on = 1;   // ROW XN (A3): the exogenous demand levels scale with efficiency and labour supply (0: they stay on the baseline''s path)\n') ...
      sprintf('au_wdn_on = 1;   // ROW XN (A2): the world-demand leg reads world demand net of home supply, the FEER''s argument (0: world demand alone, row UF)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW XN: the parameters not assigned');
% ---- ROW LG (register §1.-1215; the principal 2026-11-28: "yes, step 1"). THE PUBLIC-ABSORPTION AND PRIVATE-DEMAND LEGS OF THE EQUILIBRIUM REAL
% EXCHANGE RATE ARE SWITCHED OFF in all three regimes (au_ga_on, au_pd_on: 1 -> 0). The two legs were CALIBRATED at row UF (R479) so that a
% PERMANENT shift of public or private demand returns unemployment to the NAIRU; no reference model carries such a term (FR-BDF, ECB-BASE,
% ECB-(RE)BASE, the RBA small model: research/comparators/closure_ecb_frbdf_2026-11-27/). MEASURED in the dev workspace (programme XN,
% evidence/XS3_*, XRD3_*, XR3.txt): forward walls W1, W2 and W3e all TRUE (the W3e witness invariant); R0 at Q1000 a standing unemployment gap
% of -0.037 pp after a permanent 1 %-of-GDP public-spending shift and -0.019 pp after a permanent 1 % private-demand shift (zero with the legs);
% commodity, world-demand and every temporary arm unchanged. The legs' equations, loadings and references stay built (switches, not deletions).
% Both legs are in gap form (zero on every no-shock path), so no constant moves.
for lg_n = {'au_ga_on', 'au_pd_on'}
    lg_re = ['(?m)^' lg_n{1} ' = 1;   //'];
    assert(numel(regexp(txt, lg_re)) == 1, 'apply_review_rows ROW LG: the assignment %s = 1 is not there exactly once', lg_n{1});
    txt = regexprep(txt, lg_re, [lg_n{1} ' = 0;   // ROW LG (register 1.-1215): OFF, the leg has no reference-model counterpart; [superseded] 1   //'], 'once');
end
assert(isempty(regexp(txt, 'au_nfx|AU_NFX', 'once')), 'apply_review_rows ROW LG: the FRB/US net-foreign-asset term (B1) is still in the joint');
% ---- ROW SD (register §1.-1220; the principal 2026-11-29: "implement candidate d", then, on the agent's Tier D read of the supply arms, "switch to b
% if it passes"). THE EQUILIBRIUM REAL EXCHANGE RATE IS THE COMMODITY TREND AND THE TRADE TERM, in all three regimes: FR-BDF's gap law (row UF)
% around an equilibrium with no world-demand leg and no integral. TWO parameters (row AB's slow second commodity part STAYS, au_pcib_rho 0.944:
% with it immediate, battery SDL1 (register 1.-1221) lost the class sign of inflation after a permanent commodity rise, D3 KILL, CPI -0.34 pp
% year-ended against a band of +0.01..+0.10 in all three regimes; Tier D SDD3 with it kept has the record's sign back):
%   au_wd_on      1 -> 0     : the world-demand correction of the trade term off.
%   au_em_a       1.0 -> 0   : the leaky integral of the spread gets no input (AU_SEI_L stays at zero).
% The trade (FEER) term STAYS (au_theta_feer, derived, row N4.2): without it (candidate d, Tier D SDD1) a permanent +1 % efficiency or population
% shift left GDP at +0.94 %, the output gap at -0.075 pp and the real wage at +1.20 % at Q200 in R0; with it (SDD2) those rows are inside tolerance.
% Switches, not deletions: the equations stay built. KNOWN COST, MEASURED in the dev workspace (evidence/XR5.txt, R0 at Q1000): a standing
% unemployment gap of +0.003 pp after commodity +10 %, +0.004 pp after world demand +1 %, -0.004 pp after home efficiency +1 %, -0.081 pp after a
% permanent public-spending shift of 1 % of GDP (a reported property, R491).
sd_set = {'au_wd_on', '1', 'OFF, the world-demand correction of the trade term'; 'au_em_a', '1\.0', 'ZERO, the integral gets no input'};
for sd_k = 1:size(sd_set, 1)
    sd_re = ['(?m)^' sd_set{sd_k, 1} ' = ' sd_set{sd_k, 2} ';   //'];
    assert(numel(regexp(txt, sd_re)) == 1, 'apply_review_rows ROW SD: the assignment of %s is not there exactly once', sd_set{sd_k, 1});
    txt = regexprep(txt, sd_re, [sd_set{sd_k, 1} ' = 0;   // ROW SD (register 1.-1220): ' sd_set{sd_k, 3} '; [superseded] ' strrep(sd_set{sd_k, 2}, '\', '') '   //'], 'once');
end
assert(numel(regexp(txt, '(?m)^au_(wd_on|em_a) = 0;   // ROW SD')) == 2, 'apply_review_rows ROW SD: the two assignments did not land');
% ---- ROWS MC1, MC4, MC5 (2026-11-29, register 1.-1222): three findings of the deep read of the code against ECB-MC's Appendix E, each Tier D tested
% (research/model_build/programmes/ecbmc_review_fixes_2026-11-29/; rows MC2, MC3 and MC6 sit with the equations they change, above).
% ROW MC1 (finding F01). THE MINING EXPECTATION SLOT NETS ROW AB'S SLOW COMMODITY PART. The slot forecasts the target the mining companion models,
% theta_ibm*(PCOM + S_GAP/100 - au_theta_rer_com*(PCOM_BAR - norm)); rows MF, AU2.G3, EM and UF net every later leg of AU_S_BAR from it, row AB's leg
% -100*au_pcib_theta*AU_PCIB_L was left in. AU_S_BAR(-1)/100 carries -au_pcib_theta*AU_PCIB_L(-1), so the term added is +au_pcib_theta*AU_PCIB_L(-1) (FRACTION,
% no bridge). MEASURED (R0, permanent +10 % commodity rise, Q400, evidence/F01_probe_*.out): mining investment settled at 0.666 of the cash-flow shift
% against a target of 0.600; with the term 0.602 against 0.603. The target and the error-correction term still read the whole commodity part.
mc1_old = '-au_wd_on*au_wd_theta*AU_FEERW_L(-1)))'; mc1_at = strfind(txt, mc1_old);
assert(numel(mc1_at) == 1, 'apply_review_rows ROW MC1: expected exactly one "%s" (row UF''s netting), found %d', mc1_old, numel(mc1_at));
mc1_nl = find(txt(1:mc1_at) == newline, 1, 'last'); assert(~isempty(regexp(txt(mc1_nl+1:mc1_at-1), '^\s*pac_expectation_pac_mining\s*=', 'once')), 'apply_review_rows ROW MC1: the netting anchor is not on the pac_expectation_pac_mining line');
assert(isempty(strfind(txt, 'au_pcib_theta*AU_PCIB_L(-1)')), 'apply_review_rows ROW MC1: the slot already nets the slow commodity part'); %#ok<STREMP>
txt = strrep(txt, mc1_old, '-au_wd_on*au_wd_theta*AU_FEERW_L(-1)+au_pcib_theta*AU_PCIB_L(-1)))');
% au_pcib_theta STAYS 0.185552 (row UF's value). Row AB's rule (the R0 unemployment gap zero over Q361-Q400 after a permanent +10 % commodity rise) would
% re-set it to 0.16923 on the netted model (tools/mc_theta_probe.m, evidence/MC_theta_probe1.out and 2), and light battery MCL1 ran with that value: forward wall
% W3e read FALSE there (its negative control did not fire, planted wedge 2.61e-3 under the floor 3e-3), and the strip with 0.185552 restored reads W3e TRUE
% (evidence/MC_w3e_strips.out, strip THETA). DISCLOSED: at 0.185552 the rule's gap is +0.006 pp, not zero (measured on Tier D's launch calibration).
assert(numel(regexp(txt, '(?m)^au_pcib_theta = 0\.185552;   //')) == 1, 'apply_review_rows ROW MC1: the au_pcib_theta assignment (row UF''s 0.185552) is not there exactly once');
% ROW MC4 (finding F04). THE DWELLING HOST'S POPULATION LEG READS POPULATION GROWTH LESS ITS TREND, au_g_pop/100 (PERCENT a quarter to FRACTION), the zero-mean
% form of the reference's leg (dln_pop_bar, archive/au_pac.mod:3333) and the convention AU_HD_GAP uses. [superseded 2026-11-29] raw diff(AU_POP_L): a constant
% push of 0.0035 a quarter outside the growth-neutrality sum (the host NLS has no constant). MEASURED (R0, T 400, evidence/F04_probe_*.out): dwelling
% investment over its target at Q400 +3.34 % -> +1.02 %. The loading au_ih_pop (1, ported) is unchanged. The no-shock path moves: the launch calibration is re-run.
mc4_re = '\+au_ih_pop\*diff\(AU_POP_L\)\+au_ih_dy\*diff\(log\(AU_YER\)\)';
assert(numel(regexp(txt, mc4_re)) == 1, 'apply_review_rows ROW MC4: the dwelling host''s population leg is not there exactly once');
assert(~isempty(regexp(txt, '(?m)^au_g_pop = [-+0-9.eE]+;', 'once')), 'apply_review_rows ROW MC4: au_g_pop is not a literal assignment in the joint');
txt = regexprep(txt, mc4_re, '+au_ih_pop*(diff(AU_POP_L)-au_g_pop/100)+au_ih_dy*diff(log(AU_YER))', 'once');
% ROW MC5 (finding F05). THE R0 EXPECTED-POLICY-RATE SUM AU_PV_I ON THIS QUARTER'S STATES. The ported literal (ladder row 3.1; archive/aux/build_pv_var.m) is
% h'z(t-1) + ibar(t-1) with h' = (1-k) e_i'(I - k*Phi)^-1 Phi, k = kappa_10 = 0.97: the sum from quarter t on, on LAST quarter's states, so the R0 ten-year yield
% did not move in the quarter of a policy-rate move (MCE and HY move at once; ECB-MC's long-rate expectation loads current states). The current-dated sum is an
% EXACT re-dating, no companion matrix needed: h0' = (1-k) e_i' + k h'. So AU_PV_I = 0.03*AU_I_GAP + 0.97*(the thirteen stored gap loadings on the states
% at t) + (AU_IBAR - au_iss_dom): the neutral-rate anchor keeps loading 1 (the closed +1 PV restriction), every unit bridge stands. AU_I_GAP reads lags only,
% so there is no new simultaneity with the rule. MEASURED (Tier D F05c/F05b): R0 ten-year impact +0.230 pp at Q1 (MCE +0.210 at Q1; the record peaked at Q2).
% The history is rebuilt on the same law in the root block below. NOT RE-DERIVED: business_inv.m's belief user-cost literal 0.0442 (checked within 10 % here).
mc5_k = 0.97; mc5_m = regexp(txt, '(?m)^\tAU_PV_I =  ([^\n]*);$', 'tokens'); assert(numel(mc5_m) == 1, 'apply_review_rows ROW MC5: expected exactly one AU_PV_I equation, found %d', numel(mc5_m));
mc5_rhs = mc5_m{1}{1}; mc5_ib = '+1.000000000000*(AU_IBAR(-1)-au_iss_dom)';
assert(~contains(mc5_rhs, '//') && ~contains(mc5_rhs, '(+'), 'apply_review_rows ROW MC5: the AU_PV_I line is not the plain backward literal');
assert(numel(strfind(mc5_rhs, mc5_ib)) == 1 && numel(strfind(mc5_rhs, '+0.190559647313*AU_I_GAP(-1)')) == 1 && numel(strfind(mc5_rhs, '(-1)')) == 14, 'apply_review_rows ROW MC5: the AU_PV_I literal is not the fourteen lagged states of ladder row 3.1 (after ROW 2.1)');   % ROW BV2 (set A): re-typed from BV_literals_A.json
mc5_gap = strrep(strrep(mc5_rhs, mc5_ib, ''), '(-1)', ''); mc5_old = sprintf('\tAU_PV_I =  %s;', mc5_rhs); assert(numel(strfind(txt, mc5_old)) == 1, 'apply_review_rows ROW MC5: the AU_PV_I line occurs more than once');
txt = strrep(txt, mc5_old, sprintf('\tAU_PV_I =  %.2f*AU_I_GAP+%.2f*(%s)+1.000000000000*(AU_IBAR-au_iss_dom);', 1 - mc5_k, mc5_k, mc5_gap));
assert(numel(regexp(txt, '(?m)^\tAU_I10Y_GAP =  AU_PV_I\+AU_TP_GAP\+res_AU_I10Y;$')) == 1, 'apply_review_rows ROW MC5: the AU_I10Y_GAP reader has moved');
mc5_w = (1 - mc5_k) + mc5_k*str2double(wk{1}); mc5_rf = str2double(tk{1})*(0.25 + 0.75*mc5_w);   % ROW 2.2's check on the re-dated weight
if ~strcmp(getenv('AUSPAC_RKBR'), 'record') && isempty(getenv('AUSPAC_RKBB'))
    assert(abs(mc5_rf - rkbb_ship) <= 0.10*rkbb_ship, 'apply_review_rows ROW MC5: the re-dated law''s reduced form is %.4f, business_inv.m ships %.4f (more than 10 %% apart): re-derive the literal', mc5_rf, rkbb_ship);
end
mc5_tm = regexp(mc5_gap, '([+-]?[0-9.]+)\*(100\*)?\(?(AU_[A-Z0-9_]+)(-au_pi_ss\))?(/100)?', 'tokens'); assert(numel(mc5_tm) == 13, 'apply_review_rows ROW MC5: parsed %d gap terms of AU_PV_I, expected 13', numel(mc5_tm));
% ---- ROWS MC12, MC13, MC14 (2026-11-30, register 1.-1228): three items of the deep read against ECB-MC's Appendix E, each Tier D tested (programme
%      research/model_build/programmes/ecbmc_review_fixes_2026-11-29: evidence/F11e.out, F15a.out, MDcombo.out, MDconst.out, MD_host_target_read.txt).
% ROW MC12 (finding F11, the business-investment leg). pe_ibhat's driver loading reads the driver its companion law reads since ROW IY: the LEVEL market gap
%      in gap form (zero on the reference pass), not AU_YHAT_NM, which cancels out of AU_IB_NM_HAT. The loading's VALUE is unchanged: a pilot re-mint returns
%      the same number (the block's companion does not know ROW IY), and the companion's gap law is the belief IS law (the pinning doctrine). R0 and HY.
% ROW MC13 (the hours analogue). pe_l_hat's driver loading reads the level market gap AU_L_HAT reads. Value unchanged. R0 and HY.
%      ROW MC13b (2026-12-01, register 1.-1232; review finding 1): the term is gated by au_inv_y_on, the switch auspac_baseline turns OFF on the reference pass that
%      fills X_AU_GNMREF. [superseded] it was gated by au_nlive, which stays on there, so the term was live on the reference pass against the reference's launch
%      value and the final no-shock path was not the path the references were filled from. (AU_L_HAT itself reads the level gap with no reference.)
mc12_law = '+au_inv_y_on*(1-rho_ib_aux_w)*(AU_YHAT_NM_DEM(-1)/au_w_qn_nm-AU_YHAT_NM(-1)-X_AU_GNMREF);';
assert(numel(strfind(txt, mc12_law)) == 1, 'apply_review_rows ROW MC12: the AU_IB_NM_HAT law is not ROW IY''s form');
assert(numel(strfind(txt, 'au_nlive*au_n_mkt_w*((AU_YHAT_NM_DEM-au_l_hat_rho*AU_YHAT_NM_DEM(-1))/au_w_qn_nm')) == 1, 'apply_review_rows ROW MC13: AU_L_HAT is not the level-gap form');
mc12_t = {'h_pac_binv_component2_var_AU_YHAT_NM_lag_1', 'pe_ibhat', 'au_inv_y_on', 'MC12'; 'h_pac_l_component2_var_AU_YHAT_NM_lag_1', 'pe_l_hat', 'au_inv_y_on', 'MC13'};
for mc12_k = 1:2
    mc12_old = [mc12_t{mc12_k, 1} '*AU_YHAT_NM(-1)']; mc12_at = strfind(txt, mc12_old);
    assert(numel(mc12_at) == 1, 'apply_review_rows ROW %s: the driver loading occurs %d times', mc12_t{mc12_k, 4}, numel(mc12_at));
    mc12_nl = find(txt(1:mc12_at) == newline, 1, 'last'); mc12_hd = strtrim(txt(mc12_nl+1:min(mc12_nl+12, numel(txt))));
    assert(strncmp(mc12_hd, [mc12_t{mc12_k, 2} ' ='], numel(mc12_t{mc12_k, 2}) + 2), 'apply_review_rows ROW %s: the loading is not on the %s line', mc12_t{mc12_k, 4}, mc12_t{mc12_k, 2});
    mc12_h = mc2_p(mc12_t{mc12_k, 1}); assert(isfinite(mc12_h) && mc12_h > 0 && mc12_h < 0.05, 'apply_review_rows ROW %s: the driver loading %.6f is not a small positive literal', mc12_t{mc12_k, 4}, mc12_h);
    txt = strrep(txt, mc12_old, [mc12_t{mc12_k, 1} '*(AU_YHAT_NM(-1)+' mc12_t{mc12_k, 3} '*(AU_YHAT_NM_DEM(-1)/au_w_qn_nm-AU_YHAT_NM(-1)-X_AU_GNMREF))']);
end
% ROW MC14 (the expectation constants). Each trending component's constant was minted on the HISTORICAL drift of its target (0.68 to 0.75 % a quarter)
%      while the model grows at au_g_y, so on the no-shock path the host stood above its target for good: consumption 0.93 %, dwelling investment 1.00 %,
%      non-mining business investment 3.27 % (R0, quarter 400; evidence/MD_host_target_read.txt). DERIVED: the constant that removes the minted-drift part of the gap (NOT every balanced-path term: -0.81 % stands for business investment, -0.10 % for dwellings, register 1.-1232), so the host grows at the
%      model's rate with a zero gap, (1 - own lags - own-growth loading - growth-neutrality loading)*au_g_y/100. Business investment counts au_ib_nm_pac_L2,
%      which sits on AU_DLN_IB1 outside the PAC polynomial. Deviations from the no-shock path do not move (Tier D MDconst: 0 of 208 cells).
mc14_g = mc2_p('au_g_y')/100; assert(isfinite(mc14_g) && mc14_g > 0.003 && mc14_g < 0.01, 'apply_review_rows ROW MC14: au_g_y is not a literal in the joint');
mc14_t = {'consumption', {'au_hh_cor_pac_L1'}; 'ih', {'au_ih_pac_L1'}; 'binv', {'au_ib_nm_pac_L1', 'au_ib_nm_pac_L2'}};
for mc14_k = 1:3
    mc14_n = ['h_pac_' mc14_t{mc14_k, 1} '_component1_constant']; mc14_c0 = mc2_p(mc14_n);
    mc14_w = 1 - sum(cellfun(mc2_p, mc14_t{mc14_k, 2})) - mc2_p(['h_pac_' mc14_t{mc14_k, 1} '_component1_var_AUX_DIFF_10_lag_1']) - mc2_p(['pac_' mc14_t{mc14_k, 1} '_component1_pac_growth_neutrality_correction']);
    mc14_c1 = mc14_w*mc14_g;
    assert(all(isfinite([mc14_c0 mc14_c1])) && mc14_c1 > 0.4*mc14_c0 && mc14_c1 < mc14_c0, 'apply_review_rows ROW MC14: %s %.6f -> %.6f is not a modest cut of a minted constant', mc14_n, mc14_c0, mc14_c1);
    mc14_ln = regexp(txt, ['(?m)^' mc14_n ' = [-+0-9.eE]+;'], 'match'); assert(numel(mc14_ln) == 1, 'apply_review_rows ROW MC14: %s is assigned %d times', mc14_n, numel(mc14_ln));
    txt = strrep(txt, mc14_ln{1}, sprintf('%s = %.15g;   // ROW MC14: DERIVED on model growth (minted %.15g on the historical drift)', mc14_n, mc14_c1, mc14_c0));
    fprintf('apply_review_rows ROW MC14: %s %.9f -> %.9f\n', mc14_n, mc14_c0, mc14_c1);
end
% ROW MC15 (2026-12-01, register 1.-1230; evidence/MD_mining_gap_read.txt, MDminA.out). THE MINING EXPECTATION SUPPLIES TREND GROWTH. Its constant was minted
%      to cancel the LEVELS its slot loads (commodity prices, the exchange rate), so the term is zero on the balanced path, while the host's growth-neutrality
%      loading leaves (1 - own lag - loading) of trend growth to it: the error correction made that up, 3.5 points of the 17.5 % by which mining investment
%      stood under its target at 100 years on the R0 no-shock path. DERIVED: the constant gains (1 - au_ib_m_pac_L1 - growth-neutrality loading)*au_g_y/100.
%      NOT changed: au_km_tgap_c, the history mean of target less capital (the other 14 points): on the capital law's balanced-path ratio it moved five class
%      signs and added two long-run failures (Tier D MDminB), so it is the principal's to rule on.
mc15_c0 = mc2_p('h_pac_mining_constant'); mc15_add = (1 - mc2_p('au_ib_m_pac_L1') - mc2_p('pac_mining_pac_growth_neutrality_correction'))*mc14_g;
assert(all(isfinite([mc15_c0 mc15_add])) && mc15_add > 0.001 && mc15_add < 0.005, 'apply_review_rows ROW MC15: the trend-growth share %.6f is not in (0.001, 0.005)', mc15_add);
mc15_ln = regexp(txt, '(?m)^h_pac_mining_constant = [-+0-9.eE]+;', 'match'); assert(numel(mc15_ln) == 1, 'apply_review_rows ROW MC15: h_pac_mining_constant is assigned %d times', numel(mc15_ln));
txt = strrep(txt, mc15_ln{1}, sprintf('h_pac_mining_constant = %.15g;   // ROW MC15: the minted %.15g plus the trend-growth share %.15g (DERIVED)', mc15_c0 + mc15_add, mc15_c0, mc15_add));
fprintf('apply_review_rows ROW MC15: h_pac_mining_constant %.9f -> %.9f\n', mc15_c0, mc15_c0 + mc15_add);
% ROW IHE (2026-12-01, register 1.-1234, ruling R498; research/comparators/cross_model_scope_2026-12-01, issue C; Tier D evidence/C1_dev.out). THE DWELLING
%     COMPANION READS EXPECTED INFLATION. AU_IH_HAT and the own-state loading of pe_ih_hat read REALISED inflation AU_PI_GAP(-1), while the dwelling real rates
%     (row DW1) read expected inflation; after a cost push the realised jump lowered a real rate nobody held and R0 dwellings ROSE (+0.13 % at Q4). Both reads
%     take row DW1's lagged deflator under its gate au_dwei_on. No coefficient changes. In MCE build_joint_mce turns the string into AU_PIE_DW(-1) (row DW2).
ihe_dw = '(au_dwei_on*(AU_BS_PI_GAP(-1)+X_AU_PIWEDGE_L)+(1-au_dwei_on)*AU_PI_GAP(-1))';
ihe_old = {'+AU_PI_GAP(-1)*au_ih_hat_pi+res_b_ihhat;', 'h_pac_ih_component2_var_AU_PI_GAP_lag_1*AU_PI_GAP(-1)'};
ihe_new = {['+' ihe_dw '*au_ih_hat_pi+res_b_ihhat;'], ['h_pac_ih_component2_var_AU_PI_GAP_lag_1*' ihe_dw]};
assert(numel(strfind(txt, ihe_dw)) == 2, 'apply_review_rows ROW IHE: row DW1''s lagged deflator occurs %d times, expected 2 (AU_UC_TREND, AU_DLN_PH)', numel(strfind(txt, ihe_dw)));
for ihe_k = 1:2
    assert(numel(strfind(txt, ihe_old{ihe_k})) == 1, 'apply_review_rows ROW IHE: anchor %d occurs %d times', ihe_k, numel(strfind(txt, ihe_old{ihe_k})));
    txt = strrep(txt, ihe_old{ihe_k}, ihe_new{ihe_k});
end
assert(numel(strfind(txt, ihe_dw)) == 4, 'apply_review_rows ROW IHE: the deflator is not in four equations after the row');
fprintf('apply_review_rows ROW IHE: AU_IH_HAT and pe_ih_hat read row DW1''s expected-inflation deflator (2 equations)\n');
% ROW IBR (2026-12-01, register 1.-1234, ruling R500; the same programme, issue E; evidence/E_terms.txt, E1_base.txt, E1_ref.txt). THE BUSINESS-INVESTMENT
%     EXPECTATION READS ITS TWO LEVEL STATES AGAINST THE NO-SHOCK PATH. pe_ibhat loads the LEVELS of the user-cost gap and of the companion AU_IB_NM_HAT, so it
%     forecasts their return to zero. On the no-shock path they do not return (the relative price of capital goods settles 3.6 points over its launch value
%     against a held residual: AU_RKB_GAP +0.086, the companion -1.86 % at Q400), so the term added +0.057 % a quarter to investment growth for ever and
%     investment stood 0.81 % over its own target. The two reads are taken less references (X_AU_RKBREF, X_AU_IBHREF: the two states a quarter earlier on the
%     all-terms-off no-shock path, auspac_baseline; ZERO on history, so the estimated term and the residual history are untouched; gate au_ibr_on, off on the
%     reference pass). The level of the user cost and the target are not changed: the relative price is real. Deviations from the no-shock path are unchanged.
ibr_old = {'h_pac_binv_component2_var_AU_RKB_GAP_lag_1*AU_RKB_GAP(-1)', 'h_pac_binv_component2_var_AU_IB_NM_HAT_lag_1*AU_IB_NM_HAT(-1)'};
ibr_new = {'h_pac_binv_component2_var_AU_RKB_GAP_lag_1*(AU_RKB_GAP(-1)-au_ibr_on*X_AU_RKBREF)', 'h_pac_binv_component2_var_AU_IB_NM_HAT_lag_1*(AU_IB_NM_HAT(-1)-au_ibr_on*X_AU_IBHREF)'};
for ibr_k = 1:2
    assert(numel(strfind(txt, ibr_old{ibr_k})) == 1, 'apply_review_rows ROW IBR: anchor %d occurs %d times', ibr_k, numel(strfind(txt, ibr_old{ibr_k})));
    txt = strrep(txt, ibr_old{ibr_k}, ibr_new{ibr_k});
end
n0 = numel(txt); txt = regexprep(txt, '^varexo\n', ['varexo' newline sprintf('\tX_AU_RKBREF\n\tX_AU_IBHREF\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW IBR: the references are not declared');
n0 = numel(txt); txt = regexprep(txt, '^parameters\n', ['parameters' newline sprintf('\tau_ibr_on\n')], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW IBR: au_ibr_on not declared');
n0 = numel(txt); txt = regexprep(txt, '^model;', [sprintf('au_ibr_on = 1;   // ROW IBR: pe_ibhat reads the user-cost gap and the companion less their no-shock-path references (0: the raw levels)\n') 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW IBR: au_ibr_on not assigned');
fprintf('apply_review_rows ROW IBR: pe_ibhat reads AU_RKB_GAP and AU_IB_NM_HAT less X_AU_RKBREF and X_AU_IBHREF (gate au_ibr_on)\n');
% ROW RV3 (RDP review 2026-12-02, comment 105, D3; register 1.-1236; research/audits_reviews/rdp_feedback_2026-12-02 RULINGS_MEMO D3, Tier D RVC105R/M).
%     THE REAL-REVALUED HOUSEHOLD STOCKS CARRY A DEVIATION OVER AT REAL TREND GROWTH. AU_HH_IFA (illiquid financial) and AU_HH_HA (housing) are revalued by
%     REAL price changes (yield changes and the real house-price change, each net of income growth) but were diluted at au_hh_g, trend NOMINAL income growth
%     (0.013 a quarter), so a deviation decayed at the nominal rate and a real shock's wealth effect faded too fast. The carry-over of the deviation from the
%     no-shock stock is now 1/(1+au_g_y/100): the term (1/(1+au_g_y/100) - 1/(1+au_hh_g))*(stock(-1) - its reference), the references row HH3's consumption
%     target already reads (X_AU_HHIREF, X_AU_HHHREF: the stock a quarter earlier on history, so the term is ZERO there; the reference pass's no-shock stock on
%     the projection). Gate au_hh3_on, which auspac_baseline turns OFF on that reference pass, so the references come from the laws before the row. The liquid
%     stock AU_HH_NLA is nominal and keeps the nominal dilution. [superseded: the deviation decayed at 1/(1+au_hh_g)]
rv3_old = {'+AU_HH_IFT/4;', '+au_hh_sih*(log(AU_IH)-AU_ELS_L)/4;'};
rv3_new = {'+AU_HH_IFT/4+au_hh3_on*(1/(1+au_g_y/100)-1/(1+au_hh_g))*(AU_HH_IFA(-1)-X_AU_HHIREF);', ...
           '+au_hh_sih*(log(AU_IH)-AU_ELS_L)/4+au_hh3_on*(1-au_hh_dep)*(1/(1+au_g_y/100)-1/(1+au_hh_g))*(AU_HH_HA(-1)-X_AU_HHHREF);'};
assert(~isempty(regexp(txt, 'AU_HH_IFA =  AU_HH_IFA\(-1\)/\(1\+au_hh_g\)[^\n]*\+AU_HH_IFT/4;', 'once')) && ~isempty(regexp(txt, 'AU_HH_HA =  AU_HH_HA\(-1\)\*\(1-au_hh_dep\)/\(1\+au_hh_g\)[^\n]*/4;', 'once')), 'apply_review_rows ROW RV3: the two stock laws are not row HH''s form');
for rv3_k = 1:2
    assert(numel(strfind(txt, rv3_old{rv3_k})) == 1, 'apply_review_rows ROW RV3: anchor %d occurs %d times', rv3_k, numel(strfind(txt, rv3_old{rv3_k})));
    txt = strrep(txt, rv3_old{rv3_k}, rv3_new{rv3_k});
end
fprintf('apply_review_rows ROW RV3: AU_HH_IFA and AU_HH_HA carry a deviation over at real trend growth (gap form, gate au_hh3_on)\n');
% ROW RV4 (RDP review 2026-12-02, comment 145, D4; register 1.-1236). au_theta_feer IS A CALIBRATION, NOT A DERIVATION ON THE LIVE MODEL. Row N4.2 (register
%     1.-518) called it "derived from the twin's own trade elasticities"; blocks/feer_theta.m computes it from the FROZEN reference's (pprod): 0.5895. The same
%     Marshall-Lerner formula on the LIVE estimates (au_xnr_gamma on the non-resource share, au_gamma_m_ne_w / au_gamma_m_e_w, au_w_x_ag_val) gives 0.6748.
%     Read at Tier D with au_feer_qm recalibrated by row FQ's rule at that theta (0.2881; research/model_build/programmes/rdp_review_rows_2026-12-02/
%     evidence/FQ_*.txt, RVT4.out): long-run net foreign assets shrink on the world-demand and efficiency arms (+1.44 -> +0.46, -1.72 -> -0.75 at Q200) but the
%     unemployment gaps on the supply and world-demand arms double (0.004 -> 0.008) and NINE long-run rows newly fail (the real wage and AU_RW_L on every
%     supply arm, 0.01 to 0.02 beyond the 0.05 tolerance; R0 15 -> 24 FAIL). By the memo's own condition (worse on balance) and R491 (judge on the supply
%     arms), the value stays 0.5895 and is RECORDED AS A CALIBRATION at the reference's elasticities; au_feer_qm stays 0.186. This block asserts the value
%     and tags the joint line so the provenance table reads CALIBRATED. [superseded: "DERIVED from the twin's own trade elasticities"]
rv4_p = @(n) str2double(regexp(txt, ['(?m)^' n '\s*=\s*([-+0-9.eE]+)\s*;'], 'tokens', 'once'));   % a fresh reader (mc2_p holds the text of ROW MC2's time)
rv4_ln = regexp(txt, '(?m)^au_theta_feer = [-+0-9.eE]+;', 'match'); assert(numel(rv4_ln) == 1, 'apply_review_rows ROW RV4: au_theta_feer is assigned %d times', numel(rv4_ln));
assert(abs(rv4_p('au_theta_feer') - 0.50) < 1e-9, 'apply_review_rows ROW RV4/FT: au_theta_feer is %.10f, not the calibrated 0.50 (ROW FT, R515) -- a change to feer_theta.m or its inputs needs a ruling (D4)', rv4_p('au_theta_feer'));
txt = strrep(txt, rv4_ln{1}, [rv4_ln{1} '   // ROW FT (register 1.-1257, R515): CALIBRATED to long-run internal balance (blocks/feer_theta.m); Marshall-Lerner at the frozen reference''s elasticities gave 0.5895 (RV4), the live ones 0.6748 (D4)']);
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
    assert(all(ismember({'AU_HH_YPOT', 'AU_ELS_L'}, db.name)), 'apply_review_rows ROW A1: dbase_updated lacks AU_HH_YPOT or AU_ELS_L');
    hyx = log(db.AU_HH_YPOT.data) - db.AU_ELS_L.data; hyx(~isfinite(hyx)) = 0;   % ROW A1: the reference is the realised series, so AU_HYDEEP is zero on history
    db.AU_HYDEEP = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_HYDEEP'); db.X_AU_HYREF = dseries(hyx, db.dates(1), 'X_AU_HYREF');
    fprintf('apply_review_rows ROW A1: reference history written (household potential over the efficiency-labour trend, last %.4f)\n', hyx(end));
    assert(all(ismember({'AU_VN_M', 'AU_YEN'}, db.name)), 'apply_review_rows ROW RY: dbase_updated lacks the mining value added or nominal GDP');
    ryx = [NaN; db.AU_VN_M.data(1:end-1)./db.AU_YEN.data(1:end-1)]; ryf = find(isfinite(ryx), 1); assert(~isempty(ryf), 'apply_review_rows ROW RY: no finite royalty base on history');
    ryx(~isfinite(ryx)) = ryx(ryf);   % ROW RY: the reference is the realised base, so the term is zero on history (the first quarter has no lag and is never evaluated)
    db.X_AU_RYREF = dseries(ryx, db.dates(1), 'X_AU_RYREF');
    fprintf('apply_review_rows ROW RY: reference history written (royalty base, mining VA over GDP a quarter earlier, last %.6f)\n', ryx(end));
    assert(all(ismember({'AU_KH', 'AU_ELS_L'}, db.name)), 'apply_review_rows ROW IHK: dbase_updated lacks the dwelling stock or the efficiency-labour trend');
    khx = [NaN; log(db.AU_KH.data(1:end-1)) - db.AU_ELS_L.data(1:end-1)]; khf = find(isfinite(khx), 1); assert(~isempty(khf), 'apply_review_rows ROW IHK: no finite dwelling stock on history');
    khx(~isfinite(khx)) = khx(khf); db.X_AU_KHREF = dseries(khx, db.dates(1), 'X_AU_KHREF');   % ROW IHK: the realised stock a quarter earlier, so the term is zero on history
    fprintf('apply_review_rows ROW IHK: reference history written (log dwelling stock over the efficiency-labour trend a quarter earlier, last %.6f)\n', khx(end));
    assert(all(ismember({'AU_VN_DW', 'AU_P_C_L', 'AU_P_STAR_L', 'AU_PADJ_C', 'AU_NSTAR_L', 'AU_EFF_L', 'AU_LSUP_L', 'AU_NSUP_L', 'AU_YH_DIS_REP'}, db.name)), 'apply_review_rows ROW DW: dbase_updated lacks a leg of the dwelling income or disposable income');
    dwx = log(db.AU_VN_DW.data) - (db.AU_P_C_L.data + db.AU_P_STAR_L.data + db.AU_PADJ_C.data)/100 - db.AU_NSTAR_L.data - db.AU_EFF_L.data - db.AU_LSUP_L.data + db.AU_NSUP_L.data;
    dwq = dwx; dwq(~isfinite(dwq)) = 0; db.AU_DWH_REAL = dseries(dwx, db.dates(1), 'AU_DWH_REAL'); db.X_AU_DWHREF = dseries(dwq, db.dates(1), 'X_AU_DWHREF');   % ROW DW: the realised leg, so the term is zero on history
    yhq = db.AU_YH_DIS_REP.data; yhq(~isfinite(yhq)) = 0; db.X_AU_YHDREF = dseries(yhq, db.dates(1), 'X_AU_YHDREF');   % ROW DW: realised disposable income on the three legs (law = history, ROW NL4-E1)
    fprintf('apply_review_rows ROW DW: reference histories written (dwelling leg last %.6f, three-leg disposable income last %.6f)\n', dwx(find(isfinite(dwx), 1, 'last')), yhq(find(yhq ~= 0, 1, 'last')));
    assert(any(strcmp(db.name, 'AU_ELS_L')), 'apply_review_rows ROW CW: dbase_updated lacks AU_ELS_L');
    cwe = db.AU_ELS_L.data; cwx = [NaN; NaN; cwe(2:end-1) - cwe(1:end-2)]; cwx(~isfinite(cwx)) = 0; db.X_AU_DELSREF = dseries(cwx, db.dates(1), 'X_AU_DELSREF');   % ROW CW: X(t) = ELS(t-1) - ELS(t-2), so the term is zero on history
    fprintf('apply_review_rows ROW CW: reference history written (the lagged change of AU_ELS_L, last %.6f)\n', cwx(end));
    assert(all(ismember({'AU_YSTAR_NMK_G', 'AU_YSTAR_L'}, db.name)), 'apply_review_rows ROW GK: dbase_updated lacks a leg of the potential-growth wedge');
    gkx = db.AU_YSTAR_NMK_G.data - [NaN; diff(db.AU_YSTAR_L.data)]; gkx(~isfinite(gkx)) = 0; db.X_AU_GKREF = dseries(gkx, db.dates(1), 'X_AU_GKREF');   % ROW GK: the realised wedge, so the term is zero on history
    fprintf('apply_review_rows ROW GK: reference history written (non-market less aggregate potential growth, last %.6f)\n', gkx(end));
    assert(any(strcmp(db.name, 'AU_BS_YHAT_US')), 'apply_review_rows ROW UIP: dbase_updated lacks AU_BS_YHAT_US');
    upe = db.AU_BS_YHAT_US.data; upx = [NaN; upe(1:end-1)]; upx(~isfinite(upx)) = 0; db.X_AU_BSYUSREF = dseries(upx, db.dates(1), 'X_AU_BSYUSREF');   % ROW UIP: X(t) = AU_BS_YHAT_US(t-1), so the term is zero on history
    fprintf('apply_review_rows ROW UIP: reference history written (the lagged belief US gap, last %.6f)\n', upx(end));
    assert(all(ismember({'AU_KB_NM', 'AU_ELS_L'}, db.name)), 'apply_review_rows ROW IKN: dbase_updated lacks the non-mining capital stock or the efficiency-labour trend');
    ikv = @(n) str2double(regexp(txt, ['(?m)^' n '\s*=\s*([-+0-9.eE]+)\s*;'], 'tokens', 'once')); iks = ikv('au_ces_sigma'); ika = ikv('au_ces_alpha'); ik0 = ikv('au_ces_kl0_nm'); assert(numel([iks ika ik0]) == 3 && all(isfinite([iks ika ik0])), 'apply_review_rows ROW IKN: a CES parameter is not a literal in the joint');
    ikz = log(db.AU_KB_NM.data) - db.AU_ELS_L.data - ik0; ikx = iks/(iks-1)*log(1 - ika + ika*exp((iks-1)/iks*ikz)); ikx = [NaN; ikx(1:end-1)];
    ikf = find(isfinite(ikx), 1); assert(~isempty(ikf), 'apply_review_rows ROW IKN: no finite capital term on history'); ikx(~isfinite(ikx)) = ikx(ikf);
    db.X_AU_KNMREF = dseries(ikx, db.dates(1), 'X_AU_KNMREF');   % ROW IKN: the realised capital term a quarter earlier, so the row's term is zero on history
    fprintf('apply_review_rows ROW IKN: reference history written (the CES capital term of market potential a quarter earlier, last %.6f)\n', ikx(end));
    assert(any(strcmp(db.name, 'AU_Q_GAP')), 'apply_review_rows ROW IQ: dbase_updated lacks the q gap');
    iqx = [NaN; db.AU_Q_GAP.data(1:end-1)]; iqf = find(isfinite(iqx), 1); assert(~isempty(iqf), 'apply_review_rows ROW IQ: no finite q gap on history'); iqx(~isfinite(iqx)) = iqx(iqf);
    db.X_AU_QREF = dseries(iqx, db.dates(1), 'X_AU_QREF');   % ROW IQ: the realised q gap a quarter earlier, so the row's term is zero on history
    fprintf('apply_review_rows ROW IQ: reference history written (the q gap a quarter earlier, last %.6f)\n', iqx(end));
    assert(all(ismember({'AU_YHAT_NM_DEM', 'AU_YHAT_NM'}, db.name)), 'apply_review_rows ROW IY: dbase_updated lacks the market gap or the demand-growth state');
    iyv = @(n) str2double(regexp(txt, ['(?m)^' n '\s*=\s*([-+0-9.eE]+)\s*;'], 'tokens', 'once')); iyw = iyv('au_w_qn_nm'); assert(isscalar(iyw) && isfinite(iyw) && iyw > 0, 'apply_review_rows ROW IY: au_w_qn_nm is not a literal in the joint');
    iyx = db.AU_YHAT_NM_DEM.data/iyw - db.AU_YHAT_NM.data; iyx = [NaN; iyx(1:end-1)]; iyx(~isfinite(iyx)) = 0;
    db.X_AU_GNMREF = dseries(iyx, db.dates(1), 'X_AU_GNMREF');   % ROW IY: the realised difference of the two gap objects a quarter earlier, so the row's terms are zero on history
    fprintf('apply_review_rows ROW IY: reference history written (the level market gap less the demand-growth state a quarter earlier, last %.6f)\n', iyx(end));
    ibrz = zeros(numel(db.AU_YER.data), 1); db.X_AU_RKBREF = dseries(ibrz, db.dates(1), 'X_AU_RKBREF'); db.X_AU_IBHREF = dseries(ibrz, db.dates(1), 'X_AU_IBHREF');   % ROW IBR: ZERO on history, so the estimated expectation term and the host's residual history are untouched
    fprintf('apply_review_rows ROW IBR: reference history written (zeros, %d quarters)\n', numel(ibrz));
    assert(any(strcmp(db.name, 'AU_QM_TREND')), 'apply_review_rows ROW FQ: dbase_updated lacks the mining capacity trend');
    db.X_AU_QMREF = dseries(db.AU_QM_TREND.data, db.dates(1), 'X_AU_QMREF');   % ROW FQ: the mining trend's own history, so the row's term is zero there
    fprintf('apply_review_rows ROW FQ: reference history written (the mining capacity trend, last %.6f)\n', db.AU_QM_TREND.data(end));
    h3need = {'AU_WEALTH_GAP', 'AU_WT_H_REAL_GAP', 'AU_TR_H_REAL_GAP', 'AU_TAU_PAYG_GAP', 'AU_PROP_H_REAL_GAP', 'AU_DWH_REAL', 'AU_I_LH', 'AU_I_DEP_GAP', 'AU_PITAR_EFF', 'AU_HH_COR', 'AU_ELS_L', 'AU_IH', 'AU_PQ', 'AU_I_COE_GAP', 'AU_I10Y_GAP', 'AU_DLN_PH', 'AU_YH_DIS_REP'};
    assert(all(ismember(h3need, db.name)), 'apply_review_rows ROW HH3: dbase_updated lacks %s', strjoin(h3need(~ismember(h3need, db.name)), ', '));
    h3p = @(n) str2double(regexp(txt, ['(?m)^' n ' = ([^;]+);'], 'tokens', 'once')); h3c = cellfun(h3p, {'au_w_sav_l', 'au_w_sav_t', 'au_dis_tax_np', 'au_fw_ve', 'au_fw_vb'});   % ROW MC6: the two-way tax loading
    assert(all(isfinite(h3c)), 'apply_review_rows ROW HH3: a law parameter is not a literal in the joint');
    h3d = @(n) db.(n).data; h3n0 = db.nobs; h3l = @(x) [NaN; x(1:end-1)];
    h3y = log((h3c(1)*exp(h3d('AU_WT_H_REAL_GAP'))+h3c(2)*exp(h3d('AU_TR_H_REAL_GAP')))/(h3c(1)+h3c(2)))+h3d('AU_TAU_PAYG_GAP')*h3c(3); h3y(~isfinite(h3y)) = 0;
    h3i = 0.10*h3d('AU_WT_H_REAL_GAP')+0.124*h3d('AU_PROP_H_REAL_GAP'); h3i(~isfinite(h3i)) = 0; h3yd = db.AU_YH_DIS_REP.data; h3yd(~isfinite(h3yd)) = 0;
    h3rl = zeros(h3n0, 1); h3rd = zeros(h3n0, 1); h3a = zeros(h3n0, 1); h3b = zeros(h3n0, 1); h3h = zeros(h3n0, 1);
    h3ilh = h3d('AU_I_LH'); h3idp = h3d('AU_I_DEP_GAP') + h3d('AU_PITAR_EFF');
    for h3t = 2:h3n0, h3v = h3rl(h3t-1) + 0.155*(h3ilh(h3t) - h3rl(h3t-1)); if isfinite(h3v), h3rl(h3t) = h3v; end; h3v = h3rd(h3t-1) + 0.121*(h3idp(h3t) - h3rd(h3t-1)); if isfinite(h3v), h3rd(h3t) = h3v; end; end
    h3f = h3y + 0.039*h3d('AU_PROP_H_REAL_GAP') + 0.171*h3d('AU_DWH_REAL') + 4*1.429*h3rd/100 - 4*2.501*h3rl/100 ...
        - 1.083*(log(h3d('AU_HH_COR')) - h3d('AU_ELS_L')) - 0.168*(log(h3d('AU_IH')) - h3d('AU_ELS_L')) - 0.10*h3d('AU_WT_H_REAL_GAP'); h3f(~isfinite(h3f)) = 0;
    h3pq = [NaN; diff(log(h3d('AU_PQ')))]; h3ce = h3d('AU_I_COE_GAP'); h3tb = h3d('AU_I10Y_GAP'); h3ph = h3d('AU_DLN_PH'); h3ih = log(h3d('AU_IH')) - h3d('AU_ELS_L');
    h3ge = h3p('au_g_y'); assert(isfinite(h3ge), 'apply_review_rows ROW MC3: au_g_y is not a literal in the joint'); h3de = [NaN; diff(h3d('AU_ELS_L'))] - h3ge/100;   % ROW MC3: efficiency-labour growth less its trend, as in the three laws
    for h3t = 2:h3n0
        h3dy = h3y(h3t) - h3y(h3t-1);
        h3v = h3a(h3t-1)/(1+0.013) - (-1.072)*(h3dy + h3de(h3t) + h3pq(h3t)) + h3f(h3t)/4; if isfinite(h3v), h3a(h3t) = h3v; end
        h3v = h3b(h3t-1)/(1+0.013) + 5.006*(h3c(4)*(h3ce(h3t) - h3ce(h3t-1)) + h3c(5)*(h3tb(h3t) - h3tb(h3t-1)) - h3dy - h3de(h3t)) + h3i(h3t)/4; if isfinite(h3v), h3b(h3t) = h3v; end
        h3v = h3h(h3t-1)*(1-0.002)/(1+0.013) + 8.654*(h3ph(h3t) - h3dy - h3de(h3t)) + 0.168*h3ih(h3t)/4; if isfinite(h3v), h3h(h3t) = h3v; end
    end
    h3o = {'AU_HH_YNP', h3y; 'AU_HH_IFT', h3i; 'AU_HH_RL', h3rl; 'AU_HH_RD', h3rd; 'AU_HH_NLF', h3f; 'AU_HH_NLA', h3a; 'AU_HH_IFA', h3b; 'AU_HH_HA', h3h; ...
           'X_AU_HHNREF', [0; h3a(1:end-1)]; 'X_AU_HHIREF', [0; h3b(1:end-1)]; 'X_AU_HHHREF', [0; h3h(1:end-1)]; 'X_AU_HHYREF', h3y; 'X_AU_HHDREF', h3yd};
    for h3k = 1:size(h3o, 1), db.(h3o{h3k, 1}) = dseries(h3o{h3k, 2}, db.dates(1), h3o{h3k, 1}); end   % ROW HH3: history = the law; each reference = its object (a quarter earlier where read at a lag)
    h3g = h3l(db.AU_WEALTH_GAP.data); h3g0 = find(isfinite(h3g), 1); assert(~isempty(h3g0), 'apply_review_rows ROW HH3: no finite wealth gap on history');
    h3g(~isfinite(h3g)) = h3g(h3g0); db.X_AU_HHWREF = dseries(h3g, db.dates(1), 'X_AU_HHWREF');   % ROW HH3: the realised wealth gap a quarter earlier, so the term is zero on history
    fprintf('apply_review_rows ROW HH3: eight account objects written from their laws on history (last: liquid net %.4f, illiquid %.4f, housing %.4f, non-property income %.6f); six references\n', h3a(end), h3b(end), h3h(end), h3y(end));
    assert(any(strcmp(db.name, 'AU_TAU_CIT_GAP')), 'apply_review_rows ROW CT: dbase_updated lacks the company-tax gap');
    ctx = db.AU_TAU_CIT_GAP.data; ctx(~isfinite(ctx)) = 0; db.X_AU_CITREF = dseries(ctx, db.dates(1), 'X_AU_CITREF');   % ROW CT: the reference is the realised gap, so the term is zero on history
    fprintf('apply_review_rows ROW CT: reference history written (company-tax gap last %.6f)\n', ctx(end));
    assert(all(ismember({'AU_TAU_G_RES', 'AU_VN_M', 'AU_P_C_L', 'AU_P_STAR_L', 'AU_PADJ_C', 'AU_Q_M', 'AU_HH_YPOT'}, db.name)), 'apply_review_rows ROW TR: dbase_updated lacks the resource stabiliser or a leg of the trading-gain term');
    trv = @(n) str2double(regexp(txt, ['(?<![A-Za-z0-9_])' n '\s*=\s*([-0-9.eE+]+)\s*;'], 'tokens', 'once')); trl = @(x) [NaN; x(1:end-1)];
    trp = [trv('au_chi_cit_gos') + trv('au_chi_roy_vn'), trv('au_tg_rp0')]; assert(all(isfinite(trp)), 'apply_review_rows ROW TR: a trading-gain parameter is not a numeric literal in the joint');
    tgx = log(1 + trp(1)*(trl(db.AU_VN_M.data)./exp((trl(db.AU_P_C_L.data) + trl(db.AU_P_STAR_L.data) + trl(db.AU_PADJ_C.data))/100) - trp(2)*trl(db.AU_Q_M.data))./trl(db.AU_HH_YPOT.data)); tgx(~isfinite(tgx)) = 0;
    trr = db.AU_TAU_G_RES.data; trr(~isfinite(trr)) = 0;   % ROW TR: the references are the realised series, so both terms are zero on history
    db.AU_TGAIN = dseries(tgx, db.dates(1), 'AU_TGAIN'); db.X_AU_TGXREF = dseries(tgx, db.dates(1), 'X_AU_TGXREF'); db.X_AU_TGRREF = dseries(trr, db.dates(1), 'X_AU_TGRREF');
    fprintf('apply_review_rows ROW TR: reference histories written (trading-gain term last %.6f, resource stabiliser last %.6f)\n', tgx(end), trr(end));
    db.AU_YHD = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_YHD');   % ROW CO2: AU_YH_RATIO - X_AU_YHPREF is zero on history by construction (X_AU_YHPREF is the realised ratio)
    assert(all(ismember({'AU_TBN_GDP', 'AU_TB_GAP'}, db.name)), 'apply_review_rows ROW TB: dbase_updated lacks AU_TBN_GDP or AU_TB_GAP');
    tbx = db.AU_TBN_GDP.data - db.AU_TB_GAP.data; tbg = db.AU_TB_GAP.data; tbx(~isfinite(tbx)) = 0;   % REVIEW ROW TB: AU_TB_EFF equals AU_TB_GAP on history
    db.AU_TB_EFF = dseries(tbg, db.dates(1), 'AU_TB_EFF'); db.X_AU_TBNREF = dseries(tbx, db.dates(1), 'X_AU_TBNREF');
    fprintf('apply_review_rows ROWS 4.1/BW/KD/TB: reference histories written (bulk wedge last %.4f, capital deepening last %.4f, trade-balance difference last %.4f)\n', bwx(end), kdx(end), tbx(end));
    assert(all(ismember({'AU_Q_AG', 'AU_X_AG', 'AU_ELS_L'}, db.name)), 'apply_review_rows ROW CO7: dbase_updated lacks AU_Q_AG, AU_X_AG or AU_ELS_L');
    agx = (db.AU_Q_AG.data - cx_co7*db.AU_X_AG.data) ./ exp(db.AU_ELS_L.data); agx(~isfinite(agx)) = 0;   % REVIEW ROW CO7: the realised ratio, so the stock is zero on history
    db.AU_S_AGS = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_S_AGS'); db.AU_IV_AGS = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_IV_AGS');
    db.X_AU_AGSREF = dseries(agx, db.dates(1), 'X_AU_AGSREF'); fprintf('apply_review_rows ROW CO7: X_AU_AGSREF history written (last %.6f)\n', agx(end));
    assert(all(ismember({'AU_GOS_M', 'AU_VN_M', 'AU_YEN', 'AU_PCOM_AUD_EQ', 'AU_QM_GAP'}, db.name)), 'apply_review_rows ROW CO8.E1: dbase_updated lacks a mining-surplus or owners'' history');
    pv = @(n) str2double(regexp(txt, ['(?<![A-Za-z0-9_])' n '\s*=\s*([-0-9.eE+]+)\s*;'], 'tokens', 'once'));
    pp = cellfun(pv, {'au_phi_fo', 'au_wqn_m', 'au_pcom_aud_norm', 'au_chi_cit_gos', 'au_chi_roy_vn'}); assert(all(isfinite(pp)), 'apply_review_rows ROW CO8.E1: an owners'' parameter is not a numeric literal in the joint');
    og = pp(1)*pp(2)*(100*(db.AU_PCOM_AUD_EQ.data - pp(3)) + 100*db.AU_QM_GAP.data);   % AU_PBW_DEV is zero on history (ROW BW)
    assert(all(ismember({'AU_KM_L', 'AU_P_IB_L', 'AU_P_STAR_L', 'AU_PADJ_IB'}, db.name)), 'apply_review_rows ROW C2: dbase_updated lacks the mining capital stock or the business-investment price');
    odg = [pv('au_owd_on') pv('au_delta_k_m')]; assert(all(isfinite(odg)), 'apply_review_rows ROW C2: au_owd_on or au_delta_k_m is not a numeric literal in the joint');
    odp = odg(1)*odg(2)*[NaN; exp(db.AU_KM_L.data(1:end-1))].*exp((db.AU_P_IB_L.data + db.AU_P_STAR_L.data + db.AU_PADJ_IB.data)/100);   % ROW C2: mining depreciation at the business-investment price
    vy = db.AU_VN_M.data./db.AU_YEN.data; on = 100*pp(1)*((1 - pp(4))*(db.AU_GOS_M.data - odp)./db.AU_YEN.data - pp(5)*[NaN; vy(1:end-1)]);
    ox = on - og; ox(~isfinite(ox)) = 0;   % ROW CO8.E1: X_AU_OWNREF is the realised difference, so the term is zero on history
    db.AU_OWN_GAP = dseries(og, db.dates(1), 'AU_OWN_GAP'); db.AU_OWN_N = dseries(on, db.dates(1), 'AU_OWN_N'); db.X_AU_OWNREF = dseries(ox, db.dates(1), 'X_AU_OWNREF');
    fprintf('apply_review_rows ROW CO8.E1: owners'' histories written (gap object last %.4f, nominal layer last %.4f, reference last %.4f)\n', og(end), on(end), ox(end));
    assert(all(ismember({'AU_I_GAP', 'AU_I_US', 'AU_IBAR_US', 'AU_NFA_BAR', 'AU_NFA_GDP'}, db.name)), 'apply_review_rows ROW EM: dbase_updated lacks the rate gap, the world rate or NFA');
    spx = db.AU_I_GAP.data - (db.AU_I_US.data - db.AU_IBAR_US.data); spx(~isfinite(spx)) = 0;   % ROW EM: the realised spread, so AU_SPR is zero on history
    nfx = [NaN; db.AU_NFA_BAR.data(1:end-1) - db.AU_NFA_GDP.data(1:end-1)]; nff = find(isfinite(nfx), 1); assert(~isempty(nff), 'apply_review_rows ROW EM: no finite NFA gap on history');
    nfx(~isfinite(nfx)) = nfx(nff);   % ROW EM: the realised NFA gap a quarter earlier, so AU_NFD_L is zero on history (the first quarter has no lag and is never evaluated)
    db.AU_SPR = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_SPR'); db.AU_SEI_L = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_SEI_L'); db.AU_NFD_L = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_NFD_L');
    db.X_AU_SPREF = dseries(spx, db.dates(1), 'X_AU_SPREF'); db.X_AU_NFREF = dseries(nfx, db.dates(1), 'X_AU_NFREF');
    fprintf('apply_review_rows ROW EM: zero state histories and reference histories written (spread last %.6f, NFA gap last %.6f)\n', spx(end), nfx(end));
    % ROW EU: the shadow rate starts at the realised rate (so AU_SPR stays zero on history); AU_PV_PID by ITS OWN LAW on the histories (the same
    % coefficients as the joint's line above), AU_RUX by its identity, and X_AU_RUREF = AU_RUX, so the increment is zero on history.
    eu_h = {'AU_BS_G_GAP', 'AU_BS_S_GAP', 'AU_BS_S_GAP_LAG', 'AU_BS_YHAT_NM', 'AU_BS_QM_GAP', 'AU_BS_YHAT_NMK_GAP', 'AU_BS_YHAT_DW_GAP', 'AU_I_GAP', 'AU_BS_PI_GAP', 'AU_BS_U_GAP', 'AU_BS_YHAT_US', 'AU_PI_US_GAP', 'AU_PI_M', 'AU_DPCOM'};
    eu_c = [0.073457547277, 0.068837591991/100, -0.147432885487/100, 0.677069191843, 0.116667034863, 0.061120472813, 0.283852810419, -0.024020841505, 0.011704244711, 0.412715573545/100, 0.141257721704/100, -0.085398297156, 0.001240739793, 0.000643105508*100];
    bv_pn = cellfun(@(c) str2double(c{1}), regexp(eu_pid, '([-+]?[0-9]+\.[0-9]{12})\*', 'tokens')); bv_sc = ones(1, 14); bv_sc([2 3 10 11]) = 1/100; bv_sc(14) = 100;   % ROW BV2: eu_c is a SECOND typed copy of AU_PV_PID's coefficients
    assert(numel(bv_pn) == 14 && max(abs(bv_pn.*bv_sc - eu_c)) < 1e-15, 'apply_review_rows ROW BV2: eu_c is not the AU_PV_PID coefficients with their bridges (the history would be off its law)');
    assert(all(ismember([eu_h, {'AU_PV_I_UIP'}], db.name)), 'apply_review_rows ROW EU: dbase_updated lacks a regressor of AU_PV_PID or AU_PV_I_UIP');
    eu_p = @(nm) str2double(regexp(txt, ['(?m)^' nm '\s*=\s*([-+0-9.eE]+)\s*;'], 'tokens', 'once'));
    eu_pss = eu_p('au_pi_ss'); eu_rho = eu_p('au_s_rho'); eu_uip = eu_p('au_s_uip'); assert(all(isfinite([eu_pss eu_rho eu_uip])), 'apply_review_rows ROW EU: au_pi_ss / au_s_rho / au_s_uip are not numeric assignments in the joint');
    eu_k = (1 - eu_rho)/(1 - 0.92)/100; pidh = zeros(db.nobs, 1);
    for eu_j = 1:numel(eu_h)
        eu_x = db.(eu_h{eu_j}).data; if strcmp(eu_h{eu_j}, 'AU_PI_M'), eu_x = eu_x - eu_pss; end
        pidh = pidh + eu_c(eu_j)*[NaN; eu_x(1:end-1)];
    end
    ruxh = (eu_k - eu_uip)*db.AU_PV_I_UIP.data - eu_k*pidh; pidh(~isfinite(pidh)) = 0; ruxh(~isfinite(ruxh)) = 0;
    % The shadow rate's history is ITS OWN LAW on the histories (the rule without its residual), started at the realised rate in the first quarter its
    % inputs exist, and X_AU_SPREF is re-written as the SHADOW spread, so AU_SPR is zero on history. ⚠ MEASURED (pilot of 2026-11-25, 21:00): with the
    % realised rate as the history the replication wall failed, 2.2 on AU_S_BAR -- the replication simulates AU_I_SYS by its law, the spread opened on
    % history and the integral cumulated it.
    assert(all(ismember({'AU_PI_GAP_TAR', 'AU_U_GAP'}, db.name)), 'apply_review_rows ROW EU: dbase_updated lacks the rule''s inputs');
    eu_tr = [eu_p('au_taylor_rho'), eu_p('au_taylor_pi_r'), eu_p('au_taylor_u_r')]; assert(all(isfinite(eu_tr)), 'apply_review_rows ROW EU: the rule''s coefficients are not numeric assignments in the joint');
    eu_ig = db.AU_I_GAP.data; eu_pg = db.AU_PI_GAP_TAR.data; eu_ug = db.AU_U_GAP.data; isys = eu_ig;
    for eu_t = 2:db.nobs
        if isfinite(isys(eu_t-1)) && isfinite(eu_pg(eu_t-1)) && isfinite(eu_ug(eu_t-1)), isys(eu_t) = eu_tr(1)*isys(eu_t-1) + eu_tr(2)*eu_pg(eu_t-1) + eu_tr(3)*eu_ug(eu_t-1); end
    end
    spx = isys - (db.AU_I_US.data - db.AU_IBAR_US.data); spx(~isfinite(spx)) = 0; db.X_AU_SPREF = dseries(spx, db.dates(1), 'X_AU_SPREF');
    fprintf('apply_review_rows ROW EU: the shadow rate on history (last %.6f, the realised rate %.6f; max |gap| %.4f); X_AU_SPREF re-written on it (last %.6f)\n', isys(end), eu_ig(end), max(abs(isys - eu_ig), [], 'omitnan'), spx(end));
    db.AU_I_SYS = dseries(isys, db.dates(1), 'AU_I_SYS'); db.AU_PV_PID = dseries(pidh, db.dates(1), 'AU_PV_PID');
    db.AU_RUX = dseries(ruxh, db.dates(1), 'AU_RUX'); db.X_AU_RUREF = dseries(ruxh, db.dates(1), 'X_AU_RUREF');
    fprintf('apply_review_rows ROW EU: histories written (au_ru_k %.6f; AU_PV_PID last %.6f, sd %.4f; AU_RUX last %.6f)\n', eu_k, pidh(end), std(pidh(isfinite(pidh))), ruxh(end));
    % ROW UF: the premium's history is AU_S_GAP + SUM on history (au_frb_on = 1; SUM from uf_t, the same table and transforms as the joint's
    % line, THIS quarter's states), so AU_S_PREM's law inverts res_AU_S_GAP exactly and AU_S_GAP's line holds; au_sp_rho is ESTIMATED on it (OLS
    % through the origin: the premium decays to zero on the projection). AU_PDS and AU_FEERW_L are zero on history; X_AU_PDREF is the consumption
    % target's realised shift (the target less the rest of its equation, from the histories calibrateresiduals reads); X_AU_SPREF is re-written
    % as the REALISED spread (au_em_s = 0), so AU_SPR stays zero on history.
    uf_need = [uf_t(:, 1)', {'AU_S_GAP', 'AU_I_US', 'AU_IBAR_US', 'AU_HH_OCOR_L', 'AU_HH_YPOT', 'X_AU_TGXREF', 'AU_TGAIN', 'AU_FEER_L'}];
    assert(all(ismember(uf_need, db.name)), 'apply_review_rows ROW UF: dbase_updated lacks %s', strjoin(uf_need(~ismember(uf_need, db.name)), ', '));
    uf_pss = eu_p('au_pi_ss'); assert(isfinite(uf_pss), 'apply_review_rows ROW UF: au_pi_ss is not a numeric assignment');
    uf_sum = -(db.AU_I_US.data - db.AU_IBAR_US.data);
    for uf_j = 1:size(uf_t, 1)
        uf_v = db.(uf_t{uf_j, 1}).data;
        switch uf_t{uf_j, 2}
            case 'd100', uf_v = uf_v/100;
            case 'pim',  uf_v = uf_v - uf_pss;
            case 'x100', uf_v = 100*uf_v;
        end
        uf_sum = uf_sum + uf_t{uf_j, 3}*uf_v;
    end
    % GAP FORM (the first pilot of 2026-11-26, UF1, MEASURED: in level form the premium's history had sd 13.0 and ended at -19.9 %, the belief
    % sum's own launch value offset, and the no-shock path would have swung the exchange rate by 10-15 % as the two decayed at different speeds).
    % X_AU_FRBREF is the sum's realised value, so the sum term is zero on history and the premium's history is AU_S_GAP itself.
    db.AU_PV_FRB = dseries(uf_sum, db.dates(1), 'AU_PV_FRB');
    uf_fx = uf_sum; uf_ff = find(isfinite(uf_fx), 1); assert(~isempty(uf_ff), 'apply_review_rows ROW UF: no finite belief sum on history'); uf_fx(~isfinite(uf_fx)) = uf_fx(uf_ff);   % never evaluated (as ROW EM's NFA gap)
    db.X_AU_FRBREF = dseries(uf_fx, db.dates(1), 'X_AU_FRBREF');
    fprintf('apply_review_rows ROW UF: the belief sum on history (AU_PV_FRB = X_AU_FRBREF): %d finite quarters, sd %.3f, last %.3f\n', sum(isfinite(uf_sum)), std(uf_sum(isfinite(uf_sum))), uf_sum(find(isfinite(uf_sum), 1, 'last')));
    uf_rs = eu_p('au_s_rho'); assert(isfinite(uf_rs) && uf_rs > 0 && uf_rs < 1, 'apply_review_rows ROW UF: au_s_rho (au_fr_rho) is not a numeric assignment in (0, 1)');
    st_tot = eu_p('au_s_tot')*eu_p('au_stc_on'); assert(isfinite(st_tot) && all(ismember({'AU_PCOM_L', 'AU_PCOM_BAR'}, db.name)), 'apply_review_rows ROW ST: au_s_tot, au_stc_on or the commodity history is missing');
    st_gap = db.AU_PCOM_L.data - db.AU_PCOM_BAR.data; assert(sum(isfinite(st_gap)) >= auspac_min_obs(40), 'apply_review_rows ROW ST: fewer than 40 quarters of commodity gap on history');
    fprintf('apply_review_rows ROW ST: the commodity gap on history: sd %.4f, last %.4f; the leg at the last quarter %.3f (percent of real appreciation)\n', std(st_gap(isfinite(st_gap))), st_gap(find(isfinite(st_gap), 1, 'last')), -st_tot*st_gap(find(isfinite(st_gap), 1, 'last')));
    uf_pr = db.AU_S_GAP.data - uf_rs*[NaN; db.AU_S_GAP.data(1:end-1)] + st_tot*st_gap; uf_pr(~isfinite(uf_sum)) = NaN;   % ROW ST: the premium's history carries the commodity-cycle leg   % AU_S_GAP = au_fr_rho*AU_S_GAP(-1) - (1-au_fr_rho)*(AU_PV_FRB - X_AU_FRBREF) + AU_S_PREM, the bracket zero on history
    uf_tt = find(isfinite(uf_pr(2:end)) & isfinite(uf_pr(1:end-1))) + 1; assert(numel(uf_tt) >= auspac_min_obs(40), 'apply_review_rows ROW UF: fewer than 40 premium pairs on history');
    uf_xl = uf_pr(uf_tt - 1); uf_yl = uf_pr(uf_tt); uf_rho = (uf_xl'*uf_yl)/(uf_xl'*uf_xl);
    uf_e = uf_yl - uf_rho*uf_xl; uf_se = sqrt((uf_e'*uf_e)/(numel(uf_e) - 1)/(uf_xl'*uf_xl));
    assert(uf_rho > 0 && uf_rho < 1, 'apply_review_rows ROW UF: the premium''s AR(1) estimate %.4f is not in (0, 1)', uf_rho);
    assert(numel(strfind(txt, '__UF_SP_RHO__')) == 1, 'apply_review_rows ROW UF: the au_sp_rho placeholder'); txt = strrep(txt, '__UF_SP_RHO__', sprintf('%.16g', uf_rho));
    fprintf('apply_review_rows ROW UF: risk premium on history: au_sp_rho %.4f (se %.4f, %d pairs %s-%s), mean %.3f, sd %.3f, last %.3f\n', uf_rho, uf_se, numel(uf_tt), ...
            char(db.dates(uf_tt(1))), char(db.dates(uf_tt(end))), mean(uf_pr(uf_tt)), std(uf_pr(uf_tt)), uf_pr(uf_tt(end)));
    db.AU_S_PREM = dseries(uf_pr, db.dates(1), 'AU_S_PREM');
    uf_tg = regexp(txt, '(?m)^\tAU_HH_OCOR_L =  res_AU_HH_OCOR\+au_consumption_tar_const\+au_hh_ypot\*log\(AU_HH_YPOT\(-1\)\)\+au_c_tg\*\(\(1-au_trx_on\)\*AU_TGAIN\+au_trx_on\*X_AU_TGXREF\)-au_tgm_on\*au_c_tgm\*log\(', 'once');
    assert(~isempty(uf_tg), 'apply_review_rows ROW UF: the consumption target is not the form the X_AU_PDREF history is computed for');
    uf_cp = [eu_p('au_consumption_tar_const') eu_p('au_hh_ypot') eu_p('au_c_tg') eu_p('au_trx_on') eu_p('au_tgm_on') eu_p('au_c_tgm')];
    assert(all(isfinite(uf_cp)) && uf_cp(5)*uf_cp(6) == 0, 'apply_review_rows ROW UF: the target''s parameters are not numeric, or its import-mirror term is live (au_tgm_on*au_c_tgm ~= 0) and the history below omits it');
    uf_yp = [NaN; log(db.AU_HH_YPOT.data(1:end-1))];
    uf_xpd = db.AU_HH_OCOR_L.data - (uf_cp(1) + uf_cp(2)*uf_yp + uf_cp(3)*((1 - uf_cp(4))*db.AU_TGAIN.data + uf_cp(4)*db.X_AU_TGXREF.data));
    uf_xf = find(isfinite(uf_xpd), 1); assert(~isempty(uf_xf), 'apply_review_rows ROW UF: no finite consumption-target shift on history');
    fprintf('apply_review_rows ROW UF: the consumption target''s realised shift (X_AU_PDREF) on history: %d finite quarters, last %.6f, sd %.4f\n', sum(isfinite(uf_xpd)), uf_xpd(find(isfinite(uf_xpd), 1, 'last')), std(uf_xpd(isfinite(uf_xpd))));
    uf_xpd(~isfinite(uf_xpd)) = uf_xpd(uf_xf);   % the quarters before the target exists are never evaluated (as ROW EM's NFA gap)
    db.X_AU_PDREF = dseries(uf_xpd, db.dates(1), 'X_AU_PDREF'); db.AU_PDS = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_PDS');
    uf_fw = db.AU_FEER_L.data; uf_fw(isfinite(uf_fw)) = 0; db.AU_FEERW_L = dseries(uf_fw, db.dates(1), 'AU_FEERW_L');   % zero by its own law, on the FEER's NaN pattern
    fprintf('apply_review_rows ROW UF: AU_PDS and AU_FEERW_L zero on history; X_AU_SPREF keeps row EU''s shadow spread (the leaky integral reads the rule''s rate)\n');
    assert(all(ismember({'AU_EFF_L', 'AU_LSUP_L'}, db.name)), 'apply_review_rows ROW XN: dbase_updated lacks AU_EFF_L or AU_LSUP_L');
    xn_gx = db.AU_EFF_L.data + db.AU_LSUP_L.data; xn_gx(~isfinite(xn_gx)) = 0;
    db.X_AU_GSCREF = dseries(xn_gx, db.dates(1), 'X_AU_GSCREF'); db.AU_GSC = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_GSC');   % ROW XN (A3): the realised sum, so the scale is zero on history
    fprintf('apply_review_rows ROW XN: X_AU_GSCREF (efficiency + labour supply, last %.6f) and AU_GSC (zero) histories written\n', xn_gx(end));
    % ROW MC5: AU_PV_I's history on the re-dated law (this quarter's states), from the terms parsed off the equation above, so history = law by construction.
    mc5_nm = cellfun(@(c) c{3}, mc5_tm, 'UniformOutput', false); assert(all(ismember([mc5_nm, {'AU_I_GAP', 'AU_IBAR'}], db.name)), 'apply_review_rows ROW MC5: dbase_updated lacks a state of AU_PV_I');
    mc5_iss = eu_p('au_iss_dom'); mc5_pss = eu_p('au_pi_ss'); assert(isfinite(mc5_iss) && isfinite(mc5_pss), 'apply_review_rows ROW MC5: au_iss_dom or au_pi_ss is not a numeric assignment');
    mc5_g = zeros(db.nobs, 1);
    for mc5_j = 1:numel(mc5_tm)
        mc5_v = db.(mc5_tm{mc5_j}{3}).data;
        if ~isempty(mc5_tm{mc5_j}{2}), mc5_v = 100*mc5_v; end
        if ~isempty(mc5_tm{mc5_j}{4}), mc5_v = mc5_v - mc5_pss; end
        if ~isempty(mc5_tm{mc5_j}{5}), mc5_v = mc5_v/100; end
        mc5_g = mc5_g + str2double(mc5_tm{mc5_j}{1})*mc5_v;
    end
    mc5_h = (1 - mc5_k)*db.AU_I_GAP.data + mc5_k*mc5_g + (db.AU_IBAR.data - mc5_iss); mc5_o = db.AU_PV_I.data;
    mc5_f = find(isfinite(mc5_h)); assert(numel(mc5_f) >= auspac_min_obs(80) && mc5_f(end) >= find(isfinite(mc5_o), 1, 'last'), 'apply_review_rows ROW MC5: the re-dated AU_PV_I history ends before the lagged one did (%d finite quarters)', numel(mc5_f));
    mc5_c = isfinite(mc5_h) & isfinite(mc5_o); db.AU_PV_I = dseries(mc5_h, db.dates(1), 'AU_PV_I');
    fprintf('apply_review_rows ROW MC5: AU_PV_I history re-dated to this quarter''s states: %d finite quarters (%s-%s), sd %.4f (lagged law %.4f), max |change| %.4f\n', numel(mc5_f), ...
            char(db.dates(mc5_f(1))), char(db.dates(mc5_f(end))), std(mc5_h(mc5_f)), std(mc5_o(isfinite(mc5_o))), max(abs(mc5_h(mc5_c) - mc5_o(mc5_c))));
    % ROW RV2 (RDP review 2026-12-02, comment 85, D2; register 1.-1236): the two commodity states carry the two-part law's history (blocks/sbar_two_part.m,
    % the copy build_dbase.m / financial_anchors.m / financial.m built AU_S_BAR and AU_S_GAP from), so AU_S_BAR's line holds on history with the slower part in it.
    % [superseded, ROW AB: both states zero on history, the immediate part alone]
    % ⚠ a FRESH literal reader: mc2_p captured txt when it was defined (ROW MC2), BEFORE row UF set au_pcib_theta, so it reads the old 0 (the first pilot of this row stopped on it)
    rv2_p = @(n) str2double(regexp(txt, ['(?m)^' n '\s*=\s*([-+0-9.eE]+)\s*;'], 'tokens', 'once'));
    addpath(fullfile(root, 'blocks')); [rv2_sb, rv2_dv, rv2_ib, rv2_K] = sbar_two_part(db.AU_PCOM_BAR.data, rv2_p('au_pcom_norm'), rv2_p('au_theta_rer_com'));
    assert(abs(rv2_p('au_pcib_theta') - rv2_K.theta) < 1e-12 && abs(rv2_p('au_pcib_rho') - rv2_K.rho) < 1e-12, 'apply_review_rows ROW RV2: the joint''s au_pcib_theta %.9g / au_pcib_rho %.9g are not sbar_two_part''s %.9g / %.9g -- recalibrate BOTH places', rv2_p('au_pcib_theta'), rv2_p('au_pcib_rho'), rv2_K.theta, rv2_K.rho);
    rv2_k = isfinite(rv2_sb) & isfinite(db.AU_S_BAR.data); assert(sum(rv2_k) > 100 && max(abs(rv2_sb(rv2_k) - db.AU_S_BAR.data(rv2_k))) < 1e-9, 'apply_review_rows ROW RV2: dbase AU_S_BAR is not the two-part law''s history (max %.3e)', max(abs(rv2_sb(rv2_k) - db.AU_S_BAR.data(rv2_k))));
    rv2_dv(~isfinite(rv2_dv)) = 0; rv2_ib(~isfinite(rv2_ib)) = 0;   % the quarters before the trend exists are never evaluated
    db.AU_PCIB_L = dseries(rv2_ib, db.dates(1), 'AU_PCIB_L'); db.AU_PCDV_L = dseries(rv2_dv, db.dates(1), 'AU_PCDV_L');
    fprintf('apply_review_rows ROW RV2: AU_PCDV_L / AU_PCIB_L histories from the two-part law (launch %.6f / %.6f; the slower part at launch %+.3f pp of AU_S_BAR)\n', rv2_dv(end), rv2_ib(end), -100*rv2_K.theta*rv2_ib(end));
    db.AU_ABS_L = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_ABS_L'); db.X_AU_GAREF = dseries(gax, db.dates(1), 'X_AU_GAREF'); db.save(fullfile(root, 'data', 'dbase_updated'), 'mat');
    fprintf('apply_review_rows ROW GA: AU_ABS_L (zero) and X_AU_GAREF histories written to dbase_updated (last %.6f)\n', gax(end));
end
assert(~contains(txt, '__UF_SP_RHO__'), 'apply_review_rows ROW UF: au_sp_rho is estimated in the root block; this call had no root (the joint would carry a placeholder)');
fid = fopen(modpath, 'w'); assert(fid > 0, 'apply_review_rows: cannot write %s', modpath); fwrite(fid, txt); fclose(fid);
fprintf('apply_review_rows: %s -- rows 2.1, 1.4, 4.4, GM, GN, GA, AB, EM, 2.3, 2.2 (check), 4.1, BW, TB, KD and CO2, CO7, CO8.E1 applied\n', modpath);
end
