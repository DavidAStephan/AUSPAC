% prototype_bev_occbin.m -- OccBin-style UNEMPLOYMENT FLOOR on the PEER-A buffer-stock Beveridge block.
% Demonstrates the state-dependence (distance from u*) that the order-1 solve cannot show: the same
% expansionary shock produces DIFFERENT responses from a tight vs a slack labour market, because the
% floor u >= u_floor binds only when tight -- and the excess demand is absorbed into VACANCIES.
%
% Method (mirror of the ELB QP in forecast_optcontrol.m, but on u and one-sided from below):
%   - linear model (BEVERIDGE=2, REGIME=0) gives IRFs of u (u_meas_rep, pp gap) and v (v_gap) to
%       (i) the expansionary DRIVER shock eps_q, (ii) the buffer WEDGE = a negative employment shock
%       eps_n_nm (holds employment down -> u up -> excess demand piles into v via the buffer identity).
%   - occasionally-binding solve: find wedge w_t>=0 s.t. U_t = backdrop + driver + M*w >= u_floor, with
%       complementarity (w_t>0 only where the floor binds). Guerrieri-Iacoviello guess-and-verify on the
%       causal (lower-triangular Toeplitz) wedge multiplier -- no Optimization Toolbox needed.
%   - two backdrops: TIGHT (u well below u*) and SLACK (u well above u*); same driver shock.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');

% ---------- linear model + IRFs ----------
dynare au_pac.mod -DREGIME=0 -DBEVERIDGE=2 nograph nolog fast
H = 40;
irf = @(v,s) oo_.irfs.([v '_' s])(1:H).';
gU_q = irf('u_meas_rep','eps_q');   gV_q = irf('v_gap','eps_q');   gN_q = irf('ln_n_level','eps_q');
gU_w = irf('u_meas_rep','eps_n_nm'); gV_w = irf('v_gap','eps_n_nm'); gN_w = irf('ln_n_level','eps_n_nm');

% wedge = employment CUT (eps_n_nm < 0): raises u, and (via v_gap=kappa_buf*(n_hat-ln_n_level)) raises v.
mU = -gU_w; mV = -gV_w; mN = -gN_w;        % per-unit-wedge multipliers (u up, v up, employment down)
M  = tril(toeplitz(mU));                    % causal lower-tri wedge->u multiplier (backward/VAR engine)
MV = tril(toeplitz(mV)); MN = tril(toeplitz(mN));

% ---------- scenario: scale the expansionary driver so the UNCONSTRAINED u trough = -1.5pp ----------
u_star_ss = 4.5;                            % NAIRU level (pp) -- for level<->gap bookkeeping
k = -2.5 / min(gU_q);                       % gU_q<0 (expansion lowers u); k>0 scales driver (unconstrained trough -2.5pp)
duU = k*gU_q; duV = k*gV_q; duN = k*gN_q;   % driver responses (u, v, employment)

u_floor_lvl = 2.0;                          % unemployment can't fall below 2% (frictional minimum)
floor_gap   = u_floor_lvl - u_star_ss;      % = -2.5 pp in u_meas_rep (gap) space

backdrops = struct('name',{'TIGHT (u0=3.0%)','SLACK (u0=6.0%)'}, 'u0',{3.0,6.0});

% ---------- OccBin (Guerrieri-Iacoviello) one-sided floor solve ----------
solveFloor = @(base) gi_floor(base, M, floor_gap);

fprintf('\n============ OccBin unemployment-floor prototype (BEVERIDGE=2) ============\n');
fprintf('floor: u >= %.1f%% (gap %.2fpp) ; driver scaled to unconstrained u trough -1.5pp\n', u_floor_lvl, floor_gap);
R = struct();
for b=1:2
    u0 = backdrops(b).u0; bg = u0 - u_star_ss;          % backdrop gap (pp), constant over horizon
    Ulin = bg + duU;                                     % UNCONSTRAINED u path (pp gap)
    w    = solveFloor(Ulin);                             % buffer wedge
    Ucon = Ulin + M*w;                                   % FLOORED u path
    Vabs = MV*w;                                          % vacancy ABSORPTION from the floor (pure wedge effect)
    Vcon = duV + Vabs;                                   % vacancies (driver + absorption)
    R(b).Ulin=Ulin; R(b).Ucon=Ucon; R(b).Vlin=duV; R(b).Vcon=Vcon; R(b).Vabs=Vabs; R(b).w=w;
    R(b).Ulin_lvl=u_star_ss+Ulin; R(b).Ucon_lvl=u_star_ss+Ucon;
    bind = sum(w>1e-8);
    fprintf('%-16s: unconstrained u trough %.2f%% -> floored %.2f%% ; binds %d q ; peak vacancy absorption +%.3f\n',...
        backdrops(b).name, min(u_star_ss+Ulin), min(u_star_ss+Ucon), bind, max(MV*w));
end
fprintf('==========================================================================\n');

% ---------- figure ----------
figure('Position',[100 100 1180 460],'Color','w'); t=0:H-1;
subplot(1,2,1); hold on; grid on;
plot(t, R(1).Ucon_lvl,'r-','LineWidth',2);
plot(t, R(1).Ulin_lvl,'r--','LineWidth',1.3);
plot(t, R(2).Ucon_lvl,'b-','LineWidth',2);
plot(t, R(2).Ulin_lvl,'b--','LineWidth',1.3);
yline(u_floor_lvl,'k:','LineWidth',1.5);
yline(u_star_ss,'-','Color',[.6 .6 .6]);
title('Unemployment rate (%) -- same easing shock'); xlabel('quarters'); ylabel('u level, %');
legend({'TIGHT: floored','TIGHT: no floor (linear)','SLACK: floored','SLACK: no floor','u floor 2%','NAIRU 4.5%'},'Location','best');
subplot(1,2,2); hold on; grid on;
area(t, R(1).Vabs,'FaceColor',[1 .8 .8],'EdgeColor','r','LineWidth',1.5);
plot(t, R(2).Vabs,'b-','LineWidth',2);
title('Vacancy ABSORPTION from the floor (excess demand parked in v)'); xlabel('quarters'); ylabel('v\_gap wedge');
legend({'TIGHT: demand absorbed into vacancies','SLACK: zero (floor never binds)'},'Location','best');
sgtitle('OccBin unemployment floor on the buffer-stock Beveridge block: state-dependent response');
print(gcf,'prototype_bev_occbin.png','-dpng','-r130');
fprintf('saved prototype_bev_occbin.png\n');

% ---- GI one-sided floor: min wedge w>=0 s.t. base + M*w >= floor, complementary slackness ----
function w = gi_floor(base, M, floor)
    H=numel(base); bind=false(H,1);
    for it=1:200
        w=zeros(H,1);
        if any(bind)
            w(bind)=M(bind,bind)\(floor - base(bind));   % pin U=floor on the binding set
        end
        U=base+M*w;
        nb=bind; nb(U < floor-1e-9)=true; nb(w < -1e-9)=false;
        if isequal(nb,bind), break; end
        bind=nb;
    end
    w(w<0)=0;
end
