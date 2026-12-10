function fu_p3b_probe()
% fu_p3b_probe -- FOLLOW-UPS PART 3, the T = 800 read done properly (fu_p3_probe.m §2 ranked differences with 100*log on PERCENT-class levels
% such as AU_P_STAR_L, which is meaningless). For V0 (the record baseline), VB (candidate B) and VA1 (candidate A: phi 1, alpha -0.075, in
% memory) it compares every endogenous variable at Q200, Q400, Q600 and Q800 and separates a LEVEL SHIFT (the difference is constant from Q600
% to Q800) from a DRIFT (the difference still moves). Same workspace and asserts as fu_p3_probe. Writes FU_OUT. Token: FU P3B: DONE.
global M_ options_ oo_ %#ok<GVMIS,NUSED>
ws = getenv('FU_WS'); if isempty(ws), ws = fullfile(getenv('HOME'), 'AUSPAC_devws'); end
root = fullfile(ws, 'auspac'); out = getenv('FU_OUT'); live = getenv('FU_LIVE_JOINT');
assert(~isempty(out) && isfile(live), 'FU_OUT / FU_LIVE_JOINT not set');
assert(strcmp(fileread(live), fileread(fullfile(root, 'model', 'consumption_joint.mod'))), 'the workspace joint is NOT the live record');
assert(contains(fileread(fullfile(root, 'parity', 'auspac_baseline.m')), 'AUSPAC_REBASE_UGAP'), 'the workspace baseline does not carry candidate (B)');
fp = fopen(out, 'w'); c0 = onCleanup(@() fclose(fp));
say = @(varargin) fprintf_both(fp, varargin{:});
try
    addpath(root); addpath(auspac_paths('dynare')); dynare_config; set(0, 'DefaultFigureVisible', 'off');
    addpath(fullfile(root, 'probes')); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'model'));
    cd(fullfile(root, 'model'));
    dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
    options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
    p0 = M_.params; pix = @(n) find(strcmp(M_.param_names, n));
    setenv('AUSPAC_LAUNCH', ''); setenv('AUSPAC_REBASE_NTGT_DECAY', '');
    T = 800; V = {'V0', '0', 0.5, -0.15; 'VB', '', 0.5, -0.15; 'VA1', '0', 1, -0.075};
    assert(p0(pix('au_phi_lfp')) == 0.5 && p0(pix('au_alpha_lfp_u')) == -0.15, 'record parameters moved');
    S = struct();
    for k = 1:size(V, 1)
        M_.params = p0; M_.params(pix('au_phi_lfp')) = V{k,3}; M_.params(pix('au_alpha_lfp_u')) = V{k,4};
        setenv('AUSPAC_REBASE_UGAP', V{k,2});
        [init, innov, ~, L] = auspac_baseline(T); S.(V{k,1}) = auspac_simul_bw(init, T, innov, [2 9 0]);
        setenv('AUSPAC_REBASE_UGAP', '');
    end
    M_.params = p0;
    en = M_.endo_names(1:M_.orig_endo_nbr); Q = [200 400 600 800];
    x0 = grab(S.V0, en, L, Q);   % 4 x nvar
    say('# FU P3B: T = %d no-shock pass, launch %s; differences from V0 at Q200/Q400/Q600/Q800\n', T, char(L));
    for k = 2:size(V, 1)
        x1 = grab(S.(V{k,1}), en, L, Q);
        d = x1 - x0;                       % absolute differences, 4 x nvar
        sc = max(abs(x0), [], 1); sc(sc < 1) = 1;   % scale: the series' own magnitude (at least 1)
        drift = abs(d(4,:) - d(3,:)) ./ sc;           % relative change of the difference from Q600 to Q800
        lvl = abs(d(4,:)) ./ sc;
        say('\n## %s minus V0\n', V{k,1});
        say('max |d(Q800)|/scale over %d variables: %.3e (%s); max |d(Q800) - d(Q600)|/scale: %.3e (%s)\n', numel(en), max(lvl), en{find(lvl == max(lvl), 1)}, max(drift), en{find(drift == max(drift), 1)});
        [~, o] = sort(lvl, 'descend');
        say('%-22s %13s %13s %13s %13s %13s %13s\n', 'variable', 'V0 @Q800', 'd Q200', 'd Q400', 'd Q600', 'd Q800', 'd800-d600');
        for j = o(1:15), say('%-22s %+13.5e %+13.5e %+13.5e %+13.5e %+13.5e %+13.3e\n', en{j}, x0(4,j), d(1,j), d(2,j), d(3,j), d(4,j), d(4,j) - d(3,j)); end
        [~, o2] = sort(drift, 'descend');
        say('the 8 largest changes of the difference from Q600 to Q800 (relative to scale):\n');
        for j = o2(1:8), say('  %-22s d600 %+12.5e  d800 %+12.5e  change/scale %.3e\n', en{j}, d(3,j), d(4,j), drift(j)); end
        g = find(contains(en', '_GAP')); [~, ig] = max(abs(d(4,g)));
        say('largest |d(Q800)| among the _GAP variables: %s %+.4e (d600 %+.4e)\n', en{g(ig)}, d(4,g(ig)), d(3,g(ig)));
        for nm = {'AU_U','AU_U_GAP','AU_Y_GAP','AU_I_GAP','AU_PI_GAP','AU_S_GAP','AU_PQ','AU_PQ_NM','AU_W','AU_YER','AU_YEN','AU_P_STAR_L','AU_PIBAR','AU_NFA_GDP','AU_K','AU_HH_NLA'}
            j = find(strcmp(en, nm{1}), 1); if isempty(j), continue, end
            say('  %-14s V0 %+12.5e  d %+11.3e %+11.3e %+11.3e %+11.3e\n', nm{1}, x0(4,j), d(1,j), d(2,j), d(3,j), d(4,j));
        end
    end
    say('\nFU P3B: DONE -- the live joint (asserted byte-identical; its hash is in the run log / register), launch %s\n', char(L));
catch e
    setenv('AUSPAC_REBASE_UGAP', '');
    say('FU P3B: ABORTED -- %s\n', e.message); for k = 1:numel(e.stack), say('  at %s:%d\n', e.stack(k).name, e.stack(k).line); end
end
end

function X = grab(s, en, L, Q)
% rows: the quarters L+Q; columns: the endogenous names en (dseries .dates/.name/.data, no per-cell subsref)
iq = zeros(1, numel(Q)); for i = 1:numel(Q), iq(i) = find(s.dates == (L + Q(i)), 1); end
[ok, ic] = ismember(en, s.name); assert(all(ok), 'grab: a variable is missing from the simulated dseries');
X = s.data(iq, ic);
end

function fprintf_both(fp, varargin)
fprintf(varargin{:}); fprintf(fp, varargin{:});
end
