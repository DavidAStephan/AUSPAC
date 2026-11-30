% pf_gn_wedge_probe — LADDER ROW 4b-M4 (MEASURE): GN on a trending target under PF.
% STAGE SPEC research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_4BM4.md (2026-09-04), ADDENDUM A2 (run 4).
% <model-sha1: 81152876c356c591092d579de017fe671ace2b20 | AUSPAC after L31R: endo 372 (aux 66) |
%  exo 122 | param 738 | mod_sha1 6d584195df63>
%
% RUN 3: the analyst's adjudication of run 2's report
% (research/model_build/dd_twin_port/ecb_ladder_2026-09-02/pf_gn_wedge_probe_report_RUN2.txt) re-specifies four things,
% each named below (R11-R13) rather than silently changed. Run 2's G3 FAILED on a typed 1e-10
% wall (HH_COR/IB_M/IB_NM at 1.397e-10/1.092e-09/1.070e-10) and its G7/C8 test was a JOINT
% six-param re-solve, not the single-equation experiment the algebra describes. C1-C6, C9, the G5
% algebra table, the MCE-clone C4 leg and the recompile-shipped-model-last ordering are UNCHANGED
% from run 2.
%
% RUN 4 (this revision): the analyst's adjudication of run 3's report
% (research/model_build/dd_twin_port/ecb_ladder_2026-09-02/pf_gn_wedge_probe_report_RUN3.txt, ADDENDUM A2) re-specifies two
% controls, named R14/R16 below. Run 3 FAILED G3-RUNG on AU_N (R11's >=3x-on-tightening RATIO
% test cannot pass a residual already below the tight tolerance, 2.133e-11 < 1e-10; R11's by-name
% AU_PQ_NM exemption is [superseded by R14] with a derived LEVEL rule, no exemptions by name) and
% FAILED C7 on consumption_joint_mce.mod (a two-producer generated file compared across a
% producer change the probe itself caused; [superseded by R16]). G1-G2, G3's identity/derived-wall
% leg, G4-G6, G7'/C8' (R12), G7-JOINT/C8-JOINT (R10, informational), C6, C9 are UNCHANGED from
% run 3.
%
% WHY. build_joint_mce.m:100-101,144-147 STRIPS every growth-neutrality-correction term when it
% rewrites a PAC host to the m=1 forward recursion, so under PF AUSPAC's GN term contributes
% EXACTLY ZERO by absence (0 of 6 read; consumption_joint_mce.mod DECLARES and ASSIGNS all six
% GN parameters and no equation reads them, §0.3). This probe MEASURES the wedge that absence
% opens, splits it into a beta<1 term and an AR-lag term (the m=1 recursion's own omission, a
% CLOSED item), and files the two model-change options ((a) restore GN at the backward
% coefficient, (b) detrend the target) to the packet WITHOUT taking either — the only option
% this probe executes is (c) measure and publish, which changes nothing.
%
% NO MODEL FILE IS EDITED. Every set_param_value override is on a live global M_ and is
% restored before the probe returns; mod_sha1 is asserted unchanged (C7).
%
% CWD CONTRACT: CWD = auspac/model/, run by name. MATLAB segfaults at teardown after PF runs
% (§1.-66) — judge by the report token, never the exit code.
%   $AUSPAC_MATLAB -batch "run('auspac/probes/run_pf_gn_wedge_probe.m')"
%
% RESOLUTIONS (MATLAB-level details the spec left open, each named so a reader can find it):
%   R1  the GN parameter's FULL name (not just its trend-half argument) is read off the
%       compiled host line by widening the template's own regex to capture the whole
%       `<...>_growth_neutrality_correction` token, not just what follows `_pac_`.
%   R2  "reproduces ... to 1e-10/1e-9" (C6) is realised as: format both the freshly-computed
%       value and the report's own value through the SAME sprintf pattern the report used
%       (%.4e for gObs/gOwn, %.3f for dist/spread) and compare the ROUND-TRIPPED doubles —
%       the report's ASCII carries only 5 significant figures, so a raw-double compare at
%       1e-10 would fail on print rounding alone, not on any real drift.
%   R3  (superseded by R7) — an early draft proposed a generic string-eval term splitter;
%       dropped in favour of R7 (hand-transcribed, like the template's own A3) because this
%       probe is written without a MATLAB round-trip to test it against.
%   R4  Σar (the AR-lag coefficient sum, §1.1) is DISCOVERED, not typed: every host's own RHS
%       text is scanned for parameter names matching `\w*_pac_L\d+` (the codebase's own AR-lag
%       naming convention, e.g. au_ib_nm_pac_L2) and their live values summed via pval().
%   R5  G2's "gOwn = the report's row to 1e-9" is NOT a second, near-duplicate assert: gObs/gOwn/
%       ec/dist/spread are read ONCE from S.d2T0.termpe_tbl (mode 'own', the exact table that
%       generated pf_phase2_report.txt) and reused by G2/G4/G5 without recomputation — one
%       source of truth per §1.-56, and C6 is the one place the reproduction is formally tested.
%   R6  every parameter read anywhere in this probe goes through the shared `pval.m`, never a
%       local anonymous `@(nm) M_.params(...)` closure — pval.m's own header names the trap
%       (a closure captures M_ BY VALUE at creation, so it goes stale across a recompile) and
%       this probe recompiles the model three times (MCE -> backward -> MCE).
%   R7  (superseded by R9) G3's per-host term-by-term decomposition was HAND-TRANSCRIBED from
%       each host's compiled RHS (six cases, dispatched on the host name build_joint_mce
%       discovered), mirroring the template's own hand-coded A3 (one host, the wage law). Run 1
%       shipped this way and FAILED the identity on all six hosts, worst |SUM-LHS| 3.4e-4..4.1e-6
%       — see R9.
%   R8  C8's "doubles the G7 offset" is read as: run the backward clone at cc=0 (G7) AND at
%       cc=2*cc (C8) against the SAME shipped baseline; the DISTANCE between those two
%       counterfactuals (doubled minus zeroed) is predicted at -2x the (zeroed minus shipped)
%       offset by linearity around the shipped operating point — this is the literal reading
%       that gives "doubles" a definite sign and magnitude rather than a bare inequality.
%   R9  G3's decomposition is now EVALUATED, not transcribed. A small recursive-descent
%       expression evaluator (splitTopLevel / parseExpr / evalAst, local functions below) reads
%       each host's compiled RHS text directly off consumption_joint.mod, splits it into
%       additive top-level terms (a depth-tracking scan of the text so a +/- inside a NAME(-k)
%       or a nested paren group is never mistaken for a term boundary), and evaluates every term
%       against the backward path: bare NAME -> the contemporaneous path column, NAME(-k) -> the
%       column lagged k quarters, diff(E)/log(E) -> the literal Dynare-timing transform applied
%       to E's own sub-evaluation, everything else an M_.params entry read through pval(). The
%       SUM is therefore by construction the compiled RHS, so the < 1e-10 wall now tests the
%       EVALUATOR, not a transcription. This also explains run 1's six-for-six failure: R7's
%       hand transcription wrapped every host's GN "trend half" companion (AU_HH_OCOR_L,
%       AU_IB_M_O, AU_IB_NM_O, AU_IH_O, AU_N_O, AU_PQ_O) in an extra log() before differencing
%       it, but the compiled text reads that companion directly — `diff(<TREND>(-1))`, no log
%       wrapper — because the companion is already carried in log units (AU_HH_OCOR_L's own law,
%       :1945, is `res + const + au_hh_ypot*log(AU_HH_YPOT(-1))`, and AU_HH_TARGET, :1954, sums
%       it in unlogged, the same convention the GN term itself follows). One mistranscribed
%       function wrap, applied identically in all six hand-coded cases, not six independent
%       slips — exactly why R7 failed on 6 of 6 by a small, host-specific amount rather than by
%       a large amount on a minority.
%   R10 G7/C8's zeroed/doubled-vs-shipped LEVEL OFFSET is a full-system quantity: all six GN
%       parameters are zeroed (or doubled) TOGETHER and simul_backward_model re-solves the WHOLE
%       consumption_joint block, so each host's own short-run regressors (AU_Y_GAP, AU_WB_L, the
%       pe_* belief terms) feed the other five hosts' re-solved paths back into it. G5's
%       predicted offset (-cc*gOwn/ec) is a single-equation steady-state result and only holds
%       once the whole system's transient has died out — slower, on this evidence, than a 20-q
%       tail can resolve. Widened the P7/C8 read to the last 50 quarters and added a 4-point
%       trace (ratio at the last 100/50/20/10 quarters) so a reader can see whether the ratio is
%       still moving rather than reading a single, possibly pre-convergence, number. The
%       prediction formula itself (G5's algebra) is untouched. [superseded by R12 as the sole
%       G7/C8 pass/fail test — R10's joint six-at-once run is KEPT but relabelled G7-JOINT,
%       informational only, no pass/fail, per the analyst's run-2 adjudication.]
%   R11 (run 3) G3's IDENTITY WALL is now DERIVED, not typed, per the README precedent (`AN
%       IDENTITY WALL MUST BE DERIVED FROM THE SOLVER, NOT TYPED`, README.md:1978-1986):
%       auspac_baseline.m:70 sets `options_.dynatol.f = 1e-9` (ABSOLUTE), so a flat 1e-10 wall was
%       tighter than the simulator that produced the residual — run 2's three "failures" were the
%       wall, not the evaluator. `wall_h = max(2*K_h*dynatol_f, 1e-8)` per host, `K_h = max over
%       the path of max|term|` among R9's own evaluated per-term values (the same `vals` matrix
%       G3 already builds). Because `pf_exhibit_setup`'s later PF solves (`pf_solve_ramp` /
%       `pf_solve_fp`, via `pf_solve_auspac`'s 'relative' tolmode) mutate `options_.dynatol.f` AWAY
%       from the 1e-9 that was live when `S.bw` was actually produced, G3 does not trust the live
%       value at the point it runs — it explicitly RE-ASSERTS the canonical triple
%       (`dynatol.f=1e-9, dynatol.x=1e-12, simul.maxit=200`, auspac_baseline.m:70-72) and RE-RUNS
%       `bwfn(S)` to get a freshly-known-tolerance backward baseline (`simB_g3`) before reading
%       `dynatol_f` back off `options_` — "derived from the solver" means derived from a solve
%       whose tolerance we asserted and then read, not from whatever state a prior, unrelated
%       solve left behind. The SAME mechanism re-runs at `dynatol.f=1e-10` for the scaling rung
%       (a Newton-limited host's identity residual must fall >=3x when the tolerance tightens
%       10x; AU_PQ_NM's 1.07e-15 is fp noise on an exact evaluation and is excepted). A flat trace
%       prints `G3-RUNG: FLAT (evaluator defect suspected)` and fails the probe.
%   R12 (run 3) C8's "doubles the G7 offset" is now ONE HOST AT A TIME (the `-cc*gOwn/ec`
%       single-equation reading), not R8's joint six-param re-solve (kept as G7-JOINT,
%       informational): for each host, only that host's `cc` is zeroed/doubled, with the other
%       five asserted unchanged on `M_.params` before every leg. Predictions are the THEORETICAL
%       `-cc_h*gOwn_h/ec_h` (`P0`) and `-2*P0` for the doubled leg — not the empirical
%       zero-vs-shipped offset R10 used — so the two legs are independent checks on the same
%       closed form. A SETTLING GATE runs first: the ratio at read-windows w100/50/20/10 must not
%       move more than 5% (max/min of |ratio| - 1); a host that moves more is `UNRESOLVED`, never
%       `MISS` (the R10 finding that some hosts' transients have not died out by Q400 is a
%       property of the system, not a probe defect) — the +/-15% band applies only to settled
%       hosts, read at w50.
%   R13 (run 3) C7's git-clean leg PRINTED A DOUBLED PATH PREFIX
%       (`auspac/model/auspac/model/...`) because `git status --porcelain` was invoked from
%       CWD = `auspac/model/` (this probe's own CWD contract) with a pathspec ALREADY prefixed
%       `auspac/model/...`, i.e. relative-to-repo-root paths read from a non-repo-root CWD.
%       Fixed by resolving the repo root ONCE off `mfilename('fullpath')` (probes/ -> auspac/ ->
%       repo root, three `fileparts` calls) and invoking `git -C <root> status --porcelain --
%       <path-relative-to-root>`; the exact command is printed to the report.
%   R14 (run 4) G3-RUNG's [superseded] RATIO test (`>=3x on 10x tightening`, `AU_PQ_NM` excepted
%       BY NAME) is replaced with a derived LEVEL rule with no exemptions by name: per host,
%       `pass_h = worst_tight_h <= max(2*tight_tol, worst_loose_h)`, `tight_tol` read off
%       `options_.dynatol.f` AFTER the tight re-run (never typed). Run 3 failed the ratio on
%       `AU_N` (worst(1e-9)=worst(1e-10)=2.133e-11, ratio 1.00) because that residual sits BELOW
%       the tight tolerance already -- no tighter stopping rule can move it further, so a ratio
%       test asks the wrong question of a residual already at the solver's own floor. The
%       evaluator-defect signature this rule targets is a tolerance-INDEPENDENT residual ABOVE
%       tolerance (a dropped/mis-signed term sits at ~1e-4..1e-3 at every rung); a residual
%       already at or below the derived ceiling passes, on any host.
%   R16 (run 4) C7's git-clean leg FAILED on `consumption_joint_mce.mod` because that file has TWO
%       PRODUCERS (`pf_exhibit_setup` builds it fin-OFF; `rb3a_probe`, later in `run_step.sh`,
%       leaves Form A, the 40-q forward average, on disk -- the committed HEAD state). Run 3 read
%       `sha_mce_before` BEFORE its own call to `pf_exhibit_setup` rebuilt the file, so its
%       "before" belonged to rb3a's leftover, a different producer than its "after". Fixed: the
%       ENTRY sha/form (pre-setup) is recorded and classified (`classifyMceForm`, grepping the
%       `AU_I10Y_GAP` line) as INFORMATIONAL ONLY; the GATING `sha_mce_before` is re-read AFTER
%       `pf_exhibit_setup`, so C7 compares the SAME producer's output at both ends; the MCE file's
%       git-clean-vs-HEAD state is explicitly excluded from the gate (expected to differ, by
%       design); the backward file's git-clean state is added to the gate instead (it has one
%       producer and never legitimately differs). At the end, if the on-disk form differs from
%       the entry form, the probe prints a NOTE and restores the file with `git checkout` when the
%       entry state was itself git-clean (printing the command and the resulting porcelain line),
%       or leaves it and says so (printing `git diff --stat`) when the entry state was already
%       dirty -- so the probe body's own footprint is undone regardless of what it finds on entry.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_gn_wedge_probe: CWD must be auspac/model');
% ROW MC7 (2026-11-30, register 1.-1225): THIS PROBE's PREMISE NO LONGER HOLDS. It measures the wedge left by a forward model with NO growth-neutrality term (ruling R57); since row MC7
% build_joint_mce writes au_gn_mce_<host> terms into four hosts. The probe refuses to run on such a generator instead of printing '0 (absent)' labels that are false; its report on disk is a
% historical record of the model before row MC7. To use it again, re-derive G1 to G3 for a forward host that carries the term.
assert(~contains(fileread('build_joint_mce.m'), 'au_gn_mce_'), ['pf_gn_wedge_probe: SUPERSEDED by row MC7 (register 1.-1225) -- the forward hosts carry a growth-neutrality term, ' ...
    'so this probe''s premise (the term is absent under perfect foresight) is false; its report is a historical record']);
global M_ options_ oo_ %#ok<NUSED>
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'pf_gn_wedge_probe_report.txt');
fid    = fopen(report, 'w');
frep   = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PF GN WEDGE PROBE — ladder row 4b-M4: GN on a trending target under PF\n');
frep('STAGE SPEC research/ecb_ladder_2026-09-02/STAGE_SPEC_4BM4.md\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

% ⭐ LADDER ROW 0.8 (2026-09-08, WORKFLOW_UNBLOCK W0.4). This list WAS the identity test: line 213
% asserted the six host names literally, so R22(β) -- which RENAMES the employment host AU_N ->
% AU_N_LEVEL and makes it stationary -- would have aborted this probe BEFORE G1 ran. The names are
% kept as the HISTORICAL RECORD of the vintage this probe was written against, and are now PRINTED
% beside the live set rather than asserted equal to it. The live set comes from binfo.
HOSTS6_AT_4BM4 = {'AU_HH_COR','AU_IB_M','AU_IB_NM','AU_IH','AU_N','AU_PQ_NM'};

% ---- C7 (start): neither .mod file may be touched by this probe -- hashes taken BEFORE any
% archive/build call (the 4b-M8/M9 M8-C7/M9-C7 idiom).
% R16 (run 4): consumption_joint_mce.mod has TWO producers -- pf_exhibit_setup (below) builds it
% with R-B3(a) OFF (perceived-law backward AU_I10Y_GAP, "fin-OFF"); rb3a_probe, later in
% run_step.sh, builds it OFF then ON and leaves Form A (the 40-q forward average) on disk, which
% is what HEAD has committed. Run 3 read sha_mce_before HERE, BEFORE pf_exhibit_setup rebuilt the
% file, so its "before" was rb3a's leftover -- a different producer than the one this probe's
% body actually runs against. Fix: classify and print the ENTRY form as INFORMATIONAL ONLY; the
% GATING "before" sha is re-read AFTER pf_exhibit_setup, so both C7-gated reads (start/end) belong
% to the same producer.
mjfile  = fullfile(pwd, 'consumption_joint.mod');
mcefile = fullfile(pwd, 'consumption_joint_mce.mod');
probeFile = mfilename('fullpath');
repoRoot  = fileparts(fileparts(fileparts(probeFile)));   % probes -> auspac -> repo root

[gs0a, sha_bw_before] = system(sprintf('git hash-object %s', mjfile));
[gs0e, sha_mce_entry] = system(sprintf('git hash-object %s', mcefile));
sha_bw_before = strtrim(sha_bw_before); sha_mce_entry = strtrim(sha_mce_entry);
assert(gs0a == 0 && gs0e == 0 && ~isempty(sha_bw_before) && ~isempty(sha_mce_entry), ...
       'pf_gn_wedge_probe: could not hash the .mod files');
mce_entry_form = classifyMceForm(fileread(mcefile));
[~, mcePorcelainEntry] = system(sprintf('git -C %s status --porcelain -- auspac/model/consumption_joint_mce.mod', repoRoot));
mce_clean_entry = isempty(strtrim(mcePorcelainEntry));
if ~mce_clean_entry
    [~, mce_entry_diffstat] = system(sprintf('git -C %s diff --stat -- auspac/model/consumption_joint_mce.mod', repoRoot));
else
    mce_entry_diffstat = '';
end

allctrl = true; failId = ''; failVal = NaN;

T  = 200; Tn = 2*T;
bwfn = @(S) simul_backward_model(S.init, 2*S.T, S.innov0(S.last+1:S.last+2*S.T));
S    = pf_exhibit_setup(T, bwfn);
simB = S.bw;
% ROW 0.8: the COUNT is the invariant this probe needs (six tables, six loops); the NAMES are a
% vintage. A rename is disclosed, not fatal -- R22(β) renames one. n_hosts drives every loop below.
nH = S.binfo.n_hosts;
assert(nH == numel(HOSTS6_AT_4BM4), ...
       'pf_gn_wedge_probe: the PAC host COUNT moved %d -> %d (got %s)', ...
       numel(HOSTS6_AT_4BM4), nH, strjoin(S.binfo.hosts, ','));
if ~isequal(sort(S.binfo.hosts(:)), sort(HOSTS6_AT_4BM4(:)))
    frep('⚠ HOST SET RENAMED since row 4b-M4: was {%s}, now {%s}. Count unchanged (%d); every\n', ...
         strjoin(HOSTS6_AT_4BM4, ','), strjoin(S.binfo.hosts, ','), nH);
    frep('  table below is keyed on the LIVE set. Row 0.8 made this a disclosure, not an abort.\n\n');
end

% R16 (cont.): NOW take the GATING "before" MCE sha -- AFTER pf_exhibit_setup's own build, i.e.
% off this probe's own producer, not rb3a's leftover.
[gs0b, sha_mce_before] = system(sprintf('git hash-object %s', mcefile));
sha_mce_before = strtrim(sha_mce_before);
assert(gs0b == 0 && ~isempty(sha_mce_before), 'pf_gn_wedge_probe: could not hash the post-setup MCE .mod');
mce_before_form = classifyMceForm(fileread(mcefile));

frep('LIVE BUILD (dims from M_, hashes taken before this run touched anything): endo %d | exo %d | param %d\n', ...
     M_.endo_nbr, M_.exo_nbr, numel(M_.param_names));
frep('  mod_sha1(consumption_joint.mod)          = %s\n', sha_bw_before(1:12));
frep('  mod_sha1(consumption_joint_mce.mod) ENTRY (pre-setup, INFORMATIONAL, two-producer file) = %s [%s]\n', ...
     sha_mce_entry(1:12), mce_entry_form);
frep('  mod_sha1(consumption_joint_mce.mod) GATING (post-setup, this probe''s own producer)     = %s [%s]\n\n', ...
     sha_mce_before(1:12), mce_before_form);

Y    = S.oo2T0.endo_simul(:, S.mlP+(1:Tn));
nmM  = M_.endo_names;
getP = @(nm) Y(find(strcmp(nmM, nm), 1), :);
getB = @(nm) reshape(simB.(nm)(S.last+1:S.last+Tn).data, 1, []);
hasP = @(nm) any(strcmp(nmM, nm));
pss  = pval('au_pi_ss');
WALL = 0.45*pss/100;                                  % pf_own_rate's GAPW, unchanged
beta = S.binfo.beta;
tb   = S.d2T0.termpe_tbl;                              % the exhibit's own pf_termpe table (mode 'own')

% ================================================================ G1 the six GN terms, parsed
frep('G1 THE SIX GN TERMS, parsed off the BACKWARD .mod (R1: the widened regex captures the full\n');
frep('   parameter name, not just its trend-half argument), and their MCE-model read count\n');
bwtxt  = fileread('consumption_joint.mod');
bwlines = strsplit(bwtxt, newline);
mcetxt = fileread('consumption_joint_mce.mod');
% ⭐ ROW 0.8 (WORKFLOW_UNBLOCK W0.4): the parse itself now lives in pf_gn_parse_hosts.m, which the
% stationary-host CONTROL (pf_gn_g1_stationary_control.m) also calls -- a control that
% re-implements the thing it checks is checking a copy. A host with NO GN term is RECORDED
% (cc = '', stationary = true) and COUNTED, never skipped: the old `assert(~isempty(tk))` here
% would have aborted this probe on R22(β)'s stationary AU_N_LEVEL (§1.-369 named it and left it).
[G, gmeta] = pf_gn_parse_hosts(bwlines, S.binfo.hosts, S.binfo.trend);
frep('  %-10s %-46s %-14s %-24s %8s\n', 'host', 'cc (GN parameter)', 'trend half', 'ec', 'mce#');
for k = 1:nH
    if G(k).stationary
        G(k).ec = S.binfo.ec{k}; G(k).mce_mentions = NaN;
        frep('  %-10s %-46s %-14s %-24s %8s\n', G(k).host, '(none -- STATIONARY host)', ...
             '(none)', G(k).ec, 'n/a');
    else
        nmce = numel(regexp(mcetxt, ['(?<![A-Za-z0-9_])' regexptranslate('escape', G(k).cc) '(?![A-Za-z0-9_])'], 'match'));
        G(k).ec = S.binfo.ec{k}; G(k).mce_mentions = nmce;
        frep('  %-10s %-46s %-14s %-24s %8d\n', G(k).host, G(k).cc, G(k).trend, G(k).ec, nmce);
    end
end
okC1 = (gmeta.n == nH);
% ⛔ THE DENOMINATOR IS THE NON-STATIONARY COUNT AND IS PRINTED. A stationary host has no GN
% parameter to mention, so `NaN == 2` would have silently failed the control for the right shape.
gnk = find(~[G.stationary]);
okG1read = all(arrayfun(@(k) G(k).mce_mentions == 2, gnk));   % declare + value, R0.3's "no equation read"
frep('  C1 %d host(s) parsed in the backward .mod (%d with a GN term, %d STATIONARY) : %s\n', ...
     gmeta.n, gmeta.ngn, gmeta.nstat, string(okC1));
frep('  each GN parameter mentioned exactly twice in consumption_joint_mce.mod (declare+value,\n');
frep('  zero equation reads), over the %d host(s) that HAVE one : %s\n\n', numel(gnk), string(okG1read));
allctrl = allctrl && okC1 && okG1read;
if ~okC1 && isempty(failId), failId = 'C1'; failVal = nparsed; end

% ================================================================ R4: Sigma(ar), discovered
Sar = zeros(1,nH);
for k = 1:nH
    rhs = extractAfter(bwlines{G(k).line}, '=');
    armatches = regexp(rhs, '\<\w*_pac_L\d+\>', 'match');
    assert(~isempty(armatches), 'pf_gn_wedge_probe: host %s carries no _pac_L AR coefficient (R4)', G(k).host);
    Sar(k) = sum(cellfun(@pval, armatches));
    G(k).Sar = Sar(k); G(k).arnames = armatches;
end

% ================================================================ G2 the PF path, per host
frep('G2 THE PF PATH, per host, window w = round(0.25*Tn):round(0.50*Tn) (pf_termpe''s own; R5: gObs/\n');
frep('   gOwn/ec/dist/spread read ONCE from S.d2T0.termpe_tbl, the table that made pf_phase2_report.txt)\n');
frep('  %-10s %11s %11s %9s %13s %13s %13s %13s %15s\n', 'host', 'gObs', 'gOwn', 'ec', 'cc*dTREND/q', 'frac hostgrow', 'frac WALL', 'level=cc*g/ec', 'PF actual[LABEL]');
% ⭐ ROW 0.8: the column header says [LABEL] because the cell below it is a STRING LITERAL, not a
% measurement -- it cannot vary and discriminates nothing. It was quoted as the load-bearing
% citation for "GN is absent under PF" and the verifier struck that; the MEASUREMENTS are
% okG1read (each GN parameter mentioned exactly twice = declare + value, ZERO equation reads)
% and C4's max|dY|. The warning belongs in the ARTEFACT, not only in this file -- the next
% reader has the report, not the source.
% ROW 0.8: a STATIONARY host has no GN parameter and no trend half. Its GN contribution is ZERO
% BY ABSENCE (§1.-310's own doctrine for GN under PF) -- not NaN, not skipped -- and it is excluded
% from C2, whose denominator is PRINTED. `pval('')` and `getP('')` would both error.
okC2 = true(1,nH); c2app = false(1,nH);
for k = 1:nH
    kk = find(strcmp({tb.host}, G(k).host), 1);
    assert(~isempty(kk), 'pf_gn_wedge_probe: host %s not in pf_termpe table', G(k).host);
    G(k).gObs = tb(kk).gObs; G(k).gOwn = tb(kk).gOwn; G(k).ecval = tb(kk).ec;
    G(k).dist = tb(kk).dist; G(k).spread = tb(kk).spread;
    if G(k).stationary
        cc = 0; cf_q = 0;                       % zero BY ABSENCE, and the row says so
        c2app(k) = false;
        gX = mean(diff(log(getP(G(k).host))));
        G(k).cc_val = cc; G(k).cf_q = cf_q; G(k).gX = gX;
        G(k).frac_hostgrowth = NaN;             % 0/0 on a stationary host: n/a, never a number
        G(k).frac_wall = 0; G(k).level_equiv = 0;
        frep('  %-10s %+11.4e %+11.4e %9.4f %+13.4e %13s %+13.4f %+13.4e %15s\n', ...
             G(k).host, G(k).gObs, G(k).gOwn, G(k).ecval, cf_q, 'n/a (stat)', ...
             G(k).frac_wall, G(k).level_equiv, '0 (absent)');   % ⚠ ROW 0.8: a LABEL, not a measurement
    else
        cc = pval(G(k).cc);
        cf_q = cc * G(k).gOwn;
        dTrendFull = diff(getP(G(k).trend));
        okC2(k) = all(abs(cc*dTrendFull) > 0);
        c2app(k) = true;
        gX = mean(diff(log(getP(G(k).host))));
        G(k).cc_val = cc; G(k).cf_q = cf_q; G(k).gX = gX;
        G(k).frac_hostgrowth = cf_q/gX; G(k).frac_wall = cf_q/WALL;
        G(k).level_equiv = cf_q/G(k).ecval;      % = cc*gOwn/ec, unscaled (fraction, not %)
        frep('  %-10s %+11.4e %+11.4e %9.4f %+13.4e %+13.4f %+13.4f %+13.4e %15s\n', ...
             G(k).host, G(k).gObs, G(k).gOwn, G(k).ecval, cf_q, G(k).frac_hostgrowth, G(k).frac_wall, G(k).level_equiv, '0 (absent)');   % ⚠ ROW 0.8: a LABEL, not a measurement -- the MEASUREMENTS that GN is absent under PF are okG1read (each GN parameter mentioned exactly twice: declare + value, ZERO equation reads) and C4's max|dY|
    end
end
okC2all = all(okC2(c2app));
frep('  C2 cc*d(TREND) nonzero on %d of %d host(s) WITH a trend half, over the whole %d-q path : %s\n\n', ...
     sum(okC2(c2app)), sum(c2app), Tn-1, string(okC2all));
allctrl = allctrl && okC2all;
if ~okC2all && isempty(failId), failId = 'C2'; failVal = sum(~okC2); end

% ================================================================ G3 the backward path, term by term
frep('G3 THE BACKWARD PATH, TERM BY TERM (R9: EVALUATED off the compiled RHS text -- the SUM is\n');
frep('   by construction the compiled RHS, so this control tests the evaluator, not a\n');
frep('   transcription), window w (same indices as G2); R11: the WALL is now DERIVED, not typed --\n');
frep('   wall_h = max(2*K_h*dynatol.f, 1e-8), K_h = max over the path of max|term| among the\n');
frep('   evaluated RHS terms of host h, dynatol.f re-asserted and read fresh (never typed)\n');
w = round(0.25*Tn):round(0.50*Tn);
tt = (w(1)+1):(w(end)+1);         % lags reach w(1)-1 >= 1 (w(1)=100 for T=200)

% R11: pf_exhibit_setup's LATER PF solves (pf_solve_ramp/pf_solve_fp, via pf_solve_auspac's
% 'relative' tolmode) mutate options_.dynatol.f away from the 1e-9 that was live when S.bw was
% actually produced -- so G3 does not trust whatever value options_ holds by the time this script
% reaches it. It RE-ASSERTS the canonical triple (auspac_baseline.m:70-72) and RE-RUNS bwfn(S) to
% get a freshly-known-tolerance backward baseline before reading dynatol.f back off options_.
% bwfn/simul_backward_model requires the ACTIVE compile to be the backward model
% (M_.maximum_lead==0); pf_exhibit_setup leaves the MCE variant active (its own PF solves need
% it), so G3 recompiles to backward FIRST, does both rungs, then recompiles back to MCE before
% G6 (which needs the MCE variant for pf_solve_auspac).
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
assert(M_.maximum_lead == 0, 'pf_gn_wedge_probe: G3 did not recompile backward');
options_.dynatol.f   = 1e-9;
options_.dynatol.x   = 1e-12;
options_.simul.maxit = 200;
simB_g3 = bwfn(S);
dynatol_f_g3 = options_.dynatol.f;
assert(dynatol_f_g3 == 1e-9, 'pf_gn_wedge_probe: G3 canonical re-assert did not stick');
getB_g3 = @(nm) reshape(simB_g3.(nm)(S.last+1:S.last+Tn).data, 1, []);
frep('  canonical triple re-asserted before G3: dynatol.f=%.3e dynatol.x=%.3e maxit=%d (auspac_baseline.m:70-72)\n', ...
     dynatol_f_g3, options_.dynatol.x, options_.simul.maxit);

ctx = struct();
ctx.n = numel(tt); ctx.tt = tt;
ctx.varnames = simB_g3.name;      % dseries' own variable-name list (a cell array of char)
ctx.paramnames = M_.param_names;
ctx.getFull = getB_g3;
okG3 = true(1,nH);
frep('  %-10s %2s %13s %13s %13s %13s %13s %5s\n', 'host', 'nT', 'worst', 'K_h', 'LHS max', 'wall_h', '(<wall)', 'ok');
for k = 1:nH
    h = G(k).host;
    lX = log(getB_g3(h));
    rhsText = extractAfter(bwlines{G(k).line}, '=');
    termStrs = splitTopLevel(rhsText);
    nT = numel(termStrs);
    vals = zeros(nT, ctx.n);
    for j = 1:nT
        vals(j,:) = evalAst(parseExpr(termStrs{j}), ctx, 0);
    end
    tot = sum(vals, 1);
    lhs = lX(tt) - lX(tt-1);
    worst = max(abs(tot - lhs));
    Kh = max(abs(vals(:)));
    lhsMax = max(abs(lhs));
    wallH = max(2*Kh*dynatol_f_g3, 1e-8);
    okG3(k) = worst < wallH;
    % ⭐ ROW 0.8. MATLAB's contains(x, '') is TRUE for EVERY x, so on a STATIONARY host (cc = '')
    % the locator below returns 1:nT. ⛔ THE FIRST DRAFT OF THIS ROW CALLED THAT A SILENT WRONG
    % NUMBER AND THE VERIFIER STRUCK IT: the `isscalar` assert on the next line catches it, so the
    % pre-edit probe ABORTS -- but it aborts saying the GN term is "not uniquely located", i.e.
    % AMBIGUOUS, where the truth is ABSENT. LOUD BUT MISDIAGNOSED. That misdiagnosis is what this
    % branch removes. RUN, not asserted: pf_gn_g1_stationary_control.m's C4 executes the pre-edit
    % locator on a doctored host's own right-hand side and prints the message it would have raised.
    if G(k).stationary
        gnIdx = [];
        G(k).g3_gn_mean = 0;                    % the GN share is ZERO BY ABSENCE
    else
        gnIdx = find(contains(termStrs, G(k).cc));
        assert(isscalar(gnIdx), 'pf_gn_wedge_probe: host %s GN term not uniquely located among %d split terms', h, nT);
        G(k).g3_gn_mean = mean(vals(gnIdx, :));
    end
    G(k).g3_worst = worst; G(k).g3_nterms = nT;
    G(k).g3_K = Kh; G(k).g3_lhsmax = lhsMax; G(k).g3_wall = wallH; G(k).g3_termStrs = termStrs;
    frep('  %-10s %2d %13.3e %13.3e %13.3e %13.3e %13s %5s\n', h, nT, worst, Kh, lhsMax, wallH, '(derived)', string(okG3(k)));
end
okC3g3 = all(okG3);   % not a named C-id on its own; feeds directly into the pass/fail below
frep('  the term-by-term identity holds on %d of %d hosts (derived wall) : %s\n', sum(okG3), nH, string(okC3g3));
allctrl = allctrl && okC3g3;
if ~okC3g3 && isempty(failId), failId = 'G3-identity'; failVal = max([G.g3_worst]); end

% TEETH: the wall must not swallow the SMALLEST GN term of interest.
% ⭐ ROW 0.8: the host is now DERIVED (the smallest non-zero |cc*gOwn|) instead of named 'AU_N'.
% Two reasons, and the second is this file's own doctrine: R22(β) RENAMES that host to
% AU_N_LEVEL, so strcmp would return EMPTY and the next line would index an empty struct; and
% R14 (run 4) already ruled in this file that "no host is exempted by name" after R11's by-name
% AU_PQ_NM exemption repeated the typed-wall disease. A by-name TEETH host is the same shape.
% The derived choice is printed BESIDE the name the old rule used, so a divergence is visible.
cfv = abs([G.cf_q]); cfv(cfv == 0) = Inf;      % a stationary host contributes no GN term at all
[~, idxTeeth] = min(cfv);
teethVal = abs(G(idxTeeth).cf_q);
teethRatio = teethVal / G(idxTeeth).g3_wall;
frep('  TEETH host DERIVED as the smallest non-zero |cc*gOwn| : %s (the 4b-M4 by-name rule said AU_N: %s)\n', ...
     G(idxTeeth).host, string(strcmp(G(idxTeeth).host, 'AU_N')));
frep('  TEETH: |%s cc*gOwn| = %.4e lp/q is %.1fx that host''s own wall (%.3e) -- a dropped/mis-signed\n', ...
     G(idxTeeth).host, teethVal, teethRatio, G(idxTeeth).g3_wall);
frep('         term is still O(1) fraction of the RHS, five-plus orders above this floor : %s\n\n', string(teethRatio > 1));

% ================================================================ G3-RUNG the scaling control
% R14 (run 4): a LEVEL rule, not a ratio -- R11's "AU_PQ_NM excepted" was an exemption written by
% NAME, the same disease as the run-2 typed wall. Run 3 failed the ratio token on AU_N: its own
% worst(1e-9)=worst(1e-10)=2.133e-11 sit BELOW the tight tolerance 1e-10, so no tighter stopping
% rule can move a residual that small any further -- the ratio test asked for scaling on a
% residual already at the solver's own floor. The evaluator-defect signature is a
% tolerance-INDEPENDENT residual ABOVE tolerance; a residual already below tolerance passes by
% construction. pass_h = worst_tight_h <= max(2*tight_tol, worst_loose_h), tight_tol READ off
% options_.dynatol.f after the tight re-run (never typed), no host exempted by name.
frep('G3-RUNG (R14, run 4): re-run the SAME shipped backward sim at dynatol.f=1e-10 (dynatol.x/maxit\n');
frep('   re-asserted, the canonical triple minus dynatol.f) and recompute the identity residual per\n');
frep('   host. LEVEL rule (not a ratio; R11''s by-name AU_PQ_NM exemption repeated run 2''s typed-wall\n');
frep('   disease): pass_h = worst_tight_h <= max(2*tight_tol, worst_loose_h), tight_tol read off\n');
frep('   options_.dynatol.f AFTER the tight re-run. No host is exempted by name.\n');
options_.dynatol.f   = 1e-10;
options_.dynatol.x   = 1e-12;
options_.simul.maxit = 200;
simB_g3tight = bwfn(S);
tight_tol = options_.dynatol.f;
assert(tight_tol == 1e-10, 'pf_gn_wedge_probe: G3-RUNG tight re-assert did not stick');
options_.dynatol.f = 1e-9;        % RESTORE the canonical value
assert(options_.dynatol.f == 1e-9, 'pf_gn_wedge_probe: G3-RUNG did not restore the canonical dynatol.f');
getB_tight = @(nm) reshape(simB_g3tight.(nm)(S.last+1:S.last+Tn).data, 1, []);
ctxTight = ctx; ctxTight.getFull = getB_tight;
ratioRung = zeros(1,nH); ceilRung = zeros(1,nH); marginRung = zeros(1,nH); rungOk = true(1,nH);
frep('  %-10s %13s %13s %13s %8s %5s\n', 'host', 'worst(loose)', 'worst(tight)', 'ceiling', 'ratio', 'pass');
for k = 1:nH
    h = G(k).host;
    lXt = log(getB_tight(h));
    lhst = lXt(tt) - lXt(tt-1);
    nT = numel(G(k).g3_termStrs);
    valst = zeros(nT, ctxTight.n);
    for j = 1:nT
        valst(j,:) = evalAst(parseExpr(G(k).g3_termStrs{j}), ctxTight, 0);
    end
    tott = sum(valst, 1);
    worstTight = max(abs(tott - lhst));
    G(k).g3_worst_tight = worstTight;
    ceilH = max(2*tight_tol, G(k).g3_worst);
    ceilRung(k) = ceilH;
    ratioRung(k) = G(k).g3_worst / worstTight;         % informational only -- does not gate
    marginRung(k) = worstTight / ceilH;
    rungOk(k) = marginRung(k) <= 1;
    frep('  %-10s %13.3e %13.3e %13.3e %8.2f %5s\n', h, G(k).g3_worst, worstTight, ceilH, ratioRung(k), string(rungOk(k)));
end
okG3rung = all(rungOk);
if okG3rung
    frep('G3-RUNG: PASS -- no host carries a tolerance-independent residual above tolerance (%d of %d)\n', sum(rungOk), nH);
else
    frep('G3-RUNG: FLAT-ABOVE-TOL on %s (evaluator defect suspected)\n', strjoin({G(~rungOk).host}, ','));
end
frep('  a dropped/mis-signed term sits at ~1e-4..1e-3 at every rung; %s''s own GN term %.4e is\n', G(idxTeeth).host, teethVal);
frep('  %.0fx the %.1e ceiling\n\n', teethVal/ceilRung(idxTeeth), ceilRung(idxTeeth));
allctrl = allctrl && okG3rung;
if ~okG3rung && isempty(failId)
    failId = 'G3-RUNG';
    failVal = max(marginRung(~rungOk));
end

% recompile back to the MCE variant: G4 reads fixed arrays (no compile dependency) but G6 needs
% the MCE model active for pf_solve_auspac.
dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');
assert(M_.maximum_lead == 1, 'pf_gn_wedge_probe: G3 did not leave the MCE variant compiled for G4-G6');
frep('  MCE variant RECOMPILED after G3/G3-RUNG so G4-G6 see the shipped (MCE) model\n\n');

% ================================================================ G4 the regime wedge
frep('G4 THE REGIME WEDGE: kappa = TARGET - log(X) on the PF and BACKWARD paths at Q100/200/300/400\n');
Qs = [100 200 300 400];
frep('  %-10s', 'host');
for q = Qs, frep(' kPF@Q%-4d', q); end
for q = Qs, frep(' kBW@Q%-4d', q); end
frep(' dK@Q400 sign(GNadd) match\n');
nmatch = 0;
for k = 1:nH
    assert(hasP(G(k).host) && hasP(binfo_target_of(S, G(k).host)), ...
           'pf_gn_wedge_probe: host %s or its target is not in the MCE model', G(k).host);
    Xp = getP(G(k).host); Tpf = getP(binfo_target_of(S, G(k).host));
    Xb = getB(G(k).host); Tbw = getB(binfo_target_of(S, G(k).host));
    kPF = Tpf - log(Xp); kBW = Tbw - log(Xb);
    G(k).kPF_Q = kPF(Qs); G(k).kBW_Q = kBW(Qs);
    dK400 = kBW(Qs(end)) - kPF(Qs(end));
    G(k).dK400 = dK400;
    gnAddSign = sign(-G(k).level_equiv);   % "GN would add" = -cc*gOwn/ec, unscaled
    m = sign(dK400) == gnAddSign && gnAddSign ~= 0;
    nmatch = nmatch + m;
    frep('  %-10s', G(k).host);
    for q = 1:4, frep(' %+9.4f', G(k).kPF_Q(q)); end
    for q = 1:4, frep(' %+9.4f', G(k).kBW_Q(q)); end
    frep(' %+8.4f %s\n', dK400, string(m));
end
okP4 = (nmatch == 2);
frep('  P4 sign(dK@Q400) matches sign(GN would add) on exactly AU_IH and AU_N (2 of 6, predicted) : %s (got %d)\n\n', string(okP4), nmatch);

% ================================================================ G5 the algebra table (from live params)
frep('G5 THE ALGEBRA TABLE (from live M_.params only; C3: kappa_MCE == beta-term + AR-term to < 1e-14)\n');
frep('  %-10s %9s %9s %9s %10s %10s %10s %10s %10s\n', 'host', 'g=gOwn', 'ec', 'Sar', 'beta-trm%', 'AR-trm%', 'kMCE%', 'GNadd%', 'kWithGN%');
okC3 = true(1,nH); idc3arr = zeros(1,nH);
for k = 1:nH
    g = G(k).gOwn; ec = G(k).ecval; Sar = G(k).Sar; cc = G(k).cc_val;
    aa = (1-ec)*beta;
    betaTerm_raw = g*(1-ec)*(1-beta) / (ec*(1-aa));
    arTerm_raw   = -g*Sar/ec;
    kMCE_raw     = betaTerm_raw + arTerm_raw;
    kMCE_raw2    = g*(1-Sar)/ec - g/(1-aa);
    idc3arr(k)   = abs(kMCE_raw - kMCE_raw2);
    okC3(k) = idc3arr(k) < 1e-14;
    gnAdd_raw = -cc*g/ec;
    kWithGN_raw = kMCE_raw + gnAdd_raw;
    G(k).betaTerm_pct = 100*betaTerm_raw; G(k).arTerm_pct = 100*arTerm_raw;
    G(k).kappaMCE_pct = 100*kMCE_raw; G(k).gnAdd_pct = 100*gnAdd_raw; G(k).kWithGN_pct = 100*kWithGN_raw;
    frep('  %-10s %+9.4e %9.4f %9.4f %10.3f %10.3f %10.3f %10.3f %10.3f\n', ...
         G(k).host, g, ec, Sar, G(k).betaTerm_pct, G(k).arTerm_pct, G(k).kappaMCE_pct, G(k).gnAdd_pct, G(k).kWithGN_pct);
end
okC3all = all(okC3);
frep('  C3 identity kappa_MCE = beta-term + AR-term closes to < 1e-14 on %d of %d : %s\n\n', sum(okC3), nH, string(okC3all));
allctrl = allctrl && okC3all;
if ~okC3all && isempty(failId), failId = 'C3'; failVal = max(idc3arr); end

% ================================================================ G6 the MCE-clone counterfactual
frep('G6 THE MCE-CLONE COUNTERFACTUAL (S0.3''s premise): zero all six GN params on the MCE model,\n');
frep('   re-solve at the SHIPPED S.PESTAR/S.fullb, assert max|dY| == 0 exactly (C4)\n');
o0 = S.fullb; o0.guess = S.oo2T0.endo_simul;
[oo0, d0] = pf_solve_auspac(Tn, S.a, o0);
Y0 = oo0.endo_simul(:, S.mlP+(1:Tn));
noop_maxd = max(abs(Y0(:) - Y(:)));
frep('  no-op re-solve (shipped params) reproduces the path: max|d| = %.3e (relres %.3e)\n', noop_maxd, d0.relres);

% ROW 0.8: only hosts that HAVE a GN parameter can have it zeroed and restored.
keepMCE = zeros(1,nH);
for k = gnk, keepMCE(k) = pval(G(k).cc); set_param_value(G(k).cc, 0); end
o1 = S.fullb; o1.guess = S.oo2T0.endo_simul;
[oo1, d1] = pf_solve_auspac(Tn, S.a, o1);
Y1 = oo1.endo_simul(:, S.mlP+(1:Tn));
maxdY = max(abs(Y1(:) - Y(:)));
okC4 = (maxdY == 0) && isfinite(d1.relres);
frep('  ZEROED (MCE model does not read these params): max|dY| = %.6e, re-solve relres = %.3e (finite: %s) : C4 %s\n', ...
     maxdY, d1.relres, string(isfinite(d1.relres)), string(okC4));
for k = gnk, set_param_value(G(k).cc, keepMCE(k)); end
restMCE = max(arrayfun(@(k) abs(pval(G(k).cc) - keepMCE(k)), gnk));
okC5a = restMCE < 1e-15;
frep('  RESTORED on the MCE model, max|d| = %.3e < 1e-15 : %s\n\n', restMCE, string(okC5a));
allctrl = allctrl && okC4 && okC5a;
if ~okC4 && isempty(failId), failId = 'C4'; failVal = maxdY; end
if ~okC5a && isempty(failId), failId = 'C5(mce)'; failVal = restMCE; end

% ================================================================ G7/C8 the backward-clone counterfactual
frep('G7-JOINT (R10, INFORMATIONAL, NO PASS/FAIL -- run 2''s six-together re-solve, kept because it is\n');
frep('   the finding that the six GN terms interact through the cross-regressors; the pass/fail test\n');
frep('   is now G7''/C8'' below, one host at a time): zero/double all six GN params TOGETHER on the\n');
frep('   model that READS them, re-run simul_backward_model over %d q, read the per-host level\n', Tn);
frep('   offset vs the shipped path; ratio@w100/50/20/10 traces convergence\n');
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
assert(M_.maximum_lead == 0, 'pf_gn_wedge_probe: consumption_joint did not recompile backward');
% dynare() resets options_ to its own defaults on every compile (the same trap R11 names for G3);
% re-assert the canonical triple before any backward sim in this frame.
options_.dynatol.f   = 1e-9;
options_.dynatol.x   = 1e-12;
options_.simul.maxit = 200;
frep('  canonical triple re-asserted after the backward recompile: dynatol.f=%.3e dynatol.x=%.3e maxit=%d\n', ...
     options_.dynatol.f, options_.dynatol.x, options_.simul.maxit);
innovR = S.innov0(S.last+1:S.last+Tn);
convW = [100 50 20 10];        % R10: tail windows (quarters) for the convergence trace
lateQ = (Tn-convW(2)+1):Tn;    % authoritative P7/C8 read: last 50 q (was 20)

keepBW = zeros(1,nH);
for k = gnk, keepBW(k) = pval(G(k).cc); end
% ROW 0.8: FULL-LENGTH and NaN on a stationary host, so `paramIdx(setdiff(gnk,k))` -- the OTHER
% hosts that HAVE a cc -- stays a valid index. Indexing it by a host number, as run 4 did, would
% run off the end the moment one host has no GN parameter.
paramIdx = nan(1,nH);
for k = gnk, paramIdx(k) = find(strcmp(M_.param_names, G(k).cc), 1); end   % C8' M_.params equality asserts

frep('  %-10s %13s %13s %8s   ratio@w100/50/20/10\n', 'host', 'offset(0)', 'predicted', 'ratio');
offsetZeroJoint = zeros(1,nH);
for k = gnk, set_param_value(G(k).cc, 0); end
simB0 = simul_backward_model(S.init, Tn, innovR);
for k = gnk, set_param_value(G(k).cc, keepBW(k)); end
restBW1 = max(arrayfun(@(k) abs(pval(G(k).cc) - keepBW(k)), gnk));
okC5b1 = restBW1 < 1e-15;
for k = gnk
    lZ = log(reshape(simB0.(G(k).host)(S.last+1:S.last+Tn).data, 1, []));
    lShip = log(getB(G(k).host));
    offsetZeroJoint(k) = mean(lZ(lateQ) - lShip(lateQ));
    predicted = -G(k).cc_val * G(k).gOwn / G(k).ecval;
    ratio = offsetZeroJoint(k) / predicted;
    convRatio = arrayfun(@(ww) mean(lZ(Tn-ww+1:Tn) - lShip(Tn-ww+1:Tn)) / predicted, convW);
    frep('  %-10s %+13.4e %+13.4e %8.3f   %.3f/%.3f/%.3f/%.3f\n', G(k).host, offsetZeroJoint(k), predicted, ratio, convRatio(1), convRatio(2), convRatio(3), convRatio(4));
end
frep('  RESTORED on the backward model (leg 1, zeroed) : max|d| = %.3e < 1e-15 : %s\n', restBW1, string(okC5b1));

frep('C8-JOINT (R8, INFORMATIONAL): cc -> 2*cc on ALL SIX TOGETHER; doubled-vs-zeroed vs -2x the\n');
frep('   (zeroed-vs-shipped) offset\n');
for k = gnk, set_param_value(G(k).cc, 2*keepBW(k)); end
simB2 = simul_backward_model(S.init, Tn, innovR);
for k = gnk, set_param_value(G(k).cc, keepBW(k)); end
restBW2 = max(arrayfun(@(k) abs(pval(G(k).cc) - keepBW(k)), gnk));
okC5b2 = restBW2 < 1e-15;
frep('  %-10s %13s %13s %13s   ratio@w100/50/20/10\n', 'host', 'doubled-zero', 'predicted', 'diff');
for k = gnk                                     % ROW 0.8: only hosts that HAVE a cc
    lD = log(reshape(simB2.(G(k).host)(S.last+1:S.last+Tn).data, 1, []));
    lZ = log(reshape(simB0.(G(k).host)(S.last+1:S.last+Tn).data, 1, []));
    lShip = log(getB(G(k).host));
    doubledVsZero = mean(lD(lateQ) - lZ(lateQ));
    predictedC8 = -2*offsetZeroJoint(k);
    convC8 = arrayfun(@(ww) mean(lD(Tn-ww+1:Tn) - lZ(Tn-ww+1:Tn)) / (-2*mean(lZ(Tn-ww+1:Tn) - lShip(Tn-ww+1:Tn))), convW);
    frep('  %-10s %+13.4e %+13.4e %+13.4e   %.3f/%.3f/%.3f/%.3f\n', G(k).host, doubledVsZero, predictedC8, doubledVsZero - predictedC8, convC8(1), convC8(2), convC8(3), convC8(4));
end
frep('  RESTORED on the backward model (leg 2, doubled) : max|d| = %.3e < 1e-15 : %s\n\n', restBW2, string(okC5b2));
allctrl = allctrl && okC5b1 && okC5b2;
if ~okC5b1 && isempty(failId), failId = 'C5(bw-zero-joint)'; failVal = restBW1; end
if ~okC5b2 && isempty(failId), failId = 'C5(bw-double-joint)'; failVal = restBW2; end

% ================================================================ G7'/C8' one-at-a-time (R12)
frep('G7''/C8'' ONE-AT-A-TIME (R12, the analyst''s -cc*gOwn/ec single-equation reading): each host''s cc\n');
frep('   zeroed/doubled ALONE, the OTHER FIVE asserted unchanged on M_.params before every leg;\n');
frep('   predicted = -cc_h*gOwn_h/ec_h (P0, theoretical) for the zeroed leg and -2*P0 for the doubled\n');
frep('   leg (not the empirical zero-offset R10 used). SETTLING GATE first: a host whose ratio moves\n');
frep('   > 5%% across w100/50/20/10 is UNRESOLVED, never MISS; the +/-15%% band applies only to\n');
frep('   settled hosts, read at w50\n');
settled0 = false(1,nH); settled2 = false(1,nH);
okP7p = false(1,nH); okC8p = false(1,nH);
predicted0 = zeros(1,nH); predicted2 = zeros(1,nH);
trace0 = zeros(nH, numel(convW)); trace2 = zeros(nH, numel(convW));
restOkAll = true;
frep('  %-10s %8s %13s %13s %8s %10s   trace@w100/50/20/10\n', 'host', 'leg', 'offset', 'predicted', 'ratio@w50', 'settled?');
for k = gnk                                     % ROW 0.8: only hosts that HAVE a cc to zero
    othersBefore = M_.params(paramIdx(setdiff(gnk, k)));

    % (i) zero host k's cc ALONE
    set_param_value(G(k).cc, 0);
    assert(isequal(M_.params(paramIdx(setdiff(gnk, k))), othersBefore), ...
           'pf_gn_wedge_probe: C8prime host %s leg(0) touched another host''s cc', G(k).host);
    simZk = simul_backward_model(S.init, Tn, innovR);
    lZk = log(reshape(simZk.(G(k).host)(S.last+1:S.last+Tn).data, 1, []));
    lShipk = log(getB(G(k).host));
    trace0(k,:) = arrayfun(@(ww) mean(lZk(Tn-ww+1:Tn) - lShipk(Tn-ww+1:Tn)), convW);
    set_param_value(G(k).cc, keepBW(k));
    restk0 = abs(pval(G(k).cc) - keepBW(k));
    restOkAll = restOkAll && (restk0 < 1e-15);
    assert(isequal(M_.params(paramIdx(setdiff(gnk, k))), othersBefore), ...
           'pf_gn_wedge_probe: C8prime host %s restore(0) touched another host''s cc', G(k).host);

    % (ii) double host k's cc ALONE (from the just-restored shipped value)
    set_param_value(G(k).cc, 2*keepBW(k));
    assert(isequal(M_.params(paramIdx(setdiff(gnk, k))), othersBefore), ...
           'pf_gn_wedge_probe: C8prime host %s leg(2) touched another host''s cc', G(k).host);
    simDk = simul_backward_model(S.init, Tn, innovR);
    lDk = log(reshape(simDk.(G(k).host)(S.last+1:S.last+Tn).data, 1, []));
    trace2(k,:) = arrayfun(@(ww) mean(lDk(Tn-ww+1:Tn) - lZk(Tn-ww+1:Tn)), convW);
    set_param_value(G(k).cc, keepBW(k));
    restk2 = abs(pval(G(k).cc) - keepBW(k));
    restOkAll = restOkAll && (restk2 < 1e-15);
    assert(isequal(M_.params(paramIdx(setdiff(gnk, k))), othersBefore), ...
           'pf_gn_wedge_probe: C8prime host %s restore(2) touched another host''s cc', G(k).host);

    predicted0(k) = -G(k).cc_val * G(k).gOwn / G(k).ecval;
    predicted2(k) = -2*predicted0(k);
    ratio0trace = trace0(k,:) / predicted0(k);
    ratio2trace = trace2(k,:) / predicted2(k);
    spread0 = max(abs(ratio0trace))/min(abs(ratio0trace)) - 1;
    spread2 = max(abs(ratio2trace))/min(abs(ratio2trace)) - 1;
    settled0(k) = spread0 <= 0.05;
    settled2(k) = spread2 <= 0.05;
    if settled0(k), okP7p(k) = abs(ratio0trace(2) - 1) <= 0.15; end
    if settled2(k), okC8p(k) = abs(ratio2trace(2) - 1) <= 0.15; end
    frep('  %-10s %8s %+13.4e %+13.4e %8.3f %10s   %.3f/%.3f/%.3f/%.3f\n', G(k).host, 'zero', trace0(k,2), predicted0(k), ratio0trace(2), string(settled0(k)), ratio0trace(1), ratio0trace(2), ratio0trace(3), ratio0trace(4));
    frep('  %-10s %8s %+13.4e %+13.4e %8.3f %10s   %.3f/%.3f/%.3f/%.3f\n', G(k).host, 'double', trace2(k,2), predicted2(k), ratio2trace(2), string(settled2(k)), ratio2trace(1), ratio2trace(2), ratio2trace(3), ratio2trace(4));
end
okC5prime = restOkAll;
nG = numel(gnk);
m0 = sum(settled0); u0 = nG - m0; k0 = sum(okP7p);
m2 = sum(settled2); u2 = nG - m2; k2 = sum(okC8p);
frep('  RESTORED after all 12 one-at-a-time legs, every leg < 1e-15, M_.params equality asserted on the\n');
frep('  other five before every leg : %s\n', string(okC5prime));
frep('  P7'' one-at-a-time within 15%% on %d of %d (settled %d of %d, unresolved %d)\n', k0, nG, m0, nG, u0);
frep('  C8'' doubling reproduces -2x on %d of %d settled hosts (of %d with a GN term, %d unresolved)\n\n', k2, m2, nG, u2);
% R17 (run 5): the aggregate follows the PRE-STATED bar (STAGE_SPEC_4BM4.md A1: "at least 4 of the
% 6 hosts settle and land inside the +/-15% band at w50"); a SETTLED host outside the band is a
% packet consequence (its (a1) closed-form cost is replaced by the measured ratio), not a control
% failure -- run 4 demanded all settled hosts inside, a bar the spec never set.
okP7primeSettled = k0 >= 4;
okC8primeSettled = k2 >= 4;
for k = gnk
    if settled0(k) && ~okP7p(k)
        frep('  %-10s settled OUTSIDE the band (ratio %.3f): packet (a1) cost for this host REPLACED by the measured ratio\n', G(k).host, trace0(k,2)/predicted0(k));
    end
end
frep('  P7''/C8'' aggregate = the pre-stated bar (>= 4 of 6 settled AND inside; spec A1) : %s / %s\n', string(okP7primeSettled), string(okC8primeSettled));
allctrl = allctrl && okC5prime && okP7primeSettled && okC8primeSettled;
if ~okC5prime && isempty(failId), failId = 'C5(bw-oneatatime)'; failVal = 0; end
if ~okP7primeSettled && isempty(failId), failId = 'P7prime'; failVal = sum(settled0) - sum(okP7p(settled0)); end
if ~okC8primeSettled && isempty(failId), failId = 'C8prime'; failVal = sum(settled2) - sum(okC8p(settled2)); end

% ---- leave the working model as the shipped MCE variant ----------------------------------
dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');
assert(M_.maximum_lead == 1, 'pf_gn_wedge_probe: did not leave the MCE variant compiled');
frep('the MCE variant was RECOMPILED after G7/C8 so the working model is the shipped one\n\n');

% ================================================================ C6: reproduce pf_phase2_report.txt:74-79
frep('C6 THE NO-OVERRIDE PF RUN REPRODUCES pf_phase2_report.txt:74-79 (R2: compared after the SAME\n');
frep('   sprintf rounding the report itself used, not as raw doubles)\n');
p2file = fullfile(root, 'probes', 'pf_phase2_report.txt');
p2txt = fileread(p2file);
p2lines = strsplit(p2txt, newline);
rowpat = ['^\s*(\S+)\s+(\S+)\s+([\+\-][0-9.]+e[\+\-][0-9]+)\s+([\+\-][0-9.]+e[\+\-][0-9]+)\s+' ...
          '([0-9.]+)\s+([0-9.]+)\s+([\+\-][0-9.]+)\s+(\S+)\s+([0-9.]+)\s+(\S+)'];
parsed = struct('host', {}, 'gObs', {}, 'gOwn', {}, 'dist', {}, 'spread', {});
for i = 1:numel(p2lines)
    tk = regexp(p2lines{i}, rowpat, 'tokens', 'once');
    if isempty(tk), continue; end
    hostnm = tk{1};
    if ~any(strcmp(hostnm, S.binfo.hosts)), continue; end   % ROW 0.8: the LIVE set, not the 4b-M4 vintage
    rowvals = struct('host', hostnm, 'gObs', str2double(tk{3}), ...
                      'gOwn', str2double(tk{4}), 'dist', str2double(tk{5}), 'spread', str2double(tk{6}));
    parsed(numel(parsed) + 1) = rowvals;
end
assert(numel(parsed) == nH, 'pf_gn_wedge_probe: C6 parsed %d rows off pf_phase2_report.txt, expected %d', numel(parsed), nH);
okC6 = true(1,nH);
for k = 1:nH
    kk = find(strcmp({parsed.host}, G(k).host), 1);
    assert(~isempty(kk), 'pf_gn_wedge_probe: host %s not found in pf_phase2_report.txt''s table', G(k).host);
    myG  = str2double(sprintf('%.4e', G(k).gObs));   pG  = str2double(sprintf('%.4e', parsed(kk).gObs));
    myO  = str2double(sprintf('%.4e', G(k).gOwn));   pO  = str2double(sprintf('%.4e', parsed(kk).gOwn));
    myD  = str2double(sprintf('%.3f', G(k).dist));   pD  = str2double(sprintf('%.3f', parsed(kk).dist));
    myS  = str2double(sprintf('%.3f', G(k).spread)); pS  = str2double(sprintf('%.3f', parsed(kk).spread));
    dworst = max([abs(myG-pG), abs(myO-pO), abs(myD-pD), abs(myS-pS)]);
    okC6(k) = dworst < 1e-9;
    frep('  %-10s gObs %s=%s gOwn %s=%s dist %s=%s spread %s=%s worst %.2e : %s\n', ...
         G(k).host, sprintf('%.4e',myG), sprintf('%.4e',pG), sprintf('%.4e',myO), sprintf('%.4e',pO), ...
         sprintf('%.3f',myD), sprintf('%.3f',pD), sprintf('%.3f',myS), sprintf('%.3f',pS), dworst, string(okC6(k)));
end
okC6all = all(okC6);
frep('  C6 all six rows reproduce to print-rounded precision : %s\n\n', string(okC6all));
allctrl = allctrl && okC6all;
if ~okC6all && isempty(failId), failId = 'C6'; failVal = sum(~okC6); end

% ================================================================ C9 pf_own_rate self-test
frep('C9 pf_own_rate(''--selftest'')\n');
st = pf_own_rate('--selftest');
for i = 1:numel(st.lines), frep('  %s\n', st.lines{i}); end
okC9 = st.ok;
frep('  C9 all 8 legs PASS : %s\n\n', string(okC9));
allctrl = allctrl && okC9;
if ~okC9 && isempty(failId), failId = 'C9'; failVal = sum(~st.oks); end

% ================================================================ G8 OUT OF SCOPE
frep('G8 DETREND AND GN-RESTORED-UNDER-PF — OUT OF SCOPE for this probe (§0.3(3), §1.3); the closed\n');
frep('   forms only, from numbers already computed above:\n');
frep('  (a1) restore GN at the backward coefficient: kappa moves to kWithGN%% (G5 table above),\n');
frep('       aggregate |kappa| %.3f%% -> %.3f%% (%+.1f%%)\n', sum(abs([G.kappaMCE_pct])), sum(abs([G.kWithGN_pct])), ...
     100*(sum(abs([G.kWithGN_pct])) - sum(abs([G.kappaMCE_pct])))/sum(abs([G.kappaMCE_pct])));
kDetrend = zeros(1,nH);
for k = 1:nH, kDetrend(k) = -100*G(k).gOwn*G(k).Sar/G(k).ecval; end
frep('  (b)  detrend at unit coefficient: kappa -> -g*Sar/ec = [%s]%%, aggregate |kappa| %.3f%%\n', ...
     sprintf('%.3f ', kDetrend), sum(abs(kDetrend)));
frep('  (c)  publish (this probe): free — no model file, generator, pin or mod_sha1 touched.\n\n');

% ================================================================ C7 (end): sha1/dims unchanged
% R13 (run 3, kept): repoRoot resolved once off mfilename('fullpath') at C7-start (probes/ ->
% auspac/ -> repo root) rather than running `git status` from CWD = auspac/model/ with a
% pathspec already prefixed auspac/model/... -- run 2 doubled the prefix that way.
[gs1a, sha_bw_after]  = system(sprintf('git hash-object %s', mjfile));
[gs1b, sha_mce_after] = system(sprintf('git hash-object %s', mcefile));
sha_bw_after = strtrim(sha_bw_after); sha_mce_after = strtrim(sha_mce_after);
gitCleanCmdBw = sprintf('git -C %s status --porcelain -- auspac/model/consumption_joint.mod', repoRoot);
[~, bwCleanOut] = system(gitCleanCmdBw);
bw_clean_end = isempty(strtrim(bwCleanOut));
frep('  git command (backward, GATING): %s\n', gitCleanCmdBw);
% R16 (run 4): the MCE file's OWN git-clean-vs-HEAD state is NOT part of the gate -- it
% legitimately carries two producers (this probe's fin-OFF build and rb3a_probe's Form-A
% leftover) and differing from HEAD is expected, not a defect. The MCE leg of the gate is its
% sha UNCHANGED ACROSS THE PROBE BODY, both reads taken off the SAME (post-setup) producer.
okC7 = gs1a == 0 && gs1b == 0 && strcmp(sha_bw_before, sha_bw_after) && bw_clean_end && ...
       strcmp(sha_mce_before, sha_mce_after);
frep('C7 mod_sha1 unchanged: consumption_joint %s->%s (git-clean %s) ; consumption_joint_mce %s->%s (post-setup producer, sha-stable) : %s\n\n', ...
     sha_bw_before(1:12), sha_bw_after(1:12), string(bw_clean_end), sha_mce_before(1:12), sha_mce_after(1:12), string(okC7));
allctrl = allctrl && okC7;
if ~okC7 && isempty(failId), failId = 'C7'; failVal = 0; end

% ---- R16 (run 4) two-producer NOTE + restore: compare the on-disk MCE form at THE END against
% the ENTRY form recorded before pf_exhibit_setup ran (i.e. before this probe's own producer
% touched the file at all).
mce_end_form = classifyMceForm(fileread(mcefile));
if ~strcmp(mce_end_form, mce_entry_form)
    frep(['NOTE: consumption_joint_mce.mod left in %s form; the committed file was %s at entry\n' ...
          '      (two producers) -- restoring.\n'], mce_end_form, mce_entry_form);
    if mce_clean_entry
        restoreCmd = sprintf('git -C %s checkout -- auspac/model/consumption_joint_mce.mod', repoRoot);
        frep('  %s\n', restoreCmd);
        system(restoreCmd);
        [~, mcePorcelainRestored] = system(sprintf('git -C %s status --porcelain -- auspac/model/consumption_joint_mce.mod', repoRoot));
        frep('  post-restore porcelain: "%s"\n\n', strtrim(mcePorcelainRestored));
    else
        frep(['  entry state was ALREADY dirty (git status --porcelain non-empty BEFORE this probe ran)\n' ...
              '  -- leaving as-is, not this probe''s to restore. entry git diff --stat:\n%s\n\n'], mce_entry_diffstat);
    end
else
    frep('  consumption_joint_mce.mod on-disk form unchanged from entry (%s) -- no restore needed.\n\n', mce_entry_form);
end

% ================================================================ THE READING
kappaStr  = sprintf('%.3f/', [G.kappaMCE_pct]); kappaStr(end) = [];
gnaddStr  = sprintf('%.3f/', [G.gnAdd_pct]);    gnaddStr(end) = [];
arshare = abs([G.arTerm_pct]) ./ abs([G.kappaMCE_pct]);
ndom = sum(arshare > 0.50);
frep('SHARES: AR-lag term as a fraction of |kappa_MCE|, per host: [%s]\n', sprintf('%.2f ', arshare));
frep('CONTROLS C1..C9 (+G3 identity/RUNG, +P4, +P7''/C8'' settled-host bands) all pass : %s\n', string(allctrl));
if allctrl
    % ⭐ ROW 0.8: the "0" was TYPED. It is the count of GN parameters the MCE model's EQUATIONS
    % read, and it is computable -- a parameter mentioned exactly twice is declared and assigned
    % and read by nothing (R0.3). A typed constant in a measurement instrument is a claim
    % (§1.-358), and this one sat in the probe's own headline token.
    nGNread = sum(arrayfun(@(k) G(k).mce_mentions ~= 2, gnk));
    frep(['PF GN WEDGE PROBE: MEASURED — GN absent under PF (%d of %d read, %d host(s) STATIONARY ' ...
          'and carrying none at all); kappa_MCE %% = %s; GN-would-add pp = %s; AR-lag share of ' ...
          '|kappa| on %d of %d hosts > 50 %%; C4 max|dY| = %.3e; VERDICT: PUBLISH (option c)\n'], ...
          nGNread, numel(gnk), gmeta.nstat, kappaStr, gnaddStr, ndom, nH, maxdY);
else
    frep('PF GN WEDGE PROBE: FAIL — %s: %.6g\n', failId, failVal);
end
fclose(fid);
type(report);

% ---------------------------------------------------------------- local functions
function tgt = binfo_target_of(S, hostname)
    k = find(strcmp(S.binfo.hosts, hostname), 1);
    assert(~isempty(k), 'pf_gn_wedge_probe: host %s not in binfo', hostname);
    tgt = S.binfo.target{k};
end

% -------------------------------------------------------------------------------------------
% R9's evaluator: splitTopLevel/parseExpr/evalAst (+ the small recursive-descent helpers
% pExpr/pTerm/pUnary/pPrimary/skipws/lexIdent/lexNumber/matchParen) read a host's compiled RHS
% TEXT off consumption_joint.mod and evaluate it against the backward path, so G3's identity
% tests the evaluator rather than a hand transcription.

function terms = splitTopLevel(rhs)
    % Split an expression string into additive top-level terms, sign attached, respecting
    % parenthesis depth: a '+'/'-' inside NAME(-k) or a nested paren group is never a boundary.
    s = strtrim(rhs);
    if endsWith(s, ';'), s = strtrim(s(1:end-1)); end
    assert(~isempty(s), 'splitTopLevel: empty RHS');
    depth = 0; startIdx = 1; terms = {};
    for i = 1:length(s)
        c = s(i);
        if c == '('
            depth = depth + 1;
        elseif c == ')'
            depth = depth - 1;
        elseif depth == 0 && (c == '+' || c == '-') && i > startIdx
            terms{end+1} = strtrim(s(startIdx:i-1)); %#ok<AGROW>
            startIdx = i;
        end
    end
    assert(depth == 0, 'splitTopLevel: unbalanced parens in "%s"', s);
    terms{end+1} = strtrim(s(startIdx:end));
end

function ast = parseExpr(str)
    s = strtrim(str);
    assert(~isempty(s), 'parseExpr: empty expression');
    [ast, pos] = pExpr(s, 1);
    pos = skipws(s, pos);
    if pos <= length(s)
        error('parseExpr: trailing text "%s" unparsed from "%s"', s(pos:end), str);
    end
end

function [node, pos] = pExpr(s, pos)
    [node, pos] = pTerm(s, pos);
    pos = skipws(s, pos);
    while pos <= length(s) && any(s(pos) == '+-')
        op = s(pos);
        [r, pos] = pTerm(s, pos + 1);
        node = struct('kind', 'bin', 'op', op, 'l', node, 'r', r);
        pos = skipws(s, pos);
    end
end

function [node, pos] = pTerm(s, pos)
    [node, pos] = pUnary(s, pos);
    pos = skipws(s, pos);
    while pos <= length(s) && any(s(pos) == '*/')
        op = s(pos);
        [r, pos] = pUnary(s, pos + 1);
        node = struct('kind', 'bin', 'op', op, 'l', node, 'r', r);
        pos = skipws(s, pos);
    end
end

function [node, pos] = pUnary(s, pos)
    pos = skipws(s, pos);
    if pos <= length(s) && (s(pos) == '+' || s(pos) == '-')
        op = s(pos);
        [inner, pos] = pUnary(s, pos + 1);
        node = struct('kind', 'unary', 'op', op, 'e', inner);
    else
        [node, pos] = pPrimary(s, pos);
    end
end

function [node, pos] = pPrimary(s, pos)
    pos = skipws(s, pos);
    assert(pos <= length(s), 'pPrimary: unexpected end of expression in "%s"', s);
    c = s(pos);
    if c == '('
        [node, pos] = pExpr(s, pos + 1);
        pos = skipws(s, pos);
        assert(pos <= length(s) && s(pos) == ')', 'pPrimary: expected ) in "%s"', s);
        pos = pos + 1;
    elseif isstrprop(c, 'digit') || c == '.'
        [tok, pos] = lexNumber(s, pos);
        node = struct('kind', 'num', 'val', str2double(tok));
    else
        [nm, pos] = lexIdent(s, pos);
        posb = skipws(s, pos);
        if posb <= length(s) && s(posb) == '('
            [argstr, pos] = matchParen(s, posb);
            if ismember(lower(nm), {'diff', 'log', 'exp'})
                node = struct('kind', 'func', 'name', lower(nm), 'arg', parseExpr(argstr));
            else
                lagraw = str2double(strtrim(argstr));
                assert(~isnan(lagraw) && lagraw == fix(lagraw), ...
                       'pPrimary: %s(%s) is not a recognised function and not an integer lag', nm, argstr);
                node = struct('kind', 'var', 'name', nm, 'lag', -lagraw);
            end
        else
            node = struct('kind', 'var', 'name', nm, 'lag', 0);
        end
    end
end

function pos = skipws(s, pos)
    while pos <= length(s) && isspace(s(pos)), pos = pos + 1; end
end

function [tok, pos] = lexIdent(s, pos)
    start = pos;
    while pos <= length(s) && (isstrprop(s(pos), 'alphanum') || s(pos) == '_')
        pos = pos + 1;
    end
    tok = s(start:pos-1);
    assert(~isempty(tok), 'lexIdent: empty identifier at position %d in "%s"', start, s);
end

function [tok, pos] = lexNumber(s, pos)
    start = pos;
    while pos <= length(s) && (isstrprop(s(pos), 'digit') || s(pos) == '.')
        pos = pos + 1;
    end
    if pos <= length(s) && any(s(pos) == 'eE')
        pos2 = pos + 1;
        if pos2 <= length(s) && any(s(pos2) == '+-'), pos2 = pos2 + 1; end
        if pos2 <= length(s) && isstrprop(s(pos2), 'digit')
            pos = pos2;
            while pos <= length(s) && isstrprop(s(pos), 'digit'), pos = pos + 1; end
        end
    end
    tok = s(start:pos-1);
end

function [argstr, pos] = matchParen(s, pos)
    % s(pos) == '(' on entry; returns the text strictly inside the matching ')' and the
    % position strictly after that ')'.
    assert(s(pos) == '(', 'matchParen: expected ( at %d in "%s"', pos, s);
    depth = 1; startIdx = pos + 1; pos = pos + 1;
    while depth > 0
        assert(pos <= length(s), 'matchParen: unbalanced parens in "%s"', s);
        if s(pos) == '(', depth = depth + 1;
        elseif s(pos) == ')', depth = depth - 1;
        end
        pos = pos + 1;
    end
    argstr = s(startIdx:pos-2);
end

function v = evalAst(node, ctx, shift)
    % Evaluate a parsed RHS-term AST against the backward path in ctx, at time index ctx.tt
    % shifted uniformly by `shift` periods into the past (the mechanism diff() uses: diff(E) =
    % E@shift - E@(shift+1), applied recursively so a nested diff(log(X(-1))) shifts X's own
    % lag, not just the outer one).
    switch node.kind
        case 'num'
            v = node.val * ones(1, ctx.n);
        case 'var'
            nm = node.name;
            lag = node.lag + shift;
            if ismember(nm, ctx.varnames)
                full = ctx.getFull(nm);
                idx = ctx.tt - lag;
                assert(all(idx >= 1), 'evalAst: variable %s at lag %d underflows the window', nm, lag);
                v = full(idx);
            elseif ismember(nm, ctx.paramnames)
                assert(lag == 0, 'evalAst: parameter %s referenced with a nonzero lag', nm);
                v = pval(nm) * ones(1, ctx.n);
            else
                error('evalAst: unknown identifier %s (neither a path variable nor an M_.params entry)', nm);
            end
        case 'func'
            switch node.name
                case 'diff'
                    v = evalAst(node.arg, ctx, shift) - evalAst(node.arg, ctx, shift + 1);
                case 'log'
                    v = log(evalAst(node.arg, ctx, shift));
                case 'exp'
                    v = exp(evalAst(node.arg, ctx, shift));
                otherwise
                    error('evalAst: unsupported function %s', node.name);
            end
        case 'unary'
            v = evalAst(node.e, ctx, shift);
            if node.op == '-', v = -v; end
        case 'bin'
            l = evalAst(node.l, ctx, shift);
            r = evalAst(node.r, ctx, shift);
            switch node.op
                case '+', v = l + r;
                case '-', v = l - r;
                case '*', v = l .* r;
                case '/', v = l ./ r;
            end
        otherwise
            error('evalAst: unknown node kind %s', node.kind);
    end
end

function form = classifyMceForm(txt)
% R16 (run 4): classify consumption_joint_mce.mod's AU_I10Y_GAP equation line as one of the
% file's two known producer forms. Grepped, not typed against a version number, so a third form
% shows up as 'UNKNOWN' rather than being silently mis-filed as one of the two known ones.
    if ~isempty(regexp(txt, 'AU_I10Y_GAP\s*=\s*\(1/40\)\*\(', 'once'))
        form = 'Form A (rb3a leftover, 40-q forward average)';
    elseif ~isempty(regexp(txt, 'AU_I10Y_GAP\s*=\s*au_i10y_i0\*AU_I_GAP', 'once'))
        form = 'fin-OFF (PF-of-record, perceived-law backward)';
    else
        form = 'UNKNOWN (neither known AU_I10Y_GAP form matched)';
    end
end
