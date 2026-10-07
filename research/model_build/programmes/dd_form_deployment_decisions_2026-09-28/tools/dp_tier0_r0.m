% dp_tier0_r0 -- the Tier-0 instrument of the DP rows (WORKFLOW_DEPLOYMENT_DECISIONS.md §0): the class table's R0 COLUMN on the full
% backward model, re-solved under PARAMETER OVERRIDES, no build. Every class arm (shock_defs('class'), 12 arms), normalised exactly as
% class_table_probe.m normalises R0 (two-pass P66 on shock_index.csv targets; eps_tp / eps_eff_bar / eps_pQ_nm from the pin file / R93),
% every leg of shock_legs.m, the value read by the probe's own rule (a certified leg: the ph_un rule at the certified quarter; otherwise the
% argmax of |x| over the inner window W = 160). The impulse is RE-NORMALISED per case (as the battery's class table does).
%   env DP_CASES = 'label1|name=value,name=value;label2|...'   (label 'record' with no overrides is always run first)
%   env DP_OUT   = output text path (repo-relative)
%   env DP_ARMS  = optional comma list of arm keys to restrict (e.g. 'eps_i,eps_g')
%   env DP_MODEL = optional model name in auspac/model (default consumption_joint; DP5 uses a scratch joint with the host leg re-pointed)
% Output: one line per (case, arm, leg): value @quarter and Q200 level; a SIGN-CHANGE list against the record case.
% A Tier-0 number is a PREDICTION source, never a STOP (R129). CWD = repo root.
repo = pwd; root = fullfile(repo, 'auspac');
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0, 'DefaultFigureVisible', 'off');
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'model')); addpath(fullfile(root, 'probes'));
csvdir = fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv'); pinfile = fullfile(repo, 'dynare', 'pins', 'CURRENT_IRF_PINS.txt');
out = fullfile(repo, getenv('DP_OUT')); assert(~isempty(getenv('DP_OUT')), 'dp_tier0_r0: DP_OUT not set');
cs = strsplit(getenv('DP_CASES'), ';'); cs = cs(~cellfun(@isempty, cs));
CASES = {{'record', {}}};
for c = 1:numel(cs)
    p = strsplit(cs{c}, '|'); ov = {};
    if numel(p) > 1 && ~isempty(p{2})
        kv = strsplit(p{2}, ',');
        for i = 1:numel(kv), t = strsplit(kv{i}, '='); ov(end+1, :) = {strtrim(t{1}), str2double(t{2})}; end %#ok<AGROW>
    end
    CASES{end+1} = {p{1}, ov}; %#ok<AGROW>
end
armsel = getenv('DP_ARMS');
cd(fullfile(root, 'model')); global M_ options_ oo_ %#ok<GVMIS>
mdl = getenv('DP_MODEL'); if isempty(mdl), mdl = 'consumption_joint'; end
dynare(mdl, 'stochastic', 'nopreprocessoroutput', 'notime');
[~, sha] = system(['git hash-object ' mdl '.mod']);
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid)); rep = @(varargin) fprintf(fid, varargin{:});
rep(['dp_tier0_r0 | %s | model %s (' mdl ') | T 200, W 160 | class table R0 column rule, re-normalised per case\n'], ...
    char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), strtrim(sha));
P0 = M_.params; ip = @(n) find(strcmp(M_.param_names, n));
T = 200; W = 160; PHQ = 0.95; UNIT_BRIDGE = 100;
pintxt = fileread(pinfile);
tpq = regexp(pintxt, '--\s*([0-9.]+)pp cost-push eps_pQ_nm', 'tokens', 'once'); pp_target = str2double(tpq{1});
ttp = regexp(pintxt, '100bp term-prem eps_tp: i_10y\s+peak\s*\+([0-9.]+) %/q @Q1', 'tokens', 'once'); tp_target = str2double(ttp{1});
ARMS = shock_defs('class'); IX = readtable(fullfile(csvdir, 'shock_index.csv'), 'TextType', 'string');
RES = cell(numel(CASES), 1);
for c = 1:numel(CASES)
    M_.params = P0; ov = CASES{c}{2}; ovs = 'none';
    for i = 1:size(ov, 1)
        j = ip(ov{i, 1}); assert(~isempty(j), 'dp_tier0_r0: no parameter %s', ov{i, 1});
        M_.params(j) = ov{i, 2};
        if i == 1, ovs = ''; end
        ovs = [ovs sprintf('%s: %.6g -> %.6g  ', ov{i, 1}, P0(j), ov{i, 2})]; %#ok<AGROW>
    end
    rep('\n==== CASE %s | %s\n', CASES{c}{1}, ovs);
    [init, innov0, exon, last] = auspac_baseline(T); sim0 = simul_backward_model(init, T, innov0); rs = (last+1):(last+T);
    [LEGS, ~] = shock_legs(rs); LEGS(end+1, :) = {'i10y_ann_pp', '4*AU_I10Y_GAP', @(a,b) 4*(a.AU_I10Y_GAP(rs).data - b.AU_I10Y_GAP(rs).data)};
    R = struct();
    for k = 1:numel(ARMS)
        sh = ARMS(k); key = matlab.lang.makeValidName([sh.cert sh.arm]);
        if ~isempty(armsel) && ~any(strcmp(strsplit(armsel, ','), sh.cert)), continue, end
        C = []; note = '';
        try
            if strcmp(sh.cert, 'eps_tp'), imp = tp_target; s1 = shock_run_arm(sh, imp, innov0, exon, init, T, last);
            elseif strcmp(sh.cert, 'eps_eff_bar'), imp = 0.01; s1 = shock_run_arm(sh, imp, innov0, exon, init, T, last);
            elseif strcmp(sh.cert, 'eps_pQ_nm'), imp = pp_target/UNIT_BRIDGE; s1 = shock_run_arm(sh, imp, innov0, exon, init, T, last);
            else
                ixr = IX(strcmp(IX.shock, sh.cert), :); target = ixr.target_size;
                s1 = shock_run_arm(sh, 1.0, innov0, exon, init, T, last); b1 = shock_base_of(sh.base_kind, s1, sim0, rs, last);
                if abs(b1) < 1e-12, rep('  ARM %-16s structural-zero base, skipped\n', key); continue, end
                imp = target/b1; np = 1;
                while true
                    s1 = shock_run_arm(sh, imp, innov0, exon, init, T, last); b2 = shock_base_of(sh.base_kind, s1, sim0, rs, last); np = np + 1;
                    if abs(b2 - target)/abs(target) < 0.01 || np >= 4, break, end
                    imp = imp*target/b2;
                end
                C = readtable(fullfile(csvdir, [sh.cert '.csv'])); C = shock_cert_derived(C(C.regime == 0, :)); note = sprintf('%d pass', np);
            end
        catch e
            rep('  ARM %-16s FAILED TO SOLVE: %s\n', key, e.message); R.(key) = 'FAIL'; continue
        end
        if ~all(isfinite(s1.AU_YER(rs).data)), rep('  ARM %-16s NON-FINITE\n', key); R.(key) = 'FAIL'; continue, end
        rep('  ARM %-16s kind=%-5s impulse=%.8g %s\n', key, sh.kind, imp, note); A = struct();
        for j = 1:size(LEGS, 1)
            if isempty(LEGS{j, 3}), continue, end
            x = LEGS{j, 3}(s1, sim0); ln = LEGS{j, 1};
            if ~isempty(C) && ismember(ln, C.Properties.VariableNames)
                cv = C.(ln); [~, cq] = max(abs(cv));
                if cq >= PHQ*height(C), v = x(end); q = T; else, [~, q] = max(abs(x)); v = x(q); end
            else
                [~, q] = max(abs(x(1:W))); v = x(q);
            end
            A.(ln) = [v q x(end)];
            rep('    %-32s %+10.4f @Q%-4d  Q200 %+10.4f\n', ln, v, q, x(end));
        end
        R.(key) = A;
    end
    RES{c} = R;
end
rep('\n==== SIGN CHANGES against the record case (value at the rule quarter; |v| < 1e-3 on both sides ignored)\n');
for c = 2:numel(CASES)
    n = 0; R0 = RES{1}; R1 = RES{c}; ks = fieldnames(R0);
    for i = 1:numel(ks)
        if ~isstruct(R0.(ks{i})), continue, end
        if ~isfield(R1, ks{i}) || ~isstruct(R1.(ks{i})), rep('  %s %s: ARM FAILED\n', CASES{c}{1}, ks{i}); n = n + 1; continue, end
        ls = fieldnames(R0.(ks{i}));
        for j = 1:numel(ls)
            a = R0.(ks{i}).(ls{j}); b = R1.(ks{i}).(ls{j});
            if sign(a(1)) ~= sign(b(1)) && max(abs([a(1) b(1)])) >= 1e-3
                rep('  %-14s %-16s %-32s %+9.4f @Q%-3d -> %+9.4f @Q%-3d\n', CASES{c}{1}, ks{i}, ls{j}, a(1), a(2), b(1), b(2)); n = n + 1;
            end
        end
    end
    rep('  %s: %d sign change(s)\n', CASES{c}{1}, n);
end
fprintf('dp_tier0_r0 -> %s\n', out);
