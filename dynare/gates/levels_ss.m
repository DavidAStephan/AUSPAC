% levels_ss.m -- GENUINE balanced-growth STEADY STATE IN LEVELS for AUSPAC (offline).
%
% AUSPAC is a DEVIATION/gap model: in-model level laws are Fix-C driftless
% (ln_X = ln_X(-1) + (dln_X - g_X)) and the drift is restored OFFLINE by report_levels.m.
% Putting a genuine growing level INTO a level law gives a -g_X static residual / singular
% Jacobian (NO finite fixed point) -- "proven FAIL in bg_test.mod" (report_levels.m:16-17);
% the trend_var/deflator (kind='dl') route breaks Blanchard-Kahn for AUSPAC's beliefs
% (BELIEF_REGEN_FINDINGS_2026-06-07.md). So the model MUST stay deviation-form, and the
% "levels steady state" is this OFFLINE computation: the balanced-growth GREAT RATIOS +
% base-anchored absolute levels, computed in closed form from the live calibration, with the
% BGP identities hard-asserted. This is the ECB-BASE-recognizable levels-SS artifact; it is a
% PEER of report_levels.m -- never @#include'd, never compiled -- so it has ZERO BK impact.
%
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "levels_ss"
% Writes dynare/levels_ss_report.txt. EXPECTED: all HARD asserts pass; the K/Y closure emits a
% WARN (accumulation 6.22q vs Jorgenson 18.19q) -- a genuine, surfaced calibration wedge, NOT a failure.
%
% UNITS: rates (i_ss, pi_ss_au, wacc, spreads, g_*) are PERCENT per quarter; delta_k is a
% FRACTION per quarter. Ratios that mix them divide the %/q rates by 100 (-> fraction/q); uc_k
% MIRRORS the compiled SS (au_pac.mod M4+M6: uc_k = wacc + 100*delta_k - pi_ss_au, real %/q).

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph      % full run -> M_.params live calibration + oo_.dr.ys for the cross-check
gp = @(nm) M_.params(find(strcmp(M_.param_names, nm), 1));   % param by name

% ---- pull the live calibration --------------------------------------------------------------
w_c=gp('w_c'); w_ib=gp('w_ib'); w_ih=gp('w_ih'); w_g=gp('w_g'); w_x=gp('w_x'); w_m=gp('w_m');
w_qn_m=gp('w_qn_m'); w_qn_nm=gp('w_qn_nm'); w_qn_nmk=gp('w_qn_nmk'); w_qn_dw=gp('w_qn_dw');
w_qn_ag=gp('w_qn_ag');   % PART-C fix (2026-07-25): agriculture carved from w_qn_nm (5-way VA partition,
                         % au_pac.mod L1546); levels_ss's 4-way sum-to-1 assert predates that carve and
                         % was reading a stale 0.6043 pre-carve w_qn_nm -- now 0.5830 + w_qn_ag=0.0213.
alpha_k_legacy = 0.45;   % D25 Stage 2 (2026-07-25): alpha_k pruned from au_pac.mod (dead in all live equations);
                         % kept here as the GROSS ABS 5204 T48 aggregate share -- used ONLY by the offline
                         % Jorgenson K/Y closure and the labour-share report line below.
alpha_k = alpha_k_legacy; delta_k=gp('delta_k');
g_lambdaN=gp('g_lambdaN'); g_pop=gp('g_pop'); g_prod=gp('g_prod'); g_y=gp('g_y');
i_ss=gp('i_ss'); pi_ss_au=gp('pi_ss_au'); tp_ss=gp('tp_ss');
w_COE=gp('w_COE'); w_LB=gp('w_LB_firms'); w_BBB=gp('w_BBB');
s_COE=gp('s_COE_ss'); s_LB=gp('s_LB_firms_ss'); s_BBB=gp('s_BBB_ss');
omega_coe=gp('omega_coe'); omega_lb=gp('omega_lb'); omega_bbb=gp('omega_bbb');
                         % PART-C fix (2026-07-25): the compiled SS (au_pac.mod L3640) loads the term
                         % premium at (1-omega_x) per leg, not tp_ss flat -- this script's wacc formula
                         % was missing that factor (pre-existing, surfaced by re-running the diagnostic).
share_n_nm=gp('share_n_nm'); share_n_m=gp('share_n_m'); share_n_nmk=gp('share_n_nmk');

TOL = 1e-9;
warns = {};

% (a) expenditure great ratios -- HARD assert the national-accounts identity ------------------
% NB (audit H2 2026-06-10): the LIVE yhat_dom routes only the market-input slice of G
% ((1-w_nm_g)*w_g) into the demand GAP; the own-production slice (w_nm_g*w_g) enters GDP via
% non-market POTENTIAL (dln_y_star_nmk, theta_g_nmk). The full-weight identity asserted here
% remains the correct NATIONAL-ACCOUNTS identity — the live model now carries all of it again
% (market gap + non-market level), so this assert and the model agree about G/Y.
na_resid = w_c + w_ib + w_ih + w_g + w_x - w_m - 1;
assert(abs(na_resid) < TOL, 'levels_ss: NA identity C+IB+IH+G+X-M != 1 (resid %.3e)', na_resid);

% (b) sector VA weights -- HARD assert sum to 1 (5-way: mining/nm-mkt/non-mkt/dwellings/agriculture) --
va_resid = w_qn_m + w_qn_nm + w_qn_nmk + w_qn_dw + w_qn_ag - 1;
assert(abs(va_resid) < TOL, 'levels_ss: sector VA weights != 1 (resid %.3e)', va_resid);

% (c) drift split -- HARD assert the Harrod-neutral identities --------------------------------
assert(abs(g_prod - g_lambdaN) < TOL, 'levels_ss: g_prod != g_lambdaN (Harrod-neutral: labour productivity = labour-augmenting rate)');
assert(abs(g_y - (g_prod + g_pop))     < TOL, 'levels_ss: g_y != g_prod + g_pop');
nom_trend = g_y + pi_ss_au;            % nominal aggregates grow at g_y + pi  (%/q)
real_short = i_ss - pi_ss_au;          % real SS short rate (%/q)

% (d) WACC / user cost SS -- mirror the compiled SS (au_pac.mod) ------------------------------
wacc = w_COE*(i_ss+(1-omega_coe)*tp_ss+s_COE) + w_LB*(i_ss+(1-omega_lb)*tp_ss+s_LB) + w_BBB*(i_ss+(1-omega_bbb)*tp_ss+s_BBB);  % nominal %/q (mirrors au_pac.mod L3640 steady_state_model)
uc_k = wacc + 100*delta_k - pi_ss_au;  % compiled uc_k (M4+M6 2026-06-11: real, uniform %/q; == 100*ruc below)
% bit-equal cross-check against the solved SS (oo_.dr.ys — oo_.steady_state is never
% populated by stoch_simul; the old guard read zeros and silently skipped, audit H3 class)
if exist('oo_','var') && isfield(oo_,'dr') && isfield(oo_.dr,'ys')
    iu = find(strcmp(M_.endo_names,'uc_k'),1);
    assert(~isempty(iu) && abs(uc_k - oo_.dr.ys(iu)) < 1e-9, 'levels_ss: uc_k != model SS (dr.ys)');
end

% (e) capital accumulation closure -- the I/K great ratio (fractions/q) -----------------------
IK = g_y/100 + delta_k;                % K grows at g_y => I/K = g_y(frac) + delta_k
assert(IK > 0, 'levels_ss: I/K <= 0');
KY_acc = w_ib / IK;                    % quarters of GVA — BUSINESS K only (audit L6 2026-06-11:
                                       % the model's dln_k accumulates from dln_ib alone; dwellings
                                       % have their own dln_k_dw/delta_h stock — w_ih belonged there)
% algebra cross-check (closure inverted correctly):
assert(abs(IK*KY_acc - w_ib) < TOL, 'levels_ss: I/K * K/Y != w_ib');

% (f) K/Y -- TWO closures; REPORT + WARN, do NOT hard-assert equality (genuine wedge) ---------
ruc       = (wacc - pi_ss_au)/100 + delta_k;     % real user cost (fraction/q)
KY_jorg   = alpha_k / ruc;                        % Jorgenson K/Y (quarters)
ruc_impl  = alpha_k / KY_acc;                     % real user cost that WOULD reconcile (fraction/q)
alpha_net = KY_acc * ruc;                         % NET capital share that reconciles Jorgenson to the
                                                  %   accumulation K/Y at the live real user cost (the
                                                  %   gross alpha_k=0.45 vs this net share IS the wedge)
wedge     = abs(KY_acc - KY_jorg) / KY_acc;
if wedge > 0.10
    warns{end+1} = sprintf(['K/Y closures disagree by %.0f%%: accumulation %.2fq vs Jorgenson %.2fq.\n' ...
        '         Reconciling real user cost = %.4f%%/q (vs wacc-pi = %.4f%%/q). This is a genuine\n' ...
        '         gross-VA-share (alpha_k=%.2f) vs net-accumulation / risk-spread wedge -- a calibration\n' ...
        '         item, NOT a bug. Surfaced, not silenced.'], ...
        100*wedge, KY_acc, KY_jorg, 100*ruc_impl, wacc-pi_ss_au, alpha_k);
end

% (g) employment / wage share -- HARD assert the additive carve-out identity ------------------
carve_resid = (share_n_nm - share_n_nmk) + share_n_nmk + share_n_m - 1;
assert(abs(carve_resid) < TOL, 'levels_ss: employment carve-out != 1 (resid %.3e)', carve_resid);
labour_share = 1 - alpha_k;
g_N = g_pop;                            % employment level grows at g_pop; base level is free (0-anchored)

% (h) base-anchored absolute levels (demonstrate the offline reconstruction) ------------------
T = 8;
demo = {'ln_C(=g_y)', g_y; 'ln_IB(=g_y)', g_y; 'ln_G(=g_y)', g_y; 'ln_N(=g_pop)', g_N; ...
        'nominal agg(=g_y+pi)', nom_trend};
lvlpaths = struct();
for k=1:size(demo,1)
    nm = matlab.lang.makeValidName(demo{k,1});
    lvlpaths.(nm) = report_levels(zeros(T,1), demo{k,2}, 1);   % base 0 + g*(t-1)
end

% ---- report --------------------------------------------------------------------------------
L = {};
L{end+1} = '================ AUSPAC balanced-growth LEVELS steady state (offline) ================';
L{end+1} = 'Deviation model => great ratios + base-anchored levels; in-model levels are Fix-C driftless.';
L{end+1} = '';
L{end+1} = '-- Expenditure great ratios (share of GVA) --   [NA identity C+IB+IH+G+X-M=1: PASS]';
L{end+1} = sprintf('   C/Y=%.3f  IB/Y=%.3f  IH/Y=%.3f  G/Y=%.3f  X/Y=%.3f  M/Y=%.3f', w_c,w_ib,w_ih,w_g,w_x,w_m);
L{end+1} = sprintf('-- Sector VA weights (sum=1: PASS) --   mining=%.4f nm-mkt=%.4f non-mkt=%.4f dwell=%.4f ag=%.4f', w_qn_m,w_qn_nm,w_qn_nmk,w_qn_dw,w_qn_ag);
L{end+1} = '';
L{end+1} = '-- Balanced-growth drift (%/q) --';
L{end+1} = sprintf('   g_lambdaN=%.3f  g_prod=g_lambdaN=%.3f  g_pop=%.3f  g_y=g_prod+g_pop=%.3f', g_lambdaN,g_prod,g_pop,g_y);
L{end+1} = sprintf('   nominal-aggregate trend g_y+pi=%.4f   real SS short rate i_ss-pi=%.4f', nom_trend, real_short);
L{end+1} = '';
L{end+1} = '-- Production / cost of capital (%/q) --';
L{end+1} = sprintf('   wacc(nominal)=%.4f   uc_k=wacc+delta_k=%.4f   delta_k=%.4f   alpha_k=%.2f (labour share %.2f)', wacc, uc_k, delta_k, alpha_k, labour_share);
L{end+1} = '';
L{end+1} = '-- Capital great ratios --';
L{end+1} = sprintf('   I/K = g_y/100 + delta_k = %.4f /q  (%.2f %%/q)', IK, 100*IK);
L{end+1} = sprintf('   K/Y [accumulation closure (w_ib+w_ih)/(I/K)] = %.2f q  (%.2f yr)', KY_acc, KY_acc/4);
L{end+1} = sprintf('   K/Y [Jorgenson alpha_k/real-uc]              = %.2f q  (%.2f yr)', KY_jorg, KY_jorg/4);
L{end+1} = sprintf('   implied real uc to reconcile = %.4f %%/q  ;  wedge = %.0f%%', 100*ruc_impl, 100*wedge);
L{end+1} = sprintf('   reconciling NET capital share = %.3f (vs GROSS alpha_k=%.2f) -> the closures AGREE under a', alpha_net, alpha_k);
L{end+1} = sprintf('     net capital share ~%.2f; the wedge is the gross-VA-share vs net-accumulation asymmetry.', alpha_net);
L{end+1} = '';
L{end+1} = '-- Employment (carve-out identity sum=1: PASS) --';
L{end+1} = sprintf('   shares: nm-mkt(eff)=%.2f non-mkt=%.2f mining=%.2f ; level grows at g_pop=%.2f (base free)', ...
                   share_n_nm-share_n_nmk, share_n_nmk, share_n_m, g_N);
L{end+1} = '';
L{end+1} = sprintf('-- Base-anchored level demo (report_levels, T=%d, base=0) --', T);
for k=1:size(demo,1)
    nm = matlab.lang.makeValidName(demo{k,1});
    v = lvlpaths.(nm);
    L{end+1} = sprintf('   %-22s drift %.3f%%/q -> level path [%.2f .. %.2f] over %dq', demo{k,1}, demo{k,2}, v(1), v(end), T);
end
L{end+1} = '';
if isempty(warns)
    L{end+1} = 'CONSISTENCY: all HARD asserts PASS; no warnings.';
else
    L{end+1} = 'CONSISTENCY: all HARD asserts PASS. WARNINGS (surfaced calibration tensions):';
    for k=1:numel(warns), L{end+1} = sprintf('  [WARN] %s', warns{k}); end
end
L{end+1} = '======================================================================================';
txt = strjoin(L, '\n');
fprintf('\n%s\n', txt);
fid = fopen('gates/levels_ss_report.txt','w'); fprintf(fid,'%s\n',txt); fclose(fid);

% return struct for programmatic use
ss = struct('CY',w_c,'IBY',w_ib,'IHY',w_ih,'GY',w_g,'XY',w_x,'MY',w_m, ...
            'g_y',g_y,'g_pop',g_pop,'nom_trend',nom_trend,'real_short',real_short, ...
            'wacc',wacc,'uc_k',uc_k,'IK',IK,'KY_acc',KY_acc,'KY_jorg',KY_jorg,'alpha_net',alpha_net, ...
            'labour_share',labour_share,'warns',{warns});
fprintf('\nlevels_ss: done (struct ss returned; report -> levels_ss_report.txt).\n');
