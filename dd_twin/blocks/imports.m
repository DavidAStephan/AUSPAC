% dd-twin import block estimation (register §1.-74 Phase C; scale driver and
% elasticity rebuilt at §1.-78). Runs with CWD = dd_twin/blocks/, after the financial
% block (the exchange rate is its kind-ll component) and after every block producing a
% component of the weighted demand index. Cherrypicks to
% ../simulation/estimation/imports/.
%
% ⚠ THE LONG-RUN IMPORT ELASTICITY IS 1 BY PRINCIPAL RULING (2026-08-20). It is an
% IMPOSED THEORY TARGET, not an estimate. This script still estimates it FREELY first
% and reports that number beside the imposed one, because the free estimate on the
% RIGHT OBJECT is evidence and throwing it away would have destroyed exactly what
% §1.-77 preserved when it left au_emp_scale free and watched it come out 0.9969.

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
dbase.AU_M_tmp = log(dbase.AU_M);

ok       = find(isfinite(dbase.AU_M.data) & isfinite(dbase.AU_IAD_L.data) ...
              & isfinite(dbase.AU_S_GAP.data) & isfinite(dbase.AU_Y_GAP.data));
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));
rangePAC = (rangeOLS(1)+5):rangeOLS(end);

if isfolder(sprintf('%s/+imports', pwd())), rmdir('+imports', 's'); end
if isfolder(sprintf('%s/imports', pwd())), rmdir('imports', 's'); end

dynare('imports', 'nopreprocessoroutput', 'notime')

% ======================================================================
% CHECK A — THE PORT REPRODUCES PRODUCTION'S OWN WEIGHTS, BIT FOR BIT.
% Before anything is imposed, verify that the twin's reconstruction of production's
% I-O bridge IS production's construction. Both sides are read, neither is assumed:
% the twin's from the compiled block just built, production's from
% dynare/aux/model_object.json (the authoritative compiled-model artefact; READ ONLY,
% never regenerated here — R6). If this fails, the ported primitives are wrong and
% nothing downstream means what it says.
% ======================================================================
PJ = jsondecode(fileread(fullfile('..', '..', 'dynare', 'aux', 'model_object.json')));
pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;

N_full = pval('N_iad_tw');   % includes the ig leg, exactly as production's N_iad_ne does
chkA = { ...
  'w_iad_ne_c',   pval('mu_iad_c')  *pval('iad_w_c') /N_full; ...
  'w_iad_ne_ib',  pval('mu_iad_ib') *pval('iad_w_ib')/N_full; ...
  'w_iad_ne_ih',  pval('mu_iad_ih') *pval('iad_w_ih')/N_full; ...
  'w_iad_ne_g',   pval('mu_iad_g')  *pval('iad_w_gc')/N_full; ...
  'w_iad_ne_x',   pval('mu_iad_x')  *pval('iad_w_x') /N_full; ...
  'w_iad_ne_ig',  pval('mu_iad_ig') *pval('iad_w_gi')/N_full; ...
  's_iad_ne_ibm', pval('om_iad_ibm')*pval('iad_w_ib')/N_full};
chkA_worst = 0; chkA_worstname = '';
for a = 1:size(chkA,1)
    d = abs(chkA{a,2} - pprod(chkA{a,1}));
    if d > chkA_worst, chkA_worst = d; chkA_worstname = chkA{a,1}; end
end
okA = chkA_worst < 1e-14;

% CHECK B — the six twin weights sum to ONE. This is what makes "unit elasticity" a
% restriction on the index rather than on the index times an arbitrary scale, and it
% is the thing that silently breaks if the ig leg is ever dropped instead of folded.
W6 = [pval('w_iad_c') pval('w_iad_ibnm') pval('w_iad_ibm') ...
      pval('w_iad_ih') pval('w_iad_g') pval('w_iad_x')];
okB = abs(sum(W6) - 1) < 1e-14;

% CHECK C — the .mod weights and ../iad_weights.m (which built the AU_IAD_L series on
% the bridge) agree. The duplication is deliberate; this is one of its two guards, the
% other being pilot_gate WALL 10.
iw   = iad_weights();
okC  = max(abs(W6 - [iw.c iw.ibnm iw.ibm iw.ih iw.g iw.x])) < 1e-14;

assert(okA && okB && okC, ...
    'imports: I-O weight port failed (A %d worst %.3e on %s | B %d sum %.16f | C %d)', ...
    okA, chkA_worst, chkA_worstname, okB, sum(W6), okC);

% ======================================================================
% THE TARGET ELASTICITY — free first, then imposed.
% ======================================================================
% PASS 1, FREE. Estimated on the WEIGHTED index, so the number is comparable with
% production's imposed 1 for the first time. §1.-74's 1.731 was on raw absorption and
% is NOT a comparator for this: different regressor, different restriction.
dyn_ols(dbase, {}, {'AU_IMP_TARGET'}, {}, {{'au_imp_tar_const', 'au_m_abs'}}, rangeOLS);
free_abs   = pval('au_m_abs');
free_const = pval('au_imp_tar_const');
pn         = oo_.ols.AU_IMP_TARGET.param_idxs;
ia         = find(pn == find(strcmp(M_.param_names, 'au_m_abs')), 1);
free_se    = oo_.ols.AU_IMP_TARGET.stderr(ia);
free_R2    = oo_.ols.AU_IMP_TARGET.R2;

% PASS 2, IMPOSED. au_m_abs is fixed at the ruling and dropped from the parameter
% list, so dyn_ols moves au_m_abs*AU_IAD_L(-1) to the left-hand side and fits the
% constant under the restriction. The fitted AU_M_O it writes back into the database
% therefore carries the IMPOSED elasticity, which is what the companion law, the
% composite target and the PAC host must all be built on.
imposed_abs = 1.00;
M_.params(strcmp(M_.param_names, 'au_m_abs')) = imposed_abs;
dbase = dyn_ols(dbase, {'AU_IMP_TARGET', 'AU_M_O'}, {'AU_IMP_TARGET'}, {}, ...
                {{'au_imp_tar_const'}}, rangeOLS);
imp_const = pval('au_imp_tar_const');
imp_R2    = oo_.ols.AU_IMP_TARGET.R2;
assert(abs(pval('au_m_abs') - imposed_abs) < 1e-15, 'imports: the imposed elasticity did not stick');

sur(dbase, {'au_m_o_drift', 'au_m_o_ar_L1', 'au_s_gap_ar_L1', 'au_ygap_ar_L1'}, ...
    {'AU_M_O', 'AU_S_GAP', 'AU_Y_GAP'}, 'AU_M_O', true, rangeOLS);

dbase = equation.evaluate(dbase, {'AU_M_TARGET'});
dbase.res_AU_M = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_M');
pac.initialize('pac_m');
pac.update.expectation('pac_m');
pac.estimate.nls('AU_IMP_PAC', eparams_m2, dbase, rangePAC, 'annealing');

try, pac.print('pac_m', 'AU_IMP_PAC'); pacprint_ok = true;
catch ME_print, pacprint_ok = false;
    fprintf('NOTE pac.print failed on the composite target: %s\n', ME_print.message);
end

% How different the two demand objects actually are, measured on the twin's own
% sample. If they grew alike the whole re-specification would be cosmetic.
cm      = rangeOLS;
g_iad   = 100*mean(diff(dbase.AU_IAD_L(cm).data), 'omitnan');
g_abs   = 100*mean(diff(log(dbase.AU_ABS(cm).data)), 'omitnan');
nq      = numel(dbase.AU_M(cm).data);

fid = fopen('imports_block_report.txt', 'w');
fprintf(fid, 'dd-twin imports — COMPOSITE (Design II) target on the IMPORT-CONTENT-WEIGHTED\n');
fprintf(fid, 'final-demand index, with the long-run elasticity IMPOSED AT 1 (§1.-78)\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'estimation range: target/companion %s..%s, host %s..%s (DERIVED)\n\n', ...
        char(rangeOLS(1)), char(rangeOLS(end)), char(rangePAC(1)), char(rangePAC(end)));

fprintf(fid, '=== THE RULING, AND HOW IT WAS EXECUTED ===============================\n');
fprintf(fid, 'PRINCIPAL RULING 2026-08-20: the twin''s long-run import elasticity is 1.\n');
fprintf(fid, 'It is an IMPOSED THEORY TARGET and is not to be re-litigated.\n\n');
fprintf(fid, 'It was NOT executed by setting au_m_abs = 1 on the old driver. §1.-74 gave a\n');
fprintf(fid, 'reason for estimating rather than imposing — "production imposes 1 on an ALREADY\n');
fprintf(fid, 'import-content-weighted index; the twin''s absorption is not, so the same number\n');
fprintf(fid, 'would be a different restriction" — and that reason was RIGHT. So the OBJECT was\n');
fprintf(fid, 'fixed first and the restriction imposed on it, which is the §1.-77 employment\n');
fprintf(fid, 'result repeating: 0.6661 on observed GDP became 0.9969 on trend employment when\n');
fprintf(fid, 'the object changed, and nothing had to be overridden.\n\n');

fprintf(fid, '=== THE FREE ESTIMATE ON THE RIGHT OBJECT =============================\n');
fprintf(fid, '  au_m_abs FREE on the weighted index   = %+.6f  (OLS s.e. %.6f, R2 %.6f)\n', ...
        free_abs, free_se, free_R2);
fprintf(fid, '  IMPOSED (shipped)                     = %+.6f  (R2 %.6f)\n', imposed_abs, imp_R2);
fprintf(fid, '  gap                                   = %+.6f\n', free_abs - imposed_abs);
fprintf(fid, '  R2 cost of the restriction            = %+.6f  (both R2 use the same total\n', imp_R2 - free_R2);
fprintf(fid, '    variation of log AU_M, so they ARE comparable — dyn_ols restores the\n');
fprintf(fid, '    left-hand side before computing SS_tot, ols/dyn_ols.m:145,175)\n');
fprintf(fid, '  ⚠ THE STANDARD ERROR IS NOT A TEST. This is a LEVELS regression of a log\n');
fprintf(fid, '    I(1) series on another; the OLS standard error is not a valid basis for a\n');
fprintf(fid, '    hypothesis test and is printed as a scale, not as evidence for or against\n');
fprintf(fid, '    the restriction. [stated]\n');
fprintf(fid, '  ⚠ §1.-74''s 1.731 IS NOT A COMPARATOR FOR THIS NUMBER. It was estimated on\n');
fprintf(fid, '    raw absorption. Different regressor, different restriction — that is the\n');
fprintf(fid, '    whole finding, not a caveat to it.\n\n');

fprintf(fid, '=== WHY THE TWO OBJECTS DIFFER, MEASURED ==============================\n');
fprintf(fid, '  mean growth, weighted index AU_IAD_L  = %+.4f %%/q\n', g_iad);
fprintf(fid, '  mean growth, raw absorption AU_ABS    = %+.4f %%/q\n', g_abs);
fprintf(fid, '  difference                            = %+.4f %%/q over %d quarters\n\n', ...
        g_iad - g_abs, nq);
fprintf(fid, '  TWO object mismatches, not one:\n');
fprintf(fid, '   1. WEIGHTING. The weights are import-content-weighted expenditure shares\n');
fprintf(fid, '      normalised to sum to 1, NOT expenditure shares. Government carries\n');
fprintf(fid, '      %.4f here against a 22.9%%%% expenditure share (§1.-75) because it has the\n', pval('w_iad_g'));
fprintf(fid, '      lowest import content of any component, mu_iad_g = %.4f.\n', pval('mu_iad_g'));
fprintf(fid, '   2. EXPORTS. AU_ABS = AU_YER - AU_X + AU_M excludes them ENTIRELY; the index\n');
fprintf(fid, '      carries them at %.4f. Easy to miss, and it is a quarter of final demand.\n\n', pval('w_iad_x'));
fprintf(fid, '  ⚠⚠ A CORRECTION TO THE STATED RATIONALE FOR THE RULING, which does not\n');
fprintf(fid, '  disturb the ruling. The take-up prompt argued the weighted index "grows\n');
fprintf(fid, '  FASTER than raw absorption BY CONSTRUCTION" because the q_iad_* intensities\n');
fprintf(fid, '  exceed one (q_iad_cnr = 1.251, q_iad_xoth = 1.411). It does not follow. Every\n');
fprintf(fid, '  q_iad_* is a DERIVED RESIDUAL pinned so the value-weighted average is exactly\n');
fprintf(fid, '  1 — au_pac.mod:1655, :1663, :1753 — so they redistribute import content ACROSS\n');
fprintf(fid, '  sub-components and contribute ZERO aggregate elasticity. Two consequences,\n');
fprintf(fid, '  both good: the mechanism is the w_iad_* above (weighting and exports), and\n');
fprintf(fid, '  the twin''s inability to build the q_iad_* sub-splits costs it NO aggregate\n');
fprintf(fid, '  elasticity at all — only the composition refinement. [stated]\n\n');

fprintf(fid, '=== CHECK A: THE PORT IS PRODUCTION''S OWN CONSTRUCTION ================\n');
fprintf(fid, 'The twin recomputes production''s w_iad_ne_* from the ported primitives and\n');
fprintf(fid, 'compares against the COMPILED ll model (dynare/aux/model_object.json, read only):\n');
for a = 1:size(chkA,1)
    fprintf(fid, '  %-14s twin %.16f  vs production %.16f  |diff| %.3e\n', ...
            chkA{a,1}, chkA{a,2}, pprod(chkA{a,1}), abs(chkA{a,2} - pprod(chkA{a,1})));
end
fprintf(fid, 'CHECK A worst |diff| = %.3e on %s (wall 1e-14, a BIT-LEVEL claim) : %s\n', ...
        chkA_worst, chkA_worstname, string(okA));
fprintf(fid, 'CHECK B the six twin weights sum to %.16f (wall |.-1| < 1e-14) : %s\n', sum(W6), string(okB));
fprintf(fid, 'CHECK C .mod weights == ../iad_weights.m (the bridge''s own copy) : %s\n\n', string(okC));

fprintf(fid, 'THE SIX WEIGHTS ACTUALLY SHIPPED (effective loadings of au_pac.mod:2993):\n');
wn = {'w_iad_c','w_iad_ibnm','w_iad_ibm','w_iad_ih','w_iad_g','w_iad_x'};
wd = {'household consumption', 'non-mining business inv (ig FOLDED IN)', ...
      'mining capex', 'dwelling investment', 'government consumption', 'exports'};
for k = 1:6
    fprintf(fid, '  %-12s = %.10f   %s\n', wn{k}, pval(wn{k}), wd{k});
end
fprintf(fid, '  ⚠ ig IS FOLDED, NOT DROPPED. Production carries general-government GFCF as\n');
fprintf(fid, '  its own leg at the HIGHEST import content of the six (mu_iad_ig = %.4f). The\n', pval('mu_iad_ig'));
fprintf(fid, '  twin has no public-investment series and does not need one: AU_IB_NM is the\n');
fprintf(fid, '  ABS 5204 T64 15-market-industry GFCF benchmark and contains government-owned\n');
fprintf(fid, '  entities'' capital formation, and §1.-75 established independently that public\n');
fprintf(fid, '  investment must already sit inside one of the twin''s investment series (the\n');
fprintf(fid, '  demand remainder is -0.16%%%% of GDP and cannot hold it). DROPPING the leg would\n');
fprintf(fid, '  have put the weights at 0.9543 and silently turned "impose 1" into\n');
fprintf(fid, '  "impose 0.954" — the failure mode CHECK B exists to catch. [stated]\n\n');

fprintf(fid, '=== PER-BLOCK PRECONDITION (§1.-72), read off the compiled model ======\n');
fprintf(fid, '  beta_m_ne   = 1        IMPOSED in production and now IMPOSED here, on the\n');
fprintf(fid, '                         SAME OBJECT — which is what changed at §1.-78\n');
fprintf(fid, '  gamma_m_pne = -0.8615  LIVE and CONSTRUCTIBLE — the kind-ll FX component\n');
fprintf(fid, '  chi_m_cyc   = +0.5     LIVE and CONSTRUCTIBLE since §1.-75 — kind-ll gap\n');
fprintf(fid, '  verdict: DESIGN II, two components, NO REMAINING NAMED DEBT in this block.\n\n');

fprintf(fid, 'estimated:\n');
for nm = {'au_imp_tar_const','au_m_o_drift','au_m_o_ar_L1','au_s_gap_ar_L1', ...
          'au_ygap_ar_L1','au_ecm_pac_m','au_m_pac_L1'}
    fprintf(fid, '  %-24s = %+.10f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\nimposed (disclosed):\n');
fprintf(fid, '  %-24s = %+.10f   (PRINCIPAL RULING — theory unit demand elasticity,\n', ...
        'au_m_abs', pval('au_m_abs'));
fprintf(fid, '                              production''s own beta_m_ne = 1.00 at au_pac.mod:3008)\n');
fprintf(fid, '  %-24s = %+.10f   (= gamma_m_pne/100 re-expressed on AU_S_GAP; a depreciation\n', ...
        'gamma_m_w', pval('gamma_m_w'));
fprintf(fid, '                              (s_gap > 0) LOWERS desired imports — production''s sign)\n');
fprintf(fid, '  %-24s = %+.10f   (= chi_m_cyc/w_qn_nm, production chi_m_cyc = 0.5. Both sides\n', ...
        'chi_m_cyc_w', pval('chi_m_cyc_w'));
fprintf(fid, '                              are FRACTION class, so there is no /100 here.)\n');
fprintf(fid, '\ncomparators (production; WARNINGS, never walls):\n');
fprintf(fid, '  au_ecm_pac_m vs b0_m_ne           : %+.4f vs +0.0480\n', pval('au_ecm_pac_m'));
fprintf(fid, '  au_m_pac_L1  vs b1_m_ne           : %+.4f vs +0.0804\n', pval('au_m_pac_L1'));

fprintf(fid, '\nSTILL SIMPLIFIED, and stated: no ENERGY import twin (production splits at\n');
fprintf(fid, 'w_m_ne = 0.95 / w_m_e = 0.05 and the twin has one aggregate import series), and\n');
fprintf(fid, 'no q_iad_* within-leg intensities (no rent/non-rent consumption split and no\n');
fprintf(fid, 'resource/farm/other export split on the bridge). The second costs no aggregate\n');
fprintf(fid, 'elasticity, per the correction above. §1.-74 called the absorption driver "the\n');
fprintf(fid, 'biggest single simplification in the twin so far"; that sentence is now stale\n');
fprintf(fid, 'and is retired rather than left to be quoted.\n');

fprintf(fid, '\nminted PAC expectation parameters:\n');
for i = 1:numel(M_.param_names)
    nm = M_.param_names{i};
    if startsWith(nm, 'h_pac_m') || contains(nm, 'growth_neutrality')
        fprintf(fid, '  %-52s = %+.16f\n', nm, M_.params(i));
    end
end
fprintf(fid, '\nIMPORTS BLOCK: ESTIMATED\n');
fclose(fid);

cherrypick('imports', fullfile('..', 'simulation', 'estimation', 'imports'), ...
    {'AU_IMP_PAC', 'AU_IMP_TARGET', 'AU_M_TARGET', 'AU_IAD_L'}, false);

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('imports block: estimated, cherrypicked\n');
type('imports_block_report.txt');
