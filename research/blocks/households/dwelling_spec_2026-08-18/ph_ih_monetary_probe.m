function ph_ih_monetary_probe(regime)
% ph_ih_monetary_probe(regime) -- register 1.-50 follow-up / investment-family-check 5(a)2:
% MEASURE the AUSPAC house-price monetary response and decompose the dwelling-investment
% response leg by leg. Pure measurement; nothing is written back to au_pac.mod.
%
% Why: the 2026-08-18 investment family check flagged AUSPAC IH/GDP = 1.34 vs family ~3.5 and
% named "AUSPAC's ph monetary response" as [unverified] -- it is the input needed to decide
% whether the residual IH gap lives in the house-price satellite or in the IH equation itself.
% MARTIN eq.(27) beta1 = -0.18 on an UNSCALED real mortgage rate => LR ~ -18% real house prices
% per sustained 100bp; WP1044 rebuilt its housing price as an ECM on user cost (alpha1^P -16.95).
%
%   matlab -sd dynare -batch "addpath('../research/blocks/households/dwelling_spec_2026-08-18'); ph_ih_monetary_probe(0)"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
if nargin<1, regime=0; end
evalin('base', sprintf('dynare au_pac.mod -DREGIME=%d nograph noclearall', regime));
M_ = evalin('base','M_'); oo_ = evalin('base','oo_');

H = 80;  TI = 0.25;                 % horizon; 100bp annualised = 0.25 %/q (repin_irf convention)
dr = oo_.dr; iv = dr.order_var;
if isfield(dr,'nstatic'), ns=dr.nstatic; np=dr.npred; nb=dr.nboth;
else,                     ns=M_.nstatic; np=M_.npred; nb=M_.nboth; end
sidx = iv(ns + (1:(np+nb)));
u = zeros(M_.exo_nbr,1); u(strcmp(cellstr(M_.exo_names),'eps_i')) = TI;
Y = zeros(M_.endo_nbr,H);
Y(iv,1) = dr.ghu*u;
for t=2:H, Y(iv,t) = dr.ghx*Y(sidx,t-1); end

row = @(v) find(strcmp(cellstr(M_.endo_names),v),1);
p   = @(nm) M_.params(strcmp(cellstr(M_.param_names),nm));
g   = @(v) Y(row(v),:).';                      % path of endo v, deviation space
lg  = @(x) [0; x(1:end-1)];                    % one-quarter lag with zero pre-shock history

OUTD = fullfile(fileparts(mfilename('fullpath')));
fid = fopen(fullfile(OUTD, sprintf('results_ph_ih_probe_R%d.txt', regime)),'w');
pr  = @(varargin) fprintf(fid, varargin{:});

pr('ph_ih_monetary_probe -- REGIME=%d, 100bp eps_i (=%.2f %%/q), H=%d\n', regime, TI, H);
pr('units: fraction-class states printed x100 (%%); percent-class (i_*, pi_*) printed as-is.\n');
pr('conventions per CLAUDE.md; ph_gap and ln_ih_level are fraction (log-deviation) class.\n\n');

% ---------------------------------------------------------------- 1. the rate path
i_gap=g('i_gap'); pi_g=g('pi_au_gap'); i_lh=g('i_lh'); uc=g('uc_h_gap');
rpol = i_gap - pi_g;                                        % policy real-rate gap, %/q
ilh_gap = i_lh;   % ghx/ghu paths are ALREADY deviations from SS -- do NOT subtract the SS
                  % constant again (the model's own equations carry it because they are in levels)
pr('=== 1. rate objects (percent class, %%/q; x4 = annualised pp) ===\n');
pr('  %-26s %10s %10s %10s %10s\n','object','@Q1','peak','@Qpk','@Q20');
prow = @(nm,x) pr('  %-26s %10.4f %10.4f %10d %10.4f\n', nm, x(1), x(pk(x)), pk(x), x(20));
prow('i_gap (policy)', i_gap);
prow('i_gap - pi_au_gap (REAL)', rpol);
prow('i_lh gap (mortgage)', ilh_gap);
prow('uc_h_gap (x100 -> %)', 100*uc);
pr('\n');

% ---------------------------------------------------------------- 2. house prices
dph=g('dln_ph'); phg=g('ph_gap'); pheq=g('ph_eq'); hd=g('hd_gap');
pr('=== 2. HOUSE PRICES -- the measurement the family check flagged [unverified] ===\n');
pr('  dln_ph trough %+.4f %%/q @Q%d\n', 100*dph(pk(dph)), pk(dph));
pr('  ph_gap trough %+.4f %% @Q%d   ; @Q20 %+.4f %% ; @Q40 %+.4f %% ; @Q80 %+.4f %%\n', ...
   100*phg(pk(phg)), pk(phg), 100*phg(20), 100*phg(40), 100*phg(min(80,H)));
pr('  ph_eq (target) trough %+.4f %% @Q%d   [beta_phy=beta_phuc=beta_rent_ph=0 -> inert to the cycle]\n', ...
   100*pheq(pk(pheq)), pk(pheq));
pr('  hd_gap @Q20 %+.4f %%   [scarcity leg, alpha_ph_hd=%.4f]\n', 100*hd(20), p('alpha_ph_hd'));
% flow-exact leg decomposition of dln_ph
Lph = [p('rho_ph')*lg(dph), p('alpha_ph_y')*lg(g('yhat_au')), p('alpha_ph_r')*lg(rpol)/100, ...
       -p('lambda_ph')*(lg(phg)-lg(pheq)), p('alpha_ph_hd')*lg(hd)];
nph = {'rho_ph*dln_ph(-1)','alpha_ph_y*yhat(-1)','alpha_ph_r*rpol(-1)/100','-lambda_ph*(ph_gap-ph_eq)(-1)','alpha_ph_hd*hd_gap(-1)'};
pr('  flow-exact check on dln_ph: max|resid| = %.3e\n', max(abs(sum(Lph,2)-dph)));
pr('  cumulative contribution to ph_gap by Q20 (%% of house prices):\n');
for j=1:numel(nph), pr('    %-32s %+8.4f\n', nph{j}, 100*sum(Lph(1:20,j))); end
pr('    %-32s %+8.4f  (= ph_gap @Q20)\n','TOTAL', 100*sum(sum(Lph(1:20,:))));
% analytic sustained-rate long run, for the MARTIN/WP1044 comparison
LRph = p('alpha_ph_r')*(TI/100)/p('lambda_ph');
pr('\n  ANALYTIC sustained-100bp long run (dln_ph=0, hd=0, ph_eq=0):\n');
pr('    ph_gap* = alpha_ph_r*(rpol/100)/lambda_ph = %.4f*%.4f/%.4f = %+.4f  = %+.2f%%\n', ...
   p('alpha_ph_r'), TI/100, p('lambda_ph'), LRph, 100*LRph);
pr('    family comparator: MARTIN eq.(27) beta1 -0.18 unscaled RMR => LR ~ -18%% per 100bp;\n');
pr('    WP1044 housing-price ECM on user cost alpha1^P -16.95. AUSPAC/MARTIN ratio = %.2fx\n', ...
   abs(100*LRph)/18);
pr('\n');

% ---------------------------------------------------------------- 3. dwelling investment
ih=g('ln_ih_level'); ihh=g('ih_hat'); pac=g('pac_expectation_pac_ih'); yh=g('yhat_au');
dih = ih - lg(ih);
pr('=== 3. DWELLING INVESTMENT ===\n');
pr('  ln_ih_level trough %+.4f %% @Q%d ; @Q20 %+.4f %% ; @Q40 %+.4f %%\n', ...
   100*ih(pk(ih)), pk(ih), 100*ih(20), 100*ih(40));
pr('  ih_hat (target) trough %+.4f %% @Q%d\n', 100*ihh(pk(ihh)), pk(ihh));
% flow-exact leg decomposition of diff(ln_ih_level)  [au_pac.mod:2112]
relp = (g('p_IH_level')-g('p_C_level'))/100;
Lih = [p('b0_ih')*(lg(ihh)-lg(ih)), p('b1_ih')*lg(dih), p('b2_ih')*[0;0;dih(1:end-2)], ...
       pac, p('b3_ih')*(yh-lg(yh)), p('b_ph_ih')*(lg(phg)-lg(relp)), ...
       p('c_eg')*lg(dph), p('kappa_ih_pop')*g('dln_pop_bar')];
nih = {'b0_ih*EC(-1)','b1_ih*dln_ih(-1)','b2_ih*dln_ih(-2)','pac_expectation_pac_ih', ...
       'b3_ih*D(yhat_au)','b_ph_ih*relprice','c_eg*dln_ph(-1)','kappa_ih_pop*dln_pop_bar'};
pr('  flow-exact check on diff(ln_ih_level): max|resid| = %.3e\n', max(abs(sum(Lih,2)-dih)));
qq = [8 12 20 40];
pr('  cumulative leg contributions to ln_ih_level (%%):\n');
pr('    %-30s %9s %9s %9s %9s\n','leg','@Q8','@Q12','@Q20','@Q40');
for j=1:numel(nih)
    pr('    %-30s %+9.4f %+9.4f %+9.4f %+9.4f\n', nih{j}, ...
       100*sum(Lih(1:qq(1),j)), 100*sum(Lih(1:qq(2),j)), 100*sum(Lih(1:qq(3),j)), 100*sum(Lih(1:qq(4),j)));
end
pr('    %-30s %+9.4f %+9.4f %+9.4f %+9.4f\n','TOTAL (= ln_ih_level)', ...
   100*sum(sum(Lih(1:qq(1),:))), 100*sum(sum(Lih(1:qq(2),:))), 100*sum(sum(Lih(1:qq(3),:))), 100*sum(sum(Lih(1:qq(4),:))));
pr('\n');

% ---------------------------------------------------------------- 4. target decomposition
Lt = [p('rho_ih_aux')*lg(ihh), p('a_ih_y')*lg(g('ln_Leff_cyc')), p('a_ih_i')*lg(i_gap)/100, ...
      p('a_ih_pi')*lg(pi_g)/100, p('a_ih_u')*lg(g('u_gap')), p('a_ih_uc')*lg(uc), ...
      p('a_ih_hd')*lg(hd), p('a_ih_ph')*lg(phg), -p('a_ih_pnew')*lg(relp)];
nt = {'rho_ih_aux*ih_hat(-1)','a_ih_y*ln_Leff_cyc(-1)','a_ih_i*i_gap(-1)','a_ih_pi*pi_gap(-1)', ...
      'a_ih_u*u_gap(-1)','a_ih_uc*uc_h_gap(-1)','a_ih_hd*hd_gap(-1)','a_ih_ph*ph_gap(-1)','-a_ih_pnew*relprice(-1)'};
pr('=== 4. TARGET ih_hat leg decomposition [au_pac.mod:2118] ===\n');
pr('  flow-exact check: max|resid| = %.3e\n', max(abs(sum(Lt,2)-ihh)));
pr('    %-30s %9s %9s %9s\n','leg (level contribution, %)','@Q8','@Q20','@Q40');
for j=1:numel(nt)
    if all(Lt(:,j)==0), continue; end
    pr('    %-30s %+9.4f %+9.4f %+9.4f\n', nt{j}, 100*Lt(qq(1),j), 100*Lt(20,j), 100*Lt(40,j));
end
pr('\n');

% ------------------------------------------------- 5. counterfactual: MARTIN-scale ph channel
% Linear model => scaling alpha_ph_r scales the ph path proportionally in the ph block, but ph
% feeds back (wealth->C->yhat->ph). This is a PARTIAL (own-block) counterfactual: report the
% direct arithmetic and label it as such.
kM = 18/abs(100*LRph);
ceg_only  = 100*sum(Lih(1:20,strcmp(nih,'c_eg*dln_ph(-1)')));
aph_only  = 100*Lt(20,strcmp(nt,'a_ih_ph*ph_gap(-1)'));
pr('=== 5. PARTIAL counterfactual: what a MARTIN-scale house-price response is worth to IH ===\n');
pr('  [PARTIAL/rough -- scales the two ph->IH legs only; ignores the ph->wealth->C->yhat loop\n');
pr('   and any re-solution of the model. An upper bound on the direct arithmetic.]\n');
pr('  scale factor needed to reach MARTIN LR -18%%/100bp: k = %.1fx\n', kM);
pr('  c_eg*dln_ph leg  @Q20: %+.4f  -> x%.1f = %+.4f  (delta %+.4f)\n', ceg_only, kM, kM*ceg_only, (kM-1)*ceg_only);
pr('  a_ih_ph in target@Q20: %+.4f  -> x%.1f = %+.4f  (delta %+.4f, before b0_ih transmission)\n', aph_only, kM, kM*aph_only, (kM-1)*aph_only);
pr('  ln_ih_level @Q20 = %+.4f%%; direct-arithmetic counterfactual ~ %+.4f%%\n', ...
   100*ih(20), 100*ih(20) + (kM-1)*ceg_only + (kM-1)*aph_only);
pr('\n');

% ---------------------------------------------------------------- 6. headline ratios
lnQ=g('ln_Q');
pr('=== 6. headline ratios vs family ===\n');
pr('  ln_Q trough %+.4f %% @Q%d ; ln_ih_level trough %+.4f %% @Q%d ; IH/GDP = %.2f\n', ...
   100*lnQ(pk(lnQ)), pk(lnQ), 100*ih(pk(ih)), pk(ih), abs(ih(pk(ih))/lnQ(pk(lnQ))));
pr('  family: FR-BDF WP1044 IH/GDP 3.6 ; MARTIN ~3.8 (Experiment A) ; AUSPAC 1.34 (2026-08-18 check)\n');
fclose(fid);
type(fullfile(OUTD, sprintf('results_ph_ih_probe_R%d.txt', regime)));

function q = pk(x)                                   % index of largest absolute deviation
[~,q] = max(abs(x));
end
end
