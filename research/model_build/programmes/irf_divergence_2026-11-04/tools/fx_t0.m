function fx_t0(out)
% fx_t0 -- programme IRD, row IRD1 Tier 0 (register §1.-1130), R0 only, DIAGNOSIS (never scoreable). Two models: the record joint and
% consumption_joint_fxid (make_fxid_variant.py: AU_E_L by the real-rate identity). BARS, fixed before the run (IRD_WORKFLOW.md §IRD1):
%  (a) HISTORY: the identity residual r = AU_E_L - AU_S_GAP - AU_S_BAR - AU_PQ_NM_CYC + AU_PCM_F_L on the record's history is stationary:
%      Dickey-Fuller t on dr = c + b*r(-1) below -2.9 (5 %), reported beside the record law's calibrated residual.
%  (b) MODEL: on the exchange-rate arms the latent real rate -(S_GAP+S_BAR) and the PPP real rate -100*RER_PQ_GAP coincide (variant, by
%      construction: max gap reported); GDP on the 8-quarter hold reverts (|dGDP| at Q40 <= 0.25 x its peak); the variant's no-shock path
%      equals the record's within 1e-6 on GDP, CPI, the nominal and real rate and exports (else the launch moved: reported, a STOP).
%  (c) LONG RUN: on a permanent +1 pp inflation target (LR4's arm), real GDP, exports, NFA ratio and the real rate return within 0.05 at T = 200
%      and the nominal rate depreciates with the price level (dE - dPQ_NM_CYC within 0.05 of 0 at T). Token 'FX T0: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
R = '/Users/davidstephan/Documents/AUSPAC'; cd(fullfile(R,'auspac','model')); addpath(fullfile(R,'auspac')); addpath(fullfile(R,'auspac','parity')); addpath(fullfile(R,'auspac','probes'));
f = fopen(out,'w'); p = @(varargin) fprintf(f, varargin{:}); T = 200;
p('FX T0 | %s | R0, T = %d\n', char(datetime('now','Format','yyyy-MM-dd HH:mm')), T);
Q = [1 4 8 12 16 24 40 80 120 200];
V = {'AU_YER','dl','GDP','gdp'; 'AU_X','dl','exports','x'; 'AU_HH_COR','dl','consumption','c'; 'AU_PQ','dl','CPI level','pq'; 'AU_PI_AU','d','CPI infl %/q','pi'; ...
     'LATENT','d','latent real -(S_GAP+S_BAR)','lat'; 'PPPREAL','d','PPP real -100*RER_PQ_GAP','ppp'; 'NOMINAL','d','nominal -E_L','nom'; 'AU_NFA_GDP','d','NFA ratio','nfa'; ...
     'AU_U','d','unemployment','u'; 'AU_I_GAP','d','policy rate %/q','i'; 'AU_PQ_NM_CYC','d','VA price cycle','pqc'; 'AU_PCM_F_L','d','foreign price','pcmf'};
MN = {'record','ident'};
mods = {'consumption_joint', 'consumption_joint_fxid'}; S = struct();
for m = 1:2
    dynare(mods{m}, 'stochastic', 'nopreprocessoroutput', 'notime');
    options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
    evalc('[init, innov0, exon, last] = auspac_baseline(T);');
    if m == 1   % (a) the history test, on the record's history
        q = init.dates.strings; g = @(nm) init.(nm).data;
        r = g('AU_E_L') - g('AU_S_GAP') - g('AU_S_BAR') - g('AU_PQ_NM_CYC') + g('AU_PCM_F_L'); k = find(isfinite(r));
        r = r(k); dr = diff(r); X = [ones(numel(dr),1) r(1:end-1)]; b = X\dr; e = dr - X*b; se = sqrt(diag((e'*e/(numel(dr)-2))*inv(X'*X)));
        p('\n(a) HISTORY identity residual r = E_L - S_GAP - S_BAR - PQ_NM_CYC + PCM_F_L, %s..%s (N %d): mean %+.3f sd %.3f min %+.3f max %+.3f\n', q{k(1)}, q{k(end)}, numel(r), mean(r), std(r), min(r), max(r));
        p('    AR(1) root %.4f; Dickey-Fuller t %+.2f (bar < -2.9: %s); first/last 8q means %+.3f / %+.3f\n', 1+b(2), b(2)/se(2), char(string(b(2)/se(2) < -2.9)), mean(r(1:8)), mean(r(end-7:end)));
        try, [ii, info] = checkdatabaseforinversion(init, M_); [cres,~] = calibrateresiduals(ii(ii.dates(1)+2:last), info, M_); rl = cres.res_AU_E_L.data; rl = rl(isfinite(rl));
             p('    the record LAW''s calibrated res_AU_E_L: N %d mean %+.3f sd %.3f; its cumulated sum (the level gap the law leaves) sd %.3f\n', numel(rl), mean(rl), std(rl), std(cumsum(rl)));
        catch err, p('    record law residual: not computed (%s)\n', err.message); end
    end
    X0 = innov0.data; ix = @(nm) find(strcmp(exon, nm), 1); sim0 = simul_backward_model(init, T, innov0); rs = (last+1):(last+T);
    lam = M_.params(strcmp(M_.param_names,'au_lambda_pibar')); omg = M_.params(strcmp(M_.param_names,'au_omega_pibar'));
    arms = {'eps_s 1q -10', {'res_AU_S_GAP', 1, -10}; 'eps_s held 8q', {'res_AU_S_GAP', 1, -10; 'res_AU_S_GAP', 2:8, -10*(1-0.775)}; ...
            'mon +100bp', {'res_AU_I_GAP', 1, 0.25}; 'pibar perm +1pp', {'res_AU_PIBAR', 1:T, (1-lam)*(1-omg)*0.25}};
    S(m).base = sim0;
    for a = 1:size(arms,1)
        X1 = X0; sp = arms{a,2};
        for s = 1:size(sp,1), X1(sp{s,2}, ix(sp{s,1})) = X1(sp{s,2}, ix(sp{s,1})) + sp{s,3}; end
        S(m).arm{a} = simul_backward_model(init, T, dseries(X1, last+1, exon));
    end
    S(m).arms = arms(:,1); S(m).rs = rs;
end
get = @(sm, nm, rs) local_get(sm, nm, rs);
p('\n(b0) NO-SHOCK CONTROL, variant minus record, max |diff| over Q1..Q%d:', T);
for nm = {'AU_YER','AU_PQ','AU_E_L','AU_S_GAP','AU_X'}
    d = max(abs(get(S(2).base, nm{1}, S(2).rs) - get(S(1).base, nm{1}, S(1).rs))); p(' %s %.2e', nm{1}, d);
end
p('\n');
for a = 1:numel(S(1).arms)
    p('\n=== ARM %s (deviation from each model''s own no-shock path; dl = 100 dlog) ===\n%-30s %-7s', S(1).arms{a}, 'object', 'model'); for qq = Q, p(' %8s', sprintf('Q%d', qq)); end; p('\n');
    for v = 1:size(V,1)
        for m = 1:2
            x = get(S(m).arm{a}, V{v,1}, S(m).rs); y = get(S(m).base, V{v,1}, S(m).rs);
            if strcmp(V{v,2},'dl'), d = 100*(log(x) - log(y)); else, d = x - y; end
            p('%-30s %-7s', V{v,3}, MN{m}); p(' %+8.3f', d(Q)); p('\n');
            S(m).dev{a}.(V{v,4}) = d;
        end
    end
end
% the bars
for m = 1:2
    nm = MN{m};
    for a = 1:3
        L = S(m).dev{a}.lat; P = S(m).dev{a}.ppp; p('(b) %-6s %-14s max |latent - PPP real| Q1-40 %.3f pp\n', nm, S(1).arms{a}, max(abs(L(1:40) - P(1:40))));
    end
    gd = S(m).dev{2}.gdp; [~, ip] = max(abs(gd(1:40))); p('(b) %-6s eps_s held: GDP peak %+.3f @Q%d, Q40 %+.3f (ratio %.2f, bar <= 0.25)\n', nm, gd(ip), ip, gd(40), abs(gd(40)/gd(ip)));
    dv = S(m).dev{4}; p('(c) %-6s pibar perm @T: GDP %+.4f exports %+.4f NFA %+.4f latent real %+.4f PPP real %+.4f | nominal %+.4f VA-price cycle %+.4f foreign price %+.4f (bar: the real objects |.| <= 0.05)\n', nm, dv.gdp(T), dv.x(T), dv.nfa(T), dv.lat(T), dv.ppp(T), dv.nom(T), dv.pqc(T), dv.pcmf(T));
end
p('\nFX T0: DONE\n'); fclose(f);
end
function x = local_get(sm, nm, rs)
switch nm
    case 'LATENT',  x = -(sm{'AU_S_GAP'}(rs).data + sm{'AU_S_BAR'}(rs).data);
    case 'PPPREAL', x = -100*sm{'AU_RER_PQ_GAP'}(rs).data;
    case 'NOMINAL', x = -sm{'AU_E_L'}(rs).data;
    otherwise,      x = sm{nm}(rs).data;
end
end
