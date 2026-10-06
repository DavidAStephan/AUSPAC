% make_shock_csvs.m -- one CSV per standard shock, for downstream plotting/analysis.
%
% WHAT THIS IS. The same ten standard shocks, the same regime-specific normalisation and the
% same variable definitions as standard_shocks_run.m / STANDARD_SHOCKS.txt -- re-emitted as
% machine-readable per-shock CSVs instead of a formatted report. The numbers are identical by
% construction: this file reads the SAME state-space objects, applies the SAME scale = target/base
% normalisation, and uses the SAME unit conventions. It is a re-shaping, not a re-measurement.
%
% COLUMNS (units are in the names; the two-class doctrine is applied here, not left to the reader):
%   regime                          0 = backward belief VAR (PRODUCTION), 1 = full MCE, 2 = HYBRID
%   quarter                         1..H after the impulse
%   gdp_pct                         real GDP, % deviation from baseline level      (100*ln_Q)
%   consumption_pct                 household consumption, % dev                   (100*ln_C)
%   business_investment_pct         business investment, % dev                     (100*ln_IB)
%   dwelling_investment_pct         dwelling investment, % dev                     (100*ln_IH)
%   govt_consumption_pct            public consumption, % dev                      (100*ln_G)
%   govt_investment_pct             public investment, % dev                       (100*ln_IG)
%   exports_pct                     exports, % dev                                 (100*ln_x_level)
%   imports_pct                     imports, % dev                                 (100*ln_m_level)
%   unemployment_rate_pp            unemployment rate, pp deviation                (u_meas_rep, already pp)
%   unemployment_gap_pp             unemployment GAP, pp deviation                 (100*u_gap, fraction->pp)
%   cpi_inflation_qtr_pp            CPI inflation, pp change in the QUARTERLY rate  (pi_au, %/q)
%   gdp_deflator_inflation_qtr_pp   GDP-deflator inflation, pp change, quarterly    (piQ, %/q)
%   policy_rate_ann_pp              policy rate, pp deviation, ANNUALISED           (4*i_au)
%   policy_rate_qtr_pp              policy rate, pp deviation, quarterly (model-native, i_au)
%   real_exchange_rate_pct          real exchange rate, % dev; NEGATIVE = APPRECIATION
%                                                                  (100*s_gap + s_bar)
%
% ⚠ TOTALS, NOT PAC CYCLICAL PIECES. The investment columns read ln_IB / ln_IH -- the GDP
% expenditure components -- NOT ln_ib_level / ln_ih_level, which are only the cyclical PAC parts
% (ln_IB = ln_IB_star + ln_ib_level, and the star legs MOVE on a monetary shock through
% -sigma_nm*Delta rKB_hat and kappa_ih_inc*Delta pv_yh). Reading the cyclical piece understates
% business investment by ~40% on a 100bp tightening (-2.14 vs -3.53 at Q10). standard_shocks_run.m
% carried exactly that mismatch under a "Business investment" label until 2026-08-20; both are
% fixed, and the CSVs now agree with CURRENT_IRF_PINS.txt and the RDP's Section 11.1 table.
%
% ⚠ THE EXPENDITURE COMPONENTS DO NOT ADD TO GDP IN THIS FILE, and that is not an error. The
% model's expenditure identity is a WEIGHTED GROWTH-CONTRIBUTION identity (yhat_dom at
% au_pac.mod's dln_* aggregation) carrying steady-state expenditure shares, an inventories leg
% and the mining/agriculture supply split. These columns are each series' OWN % deviation, which
% is what an IRF chart wants; to rebuild GDP you need the share weights, not a bare sum.
%
% ⚠ SHOCK SIZES ARE NORMALISED WITHIN EACH REGIME (standard_shocks_run's design, retained): 100bp
% is 100bp in every regime, a 10% appreciation is 10% in every regime. The impulse actually used
% differs across regimes and is written to shock_index.csv so any large divergence is visible.
%
% Leaves the build in REGIME=0 (production). Run:
%   matlab -sd dynare -batch "run('<repo>/research/comparators/standard_shocks_2026-08-19/make_shock_csvs.m')"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/dynare');
OUT = '/Users/davidstephan/Documents/AUSPAC/research/comparators/standard_shocks_2026-08-19/csv';
if exist(OUT,'dir')~=7, mkdir(OUT); end

H = 200;   % quarters written per regime (long enough for the three PERMANENT shocks to converge)

S = {
 'eps_i',        '1qtr 100bp monetary policy tightening',        'i_au_q1',    0.25
 'eps_c',        'household consumption +1% of GDP at its peak', 'c_gdp_pk',   1.00
 'eps_s',        '1qtr 10% exchange rate APPRECIATION',          'rer_q1',   -10.00
 'eps_g',        'govt consumption +1% of GDP at its peak',      'g_gdp_pk',   1.00
 'eps_ibar_us',  'world interest rate +1pp',                     'ibarus_q1',  0.25
 'eps_ustar',    'NAIRU -1pp',                                   'ustar_q1',  -1.00
 'eps_pibar_au', 'inflation target +1pp',                        'pibar_q1',   0.25
 'eps_pop_bar',  'population +1% (PERMANENT)',                   'pop_lr',     0.01
 'eps_tot_perm', 'commodity prices +10% (PERMANENT)',            'pcombar',   10.00
 'eps_wdr',      'world demand +1% (PERMANENT)',                 'wdr_lr',     0.01
};

COLS = {'gdp_pct','consumption_pct','business_investment_pct','dwelling_investment_pct', ...
        'govt_consumption_pct','govt_investment_pct','exports_pct','imports_pct', ...
        'unemployment_rate_pp','unemployment_gap_pp','cpi_inflation_qtr_pp', ...
        'gdp_deflator_inflation_qtr_pp','policy_rate_ann_pp','policy_rate_qtr_pp', ...
        'real_exchange_rate_pct'};

nS = size(S,1);
DATA = cell(nS,3);          % {shock, regime+1} -> H x numel(COLS)
SCALE = nan(nS,3);
for regime = [0 1 2]
    eval(sprintf('dynare au_pac.mod -DREGIME=%d nograph nolog noclearall fast', regime));
    assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', sprintf('make_shock_csvs(R%d)', regime));
    dr = oo_.dr; iv = dr.order_var;
    if isfield(dr,'nstatic'), ns=dr.nstatic; np=dr.npred; nb=dr.nboth;
    else,                     ns=M_.nstatic; np=M_.npred; nb=M_.nboth; end
    sidx = iv(ns+(1:(np+nb)));
    endo = cellstr(M_.endo_names); exo = cellstr(M_.exo_names);
    gi = @(n) find(strcmp(endo,n),1);
    pn = cellstr(M_.param_names);
    share_c = M_.params(strcmp(pn,'w_c'));  share_g = M_.params(strcmp(pn,'w_gc'));

    for k = 1:nS
        nm = S{k,1}; j = find(strcmp(exo,nm),1);
        if isempty(j), continue, end
        T = max(H,400);                      % simulate long, write H (the pop/pcom/wdr bases read Q399)
        Y = zeros(M_.endo_nbr,T); u = zeros(M_.exo_nbr,1); u(j) = 1.0;
        Y(iv,1) = dr.ghu*u;
        for t = 2:T, Y(iv,t) = dr.ghx*Y(sidx,t-1); end

        switch S{k,3}   % identical normalisation to standard_shocks_run.m
          case 'i_au_q1',   base = Y(gi('i_au'),1);
          case 'c_gdp_pk',  [~,q]=max(abs(Y(gi('ln_C'),1:40))); base = 100*Y(gi('ln_C'),q)*share_c;
          case 'rer_q1',    base = 100*Y(gi('s_gap'),1) + Y(gi('s_bar'),1);
          case 'g_gdp_pk',  [~,q]=max(abs(Y(gi('ln_G'),1:40))); base = 100*Y(gi('ln_G'),q)*share_g;
          case 'ibarus_q1', base = Y(gi('ibar_us'),1);
          case 'ustar_q1',  base = Y(gi('u_star_gap'),1);
          case 'pibar_q1',  base = Y(gi('pibar_au'),1);
          case 'pop_lr',    base = Y(gi('ln_Leff_cyc'),399);
          case 'pcombar',   base = Y(gi('pcom_bar'),399);
          case 'wdr_lr',    base = Y(gi('ln_wdr_dd'),399);
        end
        if abs(base) < 1e-12, continue, end
        sc = S{k,4}/base; Y = Y*sc;
        SCALE(k,regime+1) = sc;

        M = [ 100*Y(gi('ln_Q'),1:H)
              100*Y(gi('ln_C'),1:H)
              100*Y(gi('ln_IB'),1:H)
              100*Y(gi('ln_IH'),1:H)
              100*Y(gi('ln_G'),1:H)
              100*Y(gi('ln_IG'),1:H)
              100*Y(gi('ln_x_level'),1:H)
              100*Y(gi('ln_m_level'),1:H)
                  Y(gi('u_meas_rep'),1:H)
              100*Y(gi('u_gap'),1:H)
                  Y(gi('pi_au'),1:H)
                  Y(gi('piQ'),1:H)
              4*  Y(gi('i_au'),1:H)
                  Y(gi('i_au'),1:H)
              100*Y(gi('s_gap'),1:H) + Y(gi('s_bar'),1:H) ]';
        DATA{k,regime+1} = M;
    end
end

% ---- write one CSV per shock (all three regimes stacked, `regime` column) ----
for k = 1:nS
    nm = S{k,1};
    f = fopen(fullfile(OUT, sprintf('%s.csv', nm)), 'w');
    fprintf(f, 'regime,quarter,%s\n', strjoin(COLS, ','));
    for regime = [0 1 2]
        M = DATA{k,regime+1};
        if isempty(M), continue, end
        for t = 1:size(M,1)
            fprintf(f, '%d,%d', regime, t);
            fprintf(f, ',%.6f', M(t,:));
            fprintf(f, '\n');
        end
    end
    fclose(f);
    fprintf('wrote %s.csv\n', nm);
end

% ---- index: what each shock is, and the impulse actually used per regime ----
f = fopen(fullfile(OUT,'shock_index.csv'), 'w');
fprintf(f, 'shock,description,normalised_to,target_size,impulse_R0,impulse_R1,impulse_R2\n');
for k = 1:nS
    fprintf(f, '%s,"%s",%s,%.4f,%.8g,%.8g,%.8g\n', S{k,1}, S{k,2}, S{k,3}, S{k,4}, ...
            SCALE(k,1), SCALE(k,2), SCALE(k,3));
end
fclose(f);
fprintf('wrote shock_index.csv\n');

dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast   % restore production build
fprintf('\nmake_shock_csvs: done; build restored to REGIME=0.\n');
