function sp_dy1_remint(out, scratch)
% sp_dy1_remint -- ROW SP.DY1 Tier 0, Addendum D (PREREG_SP_DY1.md; R334): the hat companion forced by existing belief members, its h-vector re-minted
% offline in the employment block's frame (a scratch copy of blocks/employment.mod; parameters from the compiled joint model by name; Dynare's own
% pac.initialize / pac.update.expectation, employment.m:189-190). C0: the unchanged companion reproduces the record's hat loadings. Then R211's arm set
% in the joint model with each re-minted vector set post-compile. Diagnostic; the live tree is read only. Token 'SP_DY1 REMINT: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
R = '/Users/davidstephan/Documents/AUSPAC/auspac';
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
[~, sha] = system(sprintf('git -C %s hash-object model/consumption_joint.mod', R));
p('SP_DY1 REMINT (Tier 0) | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
% ---- 1. the joint model's parameters
cd(fullfile(R, 'model')); addpath(R); addpath(fullfile(R, 'parity')); addpath(fullfile(R, 'probes'));
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
JP = M_.params; JN = cellstr(M_.param_names);
% ---- 2. the forcing projections on history
db = dseries(fullfile(R, 'data', 'dbase_updated.mat'));
yg = db.AU_Y_GAP.data; okd = find(isfinite(yg)); p('dbase: %s, AU_Y_GAP finite %s..%s\n', fullfile(R, 'data', 'dbase_updated.mat'), char(db.dates(okd(1))), char(db.dates(okd(end))));
C = struct('n', {'a: AU_U_GAP alone', 'b: output-side members'}, 'm', {{'AU_U_GAP'}, {'AU_YHAT_NM', 'AU_QM_GAP', 'AU_YHAT_NMK_GAP', 'AU_YHAT_DW_GAP', 'AU_U_GAP'}});
d = db.dates; t0 = find(d == dates('1995Q1')); cov = d >= dates('2020Q1') & d <= dates('2021Q4');
for k = 1:numel(C)
    Xm = zeros(numel(yg), numel(C(k).m)); for j = 1:numel(C(k).m), Xm(:, j) = db{C(k).m{j}}.data; end
    use = false(numel(yg), 1); use(t0:end) = true; use = use & ~cov & isfinite(yg) & all(isfinite(Xm), 2);
    X = [ones(nnz(use), 1), Xm(use, :)]; y = yg(use); b = X \ y; e = y - X*b; s2 = (e'*e)/(numel(y) - size(X, 2)); se = sqrt(diag(s2*inv(X'*X))); %#ok<MINV>
    r2 = 1 - (e'*e)/sum((y - mean(y)).^2); C(k).b = b(2:end); dd = d(use);
    p('projection %s: N %d (%s..%s, ex 2020Q1-2021Q4), R2 %.3f, const %+.2e |', C(k).n, numel(y), char(dd(1)), char(dd(end)), r2, b(1));
    for j = 1:numel(C(k).m), p(' %s %+.5f (t %.2f)', C(k).m{j}, b(j+1), b(j+1)/se(j+1)); end
    yn = db.AU_YHAT_NM.data(use); bn = [ones(numel(y), 1), yn] \ y; en = y - [ones(numel(y), 1), yn]*bn;
    p('\n   (the record''s forcing AU_YHAT_NM on the same sample: AU_Y_GAP = %+.4f*AU_YHAT_NM, R2 %.3f)\n', bn(2), 1 - (en'*en)/sum((y - mean(y)).^2));
end
% ---- 3. the block-frame mints
src = fileread(fullfile(R, 'blocks', 'employment.mod'));
anchor = 'au_l_hat_y*AU_YHAT_NM(-1)'; assert(numel(strfind(src, anchor)) == 1, 'remint: the hat-law anchor is not unique');
V = struct('n', {'control (record companion)', C.n}, 'law', {anchor, '', ''});
for k = 1:numel(C)
    terms = strjoin(arrayfun(@(j) sprintf('%+.12g*%s(-1)', C(k).b(j), C(k).m{j}), 1:numel(C(k).m), 'UniformOutput', false), ' ');
    V(k+1).law = sprintf('au_l_hat_y*(%s)', terms);
end
H = cell(numel(V), 1); HN = cell(numel(V), 1);
for k = 1:numel(V)
    wd = fullfile(scratch, sprintf('v%d', k-1)); if isfolder(wd), rmdir(wd, 's'); end; mkdir(wd);
    for f = dir(fullfile(R, 'blocks', '*.inc'))', copyfile(fullfile(f.folder, f.name), wd); end
    fw = fopen(fullfile(wd, 'employment.mod'), 'w'); fwrite(fw, strrep(src, anchor, V(k).law)); fclose(fw);
    cd(wd); dynare('employment', 'nopreprocessoroutput', 'notime');
    BN = cellstr(M_.param_names); miss = {};
    for i = 1:numel(BN)
        j = find(strcmp(JN, BN{i}), 1);
        if isempty(j), miss{end+1} = BN{i}; else, M_.params(i) = JP(j); end %#ok<AGROW>
    end
    pac.initialize('pac_l'); pac.update.expectation('pac_l');
    sel = startsWith(BN, 'h_pac_l_') | startsWith(BN, 'pac_l_'); HN{k} = BN(sel); H{k} = M_.params(sel);
    p('\nmint %d %s: law "%s"; block params not in the joint model: %d', k-1, V(k).n, V(k).law, numel(miss));
    keep = miss(~startsWith(miss, 'h_pac_') & ~startsWith(miss, 'pac_')); if ~isempty(keep), p(' (non-PAC: %s)', strjoin(keep(1:min(12, end)), ', ')); end
    p('\n');
    cd(scratch);
end
% C0
h0 = H{1}; n0 = HN{1}; jd = cellfun(@(s) find(strcmp(JN, s), 1), n0, 'UniformOutput', false); okj = ~cellfun(@isempty, jd);
jv = JP(cell2mat(jd(okj))); hv = h0(okj); c2 = startsWith(n0(okj), 'h_pac_l_component2_');
rel = max(abs(hv(c2) - jv(c2))) / max(abs(jv(c2))); rel1 = max(abs(hv - jv)) / max(abs(jv));
p('\nC0: %d of %d minted PAC params found in the joint; hat loadings max relative miss %.2e, all PAC params %.2e => C0 %s\n', nnz(okj), numel(n0), rel, rel1, string(rel < 1e-8));
nj = n0(okj); [~, iw] = max(abs(hv - jv)); p('   largest non-hat miss: %s frame %+.6g joint %+.6g (the joint value is kept: only the hat loadings are set below)\n', nj{iw}, hv(iw), jv(iw));
for k = 2:numel(V)
    p('mint %d hat loadings (vs record):', k-1);
    for i = find(startsWith(HN{k}, 'h_pac_l_component2_var_'))'
        j = find(strcmp(n0, HN{k}{i})); if abs(H{k}(i)) > 1e-6 || abs(h0(j)) > 1e-6, p(' %s %+.4g (%+.4g)', strrep(HN{k}{i}, 'h_pac_l_component2_var_', ''), H{k}(i), h0(j)); end
    end
    i1 = startsWith(HN{k}, 'h_pac_l_component1_') | startsWith(HN{k}, 'pac_l_'); p('\n   component-1 and GN max |change| %.2e\n', max(abs(H{k}(i1) - h0(i1))));
end
if rel >= 1e-8, p('C0 FAILS: the frame does not reproduce the record; no candidate is read.\nSP_DY1 REMINT: DONE\n'); return, end
% ---- 4. the joint model with each mint
cd(fullfile(R, 'model')); dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
P0 = M_.params; pn = cellstr(M_.param_names); Pv = @(n) M_.params(strcmp(pn, n));
ctab = fileread(fullfile(R, 'probes', 'class_table_report.txt'));
imp = @(a) str2double(regexp(ctab, ['^ARM ' a '\s+kind=\S+\s+exo=\{[^}]*\}\s+impulse=(\S+)'], 'tokens', 'once', 'lineanchors'));
exo = @(a) strsplit(char(regexp(ctab, ['^ARM ' a '\s+kind=\S+\s+exo=\{([^}]*)\}'], 'tokens', 'once', 'lineanchors')), {',', ' '});
ARMS = {'eps_i', 'eps_g', 'eps_s'};
for a = 1:3, A(a).n = ARMS{a}; A(a).sz = imp(ARMS{a}); e = exo(ARMS{a}); A(a).ex = e(~cellfun(@isempty, e)); end %#ok<AGROW>
T = 200; q = [2 4 6 8 10 12 14 16 20 24];
for k = 1:numel(V)
    M_.params = P0;
    for i = find(startsWith(HN{k}, 'h_pac_l_component2_'))', j = find(strcmp(pn, HN{k}{i}), 1); if ~isempty(j), M_.params(j) = H{k}(i); end, end
    [initB, innov0B, exonB, lastB] = auspac_baseline(T); rs = (lastB+1):(lastB+T); rl = lastB:(lastB+T-1);
    s0 = auspac_simul_bw(initB, T, innov0B);
    for a = 1:3
        X = innov0B.data; for e = 1:numel(A(a).ex), ii = find(strcmp(exonB, A(a).ex{e}), 1); X(1, ii) = X(1, ii) + A(a).sz; end
        s1 = auspac_simul_bw(initB, T, dseries(X, lastB+1, exonB));
        S(a).u = s1{'AU_U_GAP'}(rs).data - s0{'AU_U_GAP'}(rs).data; S(a).U = s1{'AU_U'}(rs).data - s0{'AU_U'}(rs).data; %#ok<AGROW>
        S(a).y = 100*(log(s1{'AU_YER'}(rs).data) - log(s0{'AU_YER'}(rs).data));
        yy = @(s) 100*(log(s{'AU_PQ'}((lastB+1):(lastB+40)).data) - log(s{'AU_PQ'}((lastB-3):(lastB+36)).data)); S(a).cpi = yy(s1) - yy(s0);
        if a == 1
            lh = 100*(s1{'AU_L_HAT'}(rs).data - s0{'AU_L_HAT'}(rs).data); pe = 100*(s1{'pe_l_hat'}(rs).data - s0{'pe_l_hat'}(rs).data);
            live = 100*Pv('au_l_hat_y')*(s1{'AU_Y_GAP'}(rl).data - s0{'AU_Y_GAP'}(rl).data); comp = zeros(T, 1);
            if k == 1, comp = 100*Pv('au_l_hat_y')*(s1{'AU_YHAT_NM'}(rl).data - s0{'AU_YHAT_NM'}(rl).data);
            else, for j = 1:numel(C(k-1).m), mm = C(k-1).m{j}; comp = comp + 100*Pv('au_l_hat_y')*C(k-1).b(j)*(s1{mm}(rl).data - s0{mm}(rl).data); end
            end
        end
    end
    [~, qm] = max(abs(S(1).u(1:40))); [~, qy] = min(S(1).y(1:40));
    p('\n=== %s ===\n', V(k).n);
    p('  eps_i: u@Q10 %+.4f | u peak %+.4f @Q%d | u@Q20 %+.4f | GDP trough %+.4f @Q%d | Okun %.3f | CPI y/y trough %+.4f\n', S(1).u(10), S(1).u(qm), qm, S(1).u(20), ...
      S(1).y(qy), qy, S(1).u(qm)/abs(S(1).y(qy)), min(S(1).cpi(4:40)));
    [~, gm] = max(abs(S(2).u(1:40))); [~, gy] = max(S(2).y(1:40));
    p('  eps_g: u peak %+.4f @Q%d | GDP peak %+.4f @Q%d | Okun %.3f\n', S(2).u(gm), gm, S(2).y(gy), gy, S(2).u(gm)/abs(S(2).y(gy)));
    dU = S(3).U(1:40); [pmax, hmax] = max(dU); [pmin, hmin] = min(dU); rat = NaN; if pmax > 0 && pmin < 0, rat = abs(pmin)/pmax; end
    [~, sy] = min(S(3).y(1:20));
    p('  eps_s: lobe first %+.4f @h%d, opposed %+.4f @h%d, ratio %.3f (R198a bar 0.50) | GDP trough %+.4f @Q%d\n', pmax, hmax, pmin, hmin, rat, S(3).y(sy), sy);
    p('  fidelity eps_i x100 (Q%s)\n', strjoin(arrayfun(@num2str, q, 'UniformOutput', false), ' Q'));
    p('    AU_L_HAT        '); p(' %+7.3f', lh(q)); p('\n    pe_l_hat        '); p(' %+7.4f', pe(q));
    p('\n    live a_y*Y_GAP  '); p(' %+7.3f', live(q)); p('\n    companion forcing'); p(' %+7.3f', comp(q)); p('\n');
end
M_.params = P0;
p('\nSP_DY1 REMINT: DONE\n');
end
