% w3e_horizon_probe -- P-W2 (SPEC_W3E_DIAG.md sec1(e)). Tests whether wall W3e's ratio is a property of
% the MODEL or an artefact of the T=200/PESTAR-at-2T=400 construction (candidate G1, "guard defect").
% Construction BYTE-IDENTICAL to pf_gates_auspac.m's W3 (:36-51,123-131,621-649) at each horizon.
% NO MODEL CHANGE -- a diagnosis instrument, kept OUT of auspac/probes.
%
% ⚠ CWD CONTRACT: CWD = auspac/model, called BY NAME:
%   matlab -batch "addpath('<dynare matlab>'); addpath('<this dir>'); w3e_horizon_probe"
% NEVER run(). Runs on the REAL tree (A0) only per the spec's ordered plan step 3; A1/A2 (step 5) are
% run the SAME way from a scratch clone, only if P-W2's own A0 run measures s > 2%%.
%
% ⚠ ARMS RUN IN ONE PASS, in sequence (H-a, H-b, H-c, H-d), each in its own try/catch so a later arm's
% failure (H-c is explicitly allowed to VOID by the spec if its fixed point fails) does not lose the
% earlier arms' already-computed results. A VOID arm is reported plainly and is itself a STOP signal
% for the ordered plan (spec sec1(e) STOP rules) -- this script does not silently work around it.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'w3e_horizon_probe: CWD must be auspac/model');
root = fileparts(pwd);
addpath(root); addpath(fullfile(root, 'parity'));
outdir = fileparts(mfilename('fullpath'));
out = fullfile(outdir, 'w3e_horizon_probe_report.txt');
fid = fopen(out, 'w'); c1f = onCleanup(@() fclose(fid));
frep = @(varargin) fprintf(fid, varargin{:});
frep('w3e_horizon_probe (P-W2) | %s | SPEC_W3E_DIAG.md sec1(e) | CWD=%s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), pwd);
[~, sha] = system('git hash-object consumption_joint.mod'); frep('consumption_joint.mod %s\n\n', strtrim(sha));

global M_
Wrev = 186:190;
hostnames = {'AU_HH_COR','AU_IB_M','AU_IB_NM','AU_IH','AU_N_MKT','AU_PQ_NM'};

results = struct();   % results.(armid) = struct with .ok, .peaks, .ratios (struct by host), .relresC/.relresP, .devTGT_IBNM

% ============================ H-a: T = 200, the shipped construction ================================
frep('\n================================================================================\nARM H-a: T=200 (K1: the shipped construction)\n');
try
    S200 = pf_exhibit_setup(200);
    frep('  SETUP(200): PESTAR at 2T=400, %d hosts, beta=%.4f\n', S200.binfo.n_hosts, S200.binfo.beta);
    [ooC, dC] = pf_solve_ramp(200, S200.a, S200.fullb);
    [ooP, dP, aP200] = w3e_solve_permanent(200, S200.a, S200.fullb, S200.xnames, ooC); %#ok<ASGLU>
    okrel = dC.relres < 1e-10 && dP.relres < 1e-10;
    frep('  relres: control=%.3e permanent=%.3e (both<1e-10) : %s\n', dC.relres, dP.relres, string(okrel));
    assert(okrel, 'w3e_horizon_probe H-a: relres wall failed -- STOP (this arm is the shipped construction, must reproduce)');
    r = w3e_ratios_from_solve(ooC, ooP, S200, 200, Wrev, hostnames);
    devTGT = pe_target_dev(ooC, ooP, S200, 200, 'AU_IB_NM');
    results.Ha = struct('ok', true, 'r', r, 'devTGT', devTGT, 'S', S200);
    frep('  %-10s %-10s %-12s\n', 'host', 'ec', 'ratio');
    for i = 1:numel(hostnames)
        h = hostnames{i};
        if isnan(r.(h).ratio), frep('  %-10s %-10.4f below dust floor\n', h, r.(h).ec);
        else, frep('  %-10s %-10.4f %-12.4e\n', h, r.(h).ec, r.(h).ratio); end
    end
catch ME
    frep('  ARM H-a: ABORTED -- %s\n', getReport(ME, 'basic', 'hyperlinks', 'off'));
    results.Ha = struct('ok', false);
end

% ============================ H-b: T = 260, SAME PESTAR (from S200) =================================
frep('\n================================================================================\nARM H-b: T=260, SAME PESTAR as H-a (S200.fullb.termPE held fixed)\n');
if isfield(results, 'Ha') && results.Ha.ok
    try
        S200 = results.Ha.S;
        [ooCb, dCb] = pf_solve_ramp(260, S200.a, S200.fullb);
        [ooPb, dPb] = w3e_solve_permanent(260, S200.a, S200.fullb, S200.xnames, ooCb);
        okrel = dCb.relres < 1e-10 && dPb.relres < 1e-10;
        frep('  relres: control=%.3e permanent=%.3e (both<1e-10) : %s\n', dCb.relres, dPb.relres, string(okrel));
        if ~okrel
            frep('  ARM H-b: VOID (relres wall not met at T=260 on the SAME PESTAR)\n');
            results.Hb = struct('ok', false);
        else
            r = w3e_ratios_from_solve(ooCb, ooPb, S200, 260, Wrev, hostnames);
            devTGT = pe_target_dev(ooCb, ooPb, S200, 260, 'AU_IB_NM');
            results.Hb = struct('ok', true, 'r', r, 'devTGT', devTGT);
            frep('  %-10s %-10s %-12s\n', 'host', 'ec', 'ratio');
            for i = 1:numel(hostnames)
                h = hostnames{i};
                if isnan(r.(h).ratio), frep('  %-10s %-10.4f below dust floor\n', h, r.(h).ec);
                else, frep('  %-10s %-10.4f %-12.4e\n', h, r.(h).ec, r.(h).ratio); end
            end
        end
    catch ME
        % ⚠ pf_solve_auspac.m:136's uref-length assert is the named risk. MEASURED (read, not run): S200.a.Xall/
        % a.Xbase are built at 2*T=400 rows by pf_exhibit_setup.m:126 REGARDLESS of the eventual solve horizon,
        % and pf_uref_auspac sizes a.uref off size(a.Xbase,1) -- so a solve at Tn=260 <= 400 should NOT trip the
        % assert. If it fires anyway (measured live, not assumed), this is caught and reported PLAINLY rather
        % than "rebuilt": rebuilding would mean re-deriving a.Xbase/a.uref at a horizon this script did not
        % otherwise need, which is exactly the H-c construction (pf_exhibit_setup(260)) done for a different
        % reason -- so no separate "rebuild at 260" is implemented here; H-c already covers that ground.
        frep('  ARM H-b: ABORTED -- %s\n', getReport(ME, 'basic', 'hyperlinks', 'off'));
        frep('  If this is pf_solve_auspac.m:136''s uref-length assert: NOT rebuilt here (never pad; H-c already\n');
        frep('  re-derives the map at 2T=520, which is the only non-padding way to extend the reference).\n');
        results.Hb = struct('ok', false);
    end
else
    frep('  SKIPPED: H-a did not complete\n');
    results.Hb = struct('ok', false);
end

% ============================ H-c: T = 260, FRESH PESTAR via pf_exhibit_setup(260) ==================
frep('\n================================================================================\nARM H-c: T=260, FRESH PESTAR (pf_exhibit_setup(260), 2T=520). VOID if the fixed point fails.\n');
try
    S260 = pf_exhibit_setup(260);
    frep('  SETUP(260): PESTAR at 2T=520, fp %d iters, last move %.1e\n', numel(S260.fpPS), S260.fpPS(end));
    [ooCc, dCc] = pf_solve_ramp(260, S260.a, S260.fullb);
    [ooPc, dPc] = w3e_solve_permanent(260, S260.a, S260.fullb, S260.xnames, ooCc);
    okrel = dCc.relres < 1e-10 && dPc.relres < 1e-10;
    frep('  relres: control=%.3e permanent=%.3e (both<1e-10) : %s\n', dCc.relres, dPc.relres, string(okrel));
    if ~okrel
        frep('  ARM H-c: VOID (relres wall not met)\n');
        results.Hc = struct('ok', false);
    else
        r = w3e_ratios_from_solve(ooCc, ooPc, S260, 260, Wrev, hostnames);
        devTGT = pe_target_dev(ooCc, ooPc, S260, 260, 'AU_IB_NM');
        results.Hc = struct('ok', true, 'r', r, 'devTGT', devTGT, 'S', S260);
        frep('  %-10s %-10s %-12s\n', 'host', 'ec', 'ratio');
        for i = 1:numel(hostnames)
            h = hostnames{i};
            if isnan(r.(h).ratio), frep('  %-10s %-10.4f below dust floor\n', h, r.(h).ec);
            else, frep('  %-10s %-10.4f %-12.4e\n', h, r.(h).ec, r.(h).ratio); end
        end
    end
catch ME
    frep('  ARM H-c: ABORTED (VOID) -- %s\n', getReport(ME, 'basic', 'hyperlinks', 'off'));
    results.Hc = struct('ok', false);
end

% ============================ H-d: report only -- the SHOCKED fixed point at 2T=520 ==================
frep('\n================================================================================\nARM H-d: REPORT ONLY -- the terminal at the SHOCKED fixed point (2T=520), vs H-c''s no-shock PESTAR.\n');
if isfield(results, 'Hc') && results.Hc.ok
    try
        S260 = results.Hc.S;
        pshk = log(1 + 0.10);
        ipc  = find(strcmp(S260.xnames, 'res_AU_PCOM_BAR'));
        assert(~isempty(ipc), 'res_AU_PCOM_BAR not found');
        aP260 = S260.a; aP260.Xall(1, ipc) = aP260.Xall(1, ipc) + pshk;
        seedopt = struct('tolmode', 'relative', 'auxinit', true, 'accept_relres', 1e-10);
        [oo2Tseed, d2Tseed] = pf_solve_ramp(2*260, aP260, seedopt);
        if ~d2Tseed.ok
            frep('  H-d: VOID -- the shocked 2T seed did not converge (relres %.3e)\n', d2Tseed.relres);
        else
            pstarOpt = struct('tolmode', 'relative', 'auxinit', true, 'guess', oo2Tseed.endo_simul);
            [~, d2T0shk, fpShk] = pf_solve_fp(2*260, aP260, pstarOpt, S260.binfo, 1e-4, 40);
            if ~d2T0shk.ok
                frep('  H-d: VOID -- the shocked fixed point did not converge (fp trace last move %.1e)\n', fpShk(end));
            else
                PESTAR_shk = d2T0shk.termPE;
                frep('  fp iters=%d, last move=%.1e\n', numel(fpShk), fpShk(end));
                frep('  %-10s %-14s %-14s %-14s\n', 'host', 'PESTAR(noshk)', 'PESTAR(shk)', 'diff');
                pen260 = M_.endo_names(S260.a.ipe);
                for i = 1:numel(hostnames)
                    h = hostnames{i};
                    jm = find(strcmp(pen260, ['PE_MCE_' h]), 1);
                    if isempty(jm), continue; end
                    a_ = S260.PESTAR(jm); b_ = PESTAR_shk(jm);
                    frep('  %-10s %-14.4e %-14.4e %-14.4e\n', h, a_, b_, b_-a_);
                end
                frep('  REPORT ONLY -- not used to re-score any ratio above. A large diff here is the\n');
                frep('  ''superseded paragraph''''s concern'' pf_solve_fp.m documents: the held-fixed no-shock\n');
                frep('  PESTAR carries a terminal-condition error under a shocked path whose own tail drift\n');
                frep('  differs from the baseline''s -- bounded and reported, not assumed away.\n');
            end
        end
    catch ME
        frep('  ARM H-d: ABORTED -- %s\n', getReport(ME, 'basic', 'hyperlinks', 'off'));
    end
else
    frep('  SKIPPED: H-c did not complete (H-d needs its 2T=520 map)\n');
end

% ============================ delta-g AT Q190 AND Q250 (H-b / H-c only, T>=250) ======================
frep('\n================================================================================\ndelta-g (AU_IB_NM_TARGET deviation growth) at Q190 and Q250:\n');
for lab = {'Hb', 'Hc'}
    nm = lab{1};
    if isfield(results, nm) && results.(nm).ok && numel(results.(nm).devTGT) >= 250
        dt = results.(nm).devTGT;
        dg190 = dt(190) - dt(189); dg250 = dt(250) - dt(249);
        rr = dg250 / dg190;
        frep('  %-4s: delta-g(Q190)=%.4e  delta-g(Q250)=%.4e  ratio=%.4f\n', nm, dg190, dg250, rr);
        frep('    ratio << 1 -> neutral (the shock''s growth effect on this target has died by Q250);\n');
        frep('    ratio ~ 1 -> a permanent growth-rate change (a model defect), per spec sec1(e) readings.\n');
    else
        frep('  %-4s: SKIPPED (arm did not complete or horizon < 250)\n', nm);
    end
end

% ============================ THE BAR: s = |r(H-b)-r(H-a)|/r(H-a), IB_NM; CONTROL: N_MKT, IH < 0.5%% ===
frep('\n================================================================================\nTHE BAR (spec sec1(e)): s = |r(H-b)-r(H-a)|/r(H-a). CONTROL: AU_N_MKT and AU_IH must show s<0.5%%,\n');
frep('else IB_NM''s own s is UNATTRIBUTABLE (the horizon change cannot be isolated from noise elsewhere).\n');
if isfield(results,'Ha') && results.Ha.ok && isfield(results,'Hb') && results.Hb.ok
    ctrlnames = {'AU_N_MKT', 'AU_IH'};
    sctrl = nan(1, numel(ctrlnames)); ctrlok = true;
    for i = 1:numel(ctrlnames)
        h = ctrlnames{i};
        ra = results.Ha.r.(h).ratio; rb = results.Hb.r.(h).ratio;
        if isnan(ra) || isnan(rb), frep('  CONTROL %-10s below dust floor at one horizon -- SKIPPED\n', h); continue; end
        sctrl(i) = abs(rb - ra) / abs(ra);
        okc = sctrl(i) < 0.005; ctrlok = ctrlok && okc;
        frep('  CONTROL %-10s r(H-a)=%.4e r(H-b)=%.4e s=%.4f%% (<0.5%%) : %s\n', h, ra, rb, 100*sctrl(i), string(okc));
    end
    raIB = results.Ha.r.AU_IB_NM.ratio; rbIB = results.Hb.r.AU_IB_NM.ratio;
    sIB = abs(rbIB - raIB) / abs(raIB);
    frep('  IB_NM: r(H-a)=%.4e r(H-b)=%.4e s=%.4f%%\n', raIB, rbIB, 100*sIB);
    if ~ctrlok
        frep('  CONTROL FAILED -> IB_NM''s s is UNATTRIBUTABLE (the controls themselves moved >=0.5%%, so a\n');
        frep('  horizon-sensitivity reading on IB_NM cannot be isolated from whatever moved the controls).\n');
    elseif sIB > 0.02
        frep('  s > 2%% with clean controls -> G1 (guard defect) MEASURED. Sign: %s (H-b %s H-a).\n', ...
             string(rbIB > raIB), ternary_local(rbIB > raIB, 'ABOVE', 'AT/BELOW'));
        frep('  Per spec sec4 item 1: a horizon-invariant W3e (T=260, same window/bar/cut) would be a GUARD\n');
        frep('  FIX under the spec''s own 5-point test -- a ruling, on the record, likely making L155A FAIL.\n');
    elseif sIB < 0.005
        frep('  s < 0.5%% -> G1 REJECTED: the ratio is horizon-invariant on this test, i.e. NOT a guard\n');
        frep('  artefact of T=200/PESTAR-at-2T=400.\n');
    else
        frep('  s between 0.5%% and 2%% with clean controls -- inside neither named band; reported as measured,\n');
        frep('  not classified either way (the spec names only the two boundary readings).\n');
    end
else
    frep('  SKIPPED: H-a and/or H-b did not complete -- the bar has no inputs\n');
end

frep('\nw3e_horizon_probe (P-W2): DONE\n');
fprintf('w3e_horizon_probe -> %s\n', out);

% ============================================================================ LOCAL FUNCTIONS (script-
% local, at the END, explicit args, no closure over script variables).
function [ooP, dP, aP] = w3e_solve_permanent(T, a, bfull, xnames, ooC)
% the W3 permanent shock, byte-identical to pf_gates_auspac.m:123-131, at horizon T using the SUPPLIED
% (a, bfull) -- so the caller controls whether PESTAR/the map come from THIS horizon's own setup or a
% DIFFERENT one held fixed (H-b's whole point). xnames is S.xnames (a FIELD OF S, not of a -- pf_map_auspac
% never stores the exogenous NAME list on `a` itself, only the by-position map a.x2p). ooC is the
% CALLER'S already-solved control (pf_solve_ramp), reused as the shocked solve's guess -- never
% recomputed here, which would double every control solve's cost for no reason.
pshk = log(1 + 0.10);
ipc = find(strcmp(xnames, 'res_AU_PCOM_BAR'));
if isempty(ipc)
    error('w3e_solve_permanent: res_AU_PCOM_BAR not found in xnames');
end
aP = a; aP.Xall(1, ipc) = aP.Xall(1, ipc) + pshk;
bP = bfull; bP.guess = ooC.endo_simul;
[ooP, dP] = pf_solve_auspac(T, aP, bP);
end

function r = w3e_ratios_from_solve(ooC, ooP, S, T, Wrev, hostnames)
% recompute the SIX hosts' peak/ratio from an already-solved (ooC, ooP) pair, exactly pf_gates_auspac.m's
% W3e loop (:626-649), returned as a struct keyed by host name.
global M_
pen = M_.endo_names(S.a.ipe);
r = struct();
for i = 1:numel(hostnames)
    h = hostnames{i};
    k = find(strcmp(S.binfo.hosts, h), 1);
    if isempty(k), r.(h) = struct('ec', NaN, 'peak', NaN, 'ratio', NaN); continue; end
    ec = M_.params(strcmp(M_.param_names, S.binfo.ec{k}));
    jm = find(strcmp(pen, ['PE_MCE_' h]), 1);
    dev = ooP.endo_simul(S.a.ipe(jm), S.mlP+(1:T)) - ooC.endo_simul(S.a.ipe(jm), S.mlP+(1:T));
    pk = max(abs(dev));
    if pk < 1e-8
        r.(h) = struct('ec', ec, 'peak', pk, 'ratio', NaN);
    else
        rat = mean(abs(dev(Wrev))) / pk;
        r.(h) = struct('ec', ec, 'peak', pk, 'ratio', rat);
    end
end
end

function devTGT = pe_target_dev(ooC, ooP, S, T, hostname)
% the named host's own TARGET deviation path (permanent minus control), length T -- used for delta-g at
% Q190/Q250. Not the PE state itself; the target that feeds the PE recursion's g_t.
global M_
k = find(strcmp(S.binfo.hosts, hostname), 1);
assert(~isempty(k), 'pe_target_dev: host %s not found', hostname);
it = find(strcmp(M_.endo_names, S.binfo.target{k}), 1);
assert(~isempty(it), 'pe_target_dev: target %s not found', S.binfo.target{k});
devTGT = ooP.endo_simul(it, S.mlP+(1:T)) - ooC.endo_simul(it, S.mlP+(1:T));
end

function s = ternary_local(c, a, b)
if c, s = a; else, s = b; end
end
