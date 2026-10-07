% mw23_ugap_decomposition -- ROW MW2.3 part A (register §1.-701), MEASUREMENT ONLY on the live tree (CWD auspac/model, by name).
% The u-gap law (consumption_joint.mod): AU_U_GAP = 100*(1 - UBAR_EFF/100)*(1 - exp(N_LEVEL - phi*LFP_GAP)), N_LEVEL = log(AU_N) - NSTAR.
% Linearised on the shocked-minus-no-shock deviation: du ~ -100*(1 - ubar)*(dlog N - dNSTAR - phi*dLFP). dlog N is split by industry
% with each industry's launch-quarter share of AU_N; the remainder row shows the linearisation error. Arms: eps_g (res_AU_G, one-quarter
% pulse scaled so G's peak is +1 % of launch GDP, rule on) and cost-push 1 % (rule off, NOMINAL rate held). Output: $MW23OUT.
assert(isfile(fullfile(pwd,'consumption_joint.mod'))); root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity'));
fid = fopen(getenv('MW23OUT'), 'w'); P = @(varargin) fprintf(fid, varargin{:});
global M_ options_
T = 200; H = [1 2 3 4 5 6 8 10 12 16 20];
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P0 = M_.params; pv = @(n) M_.params(strcmp(M_.param_names, n));
[init, innov0, exon, last, ~] = auspac_baseline(T); rs = (last+1):(last+T); L = last+1;
% the industries that sum to AU_N (read from the model's own AU_N equation)
eqs = fileread('consumption_joint.mod'); m = regexp(eqs, '\[blockname='''',name=''AU_N''[^\]]*\]\s*\n\s*AU_N\s*=\s*([^;]+);', 'tokens', 'once');
assert(~isempty(m), 'AU_N equation not found'); parts = regexp(m{1}, 'AU_[A-Z_]+', 'match'); parts = unique(parts, 'stable');
P('mw23_ugap_decomposition | %s | AU_N = %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm')), strtrim(m{1}));
P('params: au_phi_lfp %.3f, au_alpha_lfp_u %.3f, au_rho_lfp %.3f, au_n_dy %.4f\n', pv('au_phi_lfp'), pv('au_alpha_lfp_u'), pv('au_rho_lfp'), pv('au_n_dy'));
RF = {'au_taylor_rho',0,'au_taylor_pi_r',0,'au_taylor_u_r',0,'au_s_rho',0,'au_s_uip',0,'au_s_tot',0,'au_s_pi',0,'au_s_nfa',0};
iG = find(strcmp(exon,'res_AU_G')); iPQ = find(strcmp(exon,'res_AU_PQ_NM'));
SP = [{'res_AU_S_GAP'}, belief_partner('res_AU_S_GAP')]; iS = cellfun(@(n) find(strcmp(exon,n),1), SP);
for a = 1:2
    M_.params = P0; if a == 2, setp(RF); end
    s0 = simul_backward_model(init, T, innov0); X0 = innov0.data;
    if a == 1
        lab = 'eps_g: G +1 % of launch GDP at its peak (one-quarter pulse, rule on)';
        gy = s0.AU_G(L).data / s0.AU_YER(L).data; sc = 0.01/gy;
        for pass = 1:3
            X = X0; X(1:T,iG) = X(1:T,iG) + sc*[1; zeros(T-1,1)]; s1 = simul_backward_model(init, T, dseries(X, last+1, exon));
            pk = max(100*(s1.AU_G(rs).data - s0.AU_G(rs).data)./s0.AU_YER(L).data); sc = sc/pk;
        end
    else
        lab = 'cost-push 1 % VA price (rule off, NOMINAL rate held)';
        sc = 0.0100001; E0 = s0.AU_E_L(rs).data; pin = zeros(T,1);
        for it = 1:40
            X = X0; X(1:T,iPQ) = X(1:T,iPQ) + sc*[1; zeros(T-1,1)]; X(1:T,iS) = X(1:T,iS) + pin;
            s1 = simul_backward_model(init, T, dseries(X, last+1, exon));
            dE = s1.AU_E_L(rs).data - E0; if max(abs(dE(1:100))) < 1e-6, break, end
            pin = pin + neer_req(s1, s0, rs, pv('au_lambda_ppp'));
        end
    end
    d = @(n) s1{n}(rs).data - s0{n}(rs).data; dl = @(n) log(s1{n}(rs).data) - log(s0{n}(rs).data);
    ub = s0.AU_UBAR_EFF(rs).data/100;
    du = d('AU_U_GAP'); dlfp = d('AU_LFP_GAP'); dns = d('AU_NSTAR_L');
    P('\n=== %s ===\n%-30s', lab, 'h'); P('%8d', H); P('\n');
    P('%-30s', 'u-gap (pp)'); P('%+8.3f', du(H)); P('\n');
    x = 100*dl('AU_YER'); P('%-30s', 'GDP %'); P('%+8.3f', x(H)); P('\n');
    tot = zeros(T,1);
    for k = 1:numel(parts)
        if ~ismember(parts{k}, s1.name), continue, end
        w = s0{parts{k}}(L).data / s0.AU_N(L).data; c = -100*(1-ub).*w.*dl(parts{k}); tot = tot + c;
        P('  heads %-22s', sprintf('%s (w %.3f)', parts{k}, w)); P('%+8.3f', c(H)); P('\n');
    end
    cl = 100*(1-ub).*pv('au_phi_lfp').*dlfp; cs = 100*(1-ub).*dns;
    P('  %-28s', 'participation (phi*LFP_GAP)'); P('%+8.3f', cl(H)); P('\n');
    P('  %-28s', 'labour-supply trend NSTAR'); P('%+8.3f', cs(H)); P('\n');
    P('  %-28s', 'linearisation remainder'); P('%+8.4f', du(H) - (tot(H) + cl(H) + cs(H))); P('\n');
    P('  %-28s', 'market GVA growth %/q'); x = 100*[0; diff(dl('AU_Q_NM'))]; P('%+8.3f', x(H)); P('\n');
    P('  %-28s', 'real wage RW_L %'); x = 100*d('AU_RW_L'); P('%+8.3f', x(H)); P('\n');
end
P('\nMW23 A: DONE\n'); fclose(fid);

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
