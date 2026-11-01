% t0f_base -- the no-shock path with the WHOLE belief gap stripped from all six legs, as an equation change would do before re-calibration; then an exploratory history test of AU_PIBAR beside a constant. CWD = auspac/model.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 't0f_base: CWD must be auspac/model');
out = getenv('T0F_BASE'); fid = fopen(out, 'w');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 200; dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');
L = t0f_legs(); for i = 1:size(L,1), fprintf(fid, 'leg %-5s %-16s w %.5f\n', L{i,1}, L{i,2}, L{i,3}); end
[initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T);
sim0 = simul_backward_model(initB, T, innov0B); X0 = innov0B.data;
pss = M_.params(strcmp(M_.param_names,'au_piss_au')); jT = find(strcmp(exonB,'AU_PITAR_DEV'),1);
gap = @(s) s{'AU_PIBAR'}(rs).data - pss - X0(1:T,jT); g = gap(sim0); X = X0; d0 = zeros(T,1);
for it = 1:12
    s1 = simul_backward_model(initB, T, dseries(X, lastB+1, exonB)); d = gap(s1); chg = max(abs(d-d0)); d0 = d; X = X0;
    for i = 1:size(L,1), j = find(strcmp(exonB,L{i,2}),1); X(1:T,j) = X(1:T,j) - L{i,3}*d; end
    if chg < 1e-7, break, end
end
s1 = simul_backward_model(initB, T, dseries(X, lastB+1, exonB));
Q = [1 4 8 20 40 80 120 200]; fprintf(fid, '\nNO-SHOCK WHOLE-GAP STRIP passes %d change %.2e, %% against the launch path, Q %s\n', it, chg, mat2str(Q));
fprintf(fid, '%-14s %s\n', 'belief gap', sprintf('%9.4f', g(Q)));
for v = {'AU_YER','AU_HH_COR','AU_IB_NM','AU_M','AU_X','AU_PQ'}
    a = s1{v{1}}(rs).data; b = sim0{v{1}}(rs).data; x = 100*(a./b - 1); fprintf(fid, '%-14s %s\n', v{1}, sprintf('%9.4f', x(Q)));
end
for v = {'AU_U_GAP','AU_Y_GAP','AU_I_GAP','AU_PI_AU','AU_RPM_NE_GAP'}
    a = s1{v{1}}(rs).data; b = sim0{v{1}}(rs).data; x = a - b; fprintf(fid, '%-14s %s\n', [v{1} ' dev'], sprintf('%9.4f', x(Q)));
end
% HISTORY: the model's own regressors, unrestricted, AU_PIBAR beside a constant. Exploratory.
db = dseries(fullfile(root,'data','dbase_updated.mat')); s = @(n) db{n}.data; L1 = @(x) [NaN; x(1:end-1)]; D1 = @(x) [NaN; diff(x)];
par = @(n) M_.params(strcmp(M_.param_names,n)); pq = 100*D1(log(s('AU_PQ_NM'))); B = s('AU_PIBAR'); st = s('AU_P_STAR_L'); pm = s('AU_PI_M');
E = struct();
E.M_NE = {s('AU_PI_M_NE'), {'lag',L1(s('AU_PI_M_NE')); 'dVApr',pq; 'dCMaud',D1(s('AU_PCM_AUD_L')); 'ecm',L1(s('AU_P_M_NE_STAR_L')-st-s('AU_P_M_NE_L'))}};
E.M_E  = {s('AU_PI_M_E'),  {'lag',L1(s('AU_PI_M_E'));  'dVApr',pq; 'dFUEL',D1(s('AU_P_FUEL_AUD_L')); 'ecm',L1(s('AU_P_M_E_STAR_L')-st-s('AU_P_M_E_L'))}};
E.IB   = {s('AU_PI_IB'),   {'lag',L1(s('AU_PI_IB'));   'PI_M',pm; 'ecm',L1(s('AU_P_IB_STAR_L')-par('au_pib_wq')*st-s('AU_P_IB_L'))}};
E.IH   = {s('AU_PI_IH'),   {'lag',L1(s('AU_PI_IH'));   'dVApr',pq; 'PI_M',pm; 'ecm',L1(s('AU_P_IH_STAR_L')-par('au_pih_wq')*st-s('AU_P_IH_L'))}};
E.X    = {s('AU_PI_X'),    {'lag',L1(s('AU_PI_X'));    'dVApr',pq; 'dOIL',D1(s('AU_P_OIL_AUD_L')); 'ecm',L1(s('AU_P_X_STAR_L')-st-s('AU_P_X_L'))}};
E.G    = {s('AU_PI_G'),    {'lag',L1(s('AU_PI_G'));    'dWnmk',s('AU_PI_W_NMK')-par('au_prod_pub')}};
d = db.dates; yr = d.year; cov = (yr == 2020 | yr == 2021);
fprintf(fid, '\nHISTORY, exploratory: y = regressors + b*AU_PIBAR + c, Newey-West 4 lags. std(AU_PIBAR) %.4f\n', std(B(~isnan(B))));
fprintf(fid, '%-5s %-10s %5s %9s %7s %9s %7s %9s %9s\n', 'leg', 'sample', 'n', 'b_PIBAR', 't', 'c', 't', 'model w', 'R2');
names = fieldnames(E);
for i = 1:numel(names)
    Y = E.(names{i}){1}; R = E.(names{i}){2}; Xr = [R{:,2}]; w = L{strcmp(L(:,1),names{i}),3};
    for smp = 1:2
        ok = all(isfinite([Y Xr B]),2); if smp == 2, ok = ok & ~cov; end
        Z = [Xr(ok,:) B(ok) ones(sum(ok),1)]; y = Y(ok); b = Z\y; e = y - Z*b; n = numel(y); ZZ = inv(Z'*Z);
        S = (Z.*e)'*(Z.*e);
        for l = 1:4, G = (Z(l+1:end,:).*e(l+1:end))'*(Z(1:end-l,:).*e(1:end-l)); S = S + (1 - l/5)*(G + G'); end
        se = sqrt(diag(ZZ*S*ZZ)); k = size(Xr,2)+1;
        fprintf(fid, '%-5s %-10s %5d %9.4f %7.2f %9.4f %7.2f %9.4f %9.3f\n', names{i}, char(ifelse(smp)), n, b(k), b(k)/se(k), b(k+1), b(k+1)/se(k+1), w, 1 - sum(e.^2)/sum((y-mean(y)).^2));
    end
end
fprintf(fid, 'T0F BASE: DONE\n'); fclose(fid);
function c = ifelse(s), if s == 1, c = 'full'; else, c = 'ex-2020-21'; end, end
