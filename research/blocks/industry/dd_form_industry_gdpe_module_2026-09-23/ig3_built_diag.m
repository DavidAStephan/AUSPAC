% ig3_built_diag -- ROW IG3, Tier 0 on the BUILT model (consumption_joint.mod, the export split), R0, DIAGNOSIS ONLY. CWD = dd_twin/model.
% Reads the spec's P3-P5: (P3) the no-shock buffer is 0 at launch and stationary; (P4) on the PERMANENT commodity-price arm the inventory stock
% deviation is BOUNDED; (P5) on LR2 (productivity +1 % permanent) exports and both components are +1 % +- 0.05. Plus the farm arm. And WHY the
% re-calibration moved YUP to -0.0133: the no-shock composition (export shares, mining, market) against the IG2 path is printed.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'ig3_built_diag: CWD must be dd_twin/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 400; out = fullfile(fileparts(root), 'research', 'blocks/industry/dd_form_industry_gdpe_module_2026-09-23', 'evidence', 'ig3_built_diag.txt');
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initB, innov0B, exonB, lastB] = twin_baseline(T); rs = lastB:(lastB+T); g = @(s, v) s{v}(rs).data;
s0 = simul_backward_model(initB, T, innov0B); Y = g(s0,'AU_YER');
Q = [0 1 4 20 100 200 400]; ix = Q + 1;
buf = g(s0,'AU_BUF_M');
rows = {'Y gap %', 100*g(s0,'AU_Y_GAP'); 'u-gap pp', g(s0,'AU_U_GAP'); 'market gap x100', 100*g(s0,'AU_YHAT_NM_DEM'); ...
        'X_RES % GDP', 100*g(s0,'AU_X_RES')./Y; 'X_NR % GDP', 100*g(s0,'AU_X_NR')./Y; 'X % GDP', 100*g(s0,'AU_X')./Y; ...
        'X_RES gap (O - log X_RES)', g(s0,'AU_X_RES_GAP'); 'mining VA % GDP', 100*g(s0,'AU_Q_M')./Y; 'market VA % GDP', 100*g(s0,'AU_Q_NM')./Y; ...
        'mining dom. content % GDP', 100*g(s0,'AU_MN_DOM')./Y; 'buffer M % GDP', 100*g(s0,'AU_BUF_M')./Y; ...
        'buffer STOCK % GDP (cum)', 100*cumsum(buf)./Y; 'imports % GDP', 100*g(s0,'AU_M')./Y; 'SD % GDP', 100*(g(s0,'AU_Q_WEDGE') - g(s0,'AU_TLS'))./Y};
fprintf(fid, 'ig3_built_diag | %s | T=%d | R0 no-shock path, the record calibration (rebase_calibration.txt)\n%-28s', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), T, 'object');
fprintf(fid, ' %10s', "Q"+string(Q)); fprintf(fid, '\n');
for k = 1:size(rows,1), fprintf(fid, '%-28s', rows{k,1}); fprintf(fid, ' %+10.4f', rows{k,2}(ix)); fprintf(fid, '\n'); end
ARM = {'res_AU_PCOM_BAR', log(1.10), 'one', 'AU_Q_M', 'commodity prices +10 % PERMANENT (eps_tot_perm), per $ of MINING GVA'; ...
       'AU_EFF_L', 0.01, 'all', 'AU_Q_M', 'productivity +1 % PERMANENT (LR2), per $ of MINING GVA'; ...
       'res_AU_YHAT_AG_GAP', 0.01, 'one', 'AU_Q_AG', 'farm TEMPORARY, per $ of FARM GVA'};
QA = [1 2 4 8 20 40 100 200 400];
for k = 1:size(ARM,1)
    j = find(strcmp(exonB, ARM{k,1}), 1); assert(~isempty(j), '%s not exogenous', ARM{k,1});
    X = innov0B.data; if strcmp(ARM{k,3}, 'all'), X(:,j) = X(:,j) + ARM{k,2}; else, X(1,j) = X(1,j) + ARM{k,2}; end
    s1 = simul_backward_model(initB, T, dseries(X, lastB+1, exonB)); d = @(v) g(s1,v) - g(s0,v); l = @(v) 100*log(g(s1,v)./g(s0,v));
    dq = d(ARM{k,4}); dy = d('AU_YER'); dn = d('AU_Q_NM'); dxr = d('AU_X_RES'); dxn = d('AU_X_NR'); dv = d('AU_BUF_M');
    lY = l('AU_YER'); lX = l('AU_X'); lXR = l('AU_X_RES'); lXN = l('AU_X_NR'); du = d('AU_U_GAP');
    fprintf(fid, '\n--- ARM %s ---\n%-6s %10s %8s %8s %8s %8s %8s | %8s %8s %8s %8s %9s\n', ARM{k,5}, 'q', 'dQ $bn', 'GDP', 'market', 'buffer', 'X_RES', 'X_NR', 'dGDP%', 'dX%', 'dXRES%', 'dXNR%', 'u-gap pp');
    for q = QA
        r = [dy(q+1) dn(q+1) dv(q+1) dxr(q+1) dxn(q+1)]/dq(q+1); if abs(dq(q+1)) < 0.01*max(abs(dq)), r = NaN(1,5); end
        fprintf(fid, 'Q%-5d %+10.4f %+8.3f %+8.3f %+8.3f %+8.3f %+8.3f | %+8.4f %+8.4f %+8.4f %+8.4f %+9.5f\n', q, dq(q+1), r, lY(q+1), lX(q+1), lXR(q+1), lXN(q+1), du(q+1));
    end
    cs = cumsum(dv); qq = [21 101 201 401];
    fprintf(fid, 'buffer flow deviation %% GDP: Q200 %+.5f Q400 %+.5f | cumulative STOCK deviation %% GDP: Q20 %+.4f Q100 %+.4f Q200 %+.4f Q400 %+.4f\n', ...
            100*dv(201)/Y(201), 100*dv(401)/Y(401), 100*cs(qq)./Y(qq));
end
fprintf(fid, '\nIG3 BUILT DIAG: DONE\n'); fprintf('ig3_built_diag -> %s\n', out);
