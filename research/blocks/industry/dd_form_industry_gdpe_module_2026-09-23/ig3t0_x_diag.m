% ig3t0_x_diag -- ROW IG3-T0, the ruled closure (§1.-544): E-ref + EXPORTS ABSORB MINING CAPACITY. DIAGNOSIS ONLY; CWD = auspac/model; scratch ig3t0x.
% (1) au_x_cap_load DERIVED at launch from the bridge: resource exports must carry the new mining VA in full in the long run,
%     lambda = Q_M / (mn_xres * xr_m * w_x_res * X)   (a +1 % rise in the mining capacity CYCLE AU_QNM_CYC moves log X by w_x_res*lambda*1 %).
%     lambda loads the CYCLE only; the trend legs (AU_QM_TREND, AU_ELS_L) keep unit weight, or exports would outgrow potential (measured: +17.5 %% Y gap).
% (2) the buffer-OFF reference solve gives the four no-shock paths (xr_m, xr_ag, capacity, mining gap); (3) buffer ON with them.
% CONTROL (clause 4): (3) reproduces (2) and the resource-export state AU_XRC is 0 on the no-shock path, else VOID.
% ARMS: mining temporary, farm temporary, commodity prices +10 % PERMANENT -- the question is whether the permanent arm's inventory STOCK is bounded.
% ⚠ NOT re-calibrated: lambda moves the no-shock path, so YUP/NADD/MUP would move; the terminal gaps are PRINTED to size that.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'ig3t0_x_diag: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 400; out = fullfile(fileparts(root), 'research', 'blocks/industry/dd_form_industry_gdpe_module_2026-09-23', 'evidence', 'ig3t0_x.txt');
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid));
dynare('ig3t0x', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
setenv('AUSPAC_RES_CARRY', 'rebase'); setenv('AUSPAC_REBASE_YGAP', '1'); setenv('AUSPAC_REBASE_NMDEM', '');
P = @(n) find(strcmp(M_.param_names, n)); ib = P('au_chi_buf'); il = P('au_x_cap_load'); pv = @(n) M_.params(P(n));   % ⚠ pv CAPTURES M_ AT CREATION: never read a parameter this driver sets through it (lam is used directly)
Bf = fileread(fullfile(fileparts(root), 'data', 'io_bridge_coefficients.csv')); b = @(nm) str2double(regexp(Bf, ['(?m)^' nm ',([-+0-9.eE]+),'], 'tokens', 'once'));
% ---- (1) lambda from the launch quarter (buffer OFF, lambda 1 for this read)
M_.params(ib) = 0; M_.params(il) = 1; [initB, ~, ~, lastB] = auspac_baseline(T); h = @(v) initB{v}(lastB).data;
cm0 = b('mn_c')*h('AU_HH_COR') + b('mn_ibx')*h('AU_IB') + b('mn_ih_io')*h('AU_IH') + b('mn_g')*h('AU_G') + b('mn_gi_io')*h('AU_IG') + b('mn_x')*h('AU_X');
xr0 = h('AU_Q_M')/cm0; lam = h('AU_Q_M')/(b('mn_xres')*xr0*pv('au_w_x_res')*h('AU_X'));
M_.params(il) = lam;
fprintf(fid, 'ig3t0_x_diag | %s | T=%d | au_x_cap_load DERIVED = Q_M %.3f / (mn_xres %.6f * xr_m %.5f * w_x_res %.6f * X %.3f) = %.5f (was 1)\n', ...
        char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), T, h('AU_Q_M'), b('mn_xres'), xr0, pv('au_w_x_res'), h('AU_X'), lam);
% ---- (1b) re-calibrate YUP/NADD/MUP with lambda (unconditional_close.m PASS-1 rule), buffer OFF
cal = fileread(fullfile(root, 'parity', 'rebase_calibration.txt')); rd = @(k) str2double(regexp(cal, ['(?m)^' k '=([-+0-9.eE]+)'], 'tokens', 'once'));
yup = rd('YUP'); nadd = rd('NADD'); mup = rd('MUP'); P0 = M_.params;
for it = 0:20
    M_.params = P0; setenv('AUSPAC_REBASE_YUP', sprintf('%.12g', yup)); setenv('AUSPAC_REBASE_NADD', sprintf('%.12g', nadd)); setenv('AUSPAC_REBASE_MUP', sprintf('%.12g', mup));
    [iB, iv, ~, lB] = auspac_baseline(T); sc = simul_backward_model(iB, T, iv); gg = @(v) sc{v}(lB:(lB+T)).data;
    yg = gg('AU_Y_GAP'); ug = gg('AU_U_GAP'); mg = gg('AU_YHAT_NM_DEM');
    fprintf(fid, '  cal it %2d YUP %+.8f NADD %+.8f MUP %+.8f | Y_GAP(T) %+.5f %% U_GAP(T) %+.5f pp mkt gap x100 %+.5f\n', it, yup, nadd, mup, 100*yg(end), ug(end), 100*mg(end));
    if abs(100*yg(end)) < 0.005 && abs(ug(end)) < 0.005 && abs(100*mg(end)) < 0.005, break, end
    yup = yup - yg(end); nadd = nadd + 1.5*ug(end)/100; mup = mup + mg(end)/pv('au_w_qn_nm');
end
fprintf(fid, 'RE-CALIBRATED with lambda: YUP %+.8f NADD %+.8f MUP %+.8f (record %+.8f / %+.8f / %+.8f)\n', yup, nadd, mup, rd('YUP'), rd('NADD'), rd('MUP'));
% ---- (2) the reference solve with lambda (buffer OFF)
[initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = lastB:(lastB+T); g = @(s, v) s{v}(rs).data;
capf = @(D) lam*D{'AU_QNM_CYC'}.data + D{'AU_QM_TREND'}.data + pv('au_x_qm_leff')*(D{'AU_ELS_L'}.data - D{'AU_QM_TREND'}.data);
initB.AU_CAP_REF = dseries(capf(initB), initB.dates(1), 'AU_CAP_REF'); initB.AU_QMG_REF = dseries(initB{'AU_QM_GAP'}.data, initB.dates(1), 'AU_QMG_REF');
initB.AU_XRC = dseries(zeros(initB.nobs, 1), initB.dates(1), 'AU_XRC');
sref = simul_backward_model(initB, T, innov0B);
cont = @(s, pre) b([pre '_c'])*g(s,'AU_HH_COR') + b([pre '_ibx'])*g(s,'AU_IB') + b([pre '_ih_io'])*g(s,'AU_IH') + b([pre '_g'])*g(s,'AU_G') + b([pre '_gi_io'])*g(s,'AU_IG') + b([pre '_x'])*g(s,'AU_X');
capr = lam*g(sref,'AU_QNM_CYC') + [h('AU_QM_TREND'); innov0B{'AU_QM_TREND'}.data] + pv('au_x_qm_leff')*(g(sref,'AU_ELS_L') - [h('AU_QM_TREND'); innov0B{'AU_QM_TREND'}.data]);
pth = {'res_AU_XR_M', 'AU_XR_M', g(sref,'AU_Q_M')./cont(sref,'mn'); 'res_AU_XR_AG', 'AU_XR_AG', g(sref,'AU_Q_AG')./cont(sref,'ag'); ...
       'res_AU_CAP_REF', 'AU_CAP_REF', capr; 'res_AU_QMG_REF', 'AU_QMG_REF', g(sref,'AU_QM_GAP')};
X = innov0B.data;
for k = 1:size(pth,1)
    j = find(strcmp(exonB, pth{k,1})); v = pth{k,3}; X(:, j) = diff([initB{pth{k,2}}(lastB).data; v(2:end)]);
end
% ---- DEBUG: the resource-export state's driver against its reference on the REFERENCE solve
drv = pv('au_w_x_res')*(lam*g(sref,'AU_QNM_CYC') + [h('AU_QM_TREND'); innov0B{'AU_QM_TREND'}.data] + pv('au_x_qm_leff')*(g(sref,'AU_ELS_L') - [h('AU_QM_TREND'); innov0B{'AU_QM_TREND'}.data]));
xrcr = g(sref,'AU_XRC'); qmg = g(sref,'AU_QM_GAP');
fprintf(fid, 'DEBUG initB CAP_REF(lastB) %.6f vs capr(Q0) %.6f | XRC on the buffer-OFF ref solve Q1..Q4: %s (this ref solve still has CAP_REF = its HISTORY value held: the paths are set only for the ON run)\n', ...
        initB{'AU_CAP_REF'}(lastB).data, capr(1), mat2str(xrcr(2:5)', 4));
% ---- (3) buffer ON: CONTROL
M_.params(ib) = 1; s0 = simul_backward_model(initB, T, dseries(X, lastB+1, exonB)); Y = g(s0,'AU_YER');
buf0 = g(s0,'AU_IV_L') - g(s0,'AU_IV_GAP').*exp(g(s0,'AU_YSTAR_L'));
xo = g(s0,'AU_XRC'); cro = g(s0,'AU_CAP_REF'); qg = g(s0,'AU_QM_GAP') - g(s0,'AU_QMG_REF'); dyo = (g(s0,'AU_YER') - g(sref,'AU_YER'))./Y; bo = buf0./Y;
fprintf(fid, 'DEBUG path residuals found: %s | ON run Q0..Q4: XRC %s | CAP_REF - capr %s | QM_GAP - QMG_REF %s | buffer/Y %s | dYER/Y %s\n', ...
    mat2str(cellfun(@(n) any(strcmp(exonB, n)), pth(:,1))'), mat2str(xo(1:5)', 4), mat2str(cro(1:5)' - capr(1:5)', 4), mat2str(qg(1:5)', 4), mat2str(bo(1:5)', 4), mat2str(dyo(1:5)', 4));
c1 = max(abs(g(s0,'AU_YER') - g(sref,'AU_YER'))./Y); c2 = max(abs(buf0(2:end))./Y(2:end)); c3 = max(abs(g(s0,'AU_XRC')));
fprintf(fid, 'CONTROL (clause 4): buffer ON reproduces the reference: max |dYER|/YER %.2e, max |buffer|/YER %.2e, max |AU_XRC| on the no-shock path %.2e : %s\n', ...
        c1, c2, c3, ternary(c1 < 1e-8 && c2 < 1e-8 && c3 < 1e-8, 'PASS', 'FAIL -- VOID'));
fprintf(fid, 'NOT RE-CALIBRATED: with lambda the no-shock terminal Y gap %+.4f %%, u-gap %+.4f pp, market gap x100 %+.4f (the record''s scalars; a build re-calibrates)\n', ...
        100*lastof(g(s0,'AU_Y_GAP')), lastof(g(s0,'AU_U_GAP')), 100*lastof(g(s0,'AU_YHAT_NM_DEM')));
ARM = {'res_AU_QM_GAP', 0.01, 'AU_Q_M', 'mining TEMPORARY'; 'res_AU_YHAT_AG_GAP', 0.01, 'AU_Q_AG', 'farm TEMPORARY'; ...
       'res_AU_PCOM_BAR', log(1.10), 'AU_Q_M', 'commodity prices +10 % PERMANENT, per $ of MINING GVA'; ...
       'AU_EFF_L', 0.01, 'AU_Q_M', 'productivity +1 % PERMANENT (LR2, every quarter), per $ of MINING GVA'};
QA = [1 2 4 8 20 40 100 200 400];
for k = 1:size(ARM,1)
    j = find(strcmp(exonB, ARM{k,1}), 1); Xs = X; if strcmp(ARM{k,1}, 'AU_EFF_L'), Xs(:,j) = Xs(:,j) + ARM{k,2}; else, Xs(1,j) = Xs(1,j) + ARM{k,2}; end
    s1 = simul_backward_model(initB, T, dseries(Xs, lastB+1, exonB)); d = @(v) g(s1,v) - g(s0,v);
    dq = d(ARM{k,3}); dy = d('AU_YER'); dn = d('AU_Q_NM'); dx = d('AU_X'); dv = d('AU_IV_L'); du = d('AU_U_GAP'); dr = d('AU_XRC');
    ly = 100*(log(g(s1,'AU_YER')) - log(g(s0,'AU_YER'))); lx = 100*(log(g(s1,'AU_X')) - log(g(s0,'AU_X')));
    fprintf(fid, '\n--- ARM %s | lambda %.4f, buffer ON ---\n%-6s %10s %8s %8s %8s %8s %8s %8s %9s\n', ARM{k,4}, lam, 'q', 'dQ $bn', 'GDP', 'market', 'invent', 'exports', 'dGDP %', 'dX %', 'XRC x100');
    for q = QA
        r = [dy(q+1) dn(q+1) dv(q+1) dx(q+1)]/dq(q+1); if abs(dq(q+1)) < 0.01*max(abs(dq)), r = NaN(1,4); end
        fprintf(fid, 'Q%-5d %+10.5f %+8.3f %+8.3f %+8.3f %+8.3f %+8.4f %+8.4f %+9.4f\n', q, dq(q+1), r, ly(q+1), lx(q+1), 100*dr(q+1));
    end
    cs = cumsum(dv); qq = [21 101 201 401];
    if strcmp(ARM{k,1}, 'AU_EFF_L')
        lm = 100*log(g(s1,'AU_Q_M')./g(s0,'AU_Q_M')); ln = 100*log(g(s1,'AU_Q_NM')./g(s0,'AU_Q_NM'));
        fprintf(fid, 'LR2 at Q200 / Q400, %% vs no-shock: GDP %+.4f / %+.4f, exports %+.4f / %+.4f, mining VA %+.4f / %+.4f, market VA %+.4f / %+.4f, u-gap %+.4f / %+.4f pp\n', ...
                ly(201), ly(401), lx(201), lx(401), lm(201), lm(401), ln(201), ln(401), du(201), du(401));
    end
    fprintf(fid, 'inventory flow deviation %% GDP: Q200 %+.5f Q400 %+.5f | cumulative STOCK deviation %% GDP: Q20 %+.4f Q100 %+.4f Q200 %+.4f Q400 %+.4f\n', ...
            100*dv(201)/Y(201), 100*dv(401)/Y(401), 100*cs(qq)./Y(qq));
    fprintf(fid, 'cumulative to Q40 ($bn): sector %+.3f | market %+.3f | inventories %+.3f | exports %+.3f | u-gap Q20 %+.4f Q200 %+.4f\n', ...
            sum(dq(2:41)), sum(dn(2:41)), sum(dv(2:41)), sum(dx(2:41)), du(21), du(201));
end
fprintf(fid, '\nIG3-T0 X DIAG: DONE\n'); fprintf('ig3t0_x_diag -> %s\n', out);

function v = lastof(x)
v = x(end);
end

function r = ternary(c, a, b)
if c, r = a; else, r = b; end
end
