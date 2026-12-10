function fu_p3_probe()
% fu_p3_probe -- FOLLOW-UPS PART 3 (programme RW, 2026-12-08): the two candidate fixes for the first-quarter unemployment fall, MEASURED, NOT LANDED.
% Runs in the Tier D workspace (FU_WS, default ~/AUSPAC_devws) whose joint is asserted byte-identical to the live record (FU_LIVE_JOINT) and whose
% auspac/parity/auspac_baseline.m carries candidate (B) (fu_patch_baseline_ugap.py; asserted: the file contains AUSPAC_REBASE_UGAP).
%   V0   the record's baseline (AUSPAC_REBASE_UGAP=0: the candidate block skipped, so the function is the live one)
%   VB   candidate (B): res_AU_U_GAP carried at its launch value x rho^h, rho its own OLS AR(1) on the inverted history up to the launch
%   VBx / VB10  (B) with rho 0.9320 / 0.8240 (the ex-2020-21 and 2010-on OLS of p2_ugap_wedge.py; sensitivity only)
%   VA1  candidate (A): au_phi_lfp 1 with au_alpha_lfp_u -0.075 (phi*alpha kept at the record's -0.075, so the participation loop gain is unchanged),
%        set IN MEMORY on the compiled record; the baseline is rebuilt, so the history residuals are re-inverted at those values
%   VA0  diagnostic: au_phi_lfp 1 alone (alpha -0.15): the loop gain doubles
% Sections: 1 baseline paths (T = 200); 2 a T = 800 no-shock pass (the balanced path at Q400..Q800); 3 the first-quarter change at the eight launches
% of Run A (AUSPAC_LAUNCH); 4 the R0 class panel (every class arm, the record report's impulses, as dev_panel.m) on each baseline: max |difference|
% of every leg's path over Q1..Q160 against V0. Writes FU_OUT, FU_OUT_CSV. Token: FU P3: DONE.
global M_ options_ oo_ %#ok<GVMIS,NUSED>
ws = getenv('FU_WS'); if isempty(ws), ws = fullfile(getenv('HOME'), 'AUSPAC_devws'); end
root = fullfile(ws, 'auspac');
out = getenv('FU_OUT'); outc = getenv('FU_OUT_CSV'); live = getenv('FU_LIVE_JOINT'); impf = getenv('FU_IMPULSES');
assert(~isempty(out) && ~isempty(outc) && isfile(live) && isfile(impf), 'FU_OUT / FU_OUT_CSV / FU_LIVE_JOINT / FU_IMPULSES not set');
assert(strcmp(fileread(live), fileread(fullfile(root, 'model', 'consumption_joint.mod'))), 'the workspace joint is NOT the live record');
assert(contains(fileread(fullfile(root, 'parity', 'auspac_baseline.m')), 'AUSPAC_REBASE_UGAP'), 'the workspace baseline does not carry candidate (B)');
fp = fopen(out, 'w'); c0 = onCleanup(@() fclose(fp));
say = @(varargin) fprintf_both(fp, varargin{:});
LAUNCHES = {'2023Q2','2024Q2','2024Q4','2025Q2','2025Q3','2025Q4','2026Q1','2026Q2'};
try
    addpath(root); addpath(auspac_paths('dynare')); dynare_config; set(0, 'DefaultFigureVisible', 'off');
    addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'gates')); addpath(fullfile(root, 'model'));
    cd(fullfile(root, 'model'));
    say('# FU P3 probe: workspace %s, joint byte-identical to %s, baseline carries candidate (B)\n', ws, live);
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
    options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
    p0 = M_.params; pix = @(n) find(strcmp(M_.param_names, n)); P = @(n) M_.params(pix(n));
    phi0 = P('au_phi_lfp'); al0 = P('au_alpha_lfp_u');
    say('record: au_phi_lfp %g, au_alpha_lfp_u %g, au_rho_lfp %g (loop gain phi*alpha/(1-rho) = %+.4f)\n', phi0, al0, P('au_rho_lfp'), phi0*al0/(1-P('au_rho_lfp')));
    V = struct('tag', {'V0','VB','VBx','VB10','VA1','VA0'}, ...
               'ugap', {'0', '', '', '', '0', '0'}, 'rho', {'', '', '0.9320', '0.8240', '', ''}, ...
               'phi', {phi0, phi0, phi0, phi0, 1, 1}, 'alpha', {al0, al0, al0, al0, -0.075, al0});
    setenv('AUSPAC_LAUNCH', ''); setenv('AUSPAC_REBASE_NTGT_DECAY', '');
    % ---------------------------------------------------------------- 1. baseline paths, T = 200
    T = 200; BL = struct();
    for k = 1:numel(V)
        [bi, bn, be, bl, bs] = run_base(V(k), T, p0, pix);
        BL.(V(k).tag) = struct('init', bi, 'innov', bn, 'exon', {be}, 'last', bl, 'sim', bs);
    end
    M_.params = p0;
    L = BL.V0.last; Q1 = L + 1; v = @(s, n, d) s.(n)(d).data;
    say('\n## 1. Baseline (no-shock R0, T = %d), launch %s\n', T, char(L));
    say('V0 check against Run A''s default: AU_U %s %.6f (Run A 4.4475), %s %.6f (Run A 4.0645)\n', char(L), v(BL.V0.sim,'AU_U',L), char(Q1), v(BL.V0.sim,'AU_U',Q1));
    rB = BL.VB.innov.res_AU_U_GAP; say('VB add-factor on res_AU_U_GAP: Q1 %+.6f, Q2 %+.6f -> rho %.6f; launch residual %+.6f\n', rB(Q1).data, rB(Q1+1).data, rB(Q1+1).data/rB(Q1).data, rB(Q1).data^2/rB(Q1+1).data);
    for k = 5:6
        ia = BL.(V(k).tag).init;
        M_.params = p0; M_.params(pix('au_phi_lfp')) = V(k).phi; M_.params(pix('au_alpha_lfp_u')) = V(k).alpha;
        ru = v(ia,'AU_U_GAP',L) - 100*(1 - v(ia,'AU_UBAR_EFF',L)/100)*(1 - exp(v(ia,'AU_N_LEVEL',L) - V(k).phi*v(ia,'AU_LFP_GAP',L)));
        rl = v(ia,'AU_LFP_GAP',L) - P('au_rho_lfp')*v(ia,'AU_LFP_GAP',L-1) - V(k).alpha*v(ia,'AU_U_GAP',L-1)/100;
        say('%s (phi %g, alpha %g): launch u-gap identity residual %+.6f pp (p2: the employment part E + J = +0.0327 at phi 1); LFP law residual %+.6f\n', V(k).tag, V(k).phi, V(k).alpha, ru, rl);
    end
    M_.params = p0;
    G = [-2 -1 0 1 2 3 4 6 8 12 16 20 28 40]; GL = arrayfun_c(@(g) qlab(g), G);
    say('\nAU_U (per cent)\n%-6s', 'q'); say(' %8s', GL{:}); say('   dU(Q1)\n');
    for k = 1:numel(V)
        s = BL.(V(k).tag).sim; say('%-6s', V(k).tag); say(' %8.4f', arrayfun(@(g) v(s,'AU_U',L+g), G)); say('  %+8.4f\n', v(s,'AU_U',Q1) - v(s,'AU_U',L));
    end
    for nm = {'AU_U_GAP', 'AU_LFP_GAP', 'AU_Y_GAP', 'AU_I_GAP', 'AU_H_GAP'}
        sc = 1; if any(strcmp(nm{1}, {'AU_LFP_GAP','AU_Y_GAP','AU_H_GAP'})), sc = 100; end
        if strcmp(nm{1}, 'AU_I_GAP'), sc = 4; end
        say('\n%s (x%g)\n%-6s', nm{1}, sc, 'q'); say(' %8s', GL{:}); say('\n');
        for k = 1:numel(V)
            s = BL.(V(k).tag).sim; say('%-6s', V(k).tag); say(' %+8.4f', sc*arrayfun(@(g) v(s,nm{1},L+g), G)); say('\n');
        end
    end
    % ---------------------------------------------------------------- 2. T = 800 no-shock pass
    if ~strcmp(getenv('FU_SKIP_800'), '1')
        T8 = 800; LR = struct(); V8 = V([1 2 5]);
        for k = 1:numel(V8)
            [~, ~, ~, L8, LR.(V8(k).tag)] = run_base(V8(k), T8, p0, pix);
        end
        M_.params = p0;
        say('\n## 2. T = %d no-shock pass (launch %s): is the balanced path unchanged?\n', T8, char(L8));
        en = M_.endo_names(1:M_.orig_endo_nbr);
        QQ = [40 100 200 400 600 800];
        key = {'AU_U','AU_U_GAP','AU_Y_GAP','AU_I_GAP','AU_LFP_GAP','AU_H_GAP','AU_N_LEVEL','AU_S_GAP','AU_PI_GAP','AU_YHAT_NM_DEM'};
        for k = 2:numel(V8)
            a = LR.(V8(k).tag); b = LR.V0;
            say('\n%s minus V0 at Q40/Q100/Q200/Q400/Q600/Q800:\n', V8(k).tag);
            for j = 1:numel(key)
                if ~ismember(key{j}, en), continue, end
                say('  %-16s', key{j}); say(' %+11.3e', arrayfun(@(q) v(a,key{j},L8+q) - v(b,key{j},L8+q), QQ)); say('\n');
            end
            % every endogenous variable: level difference at Q800 (relative for a positive series) and the change in its last-quarter drift
            dl = nan(numel(en),1); dg = nan(numel(en),1); rel = false(numel(en),1);
            for j = 1:numel(en)
                xa = a.(en{j})((L8+799):(L8+800)).data; xb = b.(en{j})((L8+799):(L8+800)).data;
                if all(xa > 1e-3) && all(xb > 1e-3)
                    rel(j) = true; dl(j) = 100*(log(xa(2)) - log(xb(2))); dg(j) = 100*((log(xa(2)) - log(xa(1))) - (log(xb(2)) - log(xb(1))));
                else
                    dl(j) = xa(2) - xb(2); dg(j) = (xa(2) - xa(1)) - (xb(2) - xb(1));
                end
            end
            [~, o] = sort(abs(dl), 'descend');
            say('  largest level differences at Q800 (log %% for positive series, absolute otherwise):\n');
            for j = o(1:12)', say('    %-22s %+11.3e %s\n', en{j}, dl(j), ternary(rel(j), '(log %)', '(abs)')); end
            say('  max |change in the Q799->Q800 drift| over all %d variables: %.3e (%s)\n', numel(en), max(abs(dg)), en{find(abs(dg) == max(abs(dg)), 1)});
            say('  max |level difference| at Q800 among the GAP variables (names containing _GAP): %.3e\n', max(abs(dl(contains(en, '_GAP')))));
        end
    end
    % ---------------------------------------------------------------- 3. the eight launches
    if ~strcmp(getenv('FU_SKIP_LAUNCHES'), '1')
        say('\n## 3. The first-quarter change in AU_U at the launches of Run A (AUSPAC_LAUNCH; the 2026Q2 calibration scalars, as Run A)\n');
        say('%-8s %8s | %9s %9s %9s %9s | %9s %9s | %8s %8s %8s\n', 'launch', 'U launch', 'dU V0', 'dU VB', 'dU VA1', 'dU VA0', 'resU L', 'rho VB', 'U4 V0', 'U4 VB', 'U4 VA1');
        V3 = V([1 2 5 6]); T3 = 40;
        for i = 1:numel(LAUNCHES)
            setenv('AUSPAC_LAUNCH', LAUNCHES{i}); r = struct();
            for k = 1:numel(V3)
                [~, inn, ~, Li, r.(V3(k).tag)] = run_base(V3(k), T3, p0, pix);
                if strcmp(V3(k).tag, 'VB'), a1 = inn.res_AU_U_GAP(Li+1).data; a2 = inn.res_AU_U_GAP(Li+2).data; end
            end
            M_.params = p0;
            u0 = v(r.V0,'AU_U',Li);
            say('%-8s %8.4f | %+9.4f %+9.4f %+9.4f %+9.4f | %+9.4f %9.4f | %8.4f %8.4f %8.4f\n', char(Li), u0, v(r.V0,'AU_U',Li+1)-u0, v(r.VB,'AU_U',Li+1)-u0, ...
                v(r.VA1,'AU_U',Li+1)-u0, v(r.VA0,'AU_U',Li+1)-u0, a1^2/a2, a2/a1, v(r.V0,'AU_U',Li+4), v(r.VB,'AU_U',Li+4), v(r.VA1,'AU_U',Li+4));
        end
        setenv('AUSPAC_LAUNCH', '');
    end
    % ---------------------------------------------------------------- 4. the R0 class panel on each baseline
    if ~strcmp(getenv('FU_SKIP_PANEL'), '1')
        A = parse_arms(impf, root);
        rs = (L+1):(L+T); LEGS = shock_legs(rs);
        LEGS(end+1, :) = {'i10y_ann_pp', '4*AU_I10Y_GAP', @(a,b) 4*(a.AU_I10Y_GAP(rs).data - b.AU_I10Y_GAP(rs).data)};
        say('\n## 4. R0 class panel (%d arms x %d legs, T = %d, the record report''s impulses): max |leg path difference| over Q1..Q160 against V0\n', numel(A), size(LEGS,1), T);
        PATH = struct();
        for k = [1 2 5 6]
            M_.params = p0; M_.params(pix('au_phi_lfp')) = V(k).phi; M_.params(pix('au_alpha_lfp_u')) = V(k).alpha;
            b = BL.(V(k).tag); s0 = b.sim; exon = b.exon;
            for a = 1:numel(A)
                ix = find(ismember(exon, A(a).exo)); assert(numel(ix) == numel(A(a).exo), 'arm %s: exogenous missing', A(a).cert);
                X1 = b.innov.data; X1(:, ix) = X1(:, ix) + A(a).imp * shape(A(a), size(X1, 1));
                s1 = auspac_simul_bw(b.init, T, dseries(X1, L+1, exon), [2 9 0]);
                for j = 1:size(LEGS, 1)
                    if isempty(LEGS{j,3}), continue, end
                    try, x = LEGS{j,3}(s1, s0); catch, continue, end
                    PATH.(V(k).tag).(fk(A(a)))(j, :) = x(1:160)';
                end
            end
        end
        M_.params = p0;
        fc = fopen(outc, 'w'); fprintf(fc, 'variant,arm,leg'); fprintf(fc, ',q%d', 1:160); fprintf(fc, '\n');
        for k = [2 5 6]
            tg = V(k).tag; worst = []; nc = 0; npk = 0; nsg = 0;
            for a = 1:numel(A)
                f = fk(A(a)); X0 = PATH.V0.(f); X1 = PATH.(tg).(f);
                for j = 1:size(X0, 1)
                    if all(X0(j,:) == 0) && all(X1(j,:) == 0), continue, end
                    nc = nc + 1; d = max(abs(X1(j,:) - X0(j,:))); [~, q0] = max(abs(X0(j,:))); [~, q1] = max(abs(X1(j,:)));
                    pk0 = X0(j,q0); pk1 = X1(j,q1); relp = abs(pk1 - pk0)/max(abs(pk0), 1e-12);
                    if relp > 0.10, npk = npk + 1; end
                    if sign(pk1) ~= sign(pk0) && abs(pk0) > 1e-6, nsg = nsg + 1; end
                    worst(end+1, :) = [a j d pk0 pk1 q0 q1 relp]; %#ok<AGROW>
                end
            end
            [~, o] = sort(worst(:,3), 'descend');
            say('\n%s against V0: %d cells; max |path difference| %.3e; peak moved > 10 %%: %d; peak sign changes: %d\n', tg, nc, worst(o(1),3), npk, nsg);
            say('  %-16s %-28s %11s %11s %5s %11s %5s %8s\n', 'arm', 'leg', 'max|d|', 'peak V0', 'q', ['peak ' tg], 'q', 'rel');
            for i = o(1:min(12, numel(o)))'
                say('  %-16s %-28s %11.3e %+11.5f %5d %+11.5f %5d %7.2f%%\n', fk(A(worst(i,1))), LEGS{worst(i,2),1}, worst(i,3), worst(i,4), worst(i,6), worst(i,5), worst(i,7), 100*worst(i,8));
            end
            for a = 1:numel(A)
                f = fk(A(a));
                for j = 1:size(PATH.V0.(f), 1)
                    fprintf(fc, '%s,%s,%s', tg, f, LEGS{j,1}); fprintf(fc, ',%.8g', PATH.(tg).(f)(j,:) - PATH.V0.(f)(j,:)); fprintf(fc, '\n');
                end
            end
        end
        fclose(fc);
    end
    say('\nFU P3: DONE -- the live joint (asserted byte-identical; its hash is in the run log / register), launch %s\n', char(L));
catch e
    setenv('AUSPAC_LAUNCH', ''); setenv('AUSPAC_REBASE_UGAP', ''); setenv('AUSPAC_REBASE_UGAP_RHO', '');
    say('FU P3: ABORTED -- %s\n', e.message);
    for k = 1:numel(e.stack), say('  at %s:%d\n', e.stack(k).name, e.stack(k).line); end
end
setenv('AUSPAC_REBASE_UGAP', ''); setenv('AUSPAC_REBASE_UGAP_RHO', ''); setenv('AUSPAC_LAUNCH', '');
end

function [init, innov, exon, last, sim] = run_base(Vk, T, p0, pix)
global M_ %#ok<GVMIS>
M_.params = p0; M_.params(pix('au_phi_lfp')) = Vk.phi; M_.params(pix('au_alpha_lfp_u')) = Vk.alpha;
setenv('AUSPAC_REBASE_UGAP', Vk.ugap); setenv('AUSPAC_REBASE_UGAP_RHO', Vk.rho);
[init, innov, exon, last] = auspac_baseline(T);
sim = auspac_simul_bw(init, T, innov, [2 9 0]);
setenv('AUSPAC_REBASE_UGAP', ''); setenv('AUSPAC_REBASE_UGAP_RHO', '');
end

function A = parse_arms(impf, root)
% dev_panel.m:18-36, restated (a script's local logic cannot be called): the record report's ARM lines + the three pin-sized arms
txt = fileread(impf); tok = regexp(txt, '(?m)^ARM (eps_\w+)\s+(\S*)\s*kind=(\w+)\s+exo=\{([^}]*)\} impulse=(\S+)', 'tokens');
SD = shock_defs('class'); A = struct('cert', {}, 'arm', {}, 'kind', {}, 'exo', {}, 'imp', {}, 'decay', {});
for k = 1:numel(tok)
    t = tok{k}; arm = t{2}; if startsWith(arm, 'kind='), arm = ''; end
    j = find(strcmp({SD.cert}, t{1}) & strcmp({SD.arm}, arm), 1); dc = NaN; if ~isempty(j), dc = SD(j).decay; end
    A(end+1) = struct('cert', t{1}, 'arm', arm, 'kind', t{3}, 'exo', {strtrim(strsplit(t{4}, ','))}, 'imp', str2double(t{5}), 'decay', dc); %#ok<AGROW>
end
pintxt = fileread(fullfile(root, 'ported', 'CURRENT_IRF_PINS.txt'));
tpq = regexp(pintxt, '--\s*([0-9.]+)pp cost-push eps_pQ_nm', 'tokens', 'once'); ttp = regexp(pintxt, '100bp term-prem eps_tp: i_10y\s+peak\s*\+([0-9.]+) %/q @Q1', 'tokens', 'once');
X3 = {'eps_tp', str2double(ttp{1}); 'eps_pQ_nm', str2double(tpq{1})/100; 'eps_eff_bar', 0.01};
for k = 1:size(X3, 1)
    if any(strcmp({A.cert}, X3{k, 1})), continue, end
    j = find(strcmp({SD.cert}, X3{k, 1}), 1);
    A(end+1) = struct('cert', SD(j).cert, 'arm', SD(j).arm, 'kind', SD(j).kind, 'exo', {SD(j).exo}, 'imp', X3{k, 2}, 'decay', SD(j).decay); %#ok<AGROW>
end
end

function s = shape(a, T)
switch a.kind
    case 'res',   s = [1; zeros(T-1, 1)];
    case 'level', s = ones(T, 1);
    case 'decay', s = a.decay .^ (0:T-1)';
    otherwise, error('unknown kind %s', a.kind);
end
end

function f = fk(a)
f = matlab.lang.makeValidName([a.cert '_' a.arm]);
end

function c = arrayfun_c(fh, G)
c = arrayfun(fh, G, 'uni', 0);
end

function s = qlab(g)
if g <= 0, s = sprintf('L%+d', g); else, s = sprintf('Q%d', g); end
end

function s = ternary(c, a, b)
if c, s = a; else, s = b; end
end

function fprintf_both(fp, varargin)
fprintf(varargin{:}); fprintf(fp, varargin{:});
end
