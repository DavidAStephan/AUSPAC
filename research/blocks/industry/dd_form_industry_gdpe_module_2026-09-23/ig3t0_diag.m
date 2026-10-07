% ig3t0_diag -- ROW IG3-T0, DIAGNOSIS ONLY, never scoreable. Call by name with CWD = auspac/model. Scratch copies from make_ig3t0_scratch.py.
% QUESTION: once the mining and farm buffers reach GDP(E) as inventory investment, (i) does a SUPPLY move in those sectors reach GDP instead of
% displacing market GVA, (ii) do exports move at their ECM's speed with inventories carrying the rest, and (iii) is the no-shock inventory
% flow BOUNDED (a buffer), or does it become a permanent flow whose stock runs away?
% ENV IG3T0_MOD = ig3t0c (control) | ig3t0p (production form) | ig3t0e (exact IO buffer). T = 400 (the calibration's own horizon).
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'ig3t0_diag: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
modn = getenv('IG3T0_MOD'); T = 400;
out = fullfile(fileparts(root), 'research', 'blocks/industry/dd_form_industry_gdpe_module_2026-09-23', 'evidence', ['ig3t0_' modn '.txt']);
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid));
dynare(modn, 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
setenv('AUSPAC_RES_CARRY', 'rebase'); setenv('AUSPAC_REBASE_YGAP', '1'); setenv('AUSPAC_REBASE_NMDEM', '');
cal = fileread(fullfile(root, 'parity', 'rebase_calibration.txt'));
rd = @(k) str2double(regexp(cal, ['(?m)^' k '=([-+0-9.eE]+)'], 'tokens', 'once'));
yup = rd('YUP'); nadd = rd('NADD'); mup = rd('MUP');
fprintf(fid, 'ig3t0_diag | %s | model %s | T=%d | start from the record: YUP %+.6g NADD %+.6g MUP %+.6g\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), modn, T, yup, nadd, mup);
P0 = M_.params; pv = @(n) M_.params(strcmp(M_.param_names, n));
% (E): the two ratios that make each buffer ZERO at launch, from the launch quarter, set BEFORE the baseline is built
if strcmp(modn, 'ig3t0e')
    setenv('AUSPAC_REBASE_YUP', sprintf('%.12g', yup)); setenv('AUSPAC_REBASE_NADD', sprintf('%.12g', nadd)); setenv('AUSPAC_REBASE_MUP', sprintf('%.12g', mup));
    [initB, ~, ~, lastB] = auspac_baseline(T); h = @(v) initB{v}(lastB).data;
    mnD = mnd(h, 'mn'); agD = mnd(h, 'ag');
    P0(strcmp(M_.param_names, 'au_xr_m')) = h('AU_Q_M')/mnD; P0(strcmp(M_.param_names, 'au_xr_ag')) = h('AU_Q_AG')/agD;
    fprintf(fid, '(E) launch ratios: au_xr_m = %.6f (Q_M %.3f / IO mining content of final demand %.3f $bn), au_xr_ag = %.6f\n', ...
            P0(strcmp(M_.param_names,'au_xr_m')), h('AU_Q_M'), mnD, P0(strcmp(M_.param_names,'au_xr_ag')));
end
% ---- re-calibrate the three scalars (unconditional_close.m PASS 1 rule)
for it = 0:14
    M_.params = P0;
    setenv('AUSPAC_REBASE_YUP', sprintf('%.12g', yup)); setenv('AUSPAC_REBASE_NADD', sprintf('%.12g', nadd)); setenv('AUSPAC_REBASE_MUP', sprintf('%.12g', mup));
    [initB, innov0B, exonB, lastB] = auspac_baseline(T); s0 = simul_backward_model(initB, T, innov0B); rs = lastB:(lastB+T);
    g = @(v) s0{v}(rs).data; yg = g('AU_Y_GAP'); ug = g('AU_U_GAP'); mg = g('AU_YHAT_NM_DEM');
    fprintf(fid, '  it %2d YUP %+.8f NADD %+.8f MUP %+.8f | Y_GAP(T) %+.5f %% U_GAP(T) %+.5f pp mkt gap(T) x100 %+.5f\n', it, yup, nadd, mup, 100*yg(end), ug(end), 100*mg(end));
    if abs(100*yg(end)) < 0.005 && abs(ug(end)) < 0.005 && abs(100*mg(end)) < 0.005, break, end
    yup = yup - yg(end); nadd = nadd + 1.5*ug(end)/100; mup = mup + mg(end)/pv('au_w_qn_nm');
end
Q = [0 1 4 20 100 200 400]; ix = Q + 1; Y = g('AU_YER');
bufr = g('AU_IV_L') - g('AU_IV_GAP').*exp(g('AU_YSTAR_L'));   % the supply-sector buffers' share of inventory investment, $bn (0 in the control)
rows = {'Y gap %', 100*yg; 'u-gap pp', ug; 'market gap x100', 100*mg; 'mining VA % GDP', 100*g('AU_Q_M')./Y; 'market VA % GDP', 100*g('AU_Q_NM')./Y; ...
        'buffer flow % GDP', 100*bufr./Y; 'buffer STOCK % GDP (cum)', 100*cumsum(bufr)./Y; 'exports % GDP', 100*g('AU_X')./Y; 'SD % GDP', 100*(g('AU_Q_WEDGE')-g('AU_TLS'))./Y};
fprintf(fid, '\n--- no-shock path (re-calibrated) ---\n%-26s', 'object'); fprintf(fid, ' %10s', "Q"+string(Q)); fprintf(fid, '\n');
for k = 1:size(rows,1), fprintf(fid, '%-26s', rows{k,1}); fprintf(fid, ' %+10.4f', rows{k,2}(ix)); fprintf(fid, '\n'); end
% ---- the two supply arms: a one-quarter +0.01 on the sector's own residual
ARM = {'res_AU_QM_GAP', 'AU_Q_M', 'mining (scratch supply residual on AU_QM_GAP)'; 'res_AU_YHAT_AG_GAP', 'AU_Q_AG', 'farm'};
QA = [1 2 4 8 20 40];
for k = 1:size(ARM,1)
    j = find(strcmp(exonB, ARM{k,1}), 1); X1 = innov0B.data; X1(1,j) = X1(1,j) + 0.01;
    s1 = simul_backward_model(initB, T, dseries(X1, lastB+1, exonB)); d = @(v) s1{v}(rs).data - s0{v}(rs).data;
    dq = d(ARM{k,2}); dy = d('AU_YER'); dn = d('AU_Q_NM'); dx = d('AU_X'); div = d('AU_IV_L'); du = d('AU_U_GAP');
    fprintf(fid, '\n--- ARM %s: per $ of the sector''s own GVA change dQ ---\n%-8s %10s %9s %9s %9s %9s %10s\n', ARM{k,3}, 'quarter', 'dQ $bn', 'GDP', 'market', 'invent.', 'exports', 'u-gap pp');
    for q = QA
        r = [dy(q+1) dn(q+1) div(q+1) dx(q+1)]/dq(q+1); if abs(dq(q+1)) < 0.01*max(abs(dq)), r = NaN(1,4); end
        fprintf(fid, 'Q%-7d %+10.5f %+9.4f %+9.4f %+9.4f %+9.4f %+10.5f\n', q, dq(q+1), r, du(q+1));
    end
    cs = cumsum(div);
    fprintf(fid, 'cumulative inventory-stock deviation, %% of GDP: Q20 %+.4f | Q100 %+.4f | Q200 %+.4f | Q400 %+.4f (a BUFFER must stay bounded)\n', 100*cs([21 101 201 401])./Y([21 101 201 401]));
    fprintf(fid, 'cumulative sector GVA deviation $bn: Q40 %+.4f ; cumulative exports deviation $bn: Q40 %+.4f ; market $bn Q40 %+.4f\n', sum(dq(2:41)), sum(dx(2:41)), sum(dn(2:41)));
end
fprintf(fid, '\nIG3-T0 DIAG: DONE\n'); fprintf('ig3t0_diag -> %s\n', out);

function v = mnd(h, pre)
% the IO content of actual final demand, from the bridge rows the scratch copy typed (READ from the csv here, so the two agree)
B = fileread(fullfile(fileparts(fileparts(pwd)), 'data', 'io_bridge_coefficients.csv'));   % regexp, not readtable: descriptions may carry commas
b = @(nm) str2double(regexp(B, ['(?m)^' nm ',([-+0-9.eE]+),'], 'tokens', 'once'));
v = b([pre '_c'])*h('AU_HH_COR') + b([pre '_ibx'])*h('AU_IB') + b([pre '_ih_io'])*h('AU_IH') + b([pre '_g'])*h('AU_G') + b([pre '_gi_io'])*h('AU_IG') + b([pre '_x'])*h('AU_X');
end
