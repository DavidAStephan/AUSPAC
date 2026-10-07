% ig1_fixedweight_diag -- DIAGNOSIS ONLY (register §1.-535): how much of the no-shock discrepancy drift is the market-demand accumulator's
% FIXED expenditure weights (production's w_c = 0.55 ...) against an exact LEVEL GDP(E) whose shares move?
% (1) CONTROL: reproduce diff(AU_Q_NM_DEM_L) term by term from the path -- must match the model to ~1e-12, else the test is VOID.
% (2) the same increment with every fixed share w_j replaced by the component's ACTUAL lagged share D_j(-1)/AU_YER(-1).
% (3) cumulate (2)-(1), express as market VA % of GDP (AU_Q_NM = exp(... + AU_YHAT_NM_DEM/au_w_qn_nm ...)), compare with the SD drift.
% Call by name with CWD = auspac/model.
global M_ options_ %#ok<NUSED>
T = 200;
out = fullfile(fileparts(fileparts(pwd)), 'research', 'blocks/industry/dd_form_industry_gdpe_module_2026-09-23', 'evidence', 'ig1_fixedweight_diag.txt');
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid));
dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
s = simul_backward_model(initB, T, innov0B);
rs = lastB:(lastB+T);                                   % launch quarter + projection (index 1 = Q0)
G = @(v) s{v}(rs).data; p = @(n) M_.params(strcmp(M_.param_names, n));
gq = [initB{'AU_G_QNM'}(lastB).data; innov0B.AU_G_QNM.data] / 100;   % the de-drift rate, a varexo
D = @(x) [NaN; diff(x)]; dl = @(v) D(log(G(v)));
Y = G('AU_YER'); L = @(x) [NaN; x(1:end-1)];
sh = struct('c', L(G('AU_HH_COR')./Y), 'ib', L(G('AU_IB')./Y), 'ih', L(G('AU_IH')./Y), 'gc', L(G('AU_G')./Y), 'gi', L(G('AU_IG')./Y), 'x', L(G('AU_X')./Y), 'm', L(G('AU_M')./Y));
fx = struct('c', p('au_w_c'), 'ib', p('au_w_ib'), 'ih', p('au_w_ih'), 'gc', p('au_w_gc'), 'gi', p('au_w_gi'), 'x', p('au_w_x'), 'm', p('au_w_m'));
inc = @(w) w.c.*(p('au_m_cnr').*(G('AU_DLN_C') - gq) + G('AU_K_DW_USE').*p('au_s_crent').*(p('au_m_crent') - p('au_m_cnr'))) ...
    + w.ib.*p('au_m_ib').*(dl('AU_IB') - gq - p('au_w_ib_m').*dl('AU_IB_M')) + dl('AU_IB_M').*p('au_w_ib_m').*w.ib.*p('au_phi_mcapex_dom') ...
    + (dl('AU_IH') - gq).*w.ih.*p('au_m_ih') + w.gc.*p('au_m_g').*(dl('AU_G') - gq) + w.gi.*p('au_m_gi').*(dl('AU_IG') - gq) ...
    + w.x.*(p('au_m_xoth').*(dl('AU_X') - gq) + G('AU_X_RES_USE').*p('au_w_x_res').*(p('au_m_xres') - p('au_m_xoth')) + G('AU_X_AG_USE').*p('au_w_x_ag_val').*(p('au_m_xag') - p('au_m_xoth'))) ...
    - w.m.*p('au_phi_msub').*(dl('AU_M') - gq - (G('AU_IAD').*p('au_w_m_ne') + G('AU_IAD_E').*p('au_w_m_e'))) ...
    - p('au_theta_dem').*L(G('AU_YHAT_NM_DEM')) + gq.*p('au_w_qn_nm');
a_fix = inc(fx); a_mod = D(G('AU_Q_NM_DEM_L'));
ctl = max(abs(a_fix(2:end) - a_mod(2:end)));
fprintf(fid, 'ig1_fixedweight_diag | T=%d | R0 no-shock, the live model and its calibration\n', T);
fprintf(fid, 'CONTROL: max |reproduced - model diff(AU_Q_NM_DEM_L)| over Q1..Q%d = %.3e : %s\n', T, ctl, ternary(ctl < 1e-10, 'PASS', 'FAIL -- TEST VOID'));
% the re-added drift constant stays w_qn_nm*g in BOTH versions: only the expenditure weights change
a_ch = inc(sh);
cum = cumsum([0; a_ch(2:end) - a_fix(2:end)]);          % GDP-unit log points, the accumulator's own unit
wq = p('au_w_qn_nm'); qn = G('AU_Q_NM');
dshare = 100 * qn .* (exp(cum/wq) - 1) ./ Y;            % market VA change, % of GDP, if the accumulator used actual shares
Q = [2 21 41 101 201];
fprintf(fid, '\nexpenditure shares (%% of GDP) vs the fixed weights:\n');
f = fieldnames(fx);
for k = 1:numel(f), z = sh.(f{k}); fprintf(fid, '  %-3s fixed %.4f | actual Q1 %.4f Q200 %.4f\n', f{k}, fx.(f{k}), z(2), z(201)); end
fprintf(fid, '\ncumulated (actual-share minus fixed-share) accumulator, and the market-VA change it implies, at Q1 / Q20 / Q40 / Q100 / Q200:\n');
fprintf(fid, '  accumulator (GDP log points x100) %s\n', sprintf('%+9.4f', 100*cum(Q)));
fprintf(fid, '  market VA, %% of GDP                %s\n', sprintf('%+9.4f', dshare(Q)));
sd = G('AU_SD'); fprintf(fid, '  discrepancy AU_SD, %% of GDP        %s   (drift %+.4f pp Q1->Q%d)\n', sprintf('%+9.4f', 100*sd(Q)./Y(Q)), 100*(sd(201)/Y(201) - sd(2)/Y(2)), T);
fprintf(fid, '  => the fixed-weight term accounts for %.0f %% of the SD drift (a POSITIVE market-VA change closes a positive drift)\n', 100*(dshare(201) - dshare(2))/(100*(sd(201)/Y(201) - sd(2)/Y(2))));
fprintf(fid, 'DONE\n'); fprintf('ig1_fixedweight_diag -> %s\n', out);
function s = ternary(c, a, b)
if c, s = a; else, s = b; end
end
