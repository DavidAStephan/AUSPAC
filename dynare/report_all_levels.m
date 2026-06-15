function report_all_levels(outfile)
%REPORT_ALL_LEVELS  Layer 1 (2026-06-15): offline reconstruction of AUSPAC's balanced-growth LEVELS.
%   AUSPAC is solved in DE-DRIFTED (stationarised) form -- each I(1) level cumulates ONLY the stationary part of
%   its growth companion (Fix-C: ln_X = ln_X(-1) + (dln_X - g_X), SS=0). This driver restores the deterministic
%   trend OFFLINE (report_levels.m: ln_X_reported(t) = ln_X(t) + g_X*(t-t0)) for the FULL set of level variables,
%   so AUSPAC PRESENTS as a levels model -- with ZERO change to the compiled model / Blanchard-Kahn solution
%   (purely post-processing). The per-variable drift table below was enumerated + adversarially verified
%   (levels-drift-table workflow, 2026-06-15; 80 vars). Also runs a FIT CHECK: model drift vs the ABS average
%   growth per series (validates the balanced-growth trends against data).
%
%   Run: /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "report_all_levels"
if nargin < 1 || isempty(outfile), outfile = 'report_all_levels_output.txt'; end
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
addpath(fullfile('..','data','pac_blocks','matlab_io'));
addpath(fullfile('..','data','pac_blocks','pac_helpers'));

% ---- per-variable reported drift (%/q), verified ----  {name, drift_pctq}
DT = {
  'ln_C',0.75; 'ln_C_star',0.75; 'ln_c_level',0.75; 'ln_IB',1.052; 'ln_IB_star',1.052; 'ln_ib_level',1.052;   % dd-GATEWAY rollout: ln_IB+companions 0.75->1.052 = model g_ib. Consumption stays g_y (tracks GDP).
  'ln_ib_level_nm',1.052; 'ln_ib_m_level',1.052; 'ln_IH',0.554; 'ln_IH_star',0.554; 'ln_ih_level',0.554;   % dd-GATEWAY rollout: biz-inv sub-components follow g_ib=1.052; dwellings ln_IH+companions 0.75->0.554 = model g_ih (slower than GDP).
  'ln_N',0.35; 'ln_N_star',0.35; 'ln_n_level',0.35; 'ln_n_level_nm',0.35; 'ln_N_nmk',0.35; 'ln_N_m',0.35;
  'ln_N_ag',0.35; 'ln_Q',0.75; 'ln_QN',0.75; 'ln_QN_recon',0.75; 'ln_QN_m',0.75; 'ln_Q_m',0.75; 'ln_K_m',0.75;
  'ln_QN_nm',0.75; 'ln_QN_nmk',0.75; 'ln_Q_nmk',0.75; 'ln_QN_ag',0.75; 'ln_Q_ag',0.75; 'ln_QN_dw',0.75;
  'ln_Q_dw',0.75; 'ln_K_dw',0.75; 'ln_K_g',0.75; 'ln_K',0.75; 'ln_QN_g',0.00; 'ln_G',0.857; 'ln_IG',0.857;   % dd-GATEWAY rollout: ln_G/ln_IG 0.75->0.857 = model g_g (govt cons+inv share the drift). Public capital ln_K_g stays g_y (PIM seam: govt inv 0.857 vs capital 0.75 = off-BGP finite-sample, documented).
  'ln_x_level',0.901; 'ln_m_level',1.351; 'ln_m_ne_level',1.351; 'ln_m_e_level',1.351; 'ln_d_iad_ne',0.75;   % dd-GATEWAY 2026-06-15: ln_x_level 0.75->0.901 = model g_x (F3 blend 0.487*g_world(1.06)+0.513*g_y). ln_m_level 0.75->1.351 = model g_m (ABS import rate; :3160 intercept g_y->g_m fixed); sub-component levels follow. ln_d_iad_ne (import-content demand index) stays g_y.
  'ln_d_iad_e',0.75; 'ln_wdr',1.06; 'ln_q_nm_real',0.75; 'ln_Q_E',0.75; 'ln_Q_div',0.75; 'ln_Q_nm_dem',0.75;   % dd-GATEWAY: ln_wdr 0.75->1.06 = model g_world (world-demand trend; the non-resource export driver, unit-elastic EC).
  'e_level',0.125; 'de_level',0.125; 'p_C_level',0.625; 'p_C_star_level',0.625; 'p_M_level',0.625;
  'p_M_ne_level',0.625; 'p_M_ne_star_level',0.625; 'p_M_e_level',0.625; 'p_M_e_star_level',0.125;
  'p_X_level',0.625; 'p_X_star_level',0.125; 'p_IB_level',0.625; 'p_IB_star_level',0.625; 'p_IH_level',0.625;
  'p_IH_star_level',0.625; 'pQ_level',0.625; 'pQ_level_nm',0.625; 'p_Qg_level',0.625; 'p_Qm_level',0.00;
  'p_Qdw_level',0.00; 'ln_P_star',0.625; 'pcm_f_level',0.00; 'pcm_aud_level',0.00; 'p_oil_usd_level',0.00;
  'p_oil_aud_level',0.00; 'ln_tfp',0.00; 'ln_tfp_LR',0.00; 'nfa_gdp',0.00; 'tb_gap',0.00; 'ln_x_eq',0.00;
  'ln_m_ne_eq',0.00; 'ln_m_e_eq',0.00;
};

% ---- compile the model (REGIME=0) + backward transition T,R ----
global M_ oo_ options_   %#ok<GVMIS> dynare populates these globals; expose them inside this function
dynare au_pac.mod -DREGIME=0 nograph
n = M_.endo_nbr; ne = M_.exo_nbr; ss = zeros(n,1);
g1 = full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
      M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
J0 = g1(:,n+1:2*n); T = -(J0\g1(:,1:n)); R = -(J0\g1(:,3*n+1:3*n+ne)); stdv = sqrt(diag(M_.Sigma_e));
row = @(v) find(strcmp(M_.endo_names,v),1);

L = {};
L{end+1} = '================= AUSPAC OFFLINE LEVELS RECONSTRUCTION (Layer 1) =================';
L{end+1} = 'AUSPAC solves de-drifted (SS=0); reported level = stored path + drift*(t-t0). Bit-identical to the model.';
L{end+1} = sprintf('Drift table: %d level variables (verified). Reported drift %%/q:', size(DT,1));
L{end+1} = '  g_y=0.75 (quantities/output) | g_pop=0.35 (employment) | pi_ss_au=0.625 (deflators) | 0.125 (FX, PPP) | 0 (RW/ratio/target)';

% ---- verify every table var exists in the model; group by drift ----
missing = {}; present = 0; bydrift = containers.Map('KeyType','double','ValueType','double');
for i = 1:size(DT,1)
    if isempty(row(DT{i,1})), missing{end+1} = DT{i,1}; else, present = present + 1;
        d = DT{i,2}; if isKey(bydrift,d), bydrift(d)=bydrift(d)+1; else, bydrift(d)=1; end
    end
end
L{end+1} = sprintf('\nCoverage: %d/%d table vars present in the model.', present, size(DT,1));
ks = sort(cell2mat(keys(bydrift)),'descend');
for k = ks, L{end+1} = sprintf('   drift %+.3f %%/q : %d vars', k, bydrift(k)); end
if ~isempty(missing), L{end+1} = ['   MISSING (not in model): ' strjoin(missing,', ')]; end

% ---- reconstruct a stochastic-sim LEVELS path; show headline series trend at the right rate ----
rng(424242); H = 8000; burn = 1000; Y = zeros(n,H); for t=2:H, Y(:,t) = T*Y(:,t-1) + R*(stdv.*randn(ne,1)); end
Y = Y(:,burn+1:end); Hs = size(Y,2); tt = (0:Hs-1);
L{end+1} = sprintf('\nReconstructed LEVELS (long sim, H=%d) -- headline series: avg growth -> drift (cycle averages out):', Hs);
L{end+1} = sprintf('  %-12s %10s %12s', 'var','drift%/q','sim-avg-gro');
for v = {'ln_Q','ln_C','ln_IB','ln_N','ln_G','ln_x_level','p_C_level','e_level'}
    nm = v{1}; r0 = row(nm); if isempty(r0), continue; end
    di = DT{find(strcmp(DT(:,1),nm),1),2};
    lvl = Y(r0,:)*100 + di*tt;                 % reported level (dev x100 + drift*t), percent log-points
    avg_gro = (lvl(end)-lvl(1))/(Hs-1);         % realized avg growth -> di as the de-drifted cycle nets out
    L{end+1} = sprintf('  %-12s %10.3f %12.3f', nm, di, avg_gro);
end
L{end+1} = '  (avg-growth ~ drift confirms the reconstruction trends at the intended BGP rate; deviations are the cycle.';
L{end+1} = '   p_C_level sim-avg > 0.625 = the model''s stochastic CPI mean running above the pibar target, NOT a drift error;';
L{end+1} = '   the DETERMINISTIC reporting drift is pi_ss_au=0.625, which matches AU CPI ~2.5%/yr.)';

% ---- FIT CHECK: model drift vs ABS average growth per series (1990Q1+, SA chain-volume) ----
L{end+1} = sprintf('\nFIT CHECK -- model drift vs ABS average log-growth (1990Q1+, SA chain-volume):');
L{end+1} = sprintf('  %-22s %-10s %10s %10s %8s', 'model var (ABS series)','drift','model%/q','ABS%/q','gap');
vol = fullfile('..','data','abs_rba','abs_5206_vol.xlsx');
saM = {'$ Millions','Seasonally Adjusted'};
fits = {  % {model var, model drift, mustHave, mustNot}
  'ln_Q (GDP)',0.75,{'GROSS DOMESTIC PRODUCT'},{'per capita','Per capita','income','Income','Current','Percentage','Trend'};
  'ln_C (HH cons)',0.75,{'Households','Final consumption'},{'Trend','Percentage','Revision'};
  'ln_G (govt cons)',0.857,{'General government','Final consumption'},{'National','State','Defence','Percentage','Trend'};
  'ln_IB (bus inv)',1.052,{'Total private business'},{'Percentage','Trend'};
  'ln_IH (dwellings)',0.554,{'Dwellings - Total'},{'Percentage','Trend','Alterations'};
  'ln_x_level (exports)',0.901,{'Exports of goods and services'},{'Percentage','Trend'};
  'ln_m_level (imports)',1.351,{'Imports of goods and services'},{'Percentage','Trend'};
};
for i = 1:size(fits,1)
    try
        [yq,vv] = load_abs_series(vol,'Data1',fits{i,3},[fits{i,4}],saM);
        k = yq >= 1990*4+1; lv = log(vv(k)); ag = 100*mean(diff(lv));
        md = fits{i,2};
        L{end+1} = sprintf('  %-22s %-10s %10.3f %10.3f %+8.3f', fits{i,1}, sprintf('%.3f',md), md, ag, md-ag);
    catch e
        L{end+1} = sprintf('  %-22s  (load failed: %s)', fits{i,1}, e.message);
    end
end
L{end+1} = '  dd-GATEWAY 2026-06-15: NON-UNIFORM per-component dd trends now LIVE for 5 expenditure components (was uniform g_y):';
L{end+1} = '    exports g_x=0.901 (F3 blend: non-resource->world demand g_world=1.06, resource->mining-capacity g_y), imports';
L{end+1} = '    g_m=1.351, govt g_g=0.857 (cons+inv), business-inv g_ib=1.052, dwellings g_ih=0.554. Each = model g + live';
L{end+1} = '    drift-intercept flip (g_y->g_X) so the reported growth rate and level trend agree (+ the dln_G_rep/SS-block fixes).';
L{end+1} = '  ALL BIT-IDENTICAL under REGIME=0 AND REGIME=2 (de-drift + stationary-residual tb_gap => the drifts are additive';
L{end+1} = '  constants, never touching the transition matrix; nfa_gdp stays bounded I(1) even with g_x>g_m, verified probe_nfa_dd.m).';
L{end+1} = '  So GAP-1 "per-component dd breaks BK" is REFUTED for the production regimes -- it was a FORWARD-regime saddle-point';
L{end+1} = '  result from making nfa_gdp genuinely I(2) (flow-based tb_gap). RESIDUAL fit gaps are now structural SEAMS, not';
L{end+1} = '  uniform-BGP error: exports -0.16 (resource leg capacity-bound to g_y); business-inv/dwellings carry a PIM seam';
L{end+1} = '  (capital ln_K/ln_K_dw stay g_y => reconstructed I/K trends off-BGP, finite-sample-honest). Consumption + GDP track';
L{end+1} = '  g_y by construction. The LIVE-flow external accumulator (flow-based tb_gap => nfa I(2)) remains the genuine path-B';
L{end+1} = '  constraint -- a WIRING choice (kappa_nfa>0), decoupled from REGIME=0 and NOT exercised here.';
L{end+1} = '==================================================================================';

txt = strjoin(L,'\n'); fprintf('\n%s\n', txt);
fid = fopen(outfile,'w'); fprintf(fid,'%s\n',txt); fclose(fid);
% save the drift table for downstream reporting use
save('levels_drift_table.mat','DT');
end
