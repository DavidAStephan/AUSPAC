% nl2_a3_t0 -- ROW NL2-A3 Tier 0: the EXACT non-market IO-content level against the RECORD's
% recorded (growth-form) AU_Q_NMK_DEM_L, decomposed by leg, on HISTORY (dbase_updated, NO MODEL
% CHANGE) and on the R0 no-shock projection (CWD auspac/model, mirrors nl2_a2_t0.m / nl_baseline_snap.m).
% S = au_n_cnr*(HH_COR - C_RK) + au_n_crent*C_RK*e^{chi_csup*YDW} + au_n_ib*IB_NM + phi_mcapex_nmk*IB_M
%   + au_n_ih*IH + au_w_nm_g*G + au_n_gi*IG + au_n_xoth*X_NR + au_n_xres*X_RES        (SPEC_NL2-A3.md Sec.0)
% C_RK = AU_Q_DW*exp(-AU_YHAT_DW_GAP)/au_od_rent, au_od_rent = dw_c/s_crent_val (the IO bridge, DATA).
% The exact object's GROWTH is w*diff(log(S)); the record's is diff(AU_Q_NMK_DEM_L) (its own
% cumulant). Neither model nor data is touched here -- au_od_rent and all au_n_*/au_w_* legs are
% READ from the CURRENT (pre-row) compiled model and the IO bridge CSV, exactly as build_sector_layer.m
% and the retired supply.m history block already read them.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'nl2_a3: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 200; out = fullfile(fileparts(root), 'research', 'model_build/programmes/nonlinear_scope_2026-09-26', 'nl2_a3_t0.txt');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P = @(n) M_.params(find(strcmp(M_.param_names, n), 1));

% ---- au_od_rent, READ from the IO bridge CSV (the SAME regex build_sector_layer.m:140-142 and
% the retired supply.m history block use -- NOT typed, NOT read from the pre-row model, which has
% no au_od_rent parameter yet).
bw = @(nm) str2double(regexp(fileread(fullfile(fileparts(root), 'data', 'io_bridge_coefficients.csv')), ...
    ['(?m)^' nm ',([-+0-9.eE]+),'], 'tokens', 'once'));
assert(bw('dw_cnr') == 0, 'nl2_a3_t0: dw_cnr ~= 0 -- dw_c/s_crent_val is no longer the rent content');
od_rent = bw('dw_c') / bw('s_crent_val');

% ---- HISTORY (dbase_updated.mat, no compile needed for this half) ---------------------------
db = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
g = @(nm) db.(nm).data;
QDW = g('AU_Q_DW'); YDW = g('AU_YHAT_DW_GAP');
CRK = QDW.*exp(-YDW)/od_rent;
legnames = {'cnr', 'crent', 'ib_nm', 'ib_m', 'ih', 'g', 'ig', 'x_nr', 'x_res'};
% ⛔ legval takes its OWN accessor (gg) rather than closing over a fixed one: the same formula is
% called against dbase HISTORY (g) and the R0 PROJECTION (sg) below, and a closure captured at
% definition time would silently re-read HISTORY for the projection legs (trap 22's class).
legval = @(YDW, CRK, HHCOR, gg) { ...
    P('au_n_cnr')*(HHCOR - CRK); ...
    P('au_n_crent')*CRK.*exp(P('au_chi_csup')*YDW); ...
    P('au_n_ib')*gg('AU_IB_NM'); ...
    P('au_phi_mcapex_nmk')*gg('AU_IB_M'); ...
    P('au_n_ih')*gg('AU_IH'); ...
    P('au_w_nm_g')*gg('AU_G'); ...
    P('au_n_gi')*gg('AU_IG'); ...
    P('au_n_xoth')*gg('AU_X_NR'); ...
    P('au_n_xres')*gg('AU_X_RES') };
Lh = legval(YDW, CRK, g('AU_HH_COR'), g);
Sh = zeros(size(QDW)); for k = 1:numel(Lh), Sh = Sh + Lh{k}; end
ok = isfinite(Sh);
w = P('au_w_qn_nmk');
exactL   = w*log(Sh);
recordL  = g('AU_Q_NMK_DEM_L');
dexact   = [NaN; diff(exactL)];
drecord  = [NaN; diff(recordL)];
d1 = find(isfinite(dexact) & isfinite(drecord), 1); d2 = find(isfinite(dexact) & isfinite(drecord), 1, 'last');
cumh = cumsum(dexact(d1:d2) - drecord(d1:d2), 'omitnan');
fprintf(fid, 'nl2_a3_t0 | %s | model %s | au_od_rent (IO bridge) %.6f\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), ...
        strtrim(evalc('system(''git hash-object consumption_joint.mod'');')), od_rent);
fprintf(fid, '\nHISTORY (dbase_updated, %s..%s, %d quarters): cumulative log-level difference, exact minus record\n', ...
        char(db.dates(d1)), char(db.dates(d2)), sum(isfinite(dexact(d1:d2) - drecord(d1:d2))));
fprintf(fid, '  at start / quarter 40 / quarter 80 / last: %+.4f / %+.4f / %+.4f / %+.4f (x100, log pts)\n', ...
        100*cumh(1), 100*cumh(min(40, numel(cumh))), 100*cumh(min(80, numel(cumh))), 100*cumh(end));
fprintf(fid, '  S at launch (last finite): %.2f $bn; leg shares of S (%%):\n', Sh(find(ok, 1, 'last')));
iL = find(ok, 1, 'last');
for k = 1:numel(Lh)
    fprintf(fid, '    %-8s %8.2f $bn  (%5.2f %% of S)\n', legnames{k}, Lh{k}(iL), 100*Lh{k}(iL)/Sh(iL));
end

% ---- R0 NO-SHOCK PROJECTION (T=200), the base path this row will run against ------------------
[initB, innov0B, exonB, lastB] = auspac_baseline(T); s0 = simul_backward_model(initB, T, innov0B); rs = (lastB+1):(lastB+T);
sg = @(nm) s0.(nm)(rs).data;
YDWp = sg('AU_YHAT_DW_GAP'); QDWp = sg('AU_Q_DW');
CRKp = QDWp.*exp(-YDWp)/od_rent;
Lp = legval(YDWp, CRKp, sg('AU_HH_COR'), sg);
Sp = zeros(T, 1); for k = 1:numel(Lp), Sp = Sp + Lp{k}; end
exactLp  = w*log(Sp);
recordLp = sg('AU_Q_NMK_DEM_L');
dexp = [exactLp(1) - w*log(Sh(iL)); diff(exactLp)];
drecp = [recordLp(1) - recordL(iL); diff(recordLp)];
cump = cumsum(dexp - drecp);
Q = [1 4 8 20 40 100 200];
qlab = arrayfun(@(q) sprintf('Q%d', q), Q, 'UniformOutput', false);
fprintf(fid, '\nR0 NO-SHOCK PROJECTION (T=200), launched off the record''s last history quarter:\n');
fprintf(fid, '  quarter:                                   %s\n', sprintf(' %8s', qlab{:}));
fprintf(fid, '  exact per-quarter growth w*dlogS (x100)     %s\n', sprintf(' %+8.4f', 100*dexp(Q)));
fprintf(fid, '  record per-quarter growth (x100)            %s\n', sprintf(' %+8.4f', 100*drecp(Q)));
fprintf(fid, '  cumulative log-level difference (x100)      %s\n', sprintf(' %+8.4f', 100*cump(Q)));
fprintf(fid, '\n  BY LEG, cumulative dlog(S) contribution at Q200 (w*a_j*dlog(leg_j) summed, x100):\n');
for k = 1:numel(Lp)
    dl = [log(Lp{k}(1)/Lh{k}(iL)); diff(log(Lp{k}))];
    contrib = w*(Lp{k}./Sp).*dl;
    fprintf(fid, '    %-8s %+8.4f\n', legnames{k}, 100*sum(contrib));
end
fprintf(fid, '\n  the carrier PREDICTED (SPEC P3) is the rent-base leg (crent/cnr, the C_RENT_K/HH_COR split) --\n');
fprintf(fid, '  compare its row above against the other legs'' rows.\n');
fprintf(fid, '\nNL2 A3 T0: DONE\n'); fprintf('nl2_a3 -> %s\n', out);
