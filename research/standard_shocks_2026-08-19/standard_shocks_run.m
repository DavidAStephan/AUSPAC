function standard_shocks_run(regime)
% standard_shocks_run(regime) -- engine for the standard shock battery, one expectation regime.
% Supersedes the single-regime standard_shocks.m.
%
%   matlab -sd dynare -batch "addpath(<here>); standard_shocks_run(0)"   % production backward VAR
%   matlab -sd dynare -batch "addpath(<here>); standard_shocks_run(1)"   % full MCE
%   matlab -sd dynare -batch "addpath(<here>); standard_shocks_run(2)"   % HYBRID (financial fwd, real VAR)
%
% Each impulse is NUMERICALLY NORMALISED **within its own regime**, so the shock has the same
% ECONOMIC size in all three (100bp is 100bp everywhere, 10% appreciation is 10% everywhere).
% The alternative -- a common impulse -- would confound the response with a differing shock size,
% because the impact of eps_i on i_au and of eps_s on the RER both depend on the regime.
% The impulse actually used is recorded per regime so any large divergence is visible.
%
% UNITS: fraction class (ln_Q, ln_C, s_gap) printed x100; percent class (i_au, pi_au, piQ,
% u_meas_rep, s_bar) as is; cash rate ANNUALISED (x4); RER = 100*s_gap + s_bar, NEGATIVE = APPRECIATION.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
evalin('base', sprintf('dynare au_pac.mod -DREGIME=%d nograph noclearall', regime));
M_ = evalin('base','M_'); oo_ = evalin('base','oo_');

T = 400;
dr = oo_.dr; iv = dr.order_var;
if isfield(dr,'nstatic'), ns=dr.nstatic; np=dr.npred; nb=dr.nboth;
else,                     ns=M_.nstatic; np=M_.npred; nb=M_.nboth; end
sidx = iv(ns + (1:(np+nb)));
endo = cellstr(M_.endo_names); exo = cellstr(M_.exo_names);
gi = @(n) find(strcmp(endo,n));

pnames  = cellstr(M_.param_names);
share_c = M_.params(strcmp(pnames,'w_c'));
share_g = M_.params(strcmp(pnames,'w_gc'));

S = {
 'eps_i',        '1qtr 100bp monetary policy tightening',             'i_au_q1',    0.25
 'eps_c',        'household consumption +1% of GDP at its PEAK',      'c_gdp_pk',   1.00
 'eps_s',        '1qtr 10% exchange rate APPRECIATION',               'rer_q1',   -10.00
 'eps_g',        'govt consumption +1% of GDP at its PEAK (note P3)', 'g_gdp_pk',   1.00
 'eps_ibar_us',  'world interest rate +1pp (note P1)',                'ibarus_q1',  0.25
 'eps_ustar',    'NAIRU -1pp (note P2)',                              'ustar_q1',  -1.00
 'eps_pibar_au', 'inflation target +1pp (note P1)',                   'pibar_q1',   0.25
 'eps_pop_bar',  'population +1% (PERMANENT)',                        'pop_lr',     0.01
 'eps_tot_perm', 'commodity prices +10% (PERMANENT)',                 'pcombar',   10.00
 'eps_wdr',      'world demand +1% (PERMANENT) (note P9)',            'wdr_lr',     0.01
};

R = struct(); R.regime = regime; R.T = T; R.S = S;
R.endo_nbr = M_.endo_nbr; R.exo_nbr = M_.exo_nbr; R.param_nbr = M_.param_nbr;
R.share_c = share_c; R.share_g = share_g;

for k = 1:size(S,1)
    nm = S{k,1}; j = find(strcmp(exo,nm));
    if isempty(j), R.data.(nm) = nan(7,T); R.scale.(nm) = NaN; continue, end

    Y = zeros(M_.endo_nbr,T); u = zeros(M_.exo_nbr,1); u(j)=1.0;
    Y(iv,1) = dr.ghu*u;
    for t=2:T, Y(iv,t) = dr.ghx*Y(sidx,t-1); end

    switch S{k,3}
      case 'i_au_q1',    base = Y(gi('i_au'),1);
      case 'c_gdp_pk',   [~,q]=max(abs(Y(gi('ln_C'),1:40))); base = 100*Y(gi('ln_C'),q)*share_c;
      case 'rer_q1',     base = 100*Y(gi('s_gap'),1) + Y(gi('s_bar'),1);
      case 'g_gdp_pk',   [~,q]=max(abs(Y(gi('ln_G'),1:40))); base = 100*Y(gi('ln_G'),q)*share_g;
      case 'ibarus_q1',  base = Y(gi('ibar_us'),1);
      case 'ustar_q1',   base = Y(gi('u_star_gap'),1);
      case 'pibar_q1',   base = Y(gi('pibar_au'),1);
      case 'pop_lr',     base = Y(gi('ln_Leff_cyc'),399);
      case 'pcombar',    base = Y(gi('pcom_bar'),399);
      case 'wdr_lr',     base = Y(gi('ln_wdr_dd'),399);   % de-drifted world-demand level (RW: one impulse = permanent shift)
    end
    if abs(base) < 1e-12
        R.data.(nm) = nan(7,T); R.scale.(nm) = NaN; continue
    end
    scale = S{k,4}/base; Y = Y*scale;

    R.data.(nm) = [ 100*Y(gi('ln_Q'),:)
                        Y(gi('u_meas_rep'),:)
                    4*  Y(gi('i_au'),:)
                    100*Y(gi('s_gap'),:) + Y(gi('s_bar'),:)
                    100*Y(gi('ln_C'),:)
                        Y(gi('piQ'),:)
                        Y(gi('pi_au'),:)
                    100*Y(gi('ln_IB'),:)           % row 8: business investment, the GDP EXPENDITURE COMPONENT (composition vs ECB-BASE/FR-BDF: both are investment-led on eps_i). FIXED 2026-08-20: was ln_ib_level, which is only the CYCLICAL PAC piece (ln_IB = ln_IB_star + ln_ib_level, and the star leg moves via -sigma_nm*Delta rKB_hat) -- that understated the 100bp response by ~40% (-2.16 vs -3.53) under a "Business investment" label and disagreed with CURRENT_IRF_PINS.txt, the ECB matrix and RDP Sec 11.1, all of which report ln_IB.
                    100*Y(gi('ln_IH'),:)           % row 9: dwelling investment (the AU mortgage-channel leg), same fix: was ln_ih_level (cyclical piece only).
                    100*Y(gi('ln_x_level'),:)      % row 10: exports (2026-08-14 expenditure extension)
                    100*Y(gi('ln_m_level'),:)      % row 11: imports
                    100*Y(gi('ln_G'),:)            % row 12: public consumption (de-trended level)
                    100*Y(gi('ln_IG'),:) ];        % row 13: public investment
    R.scale.(nm) = scale;
end

out = fullfile(fileparts(mfilename('fullpath')), sprintf('stdshock_regime%d.mat', regime));
save(out,'-struct','R');
fprintf('standard_shocks_run: regime=%d endo=%d wrote %s\n', regime, M_.endo_nbr, out);
end
