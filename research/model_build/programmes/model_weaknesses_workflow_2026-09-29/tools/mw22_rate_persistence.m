% mw22_rate_persistence -- ROW MW2.2 DIAGNOSTIC (not a candidate): how much of consumption's eps_i response is the auspac's rate PATH?
% eps_i (res_AU_I_GAP + partner, 0.25 at Q1, rule on) at the auspac's au_taylor_rho and at 0.89 (FR-BDF 2026's short-rate persistence,
% WP1044 p.97) -- the no-shock path solved under the same override. Also: the cumulative real-rate gap (i - pi, %/q summed Q1..Q20)
% so consumption can be read PER UNIT of real-rate impulse. CWD auspac/model; prints.
assert(isfile(fullfile(pwd,'consumption_joint.mod'))); root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity'));
global M_ options_
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P0 = M_.params; [init, innov0, exon, last, ~] = auspac_baseline(200); rs = (last+1):(last+40);
IP = [{'res_AU_I_GAP'}, belief_partner('res_AU_I_GAP')]; iIP = cellfun(@(n) find(strcmp(exon,n),1), IP);
rho0 = M_.params(strcmp(M_.param_names,'au_taylor_rho'));
for r = [rho0 0.89]
    M_.params = P0; M_.params(strcmp(M_.param_names,'au_taylor_rho')) = r;
    s0 = simul_backward_model(init, 200, innov0); X = innov0.data; X(1:200,iIP) = X(1:200,iIP) + 0.25*[1; zeros(199,1)];
    s1 = simul_backward_model(init, 200, dseries(X, last+1, exon));
    c = 100*(log(s1.AU_HH_COR(rs).data) - log(s0.AU_HH_COR(rs).data)); y = 100*(log(s1.AU_YER(rs).data) - log(s0.AU_YER(rs).data));
    di = s1.AU_I_GAP(rs).data - s0.AU_I_GAP(rs).data; dp = s1.AU_PI_GAP(rs).data - s0.AU_PI_GAP(rs).data;
    [cm, ic] = min(c); [ym, iy] = min(y);
    fprintf('RATEPERS rho %.3f: policy pp_ann Q1 %+.3f Q4 %+.3f Q8 %+.3f Q16 %+.3f | cum real rate Q1-20 %+.3f %%/q-quarters | C trough %+.3f @Q%d | GDP trough %+.3f @Q%d | C per cum real rate %+.3f\n', ...
        r, 4*di(1), 4*di(4), 4*di(8), 4*di(16), sum(di(1:20)-dp(1:20)), cm, ic, ym, iy, cm/sum(di(1:20)-dp(1:20)));
end
