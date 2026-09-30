% demand_va_adding_up.m -- WHY DOES DEMAND-SIDE GDP MOVE MORE THAN GVA?
%
% The national accounts require GDP(E) == GDP(P) + net taxes on products. Holding net taxes
% constant, the GROWTH of demand-side GDP must equal the growth of value added, exactly. AUSPAC
% models no separate tax wedge, so any wedge between the two aggregators is a model property,
% not an accounting concept. This script measures where it comes from.
%
% PART 1 (static, from compiled params). For each final-demand component j the model routes
% demand into value added through two content coefficients, m_j (market VA) and n_j (non-market
% VA), plus an import content. The accounts require, per component,
%       m_j + n_j + (mining VA) + (dwellings VA) + (agriculture VA) + import + tax = 1,
% because every dollar of final demand is met by domestic value added somewhere or by an import.
% AUSPAC carries m_j and n_j only: mining, dwellings and agriculture VA are supply-determined and
% read no demand signal. PART 1 prints, per component, what is routed and what is left over.
%
% PART 2 (dynamic, 100bp eps_i). Decomposes BOTH aggregates leg by leg on the same IRF path:
%   demand side : ln_Q_div = w_c*ln_c_level + w_ib*ln_ib_level + w_ih*ln_ih_level
%                            + w_gc*ln_G + w_gi*ln_IG + w_x*ln_x_level - w_m*ln_m_level + iv_gap
%   VA side     : ln_Q     = w_qn_m*ln_Q_m + w_qn_nm*ln_QN_nm + yhat_nm_dem + w_qn_nmk*ln_Q_nmk
%                            + w_qn_dw*ln_Q_dw + iv_gap + w_qn_ag*ln_Q_ag
% Both are ASSERTED to reconstruct (they are identities in the .mod, :3480 and :2778). The wedge
% is then attributed: how much of the demand impulse never arrives on the VA side, and which
% sectors fail to move.
%
% PART 3 (the marginal-vs-average test). If the sectors excluded from the demand routing are
% inelastic (rent does not fall when consumption falls; food and energy barely do), then the
% observed fall in TOTAL consumption is concentrated in the elastic remainder -- so the content
% coefficient applied at the MARGIN should exceed the AVERAGE content the model applies. PART 3
% quantifies that gap and reports the counterfactual wedge under marginal-content routing.
%
% Read-only w.r.t. the model. Self-locating report. CONCURRENCY: owns archive/au_pac/.
% Run:  /Applications/MATLAB_R2026a.app/bin/matlab -sd archive -batch "demand_va_adding_up"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph

here = fileparts(mfilename('fullpath'));
repfile = fullfile(here, 'demand_va_adding_up_report.txt');

n = M_.endo_nbr; ne = M_.exo_nbr;
P   = @(nm) M_.params(strcmp(M_.param_names,nm));
row = @(v) find(strcmp(M_.endo_names,v),1);
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'demand_va_adding_up');

dr = oo_.dr;
klag = dr.order_var(M_.nstatic + (1:M_.nspred));
T = zeros(n,n);  T(dr.order_var, klag) = dr.ghx;
R = zeros(n,ne); R(dr.order_var, :)    = dr.ghu;

L = {};
L{end+1} = '=========== DEMAND-SIDE GDP vs GVA: where the wedge comes from (REGIME=0) ===========';
L{end+1} = sprintf('timestamp=%s   dims %d/%d/%d', datestr(now,'yyyy-mm-dd HH:MM:SS'), n, ne, M_.param_nbr);
L{end+1} = 'Accounts requirement: GDP(E) = GDP(P) + net taxes. AUSPAC models NO tax wedge => any';
L{end+1} = 'gap between the two aggregators is a model property. UNITS: all x100 = % of GDP.';

% ---------------------------------------------------------------- PART 1: static content
w_c=P('w_c'); w_ib=P('w_ib'); w_ih=P('w_ih'); w_gc=P('w_gc'); w_gi=P('w_gi'); w_x=P('w_x'); w_m=P('w_m');
m_c=P('m_c'); m_ib=P('m_ib'); m_ih=P('m_ih'); m_g=P('m_g'); m_x=P('m_x');
n_c=P('n_c'); n_ib=P('n_ib'); n_ih=P('n_ih'); n_x=P('n_x'); w_nm_g=P('w_nm_g');
w_ib_m=P('w_ib_m'); phi=P('phi_mcapex_dom');
wqn_m=P('w_qn_m'); wqn_nm=P('w_qn_nm'); wqn_nmk=P('w_qn_nmk'); wqn_dw=P('w_qn_dw'); wqn_ag=P('w_qn_ag');

% market/non-market closures, exactly as check_weight_closure.py checks (a)/(b)
S_m = w_c*m_c + w_ib*m_ib*(1-w_ib_m) + w_ib*phi*w_ib_m + w_ih*m_ih + w_gc*m_g + w_gi*m_ib + w_x*m_x;
S_n = w_c*n_c + w_ib*n_ib*(1-w_ib_m) + w_ih*n_ih + w_gc*w_nm_g + w_gi*n_ib + w_x*n_x;

L{end+1} = '';
L{end+1} = '---- PART 1: how much of a unit of final demand reaches value added ----';
L{end+1} = sprintf('Sum_j w_j*m_j  = %.9f   == w_qn_nm  = %.9f   (Check H (a), exact by construction)', S_m, wqn_nm);
L{end+1} = sprintf('Sum_j w_j*n_j  = %.9f   == w_qn_nmk = %.9f   (Check H (b), exact by construction)', S_n, wqn_nmk);
L{end+1} = sprintf('DEMAND-REACHABLE VA          = %.6f', S_m+S_n);
L{end+1} = sprintf('SUPPLY-ONLY VA (mining %.4f + dwellings %.4f + agriculture %.4f) = %.6f', ...
                   wqn_m, wqn_dw, wqn_ag, wqn_m+wqn_dw+wqn_ag);
L{end+1} = sprintf('                                             total = %.6f  [VA shares sum to 1]', S_m+S_n+wqn_m+wqn_dw+wqn_ag);
L{end+1} = sprintf('=> a demand impulse spread over components in their GDP proportions transmits %.2f%% of itself', 100*(S_m+S_n));
L{end+1} = sprintf('   into value added. The residual %.2f%% reaches NO sector: mining reads foreign activity,', 100*(wqn_m+wqn_dw+wqn_ag));
L{end+1} = sprintf('   agriculture is weather, dwellings services ride a predetermined housing stock.');
L{end+1} = '';
L{end+1} = 'Per-component routing (m_j + n_j = share of that component routed to VA):';
L{end+1} = sprintf('%-22s %8s %10s %10s %10s', 'component', 'w_j', 'm_j', 'n_j', 'm_j+n_j');
comps = { 'consumption', w_c, m_c, n_c; 'business investment', w_ib, m_ib, n_ib; ...
          'housing investment', w_ih, m_ih, n_ih; 'govt consumption', w_gc, m_g, w_nm_g; ...
          'govt investment', w_gi, m_ib, n_ib; 'exports', w_x, m_x, n_x };
for k=1:size(comps,1)
    L{end+1} = sprintf('%-22s %8.4f %10.6f %10.6f %10.6f', comps{k,1}, comps{k,2}, comps{k,3}, comps{k,4}, comps{k,3}+comps{k,4});
end
L{end+1} = sprintf('imports enter the demand aggregator separately at w_m = %.4f (subtracted).', w_m);

% ---------------------------------------------------------------- PART 2: eps_i decomposition
j = find(strcmp(M_.exo_names,'eps_i'),1); IMP = 0.25; H = 200;
Y = zeros(n,H); Y(:,1) = R(:,j)*IMP; for t=2:H, Y(:,t)=T*Y(:,t-1); end
g = @(v) Y(row(v),:)*100;

c=g('ln_c_level'); ib=g('ln_ib_level'); ih=g('ln_ih_level'); G=g('ln_G'); IG=g('ln_IG');
x=g('ln_x_level'); mm=g('ln_m_level'); iv=g('iv_gap');
qm=g('ln_Q_m'); qnnm=g('ln_QN_nm'); ynmd=g('yhat_nm_dem'); qnmk=g('ln_Q_nmk'); qdw=g('ln_Q_dw'); qag=g('ln_Q_ag');
lnQ=g('ln_Q'); lnQE=g('ln_Q_E'); lnQdiv=g('ln_Q_div');

Dlegs = [w_c*c; w_ib*ib; w_ih*ih; w_gc*G; w_gi*IG; w_x*x; -w_m*mm; iv];
Dnames = {'C','I_bus','I_hous','G_cons','G_inv','X','-M','inventories'};
Vlegs = [wqn_m*qm; wqn_nm*qnnm + ynmd; wqn_nmk*qnmk; wqn_dw*qdw; wqn_ag*qag; iv];
Vnames = {'mining','market','non-market','dwellings','agriculture','inventories'};

resD = max(abs(sum(Dlegs,1) - lnQdiv));
resV = max(abs(sum(Vlegs,1) - lnQ));
assert(resD < 1e-8, 'demand-leg reconstruction failed: %.3e', resD);
assert(resV < 1e-8, 'VA-leg reconstruction failed: %.3e', resV);

L{end+1} = '';
L{end+1} = sprintf('---- PART 2: 100bp eps_i -- both aggregates decomposed on the same path ----');
L{end+1} = sprintf('reconstruction: demand legs vs ln_Q_div %.3e ; VA legs vs ln_Q %.3e  [both identities, asserted]', resD, resV);
HS = [4 8 12 20 40];
L{end+1} = '';
L{end+1} = 'DEMAND SIDE contributions to ln_Q_div (% of GDP):';
L{end+1} = sprintf('%-13s %9s %9s %9s %9s %9s', 'leg', 'Q4','Q8','Q12','Q20','Q40');
for k=1:numel(Dnames)
    L{end+1} = sprintf('%-13s %9.4f %9.4f %9.4f %9.4f %9.4f', Dnames{k}, Dlegs(k,HS));
end
L{end+1} = sprintf('%-13s %9.4f %9.4f %9.4f %9.4f %9.4f', 'TOTAL (div)', lnQdiv(HS));
L{end+1} = '';
L{end+1} = 'VALUE-ADDED SIDE contributions to ln_Q (% of GDP):';
L{end+1} = sprintf('%-13s %9s %9s %9s %9s %9s', 'sector', 'Q4','Q8','Q12','Q20','Q40');
for k=1:numel(Vnames)
    L{end+1} = sprintf('%-13s %9.4f %9.4f %9.4f %9.4f %9.4f', Vnames{k}, Vlegs(k,HS));
end
L{end+1} = sprintf('%-13s %9.4f %9.4f %9.4f %9.4f %9.4f', 'TOTAL (ln_Q)', lnQ(HS));
L{end+1} = '';
L{end+1} = sprintf('%-13s %9.4f %9.4f %9.4f %9.4f %9.4f', 'WEDGE div-Q', lnQdiv(HS)-lnQ(HS));
supply3 = Vlegs(1,:)+Vlegs(4,:)+Vlegs(5,:);
L{end+1} = sprintf('%-13s %9.4f %9.4f %9.4f %9.4f %9.4f', ' of which:', supply3(HS));
L{end+1} = '   ^ the mining+dwellings+agriculture row: their COMBINED contribution to the GVA fall.';
L{end+1} = sprintf('   At Q8 the demand aggregate is %+.4f while these three sectors contribute %+.4f of the VA fall', lnQdiv(8), supply3(8));
L{end+1} = sprintf('   (%.1f%% of GDP weight, %.1f%% of the measured VA response).', 100*(wqn_m+wqn_dw+wqn_ag), 100*supply3(8)/lnQ(8));

% ---------------------------------------------------------------- PART 3: marginal vs average
L{end+1} = '';
L{end+1} = '---- PART 3: average-content vs marginal-content routing ----';
L{end+1} = 'The model applies each component''s AVERAGE VA content to its TOTAL change. If the excluded';
L{end+1} = 'sectors are inelastic (rent does not fall with consumption; food/energy barely move), the';
L{end+1} = 'observed fall is concentrated in the elastic remainder, so the MARGINAL content exceeds the';
L{end+1} = 'average. Scaling factor per component = 1 / (m_j + n_j + import_j) where that sum < 1.';
uncovered = 1 - (S_m + S_n);
L{end+1} = sprintf('aggregate average content routed = %.4f ; marginal-content rescale factor = %.4f', S_m+S_n, 1/(S_m+S_n));
L{end+1} = sprintf('counterfactual: under marginal-content routing the same demand path would transmit');
L{end+1} = sprintf('  %.4f x the VA response, i.e. the Q8 VA fall would be %+.4f instead of %+.4f,', 1/(S_m+S_n), lnQ(8)/(S_m+S_n), lnQ(8));
L{end+1} = sprintf('  and the demand-vs-VA wedge at Q8 would fall from %+.4f to %+.4f.', lnQdiv(8)-lnQ(8), lnQdiv(8)-lnQ(8)/(S_m+S_n));
L{end+1} = sprintf('NOTE (register ruling, do not skip): renormalising by a share has been REJECTED before in');
L{end+1} = sprintf('  this model (additive-vs-renorm: dividing by a share amplifies). The counterfactual above is');
L{end+1} = sprintf('  a MEASUREMENT of the size of the mis-routing, NOT a proposed patch.');
L{end+1} = sprintf('uncovered demand content = %.4f of every demand impulse (= mining+dwellings+ag VA share).', uncovered);

txt = strjoin(L, newline);
fid=fopen(repfile,'w'); fprintf(fid,'%s\n',txt); fclose(fid);
fprintf('\n%s\n\ndemand_va_adding_up COMPLETE. Report: %s\n', txt, repfile);
