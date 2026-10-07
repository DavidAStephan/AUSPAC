% p1117_xg -- ROW 11.17 M1: why does eps_g/exports_pct flip sign whenever the FX response strengthens (8.5 L79A, 8.3 L80A, 9.2 L81A)?
% On the CURRENT tree (11.14 landed + 9.2 applied): the HY eps_g arm built exactly as class_table_probe.m builds it (res_AU_G, impulse
% passed in IMP from the class table's own report), and the R0 arm (backward). Decomposes diff(log AU_X) into the compiled equation's
% legs, cumulated to levels (%): ECM, AR, yhat_us, s_gap, qm, ag, XDD crowd-out; closure checked. Prints AU_S_GAP, AU_I_GAP, AU_PI_GAP,
% AU_G paths. MEASUREMENT ONLY; writes only its report. Run from repo root.
assert(exist('IMP','var') == 1);
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0,'DefaultFigureVisible','off');
root = '/Users/davidstephan/Documents/AUSPAC/auspac'; addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes')); addpath(fullfile(root,'model'));
cd(fullfile(root,'model')); global M_ options_ oo_ %#ok<GVMIS>
fid = fopen(fullfile(root,'..','research','model_build/dd_twin_port/ecb_ladder_2026-09-02','ROW_11_17','p1117_xg_report.txt'),'w'); rep = @(varargin) fprintf(fid, varargin{:});
T = 200;
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
P = @(nm) M_.params(strcmp(M_.param_names, nm));
pn = {'au_ecm_pac_x','au_x_pac_L1','au_g_x','au_x_us','au_x_fx','au_x_qm_sr','au_x_ag_val','au_x_xdd'}; pv = struct(); for i=1:numel(pn), pv.(pn{i}) = P(pn{i}); end
enames = M_.endo_names; xnamesB = M_.exo_names;
[initB, innov0B, exonB, lastB] = auspac_baseline(T);
sim0 = simul_backward_model(initB, T, innov0B);
ARMS = shock_defs('class'); sh = ARMS(find(strcmp({ARMS.cert},'eps_g'),1));
[s1, ~] = shock_run_arm(sh, IMP, innov0B, exonB, initB, T, lastB);
rs = (lastB+1):(lastB+T); rsL = lastB:(lastB+T-1);
getR = @(nm, r) s1{nm}(r).data - sim0{nm}(r).data;
getRl = @(nm, r) log(s1{nm}(r).data) - log(sim0{nm}(r).data);
R0 = decomp(getR, getRl, rs, rsL, pv);
% ---- HY
[initH, innov0H, exonH, lastH] = auspac_baseline(2*T); ishkH = find(strcmp(exonH,'res_AU_I_GAP'));
BinitH = zeros(numel(enames), M_.maximum_lag); for i = 1:numel(enames), BinitH(i,:) = initH{enames{i}}(lastH-M_.maximum_lag+1:lastH).data; end
XallH = zeros(2*T, numel(xnamesB)); for j = 1:numel(xnamesB), XallH(:,j) = innov0H{xnamesB{j}}.data; end
build_joint_mce(struct('mode','hybrid','fin',true));
dynare('consumption_joint_hyb', 'nopreprocessoroutput', 'notime');
a0h = pf_map_auspac(enames, xnamesB, initH, lastH, BinitH, XallH, ishkH, 0.25);
opt = struct('tolmode','relative','auxinit',true);
[oo0, d0] = pf_solve_ramp(T, a0h, opt);
a = a0h; a.ishk = find(ismember(xnamesB, sh.exo)); a.shock = IMP; a.shape = [1; zeros(T-1,1)];
b1 = opt; b1.shock = true; b1.guess = oo0.endo_simul; [oo1, d1] = pf_solve_ramp(T, a, b1);
rep('HY no-shock relres %.3e ; eps_g relres %.3e\n', d0.relres, d1.relres);
en = M_.endo_names; mlP = a0h.mlP;
gv = @(o, nm) o.endo_simul(strcmp(en, nm), :)';
cols = @(k) mlP + k;
hyR  = @(nm, r) gv(oo1,nm) - gv(oo0,nm);
HYd = struct();
k = 1:T; kL = 0:T-1;
fR  = @(nm, kk) subsref(hyR(nm), struct('type','()','subs',{{cols(kk)}}));
fRl = @(nm, kk) subsref(log(gv(oo1,nm)) - log(gv(oo0,nm)), struct('type','()','subs',{{cols(kk)}}));
HYd = decomp(@(nm, r) fR(nm, r), @(nm, r) fRl(nm, r), k, kL, pv);
for L = {{'R0', R0}, {'HY', HYd}}
    lab = L{1}{1}; D = L{1}{2};
    rep('\n===== %s eps_g: exports_pct level and its legs (cumulated %%), closure %.2e\n', lab, D.closure);
    qs = [2 3 4 6 8 12 16 20 24 28 32 40];
    rep('%-18s', 'quarter'); rep('%9d', qs); rep('\n');
    nm = fieldnames(D.L);
    for j = 1:numel(nm), rep('%-18s', nm{j}); rep('%+9.4f', D.L.(nm{j})(qs)); rep('\n'); end
    rep('%-18s', 'dl(AU_X)');  rep('%+9.4f', D.x(qs)); rep('\n');
    rep('%-18s', 'AU_S_GAP'); rep('%+9.4f', D.s(qs)); rep('\n');
    rep('%-18s', 'AU_I_GAP'); rep('%+9.4f', D.i(qs)); rep('\n');
    rep('%-18s', 'AU_PI_GAP'); rep('%+9.4f', D.pi(qs)); rep('\n');
    rep('%-18s', 'dl(AU_G)'); rep('%+9.4f', D.g(qs)); rep('\n');
end
fclose(fid); fprintf('done\n');

function D = decomp(dv, dl, r, rL, pv)
x  = 100*dl('AU_X', r);                 xL = 100*dl('AU_X', rL);
dx = x - xL;                            % 100*diff(log X) deviation
xgL = 100*dv('AU_X_GAP', rL);
legs.ECM   = pv.au_ecm_pac_x * xgL;
dxL = [0; dx(1:end-1)];
legs.AR    = pv.au_x_pac_L1 * dxL;
legs.US    = pv.au_x_us * dv('AU_YHAT_US', r);
legs.FX    = pv.au_x_fx * dv('AU_S_GAP', r);
qm = dv('AU_QM_GAP', r); qmL = dv('AU_QM_GAP', rL);
legs.QM    = 100*pv.au_x_qm_sr * (qm - qmL);
legs.AG    = 100*pv.au_x_ag_val * dv('AU_X_AG_USE', r);
legs.XDD   = -100*pv.au_x_xdd * dv('AU_XDD', r);
nm = fieldnames(legs); S = zeros(size(dx));
for j = 1:numel(nm), S = S + legs.(nm{j}); D.L.(nm{j}) = cumsum(legs.(nm{j})); end
D.closure = max(abs(S - dx));
D.x = x; D.s = dv('AU_S_GAP', r); D.i = dv('AU_I_GAP', r); D.pi = dv('AU_PI_GAP', r); D.g = 100*dl('AU_G', r);
end
