% d1_gap_read -- RDP review 2026-12-02, decision D1 (comments 26, 14). READ ONLY, NOT SCOREABLE.
% Question: the market VA price host loads au_pq_ygap_sr = 0.09/au_w_qn_nm on AU_YHAT_NM_DEM (the market gap weighted by its 0.583 share), i.e. 0.09 on the
% UNWEIGHTED market gap. FR-BDF's 0.09 is on the WHOLE-ECONOMY gap. Which of the two model objects moves with AU_Y_GAP on the shocks that load the term?
%   (a) AU_YHAT_NM_DEM/au_w_qn_nm (the unweighted market gap) ~ AU_Y_GAP  -> the record's division is like for like
%   (b) AU_YHAT_NM_DEM (the contribution)                         ~ AU_Y_GAP  -> 0.09 undivided is like for like
% Statistic: the least-squares slope of each object on AU_Y_GAP over Q1..Q40 of the deviation path, and the ratio at AU_Y_GAP's extremum.
% CWD = auspac/model of the Tier D workspace (live joint copied in first). ENV: D1_OUT (report path), D1_MCE (1 = also MCE, T = 100).
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'd1_gap_read: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
out = getenv('D1_OUT'); assert(~isempty(out), 'd1_gap_read: D1_OUT required');
impf = fullfile(root, 'probes', 'class_table_report.txt'); txt = fileread(impf);
CERTS = {'eps_i', 'eps_g', 'eps_c', 'eps_tot_perm', 'eps_wdr'};
SD = shock_defs('class'); A = struct('cert', {}, 'exo', {}, 'imp', {}, 'kind', {}, 'decay', {});
for k = 1:numel(CERTS)
    t = regexp(txt, ['(?m)^ARM ' CERTS{k} '\s+\S*\s*kind=(\w+)\s+exo=\{([^}]*)\} impulse=(\S+)'], 'tokens', 'once');
    if isempty(t), t = regexp(txt, ['(?m)^ARM ' CERTS{k} '\s+kind=(\w+)\s+exo=\{([^}]*)\} impulse=(\S+)'], 'tokens', 'once'); end
    if isempty(t), fprintf('d1_gap_read: no ARM line for %s, skipped\n', CERTS{k}); continue, end
    j = find(strcmp({SD.cert}, CERTS{k}), 1); dc = NaN; if ~isempty(j), dc = SD(j).decay; end
    A(end+1) = struct('cert', CERTS{k}, 'exo', {strtrim(strsplit(t{2}, ','))}, 'imp', str2double(t{3}), 'kind', t{1}, 'decay', dc); %#ok<SAGROW>
end
shape = @(a, T) local_shape(a, T);
f = fopen(out, 'w'); fprintf(f, 'D1 GAP READ (RDP review 2026-12-02) | joint %s\n', fileread_hash(fullfile(pwd, 'consumption_joint.mod')));
fprintf(f, 'slope = LS slope of the object on AU_Y_GAP over Q1..Q40; ratio = object / AU_Y_GAP at AU_Y_GAP''s extremum (Q1..Q40)\n');
fprintf(f, '%-4s %-13s %8s %5s | %10s %10s | %10s %10s | %10s\n', 'reg', 'shock', 'ygap_ext', 'q', 'slope_unw', 'ratio_unw', 'slope_con', 'ratio_con', 'pq_loading');
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
w = M_.params(strcmp(M_.param_names, 'au_w_qn_nm')); b = M_.params(strcmp(M_.param_names, 'au_pq_ygap_sr'));
fprintf(f, 'au_w_qn_nm %.6f | au_pq_ygap_sr %.7f (= %.4f / w)\n', w, b, b*w);
RT = 200; evalc('[init, innov0, exon, last] = auspac_baseline(RT);'); rs = (last+1):(last+RT); s0 = auspac_simul_bw(init, RT, innov0, [2 9 0]);
for k = 1:numel(A)
    ix = find(ismember(exon, A(k).exo)); X1 = innov0.data; X1(:, ix) = X1(:, ix) + A(k).imp * shape(A(k), size(X1, 1));
    s1 = auspac_simul_bw(init, RT, dseries(X1, last+1, exon), [2 9 0]);
    yg = s1.AU_Y_GAP(rs).data - s0.AU_Y_GAP(rs).data; dm = s1.AU_YHAT_NM_DEM(rs).data - s0.AU_YHAT_NM_DEM(rs).data;
    local_row(f, 'R0', A(k).cert, yg, dm, w, b);
end
if strcmp(getenv('D1_MCE'), '1')
    MT = 100; S0 = pf_exhibit_setup(MT); mlP = S0.mlP;
    iy = find(strcmp(M_.endo_names, 'AU_Y_GAP')); idm = find(strcmp(M_.endo_names, 'AU_YHAT_NM_DEM'));
    b0 = S0.fullb; b0.guess = S0.ooT0.endo_simul; [oo0, d0] = pf_solve_auspac(MT, S0.a, b0); assert(d0.ok, 'd1_gap_read: MCE no-shock path failed');
    for k = 1:numel(A)
        a = S0.a; a.ishk = find(ismember(S0.xnames, A(k).exo)); if numel(a.ishk) ~= numel(A(k).exo), continue, end
        a.shock = A(k).imp; a.shape = shape(A(k), MT); b1 = S0.fullb; b1.shock = true; b1.guess = oo0.endo_simul;
        [oo1, d1] = pf_solve_auspac(MT, a, b1); if ~(d1.ok && d1.relres < 1e-10), fprintf(f, 'MCE  %-13s REFUSED\n', A(k).cert); continue, end
        yg = oo1.endo_simul(iy, mlP+(1:MT))' - oo0.endo_simul(iy, mlP+(1:MT))'; dm = oo1.endo_simul(idm, mlP+(1:MT))' - oo0.endo_simul(idm, mlP+(1:MT))';
        local_row(f, 'MCE', A(k).cert, yg, dm, w, b);
    end
end
fclose(f); fprintf('D1 GAP READ: DONE (%s)\n', out);

function local_row(f, reg, cert, yg, dm, w, b)
n = 40; y = yg(1:n); u = dm(1:n)/w; c = dm(1:n);
[~, q] = max(abs(y)); su = (y'*u)/(y'*y); sc = (y'*c)/(y'*y);
fprintf(f, '%-4s %-13s %+8.4f %5d | %10.4f %10.4f | %10.4f %10.4f | %10.4f\n', reg, cert, 100*y(q), q, su, u(q)/y(q), sc, c(q)/y(q), b*sc);
g = [1 2 4 6 8 10 12 16 20 30 40];
fprintf(f, '     path %%: Q    '); fprintf(f, '%8d', g); fprintf(f, '\n');
fprintf(f, '     AU_Y_GAP     '); fprintf(f, '%+8.4f', 100*y(g)); fprintf(f, '\n');
fprintf(f, '     DEM/w (unw)  '); fprintf(f, '%+8.4f', 100*u(g)); fprintf(f, '\n');
fprintf(f, '     DEM (contr)  '); fprintf(f, '%+8.4f', 100*c(g)); fprintf(f, '\n');
end
function s = local_shape(a, T)
switch a.kind
    case 'res',   s = [1; zeros(T-1, 1)];
    case 'level', s = ones(T, 1);
    case 'decay', s = a.decay .^ (0:T-1)';
    otherwise, error('d1_gap_read: unknown kind %s', a.kind);
end
end
function h = fileread_hash(p)
[~, h] = system(sprintf('git hash-object "%s" | cut -c1-12', p)); h = strtrim(h);
end
