% mw21_tier0 -- ROW MW2.1 Tier 0 (register §1.-701, R151/R152). SCRATCH ONLY: runs in a scratch copy of dd_twin whose
% consumption_joint.mod carries one extra parameter, au_cg_imp, in the capital-gains law
%     AU_CG_K = au_rho_cg*AU_CG_K(-1) + au_cg_imp*(AU_RP_K - AU_RP_K(-1))      (the record: au_cg_imp = 1 - au_rho_cg).
% Candidates, all with the long-run weight au_rkb_cgk = (1 - ar)(1 - delta_k) untouched:
%   (a) the record            rho_cg 0.85, imp 0.15 (the CONTROL; must reproduce the MW1.2 R0 cost-push arm)
%   (b) smoothing speed       rho_cg in {0.90, 0.95, 0.975}, imp = 1 - rho_cg   (0.975 = ECB-MC's coded smoother, R152)
%   (c) AR-expected gain      CG^e = (rho_rp - 1)*(RP_K - TR), TR an EWMA trend at weight w: the recursion is the record's form with
%                             rho_cg = w and imp = -(1 - rho_rp)*w (the impact sign flips); rho_rp estimated on the AU history of
%                             RP_K - TR for each w in {0.90, 0.95, 0.975}
% R151's statistic: on costpush_1pct (res_AU_PQ_NM one quarter, normalised to +1 % on AU_PQ_NM at Q1) with the policy rule off and
% the NOMINAL rate held (rulefix_neerfix: the fxfix overrides plus an AU_S_GAP path, belief partner fired, iterated so AU_E_L equals
% its no-shock path), R0: the GDP lobe ratio |max positive| / |max negative| over Q1-Q40. Side condition: the same ratio on eps_i
% (res_AU_I_GAP + partner, 0.25 at Q1, rule on). CWD = the scratch dd_twin/model. Output: $MW21OUT.
assert(isfile(fullfile(pwd,'consumption_joint.mod')));
s_mod = fileread('consumption_joint.mod'); assert(contains(s_mod, 'au_cg_imp*(AU_RP_K-AU_RP_K(-1))'), 'not the scratch model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
fid = fopen(getenv('MW21OUT'), 'w'); P = @(varargin) fprintf(fid, varargin{:});
global M_ options_
T = 200; H = 40;
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P0 = M_.params; pv = @(n) M_.params(strcmp(M_.param_names, n));
[init, innov0, exon, last, ~] = twin_baseline(T);
rs = (last+1):(last+T);
P('mw21_tier0 | %s | scratch model with au_cg_imp | T=%d, window Q1-Q%d\n', char(datetime('now','Format','yyyy-MM-dd HH:mm')), T, H);
P('record: au_rho_cg %.4f, au_rkb_cgk %.6f, au_rkb_ar_L1 %.6f, au_lambda_ppp %.4f\n\n', pv('au_rho_cg'), pv('au_rkb_cgk'), pv('au_rkb_ar_L1'), pv('au_lambda_ppp'));

% ---- rho_rp: AR(1) of RP_K - EWMA trend on the AU history (dbase_updated.mat, the pilot's own history) ----
db = dseries(fullfile(root, 'data', 'dbase_updated.mat'));
rp = db.AU_RP_K.data; ok = find(isfinite(rp)); rp = rp(ok(1):ok(end)); assert(all(isfinite(rp)), 'RP_K history has interior NaNs');
P('RP_K history: %d quarters (%s..), sd of dRP_K %.3f %%/q\n', numel(rp), char(db.dates(ok(1))), std(diff(rp)));
W = [0.90 0.95 0.975]; RHO = nan(size(W));
for iw = 1:numel(W)
    w = W(iw); tr = zeros(size(rp)); tr(1) = rp(1);
    for t = 2:numel(rp), tr(t) = w*tr(t-1) + (1-w)*rp(t); end
    g = rp - tr; y = g(3:end); x = [ones(numel(y),1) g(2:end-1)];
    b = x \ y; e = y - x*b; s2 = (e'*e)/(numel(y)-2); se = sqrt(diag(s2*inv(x'*x)));
    RHO(iw) = b(2);
    P('  w %.3f: rho_rp %.4f (s.e. %.4f), t(rho_rp - 1) %.2f [DF 5%% critical about -2.89 with a constant]; implied imp %.5f\n', ...
      w, b(2), se(2), (b(2)-1)/se(2), -(1-b(2))*w);
end
P('\n');

RF = {'au_taylor_rho',0,'au_taylor_pi_r',0,'au_taylor_u_r',0,'au_s_rho',0,'au_s_uip',0,'au_s_tot',0,'au_s_pi',0,'au_s_nfa',0};
CFG = {'(a) record 0.85', 0.85, 0.15};
for r = [0.90 0.95 0.975], CFG(end+1,:) = {sprintf('(b) rho_cg %.3f', r), r, 1-r}; end %#ok<AGROW>
for iw = 1:numel(W), CFG(end+1,:) = {sprintf('(c) w %.3f rho_rp %.3f', W(iw), RHO(iw)), W(iw), -(1-RHO(iw))*W(iw)}; end %#ok<AGROW>
iPQ = find(strcmp(exon,'res_AU_PQ_NM')); iI = find(strcmp(exon,'res_AU_I_GAP'));
SP = [{'res_AU_S_GAP'}, belief_partner('res_AU_S_GAP')]; iS = cellfun(@(n) find(strcmp(exon,n),1), SP);
IP = [{'res_AU_I_GAP'}, belief_partner('res_AU_I_GAP')]; iIP = cellfun(@(n) find(strcmp(exon,n),1), IP);
HQ = [1 2 3 4 5 6 8 10 12 14 16 20 24 30 40];
P('%-28s %9s %9s %9s %9s %9s | %9s %9s %9s | %s\n', 'candidate', 'GDPmin', 'GDPmax', 'LOBE', 'sum1-20', 'IBmin/max', 'eps_i min', 'max', 'LOBE', 'pin');
SUM = {};
for c = 1:size(CFG,1)
    % ---- cost-push, rulefix_neerfix ----
    M_.params = P0; setp([RF {'au_rho_cg', CFG{c,2}, 'au_cg_imp', CFG{c,3}}]);
    s0 = simul_backward_model(init, T, innov0); X0 = innov0.data; E0 = s0.AU_E_L(rs).data;
    scale = 0.0098;
    for pass = 1:4
        X = X0; X(1:T,iPQ) = X(1:T,iPQ) + scale*[1; zeros(T-1,1)];
        s1 = simul_backward_model(init, T, dseries(X, last+1, exon));
        b = 100*(log(s1.AU_PQ_NM(rs).data(1)) - log(s0.AU_PQ_NM(rs).data(1)));
        if abs(b-1) < 1e-4, break, end
        scale = scale/b;
    end
    pin = zeros(T,1);
    for it = 1:40
        X = X0; X(1:T,iPQ) = X(1:T,iPQ) + scale*[1; zeros(T-1,1)]; X(1:T,iS) = X(1:T,iS) + pin;
        s1 = simul_backward_model(init, T, dseries(X, last+1, exon));
        dE = s1.AU_E_L(rs).data - E0; mdE = max(abs(dE(1:100)));
        if mdE < 1e-6, break, end
        pin = pin + neer_req(s1, s0, rs, pv('au_lambda_ppp')) ;
    end
    d  = @(v) s1{v}(rs).data - s0{v}(rs).data; dl = @(v) 100*(log(s1{v}(rs).data) - log(s0{v}(rs).data));
    gy = dl('AU_YER'); ib = dl('AU_IB_NM'); g = gy(1:H);
    lobe = max(max(g),0) / abs(min(min(g),0));
    % ---- eps_i, rule on ----
    M_.params = P0; setp({'au_rho_cg', CFG{c,2}, 'au_cg_imp', CFG{c,3}});
    s0i = simul_backward_model(init, T, innov0); Xi = innov0.data; Xi(1:T,iIP) = Xi(1:T,iIP) + 0.25*[1; zeros(T-1,1)];
    s1i = simul_backward_model(init, T, dseries(Xi, last+1, exon));
    gi = 100*(log(s1i.AU_YER(rs).data(1:H)) - log(s0i.AU_YER(rs).data(1:H)));
    lobei = max(max(gi),0) / abs(min(min(gi),0));
    P('%-28s %+9.3f %+9.3f %9.3f %+9.3f %+5.2f/%+5.2f | %+9.3f %+9.3f %9.3f | it %d %.1e\n', CFG{c,1}, min(g), max(g), lobe, sum(gy(1:20)), ...
      min(ib(1:H)), max(ib(1:H)), min(gi), max(gi), lobei, it, mdE);
    SUM(end+1,:) = {CFG{c,1}, gy, ib, dl('AU_HH_COR'), d('AU_CG_K'), d('AU_RKB_GAP'), gi}; %#ok<AGROW>
end
P('\nPaths (h = quarters since impact, 1 = impact):\n');
P('%-28s', 'h'); P('%7d', HQ); P('\n');
lab = {'GDP %', 'IB_NM %', 'C %', 'CG_K', 'RKB_GAP', 'eps_i GDP %'};
for c = 1:size(SUM,1)
    P('-- %s\n', SUM{c,1});
    for k = 1:6
        x = SUM{c,k+1}; x = x(:); P('  %-26s', lab{k}); P('%+7.3f', x(min(HQ, numel(x)))); P('\n');
    end
end
P('\nMW21 TIER0: DONE\n'); fclose(fid);

function u = neer_req(s1, s0, rs, lam)
% the MW1.2 direct pin update (comparator_arms_probe.m neer_update), target 0
d = @(v) s1{v}(rs).data - s0{v}(rs).data;
dS = d('AU_S_GAP'); dSB = d('AU_S_BAR'); dPQC = d('AU_PQ_NM_CYC'); dPCMF = d('AU_PCM_AUD_L') - d('AU_E_L');
lag = @(x) [0; x(1:end-1)]; inc = -(dSB - lag(dSB)) + lam*(lag(dPCMF) - lag(dPQC) - lag(dSB));
u = cumsum(inc) - dS;
end

function setp(kv)
global M_
for i = 1:2:numel(kv)
    ip = find(strcmp(M_.param_names, kv{i}), 1); assert(~isempty(ip), 'setp: %s', kv{i}); M_.params(ip) = kv{i+1};
end
end
