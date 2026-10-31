function bc2u_t0(out)
% bc2u_t0 -- row BC2.U TIER 0 BEFORE any build, no model change (live R0, dbase). Measures what the DP2c/IR8.2/SP.H2aR5 class would hide:
% (A) the anchor z at launch against its mean and the law's implied centre; (B) the no-shock R0 path of log uc and the real rent level
% (a level term's drift on the projection is a permanent anchor shift); (C) per shock, the deviation of the real rent level and log uc at
% Q20/40/100/200 (the rent law is an integrator: a permanent real-rent level effect would become a permanent house-price level effect);
% (D) the candidate law on the model's own objects. Token 'BC2U T0: DONE'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config;
global M_ options_ %#ok<GVMIS,NUSED>
R = '/Users/davidstephan/Documents/AUSPAC/auspac'; addpath(R); addpath(fullfile(R,'parity')); addpath(fullfile(R,'probes'));
fid = fopen(out, 'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
cd(fullfile(R,'model')); [~, sha] = system('git hash-object consumption_joint.mod');
p('BC2U T0 (R0 + data, no model change) | consumption_joint.mod %s | %s\n', strtrim(sha), char(datetime('now','Format','yyyy-MM-dd HH:mm')));
db = dseries(fullfile(R,'data','dbase_updated.mat')); dh = 0.00718;
N = numel(db.AU_PQ.data); d1 = db.dates(1);
T = auspac_cut(readtable(fullfile(R,'..','data','house_price_q.csv')), 'house_price_q.csv');
hq = year(datetime(T.date))*4 + floor((month(datetime(T.date))-1)/3); hv = log(T.ph_spliced(:));
tk = sscanf(char(d1), '%dQ%d'); t0 = tk(1)*4 + tk(2) - 1; pa = nan(N,1);
for t = 1:N, j = find(hq == t0 + t - 1, 1); if ~isempty(j), pa(t) = hv(j); end, end
lpq = log(db.AU_PQ.data); ph = pa - lpq;
rent = db.AU_PI_AU_RENT.data; f = find(isfinite(rent),1); lr = nan(N,1); lr(f) = 0; for t = f+1:N, lr(t) = lr(t-1) + rent(t)/100; end
rl = lr - lpq; ix = (1:N)'; ok = isfinite(rl); bR = [ones(sum(ok),1) ix(ok)] \ rl(ok); g = 4*bR(2);
ucf = @(ilh, pib) 4*(ilh - pib)/100 + 4*dh - g;
luc = log(ucf(db.AU_I_LH.data, db.AU_PIBAR.data)); z = ph - rl + luc;
lz = find(isfinite(z), 1, 'last');
p('\n(A) launch %s: z %+.3f | 1995-2026 mean %+.3f sd %.3f | last 8q mean %+.3f | ph drift %.3f %%/q, real rent drift %.3f %%/q | uc %.2f %% | mortgage %.2f %%, PIBAR %.2f %%\n', ...
  char(d1 + lz - 1), z(lz), mean(z(isfinite(z)&ix>=8)), std(z(isfinite(z)&ix>=8)), mean(z(lz-7:lz)), 100*([ones(sum(isfinite(ph)),1) ix(isfinite(ph))]\ph(isfinite(ph)))'*[0;1], 100*bR(2), ...
  100*exp(luc(lz)), 4*db.AU_I_LH.data(lz), 4*db.AU_PIBAR.data(lz));
alld = d1:(d1+N-1); yq = string(alld.strings); yq = yq(:); for s = ["1996Q1","2001Q1","2006Q1","2011Q1","2016Q1","2021Q1","2024Q1","2026Q2"]
    k = find(yq == s, 1); if ~isempty(k), p('    %s: z %+.3f  ph %+.3f  rent %+.3f  log uc %+.3f (uc %.2f %%)\n', s, z(k), ph(k), rl(k), luc(k), 100*exp(luc(k))); end
end
% (B)(C) live R0
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
TT = 200; [initB, innov0B, exonB, lastB] = auspac_baseline(TT); rs = (lastB+1):(lastB+TT);
s0 = auspac_simul_bw(initB, TT, innov0B); g0 = @(v) s0{v}(rs).data; q = [1 2 4 8 12 20 40 60 100 150 200];
pq0 = log(initB.AU_PQ(lastB).data); rc = @(s) cumsum(s{'AU_PI_AU_RENT'}(rs).data)/100 - (log(s{'AU_PQ'}(rs).data) - pq0);
lucs = @(s) log(ucf(s{'AU_I_LH'}(rs).data, s{'AU_PIBAR'}(rs).data));
rr0 = rc(s0); lu0 = lucs(s0);
p('\n(B) no-shock R0 path (live):\n%-26s %s\n', 'quarter', sprintf(' %8d', q));
rows = {'mortgage % pa', 4*g0('AU_I_LH'); 'PIBAR % pa', 4*g0('AU_PIBAR'); 'uc %', 100*exp(lu0); 'log uc chg since launch', lu0 - luc(lz); 'real rent chg %', 100*rr0; ...
        'rent infl - CPI infl %/q', g0('AU_PI_AU_RENT') - g0('AU_PI_AU'); 'PH_GAP % (live)', 100*g0('AU_PH_GAP'); 'DLN_PH %/q (live)', 100*g0('AU_DLN_PH')};
for i = 1:size(rows,1), p('%-26s %s\n', rows{i,1}, sprintf(' %+8.3f', rows{i,2}(q))); end
p('anchor change since launch (real rent - log uc) %%: %s\n', sprintf(' %+8.3f', 100*(rr0(q) - (lu0(q) - luc(lz)))));
ARMS = {'eps_i +100bp', {'res_AU_I_GAP','res_bs_i_gap'}, 0.25; 'eps_g +1% GDP', {'res_AU_G'}, 0.043804861; 'eps_s 10% appr', {'res_AU_S_GAP','res_bs_s_gap'}, -9.9058254};
exn = exonB; for k = {'res_AU_PI_AU_RENT','res_AU_PI_Q_DW','res_AU_DLN_PH','res_AU_WAGE','res_AU_PIW','res_AU_P_FUEL_USD_L'}, if any(strcmp(exn,k{1})), p('exo present: %s\n', k{1}); end, end
p('\n(C) deviations from the no-shock path:\n%-30s %s\n', 'quarter', sprintf(' %8d', q));
for a = 1:size(ARMS,1)
    X = innov0B.data; for e = ARMS{a,2}, j = find(strcmp(exonB,e{1}),1); X(1,j) = X(1,j) + ARMS{a,3}; end
    s1 = auspac_simul_bw(initB, TT, dseries(X, lastB+1, exonB));
    p('%s\n', ARMS{a,1});
    p('  %-28s %s\n', 'real rent level %', '');
    tmp = rc(s1)-rr0; p('    (real rent, q values) %s\n', sprintf(' %+8.3f', 100*tmp(q)));
    tmp = lucs(s1)-lu0; p('  log uc %%              %s\n', sprintf(' %+8.3f', 100*tmp(q)));
    tmp = s1{'AU_PH_GAP'}(rs).data - g0('AU_PH_GAP'); p('  PH_GAP %% (live)        %s\n', sprintf(' %+8.3f', 100*tmp(q)));
end
% (D) the law on model objects
cd(fullfile(R,'blocks'));
names = {'AU_BS_PI_GAP','X_AU_PIWEDGE_L','AU_TAU_STAMP_GAP','AU_HD_GAP','AU_DLN_PH'}; for i = 1:numel(names), p('dbase has %s: %d\n', names{i}, ismember(names{i}, db.name)); end
rrx = (db.AU_I_GAP.data - db.AU_PI_GAP.data)/100; lab = 'rr = (I_GAP - PI_GAP)/100';
if all(ismember({'AU_BS_PI_GAP','X_AU_PIWEDGE_L'}, db.name)), w = db.X_AU_PIWEDGE_L.data; w(~isfinite(w)) = 0; rrx = (db.AU_I_GAP.data - db.AU_BS_PI_GAP.data - w)/100; lab = 'rr = (I_GAP - BS_PI_GAP - WEDGE)/100 (the live law''s object)'; end
th = 2; zs = z + th*db.AU_TAU_STAMP_GAP.data; dl = db.AU_DLN_PH.data; hd = db.AU_HD_GAP.data;
K = (find(yq == "1995Q1", 1):lz)'; yr = str2double(extractBefore(yq(K),'Q')); 
p('\n(D) candidate law, %s, n %d; anchor z + %g*stamp (live theta_stamp), NW(4) t\n', lab, numel(K), th);
for nl = [1 3]
  for sp = 1:2
    m = true(numel(K),1); if sp == 2, m = ~(yr == 2020 | yr == 2021); end
    X = ones(numel(K),1); for l = 1:nl, X = [X dl(K-l)]; end %#ok<AGROW>
    X = [X rrx(K-1) hd(K-1) zs(K-1)]; Y = dl(K); kk = m & all(isfinite([X Y]),2); Yk = Y(kk); Xk = X(kk,:);
    b = Xk\Yk; r = Yk-Xk*b; Q = inv(Xk'*Xk); n = numel(Yk); ke = size(Xk,2);
    S = (Xk.*r)'*(Xk.*r); for l = 1:4, w_ = 1-l/5; G = (Xk(l+1:end,:).*r(l+1:end))'*(Xk(1:end-l,:).*r(1:end-l)); S = S + w_*(G+G'); end
    tn = b./sqrt(diag(Q*S*Q*n/(n-ke)));
    rho = b(2:nl+1); lam = b(nl+4); a = zeros(1,nl+1); a(1) = 1+rho(1)+lam; for l = 2:nl, a(l) = rho(l)-rho(l-1); end; a(nl+1) = -rho(nl);
    rt = roots([1 -a]);
    p('  %d lag(s) %-10s c %+.5f | rho %s (t %s) | rr %+.4f (t %.2f) | HD %+.4f (t %.2f) | z %+.4f (t %.2f) | centre z* %+.3f | BIC %.2f | SSR %.5f\n', nl, char(string(ternary(sp==1,'full','exCV'))), b(1), mat2str(rho',3), mat2str(tn(2:nl+1)',2), b(nl+2), tn(nl+2), b(nl+3), tn(nl+3), lam, tn(nl+4), -b(1)/lam, n*log(r'*r/n)+ke*log(n), r'*r);
    p('      roots of log P: %s | moduli %s\n', mat2str(rt.',3), mat2str(abs(rt).',3));
  end
end
p('\nBC2U T0: DONE\n');
end
function o = ternary(c,a,b), if c, o = a; else, o = b; end, end
