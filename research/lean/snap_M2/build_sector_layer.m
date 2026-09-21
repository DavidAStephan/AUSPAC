% build_sector_layer -- STAGE M1 (register 1.-510): the HISTORY of the five sector value-added levels, their add-factors and the wedge to GDP.
% RUN BY run_pilot AFTER THE LAST BLOCK, because it reads series every block writes (AU_QNM_CYC mining, AU_Q_NMK_L fiscal, the supply gaps).
% Reads data/sector_va_panel.csv (ABS 5206 T6, built by data/build_sector_va_panel.m) and dd_twin/data/dbase_updated.mat; writes back to it.
% ⛔ NOTHING IS ESTIMATED OR TYPED: au_kappa_qh and au_w_qn_nm are READ from the compiled production model, as the supply block reads them.
here = fileparts(mfilename('fullpath')); root = fileparts(here);
dbase = dseries(fullfile(here, 'dbase_updated.mat'));
P = readtable(fullfile(fileparts(root), 'data', 'sector_va_panel.csv'), 'TextType', 'string');
PJ = jsondecode(fileread(fullfile(fileparts(root), 'dynare', 'aux', 'model_object.json')));
pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;
kqh = pprod('kappa_qh'); wnm = pprod('w_qn_nm');
n = dbase.nobs; d0 = dbase.dates(1);
% the panel's quarter, as a dseries date string, -> row of dbase
pd = datetime(P.date, 'InputFormat', 'yyyy-MM-dd'); pq = string(year(pd)) + "Q" + string(quarter(pd));
dq = strings(n, 1); for i = 1:n, dq(i) = string(strtrim(char(dbase.dates(i)))); end
[tf, loc] = ismember(dq, pq);
assert(sum(tf) >= 120, 'build_sector_layer: only %d dbase quarters found in the ABS panel', sum(tf));
col = @(nm) local_col(P.(nm), tf, loc, n) / 1000;                 % $m -> $bn, the units of AU_YER
QM = col('q_mining'); QNM = col('q_market'); QNMK = col('q_nonmarket'); QDW = col('q_dwellings'); QAG = col('q_ag');
g = @(nm) dbase.(nm).data;
lag1 = @(x) [NaN; x(1:end-1)];
lawM   = g('AU_QNM_CYC') + g('AU_QM_TREND') + (1 - pprod('kappa_qk_m'))*(g('AU_ELS_L') - g('AU_QM_TREND')) + g('AU_QM_GAP');   % the labour leg at 1-kappa_qk_m (= au_x_qm_leff, READ)
lawNM  = g('AU_QN_NM_L') + g('AU_YHAT_NM_DEM')/wnm;
lawNMK = g('AU_Q_NMK_L');
lawDW  = kqh*lag1(g('AU_KDW_L')) + (1-kqh)*g('AU_ELS_L') + g('AU_YHAT_DW_GAP');
lawAG  = g('AU_ELS_L') + g('AU_YHAT_AG_GAP');
S = {'AU_Q_M', QM, lawM, 'AU_QADJ_M'; 'AU_Q_NM', QNM, lawNM, 'AU_QADJ_NM'; 'AU_Q_NMK', QNMK, lawNMK, 'AU_QADJ_NMK'; ...
     'AU_Q_DW', QDW, lawDW, 'AU_QADJ_DW'; 'AU_Q_AG', QAG, lawAG, 'AU_QADJ_AG'};
tot = zeros(n, 1);
fprintf('build_sector_layer: sector | finite quarters | add-factor first/last | its slope over the last 40 q (%%/q; ~0 means the LAW carries the sector''s trend)\n');
for k = 1:size(S, 1)
    q = S{k, 2}; adj = log(q) - S{k, 3}; ok = isfinite(adj);
    q(~ok) = NaN; adj(~ok) = NaN;
    assert(sum(ok) >= 100, 'build_sector_layer: %s has only %d finite quarters', S{k, 1}, sum(ok));
    dbase.(S{k, 1}) = dseries(q,   d0, S{k, 1});
    dbase.(S{k, 4}) = dseries(adj, d0, S{k, 4});
    i1 = find(ok, 1); i2 = find(ok, 1, 'last'); sl = 100*(adj(i2) - adj(max(i1, i2-40)))/min(40, i2-i1);
    fprintf('  %-9s %3d  adj %+9.5f .. %+9.5f   slope %+8.4f\n', S{k, 1}, sum(ok), adj(i1), adj(i2), sl);
    tot = tot + q;
end
wedge = g('AU_YER') - tot;
dbase.AU_Q_WEDGE = dseries(wedge, d0, 'AU_Q_WEDGE');
okw = isfinite(wedge); i2 = find(okw, 1, 'last');
fprintf('  wedge (GDP - five sectors): %.3f $bn = %.3f %% of GDP at %s; sample range %.2f .. %.2f %% of GDP\n', wedge(i2), 100*wedge(i2)/dbase.AU_YER.data(i2), ...
        char(dbase.dates(i2)), 100*min(wedge(okw)./dbase.AU_YER.data(okw)), 100*max(wedge(okw)./dbase.AU_YER.data(okw)));
assert(all(wedge(okw)./dbase.AU_YER.data(okw) > 0.02 & wedge(okw)./dbase.AU_YER.data(okw) < 0.12), ...
       'build_sector_layer: GDP - GVA is outside 2..12 %% of GDP somewhere -- units or a wrong sector column');
dbase.save(fullfile(here, 'dbase_updated'), 'mat');
fprintf('build_sector_layer: five sector levels, five add-factors and the wedge written to dbase_updated\n');

function v = local_col(x, tf, loc, n)
v = nan(n, 1); v(tf) = double(x(loc(tf)));
end
