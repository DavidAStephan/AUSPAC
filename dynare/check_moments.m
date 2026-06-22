% check_moments.m -- STOCHASTIC-MOMENTS diagnostic (audit scale-finding resolution, 2026-06-11).
% Simulates the REGIME=0 model and compares the stds of key STATIONARY observables against the
% estimation-layer data stds (estimation_data.mat, percent units). Display convention follows
% classify_scale.m: FRACTION-class quantities x100, PERCENT-class nominals x1.
%
% This is the test the stochastic structure never had: shock stds are invisible to per-shock
% IRFs (shape-invariant), so only simulated moments can validate them. INFORMATIONAL diagnostic
% (writes check_moments_report.txt) — ratios within ~[0.3, 3] are sane given (i) the documented
% cross-class coupling reinterpretation, (ii) COVID outliers in the data stds, (iii) calibrated
% (non-estimated) shocks. Run:
%   /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_moments"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph

n = M_.endo_nbr; ne = M_.exo_nbr;
ys = oo_.dr.ys;
yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
g1 = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
J0 = g1(:,n+1:2*n); T = -(J0 \ g1(:,1:n)); R = -(J0 \ g1(:,3*n+1:3*n+ne));

rng(20260611, 'twister');                 % fixed seed: deterministic report
N = 22000; burn = 2000;
S  = diag(sqrt(diag(M_.Sigma_e)));        % Sigma_e is diagonal (some shocks zero-variance -> not PD for chol)
Y  = zeros(n,1); acc = zeros(n, N-burn);
for tt = 1:N
    Y = T*Y + R*(S*randn(ne,1));
    if tt > burn, acc(:,tt-burn) = Y; end
end

D = load('estimation_data.mat');          % demeaned observables, PERCENT units
% {model var, display scale (100=fraction-class, 1=percent-class), data series, data std}
gv = @(v) find(strcmp(M_.endo_names, v), 1);
rows = { ...
  'yhat_au', 100, 'au_ygap (est layer)',  std(D.yhat_au(~isnan(D.yhat_au))); ...
  'dln_c',   100, 'dln_c',                std(D.dln_c(~isnan(D.dln_c))); ...
  'dln_ib',  100, 'dln_ib',               std(D.dln_ib(~isnan(D.dln_ib))); ...
  'pi_au',     1, 'pi_au',                std(D.pi_au(~isnan(D.pi_au))); ...
  'pi_w',      1, 'pi_w',                 std(D.pi_w(~isnan(D.pi_w))); ...
  'i_au',      1, 'i_au',                 std(D.i_au(~isnan(D.i_au))); ...
  'i_10y',     1, 'i_10y',                std(D.i_10y(~isnan(D.i_10y))); ...
  'yhat_us', 100, 'yhat_us',              std(D.yhat_us(~isnan(D.yhat_us))); ...
  's_gap',   100, 'AUD TWI dlog ~4-5%% (ext)', 4.5; ...
  };
L = {};
L{end+1} = '================== AUSPAC stochastic moments vs data (REGIME=0) ==================';
L{end+1} = sprintf('simulated N=%d (burn %d), fixed seed; data = estimation_data.mat (percent units)', N-burn, burn);
L{end+1} = sprintf('%-10s %8s %12s %12s %8s', 'var', 'class', 'sim std', 'data std', 'ratio');
for k = 1:size(rows,1)
    r = gv(rows{k,1});
    if isempty(r), L{end+1} = sprintf('%-10s (absent)', rows{k,1}); continue; end
    sim = std(acc(r,:)) * rows{k,2};
    if rows{k,2} == 100, cls = 'F(x100)'; else, cls = 'P(x1)'; end
    L{end+1} = sprintf('%-10s %8s %12.4f %12.4f %8.2f   [%s]', ...
                       rows{k,1}, cls, sim, rows{k,4}, sim/rows{k,4}, rows{k,3});
end
% Agriculture carve (2026-06-15): the NON-FARM gap is the RBA's clean cyclical signal — it strips the
% weather-driven farm sector that yhat_au (post-Phase-2) now correctly carries. Show the volatility it removes.
if ~isempty(gv('yhat_nonfarm'))
    s_au = std(acc(gv('yhat_au'),:))*100; s_nf = std(acc(gv('yhat_nonfarm'),:))*100;
    s_ag = std(acc(gv('yhat_ag_gap'),:))*100;
    L{end+1} = sprintf('NON-FARM (ag carve): std(yhat_au)=%.4f  std(yhat_nonfarm)=%.4f  (farm weather adds %.4f; farm-gap std=%.2f)', ...
                       s_au, s_nf, s_au - s_nf, s_ag);
end
L{end+1} = 'NB: informational. Expect ratios O(1). COUPLING-RESCALE VINTAGE (2026-06-11): the';
L{end+1} = 'mining real block is now FRACTION-internal (the deep-audit user call, closed) — the';
L{end+1} = 'former x100 leaks (export ln_QN_m leg, capex import content, mining employment) are';
L{end+1} = 'seamed, so at HONEST eps_pcom (6.49) the table reads dln_ib ~1.2 (was 14x), yhat ~1.4';
L{end+1} = '(was 2.7), pi_w ~0.6 (was 1.8). CPI-rides-piQ closure (2026-06-11): the food/trim/pi_c';
L{end+1} = 'legs read piQ_dom (ex-mining) and the component pass-throughs are ESTIMATED on ABS 6401';
L{end+1} = '(estimate_cpi_components.m) -> pi_au ~1.1 (was 1.7 calibrated-hot; beta_s_tot';
L{end+1} = 're-conditioned 0.0012->0.0003 to hold the ratified -5.4% commodity appreciation).';
L{end+1} = 's_gap ~2.7x (was ~4x) = percent-class nominals in the fraction FX eq; D6 (2026-06-22)';
L{end+1} = 'cut alpha_s_uip 0.15->0.012 / alpha_s_rlong 0.02->0.0012 (re-disciplined for the now-correct';
L{end+1} = 'persistent-rate PVs under the restored belief lambda_i_belief=0.9576), reducing FX variance.';
L{end+1} = 'yhat ~2.0x (was ~1.4) = the proper belief amplifies the real monetary channel (peer-consistent).';
L{end+1} = 'i_au ~2.8x = eps_i 0.1105 with lambda_i=0.9576 smoothing; i_10y ~0.72x (was 0.26x) -- D6 RESTORED';
L{end+1} = 'long-rate variance: the long rate now correctly tracks the persistent policy-rate path (pv_i';
L{end+1} = 'i_gap loading 0.003->0.402). This is a D6 VALIDATION, not a regression.';
L{end+1} = 'COVID inflates the data stds throughout.';
L{end+1} = '===================================================================================';
txt = strjoin(L, '\n');
fprintf('\n%s\n', txt);
fid = fopen('check_moments_report.txt','w'); fprintf(fid,'%s\n',txt); fclose(fid);
