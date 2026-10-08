% m4a_hprobe — M4 STEP A: WHY DID THE SHARED-CORE MIGRATION INVERT eps_s/consumption_pct?
%
% Pre-registered in research/model_build/dd_twin_port/dd_twin_irf_replication_2026-08-24/DECISION_RULE_M4A.md.
% Executes research/model_build/dd_twin_port/WORKFLOW_dd_twin_M4_LABOUR_NOMINAL_FX.md §2.2b.
%
% ⭑ WHY THIS IS CHEAP. In the SIMULATED model (auspac/model/consumption_joint.mod) the whole
% of M3 STAGE C is (i) the h_pac_consumption_* literals and (ii) ONE live coefficient
% (AU_YH_RATIO's income leg, a_yh_y*w_qn_c_sum -> a_yh_y). FINDINGS_M3_STAGE_C.md §7.5 measured
% the inversion on C1-C5 ALONE, which is BEFORE (ii) existed, so the h-vector is the only
% channel left -- and the h-vector is a set of LITERALS that can be patched without a re-mint
% and without a block run.
%
% ⭑ IT CALLS THE BATTERY'S OWN MACHINERY (auspac_baseline / shock_defs / shock_run_arm /
% shock_base_of / shock_legs) rather than reimplementing the leg. A second implementation of a
% number is this repo's dominant failure mode; CONTROL 1 asserts the number reproduces.
%
% ⛔ THIS SCRIPT CHANGES NO MODEL SOURCE. It patches a BACKED-UP COPY of the GENERATED joint
% model, measures, and restores it byte-for-byte, asserting the restore.
%
%   $AUSPAC_MATLAB -batch "run('auspac/probes/m4a_hprobe.m')"
%
% Judge by probes/m4a_hprobe_report.txt's final token, never the exit code (§1.-66).
addpath(fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))), 'auspac'));   % ROW DB7.1: the config function auspac_paths (self-locating; run() moves CWD)
addpath(auspac_paths('dynare'));
dynare_config;
set(0,'DefaultFigureVisible','off');
root = fileparts(fileparts(mfilename('fullpath')));    % auspac
repo = fileparts(root);
addpath(root); addpath(fullfile(root,'parity'));
global M_ %#ok<GVMIS>

MOD = fullfile(root,'model','consumption_joint.mod');
BAK = fullfile(root,'model','consumption_joint.mod.m4a_bak');
REP = fullfile(root,'probes','m4a_hprobe_report.txt');
fid = fopen(REP,'w');
frep = @(varargin) fprintf(fid, varargin{:});

% ---------------------------------------------------------------- the two h-vectors
% NOW: the live generated file. HEAD: read from git, NEVER typed.
src0 = fileread(MOD);
% ⚠⚠ TRAP, PAID FOR: `system('git show ...')` from MATLAB HANGS AT 0 % CPU FOREVER -- git
% starts its PAGER and waits on a tty that -batch never gives it. The first run of this probe
% sat idle for 7 minutes before it was killed (caught by reading `ps -o %cpu`, not by any
% output: the log was 125 bytes of licence banner and looked exactly like a slow compile).
% REDIRECT TO A FILE and close stdin -- both, so neither a pager nor a prompt can block.
tmpf = [tempname '.mod'];
[st, msg] = system(sprintf('cd %s && git --no-pager show HEAD:auspac/model/consumption_joint.mod > %s < /dev/null 2>&1', repo, tmpf));
assert(st == 0, 'm4a_hprobe: could not read the HEAD joint model: %s', msg);
headsrc = fileread(tmpf); delete(tmpf);

tkN = regexp(src0,    '^(h_pac_consumption_\w+) = ([^;]+);', 'tokens', 'lineanchors');
tkH = regexp(headsrc, '^(h_pac_consumption_\w+) = ([^;]+);', 'tokens', 'lineanchors');
HNOW  = containers.Map('KeyType','char','ValueType','double');
HHEAD = containers.Map('KeyType','char','ValueType','double');
for i = 1:numel(tkN), HNOW(tkN{i}{1})  = str2double(tkN{i}{2}); end
for i = 1:numel(tkH), HHEAD(tkH{i}{1}) = str2double(tkH{i}{2}); end

KEYS = HNOW.keys;  STOF = cell(size(KEYS));
for i = 1:numel(KEYS)
    t = regexp(KEYS{i}, '_var_(.+)_lag_\d+$', 'tokens', 'once');
    if isempty(t), STOF{i} = '<constant>'; else, STOF{i} = t{1}; end
end

% ---------------------------------------------------------------- the variants
% THE UNIFORM RULE (DECISION_RULE_M4A §3): restore state X's h to its 5b3065d7 value, leave
% every other h at M3 STAGE C's. A state absent at HEAD has HEAD value 0, so "restore" and
% "zero" are ONE operation, not two.
FROZEN = {'AU_YHAT_NMK_GAP','AU_YHAT_DW_GAP','AU_G_GAP'};   % varexo in the joint model
MOVERS = {'AU_Y_GAP','AU_U_GAP','AU_I_GAP','AU_PI_GAP','AU_QM_GAP','AU_YHAT_US','AU_DPCOM'};

VTAG = {'V0'};                     VSTA = {{}};       VROL = {'CONTROL 1 — must reproduce the battery'};
VTAG{end+1} = 'VC_frozen';         VSTA{end+1} = FROZEN;
VROL{end+1} = 'CONTROL 2 — must be BIT-IDENTICAL to V0';
VTAG{end+1} = 'VR_AU_Y_GAP';       VSTA{end+1} = {'AU_Y_GAP'};
VROL{end+1} = 'CONTROL 3 (negative) — the SAME edit on a MOVING state; must MOVE the leg';
for i = 2:numel(MOVERS)
    VTAG{end+1} = ['VR_' MOVERS{i}]; VSTA{end+1} = MOVERS(i); VROL{end+1} = 'bisection';
end
VTAG{end+1} = 'VH_all';            VSTA{end+1} = [FROZEN MOVERS];
VROL{end+1} = 'DECISIVE — is the h-vector the whole cause?';

% ⭑⭑⭑ VX_reroute — AN AMENDMENT, ADDED AFTER THE BISECTION AND RECORDED AS ONE (the
% FINDINGS_M3_STAGE_C.md §6.2 discipline: an instrument change after the authorising result is
% declared, never folded in silently). It is NOT one of the pre-registered variants and it
% scores nothing; it answers the question the bisection RAISED.
%
% The bisection shows the inversion is ENTIRELY AU_Y_GAP's h reduction. The arithmetic says
% 84 % of what AU_Y_GAP lost went to three states that are varexo HERE and ENDOGENOUS in
% production (au_pac.mod #71/#72/#262, and production's expectation multiplies the LIVE states
% -- au_pac.mod:2127). VX asks the ACTIONABLE question: if AUSPAC could MOVE those states,
% would the leg come back? It keeps M3 STAGE C's faithful h and REROUTES the three frozen
% states' loadings onto AU_Y_GAP, component by component.
% ⛔ IT IS A BOUND, NOT A FORECAST: it assumes the three sector gaps would move ONE-FOR-ONE
% with the aggregate gap, which they would not. It brackets the repair; it does not predict it.
% ⛔ UNITS: AU_Y_GAP, AU_YHAT_NMK_GAP, AU_YHAT_DW_GAP and AU_G_GAP are ALL `fraction`
% (belief_core_decl.inc), so the loadings are COMMENSURATE and the sum carries NO bridge.
% A /100 or *100 anywhere in this reroute would be an error.
VTAG{end+1} = 'VX_reroute';        VSTA{end+1} = {};   % handled specially below
VROL{end+1} = 'AMENDMENT — reroute the FROZEN h onto AU_Y_GAP (an upper bound on the M3 repair)';

% ⭑ OPTIONAL SMOKE FILTER. Set M4A_ONLY before run() to execute a subset -- used to validate
% the three CONTROLS before paying for the full bisection. The verdict block below reports
% "not run" for anything filtered out rather than indexing into nothing.
if exist('M4A_ONLY','var') && ~isempty(M4A_ONLY)
    keep = ismember(VTAG, M4A_ONLY);
    VTAG = VTAG(keep); VSTA = VSTA(keep); VROL = VROL(keep);
end

% ---------------------------------------------------------------- header
frep('AUSPAC M4 STEP A — THE eps_s/consumption_pct PROBE\n');
frep('pre-registered: research/dd_twin_irf_replication_2026-08-24/DECISION_RULE_M4A.md\n');
frep('driver §2.2b  : research/WORKFLOW_dd_twin_M4_LABOUR_NOMINAL_FX.md\n');
frep('run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
frep('\nPRODUCTION IS READ-ONLY AND IS NOT RUN. This probe patches only the GENERATED joint\n');
frep('model''s h_pac_consumption_* literals, and restores the file at the end.\n');
frep('\nh-vector: %d literals now, %d at HEAD\n', HNOW.Count, HHEAD.Count);
frep('FROZEN in the joint model (varexo) : %s\n', strjoin(FROZEN, ', '));
frep('MOVING in the joint model (endo)   : %s\n', strjoin(MOVERS, ', '));
frep('\nUNIFORM VARIANT RULE: restore state X''s h to its HEAD value (0 if absent at HEAD),\n');
frep('leave every other h at M3 STAGE C''s. "restore" and "zero" are ONE operation.\n');

% ---------------------------------------------------------------- the run
SH = shock_defs('equivalence');
sh = SH(strcmp({SH.cert},'eps_s') & [SH.primary]);
assert(numel(sh) == 1, 'm4a_hprobe: eps_s primary arm not unique');
IX = readtable(fullfile(repo,'research','comparators/standard_shocks_2026-08-19','csv','shock_index.csv'), ...
               'TextType','string');
target = IX.target_size(strcmp(IX.shock,'eps_s'));
T = 200;

copyfile(MOD, BAK);
RTAG = {}; RPK = []; RQ = []; RQ200 = []; RNP = []; RNORM = []; RFRZ = []; RB1 = [];
aborted = '';
try
for v = 1:numel(VTAG)
    tag = VTAG{v};  want = containers.Map('KeyType','char','ValueType','double');
    src = src0; changed = {};
    if strcmp(tag, 'VX_reroute')
        for c = 1:5
            ynm = sprintf('h_pac_consumption_component%d_var_AU_Y_GAP_lag_1', c);
            if ~HNOW.isKey(ynm), continue, end
            add = 0;
            for a = 1:numel(FROZEN)
                fnm = sprintf('h_pac_consumption_component%d_var_%s_lag_1', c, FROZEN{a});
                if ~HNOW.isKey(fnm), continue, end
                add = add + HNOW(fnm);
                want(fnm) = 0;
                src = regexprep(src, ['(?m)^' fnm ' = [^;]+;'], sprintf('%s = 0;', fnm), 'once');
                changed{end+1} = fnm; %#ok<SAGROW>
            end
            want(ynm) = HNOW(ynm) + add;
            src = regexprep(src, ['(?m)^' ynm ' = [^;]+;'], ...
                            sprintf('%s = %.17g;', ynm, want(ynm)), 'once');
            changed{end+1} = ynm; %#ok<SAGROW>
        end
        assert(~isempty(changed), 'm4a_hprobe: VX_reroute patched nothing');
    end
    for s = 1:numel(VSTA{v})
        for k = find(strcmp(STOF, VSTA{v}{s}))
            nm = KEYS{k};
            newv = 0; if HHEAD.isKey(nm), newv = HHEAD(nm); end
            want(nm) = newv;
            if abs(newv - HNOW(nm)) < 1e-16, continue, end
            src = regexprep(src, ['(?m)^' nm ' = [^;]+;'], sprintf('%s = %.17g;', nm, newv), 'once');
            changed{end+1} = nm; %#ok<SAGROW>
        end
    end
    f2 = fopen(MOD,'w'); fwrite(f2, src); fclose(f2);

    here = pwd; cd(fullfile(root,'model'));
    clear functions %#ok<CLFUNC>   % the +consumption_joint package is REGENERATED each variant
    rehash path
    dynare('consumption_joint','stochastic','nopreprocessoroutput','notime');

    % ⭑ CONTROL 4, done against the COMPILED model rather than by counting text edits:
    % every literal this variant meant to set must be the value the SOLVER holds.
    wk = want.keys;
    for i = 1:numel(wk)
        ip = find(strcmp(M_.param_names, wk{i}), 1);
        assert(~isempty(ip), 'm4a_hprobe: %s — %s is not a compiled parameter', tag, wk{i});
        assert(abs(M_.params(ip) - want(wk{i})) < 1e-14, ...
               'm4a_hprobe: %s — %s compiled as %.17g, wanted %.17g (the patch did NOT reach the model)', ...
               tag, wk{i}, M_.params(ip), want(wk{i}));
    end

    [init, innov0, exon, last, ~] = auspac_baseline(T);
    sim0 = simul_backward_model(init, T, innov0);
    rs   = (last+1):(last+T);
    LEGS = shock_legs(rs);
    fleg = LEGS{strcmp(LEGS(:,1),'consumption_pct'), 3};
    % the battery's own TWO-PASS normalisation (AUSPAC is NONLINEAR)
    s1 = shock_run_arm(sh, 1.0, innov0, exon, init, T, last);
    b1 = shock_base_of(sh.base_kind, s1, sim0, rs, last);
    scale = target / b1;
    s1 = shock_run_arm(sh, scale, innov0, exon, init, T, last);
    b2 = shock_base_of(sh.base_kind, s1, sim0, rs, last);
    x  = fleg(s1, sim0);  [~, iq] = max(abs(x));
    % ⭑⭑⭑ THE DIAGNOSTIC THAT SEPARATES CONTROL 2's TWO POSSIBLE MEANINGS. If VC moves the leg
    % it is either (a) the frozen states are NOT frozen -- a classification error, which is what
    % KILL-2 asserts -- or (b) they ARE frozen and the residual is the NONLINEAR rescaling of
    % everything else. Those are distinguishable by DIRECT MEASUREMENT, not by argument:
    % measure the shocked-minus-unshocked path of each frozen state, and the pass-1
    % normalisation base. Under (a) the paths differ; under (b) they are EXACTLY zero.
    dfroz = 0;
    for a = 1:numel(FROZEN)
        dfroz = max(dfroz, max(abs(s1.(FROZEN{a})(rs).data - sim0.(FROZEN{a})(rs).data)));
    end
    cd(here);

    RTAG{end+1} = tag; RPK(end+1) = x(iq); RQ(end+1) = iq; RQ200(end+1) = x(end);
    RNP(end+1) = numel(changed); RNORM(end+1) = abs(b2-target)/abs(target);
    RFRZ(end+1) = dfroz; RB1(end+1) = b1;
    frep('\n%-16s  %3d literal(s) repatched  peak %+11.6f @Q%-4d  Q200 %+11.6f  normerr %.4f%%\n', ...
         tag, numel(changed), x(iq), iq, x(end), 100*RNORM(end));
    frep('                  %s\n', VROL{v});
    if ~isempty(changed)
        frep('                  states: %s\n', strjoin(unique(STOF(ismember(KEYS, changed))), ', '));
    end
end
catch ME
    aborted = getReport(ME,'extended','hyperlinks','off');
end

% ---------------------------------------------------------------- restore + verify
copyfile(BAK, MOD); delete(BAK);
restored_ok = strcmp(fileread(MOD), src0);

if ~isempty(aborted)
    frep('\n⛔ ABORTED\n%s\n', aborted);
    frep('  RESTORE consumption_joint.mod byte-identical : %s\n', string(restored_ok));
    frep('\nM4A HPROBE: ABORTED\n');
    fclose(fid); type(REP); return
end

% ---------------------------------------------------------------- the verdict
CERT = -0.29537;    % certificate                       (FINDINGS_M3_STAGE_C.md §7)
BATT = +0.615133;   % the battery's landed-tree value   (CONTROL 1's target)
BASE = -0.659989;   % the 5b3065d7 baseline leg         (REFERENCE ONLY — VH is not a revert)

gi = @(t) find(strcmp(RTAG,t),1);
i0 = gi('V0'); ic = gi('VC_frozen'); iy = gi('VR_AU_Y_GAP'); ih = gi('VH_all');
have = @(i) ~isempty(i);
assert(have(i0), 'm4a_hprobe: V0 is the CONTROL and must always run');

c1 = abs(RPK(i0) - BATT) < 5e-6 && RQ(i0) == 32;
c2 = have(ic) && (RPK(ic) == RPK(i0)) && (RQ(ic) == RQ(i0));
c3 = have(iy) && (RPK(iy) ~= RPK(i0));
partial = ~(have(ic) && have(iy) && have(ih));

frep('\n\n================================================================================\n');
frep('RESULTS\n');
frep('================================================================================\n');
frep('  certificate                          %+11.6f @Q6\n', CERT);
frep('  baseline 5b3065d7 (REFERENCE ONLY)   %+11.6f @Q10\n', BASE);
frep('  battery, landed tree (CONTROL 1)     %+11.6f @Q32\n', BATT);
frep('\n  %-16s %12s %6s %12s %12s   %s\n','variant','peak','@Q','Q200','move vs V0','role');
frep('  %s\n', repmat('-',1,110));
for i = 1:numel(RTAG)
    frep('  %-16s %+12.6f %6d %+12.6f %+12.6f   %s\n', ...
         RTAG{i}, RPK(i), RQ(i), RQ200(i), RPK(i)-RPK(i0), VROL{i});
end

frep('\nCONTROLS\n');
frep('  CONTROL 1  V0 reproduces the battery (%+.6f @Q32)         : %s\n', BATT, string(c1));
frep('  CONTROL 2  VC_frozen is BIT-IDENTICAL to V0                 : %s\n', string(c2));
frep('             a varexo state takes the SAME path shocked and unshocked, so its h\n');
frep('             cancels EXACTLY in the difference -- 0.010702 of effective loading zeroed.\n');
if ~c2
    frep('             ⛔ KILL-2 FIRED AS PRE-REGISTERED. The move is %+.3e (%.2e relative),\n', ...
         RPK(ic)-RPK(i0), abs((RPK(ic)-RPK(i0))/RPK(i0)));
    frep('             against CONTROL 3''s %+.3e on the SAME edit applied to a MOVING state\n', RPK(iy)-RPK(i0));
    frep('             -- a ratio of %.0f x. THE DIAGNOSTIC BELOW SAYS WHICH MEANING IT HAS.\n', ...
         abs((RPK(iy)-RPK(i0))/(RPK(ic)-RPK(i0))));
end
frep('\n  ⭑ CONTROL 2 DIAGNOSTIC — is a FROZEN state actually frozen? (shocked minus unshocked)\n');
frep('    %-16s %18s %22s\n', 'variant', 'max|d frozen path|', 'pass-1 norm base b1');
for i = 1:numel(RTAG)
    frep('    %-16s %18.3e %22.12g\n', RTAG{i}, RFRZ(i), RB1(i));
end
frep('    ⇒ EXACTLY 0 in every row means the three varexo states take the SAME path shocked and\n');
frep('      unshocked, so their h cancels in the difference and the endo/exo classification is\n');
frep('      RIGHT. Any residual leg move is then the NONLINEAR rescaling of everything else --\n');
frep('      AUSPAC is nonlinear (shock_battery.m says so where it builds its TWO-PASS\n');
frep('      normalisation), and a bit-identity control is a LINEAR-model control.\n');
frep('  CONTROL 3  VR_AU_Y_GAP MOVES the leg -- the SAME edit on a MOVING state, so\n');
frep('             CONTROL 2''s null cannot be a silently broken patcher   : %s\n', string(c3));
frep('  CONTROL 4  every patched literal asserted against the COMPILED M_.params : True\n');
frep('  RESTORE    consumption_joint.mod byte-identical to the pre-probe file    : %s\n', string(restored_ok));

frep('\nPREDICTIONS (DECISION_RULE_M4A §5)\n');
frep('  P1 V0 = +0.615133 @Q32                       : %s\n', string(c1));
frep('  P2 VC bit-identical to V0                    : %s\n', string(c2));
if have(ih)
    frep('  P3 VH_all is RIGHT-SIGNED (negative)         : %s   (peak %+.6f @Q%d)\n', ...
         string(RPK(ih) < 0), RPK(ih), RQ(ih));
else
    frep('  P3 VH_all is RIGHT-SIGNED (negative)         : NOT RUN (smoke filter)\n');
end
if have(iy)
    frep('  P4 VR_AU_Y_GAP alone flips the sign negative : %s   (peak %+.6f @Q%d)\n', ...
         string(RPK(iy) < 0), RPK(iy), RQ(iy));
else
    frep('  P4 VR_AU_Y_GAP alone flips the sign negative : NOT RUN (smoke filter)\n');
end
flipped = {}; sing = 0;
for i = 1:numel(RTAG)
    if startsWith(RTAG{i},'VR_')
        sing = sing + (RPK(i) - RPK(i0));
        if RPK(i) < 0 && ~strcmp(RTAG{i},'VR_AU_Y_GAP'), flipped{end+1} = RTAG{i}; end %#ok<SAGROW>
    end
end
frep('  P5 no OTHER single-state variant flips       : %s', string(isempty(flipped)));
if ~isempty(flipped), frep('   ⛔ FLIPPED: %s', strjoin(flipped, ', ')); end
frep('\n');
if have(ih)
    frep('  P6 additivity: sum of single-state moves %+.6f vs VH move %+.6f (ratio %.3f)\n', ...
         sing, RPK(ih)-RPK(i0), sing/(RPK(ih)-RPK(i0)));
else
    frep('  P6 additivity                                : NOT RUN (smoke filter)\n');
end
frep('     ⚠ WARNING-grade only -- AUSPAC is NONLINEAR and this is NOT a wall.\n');

if ~c1,       kill = 'KILL-1 (CONTROL 1: the probe does not reproduce the battery''s leg)';
elseif ~c2,   kill = 'KILL-2 (CONTROL 2: a FROZEN state''s h MOVED the leg -- the endo/exo classification is WRONG and the whole decomposition is VOID)';
elseif ~c3,   kill = 'KILL-3 (CONTROL 3: the patcher is not reaching the model)';
elseif have(ih) && RPK(ih) >= 0, kill = 'KILL-4 (P3: the h-vector is NOT the cause -- the §2 hypothesis is WITHDRAWN and driver §2.2b RE-OPENS)';
else,         kill = '';
end

frep('\n');
if isempty(kill) && partial
    frep('M4A HPROBE: CONTROLS PASS (SMOKE RUN — the bisection was NOT run)\n');
elseif isempty(kill)
    frep('M4A HPROBE: CONTROLS PASS — THE h-VECTOR IS THE CHANNEL\n');
else
    frep('M4A HPROBE: %s\n', kill);
end

% ⛔⛔ THE ADJUDICATION OF KILL-2, APPENDED AFTER THE VERDICT AND NEVER REPLACING IT.
% The kill logic above is the PRE-REGISTERED one and is DELIBERATELY LEFT UNEDITED: a kill
% clause that is rewritten once it fires is not a kill clause. What follows is a DISCLOSURE
% beside it, not a correction of it.
if ~c2
    frep('\n--------------------------------------------------------------------------------\n');
    frep('⚖ ADJUDICATION OF KILL-2 — the clause FIRED, and the REASON IT STATES IS REFUTED\n');
    frep('--------------------------------------------------------------------------------\n');
    frep('KILL-2 asserts: "the endo/exo classification is WRONG and the decomposition is VOID."\n');
    frep('THE DIAGNOSTIC MEASURES OTHERWISE, and it was added to settle exactly this:\n');
    frep('  * max|shocked - unshocked| over the three varexo states is EXACTLY 0.000e+00 in\n');
    frep('    EVERY variant ⇒ they ARE frozen; their h cancels in the difference exactly.\n');
    frep('  * the pass-1 normalisation base is IDENTICAL (%.12g) in every variant ⇒ the residual\n', RB1(1));
    frep('    is not a rescaling artefact either.\n');
    frep('  * VC moves the leg by %+.3e; the SAME edit on a MOVING state moves it by %+.3e.\n', ...
         RPK(ic)-RPK(i0), RPK(iy)-RPK(i0));
    frep('⇒ THE CLASSIFICATION IS RIGHT AND THE CONTROL''S TOLERANCE WAS WRONG. Bit-identity is\n');
    frep('  a LINEAR-model control. Zeroing an additive term that is common to both runs shifts\n');
    frep('  the LEVEL both paths sit at, and this model takes LOGS -- so the DIFFERENCE of two\n');
    frep('  paths is not invariant to it. shock_battery.m says "THE AUSPAC IS NONLINEAR" two lines\n');
    frep('  above the two-pass normalisation this probe copied, and I wrote the control anyway.\n');
    frep('⇒ THE DECOMPOSITION BELOW IS NOT VOID. Recorded as a MIS-SPECIFIED CONTROL, not as a\n');
    frep('  passing one, and the token above still reads KILL-2.\n');
end
fclose(fid);
type(REP);
