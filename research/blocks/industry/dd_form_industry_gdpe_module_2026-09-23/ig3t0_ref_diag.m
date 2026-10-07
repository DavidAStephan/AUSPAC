% ig3t0_ref_diag -- ROW IG3-T0 (E-ref, ruled by the principal §1.-543), DIAGNOSIS ONLY. CWD = auspac/model; scratch ig3t0r.mod.
% E-ref: the exact IO buffer (sector GVA less au_xr*IO content of actual final demand) with the ratio a PATH chosen so the NO-SHOCK buffer is
% zero at every quarter. (1) reference solve, buffer OFF; (2) path = Q/content along it; (3) buffer ON with that path.
% CONTROL (clause 4): (3) must reproduce (1) -- the buffer is identically zero on the no-shock path -- else the construction is VOID.
% Then three arms, each with the buffer OFF (= today's model) and ON: mining temporary (scratch res_AU_QM_GAP), farm temporary, and the
% PERMANENT +10 % commodity-price level (eps_tot_perm's carrier res_AU_PCOM_BAR = log 1.1). The question for the permanent arm: is the buffer's
% stock BOUNDED (inventories a transition) or does a permanent flow accumulate?
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'ig3t0_ref_diag: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
T = 400; out = fullfile(fileparts(root), 'research', 'blocks/industry/dd_form_industry_gdpe_module_2026-09-23', 'evidence', 'ig3t0_ref.txt');
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid));
dynare('ig3t0r', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
setenv('AUSPAC_RES_CARRY', 'rebase'); setenv('AUSPAC_REBASE_YGAP', '1'); setenv('AUSPAC_REBASE_NMDEM', '');   % the record's YUP/NADD/MUP (hash matches)
ib = find(strcmp(M_.param_names, 'au_chi_buf'));
M_.params(ib) = 0; [initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = lastB:(lastB+T);
sref = simul_backward_model(initB, T, innov0B); g = @(s, v) s{v}(rs).data;
Bf = fileread(fullfile(fileparts(root), 'data', 'io_bridge_coefficients.csv')); b = @(nm) str2double(regexp(Bf, ['(?m)^' nm ',([-+0-9.eE]+),'], 'tokens', 'once'));
cont = @(s, pre) b([pre '_c'])*g(s,'AU_HH_COR') + b([pre '_ibx'])*g(s,'AU_IB') + b([pre '_ih_io'])*g(s,'AU_IH') + b([pre '_g'])*g(s,'AU_G') + b([pre '_gi_io'])*g(s,'AU_IG') + b([pre '_x'])*g(s,'AU_X');
pm = g(sref,'AU_Q_M')./cont(sref,'mn'); pa = g(sref,'AU_Q_AG')./cont(sref,'ag');   % Q0..QT
X = innov0B.data; jm = find(strcmp(exonB, 'res_AU_XR_M')); ja = find(strcmp(exonB, 'res_AU_XR_AG'));
xm0 = initB{'AU_XR_M'}(lastB).data; xa0 = initB{'AU_XR_AG'}(lastB).data;
X(:, jm) = diff([xm0; pm(2:end)]); X(:, ja) = diff([xa0; pa(2:end)]);
fprintf(fid, 'ig3t0_ref_diag | %s | T=%d | ratio path: mining %.5f (Q1) -> %.5f (Q200) -> %.5f (Q400); farm %.5f -> %.5f -> %.5f\n', ...
        char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), T, pm(2), pm(201), pm(401), pa(2), pa(201), pa(401));
M_.params(ib) = 1; in1 = dseries(X, lastB+1, exonB); s0 = simul_backward_model(initB, T, in1);
buf0 = g(s0,'AU_IV_L') - g(s0,'AU_IV_GAP').*exp(g(s0,'AU_YSTAR_L')); Y = g(s0,'AU_YER');
ctl = max(abs(g(s0,'AU_YER') - g(sref,'AU_YER'))./Y); ctb = max(abs(buf0(2:end))./Y(2:end));
fprintf(fid, 'CONTROL (clause 4): buffer ON reproduces the buffer-OFF no-shock path: max |dYER|/YER = %.2e, max |buffer|/YER (Q1..) = %.2e : %s\n', ...
        ctl, ctb, ternary(ctl < 1e-8 && ctb < 1e-8, 'PASS', 'FAIL -- VOID'));
ARM = {'res_AU_QM_GAP', 0.01, 'AU_Q_M', 'mining TEMPORARY (scratch supply residual)'; 'res_AU_YHAT_AG_GAP', 0.01, 'AU_Q_AG', 'farm TEMPORARY'; ...
       'res_AU_PCOM_BAR', log(1.10), 'AU_Q_M', 'commodity prices +10 % PERMANENT (eps_tot_perm), per $ of MINING GVA'};
QA = [1 2 4 8 20 40 100 200 400];
for k = 1:size(ARM,1)
    j = find(strcmp(exonB, ARM{k,1}), 1);
    for on = [0 1]
        M_.params(ib) = on; Xs = X; Xs(1,j) = Xs(1,j) + ARM{k,2}; bs = s0; if ~on, bs = sref; end
        s1 = simul_backward_model(initB, T, dseries(Xs, lastB+1, exonB)); d = @(v) g(s1,v) - g(bs,v);
        dq = d(ARM{k,3}); dy = d('AU_YER'); dn = d('AU_Q_NM'); dx = d('AU_X'); dv = d('AU_IV_L'); du = d('AU_U_GAP');
        fprintf(fid, '\n--- ARM %s | buffer %s ---\n%-6s %10s %8s %8s %8s %8s %9s %9s\n', ARM{k,4}, ternary(on, 'ON', 'OFF (today)'), 'q', 'dQ $bn', 'GDP', 'market', 'invent', 'exports', 'dGDP %', 'u-gap pp');
        ly = 100*(log(g(s1,'AU_YER')) - log(g(bs,'AU_YER')));
        for q = QA
            r = [dy(q+1) dn(q+1) dv(q+1) dx(q+1)]/dq(q+1); if abs(dq(q+1)) < 0.01*max(abs(dq)), r = NaN(1,4); end
            fprintf(fid, 'Q%-5d %+10.5f %+8.3f %+8.3f %+8.3f %+8.3f %+9.4f %+9.5f\n', q, dq(q+1), r, ly(q+1), du(q+1));
        end
        cs = cumsum(dv); qq = [21 101 201 401];
        fprintf(fid, 'inventory flow deviation %% GDP: Q200 %+.5f Q400 %+.5f | cumulative STOCK deviation %% GDP: Q20 %+.4f Q100 %+.4f Q200 %+.4f Q400 %+.4f\n', ...
                100*dv(201)/Y(201), 100*dv(401)/Y(401), 100*cs(qq)./Y(qq));
        fprintf(fid, 'cumulative to Q40 ($bn): sector %+.3f | market %+.3f | inventories %+.3f | exports %+.3f\n', sum(dq(2:41)), sum(dn(2:41)), sum(dv(2:41)), sum(dx(2:41)));
    end
end
fprintf(fid, '\nIG3-T0 REF DIAG: DONE\n'); fprintf('ig3t0_ref_diag -> %s\n', out);

function r = ternary(c, a, b)
if c, r = a; else, r = b; end
end
