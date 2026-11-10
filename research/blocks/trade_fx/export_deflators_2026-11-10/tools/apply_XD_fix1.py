# apply_XD_fix1.py --root <repo> -- programme XD, pilot fix 1 (XDL1 aborted at prices.m's pac.estimate.nls('AU_PRICE_PAC'): Dynare's
# dynamic_set_auxiliary_series needs AU_P_BULK_XD_L / AU_P_PCM_XD_L for their (-2) lags, and the XD section that writes them runs LATER).
# The XD HISTORIES (the four A$ drivers, each type's inflation, level and target on the .mod placeholder weights) are written BEFORE the PAC
# estimation; the XD section re-derives them with the estimated weights. Asserted once.
import sys, os
root = sys.argv[sys.argv.index('--root') + 1]; rel = 'auspac/blocks/prices.m'; p = os.path.join(root, rel); t = open(p, encoding='utf-8').read()
o = "% PAC host by NLS on the composite target.\n"
assert t.count(o) == 1, 'apply_XD_fix1: anchor'
n = """% ⭐ PROGRAMME XD (row XD1, register §1.-1166), pilot fix 1: the XD HISTORIES go on dbase BEFORE any pac.estimate -- the joint block's
% dynamic_set_auxiliary_series reads the (-2) lags of the A$ drivers (XDL1 aborted here). The four A$ drivers (prices.mod's identities, the same
% series as the XD section), each type's inflation and level from data/export_prices_by_type_q.csv, and its target on the .mod PLACEHOLDER weights;
% the XD section after ROW DF re-derives every one with the estimated weights and writes the residuals.
xe_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'export_prices_by_type_q.csv'), 'CommentStyle', '#', 'TextType', 'string'), 'export_prices_by_type_q.csv');
xe_k = str2double(extractBefore(xe_T.date, 'Q'))*4 + str2double(extractAfter(xe_T.date, 'Q')) - 1;
xe_lv = @(col) arrayfun(@(k) h2a_pick(xe_T.(col), xe_k, k), h2a_kr);
xe_g = @(nm) dbase.(nm).data;
xe_rw = 100*log(xe_g('AU_PQ')) + xe_g('AU_S_GAP') + xe_g('AU_S_BAR') + 100*xe_g('AU_XUSD_W');
xe_q = xe_g('AU_P_QNM_L');
xe_drv = struct('BULK', 100*(xe_g('AU_PCOM_L') + xe_g('AU_PBULK_W')) + xe_rw, 'COM', 100*xe_g('AU_PCOM_L') + xe_rw, ...
                'FARM', xe_g('AU_P_FARM_USD_L') + xe_rw, 'PCM', xe_q + xe_g('AU_PCM_AUD_L') - xe_g('AU_PQ_NM_CYC'));
for xe_c = fieldnames(xe_drv)', dbase.(['AU_P_' xe_c{1} '_XD_L']) = dseries(xe_drv.(xe_c{1}), dbase.dates(1), ['AU_P_' xe_c{1} '_XD_L']); end
xe_spec = {'XRES', 'p_xres', {'BULK'}, {'au_pxr_wb'}; 'XAG', 'p_xag', {'FARM', 'PCM'}, {'au_pxa_wf', 'au_pxa_wc'}; ...
           'XNR', 'p_xnr', {'PCM', 'COM', 'FARM'}, {'au_pxn_wc', 'au_pxn_wm', 'au_pxn_wf'}};
for xe_s = 1:size(xe_spec, 1)
    xe_a = 100*log(xe_lv(xe_spec{xe_s, 2})); xe_nm = xe_spec{xe_s, 1};
    xe_star = xe_q; for j = 1:numel(xe_spec{xe_s, 3}), xe_star = xe_star + pval(xe_spec{xe_s, 4}{j})*(xe_drv.(xe_spec{xe_s, 3}{j}) - xe_q); end
    dbase.(['AU_PI_' xe_nm]) = dseries([NaN; diff(xe_a)], dbase.dates(1), ['AU_PI_' xe_nm]);
    dbase.(['AU_P_' xe_nm '_L']) = dseries(xe_a - dbase.AU_P_STAR_L.data, dbase.dates(1), ['AU_P_' xe_nm '_L']);
    dbase.(['AU_P_' xe_nm '_STAR_L']) = dseries(xe_star, dbase.dates(1), ['AU_P_' xe_nm '_STAR_L']);
    dbase.(['res_AU_PI_' xe_nm]) = dseries(zeros(dbase.nobs, 1), dbase.dates(1), ['res_AU_PI_' xe_nm]);
end

"""
t = t.replace(o, n + o); open(p, 'w', encoding='utf-8').write(t); print('apply_XD_fix1: prices.m: 1 edit')
