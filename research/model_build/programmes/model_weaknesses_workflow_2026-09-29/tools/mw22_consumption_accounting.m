% mw22_consumption_accounting -- ROW MW2.2 (register §1.-701), MEASUREMENT ONLY on the live tree (CWD auspac/model, called by name).
% Exact additive accounting of consumption's response: log C's level deviation at h equals the cumulative sum over quarters 1..h of
% every term of its growth equation (consumption_joint.mod, AU_HH_COR), shocked minus no-shock. The error-correction term
% ecm*(TARGET(-1) - log C(-1)) is split into one part per TARGET component plus the own-level feedback -ecm*log C(-1).
% A residual row (level deviation minus the sum of all parts) must be ~0: it validates that every term was read.
% Arms: eps_i (res_AU_I_GAP + partner 0.25 at Q1, rule on) and cost-push 1 % (res_AU_PQ_NM, rule off, NOMINAL rate held by the MW1.2
% pin). Output: $MW22OUT.
assert(isfile(fullfile(pwd,'consumption_joint.mod'))); root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity'));
fid = fopen(getenv('MW22OUT'), 'w'); P = @(varargin) fprintf(fid, varargin{:});
global M_ options_
T = 200; H = [1 2 3 4 6 8 10 12 16 20 30 40];
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P0 = M_.params; pv = @(n) M_.params(strcmp(M_.param_names, n));
[init, innov0, exon, last, ~] = auspac_baseline(T); rs = (last-1):(last+T);   % two pre-launch quarters for the lags
P('mw22_consumption_accounting | %s | model %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm')), strtrim(evalc('system(''git hash-object consumption_joint.mod'');')));
RF = {'au_taylor_rho',0,'au_taylor_pi_r',0,'au_taylor_u_r',0,'au_s_rho',0,'au_s_uip',0,'au_s_tot',0,'au_s_pi',0,'au_s_nfa',0};
iPQ = find(strcmp(exon,'res_AU_PQ_NM'));
IP = [{'res_AU_I_GAP'}, belief_partner('res_AU_I_GAP')]; iIP = cellfun(@(n) find(strcmp(exon,n),1), IP);
SP = [{'res_AU_S_GAP'}, belief_partner('res_AU_S_GAP')]; iS = cellfun(@(n) find(strcmp(exon,n),1), SP);
ARM = {'eps_i (rule on)', {}, 'i'; 'cost-push 1 % (rule off, nominal held)', RF, 'pq'};
for a = 1:size(ARM,1)
    M_.params = P0; setp(ARM{a,2});
    s0 = simul_backward_model(init, T, innov0); X0 = innov0.data;
    if strcmp(ARM{a,3}, 'i')
        X = X0; X(1:T,iIP) = X(1:T,iIP) + 0.25*[1; zeros(T-1,1)]; s1 = simul_backward_model(init, T, dseries(X, last+1, exon));
    else
        scale = 0.0100001; E0 = s0.AU_E_L((last+1):(last+T)).data; pin = zeros(T,1);
        for it = 1:40
            X = X0; X(1:T,iPQ) = X(1:T,iPQ) + scale*[1; zeros(T-1,1)]; X(1:T,iS) = X(1:T,iS) + pin;
            s1 = simul_backward_model(init, T, dseries(X, last+1, exon));
            dE = s1.AU_E_L((last+1):(last+T)).data - E0; if max(abs(dE(1:100))) < 1e-6, break, end
            pin = pin + neer_req(s1, s0, (last+1):(last+T), pv('au_lambda_ppp'));
        end
    end
    v = @(s, n) s{n}(rs).data;                     % rows 1,2 = pre-launch; row k+2 = quarter k
    d = @(n) v(s1, n) - v(s0, n);
    lag = @(x, k) [nan(k,1); x(1:end-k)];
    lc = d('AU_HH_COR'); lc = log(v(s1,'AU_HH_COR')) - log(v(s0,'AU_HH_COR'));
    % the TARGET's components (consumption_joint.mod AU_HH_TARGET), each as a deviation
    YA = d('AU_YH_INC_AGG');
    comp = struct();
    comp.tau    = pv('au_c_tw_tau')*d('AU_TAU_PAYG_GAP');
    comp.pv_yh  = d('AU_PV_YH');
    comp.ocor   = d('AU_HH_OCOR_L');
    comp.i_gap  = pv('au_c_tw_i_live')*d('AU_I_GAP');
    comp.pi_gap = pv('au_c_tw_pi_live')*d('AU_PI_GAP');
    comp.labour = pv('beta_cl')*(lag(d('AU_WT_H_REAL_GAP'),1) - lag(YA,1));
    comp.transf = pv('beta_ct')*(lag(d('AU_TR_H_REAL_GAP'),1) - lag(d('AU_TR_H_FISC'),1) - lag(YA,1));
    comp.prop   = pv('beta_cp')*(lag(d('AU_PROP_H_REAL_GAP'),1) - lag(YA,1));
    comp.wealth = pv('au_c_w')*(lag(d('AU_WEALTH_GAP'),1) - lag(YA,1));
    fn = fieldnames(comp); tgt = zeros(size(lc)); for k = 1:numel(fn), tgt = tgt + comp.(fn{k}); end
    ecm = pv('au_ecm_pac_consumption'); gn = pv('pac_consumption_component1_pac_growth_neutrality_correction');
    % growth-equation terms (deviations), one row per quarter
    g = struct();
    for k = 1:numel(fn), g.(['ecm_' fn{k}]) = ecm*lag(comp.(fn{k}),1); end
    g.ecm_ownlevel = -ecm*lag(lc,1);
    g.lagged_growth = pv('au_hh_cor_pac_L1')*lag([nan; diff(lc)],1);
    g.b3_ygap  = pv('b3_c')*d('AU_Y_GAP');
    g.wagebill = pv('alpha_c_wb')*lag([nan; diff(d('AU_WB_L'))],1);
    g.dsr      = pv('au_c_dsr')*[nan; diff(d('AU_DSR_GAP'))];
    g.depinc   = pv('au_c_dep')*[nan; diff(d('AU_DEP_INC_GAP'))];
    g.transfers= pv('au_c_trwb')*lag([nan; diff(d('AU_TR_H_REAL_GAP'))],1);
    g.pe_ocor  = d('pe_ocor');
    g.gn_ocor  = gn*lag([nan; diff(d('AU_HH_OCOR_L'))],1);
    g.pe_i     = pv('au_c_tw_i')*d('pe_i_gap');
    g.pe_pi    = pv('au_c_tw_pi')*d('pe_pi_gap');
    g.pe_yh    = pv('au_c_tw_yh')*d('pe_yh');
    g.pe_tau   = pv('au_c_tw_tau')*d('pe_c_tau');
    % res_AU_HH_COR: exogenous and identical in both runs (the arms shock other residuals), so it contributes nothing
    gn_ = fieldnames(g); q = 3:numel(lc);           % quarters 1..T
    P('\n=== %s ===\n', ARM{a,1});
    P('%-24s', 'h'); P('%8d', H); P('\n');
    P('%-24s', 'log C deviation %'); P('%+8.3f', 100*lc(q(H))); P('\n');
    P('%-24s', 'TARGET deviation %'); P('%+8.3f', 100*tgt(q(H))); P('\n');
    for k = 1:numel(fn), P('  target: %-14s', fn{k}); P('%+8.3f', 100*comp.(fn{k})(q(H))); P('\n'); end
    P('cumulative contribution to the log C LEVEL deviation (%%), sum over quarters 1..h:\n');
    tot = zeros(numel(q),1);
    for k = 1:numel(gn_)
        x = g.(gn_{k})(q); x(~isfinite(x)) = 0; c = cumsum(x); tot = tot + c;
        if max(abs(100*c(1:40))) < 0.0005, continue, end
        P('  %-22s', gn_{k}); P('%+8.3f', 100*c(H)); P('\n');
    end
    P('  %-22s', 'RESIDUAL (must be ~0)'); P('%+8.4f', 100*(lc(q(H)) - tot(H))); P('\n');
end
P('\nMW22 ACCOUNTING: DONE\n'); fclose(fid);

function u = neer_req(s1, s0, rs, lam)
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
