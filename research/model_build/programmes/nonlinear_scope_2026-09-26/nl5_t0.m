% nl5_t0 -- SPEC_NL5-D.md (research/model_build/programmes/nonlinear_scope_2026-09-26/specs/SPEC_NL5-D.md) Tier 0, "before D2" (§1). CHANGES NO MODEL
% FILE. (a) replays fiscal.m's SCC loop (auspac/blocks/fiscal.m:164-220, read on its own terms first) on the RECORD's
% dbase_updated.mat under the OLD law, D2, D2+D1 and D2+D1+D3. (b) replays the same recursion on R0 (backward) macro paths --
% the no-shock baseline and each LR3 arm (read from lr_probe.m) plus eps_tot_perm and eps_wdr_perm -- held fixed, comparing
% OLD vs NEW (D2+D1+D3) law. (c) prints the spec's STOP verdict. (d) C8's companion-matrix moduli. CWD auspac/model.
% Params are READ from the COMPILED auspac (M_.params, post dynare('consumption_joint',...)), never typed; the one exception is
% au_tp_ss, which the auspac does not declare yet (D1 has not landed), so its placeholder (production's own tp_ss) is READ from
% dynare/aux/model_object.json, exactly as SPEC_NL5-D.md D1 says fiscal.m will port it.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'nl5_t0: CWD must be auspac/model');
root = fileparts(pwd); repo = fileparts(root);
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'blocks'));
global M_ options_ %#ok<NUSED>
T = 200; H = T/2; S = T - 40; ABSF_STOCK = 0.05;
out = fullfile(repo, 'research', 'model_build/programmes/nonlinear_scope_2026-09-26', 'nl5_t0.txt');
fid = fopen(out, 'w'); c1f = onCleanup(@() fclose(fid));
frep = @(varargin) fprintf(fid, varargin{:});
frep('nl5_t0 | %s | SPEC_NL5-D.md Tier 0 | CWD=%s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), pwd);

% ================================================================= PARAMETERS (READ, never typed)
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P = @(n) M_.params(find(strcmp(M_.param_names, n), 1));
par = struct();
par.rho1 = P('au_rho_stab_1'); par.rho2 = P('au_rho_stab_2'); par.kappa = P('au_kappa_wG_stab');
par.a_y = P('au_tauG_ygap'); par.alpha_bG_y = P('au_alpha_bG_y'); par.w_G_ss = P('au_w_G_ss');
par.w_gc = P('au_w_gc'); par.w_gi = P('au_w_gi'); par.w_c = P('au_w_c');
par.w_bG_payg = P('au_w_bG_payg'); par.w_bG_cit = P('au_w_bG_cit');
par.chi_cit = P('au_chi_cit_gdp'); par.chi_roy = P('au_chi_roy_gdp');
par.rho_i = P('au_rho_i_asset'); par.rho_tau_CIT = P('au_rho_tau_CIT'); par.cit_ygap = P('au_cit_ygap');
par.g_y = P('au_g_y'); par.pi_ss = P('au_pi_ss'); par.i_ss = P('au_i_ss');
par.rho_tr = P('au_rho_tr'); par.alpha_tr_tauG = P('au_alpha_tr_tauG'); par.tau_G_ss = P('au_tau_G_ss');
par.norm = P('au_pcom_norm');
par.ero = exp(-(par.g_y + par.pi_ss)/100);   % D_ss
% ⭐ AU_G_QNM (the varexo the spend leg's dedrift reads) is NOT one constant across history and the projection:
% history is production's 0.75 %/q (fiscal.m:132-138 seam-asserts this), but auspac_baseline.m:917 sets it to the
% auspac's OWN BGP (100*(g_EFF+g_LSUP) = au_g_y) on the 'bgp' (trend-on) forward path -- fiscal.m's own comment names
% this exact discontinuity ("0.75 history -> the BGP on the projection"). History's run_scc_hist reads the historical
% constant (par.gg, from AU_G_QNM's own history below); the forward run_scc_fwd must read par.gg_fwd instead.
par.gg_fwd = par.g_y/100;

% au_tp_ss does not exist in the compiled auspac yet (D1 not landed) -- READ production's own tp_ss,
% exactly what fiscal.m's D1 edit will port (e7map gains 'tp_ss','au_tp_ss', precedent au_i_ss).
PJ = jsondecode(fileread(fullfile(repo, 'dynare', 'aux', 'model_object.json')));
pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;
par.tp_ss = pprod('tp_ss');

frep('PARAMS (M_.params of the compiled auspac; au_tp_ss from production tp_ss, D1 precedent):\n');
frep('  rho1=%.6g rho2=%.6g kappa=%.6g a_y=%.6g alpha_bG_y=%.6g w_G_ss=%.6g w_gc=%.6g w_gi=%.6g\n', ...
     par.rho1, par.rho2, par.kappa, par.a_y, par.alpha_bG_y, par.w_G_ss, par.w_gc, par.w_gi);
frep('  chi_cit=%.6g chi_roy=%.6g au_pcom_norm=%.7g g_y=%.6g pi_ss=%.6g i_ss=%.6g tp_ss=%.6g D_ss=%.10g\n', ...
     par.chi_cit, par.chi_roy, par.norm, par.g_y, par.pi_ss, par.i_ss, par.tp_ss, par.ero);
% cross-check against SPEC_NL5-D.md §0's "Live values" line (never loosen a tolerance on mismatch -- STOP instead)
spec_live = {'g_y',par.g_y,0.55262; 'pi_ss',par.pi_ss,0.625; 'i_ss',par.i_ss,1.0491; 'tp_ss',par.tp_ss,0.3; ...
             'w_G_ss',par.w_G_ss,-0.9; 'rho1',par.rho1,0.1; 'rho2',par.rho2,0.1; 'kappa',par.kappa,0.25; ...
             'a_y',par.a_y,0.05; 'alpha_bG_y',par.alpha_bG_y,0.3; 'w_gc',par.w_gc,0.20; 'w_gi',par.w_gi,0.04; ...
             'chi_cit',par.chi_cit,0.011; 'chi_roy',par.chi_roy,0.009; 'au_pcom_norm',par.norm,3.98497};
worst = 0; worstn = '';
for k = 1:size(spec_live,1)
    d = abs(spec_live{k,2} - spec_live{k,3});
    if d > worst, worst = d; worstn = spec_live{k,1}; end
end
frep('  spec §0 Live-values cross-check: worst |diff| %.3e on %s\n', worst, worstn);
assert(worst < 1e-3, 'nl5_t0: compiled param diverges from SPEC_NL5-D.md §0 Live values on %s (|diff| %.3e) -- STOP, do not proceed on stale numbers', worstn, worst);

% ================================================================= PART (a): HISTORY REPLAY
frep('\n================================================================================\nT0(a) HISTORY REPLAY (fiscal.m:164-220, the record dbase_updated.mat)\n');
db = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
nT = db.nobs;
Ein = {'AU_I10Y_GAP','AU_Y_GAP','AU_TAU_GST_GAP','AU_TAU_PAYG_GAP','AU_PCOM_L','AU_HH_COR','AU_IB','AU_IH','AU_G','AU_IG'};
Eh = struct(); for k = 1:numel(Ein), Eh.(regexprep(Ein{k}, '^AU_', '')) = db.(Ein{k}).data; end
okw = true(nT,1); for k = 1:numel(Ein), okw = okw & isfinite(db.(Ein{k}).data); end
okw(2:end) = okw(2:end) & okw(1:end-1); okw(1) = false;
t0 = find(okw, 1, 'first'); t1 = find(okw, 1, 'last');
frep('C2(a/b): window %s..%s (spec: 1993Q2..2025Q4)\n', char(db.dates(t0)), char(db.dates(t1)));
assert(strcmp(char(db.dates(t0)), '1993Q2') && strcmp(char(db.dates(t1)), '2025Q4'), ...
       'nl5_t0: C2 FAILED -- window is not 1993Q2..2025Q4');

Eh.YEN = db.AU_YEN.data; Eh.SHE_G = db.AU_SHE_G.data; Eh.SHE_IG = db.AU_SHE_IG.data;
Eh.GOS_M = db.AU_GOS_M.data; Eh.VN_M = db.AU_VN_M.data; Eh.YER = db.AU_YER.data;
assert(all(isfinite(Eh.YEN(t0:t1))), 'nl5_t0: AU_YEN not finite over the fiscal window');
assert(all(isfinite(Eh.YER(t0:t1))), 'nl5_t0: AU_YER not finite over the fiscal window');
assert(isnan(Eh.YEN(t0-1)), 'nl5_t0 C-SEED: AU_YEN now exists at t0-1 -- remove the seed-quarter D_ss special case');
assert(all(isfinite(Eh.SHE_G(t0:t1))) && all(isfinite(Eh.SHE_IG(t0:t1))), 'nl5_t0: AU_SHE_G/IG not finite on the window');
assert(all(isfinite(Eh.GOS_M(t0:t1))) && all(isfinite(Eh.VN_M(t0:t1))), 'nl5_t0: AU_GOS_M/AU_VN_M not finite on the window');
pitar = db.AU_PITAR_DEV.data;
assert(max(abs(pitar(t0:t1))) < 1e-12, 'nl5_t0: AU_PITAR_DEV is not identically zero on history');
gqh = db.AU_G_QNM.data; gqh = gqh(isfinite(gqh));
assert(max(abs(gqh - gqh(1))) < 1e-12, 'nl5_t0: AU_G_QNM history is not one constant');
par.gg = gqh(1)/100;

% launch constants (D2 launch-zero base; D3 exact-netting base, REVISION 1 seed-quarter form)
par.au_she_gx0 = Eh.SHE_G(t1) + Eh.SHE_IG(t1);
% D2v (R104 option (a), "D2 in volumes at launch relative prices"): RS_t = (AU_G_t+AU_IG_t)/AU_YER_t, the REAL
% (chain-volume) spending share, launch-zeroed the same way as D2's nominal SHE_GX. UNIT CHECK, not assumed:
% consumption_joint.mod:3153 "AU_YER = AU_HH_COR+AU_IB_M+AU_IB_NM+AU_IH+AU_X-AU_M+AU_G+AU_IG+..." is a DIRECT
% additive identity, so AU_G, AU_IG and AU_YER are the SAME unit class ($bn chain-volume) -- confirmed by reading
% the equation, not assumed. This is the model's own volume analogue of AU_SHE_G/AU_SHE_IG's nominal AU_EN_G/AU_YEN
% (consumption_joint.mod:3263-3267).
par.RS_T = (Eh.G(t1) + Eh.IG(t1)) / Eh.YER(t1);
par.s_vn0 = Eh.VN_M(t1)/Eh.YEN(t1);
par.chi_cit_p = par.chi_cit/par.s_vn0; par.chi_roy_p = par.chi_roy/par.s_vn0;
par.s_g0 = Eh.GOS_M(t1)/Eh.YEN(t1) - par.s_vn0*(Eh.PCOM_L(t1) - par.norm);
par.s_v0 = Eh.VN_M(t1-1)/Eh.YEN(t1-1) - par.s_vn0*(Eh.PCOM_L(t1-1) - par.norm);
revOld_T = par.chi_cit*100*(Eh.PCOM_L(t1)-par.norm) + par.chi_roy*100*(Eh.PCOM_L(t1-1)-par.norm);
revNew_T = par.chi_cit_p*100*(Eh.GOS_M(t1)/Eh.YEN(t1) - par.s_g0) + par.chi_roy_p*100*(Eh.VN_M(t1-1)/Eh.YEN(t1-1) - par.s_v0);
frep('C4: SHE_GX(T)-au_she_gx0=%.3e (must be 0 by construction) | REV_new(T)-REV_old(T)=%.3e (<=1e-12) | s_vn0=%.6f in (0.02,0.40)=%s\n', ...
     Eh.SHE_G(t1)+Eh.SHE_IG(t1)-par.au_she_gx0, revNew_T-revOld_T, par.s_vn0, string(par.s_vn0 > 0.02 && par.s_vn0 < 0.40));
assert(abs(revNew_T - revOld_T) < 1e-12, 'nl5_t0: C4 FAILED -- REV_new(T) does not equal REV_old(T)');
assert(par.s_vn0 > 0.02 && par.s_vn0 < 0.40, 'nl5_t0: C4 FAILED -- s_vn0 outside (0.02,0.40)');

optOld = struct('spend', 'old', 'D1', false, 'D3', false);
optD2  = struct('spend', 'D2',  'D1', false, 'D3', false);
optD21 = struct('spend', 'D2',  'D1', true,  'D3', false);
optAll = struct('spend', 'D2',  'D1', true,  'D3', true);
Rold = run_scc_hist(Eh, t0, t1, nT, par, optOld);
RD2  = run_scc_hist(Eh, t0, t1, nT, par, optD2);
RD21 = run_scc_hist(Eh, t0, t1, nT, par, optD21);
Rall = run_scc_hist(Eh, t0, t1, nT, par, optAll);

% CONTROL C1 -- the OLD-law replay must reproduce the RECORD to <=1e-10. Inputs only: iG/tCIT/rev/etc are
% RECOMPUTED here from AU_I10Y_GAP/AU_Y_GAP/AU_PCOM_L, never read back from the fiscal columns being checked.
chk = @(nm, mine) max(abs(mine(t0:t1) - db.(nm).data(t0:t1)));
d_bG = chk('AU_B_G', Rold.bG); d_tG = chk('AU_TAU_G_GAP', Rold.tG); d_wG = chk('AU_W_G_GAP', Rold.wG);
d_tGr = chk('AU_TAU_G_RES', Rold.tGr); d_wGr = chk('AU_W_G_RES', Rold.wGr); d_trH = chk('AU_TR_H_FISC', Rold.trH);
frep('C1 OLD-LAW REPLAY vs RECORD (tol 1e-10): B_G %.3e | TAU_G_GAP %.3e | W_G_GAP %.3e | TAU_G_RES %.3e | W_G_RES %.3e | TR_H_FISC %.3e\n', ...
     d_bG, d_tG, d_wG, d_tGr, d_wGr, d_trH);
c1max = max([d_bG, d_tG, d_wG, d_tGr, d_wGr, d_trH]);
if c1max > 1e-10
    frep('C1 FAILED (max %.3e > 1e-10) -- STOP before any further measurement (rule: never loosen a tolerance).\n', c1max);
    error('nl5_t0: CONTROL C1 FAILED -- the old-law replay does not reproduce the record (max |diff| %.3e); see %s', c1max, out);
end
frep('C1 PASSED.\n');

frep('\nT0(a) LAUNCH VALUES at t1=%s and max|Delta W,TAU| vs OLD over [%s..%s]:\n', ...
     char(db.dates(t1)), char(db.dates(t0)), char(db.dates(t1)));
lawnames = {'OLD','D2','D2+D1','D2+D1+D3'};
Rset = {Rold, RD2, RD21, Rall};
for k = 1:4
    Rk = Rset{k};
    frep('  %-9s | W=%+9.6f TAU=%+9.6f TAU_R=%+9.6f W_R=%+9.6f TR_H=%+9.6f | max|dW|=%.4e max|dTAU|=%.4e max|dTR_H|=%.4e\n', ...
         lawnames{k}, Rk.wG(t1), Rk.tG(t1), Rk.tGr(t1), Rk.wGr(t1), Rk.trH(t1), ...
         max(abs(Rk.wG(t0:t1)-Rold.wG(t0:t1))), max(abs(Rk.tG(t0:t1)-Rold.tG(t0:t1))), max(abs(Rk.trH(t0:t1)-Rold.trH(t0:t1))));
end
frep('  (P0''s ''record''s 24/24 LR3 W_G_GAP PASS'' clause is a claim about lr_neutrality_report.txt, NOT independently\n');
frep('   re-run here -- lr_probe.m was not invoked in this script. See auspac/probes/lr_neutrality_report.txt.)\n');

% ================================================================= PART (b): PATH REPLAY (R0 only)
frep('\n================================================================================\nT0(b) PATH REPLAY (R0 backward, T=%d)\n', T);
[~, sha] = system('git hash-object consumption_joint.mod');
frep('consumption_joint.mod %s\n', strtrim(sha));
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
s0 = simul_backward_model(initB, T, innov0B);
rs = (lastB+1):(lastB+T);

ctab = fileread(fullfile(root, 'probes', 'class_table_report.txt'));
CLS = shock_defs('class');
pintxt = fileread(fullfile(repo, 'dynare', 'pins', 'CURRENT_IRF_PINS.txt'));
tpq = regexp(pintxt, '--\s*([0-9.]+)pp cost-push eps_pQ_nm', 'tokens', 'once'); assert(~isempty(tpq), 'nl5_t0: pQ size');
ttp = regexp(pintxt, '100bp term-prem eps_tp: i_10y\s+peak\s*\+([0-9.]+) %/q @Q1', 'tokens', 'once'); assert(~isempty(ttp), 'nl5_t0: tp size');

A = struct('id', {}, 'wall', {}, 'exo', {}, 'kind', {}, 'size', {}, 'decay', {});
addA = @(A, id, wall, exo, kind, sz, dec) [A, struct('id', id, 'wall', wall, 'exo', {exo}, 'kind', kind, 'size', sz, 'decay', dec)];
tmp = {'eps_c','';'eps_i','';'eps_g','';'eps_s','';'eps_pibar_au','';'eps_ustar','B';'eps_tp','';'eps_pQ_nm',''};
for k = 1:size(tmp,1)
    ix = find(strcmp({CLS.cert}, tmp{k,1}) & strcmp({CLS.arm}, tmp{k,2}), 1);
    assert(~isempty(ix), 'nl5_t0: %s%s not in shock_defs(''class'')', tmp{k,1}, tmp{k,2});
    sh = CLS(ix);
    switch sh.cert
      case 'eps_tp',    sz = str2double(ttp{1});
      case 'eps_pQ_nm', sz = str2double(tpq{1}) / 100;
      otherwise,        sz = parse_imp(ctab, sh.cert, sh.arm);
    end
    idn = sh.cert; if ~isempty(sh.arm), idn = [idn '_' sh.arm]; end
    A = addA(A, idn, 'LR3', sh.exo, sh.kind, sz, sh.decay);
end
ixw = find(strcmp({CLS.cert}, 'eps_tot_perm') & strcmp({CLS.arm}, ''), 1);
assert(~isempty(ixw), 'nl5_t0: eps_tot_perm not in shock_defs(''class'')');
A = addA(A, 'eps_tot_perm', 'REPORT', CLS(ixw).exo, CLS(ixw).kind, parse_imp(ctab, 'eps_tot_perm', ''), CLS(ixw).decay);
A = addA(A, 'eps_wdr_perm', 'REPORT', {'AU_WDR_L'}, 'level', 0.01, NaN);   % lr_probe.m's own LR5 arm
nA = numel(A);
frep('ARMS (%d, 8 LR3 + 2 REPORT: eps_tot_perm, eps_wdr_perm):\n', nA);
for k = 1:nA
    frep('  ARMDEF | %-15s | %-6s | kind=%-5s | size=%.8g | exo={%s}\n', A(k).id, A(k).wall, A(k).kind, A(k).size, strjoin(A(k).exo, ','));
end

PATHS = cell(nA,1); WHY = cell(nA,1);
for k = 1:nA
    X1 = innov0B.data; ok_exo = true;
    for e = 1:numel(A(k).exo)
        ii = find(strcmp(exonB, A(k).exo{e}), 1);
        if isempty(ii), WHY{k} = sprintf('exogenous %s not in the backward model', A(k).exo{e}); ok_exo = false; break, end
        X1(:, ii) = X1(:, ii) + A(k).size * shape_of(A(k), T);
    end
    if ~ok_exo, continue, end
    try
        s1 = simul_backward_model(initB, T, dseries(X1, lastB+1, exonB));
        if all(isfinite(s1.AU_YER(rs).data)), PATHS{k} = s1; else, WHY{k} = 'non-finite GDP path'; end
    catch err
        WHY{k} = ['simul_backward_model threw: ' err.message];
    end
end

% ---- macro-path extraction and the fiscal replay, OLD and NEW law, held on each path's own macro series
seed = struct('bG', s0.AU_B_G(lastB:lastB).data, 'tG', s0.AU_TAU_G_GAP(lastB:lastB).data, ...
              'wG', s0.AU_W_G_GAP(lastB:lastB).data, 'tGr', s0.AU_TAU_G_RES(lastB:lastB).data, ...
              'wGr', s0.AU_W_G_RES(lastB:lastB).data, 'trH', s0.AU_TR_H_FISC(lastB:lastB).data);
frep('\nfwd seed (launch %s): B_G=%.6e TAU_G=%.6e W_G=%.6e TAU_G_RES=%.6e W_G_RES=%.6e TR_H_FISC=%.6e\n', ...
     char(lastB), seed.bG, seed.tG, seed.wG, seed.tGr, seed.wGr, seed.trH);

mkE = @(s) struct('Y_GAP', [s.AU_Y_GAP(lastB:lastB).data; s.AU_Y_GAP(rs).data], ...
                   'PCOM_L', [s.AU_PCOM_L(lastB:lastB).data; s.AU_PCOM_L(rs).data], ...
                   'TAU_GST_GAP', [s.AU_TAU_GST_GAP(lastB:lastB).data; s.AU_TAU_GST_GAP(rs).data], ...
                   'TAU_PAYG_GAP', [s.AU_TAU_PAYG_GAP(lastB:lastB).data; s.AU_TAU_PAYG_GAP(rs).data], ...
                   'TAU_CIT_GAP', [s.AU_TAU_CIT_GAP(lastB:lastB).data; s.AU_TAU_CIT_GAP(rs).data], ...
                   'I_G_GAP', [s.AU_I_G_GAP(lastB:lastB).data; s.AU_I_G_GAP(rs).data], ...
                   'G', [s.AU_G(lastB:lastB).data; s.AU_G(rs).data], 'IG', [s.AU_IG(lastB:lastB).data; s.AU_IG(rs).data], ...
                   'YER', [s.AU_YER(lastB:lastB).data; s.AU_YER(rs).data], ...
                   'YEN', [s.AU_YEN(lastB:lastB).data; s.AU_YEN(rs).data], 'SHE_G', [s.AU_SHE_G(lastB:lastB).data; s.AU_SHE_G(rs).data], ...
                   'SHE_IG', [s.AU_SHE_IG(lastB:lastB).data; s.AU_SHE_IG(rs).data], 'GOS_M', [s.AU_GOS_M(lastB:lastB).data; s.AU_GOS_M(rs).data], ...
                   'VN_M', [s.AU_VN_M(lastB:lastB).data; s.AU_VN_M(rs).data], ...
                   'PITAR_DEV', [s.AU_PITAR_DEV(lastB:lastB).data; s.AU_PITAR_DEV(rs).data]);

E0 = mkE(s0);
assert(max(abs(E0.PITAR_DEV)) < 1e-12, 'nl5_t0: AU_PITAR_DEV is not zero on the R0 baseline -- the fixed-Jss assumption fails');
B0old = run_scc_fwd(E0, T, seed, par, optOld);
B0new = run_scc_fwd(E0, T, seed, par, optAll);

% CONTROL P0 -- the OLD-law forward replay must reproduce the model's own simulated AU_W_G_GAP to <=1e-8
p0diff = max(abs(B0old.wG - s0.AU_W_G_GAP(rs).data));
frep('P0 (baseline): forward OLD-law replay vs simulated AU_W_G_GAP, max|diff| = %.3e (tol 1e-8)\n', p0diff);
if p0diff > 1e-8
    error('nl5_t0: CONTROL P0 FAILED on the baseline -- forward OLD-law replay does not reproduce the R0 simulation (max |diff| %.3e); see %s', p0diff, out);
end

wallids = {A(strcmp({A.wall}, 'LR3')).id};
frep('\nT0(b) LR3 W_G_GAP verdicts, OLD vs NEW (D2+D1+D3) law, deviation from each law''s OWN baseline, %%GDP:\n');
frep('row format: ARM | law | tol | dev@H | dev@S | dev@T | verdict\n');
anyFailNew = false; stopnames = {};
for k = 1:nA
    if isempty(PATHS{k})
        frep('  %-15s | ABSENT | %s\n', A(k).id, WHY{k});
        continue
    end
    Ek = mkE(PATHS{k});
    assert(max(abs(Ek.PITAR_DEV)) < 1e-12, 'nl5_t0: AU_PITAR_DEV moved under arm %s -- the fixed-Jss assumption fails for this arm', A(k).id);
    Kold = run_scc_fwd(Ek, T, seed, par, optOld);
    Knew = run_scc_fwd(Ek, T, seed, par, optAll);
    % sanity: OLD-law replay under the arm must match the model's OWN simulated AU_W_G_GAP for this arm too
    pdk = max(abs(Kold.wG - PATHS{k}.AU_W_G_GAP(rs).data));
    devOld = 100*(Kold.wG - B0old.wG); devNew = 100*(Knew.wG - B0new.wG);
    [vOld, tolOld] = lr3_verdict(devOld, T, H, S, ABSF_STOCK);
    [vNew, tolNew] = lr3_verdict(devNew, T, H, S, ABSF_STOCK);
    frep('  %-15s | OLD (P0 check vs sim: %.2e) | %-6.4f | %+8.4f | %+8.4f | %+8.4f | %s\n', A(k).id, pdk, tolOld, devOld(H), devOld(S), devOld(T), vOld);
    frep('  %-15s | NEW              | %-6.4f | %+8.4f | %+8.4f | %+8.4f | %s\n', '', tolNew, devNew(H), devNew(S), devNew(T), vNew);
    if strcmp(A(k).wall, 'LR3') && (contains(vNew, 'FAIL') || contains(vNew, 'MOVING'))
        anyFailNew = true; stopnames{end+1} = A(k).id; %#ok<AGROW>
    end
end

% |Delta SHE_GX(Q200)| on the baseline
sheGX_launch = par.au_she_gx0;
sheGX_Q200 = s0.AU_SHE_G(rs(T)).data + s0.AU_SHE_IG(rs(T)).data;
dSheGX = abs(sheGX_Q200 - sheGX_launch);
frep('\n|Delta SHE_GX(Q200)| on the baseline: |%.6f - %.6f| = %.6f (STOP if > 0.02)\n', sheGX_Q200, sheGX_launch, dSheGX);

% ================================================================= PART (c): STOP VERDICT
frep('\n================================================================================\nT0(c) STOP VERDICT (SPEC_NL5-D.md §1/§4)\n');
stopSheGX = dSheGX > 0.02;
if anyFailNew || stopSheGX
    frep('STOP: %s%s%s -- R104 required before building D2/D1/D3.\n', ...
         ternary_(anyFailNew, sprintf('LR3 W_G_GAP FAIL/MOVING under the new law on: %s', strjoin(stopnames, ', ')), ''), ...
         ternary_(anyFailNew && stopSheGX, '; ', ''), ...
         ternary_(stopSheGX, sprintf('|Delta SHE_GX(Q200)| = %.6f > 0.02', dSheGX), ''));
else
    frep('NO STOP: no LR3 W_G_GAP row predicted FAIL/MOVING under the new law, and |Delta SHE_GX(Q200)| <= 0.02.\n');
end

% ================================================================= PART (d): C8 -- companion-matrix moduli
frep('\n================================================================================\nT0(d) C8 -- companion matrix M = [a c; -a A-c], moduli = |eig(M)|\n');
Jss = par.i_ss + par.tp_ss;
c8 = @(rho1, rho2, kappa) deal((1-rho1)/(1+rho2), (rho1*kappa + rho2*(Jss/100)*par.ero)/(1+rho2), par.ero*(1+Jss/100));
mods = @(a, c, Amat) sort(abs(eig([a c; -a, Amat-c])), 'descend');
[a_p, c_p, A_p] = c8(par.rho1, par.rho2, par.kappa); m_p = mods(a_p, c_p, A_p);
[a_a, c_a, A_a] = c8(par.rho1, 0, 0);                m_a = mods(a_a, c_a, A_a);            % NC-a: kappa=rho2=0
[a_b, c_b, A_b] = c8(par.rho1, par.rho2, -0.25);     m_b = mods(a_b, c_b, A_b);            % NC-b: kappa=-0.25
[a_k, c_k, A_k] = c8(par.rho1, par.rho2, 0);         m_k = mods(a_k, c_k, A_k);            % kappa=0 alone, information only
frep('  positive  (kappa=%.4g): a=%.6f c=%.6f A=%.6f | max|eig|=%.4f (expect ~0.9053, <1)\n', par.kappa, a_p, c_p, A_p, m_p(1));
frep('  NC-a (kappa=rho2=0)  : a=%.6f c=%.6f A=%.6f | max|eig|=%.4f (expect ~1.0016, >1)\n', a_a, c_a, A_a, m_a(1));
frep('  NC-b (kappa=-0.25)   : a=%.6f c=%.6f A=%.6f | max|eig|=%.4f (expect ~1.0883, >1)\n', a_b, c_b, A_b, m_b(1));
frep('  kappa=0 alone (info) : a=%.6f c=%.6f A=%.6f | max|eig|=%.4f (expect ~0.9948, printed only)\n', a_k, c_k, A_k, m_k(1));
assert(m_p(1) < 1, 'nl5_t0: C8 FAILED -- the positive case is not stable (max|eig| %.6f)', m_p(1));
assert(m_a(1) > 1, 'nl5_t0: C8 FAILED -- negative control NC-a did not fire (max|eig| %.6f)', m_a(1));
assert(m_b(1) > 1, 'nl5_t0: C8 FAILED -- negative control NC-b did not fire (max|eig| %.6f)', m_b(1));

% ================================================================= EXTENSION (coordinator request, 2026-09-26):
% R104 measurement -- adds D1, D3, D2v (R104 option (a), "D2 in volumes at launch relative prices"), D2v+D1,
% D2v+D1+D3, D1+D3 to the OLD/D2/D2+D1/D2+D1+D3 already printed above. Nothing above this line is changed.
frep('\n================================================================================\n');
frep('T0-EXT: R104 LAW-VARIANT MEASUREMENTS (coordinator request, appended -- nothing above this line changed)\n');
frep('D2v spend leg: -au_she_gx0*(RS_t/RS_T - 1), RS_t = (AU_G_t+AU_IG_t)/AU_YER_t (real/volume shares).\n');
frep('Unit check: consumption_joint.mod:3153 AU_YER = AU_HH_COR+AU_IB_M+AU_IB_NM+AU_IH+AU_X-AU_M+AU_G+AU_IG+AU_IV_L+... is\n');
frep('a DIRECT additive identity, so AU_G/AU_IG/AU_YER are the SAME unit ($bn chain-volume) -- read, not assumed.\n');
frep('RS_T (launch %s) = %.6f\n', char(db.dates(t1)), par.RS_T);

VARIANTS = { ...
  'OLD',        struct('spend', 'old', 'D1', false, 'D3', false); ...
  'D2',         struct('spend', 'D2',  'D1', false, 'D3', false); ...
  'D1',         struct('spend', 'old', 'D1', true,  'D3', false); ...
  'D3',         struct('spend', 'old', 'D1', false, 'D3', true); ...
  'D2+D1',      struct('spend', 'D2',  'D1', true,  'D3', false); ...
  'D2+D1+D3',   struct('spend', 'D2',  'D1', true,  'D3', true); ...
  'D2v',        struct('spend', 'D2v', 'D1', false, 'D3', false); ...
  'D2v+D1',     struct('spend', 'D2v', 'D1', true,  'D3', false); ...
  'D2v+D1+D3',  struct('spend', 'D2v', 'D1', true,  'D3', true); ...
  'D1+D3',      struct('spend', 'old', 'D1', true,  'D3', true) };
nV = size(VARIANTS, 1);

% ---- T0-EXT(a): history replay, all 10 variants (C1 was already checked on OLD above; not re-gated here)
frep('\nT0-EXT(a) HISTORY: launch W/TAU/TR_H and max|Delta| vs OLD over [%s..%s], all variants:\n', char(db.dates(t0)), char(db.dates(t1)));
Rext = cell(nV, 1);
for v = 1:nV, Rext{v} = run_scc_hist(Eh, t0, t1, nT, par, VARIANTS{v,2}); end
RoldExt = Rext{1};
for v = 1:nV
    Rv = Rext{v};
    frep('  %-10s | W=%+9.6f TAU=%+9.6f TR_H=%+9.6f | max|dW|=%.4e max|dTR_H|=%.4e\n', ...
         VARIANTS{v,1}, Rv.wG(t1), Rv.tG(t1), Rv.trH(t1), ...
         max(abs(Rv.wG(t0:t1)-RoldExt.wG(t0:t1))), max(abs(Rv.trH(t0:t1)-RoldExt.trH(t0:t1))));
end

% ---- T0-EXT(b): path replay, all 10 variants. C1/P0 remain the gate above (OLD, unchanged); the OLD row here
% reproduces those same numbers as a visible cross-check, not a second gate.
frep('\nT0-EXT(b) PATH REPLAY: per-arm W_G_GAP dev@Q200 (%%GDP) and verdict, all variants (LR3 arms, then REPORT arms):\n');
frep('row format: variant | arm | dev@T | verdict\n');
for v = 1:nV
    optv = VARIANTS{v,2};
    Bv = run_scc_fwd(E0, T, seed, par, optv);
    vfail = false; vnames = {};
    for k = 1:nA
        if isempty(PATHS{k})
            frep('  %-10s | %-15s | %8s | ABSENT\n', VARIANTS{v,1}, A(k).id, '-');
            continue
        end
        Ek = mkE(PATHS{k});
        Kv = run_scc_fwd(Ek, T, seed, par, optv);
        devv = 100*(Kv.wG - Bv.wG);
        vv = lr3_verdict(devv, T, H, S, ABSF_STOCK);
        tag = ''; if strcmp(A(k).wall, 'REPORT'), tag = ' (REPORT)'; end
        frep('  %-10s | %-15s | %+8.4f | %s%s\n', VARIANTS{v,1}, A(k).id, devv(T), vv, tag);
        if strcmp(A(k).wall, 'LR3') && (contains(vv, 'FAIL') || contains(vv, 'MOVING'))
            vfail = true; vnames{end+1} = A(k).id; %#ok<AGROW>
        end
    end
    % the baseline drift of the spending object THIS variant reads
    switch optv.spend
      case 'D2'
        driftval = abs((E0.SHE_G(end)+E0.SHE_IG(end)) - par.au_she_gx0);
        driftstr = sprintf('|Delta SHE_GX(Q200)| = %.6f', driftval);
      case 'D2v'
        RS200 = (E0.G(end)+E0.IG(end)) / E0.YER(end);
        driftval = abs(par.au_she_gx0*(RS200/par.RS_T - 1));
        driftstr = sprintf('|she_gx0*(RS(Q200)/RS_T-1)| = %.6f (RS(Q200)=%.6f, RS_T=%.6f)', driftval, RS200, par.RS_T);
      otherwise
        driftval = 0; driftstr = 'n/a (old law has no launch-zero share anchor)';
    end
    okdrift = strcmp(optv.spend, 'old') || driftval <= 0.02;
    frep('  %-10s DRIFT: %s\n', VARIANTS{v,1}, driftstr);
    if vfail || ~okdrift
        msg = '';
        if vfail, msg = sprintf('LR3 W_G_GAP FAIL/MOVING on: %s', strjoin(vnames, ', ')); end
        if vfail && ~okdrift, msg = [msg '; ']; end
        if ~okdrift, msg = [msg driftstr ' > 0.02']; end
        frep('  %-10s VERDICT: STOP -- %s\n', VARIANTS{v,1}, msg);
    else
        frep('  %-10s VERDICT: PASS\n', VARIANTS{v,1});
    end
end

% ---- eps_pibar_au under D2: decompose the Q200 W_G_GAP deviation into B_G's own legs
frep('\nT0-EXT: eps_pibar_au under D2 -- B_G leg decomposition of the Q200 W_G_GAP deviation (%%GDP):\n');
frep('  (counterfactual one-driver-group swap: each leg''s macro drivers are taken from the arm path, every OTHER\n');
frep('   driver held at the baseline path, then the FULL D2 recursion is re-run. Not an exact linear partition --\n');
frep('   the interest leg''s coefficient on W_G(t-1) is the exogenous AU_I_G_GAP path itself, so a residual is\n');
frep('   printed rather than hidden. "tax gaps" bundles AU_Y_GAP with AU_TAU_GST/PAYG/CIT_GAP: alpha_bG_y*Y_GAP is\n');
frep('   inside B_G''s X and au_tauG_ygap*Y_GAP is the SCC''s own TAU_G substitution -- spec named 4 legs, this run\n');
frep('   groups both Y_GAP-linked terms under "tax gaps" rather than inventing an unnamed 5th bucket.)\n');
ixpi = find(strcmp({A.id}, 'eps_pibar_au'), 1);
if isempty(ixpi) || isempty(PATHS{ixpi})
    frep('  eps_pibar_au arm not solved -- decomposition SKIPPED\n');
else
    optD2only = struct('spend', 'D2', 'D1', false, 'D3', false);
    Ea = mkE(PATHS{ixpi});
    Bv_D2 = run_scc_fwd(E0, T, seed, par, optD2only);
    Kv_D2 = run_scc_fwd(Ea, T, seed, par, optD2only);
    devTotal = 100*(Kv_D2.wG(T) - Bv_D2.wG(T));
    frep('  total dev@Q200 = %+.6f\n', devTotal);
    legs = {'spending',          {'SHE_G','SHE_IG'}; ...
            'interest',          {'I_G_GAP'}; ...
            'resource revenue',  {'PCOM_L'}; ...
            'tax gaps (+ygap)',  {'Y_GAP','TAU_GST_GAP','TAU_PAYG_GAP','TAU_CIT_GAP'}};
    sumdev = 0;
    for L = 1:size(legs,1)
        EL = hybridE(E0, Ea, legs{L,2});
        KvL = run_scc_fwd(EL, T, seed, par, optD2only);
        devL = 100*(KvL.wG(T) - Bv_D2.wG(T));
        sumdev = sumdev + devL;
        frep('  leg %-20s dev@Q200 = %+.6f\n', legs{L,1}, devL);
    end
    frep('  sum of legs = %+.6f | actual total = %+.6f | residual = %+.6f\n', sumdev, devTotal, devTotal-sumdev);
end

% ================================================================= EXTENSION 2 (coordinator request, 2026-09-26): C6 liveness
frep('\n================================================================================\n');
frep('T0-EXT2: C6 LIVENESS (coordinator request, appended -- nothing above this line changed)\n');
frep('eps_g R0: min(W_G_GAP dev, Q1-Q20, %%GDP) and cum_B_G(Q200) (%%GDPq, x100), each variant vs ITS OWN baseline.\n');
frep('Spec bars: min(Q1-20) <= -1.0 %%GDP; cum_B_G(Q200) < 0 (the record gives +0.634 [S lr_neutrality_report.txt:896]).\n');
ixg = find(strcmp({A.id}, 'eps_g'), 1);
assert(~isempty(ixg) && ~isempty(PATHS{ixg}), 'nl5_t0: eps_g arm not solved -- C6 cannot be measured');
Eg = mkE(PATHS{ixg});
C6V = { ...
  'OLD',        struct('spend', 'old', 'D1', false, 'D3', false); ...
  'D2',         struct('spend', 'D2',  'D1', false, 'D3', false); ...
  'D2v',        struct('spend', 'D2v', 'D1', false, 'D3', false); ...
  'D2v+D1',     struct('spend', 'D2v', 'D1', true,  'D3', false); ...
  'D2v+D1+D3',  struct('spend', 'D2v', 'D1', true,  'D3', true) };
frep('row format: variant | min(Q1-20) | cum_B_G(Q200) | PASS/FAIL\n');
for v = 1:size(C6V,1)
    optv = C6V{v,2};
    Bv = run_scc_fwd(E0, T, seed, par, optv);
    Kv = run_scc_fwd(Eg, T, seed, par, optv);
    devW = 100*(Kv.wG - Bv.wG);
    devB = 100*(Kv.bG - Bv.bG);
    minQ20 = min(devW(1:20));
    cumB200 = sum(devB(1:T));
    okmin = minQ20 <= -1.0; okcum = cumB200 < 0;
    frep('  %-10s | min(Q1-20)=%+8.4f (bar<=-1.0: %s) | cum_B_G(Q200)=%+8.4f (bar<0: %s) | %s\n', ...
         C6V{v,1}, minQ20, string(okmin), cumB200, string(okcum), ternary_(okmin && okcum, 'PASS', 'FAIL'));
end

% impact B_G spending-leg coefficient @Q1: Delta(spending leg)/Delta log(G+IG), D2 vs D2v, on the SAME eps_g arm
dlogGIG = log(Eg.G(2)+Eg.IG(2)) - log(E0.G(2)+E0.IG(2));
spendD2_arm  = -(Eg.SHE_G(2)+Eg.SHE_IG(2) - par.au_she_gx0);
spendD2_base = -(E0.SHE_G(2)+E0.SHE_IG(2) - par.au_she_gx0);
dSpendD2 = spendD2_arm - spendD2_base;
RS_arm1 = (Eg.G(2)+Eg.IG(2))/Eg.YER(2); RS_base1 = (E0.G(2)+E0.IG(2))/E0.YER(2);
spendD2v_arm  = -par.au_she_gx0*(RS_arm1/par.RS_T - 1);
spendD2v_base = -par.au_she_gx0*(RS_base1/par.RS_T - 1);
dSpendD2v = spendD2v_arm - spendD2v_base;
frep('\neps_g impact B_G spending-leg coefficient @Q1 = Delta(spending leg) / Delta log(G+IG): Delta log(G+IG) = %+.6f\n', dlogGIG);
frep('  D2  : Delta(spending leg) = %+.6f -> coefficient = %+.6f (|.| %.4f, spec ~0.23)\n', dSpendD2, dSpendD2/dlogGIG, abs(dSpendD2/dlogGIG));
frep('  D2v : Delta(spending leg) = %+.6f -> coefficient = %+.6f (|.| %.4f, cf. old-law w_gc/w_gi ~0.20)\n', dSpendD2v, dSpendD2v/dlogGIG, abs(dSpendD2v/dlogGIG));

frep('\nNL5 T0: DONE\n');
fprintf('nl5_t0 -> %s\n', out);

% ============================================================================ LOCAL FUNCTIONS (see no script variables)
function R = run_scc_hist(E, t0, t1, nT, par, opt)
% Reproduces auspac/blocks/fiscal.m:164-220's SCC1 ({b_G,tau_G,w_G}) and SCC2 ({tau_G_res,w_G_res}) plus [S20]
% AU_TR_H_FISC, under the OLD law (opt all false) or with D2/D1/D3 substituted per SPEC_NL5-D.md §1 / REVISION 1.
% E fields (length nT, NaN outside [t0,t1]): I10Y_GAP, Y_GAP, PCOM_L, TAU_GST_GAP, TAU_PAYG_GAP, G, IG, YEN, SHE_G, SHE_IG, GOS_M, VN_M.
Z = @() nan(nT,1);
iG = Z(); tCIT = Z(); rev = Z(); bG = Z(); tG = Z(); wG = Z(); tGr = Z(); wGr = Z(); trH = Z(); bGres = Z();
p0 = t0 - 1;
iG(p0)=0; tCIT(p0)=0; bG(p0)=0; tG(p0)=0; wG(p0)=0; tGr(p0)=0; wGr(p0)=0; trH(p0)=0; bGres(p0)=0;
Jss = par.i_ss + par.tp_ss;
for t = t0:t1
    yg = E.Y_GAP(t); ygl = E.Y_GAP(t-1);
    iG(t) = (1-par.rho_i)*E.I10Y_GAP(t) + par.rho_i*iG(t-1);
    tCIT(t) = par.rho_tau_CIT*tCIT(t-1) + par.cit_ygap*ygl;
    if opt.D3
        if t == t0, vr = E.VN_M(t)/E.YEN(t); else, vr = E.VN_M(t-1)/E.YEN(t-1); end   % REVISION 1: seed-quarter special case
        rev(t) = par.chi_cit_p*100*(E.GOS_M(t)/E.YEN(t) - par.s_g0) + par.chi_roy_p*100*(vr - par.s_v0);
    else
        rev(t) = par.chi_cit*100*(E.PCOM_L(t)-par.norm) + par.chi_roy*100*(E.PCOM_L(t-1)-par.norm);
    end
    switch opt.spend
      case 'D2'
        spend = -(E.SHE_G(t) + E.SHE_IG(t) - par.au_she_gx0);
      case 'D2v'   % R104 option (a): real/volume spending share, launch-zero at par.RS_T (e7t1)
        RSt = (E.G(t) + E.IG(t)) / E.YER(t);
        spend = -par.au_she_gx0*(RSt/par.RS_T - 1);
      otherwise   % 'old'
        dlnG = log(E.G(t)) - log(E.G(t-1)); dlnIG = log(E.IG(t)) - log(E.IG(t-1));
        spend = -par.w_gc*(dlnG-par.gg) - par.w_gi*(dlnIG-par.gg);
    end
    if opt.D1
        if t == t0, dil = par.ero; else, dil = E.YEN(t-1)/E.YEN(t); end   % REVISION 1 D1 seed quarter
        Jt = Jss + iG(t);
        intleg = Jt/100*(par.w_G_ss+wG(t-1))*dil - Jss/100*par.w_G_ss*par.ero;
    else
        dil = NaN; Jt = NaN;
        intleg = iG(t)/100*(par.w_G_ss+wG(t-1));
    end
    X = spend + par.alpha_bG_y*yg + intleg + par.w_c*E.TAU_GST_GAP(t) + par.w_bG_payg*E.TAU_PAYG_GAP(t) + par.w_bG_cit*tCIT(t) + rev(t)/100;
    bG(t) = (X - (1-par.rho1)*tG(t-1) + par.a_y*yg - par.rho1*par.kappa*wG(t-1)) / (1+par.rho2);
    tG(t) = (1-par.rho1)*tG(t-1) - par.a_y*yg + par.rho2*bG(t) + par.rho1*par.kappa*wG(t-1);
    if opt.D1
        wG(t) = (par.w_G_ss+wG(t-1))*dil - par.w_G_ss*par.ero + bG(t);
    else
        wG(t) = par.ero*wG(t-1) + bG(t);
    end
    tGr(t) = ((1-par.rho1)*tGr(t-1) + par.rho2*rev(t)/100 + par.rho1*par.kappa*wGr(t-1)) / (1+par.rho2);
    if opt.D1
        bGres(t) = rev(t)/100 - tGr(t) + Jt/100*wGr(t-1)*dil;
        wGr(t) = wGr(t-1)*dil + bGres(t);
    else
        wGr(t) = par.ero*wGr(t-1) - tGr(t) + rev(t)/100;
    end
    trH(t) = par.rho_tr*trH(t-1) + (1-par.rho_tr)*par.alpha_tr_tauG*(tG(t-1)-tGr(t-1))/par.tau_G_ss;
end
R = struct('iG',iG, 'tCIT',tCIT, 'rev',rev, 'bG',bG, 'tG',tG, 'wG',wG, 'tGr',tGr, 'wGr',wGr, 'trH',trH, 'bGres',bGres);
end

function R = run_scc_fwd(E, T, seed, par, opt)
% Same recursion as run_scc_hist, on a HELD forward macro path. E fields are length T+1: index 1 is the
% launch (period-0) value, indices 2..T+1 are quarters 1..T. No seed-quarter special case is needed forward
% (YEN/VN_M/GOS_M are all finite at the launch quarter, unlike history's t0-1).
nTp = T + 1;
Z = @() nan(nTp,1);
rev = Z(); bG = Z(); tG = Z(); wG = Z(); tGr = Z(); wGr = Z(); trH = Z(); bGres = Z();
bG(1) = seed.bG; tG(1) = seed.tG; wG(1) = seed.wG; tGr(1) = seed.tGr; wGr(1) = seed.wGr; trH(1) = seed.trH; bGres(1) = 0;
Jss = par.i_ss + par.tp_ss;
for k = 2:nTp
    yg = E.Y_GAP(k);
    if opt.D3
        vr = E.VN_M(k-1)/E.YEN(k-1);
        rev(k) = par.chi_cit_p*100*(E.GOS_M(k)/E.YEN(k) - par.s_g0) + par.chi_roy_p*100*(vr - par.s_v0);
    else
        rev(k) = par.chi_cit*100*(E.PCOM_L(k)-par.norm) + par.chi_roy*100*(E.PCOM_L(k-1)-par.norm);
    end
    switch opt.spend
      case 'D2'
        spend = -(E.SHE_G(k) + E.SHE_IG(k) - par.au_she_gx0);
      case 'D2v'   % R104 option (a): real/volume spending share, launch-zero at par.RS_T (e7t1, same scalar as history)
        RSk = (E.G(k) + E.IG(k)) / E.YER(k);
        spend = -par.au_she_gx0*(RSk/par.RS_T - 1);
      otherwise   % 'old'
        dlnG = log(E.G(k)) - log(E.G(k-1)); dlnIG = log(E.IG(k)) - log(E.IG(k-1));
        spend = -par.w_gc*(dlnG-par.gg_fwd) - par.w_gi*(dlnIG-par.gg_fwd);
    end
    if opt.D1
        dil = E.YEN(k-1)/E.YEN(k);
        Jt = Jss + E.I_G_GAP(k);
        intleg = Jt/100*(par.w_G_ss+wG(k-1))*dil - Jss/100*par.w_G_ss*par.ero;
    else
        dil = NaN; Jt = NaN;
        intleg = E.I_G_GAP(k)/100*(par.w_G_ss+wG(k-1));
    end
    X = spend + par.alpha_bG_y*yg + intleg + par.w_c*E.TAU_GST_GAP(k) + par.w_bG_payg*E.TAU_PAYG_GAP(k) + par.w_bG_cit*E.TAU_CIT_GAP(k) + rev(k)/100;
    bG(k) = (X - (1-par.rho1)*tG(k-1) + par.a_y*yg - par.rho1*par.kappa*wG(k-1)) / (1+par.rho2);
    tG(k) = (1-par.rho1)*tG(k-1) - par.a_y*yg + par.rho2*bG(k) + par.rho1*par.kappa*wG(k-1);
    if opt.D1
        wG(k) = (par.w_G_ss+wG(k-1))*dil - par.w_G_ss*par.ero + bG(k);
    else
        wG(k) = par.ero*wG(k-1) + bG(k);
    end
    tGr(k) = ((1-par.rho1)*tGr(k-1) + par.rho2*rev(k)/100 + par.rho1*par.kappa*wGr(k-1)) / (1+par.rho2);
    if opt.D1
        bGres(k) = rev(k)/100 - tGr(k) + Jt/100*wGr(k-1)*dil;
        wGr(k) = wGr(k-1)*dil + bGres(k);
    else
        wGr(k) = par.ero*wGr(k-1) - tGr(k) + rev(k)/100;
    end
    trH(k) = par.rho_tr*trH(k-1) + (1-par.rho_tr)*par.alpha_tr_tauG*(tG(k-1)-tGr(k-1))/par.tau_G_ss;
end
R = struct('bG',bG(2:end), 'tG',tG(2:end), 'wG',wG(2:end), 'tGr',tGr(2:end), 'wGr',wGr(2:end), 'trH',trH(2:end), 'bGres',bGres(2:end), 'rev',rev(2:end));
end

function v = parse_imp(ctab, cert, arm)
if isempty(arm), pat = ['^ARM ' cert '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)'];
else,            pat = ['^ARM ' cert '\s+' arm '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)']; end
t = regexp(ctab, pat, 'tokens', 'once', 'lineanchors');
assert(~isempty(t), 'nl5_t0: no ARM line for %s%s in class_table_report.txt', cert, arm);
v = str2double(t{1});
end

function s = shape_of(a, T)
switch a.kind
  case 'res',   s = [1; zeros(T-1,1)];
  case 'level', s = ones(T,1);
  case 'decay', s = a.decay .^ (0:T-1)';
  otherwise,    error('nl5_t0: unknown kind %s', a.kind);
end
end

function [v, tolT] = lr3_verdict(dev, T, H, S, absf)
% lr_probe.m's LR3 verdict rule (R70/R75), applied to a deviation-from-baseline series (index 1..T, quarter 1..T).
tolT = max(1e-3 * max(abs(dev)), absf);
okT = abs(dev(T)) <= tolT + 1e-12;
okS = abs(dev(T) - dev(S)) <= tolT + 1e-12;
dcH = dev(H); dcS = dev(S); dcT = dev(T);
okC = ~(okT && okS) && abs(dcT) < abs(dcS) && abs(dcS) < abs(dcH) && dcT*dcH > 0 && abs(dcT) <= 0.5*abs(dcH);
if okT && okS,      v = 'PASS';
elseif okC,         v = 'CONVERGING';
elseif okT,         v = 'MOVING';
elseif okS,         v = 'FAIL';
else,               v = 'FAIL MOVING';
end
end

function s = ternary_(c, a, b)
if c, s = a; else, s = b; end
end

function Eh2 = hybridE(Ebase, Earm, fields)
% Counterfactual: Ebase with ONLY `fields` swapped in from Earm (everything else stays Ebase). Used to isolate
% one B_G leg's macro drivers at a time (T0-EXT's eps_pibar_au decomposition).
Eh2 = Ebase;
for i = 1:numel(fields)
    Eh2.(fields{i}) = Earm.(fields{i});
end
end
