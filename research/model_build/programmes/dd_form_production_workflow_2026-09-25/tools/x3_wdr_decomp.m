% x3_wdr_decomp -- (derived from p06_epsg_decomp.m; sections 1-2 plus the export / offset legs, for eps_wdr) -- ROW P0.6, the fiscal-cluster instrument: an R0 decomposition of eps_g (government consumption +1 % of GDP at
% its peak, TRANSITORY -- the class table's own arm and normalisation, shock_defs 'g_gdp_pk'), T = 200, CWD auspac/model.
% Every decomposition is an EXACT identity of the compiled equations, evaluated on the two simulated paths and differenced, so
% each block prints its own closure residual (the pieces must sum to the object). Output: evidence/<P06_TAG>.txt
% (default eps_g_decomp_L135A.txt). ⛔ Measures only; predicts nothing (feedback: predict nothing from one equation).
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'p06_epsg_decomp: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 200; tag = getenv('P06_TAG'); if isempty(tag), tag = 'x3_wdr_decomp'; end
out = fullfile(fileparts(root), 'research', 'model_build/programmes/dd_form_production_workflow_2026-09-25', 'evidence', [tag '.txt']);
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
setenv('AUSPAC_RES_CARRY', 'rebase');
% the calibration of record, READ (not re-closed: a differenced experiment does not need it, Check RC reads it fresh)
cal = fileread(fullfile(root, 'parity', 'rebase_calibration.txt'));
rd = @(k) str2double(regexp(cal, ['(?m)^' k '=([-+0-9.eE]+)'], 'tokens', 'once'));
setenv('AUSPAC_REBASE_YUP', sprintf('%.14g', rd('YUP'))); setenv('AUSPAC_REBASE_NADD', sprintf('%.14g', rd('NADD'))); setenv('AUSPAC_REBASE_MUP', sprintf('%.14g', rd('MUP')));
P = @(n) M_.params(find(strcmp(M_.param_names, n), 1));
fprintf(fid, 'p06_epsg_decomp | %s | R0 | T=%d | model %s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), T, strtrim(evalc('system(''git hash-object consumption_joint.mod'');')));
[initB, innov0B, exonB, lastB] = auspac_baseline(T); s0 = simul_backward_model(initB, T, innov0B); rs = (lastB+1):(lastB+T);
% ---- the arm: eps_wdr, the class table's own size (level +0.01 on AU_WDR_L, permanent)
ARMS = shock_defs('class'); sh = ARMS(strcmp({ARMS.cert}, 'eps_wdr')); assert(numel(sh) == 1);
scale = 0.01; b2 = NaN; s1 = shock_run_arm(sh, scale, innov0B, exonB, initB, T, lastB);
fprintf(fid, 'eps_wdr: AU_WDR_L +%.4g permanent\n', scale);
a = @(v) s1{v}(rs).data; b = @(v) s0{v}(rs).data;
dl = @(v) 100*(log(a(v)) - log(b(v))); dv = @(v) a(v) - b(v);
lag = @(x) [0; x(1:end-1)];
Q = [1 4 8 12 20 40 80 120 160 200];
qlab = arrayfun(@(q) sprintf('Q%d', q), Q, 'UniformOutput', false); qh = sprintf(' %8s', qlab{:});
hdr = @(t) fprintf(fid, '\n%s\n%-44s%s\n', t, '', qh);
row = @(lbl, x) fprintf(fid, '  %-42s%s\n', lbl, sprintf(' %+8.4f', x(Q)));
ext = @(x, W) deal_ext(x, W);

% ======================================================= 1. THE CLASS LEGS, with the class band and sign beside each
yy4 = @(q) arrayfun(@(t) sum(q(max(1,t-3):t)), (1:numel(q))');
L.gdp = dl('AU_YER'); L.cons = dl('AU_HH_COR'); L.bi = 100*(log(a('AU_IB_M') + a('AU_IB_NM')) - log(b('AU_IB_M') + b('AU_IB_NM')));
L.imp = dl('AU_M'); L.exp = dl('AU_X'); L.u = dv('AU_U'); L.cpiyy = yy4(diff([0; dl('AU_PQ')])); L.rate = 4*dv('AU_I_GAP');
L.rer = dv('AU_S_GAP') + dv('AU_S_BAR'); L.dw = dl('AU_IH');
CL = {'gdp', 'gdp_pct', '+0.105..+0.21 AGREE+'; 'cons', 'consumption_pct', '(no band)'; 'bi', 'business_investment_pct', '+0.165..+0.55 AGREE+';
      'imp', 'imports_pct', '+0.43..+0.565 AGREE+'; 'exp', 'exports_pct', '+0.34..+0.95 AGREE+'; 'cpiyy', 'cpi_inflation_yy_pp', '(no band)';
      'rate', 'policy_rate_ann_pp', '+0.06 AGREE+ (n=1)'; 'u', 'unemployment_rate_pp', 'AGREE- sign only'; 'rer', 'real_exchange_rate_pct', '(no band)'; 'dw', 'dwelling_investment_pct', '(no band)'};
hdr('1. CLASS LEGS (class-table objects; extremum = argmax |x| over Q1-160, the class table''s window)');
for k = 1:size(CL, 1)
    x = L.(CL{k, 1}); [v, q] = ext(x, 160);
    fprintf(fid, '  %-26s %-28s ext %+8.4f @Q%-3d | %s\n', CL{k, 2}, CL{k, 3}, v, q, sprintf(' %+8.4f', x(Q)));
end

% ======================================================= 2. GDP BY EXPENDITURE (contribution, % of baseline GDP)
hdr('2. GDP = C + IB_M + IB_NM + IH + X - M + G + IG + IV_L + REST (+ res, C_RDEV): contributions, % of baseline GDP');
Y0 = b('AU_YER'); comp = {'AU_HH_COR', +1; 'AU_IB_M', +1; 'AU_IB_NM', +1; 'AU_IH', +1; 'AU_X', +1; 'AU_M', -1; 'AU_G', +1; 'AU_IG', +1; 'AU_IV_L', +1; 'AU_REST_DEM', +1; 'res_AU_YER', +1; 'AU_C_RDEV', +1};
tot = zeros(T, 1);
for k = 1:size(comp, 1)
    c = comp{k, 2}*100*dv(comp{k, 1})./Y0; tot = tot + c; row(sprintf('%s%s', ternary(comp{k, 2} < 0, '-', ''), comp{k, 1}), c);
end
row('SUM', tot); row('GDP % (dl AU_YER)', L.gdp); row('closure (SUM - 100*dY/Y0)', tot - 100*dv('AU_YER')./Y0);

% ---- X3: the exports host and the fiscal / consumption offsets
row('exports AU_X %', dl('AU_X')); row('AU_X_NR (non-resource) %', dl('AU_X_NR')); row('AU_X_RES_USE raw', dv('AU_X_RES_USE'));
row('imports AU_M %', dl('AU_M')); row('real exchange rate (AU_S_GAP + AU_S_BAR)', dv('AU_S_GAP') + dv('AU_S_BAR'));
row('policy rate ann pp', 4*dv('AU_I_GAP')); row('AU_Y_GAP x100', 100*dv('AU_Y_GAP')); row('potential AU_YSTAR_L x100', 100*dv('AU_YSTAR_L'));
row('tax gap AU_TAU_PAYG_GAP', dv('AU_TAU_PAYG_GAP')); row('household real disp. income gap x100', 100*dv('AU_HH_DIR'));
fprintf(fid, '\nP06 DECOMPOSITION: DONE\n'); fprintf('p06 -> %s\n', out);

function [v, q] = deal_ext(x, W)
xx = x(1:min(W, numel(x))); [~, q] = max(abs(xx)); v = xx(q);
end
function s = ternary(c, a, b)
if c, s = a; else, s = b; end
end
