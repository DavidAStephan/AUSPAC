function apply_tg_history(root)
% apply_tg_history -- ROW SP.J (R238, register §1.-849/-850; research/model_build/programmes/simulation_properties_2026-10-13/PREREG_SP_J.md).
% apply_tg_income (ROW DH5.2) adds the residents' real trading gain to the household income anchor at the JOINT level only, so AU_HH_OCOR_L's
% HISTORY (the consumption block's dyn_ols fit const + log YPOT(-1)) never carried it and the inverted residual res_AU_HH_OCOR cancelled it
% exactly (corr -0.99, §1.-821/-848). Run by run_pilot.m BEFORE the fiscal block (which hand-builds identity histories from log C - OCOR_L),
% this adds the lagged gains term, re-centred on its sample mean, to that history: the residual becomes the constant -mean, and the term is
% zero at the launch quarter by construction (au_tg_rp0 is the launch relative price), so the launch level is unchanged. The import-cost term
% (apply_import_income_gap) is zero on history by construction. Same formula and inputs as apply_tg_income: au_tg_res = 1 - phi_fo (READ from
% auspac/ported/model_object.json, as blocks/financial.m ports au_phi_fo), the launch row = the last finite AU_IB_M.
% GUARD: OCOR - log YPOT(-1) must be constant over the fitted rows (the block's exact fit) -- a second application fails.
PJ = jsondecode(fileread(fullfile(root, 'ported', 'model_object.json'))); phi = PJ.param(strcmp({PJ.param.name}, 'phi_fo')).value;
f = fullfile(root, 'data', 'dbase_updated.mat'); S = load(f); nm = cellstr(strtrim(string(S.NAMES__))); col = @(v) S.DATA__(:, strcmp(nm, v));
oc = col('AU_HH_OCOR_L'); yp = col('AU_HH_YPOT'); dfit = oc - log([NaN; yp(1:end-1)]); okf = isfinite(dfit);
assert(max(dfit(okf)) - min(dfit(okf)) < 1e-8, 'apply_tg_history: AU_HH_OCOR_L is not the block''s exact fit (range %.2e) -- already applied, or the block changed', max(dfit(okf)) - min(dfit(okf)));
pc = exp((col('AU_P_C_L') + col('AU_P_STAR_L') + col('AU_PADJ_C'))/100); rp = col('AU_VN_M')./(col('AU_Q_M').*pc);
k = find(isfinite(col('AU_IB_M')), 1, 'last'); rp0 = rp(k); assert(isfinite(rp0) && rp0 > 0, 'apply_tg_history: no launch relative price');
tg = log(1 + (1 - phi)*(col('AU_VN_M')./pc - rp0*col('AU_Q_M'))./yp); tgl = [NaN; tg(1:end-1)];
ok = okf & isfinite(tgl); m = mean(tgl(ok)); add = zeros(size(oc)); add(ok) = tgl(ok) - m;
S.DATA__(:, strcmp(nm, 'AU_HH_OCOR_L')) = oc + add;
save(f, '-struct', 'S');
fprintf('apply_tg_history: AU_HH_OCOR_L history + (TG(-1) - %.6f) on %d rows (phi_fo %.3f, launch rp0 %.6f); the history residual is now the constant %.6f\n', m, sum(ok), phi, rp0, -m);
end
