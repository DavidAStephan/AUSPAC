% a3_reads -- programme A3, the three reads the principal asked for on the A3F4 record (2026-11-19). A READ: it changes nothing.
% The full PATHS (no-shock level and shock-minus-no-shock deviation, every quarter) of named model variables on named CLASS arms, in R0 and
% optionally MCE, for one or more parameter VARIANTS, written as a long CSV for tools/a3/a3_reads.py to decompose. The arms are built exactly
% as auspac/probes/dev_panel.m builds them (the record report's ARM lines and normalised impulses, shock_defs('class') kinds and decays, the
% pin file's cost-push and term-premium sizes); R0 goes through the production wrapper auspac_simul_bw with [2 9 0] (ROW SB), MCE through
% pf_exhibit_setup / pf_solve_auspac with the no-shock path first and the shocked path seeded from it (dev_panel's route: no 2T ramp, no
% fallbacks). Run in the DEV WORKSPACE on a copy of the live tree, CWD = auspac/model, CALLED BY NAME:
%   cd ~/AUSPAC_devws/auspac/model; RD_OUT=... RD_IMPULSES=<record class_table_report.txt> RD_CERTS=... RD_VARS=... $AUSPAC_MATLAB -batch \
%      "addpath('<dynare>'); dynare_config; addpath('<abs path to tools/a3>'); addpath('../probes'); a3_reads"        Token: 'A3 READS: DONE'
% ENV
%   RD_OUT       csv path (required): regime,variant,cert,arm,var,q,base,dev
%   RD_IMPULSES  the record class_table_report.txt (required)
%   RD_CERTS     comma list of class shocks; 'cert/arm' picks one arm of a shock with several (eps_pop_bar/B)
%   RD_VARS      comma list of endogenous names; a name the regime's model does not carry is written once as NOT-IN-MODEL
%   RD_SETS      'label[:name=value,name=value];...'  parameter variants, default 'base'. R0: set before the baseline is launched. MCE: set
%                after the setup (mce_supply_diag's idiom); each variant has its OWN no-shock path. Parameters are put back after each variant.
%   RD_REGIMES   R0 (default) | R0,MCE | MCE      RD_RT (R0 horizon, 200)      RD_MT (MCE horizon, 100)
%   RD_ALLQ      optional quarter list: EVERY endogenous' deviation at those quarters, to <RD_OUT minus .csv>_all.csv (R0 only)
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'a3_reads: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
out = getenv('RD_OUT'); impf = getenv('RD_IMPULSES'); assert(~isempty(out) && isfile(impf), 'a3_reads: RD_OUT and an existing RD_IMPULSES are required');
regs = getenv('RD_REGIMES'); if isempty(regs), regs = 'R0'; end; REGS = strsplit(regs, ',');
RT = str2double(getenv('RD_RT')); if ~isfinite(RT), RT = 200; end
MT = str2double(getenv('RD_MT')); if ~isfinite(MT), MT = 100; end
VARS = strtrim(strsplit(getenv('RD_VARS'), ',')); assert(~isempty(VARS{1}), 'a3_reads: RD_VARS is required');
ALLQ = str2num(getenv('RD_ALLQ')); %#ok<ST2NM>
sets = getenv('RD_SETS'); if isempty(sets), sets = 'base'; end
V = struct('lab', {}, 'nm', {}, 'val', {});
for s = strsplit(sets, ';')
    f2 = strsplit(strtrim(s{1}), ':'); nm = {}; val = [];
    if numel(f2) > 1 && ~isempty(strtrim(f2{2}))
        for kv = strsplit(f2{2}, ','), p = strsplit(kv{1}, '='); nm{end+1} = strtrim(p{1}); val(end+1) = str2double(p{2}); end %#ok<SAGROW>
        assert(all(isfinite(val)), 'a3_reads: a variant value did not parse in %s', s{1});
    end
    V(end+1) = struct('lab', f2{1}, 'nm', {nm}, 'val', val); %#ok<SAGROW>
end
certsel = strsplit(getenv('RD_CERTS'), ','); assert(~isempty(certsel{1}), 'a3_reads: RD_CERTS is required'); t00 = tic;
% ---- the arms, as dev_panel.m builds them
txt = fileread(impf); tok = regexp(txt, '(?m)^ARM (eps_\w+)\s+(\S*)\s*kind=(\w+)\s+exo=\{([^}]*)\} impulse=(\S+)', 'tokens');
assert(~isempty(tok), 'a3_reads: no ARM lines in %s', impf);
SD = shock_defs('class'); A = struct('cert', {}, 'arm', {}, 'kind', {}, 'exo', {}, 'imp', {}, 'decay', {});
want = @(c, a) any(strcmp(certsel, c)) || any(strcmp(certsel, [c '/' a]));
for k = 1:numel(tok)
    t = tok{k}; arm = t{2}; if startsWith(arm, 'kind='), arm = ''; end
    if ~want(t{1}, arm), continue, end
    j = find(strcmp({SD.cert}, t{1}) & strcmp({SD.arm}, arm), 1); dc = NaN; if ~isempty(j), dc = SD(j).decay; end
    A(end+1) = struct('cert', t{1}, 'arm', arm, 'kind', t{3}, 'exo', {strtrim(strsplit(t{4}, ','))}, 'imp', str2double(t{5}), 'decay', dc); %#ok<SAGROW>
end
pintxt = fileread(fullfile(root, 'ported', 'CURRENT_IRF_PINS.txt'));
tpq = regexp(pintxt, '--\s*([0-9.]+)pp cost-push eps_pQ_nm', 'tokens', 'once'); ttp = regexp(pintxt, '100bp term-prem eps_tp: i_10y\s+peak\s*\+([0-9.]+) %/q @Q1', 'tokens', 'once');
assert(~isempty(tpq) && ~isempty(ttp), 'a3_reads: the cost-push / term-premium sizes did not parse from the pin file');
X3 = {'eps_tp', str2double(ttp{1}); 'eps_pQ_nm', str2double(tpq{1})/100; 'eps_eff_bar', 0.01};
for k = 1:size(X3, 1)
    if any(strcmp({A.cert}, X3{k, 1})) || ~any(strcmp(certsel, X3{k, 1})), continue, end
    j = find(strcmp({SD.cert}, X3{k, 1}), 1); assert(~isempty(j), 'a3_reads: %s is not in shock_defs(''class'')', X3{k, 1});
    A(end+1) = struct('cert', SD(j).cert, 'arm', SD(j).arm, 'kind', SD(j).kind, 'exo', {SD(j).exo}, 'imp', X3{k, 2}, 'decay', SD(j).decay); %#ok<SAGROW>
end
assert(~isempty(A), 'a3_reads: RD_CERTS matched no arm');
f = fopen(out, 'w'); assert(f > 0, 'a3_reads: cannot open %s', out); fprintf(f, 'regime,variant,cert,arm,var,q,base,dev\n');
fa = -1; if ~isempty(ALLQ), fa = fopen([out(1:end-4) '_all.csv'], 'w'); fprintf(fa, 'regime,variant,cert,arm,var,q,base,dev\n'); end
[~, sha] = system('git hash-object consumption_joint.mod');
fprintf('a3_reads | %s | joint %s | regimes %s | R0 T %d | MCE T %d | %d arm(s), %d variant(s)\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), strtrim(sha), regs, RT, MT, numel(A), numel(V));
for k = 1:numel(A), fprintf('  ARM %s %s kind=%s exo={%s} impulse=%.9g\n', A(k).cert, A(k).arm, A(k).kind, strjoin(A(k).exo, ','), A(k).imp); end
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
if any(strcmp(REGS, 'R0'))
    P0 = M_.params; en = M_.endo_names;
    for v = 1:numel(V)
        M_.params = P0; local_set(V(v), 'R0');
        evalc('[init, innov0, exon, last] = auspac_baseline(RT);'); rs = (last+1):(last+RT); s0 = auspac_simul_bw(init, RT, innov0, [2 9 0]);
        for k = 1:numel(A)
            ix = find(ismember(exon, A(k).exo)); assert(numel(ix) == numel(A(k).exo), 'a3_reads: %s names a missing exogenous', A(k).cert);
            X1 = innov0.data; X1(:, ix) = X1(:, ix) + A(k).imp * local_shape(A(k), size(X1, 1));
            s1 = auspac_simul_bw(init, RT, dseries(X1, last+1, exon), [2 9 0]);
            for j = 1:numel(VARS)
                if ~any(strcmp(en, VARS{j})), fprintf(f, 'R0,%s,%s,%s,%s,0,NaN,NOT-IN-MODEL\n', V(v).lab, A(k).cert, A(k).arm, VARS{j}); continue, end
                b = s0{VARS{j}}(rs).data; d = s1{VARS{j}}(rs).data - b;
                fprintf(f, ['R0,' V(v).lab ',' A(k).cert ',' A(k).arm ',' VARS{j} ',%d,%.12g,%.12g\n'], [1:RT; b'; d']);
            end
            if fa > 0
                for j = 1:numel(en)
                    if startsWith(en{j}, 'AUX_'), continue, end
                    b = s0{en{j}}(rs).data; d = s1{en{j}}(rs).data - b; qq = ALLQ(ALLQ <= RT);
                    fprintf(fa, ['R0,' V(v).lab ',' A(k).cert ',' A(k).arm ',' en{j} ',%d,%.12g,%.12g\n'], [qq; b(qq)'; d(qq)']);
                end
            end
        end
        fprintf('a3_reads R0 variant %s: %d arm(s), %.0f s cumulative\n', V(v).lab, numel(A), toc(t00));
    end
    M_.params = P0;
end
if any(strcmp(REGS, 'MCE'))
    S0 = pf_exhibit_setup(MT); mlP = S0.mlP; en = M_.endo_names; P0 = M_.params;
    for v = 1:numel(V)
        M_.params = P0; local_set(V(v), 'MCE');
        b0 = S0.fullb; b0.guess = S0.ooT0.endo_simul; [oo0, d0] = pf_solve_auspac(MT, S0.a, b0);
        assert(d0.ok && d0.relres < 1e-10, 'a3_reads: the MCE no-shock path did not converge (variant %s, relres %.2e)', V(v).lab, d0.relres);
        for k = 1:numel(A)
            a = S0.a; a.ishk = find(ismember(S0.xnames, A(k).exo));
            if numel(a.ishk) ~= numel(A(k).exo) || ~all(S0.a.x2p(a.ishk) > 0), fprintf(f, 'MCE,%s,%s,%s,,0,NaN,EXO-NOT-MAPPED\n', V(v).lab, A(k).cert, A(k).arm); continue, end
            a.shock = A(k).imp; a.shape = local_shape(A(k), MT);
            b1 = S0.fullb; b1.shock = true; b1.guess = oo0.endo_simul; [oo1, d1] = pf_solve_auspac(MT, a, b1);
            if ~(d1.ok && isfinite(d1.relres) && d1.relres < 1e-10), fprintf(f, 'MCE,%s,%s,%s,,0,NaN,REFUSED relres %.1e\n', V(v).lab, A(k).cert, A(k).arm, d1.relres); continue, end
            for j = 1:numel(VARS)
                i = find(strcmp(en, VARS{j}));
                if numel(i) ~= 1, fprintf(f, 'MCE,%s,%s,%s,%s,0,NaN,NOT-IN-MODEL\n', V(v).lab, A(k).cert, A(k).arm, VARS{j}); continue, end
                b = oo0.endo_simul(i, mlP+(1:MT)); d = oo1.endo_simul(i, mlP+(1:MT)) - b;
                fprintf(f, ['MCE,' V(v).lab ',' A(k).cert ',' A(k).arm ',' VARS{j} ',%d,%.12g,%.12g\n'], [1:MT; b; d]);
            end
        end
        fprintf('a3_reads MCE variant %s: T = %d, %.0f s cumulative\n', V(v).lab, MT, toc(t00));
    end
    M_.params = P0;
end
fclose(f); if fa > 0, fclose(fa); end
fprintf('A3 READS: DONE (%s; %.0f s)\n', out, toc(t00));

function local_set(v, reg)
global M_ %#ok<GVMIS>
for i = 1:numel(v.nm)
    ip = find(strcmp(M_.param_names, v.nm{i}), 1); assert(~isempty(ip), 'a3_reads: %s is not a compiled %s parameter', v.nm{i}, reg);
    fprintf('  %s variant %s: SET %s : %.10g -> %.10g\n', reg, v.lab, v.nm{i}, M_.params(ip), v.val(i)); M_.params(ip) = v.val(i);
end
end
function s = local_shape(a, T)
switch a.kind
    case 'res',   s = [1; zeros(T-1, 1)];
    case 'level', s = ones(T, 1);
    case 'decay', s = a.decay .^ (0:T-1)';
    otherwise, error('a3_reads: unknown kind %s', a.kind);
end
end
