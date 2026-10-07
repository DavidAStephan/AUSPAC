% mw3_lb1_effect -- R153's build test: does the ex-2020-21 employment estimate move the R0 eps_g unemployment impact by >= 0.05 pp?
% eps_g as mw23 (G +1 % of launch GDP at its peak, rule on). [corrected 2026-09-30 after verifier read (a): R153 names the class-table cell,
% an argmax of |u| over the class window, so the CLASS STATISTIC column (argmax Q1-160) is the rule's statistic; min Q1-8 is kept for the record.] Record vs au_n_dy/au_n_pac_L1 overridden post-compile (LIMIT: the h_pac_n
% literals are not re-minted for the new lag; the build does that). CWD auspac/model; prints.
assert(isfile(fullfile(pwd,'consumption_joint.mod'))); root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity'));
global M_ options_
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P0 = M_.params; [init, innov0, exon, last, ~] = auspac_baseline(200); rs = (last+1):(last+200); L = last+1; iG = find(strcmp(exon,'res_AU_G'));
CFG = {'record', {}; 'ex-2020-21 dy only', {'au_n_dy',0.231558}; 'ex-2020-21 dy + L1', {'au_n_dy',0.231558,'au_n_pac_L1',0.793213}};
for c = 1:3
    M_.params = P0; kv = CFG{c,2}; for i = 1:2:numel(kv), M_.params(strcmp(M_.param_names,kv{i})) = kv{i+1}; end
    s0 = simul_backward_model(init, 200, innov0); gy = s0.AU_G(L).data/s0.AU_YER(L).data; sc = 0.01/gy;
    for pass = 1:3
        X = innov0.data; X(1:200,iG) = X(1:200,iG) + sc*[1; zeros(199,1)]; s1 = simul_backward_model(init, 200, dseries(X, last+1, exon));
        pk = max(100*(s1.AU_G(rs).data - s0.AU_G(rs).data)./s0.AU_YER(L).data); sc = sc/pk;
    end
    u = s1.AU_U_GAP(rs).data - s0.AU_U_GAP(rs).data; y = 100*(log(s1.AU_YER(rs).data)-log(s0.AU_YER(rs).data));
    [um, iu] = min(u(1:8)); [~, ia] = max(abs(u(1:160))); ua = u(ia);
    fprintf('LB1EFF %-22s u Q1 %+.3f Q2 %+.3f Q4 %+.3f Q8 %+.3f Q12 %+.3f Q16 %+.3f | min Q1-8 %+.3f @Q%d | CLASS STATISTIC argmax|u| Q1-160 %+.3f @Q%d | GDP Q1 %+.3f Q2 %+.3f\n', CFG{c,1}, u(1), u(2), u(4), u(8), u(12), u(16), um, iu, ua, ia, y(1), y(2));
end
