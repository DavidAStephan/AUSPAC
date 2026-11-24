#!/usr/bin/env python3
"""apply_EM.py --root <tree> -- ROW EM, THE EMMA / AUS-M CLOSURE (programme SW, 2026-11-24; the principal: "yes implement your recommendations, we can
live with the larger GDP/CPI responses for now"; register §1.-1206, ruling R471). Edits SOURCES only; the pilot rebuilds the joint. Run once per tree:
every anchor is asserted exactly once. Tested as tools/sw_E_patch.py + sw_A_patch.py + sw_W_patch.py (stages/S3E.md, Tier D 3V4).
(1) auspac/model/apply_review_rows.m, a ROW EM block after the last model edit:
    AU_S_BAR = ... + au_em_on*AU_SEI_L
    AU_SPR   = AU_I_GAP - (AU_I_US - AU_IBAR_US) - X_AU_SPREF                  the policy-rate spread over the world rate (%/q), gap form
    AU_SEI_L = AU_SEI_L(-1) - au_em_a*AU_SPR - au_em_b*(AU_SPR - AU_SPR(-1))     EMMA's backward exchange rate (15.finblock.prg): an integral of the spread
    AU_NFD_L = AU_NFA_BAR(-1) - AU_NFA_GDP(-1) - X_AU_NFREF                     NFA's shortfall from its anchor (% of quarterly GDP), gap form
    AU_HH_TARGET = ... - au_nfw_on*au_c_nfa*AU_NFD_L/400                        net foreign wealth in consumption (AUS-M's VMZ); /400: % of quarterly GDP
                                                                                to a fraction of annual GDP
  au_em_a 1.0 and au_em_b 3.0 are EMMA's 0.25 and 0.75 per annual point (CALIBRATED: EMMA's values); au_c_nfa 0.20 = an MPC of 0.10 out of wealth over a
  consumption share of 0.5 (CALIBRATED; 0.10, MPC 0.05, settles NFA too slowly, stages/S3E.md EM2b). The mining slot nets AU_SEI_L (row AU2.G3's
  doctrine: the companion does not carry it). Row GA's au_ga_theta and row AB's au_pcib_theta are set to ZERO: under the integral the legs only speed
  the R0 transition and add nothing in the long run (EM1, E1L). The rows' code stays, so the legs can be restored by value.
(2) auspac/blocks/financial.m: au_theta_nfa = 0.0118 after the STEP H port, the ACCOUNTING dilution of a ratio to nominal GDP (au_g_y + au_pi_ss =
  0.554 + 0.625 = 1.18 %/q). The ported 0.025 (row N2.1, a stock error-correction) stood in for the wealth channel (1) adds (EM2b V0).
(3) auspac/parity/auspac_baseline.m: X_AU_SPREF and X_AU_NFREF filled from the all-terms-off no-shock path (gates au_em_on, au_nfw_on), as row GA.
  The history section of (1) writes both references' realised histories and zero state histories to dbase_updated, so the rows are inert on history."""
import argparse, os
ap = argparse.ArgumentParser(); ap.add_argument('--root', required=True); a = ap.parse_args()
R = os.path.abspath(a.root)
def edit(rel, pairs):
    p = os.path.join(R, rel); t = open(p, encoding='utf-8').read()
    for old, new, what in pairs:
        assert t.count(old) == 1, '%s: %s: anchor occurs %d times' % (rel, what, t.count(old)); t = t.replace(old, new)
    open(p, 'w', encoding='utf-8').write(t); print('apply_EM: %s (%d edit(s))' % (rel, len(pairs)))

EM_BLOCK = r"""% ---- ROW EM (2026-11-24, register §1.-1206, ruling R471): THE EMMA / AUS-M CLOSURE (research/model_build/programmes/exchange_rate_closure_2026-11-24,
% stages/S2N.md and S3E.md). The equilibrium real exchange rate was the model's only long-run clearing device and carried per-shock legs (rows GA, AB),
% because UIP is weak here (au_s_uip 0.0185) and the rule cannot deliver a permanent real-rate change (long-run inflation coefficient 1.019; the wage law
% anchors 0.72 on the target, a straight long-run trade-off of -0.234 %/q per pp). EMMA (Treasury) and AUS-M (Murphy) instead pin the real rate to the
% world rate and close external balance through wealth in consumption. TWO PARTS:
% (a) EMMA's backward exchange rate (references/emma/15.finblock.prg, dlog(rtwi) = 0.25*rnsp1y/100 + 0.75*d(rnsp1y)/100 + ...): AU_S_BAR gains AU_SEI_L, an
%     integral of the policy-rate spread over the world rate. It keeps moving until the rate is back at its neutral, and by the rule's long run that
%     closes the unemployment and inflation gaps on every permanent demand shock (EM1: TOT, WDR, GOV and the consumption target, no per-shock leg).
%     au_em_a 1.0 and au_em_b 3.0 are EMMA's coefficients in %/q units (CALIBRATED: EMMA's). A positive spread appreciates (AU_S_BAR + = depreciation).
% (b) AUS-M's wealth closure (private wealth VMZ nets foreign liabilities): the consumption target reads NFA's shortfall from its anchor, AU_NFD_L, at
%     au_c_nfa 0.20 (an MPC of 0.10 out of wealth over a consumption share of 0.5; CALIBRATED). The visible /400 bridges % of QUARTERLY GDP to a fraction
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
      'au_c_nfa = 0.2;   // ROW EM: CALIBRATED, d log of the consumption target per unit of net foreign wealth over annual GDP (an MPC of 0.10 over a consumption share of 0.5)\n']) 'model;'], 'once', 'lineanchors'); assert(numel(txt) > n0, 'apply_review_rows ROW EM: the parameters not assigned');
"""

EM_HIST = r"""    assert(all(ismember({'AU_I_GAP', 'AU_I_US', 'AU_IBAR_US', 'AU_NFA_BAR', 'AU_NFA_GDP'}, db.name)), 'apply_review_rows ROW EM: dbase_updated lacks the rate gap, the world rate or NFA');
    spx = db.AU_I_GAP.data - (db.AU_I_US.data - db.AU_IBAR_US.data); spx(~isfinite(spx)) = 0;   % ROW EM: the realised spread, so AU_SPR is zero on history
    nfx = [NaN; db.AU_NFA_BAR.data(1:end-1) - db.AU_NFA_GDP.data(1:end-1)]; nff = find(isfinite(nfx), 1); assert(~isempty(nff), 'apply_review_rows ROW EM: no finite NFA gap on history');
    nfx(~isfinite(nfx)) = nfx(nff);   % ROW EM: the realised NFA gap a quarter earlier, so AU_NFD_L is zero on history (the first quarter has no lag and is never evaluated)
    db.AU_SPR = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_SPR'); db.AU_SEI_L = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_SEI_L'); db.AU_NFD_L = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_NFD_L');
    db.X_AU_SPREF = dseries(spx, db.dates(1), 'X_AU_SPREF'); db.X_AU_NFREF = dseries(nfx, db.dates(1), 'X_AU_NFREF');
    fprintf('apply_review_rows ROW EM: zero state histories and reference histories written (spread last %.6f, NFA gap last %.6f)\n', spx(end), nfx(end));
"""

edit('auspac/model/apply_review_rows.m', [
    ("\nif nargin >= 2 && ~isempty(root)\n    dbp = fullfile(root, 'data', 'dbase_updated.mat'); db = dseries(dbp);\n    gax = ",
     "\n" + EM_BLOCK + "if nargin >= 2 && ~isempty(root)\n    dbp = fullfile(root, 'data', 'dbase_updated.mat'); db = dseries(dbp);\n    gax = ", 'the ROW EM block before the last history section'),
    ("    db.AU_PCIB_L = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_PCIB_L');",
     EM_HIST + "    db.AU_PCIB_L = dseries(zeros(db.nobs, 1), db.dates(1), 'AU_PCIB_L');", 'the ROW EM histories'),
    ("'au_ga_theta = 1.8;   // REVIEW ROW GA: CALIBRATED (not identified on history);",
     "'au_ga_theta = 0;   // ROW EM (R471, 2026-11-24): ZERO, the spread integral closes the public-absorption arm (stages/S3E.md) [superseded] 1.8; REVIEW ROW GA: CALIBRATED (not identified on history);", 'au_ga_theta'),
    ("'au_pcib_theta = 0.211;   // REVIEW ROW AB: CALIBRATED",
     "'au_pcib_theta = 0;   // ROW EM (R471, 2026-11-24): ZERO, the spread integral closes the commodity arm (stages/S3E.md) [superseded] 0.211; REVIEW ROW AB: CALIBRATED", 'au_pcib_theta'),
    ("rows 2.1, 1.4, 4.4, GM, GN, GA, AB, 2.3,", "rows 2.1, 1.4, 4.4, GM, GN, GA, AB, EM, 2.3,", 'the closing message'),
])

edit('auspac/blocks/financial.m', [
    ("assert(h7worst < 1e-12, 'financial STEP H: port failed, worst |diff| %.3e on %s', h7worst, h7worstname);\n",
     "assert(h7worst < 1e-12, 'financial STEP H: port failed, worst |diff| %.3e on %s', h7worst, h7worstname);\n"
     "set_param_value('au_theta_nfa', 0.0118);   % ⭐ ROW EM (R471, §1.-1206, 2026-11-24): the ACCOUNTING dilution of a ratio to nominal GDP, au_g_y + au_pi_ss =\n"
     "% 0.554 + 0.625 = 1.18 %/q. The ported value [superseded 2026-11-24, row EM] 0.025 (row N2.1, a stock error-correction) stood in for the wealth channel\n"
     "% row EM adds to the consumption target (programme SW stage EM2b: without it NFA runs 2.6-3 times further and does not settle). Set AFTER the port\n"
     "% assert, so the history below (h7_ero, l4_rho) reads the same value.\n", 'the STEP H port assert'),
])

edit('auspac/parity/auspac_baseline.m', [
    ("jga = find(strcmp(exon, 'X_AU_GAREF'), 1);",
     "jga = find(strcmp(exon, 'X_AU_GAREF'), 1); jse = find(strcmp(exon, 'X_AU_SPREF'), 1); jnr = find(strcmp(exon, 'X_AU_NFREF'), 1);", 'jse, jnr'),
    ("if ~isempty(jtb), gnm{end+1} = 'au_tbn_on'; end",
     "if ~isempty(jtb), gnm{end+1} = 'au_tbn_on'; end; assert(isempty(jse) == isempty(jnr), 'auspac_baseline ROW EM: one reference without the other'); if ~isempty(jse), gnm{end+1} = 'au_em_on'; gnm{end+1} = 'au_nfw_on'; end", 'the gates'),
    ("        if ~isempty(jtb)   % REVIEW ROW TB",
     "        if ~isempty(jse)   % ROW EM (R471, register §1.-1206): the spread of quarter t and NFA's gap to its anchor of quarter t-1, on the all-terms-off no-shock path\n"
     "            spq = sref.AU_I_GAP.data - (sref.AU_I_US.data - sref.AU_IBAR_US.data); X0(:, jse) = spq(ilast + (1:T));\n"
     "            nfq = sref.AU_NFA_BAR.data - sref.AU_NFA_GDP.data; X0(:, jnr) = nfq(ilast + (0:T-1));\n"
     "            fprintf('auspac_baseline ROW EM: X_AU_SPREF and X_AU_NFREF filled from the all-terms-off no-shock path (Q1 %.6f / %.4f, Q%d %.6f / %.4f)\\n', X0(1, jse), X0(1, jnr), T, X0(T, jse), X0(T, jnr));\n"
     "        end\n"
     "        if ~isempty(jtb)   % REVIEW ROW TB", 'the fill'),
])
print('apply_EM: done (sources only; run the pilot)')
