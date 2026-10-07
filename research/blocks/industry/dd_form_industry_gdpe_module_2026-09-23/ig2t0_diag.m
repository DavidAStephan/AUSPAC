% ig2t0_diag -- ROW IG2-T0 (WORKFLOW_IG2_ONWARD.md §3), DIAGNOSIS ONLY, never scoreable. Call by name with CWD = auspac/model.
% QUESTION: once market non-mining GVA is the LEVEL RESIDUAL of GDP(E) (P-8), does the closed-loop R0 model keep the no-shock demand gap
% closed (goal 1), or does it drift? Scratch copies from make_ig2t0_scratch.py: (a) the demand gap DERIVED from the residual, (b) the
% accumulator ERROR-CORRECTED to it at theta_E. The control is the model of record, unchanged.
% ENV: IG2T0_MOD  consumption_joint (control) | ig2t0a | ig2t0b
%      IG2T0_SHIFT 1 (default): on the projection AU_SD = 0 and AU_QADJ_NM is raised by log((Q_NM+SD)/Q_NM) at launch, so the market GAP
%                  is continuous while the market LEVEL absorbs the launch discrepancy; 0 = AU_SD = 0 with NO shift (the gap jumps: measured
%                  to size it). Ignored for the control.
%      IG2T0_T     horizon (default 400 = rebase_calibration.txt's own T; Q200 is also printed, the scoreable horizon under R70)
% PROCEDURE: (1) the record's YUP/NADD; (2) re-calibrated by unconditional_close.m's PASS-1 rule (same update, same stopping rule), starting
% from the record. ⛔ Writes NO calibration file and touches no model file.
% CONTROL (clause 4): on the control model, step (1) must reproduce rebase_calibration.txt's terminal gaps to 1e-6; else the test is VOID.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'ig2t0_diag: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes'));
global M_ options_ %#ok<NUSED>
modn = getenv('IG2T0_MOD'); if isempty(modn), modn = 'consumption_joint'; end
ctl = strcmp(modn, 'consumption_joint');
shiftOn = ~strcmp(getenv('IG2T0_SHIFT'), '0');
T = 400; if ~isempty(getenv('IG2T0_T')), T = str2double(getenv('IG2T0_T')); end
tag = modn; if ~ctl && ~shiftOn, tag = [modn '_noshift']; end
mupOn = strcmp(getenv('IG2T0_MUP'), '1') && ~ctl;   % a THIRD steady-state scalar on AU_QADJ_NM (market-potential re-base), calibrated like YUP/NADD
if mupOn, tag = [tag '_mup']; end
out = fullfile(fileparts(root), 'research', 'blocks/industry/dd_form_industry_gdpe_module_2026-09-23', 'evidence', ['ig2t0_' tag '.txt']);
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid));
dynare(modn, 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P0 = M_.params; p = @(n) M_.params(strcmp(M_.param_names, n));
cal = fileread(fullfile(root, 'parity', 'rebase_calibration.txt'));
rd = @(k) str2double(regexp(cal, ['(?m)^' k '=([-+0-9.eE]+)'], 'tokens', 'once'));
yup0 = rd('YUP'); nadd0 = rd('NADD'); ty0 = rd('terminal_Y_GAP_pct'); tu0 = rd('terminal_U_GAP_pp'); Tcal = rd('T');
fprintf(fid, 'ig2t0_diag | %s | model %s | T=%d | shift=%d | record YUP %+.12g NADD %+.12g (T=%d)\n', ...
        char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), modn, T, shiftOn, yup0, nadd0, Tcal);
setenv('AUSPAC_RES_CARRY', 'rebase'); setenv('AUSPAC_REBASE_YGAP', '1'); setenv('AUSPAC_REBASE_NMDEM', '');
% ---------------------------------------------------------------- (1) the record's calibration
[s, info] = run1(yup0, nadd0, T, P0, ctl, shiftOn, 0);
fprintf(fid, '%s\n', info);
rs = s.rs; g = @(v) s.sim{v}(rs).data;
yT = 100*g('AU_Y_GAP'); uT = g('AU_U_GAP');
fprintf(fid, '(1) RECORD CALIBRATION: terminal AU_Y_GAP %+.6f %% | AU_U_GAP %+.6f pp  (record: %+.6f / %+.6f)\n', yT(end), uT(end), ty0, tu0);
if ctl
    ok = T == Tcal && abs(yT(end) - ty0) < 1e-6 && abs(uT(end) - tu0) < 1e-6;
    fprintf(fid, 'CONTROL (clause 4): reproduces the calibration record to the printed digit: %s\n', tern(ok, 'PASS', 'FAIL -- TEST VOID'));
end
report(fid, s, p, '(1) record calibration');
% ---------------------------------------------------------------- (2) re-calibrated (unconditional_close.m PASS 1)
yup = yup0; nadd = nadd0; mup = 0; conv = false;
fprintf(fid, '\n(2) RE-CALIBRATION, unconditional_close.m PASS-1 rule (stop when |Y_GAP(T)| < 0.005 %% and |U_GAP(T)| < 0.005 pp)\n');
for it = 0:14
    [s, ~] = run1(yup, nadd, T, P0, ctl, shiftOn, mup); g = @(v) s.sim{v}(s.rs).data;
    yg = g('AU_Y_GAP'); ug = g('AU_U_GAP'); mg = g('AU_YHAT_NM_DEM');
    fprintf(fid, '  it %2d  YUP %+.10f NADD %+.10f MUP %+.10f | Y_GAP(T) %+.6f %% U_GAP(T) %+.6f pp YHAT_NM_DEM(T) x100 %+.6f\n', it, yup, nadd, mup, 100*yg(end), ug(end), 100*mg(end));
    if abs(100*yg(end)) < 0.005 && abs(ug(end)) < 0.005 && (~mupOn || abs(100*mg(end)) < 0.005), conv = true; break, end
    yup = yup - yg(end); nadd = nadd + 1.5*ug(end)/100;
    if mupOn, mup = mup + mg(end)/p('au_w_qn_nm'); end   % YHAT = w*(log Q_NM - QN - QADJ): raising QADJ by x lowers the gap by w*x
end
fprintf(fid, 'RE-CALIBRATION %s: YUP %+.12g (record %+.12g) NADD %+.12g (record %+.12g) MUP %+.12g\n', tern(conv, 'CONVERGED', 'DID NOT CONVERGE'), yup, yup0, nadd, nadd0, mup);
report(fid, s, p, '(2) re-calibrated');
fprintf(fid, '\nIG2-T0 DIAG: DONE\n'); fprintf('ig2t0_diag -> %s\n', out);

function [s, info] = run1(yup, nadd, T, P0, ctl, shiftOn, mup)
global M_
M_.params = P0;
setenv('AUSPAC_REBASE_YUP', sprintf('%.12g', yup)); setenv('AUSPAC_REBASE_NADD', sprintf('%.12g', nadd));
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
info = 'control: exogenous projection as auspac_baseline builds it';
if ~ctl
    X = innov0B.data; js = find(strcmp(exonB, 'AU_SD'), 1); jq = find(strcmp(exonB, 'AU_QADJ_NM'), 1);
    assert(~isempty(js) && ~isempty(jq), 'ig2t0_diag: AU_SD / AU_QADJ_NM are not exogenous of the scratch model');
    sd0 = initB{'AU_SD'}(lastB).data; qnm0 = initB{'AU_Q_NM'}(lastB).data; sdp = X(1, js);
    X(:, js) = 0; sh = 0;
    if shiftOn, sh = log((qnm0 + sd0)/qnm0); X(:, jq) = X(:, jq) + sh; end
    info = sprintf('scratch: AU_SD at launch %.4f $bn (%.4f %% of market VA; auspac_baseline would have held %.4f) -> 0 on the projection; AU_QADJ_NM shift %+.6f', ...
                   sd0, 100*sd0/qnm0, sdp, sh);
    % OPTION A (§1.-538): the launch offsets that make the new objects CONTINUOUS at the seam, computed from the launch quarter (never typed)
    h = @(v) initB{v}(lastB).data; P = @(n) M_.params(strcmp(M_.param_names, n));
    capo = exp(h('AU_QNM_CYC') + h('AU_QM_TREND') + P('au_x_qm_leff')*(h('AU_ELS_L') - h('AU_QM_TREND')) + h('AU_QADJ_M')) ...
         + exp(h('AU_QN_NMK_L') + h('AU_QADJ_NMK')) + exp(P('au_kappa_qh')*initB{'AU_KDW_L'}(lastB-1).data + (1-P('au_kappa_qh'))*h('AU_ELS_L') + h('AU_QADJ_DW')) ...
         + exp(h('AU_ELS_L') + h('AU_QADJ_AG'));
    tau = h('AU_TLS')/h('AU_YER');
    if strcmp(M_.fname, 'ig2t0c')      % A1: AU_QADJ_NM becomes the market-capacity offset
        capnm = exp(h('AU_YSTAR_L'))*(1 - tau) - capo;
        X(:, jq) = log(qnm0 + sd0) - log(capnm) - h('AU_YHAT_NM_DEM')/P('au_w_qn_nm');
        info = sprintf('%s | A1: launch market capacity %.3f $bn (CES %.3f); AU_QADJ_NM set to %+.6f on the projection', info, capnm, exp(h('AU_QN_NM_L') + h('AU_QADJ_NM') + sh), X(1, jq));
    elseif strcmp(M_.fname, 'ig2t0d')  % A2: au_ystar_adj makes the built-up potential equal the CES one at launch
        ia = find(strcmp(M_.param_names, 'au_ystar_adj'), 1);
        M_.params(ia) = h('AU_YSTAR_L') - (log(exp(h('AU_QN_NM_L') + h('AU_QADJ_NM') + sh) + capo) - log(1 - tau));
        info = sprintf('%s | A2: au_ystar_adj = %+.6f (launch sum-of-capacities potential vs the CES)', info, M_.params(ia));
    end
    X(:, jq) = X(:, jq) + mup;
    innov0B = dseries(X, lastB+1, exonB);
end
s.sim = simul_backward_model(initB, T, innov0B); s.rs = lastB:(lastB+T); s.T = T;   % index 1 = Q0 (launch quarter)
s.x = @(v) [x0of(initB, v, lastB); innov0B{v}.data];                                   % an EXOGENOUS path, Q0..QT (Q0 NaN if initB lacks it: res_*)
s.lag = @(v) [initB{v}(lastB-1).data; s.sim{v}(lastB:(lastB+T-1)).data];               % an endogenous path lagged once, Q0..QT
end

function decompose(fid, s, p, ix, Q)
% OPTION A's accounting, from the path: each sector's actual over its CAPACITY (its level law with the gap term zeroed, as the scratch copies
% define it), the GVA-weighted sum, and the output gap's own residual. CONTROL: sum_i (cap_i/sum cap)*(Q_i/cap_i - 1) = sum Q/sum cap - 1.
g = @(v) s.sim{v}(s.rs).data;
cap.M   = exp(g('AU_QNM_CYC') + s.x('AU_QM_TREND') + p('au_x_qm_leff')*(g('AU_ELS_L') - s.x('AU_QM_TREND')) + s.x('AU_QADJ_M'));
cap.NM  = exp(g('AU_QN_NM_L') + s.x('AU_QADJ_NM'));
cap.NMK = exp(g('AU_QN_NMK_L') + s.x('AU_QADJ_NMK'));
cap.DW  = exp(p('au_kappa_qh')*s.lag('AU_KDW_L') + (1-p('au_kappa_qh'))*g('AU_ELS_L') + s.x('AU_QADJ_DW'));
cap.AG  = exp(g('AU_ELS_L') + s.x('AU_QADJ_AG'));
act = struct('M', g('AU_Q_M'), 'NM', g('AU_Q_NM'), 'NMK', g('AU_Q_NMK'), 'DW', g('AU_Q_DW'), 'AG', g('AU_Q_AG'));
f = fieldnames(cap); sc = 0; sq = 0; for k = 1:numel(f), sc = sc + cap.(f{k}); sq = sq + act.(f{k}); end
fprintf(fid, 'OPTION-A ACCOUNTING (%% unless marked): actual/capacity - 1 by sector; capacity = the sector''s level law with its gap zeroed\n%-26s', 'object'); fprintf(fid, ' %11s', "Q"+string(Q)); fprintf(fid, '\n');
wsum = 0;
for k = 1:numel(f)
    r = 100*(act.(f{k})./cap.(f{k}) - 1); wsum = wsum + (cap.(f{k})./sc).*r;
    fprintf(fid, '  %-24s', [f{k} ' act/cap-1']); fprintf(fid, ' %+11.5f', r(ix)); fprintf(fid, '\n');
    fprintf(fid, '  %-24s', [f{k} ' cap share of sum']); fprintf(fid, ' %+11.5f', 100*cap.(f{k})(ix)./sc(ix)); fprintf(fid, '\n');
end
tot = 100*(sq./sc - 1);
fprintf(fid, '  %-24s', 'sum Q / sum cap - 1'); fprintf(fid, ' %+11.5f', tot(ix)); fprintf(fid, '\n');
fprintf(fid, '  %-24s', 'CONTROL resid (weighted)'); fprintf(fid, ' %+11.2e', tot(ix) - wsum(ix)); fprintf(fid, '\n');
lg = 100*(log(g('AU_YER')) - g('AU_YSTAR_L')); ry = 100*s.x('res_AU_Y_GAP');
fprintf(fid, '  %-24s', 'log(YER)-YSTAR'); fprintf(fid, ' %+11.5f', lg(ix)); fprintf(fid, '\n');
fprintf(fid, '  %-24s', 'res_AU_Y_GAP'); fprintf(fid, ' %+11.5f', ry(ix)); fprintf(fid, '\n');
ly = 100*(log(sc./(1 - g('AU_TLS')./g('AU_YER'))) - g('AU_YSTAR_L'));
fprintf(fid, '  %-24s', 'log(sumcap/(1-tau))-YSTAR'); fprintf(fid, ' %+11.5f', ly(ix)); fprintf(fid, '\n');
fprintf(fid, 'CONTROL (clause 4): max |weighted sum - total| = %.2e : %s\n', max(abs(tot - wsum)), tern(max(abs(tot - wsum)) < 1e-9, 'PASS', 'FAIL -- DECOMPOSITION VOID'));
end

function report(fid, s, p, lbl)
g = @(v) s.sim{v}(s.rs).data; T = s.T;
Q = unique([0 1 20 100 min(200,T) T]); ix = Q + 1;
Y = g('AU_YER'); wq = p('au_w_qn_nm');
gres = wq*(log(g('AU_YER') - g('AU_TLS') - g('AU_Q_M') - g('AU_Q_NMK') - g('AU_Q_DW') - g('AU_Q_AG')) - g('AU_QN_NM_L') - g('AU_QADJ_NM'));
rows = {'AU_Y_GAP %',          100*g('AU_Y_GAP');
        'AU_YHAT_NM_DEM x100', 100*g('AU_YHAT_NM_DEM');
        'residual gap x100',   100*gres;
        'AU_U_GAP pp',         g('AU_U_GAP');
        'AU_I_GAP',            g('AU_I_GAP');
        'AU_PI_GAP',           g('AU_PI_GAP');
        'AU_I_AU',             g('AU_I_AU');
        'AU_PI_AU',            g('AU_PI_AU');
        'market VA % GDP',     100*g('AU_Q_NM')./Y;
        'SD % GDP',            100*(g('AU_Q_WEDGE') - g('AU_TLS'))./Y;
        'TLS % GDP',           100*g('AU_TLS')./Y};
fprintf(fid, '\n--- %s: no-shock path ---\n%-22s', lbl, 'object'); fprintf(fid, ' %11s', "Q"+string(Q)); fprintf(fid, '\n');
for k = 1:size(rows, 1), fprintf(fid, '%-22s', rows{k,1}); fprintf(fid, ' %+11.5f', rows{k,2}(ix)); fprintf(fid, '\n'); end
ys = g('AU_YSTAR_L');
fprintf(fid, 'AU_YSTAR_L growth %%/q: mean Q1..Q40 %+.5f | Q161..Q200 %+.5f | last 40 %+.5f (the BGP rate AU_G_QNM is the de-drift rate every leg subtracts)\n', ...
        100*(ys(41)-ys(1))/40, 100*(ys(min(201,T+1))-ys(min(161,T-39)))/40, 100*(ys(end)-ys(end-40))/40);
sd = g('AU_Q_WEDGE') - g('AU_TLS');
fprintf(fid, 'max |AU_SD|/AU_YER over Q1..Q%d = %.3e ; ''residual gap'' = au_w_qn_nm*(log(GDP-TLS-other sectors) - AU_QN_NM_L - AU_QADJ_NM), SD excluded (in the control: what the gap WOULD read under P-8, nothing responding)\n', T, max(abs(sd(2:end)./Y(2:end))));
decompose(fid, s, p, ix, Q);
en = M_names(); en = en(ismember(en, s.sim.name));
fprintf(fid, 'every _GAP object:\n');
for i = 1:numel(en)
    if isempty(regexp(en{i}, '_GAP$', 'once')), continue, end
    x = g(en{i}); fprintf(fid, '  %-26s', en{i}); fprintf(fid, ' %+11.5f', x(ix)); fprintf(fid, '\n');
end
end

function n = M_names()
global M_
n = M_.endo_names(1:M_.orig_endo_nbr);
end

function v0 = x0of(initB, v, lastB)
if ismember(v, initB.name), v0 = initB{v}(lastB).data; else, v0 = NaN; end
end

function r = tern(c, a, b)
if c, r = a; else, r = b; end
end
