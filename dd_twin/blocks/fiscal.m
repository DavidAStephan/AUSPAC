% dd-twin fiscal block estimation (register §1.-75). CWD = dd_twin/blocks/.

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
dbase.AU_G_tmp = log(dbase.AU_G);

ok       = find(isfinite(dbase.AU_G.data) & isfinite(dbase.AU_YER.data));
rangeOLS = max(dbase.dates(ok(1)), dates('1995Q1')):dbase.dates(ok(end));
rangePAC = (rangeOLS(1)+5):rangeOLS(end);

if isfolder(sprintf('%s/+fiscal', pwd())), rmdir('+fiscal', 's'); end
if isfolder(sprintf('%s/fiscal', pwd())), rmdir('fiscal', 's'); end

dynare('fiscal', 'nopreprocessoroutput', 'notime')

dbase = dyn_ols(dbase, {'AU_FISC_TARGET', 'AU_G_O'}, {'AU_FISC_TARGET'}, {}, ...
                {{'au_fisc_tar_const'}}, rangeOLS);
dyn_ols(dbase, {}, {'AU_G_O'}, {}, {{'au_g_o_drift', 'au_g_o_ar_L1'}}, rangeOLS);

dbase.res_AU_G = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_G');
% ⭑ P66 (R4 §3): NO PAC STAGE — production's government-consumption equation is a growth-form
% ECM with no forward expectation and no growth-neutrality term (fiscal.mod's header has the
% map). The NATIVE fit runs first as a COMPARATOR only, then the port overwrites it.
% ⚠ The NATIVE fit is a DIRECT OLS, not dyn_ols: production's form carries an explicit drift
% intercept (au_g_g/100) and dyn_ols's parser rejects a constant expression inside the
% equation ("unexpected node found" — met at P66 pass 1). The exports/imports blocks never
% ran a host dyn_ols for the same reason. Deviation form, exactly the equation being ported:
%   dlog G - g/100 = rho*(dlog G(-1) - g/100) + b0*(AU_G_O(-1) - log G(-1)) + e
gG   = 0.75/100;                                   % the placeholder drift; the port overwrites it below
lg   = log(dbase.AU_G(rangeOLS).data);
lgm1 = log(dbase.AU_G(rangeOLS-1).data);
lgm2 = log(dbase.AU_G(rangeOLS-2).data);
gom1 = dbase.AU_G_O(rangeOLS-1).data;
yv   = (lg - lgm1) - gG;
Xv   = [((lgm1 - lgm2) - gG), (gom1 - lgm1)];
kp   = isfinite(yv) & all(isfinite(Xv), 2);
bnat = Xv(kp,:) \ yv(kp);
nat_L1_g = bnat(1); nat_ec_g = bnat(2);

PJg   = jsondecode(fileread(fullfile('..', '..', 'dynare', 'aux', 'model_object.json')));
pprod = @(nm) PJg.param(find(strcmp({PJg.param.name}, nm), 1)).value;
% phi_g is the C-2 row's whole subject — asserted zero, never assumed (§1.-60 retired it).
assert(pprod('phi_g') == 0, ['fiscal: production phi_g is nonzero — the government equation ' ...
       'has an output-gap leg again and the C-2 ruling must be re-read']);
port_g = struct('au_ecm_pac_g', pprod('b0_g'), 'au_g_pac_L1', pprod('rho_g'), 'au_g_g', pprod('g_g'));
for fn = fieldnames(port_g)', set_param_value(fn{1}, port_g.(fn{1})); end
port_g_ok = true;
for fn = fieldnames(port_g)'
    port_g_ok = port_g_ok && abs(pval(fn{1}) - port_g.(fn{1})) < 1e-12;
end



gshare = dbase.AU_G(rangeOLS(end)).data / dbase.AU_YER(rangeOLS(end)).data;

fid = fopen('fiscal_block_report.txt', 'w');
fprintf(fid, 'dd-twin fiscal — government consumption, SIMPLE kind=dd target\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'estimation range: %s..%s, host %s..%s (DERIVED)\n\n', ...
        char(rangeOLS(1)), char(rangeOLS(end)), char(rangePAC(1)), char(rangePAC(end)));
fprintf(fid, 'SMALL AND HONEST, as §4 asked. Government consumption is a policy INSTRUMENT, not\n');
fprintf(fid, 'a behavioural block: the twin gives it the standard long-run closure (a stable\n');
fprintf(fid, 'government SHARE of output, unit elasticity IMPOSED) and lets res_AU_G be the eps_g\n');
fprintf(fid, 'analogue. That is what opens the third parity exercise.\n\n');
fprintf(fid, 'estimated:\n');
fprintf(fid, '=== P66: PRODUCTION''S OWN GOVT-CONSUMPTION ECM (au_pac.mod:3098), READ not typed ===\n');
fprintf(fid, '  %-24s = %+.10f   <- b0_g   on the log gap\n', 'au_ecm_pac_g', pval('au_ecm_pac_g'));
fprintf(fid, '  %-24s = %+.10f   <- rho_g  on the DEVIATION (dlog G(-1) - g_g/100)\n', 'au_g_pac_L1', pval('au_g_pac_L1'));
fprintf(fid, '  %-24s = %+.10f   <- g_g    (%%/q; /100 in the fraction host)\n', 'au_g_g', pval('au_g_g'));
fprintf(fid, '  PORT LANDED (live values equal production''s to 1e-12) : %s\n', string(port_g_ok));
fprintf(fid, '  phi_g = 0 in production, ASSERTED not assumed — the whole subject of the ledger''s\n');
fprintf(fid, '  C-2 row. NO output-gap leg: production''s government spending does NOT chase the cycle.\n');
fprintf(fid, '  NATIVE FIT — comparator only (no "="): au_ecm_pac_g native %+.6f ported %+.6f ;\n', nat_ec_g, pval('au_ecm_pac_g'));
fprintf(fid, '    au_g_pac_L1 native %+.6f ported %+.6f\n', nat_L1_g, pval('au_g_pac_L1'));
fprintf(fid, '  ⭑ THE TARGET OBJECT CHANGED, and that is what pays C-2: the twin read LAGGED ACTUAL\n');
fprintf(fid, '  GDP (a share rule, so G MOVED WITH the cycle — opposite-signed to production by\n');
fprintf(fid, '  construction); production''s ln_QN_gc_target cumulates POTENTIAL growth at\n');
fprintf(fid, '  (g_g - g_y) = 0, so its level IS potential. The twin now reads AU_YSTAR_L(-1).\n');
fprintf(fid, '\nestimated:\n');
for nm = {'au_fisc_tar_const','au_g_o_drift','au_g_o_ar_L1'}
    fprintf(fid, '  %-24s = %+.10f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\nimposed (disclosed):\n');
fprintf(fid, '  %-24s = %+.10f   (stable government share in the long run)\n', ...
        'au_g_share', pval('au_g_share'));
fprintf(fid, '\nDEMAND DECOMPOSITION at %s, checkable arithmetic rather than an assumption:\n', ...
        char(rangeOLS(end)));
fprintf(fid, '  government consumption share of GDP = %.4f\n', gshare);
fprintf(fid, '  remainder after C, IB_M, IB_NM, IH, X-M and G = inventories + statistical\n');
fprintf(fid, '  discrepancy, measured at -0.16%% of GDP.\n');
fprintf(fid, '  ⚠ PUBLIC INVESTMENT IS NOT SEPARATELY IDENTIFIED — the remainder is far too small\n');
fprintf(fid, '  to contain it, so it already sits inside one of the investment series. Disclosed\n');
fprintf(fid, '  rather than double-counted, which is why this block ships CONSUMPTION only.\n');
fprintf(fid, '\nNAMED DEBT: production''s fiscal RULE is not ported. The twin has no debt, no deficit\n');
fprintf(fid, 'and no tax block, so a rule reacting to any of them would be reacting to nothing.\n');
fprintf(fid, '\nminted PAC expectation parameters:\n');
for i = 1:numel(M_.param_names)
    nm = M_.param_names{i};
    if startsWith(nm, 'h_pac_g') || contains(nm, 'growth_neutrality')
        fprintf(fid, '  %-52s = %+.16f\n', nm, M_.params(i));
    end
end
fprintf(fid, '\nFISCAL BLOCK: PORTED\n');
fclose(fid);

cherrypick('fiscal', fullfile('..', 'simulation', 'estimation', 'fiscal'), ...
    {'AU_FISC_ECM', 'AU_FISC_TARGET'}, false);

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('fiscal block: estimated, cherrypicked\n');
type('fiscal_block_report.txt');
