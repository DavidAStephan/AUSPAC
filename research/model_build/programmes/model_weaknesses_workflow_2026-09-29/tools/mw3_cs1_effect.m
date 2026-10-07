% mw3_cs1_effect -- R154's second condition: does the AU estimate of the consumption target's real-rate semi-elasticity move the R0
% +100 bp consumption trough by >= 0.05? eps_i (0.25 at Q1 + partner, rule on). The rate pair is overridden post-compile, all four
% names tied (au_c_tw_i = au_c_tw_i_live = theta, au_c_tw_pi = au_c_tw_pi_live = -theta). LIMIT: the minted consumption h-literals are
% not re-minted (the pe components' weights ARE the overridden params, so the host sees theta in both places). CWD auspac/model.
assert(isfile(fullfile(pwd,'consumption_joint.mod'))); root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity'));
global M_ options_
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P0 = M_.params; [init, innov0, exon, last, ~] = auspac_baseline(200); rs = (last+1):(last+40);
IP = [{'res_AU_I_GAP'}, belief_partner('res_AU_I_GAP')]; iIP = cellfun(@(n) find(strcmp(exon,n),1), IP);
% [corrected 2026-09-30 after verifier read (a)] MW_CS1_MODE=tree runs ONE arm at the compiled model's OWN values (no override): the
% P-PUR statistic on a built tree. Default: the anchor, the exact-route estimate, and the two earlier trial values.
if strcmp(getenv('MW_CS1_MODE'), 'tree'), THS = NaN; else, THS = [-0.0114558472553699, -0.017451569012, -0.022777, -0.029264]; end
for th = THS
    M_.params = P0;
    if isnan(th), th = M_.params(strcmp(M_.param_names,'au_c_tw_i_live')); else
    for nm = {'au_c_tw_i','au_c_tw_i_live'}, M_.params(strcmp(M_.param_names,nm{1})) = th; end
    for nm = {'au_c_tw_pi','au_c_tw_pi_live'}, M_.params(strcmp(M_.param_names,nm{1})) = -th; end
    end
    s0 = simul_backward_model(init, 200, innov0); X = innov0.data; X(1:200,iIP) = X(1:200,iIP) + 0.25*[1; zeros(199,1)];
    s1 = simul_backward_model(init, 200, dseries(X, last+1, exon));
    c = 100*(log(s1.AU_HH_COR(rs).data)-log(s0.AU_HH_COR(rs).data)); y = 100*(log(s1.AU_YER(rs).data)-log(s0.AU_YER(rs).data));
    u = s1.AU_U_GAP(rs).data - s0.AU_U_GAP(rs).data;
    [cm, ic] = min(c); [ym, iy] = min(y); [um, iu] = max(u);
    fprintf('CS1EFF theta %+.6f: C trough %+.3f @Q%d | GDP trough %+.3f @Q%d | u peak %+.3f @Q%d\n', th, cm, ic, ym, iy, um, iu);
end
