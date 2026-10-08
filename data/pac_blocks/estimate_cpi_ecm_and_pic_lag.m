%% estimate_cpi_ecm_and_pic_lag.m — XM-Q: the two register §1.-28 deferrals, estimated
%
% WHAT THIS IS FOR. Register §1.-28 deferred two specification changes to the principal, who
% authorised both on 2026-08-09. Neither could be sized from anything already in the repo:
%
%  (1) ENERGY and FOOD CPI LEVEL ECMs. ECB-MC wp3119 eq.40/41 give every HICP sub-component a
%      cointegrating LEVEL target p* = (1-w)*yed + w*(import or commodity price) and eq.43/44
%      error-correct onto it. AUSPAC had neither: pi_au_energy/pi_au_food were contemporaneous
%      inflation-rate reduced forms with NO level anywhere, so a permanent world energy price
%      level shift re-levelled the AU energy CPI by only delta_energy_pm = 0.066 of the move --
%      a coefficient that is itself insignificant (t = 0.51, R2 = 0.048). The seasonal-dummy
%      re-estimation (results_cpi_components_seasonal.txt, 2026-07-23) already established that
%      the DATA TREATMENT is not the explanation: it moves d_en_pm by -0.0006. The SPECIFICATION
%      is. This estimates the ECB-MC form instead.
%
%  (2) A pi_c OWN LAG. Register §4.8's own closing recommendation, after the import-side Koyck
%      remedy was ruled DO-NOT-LAND: "settle 'import pipeline or pi_c persistence?' FIRST -- a
%      pi_c own-lag would at least be identified, off the domestic leg where the data are strong
%      (t = 3.0-6.4)". §5.34(b) is the reason it matters: "phi_pc is not separately identified
%      from consumer-inflation persistence, AND THE MODEL HAS NEITHER". This estimates the
%      persistence the model is missing. It does NOT touch omega_pc, b_sr_pm, or the import leg,
%      all three of which §4.8/§5.31 rule out of bounds.
%
% THE ESTIMATING TRICK, and why every equation below is linear OLS despite the (1-rho) products.
% The model writes each equation with dynamic homogeneity imposed, e.g.
%       pi = rho*pi(-1) + (1-rho)*z + b*ec(-1)          [z = the cost-inflation composite]
% Subtracting z from both sides gives the exactly equivalent
%       (pi - z) = rho*(pi(-1) - z) + b*ec(-1)
% which is linear in (rho, b). So the homogeneity restriction is IMPOSED, not tested, and the
% estimate is of the free parameters only -- the same discipline as the other deflator blocks.
%
% TWO-STEP ENGLE-GRANGER, the house convention (cf. results_houseinv_deflator_ecm.txt,
% results_consumption_deflator_ecm.txt, results_export_price_ecm.txt):
%   Step 1a  free levels regression, reported for diagnosis only
%   Step 1b  CONVEX weight w, estimated directly and scale-free as
%              (log P - log P_dom) = c + w*(log P_x - log P_dom) + resid
%            so the target is homogeneous of degree one in prices and the arbitrary index bases
%            are absorbed by c. resid IS the error-correction term used in step 2.
%   Step 2   the short run, with the model's own homogeneity imposed as above.
% Seasonal dummies D1/D2/D3 are carried throughout: ABS 6401 sub-indices are ORIGINAL-only at
% this granularity (no SA published), which is the documented A4 finding.
%
% DATA, all through get_series (single source of truth; builders read raw, estimators do not):
%   20001    ABS 6401 Food & non-alcoholic beverages
%   40081 / 40055 / 115524   automotive fuel / electricity / gas  (energy basket 0.50/0.35/0.15)
%   6013004  ABS 6457 import price index, fuels (SITC-3) -- the data analogue of p_M_e_level
%   GRCPAIAD RBA commodity price index in A$ -- the analogue of p_oil_aud_level
%   A2303730T GDP IPD ; 8093745/8093751 iron-ore/coal EPI -> piQ_dom analogue (ex-mining VA)
%   A2303940R HFCE deflator ; A2303729J imports IPD
%
% Output: data/pac_blocks/results_cpi_ecm_and_pic_lag.txt  (TRACKED provenance artefact)

clc;
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
proj = auspac_paths('root');
here = fullfile(proj,'data','pac_blocks');
addpath(fullfile(proj,'data'));
addpath(fullfile(proj,'data','pac_helpers'));
addpath(fullfile(here,'matlab_io'));

W_PQ_M = 0.1166;                 % mining slice of the GDP deflator (model w_pq_m)
OMEGA_PC = 0.2162;               % model omega_pc -- IMPOSED here, never re-estimated (§4.8)

%% ---------- load ----------
ids = {'20001','40081','40055','115524','6013004','GRCPAIAD','A2303730T', ...
       '8093745','8093751','A2303940R','A2303729J'};
S = struct();
for i = 1:numel(ids)
    [yq, v] = gs_yq_local(ids{i});
    S.(matlab.lang.makeValidName(['s' ids{i}])) = struct('yq',yq,'v',v);
end
g = @(k) S.(matlab.lang.makeValidName(['s' k]));
[keys, food, fuel, elec, gas, mpif, icp, gdpipd, ore, coal, hfce, mipd] = align_quarters( ...
    g('20001').yq, g('20001').v, g('40081').yq, g('40081').v, g('40055').yq, g('40055').v, ...
    g('115524').yq, g('115524').v, g('6013004').yq, g('6013004').v, g('GRCPAIAD').yq, g('GRCPAIAD').v, ...
    g('A2303730T').yq, g('A2303730T').v, g('8093745').yq, g('8093745').v, g('8093751').yq, g('8093751').v, ...
    g('A2303940R').yq, g('A2303940R').v, g('A2303729J').yq, g('A2303729J').v);

dl = @(x) 100*diff(log(x));
pi_food = dl(food);
pi_en   = 0.50*dl(fuel) + 0.35*dl(elec) + 0.15*dl(gas);   % model basket
pi_fuel = dl(mpif);
pi_icp  = dl(icp);
pi_pq   = dl(gdpipd);
pi_epi  = (dl(ore) + dl(coal))/2;
pi_dom  = (pi_pq - W_PQ_M*pi_epi)/(1 - W_PQ_M);           % piQ_dom analogue (ex-mining VA)
pi_c    = dl(hfce);
pi_m    = dl(mipd);
kq      = keys(2:end);

% price LEVELS in logs x100 (same units as the model's *_level variables).
% Composites are CHAINED from their own inflation rates, so the arbitrary index base is
% irrelevant -- step 1b carries a constant that absorbs it.
cum = @(x) cumsum(x);
L_food = cum(pi_food); L_en = cum(pi_en); L_fuel = cum(pi_fuel);
L_icp  = cum(pi_icp);  L_dom = cum(pi_dom); L_c = cum(pi_c); L_m = cum(pi_m);

yr = floor(kq/4); qtr = kq - 4*yr + 1;
D1 = double(qtr==1); D2 = double(qtr==2); D3 = double(qtr==3);

fid = fopen(fullfile(here,'results_cpi_ecm_and_pic_lag.txt'),'w');
pr = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));
pr('===== XM-Q: energy/food CPI level ECMs + pi_c own lag (estimate_cpi_ecm_and_pic_lag.m) =====');
pr('Register §1.-28 deferrals (1) and (2), authorised 2026-08-09. Two-step Engle-Granger, house');
pr('convention. Homogeneity IMPOSED via the (pi - z) reparameterisation, so OLS is exact.');
pr('Seasonal dummies D1/D2/D3 throughout (ABS 6401 sub-indices are ORIGINAL-only).');
pr('Sample grid %d..%d (N=%d quarters of growth rates).', kq(1), kq(end), numel(kq));
pr('%s', repmat('=',1,92));

%% ---------- ENERGY ----------
[om_en, b_en, res_en] = ecm_block(pr, 'ENERGY', L_en, L_fuel, L_dom, pi_en, pi_fuel, pi_dom, pi_icp, ...
                                  D1, D2, D3, kq, 'fuel-import price (6457 MPI 6013004)');

%% ---------- FOOD ----------
[om_fd, b_fd, res_fd] = ecm_block(pr, 'FOOD', L_food, L_icp, L_dom, pi_food, pi_icp, pi_dom, pi_icp, ...
                                  D1, D2, D3, kq, 'commodity price in A$ (RBA GRCPAIAD)');

%% ---------- pi_c OWN LAG ----------
pr('\n%s', repmat('-',1,92));
pr('[pi_c OWN LAG]  §4.8 scope item: "settle import pipeline or pi_c persistence FIRST".');
pr('  Model form : pi_c = rho_pc*pi_c(-1) + (1-rho_pc)*z + b_ECM_pc*(p_C_star(-1)-p_C(-1))');
pr('  with z = (1-omega_pc)*pi_dom + omega_pc*pi_m, omega_pc = %.4f IMPOSED (never re-estimated).', OMEGA_PC);
pr('  Reparameterised (pi_c - z) = rho_pc*(pi_c(-1) - z) + b_ECM_pc*ec(-1)  -> linear OLS.');
z   = (1-OMEGA_PC)*pi_dom + OMEGA_PC*pi_m;
Lst = (1-OMEGA_PC)*L_dom  + OMEGA_PC*L_m;          % p_C_star level
ecc = Lst - L_c;                                    % target - level
for w = {{'full', true(numel(kq),1)}, {'1993Q2+', kq >= 1993*4+2}}
    tag = w{1}{1}; msk = w{1}{2};
    y  = pi_c - z; x1 = [NaN; pi_c(1:end-1)] - z; x2 = [NaN; ecc(1:end-1)];
    X  = [x1, x2, D1, D2, D3];
    ok = msk & all(isfinite([y X]),2);
    [b,se,t,R2,~,N] = ols_with_se(X(ok,:), y(ok));
    pr('  %-8s N=%3d  R2=%.4f   rho_pc = %+.4f (t=%+.2f)   b_ECM_pc = %+.4f (t=%+.2f)', ...
        tag, N, R2, b(1), t(1), b(2), t(2));
end
pr('  NOTE b_ECM_pc is re-estimated here only as a JOINT-FIT diagnostic. The committed value');
pr('  0.0888 (t=9.55, results_consumption_deflator_ecm.txt) is significant and is NOT displaced.');

pr('\n%s', repmat('=',1,92));
pr('WRITEBACK CANDIDATES (human adjudication required -- Hard Rule 3, no automatic promotion):');
pr('  omega_en   = %+.4f   energy CPI level target: weight on the fuel-import price', om_en);
pr('  b_ECM_en   = %+.4f   energy CPI level EC speed', b_en);
pr('  omega_food = %+.4f   food CPI level target: weight on the A$ commodity price', om_fd);
pr('  b_ECM_food = %+.4f   food CPI level EC speed', b_fd);
fclose(fid);
fprintf('\nWrote results_cpi_ecm_and_pic_lag.txt\n');

%% ================= helpers =================
function [om, becm, resid] = ecm_block(pr, name, L, L_x, L_dom, pi_y, pi_x, pi_dom_sr, pi_com, D1,D2,D3, kq, xdesc)
    pr('\n%s', repmat('-',1,92));
    pr('[%s]  target p* = p_dom + w*(p_x - p_dom),  p_x = %s', name, xdesc);
    n = numel(L);
    % -- Step 1a: free levels regression (diagnosis only) --
    X1 = [ones(n,1), L_dom, L_x];
    ok1 = all(isfinite([L X1]),2);
    [b1,~,t1,R2a,~,N1] = ols_with_se(X1(ok1,:), L(ok1));
    pr('  Step1a (free, diagnostic): a_dom=%+.4f (t=%+.2f)  a_x=%+.4f (t=%+.2f)  R2=%.4f N=%d', ...
        b1(2), t1(2), b1(3), t1(3), R2a, N1);
    % -- Step 1b: CONVEX weight, scale-free --
    y2 = L - L_dom; x2 = L_x - L_dom;
    X2 = [ones(n,1), x2];
    ok2 = all(isfinite([y2 X2]),2);
    [b2,~,t2,R2b,~,N2] = ols_with_se(X2(ok2,:), y2(ok2));
    om = b2(2);
    resid = y2 - X2*b2;                       % = (level - target), so EC term is -resid
    pr('  Step1b (convex): w = %+.4f (t=%+.2f)  R2=%.4f  N=%d   [EG-ADF t on resid(-1) = %+.3f]', ...
        om, t2(2), R2b, N2, egadf(resid));
    % -- Step 2: short run, homogeneity imposed --
    % z is the composite cost inflation, split between the two legs in the TARGET'S OWN
    % PROPORTIONS (w on the external price, 1-w on domestic value added). That coupling is
    % load-bearing and a first draft of this script got it wrong: putting the whole non-inertia
    % weight (1-rho) on the external leg alone makes the SHORT-run pass-through exceed the
    % LONG-run weight w, so the deflator would overshoot its own target on every impulse. Same
    % discipline as XM-P3 on pi_ih.
    ec = -resid;                              % target - level
    z  = om*pi_x + (1-om)*pi_dom_sr;
    y3 = pi_y - z;                            % (pi - z), homogeneity imposed
    r1 = [NaN; pi_y(1:end-1)] - z;
    e1 = [NaN; ec(1:end-1)];
    c1 = pi_com;                              % broad commodity index: does it add anything BEYOND p_x?
    X3 = [r1, e1, c1, D1, D2, D3];
    for w = {{'full', true(numel(kq),1)}, {'1993Q2+', kq >= 1993*4+2}}
        tag = w{1}{1}; msk = w{1}{2};
        ok3 = msk & all(isfinite([y3 X3]),2);
        [b3,~,t3,R2c,~,N3] = ols_with_se(X3(ok3,:), y3(ok3));
        pr('  Step2 %-8s N=%3d R2=%.4f  rho=%+.4f (t=%+.2f)  b_ECM=%+.4f (t=%+.2f)  d_com_extra=%+.4f (t=%+.2f)', ...
            tag, N3, R2c, b3(1), t3(1), b3(2), t3(2), b3(3), t3(3));
        if strcmp(tag,'full'), becm = b3(2); end
    end
end

function tstat = egadf(u)
    u = u(isfinite(u));
    du = diff(u); ul = u(1:end-1);
    X = [ul, [NaN; du(1:end-1)]];
    ok = all(isfinite([du X]),2);
    [b,se] = ols_with_se(X(ok,:), du(ok));
    tstat = b(1)/se(1);
end

function [yq, v] = gs_yq_local(name)
    [d, x] = get_series(name);
    yq = year(d)*4 + quarter(d);
    ok = ~isnan(x) & ~isnat(d);
    yq = yq(ok); v = x(ok);
    [yq, o] = sort(yq); v = v(o);
end
