% class_table_probe -- ROW 9 (ledger 5.2, research/model_build/dd_twin_port/lean/ROW_5.2.md), tag L48P, PROBE-ONLY:
% no `.mod` edit, no battery owed (the 4c-H1/L36P precedent), NO WALL/PIN/RATCHET added.
%
% WHAT THIS IS: the D-style class table across all THREE regimes (R0/PF/HY), legs down,
% regimes across, scored against auspac/parity/class_bands.txt (WARNINGS, no flag).
%
% ⭐ THE LEG MAP IS shock_legs.m, NOT A SECOND ONE. pf_class_shocks_probe.m and
% hyb_class_shocks_probe.m each carry an AD-HOC 11-leg D-table map (yhat_au/s_gap/pi_au/
% pi_c/piQ/i_10y/i_au/ln_C/ln_IB/ln_X/ln_M) in their OWN namespace, restated from
% class_shocks_probe.m. This row does NOT reuse that map (ROW_5.2.md's own warning: hand-
% mapping it onto the certified legs is how an object mismatch enters, shock_legs.m:20-30).
% Instead it calls shock_legs.m -- THE certified-column -> AUSPAC-object map -- exactly as
% equivalence_battery.m does, and gets PF/HY paths into the SAME shape shock_legs.m already
% consumes (a dseries indexable by variable name and a date range) by constructing a
% dseries from oo.endo_simul via the constructor idiom ALREADY used throughout this
% codebase (shock_run_arm.m: `dseries(X1, last+1, exon)`), rather than inventing a second
% accessor. This is packaging, not a new leg definition.
%
% WHAT IS REUSED, VERBATIM OR BY DIRECT CALL, AND FROM WHERE:
%   - shock_legs.m               THE leg map (certified column -> AUSPAC object), called twice
%                                 (once per date-range convention: backward-offset for R0,
%                                 zero-based for PF/HY) -- same function, same formulas.
%   - shock_defs('class')        THE 12-arm shock table (ROW 5.1).
%   - shock_run_arm.m / shock_base_of.m / the P66 four-pass normalisation
%                                 (equivalence_battery.m:96-152, restated here because that
%                                 file is a SCRIPT and its local logic cannot be called
%                                 cross-file) -- computed ONCE on the BACKWARD model and
%                                 SHARED by R0, PF and HY (all three precedent probes
%                                 recompute this independently and get the SAME numbers by
%                                 construction, since normalisation never touches PF/HY;
%                                 computing it once here is the same result, not a shortcut).
%   - equivalence_battery.m's own peak-vs-horizon (`ph_un`) rule for the R0 column, so R0
%     here can be compared row-for-row against equivalence_report.txt's own CLASS BANDS
%     block (P2). PHQ=0.95, matching that file.
%   - pf_exhibit_setup.m / pf_map_auspac.m / pf_solve_auspac.m / pf_solve_ramp.m, the a.shape
%     per-kind switch (ROW 5.6c), the compile/normalise/solve sequence -- pf_class_shocks_
%     probe.m's (PF) and hyb_class_shocks_probe.m's (HY) own idiom, restated because both
%     are SCRIPTS.
%   - class_bands.txt / band_verdict -- the WARNING-ONLY class-band comparator (ladder row
%     0.2), restated (band_verdict is five lines, in equivalence_battery.m, a SCRIPT).
%
% ⛔ CONSTRAINTS THIS ROW INHERITS, NEVER BREACHED:
%   - inner window Q1-160 ONLY for a PF/HY EXTREMUM (§1.-350: the tail beyond Q160 carries
%     terminal-PE contamination in the FORWARD solves; R0 has no such terminal condition and
%     is NOT truncated -- it uses equivalence_battery.m's own untruncated convention so P2
%     can compare it byte-for-byte against the standing report).
%     ⚠ RV1.7 (2026-10-27): true for the legs WITH a certificate column only; the non-certified R0 legs (the else-branch
%     below) take max over x(1:W) with a BOUNDARY flag. Stated, not changed (changing it would move pinned cells).
%   - a PF/HY leg whose argmax lands on quarter 160 (the window edge) is flagged BOUNDARY,
%     never quoted as a peak (trap 4).
%   - PF/HY numbers are DIFFERENCES (shocked minus no-shock), baseline disclosed; no level
%     exhibit (R9-P).
%   - class bands compute NO pass/fail flag -- INSIDE/OUTSIDE/NA is printed, nothing more.
%   - a y/y band is never applied to a q/q leg (class_bands.txt's own leg-name discipline).
%   - eps_c does not solve under HY (ramp refused, §1.-349 P4) and eps_pQ_nm does not solve
%     under PF (Newton hits maxit, §1.-347/§1.-348 P5) -- both cells print ABSENT with the
%     measured reason, never a fabricated number.
%
% ⭐⭐ THE CAUSE COLUMN IS A CITATION OR IT IS UNATTRIBUTED. For every OUTSIDE band verdict
% this file looks up (in order): a `why` entry in auspac/parity/equivalence_legs.csv keyed
% on (shock,leg); a DEFECT/RULED line in auspac/aux/equivalence_pin.txt keyed the same way;
% a "research/open project issues.md" line naming both the shock and the leg, cited by its
% nearest preceding "### 1.-NNN" header. If none of the three match, the cell prints
% UNATTRIBUTED. Nothing here composes a mechanism from memory (clause 4).
%
% CWD CONTRACT: CWD = auspac/model/, called BY NAME with parity/ and probes/ on the path.
% MATLAB may segfault at teardown after a PF/HY run (§1.-66) -- judge by the report token.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'class_table_probe: CWD must be auspac/model');
root = fileparts(pwd);                                     % auspac/
repo = fileparts(root);                                    % repo root
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
csvdir   = fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv');
pinfile  = fullfile(repo, 'auspac', 'ported', 'CURRENT_IRF_PINS.txt');
report   = fullfile(root, 'probes', 'class_table_report.txt');
regfile  = fullfile(repo, 'research', 'open project issues.md');
% ⚖ ROW P0.1 (= N0.3, register §1.-580): the equivalence battery is RETIRED from every battery. Its legs CSV and
% report are read from the SEALED last run (L135A, model 12468d041339); production's values are certified and fixed,
% so the production comparator column (R88) and the P1 leg-name membership read them unchanged. P2 (below) was a
% reproduction CONTROL against that battery's live R0 column; with its reference retired it is a DISCLOSURE.
retdir   = fullfile(root, 'parity', 'retired_parity_L135A');
legcsvf  = fullfile(retdir, 'equivalence_legs.csv');
eqpinf   = fullfile(root, 'aux', 'equivalence_pin.txt');
cbf      = fullfile(root, 'parity', 'class_bands.txt');
eqreportf= fullfile(retdir, 'equivalence_report.txt');

global M_ options_
allpass = true;
T = 200; W = 160;   % T = solved horizon; W = the INNER WINDOW an extremum may be quoted from (§1.-350)

% ⭐ ROW LS1 (R284, register §1.-921): CT_REGIMES=R0 is the ROW SCREEN's R0 critical-response panel -- the R0 column only, written to its OWN report;
% the record's class_table_report.txt is never opened in this mode, and no PF/HY solve runs (the script returns after the R0 column).
ct_r0only = strcmp(getenv('CT_REGIMES'), 'R0');
if ct_r0only, report = fullfile(root, 'probes', 'class_table_r0_screen.txt'); end
fid  = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC CLASS TABLE PROBE -- ROW 9 (ledger 5.2, register), tag L48P, PROBE-ONLY.\n');
frep('rule: research/lean/ROW_5.2.md. No .mod edit, no battery owed, no wall/pin/ratchet.\n');
frep('legs from shock_legs.m (NOT the ad-hoc 11-leg map); R0 from equivalence_battery.m''s own\n');
frep('ph_un rule; PF/HY solved via pf_class_shocks_probe.m / hyb_class_shocks_probe.m''s idiom.\n');
frep('every PF/HY number is a DIFFERENCE (shocked minus no-shock path), R9-P doctrine.\n');
runStamp = char(datetime('now','Format','yyyy-MM-dd HH:mm:ss'));   % ROW RDP-IRF: one stamp for the report and class_table_paths.csv
frep('run stamp: %s\n\n', runStamp);

% ================================================================ P5 ENTRY SNAPSHOT
[~, sha1raw] = system(sprintf('cd %s && git --no-pager hash-object auspac/model/consumption_joint.mod', repo));
shaEntry = strtrim(sha1raw);
[~, pinEntry] = system(sprintf('cd %s && git --no-pager status --porcelain -- auspac/aux/fx_phase_pin.txt auspac/aux/fx_q1_pos_pin.txt auspac/aux/equivalence_pin.txt', repo));
[~, legEntry] = system(sprintf(['cd %s && git --no-pager status --porcelain -- ' ...
    'auspac/parity/equivalence_legs.csv auspac/parity/biphasic_legs.csv'], repo));

% ==================================================================== THE 12-ARM TABLE
ARMS = shock_defs('class');
nA = numel(ARMS);
IX = readtable(fullfile(csvdir, 'shock_index.csv'), 'TextType', 'string');

% -------------------------------------------------------- BACKWARD MODEL (shared, once)
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
enames = M_.endo_names; xnamesB = M_.exo_names;
[initB, innov0B, exonB, lastB, bdescB] = auspac_baseline(T);
sim0B = auspac_simul_bw(initB, T, innov0B);
rs0   = (lastB+1):(lastB+T);                    % R0's own convention (dates-range), UNCHANGED
[LEGS0, SHADOW0] = shock_legs(rs0);
% ⭐ ROW 11.12 (2026-09-14): CLASS-TABLE-ONLY legs, appended here and NEVER to shock_legs.m (shared with the equivalence battery, whose
% certificate has no 10-year column). The object is monetary_irf.m's own class-band scoring: 4*AU_I10Y_GAP, annualised pp.
CT_ONLY = {'i10y_ann_pp'};
LEGS0(end+1, :) = {'i10y_ann_pp', '4*AU_I10Y_GAP', @(a,b) 4*(a.AU_I10Y_GAP(rs0).data - b.AU_I10Y_GAP(rs0).data)};
frep('BACKWARD NORMALISATION BASELINE (shared by R0/PF/HY, P66''s own machinery): T=%d from %s\n', ...
     T, char(lastB+1));
frep('res_carry ''%s'' / window %d / decay %.3g\n\n', bdescB.res_carry, bdescB.res_window, bdescB.res_decay);

% ------------------------------------------------------------- P66 NORMALISATION, ONCE
IMP = nan(nA,1); SKIP = false(nA,1); NOTE = cell(nA,1); S1B = cell(nA,1); HASCSV = false(nA,1);
CTAB = cell(nA,1);   % certified table per arm (empty if none, e.g. eps_pQ_nm)
UNIT_BRIDGE = 100;
pintxt = fileread(pinfile);
tpq = regexp(pintxt, '--\s*([0-9.]+)pp cost-push eps_pQ_nm', 'tokens', 'once');
assert(~isempty(tpq), 'class_table_probe: cost-push shock size did not parse from the pin file');
pp_target = str2double(tpq{1});
tk = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
assert(~isempty(tk), 'class_table_probe: eps_i shock size did not parse from the pin file');
eps_i_shock = str2double(tk{1});
% ⭐ ROW 7.6: eps_tp's certified Q1, PARSED from the pin block, never typed.
ttp = regexp(pintxt, '100bp term-prem eps_tp: i_10y\s+peak\s*\+([0-9.]+) %/q @Q1', 'tokens', 'once');
assert(~isempty(ttp), 'class_table_probe: the eps_tp i_10y Q1 target did not parse from the pin file');
tp_target = str2double(ttp{1});

for k = 1:nA
    sh = ARMS(k);
    if strcmp(sh.cert, 'eps_tp')
        % ⭐⭐⭐ ROW 7.6. EXACT BY CONSTRUCTION AND THEREFORE ASSERTED, NOT ITERATED: res_AU_TP
        % enters AU_TP_GAP with coefficient 1 and AU_TP_GAP enters AU_I10Y_GAP with coefficient 1
        % (financial.mod:327), so a Q1 residual of `tp_target` IS `tp_target` of Q1 AU_I10Y_GAP.
        % ⛔ THE ASSERTION IS THE POINT. "Exact by construction" is a claim about two coefficients
        % in a .mod file, and this row is the one that PUT one of them there -- so the realised Q1
        % is read BACK OFF THE PATH through shock_base_of and checked, exactly as the two-pass
        % branch below checks its own. If row 7.6's term is ever removed or rescaled, this fires
        % rather than quietly renormalising around it.
        IMP(k) = tp_target;
        [S1B{k}, ~] = shock_run_arm(sh, IMP(k), innov0B, exonB, initB, T, lastB);
        b_tp = shock_base_of(sh.base_kind, S1B{k}, sim0B, rs0, lastB);
        err_tp = abs(b_tp - tp_target) / abs(tp_target);
        assert(err_tp < 0.01, ['class_table_probe ROW 7.6: eps_tp Q1 AU_I10Y_GAP is %.6g against ' ...
               'the pin target %.6g (%.2f%% off). The unit-coefficient chain res_AU_TP -> ' ...
               'AU_TP_GAP -> AU_I10Y_GAP is the ground for normalising by assertion; if it no ' ...
               'longer holds this arm needs the two-pass, not a wider tolerance.'], ...
               b_tp, tp_target, 100*err_tp);
        NOTE{k} = sprintf(['pin target %.4g %%/q on Q1 AU_I10Y_GAP; EXACT by the unit-coefficient ' ...
                           'chain res_AU_TP -> AU_TP_GAP -> AU_I10Y_GAP (ROW 7.6), ASSERTED: ' ...
                           'realised %.6g, err %.4f%%'], tp_target, b_tp, 100*err_tp);
        HASCSV(k) = false;
        continue
    end
    if strcmp(sh.cert, 'eps_eff_bar')
        % ⭐ ROW P0.4 (R93, §1.-584): NO normalisation exists (no shock_index.csv row, no pin block) -- the arm is AUSPAC's own
        % LR2 size, +0.01 on the log level of AU_EFF_L, PERMANENT, the same object as FR-BDF wp736 §5.2.7. Its class rows are SIGN
        % rows only, which survive any rescaling. The realised level shift is read BACK OFF the path and asserted, not trusted.
        IMP(k) = 0.01;
        [S1B{k}, ~] = shock_run_arm(sh, IMP(k), innov0B, exonB, initB, T, lastB);
        d_eff = S1B{k}.AU_EFF_L(rs0).data(end) - sim0B.AU_EFF_L(rs0).data(end);
        assert(abs(d_eff - 0.01) < 1e-10, 'class_table_probe P0.4: eps_eff_bar moved AU_EFF_L by %.6g at T, not 0.01', d_eff);
        NOTE{k} = sprintf('auspac-own size: AU_EFF_L +%.4g PERMANENT (log level), realised %.6g at T, ASSERTED; no certified CSV -- sign rows only (R93)', IMP(k), d_eff);
        HASCSV(k) = false;
        continue
    end
    if strcmp(sh.cert, 'eps_pQ_nm')
        IMP(k) = pp_target / UNIT_BRIDGE;
        NOTE{k} = sprintf('bridged pin shock size: %.4g pp /%d = %.6g (no shock_index.csv row -- no certified CSV, no class band possible)', pp_target, UNIT_BRIDGE, IMP(k));
        [S1B{k}, ~] = shock_run_arm(sh, IMP(k), innov0B, exonB, initB, T, lastB);
        HASCSV(k) = false;
        continue
    end
    HASCSV(k) = true;
    ixr = IX(strcmp(IX.shock, sh.cert), :);
    assert(height(ixr) == 1, 'class_table_probe: shock_index.csv row missing/ambiguous for %s', sh.cert);
    target = ixr.target_size;
    p1 = 1.0; s1try_ok = [];
    while true
        try
            [s1try, ~] = shock_run_arm(sh, p1, innov0B, exonB, initB, T, lastB);
            if all(isfinite(s1try.AU_YER(rs0).data)), s1try_ok = s1try; break; end
        catch
        end
        p1 = p1 / 100;
        if p1 < 1e-8, break; end
    end
    assert(~isempty(s1try_ok), 'class_table_probe: pass-1 probe never returned finite for %s', sh.cert);
    b1 = shock_base_of(sh.base_kind, s1try_ok, sim0B, rs0, lastB) / p1;
    if abs(b1) < 1e-12
        SKIP(k) = true;
        NOTE{k} = sprintf('NORMALISATION BASE %.3e BELOW THE 1e-12 FLOOR (equivalence_battery.m''s own class) -- structural-zero, no leg on ANY regime', b1);
        continue
    end
    scale = target / b1; npass = 1; b2 = b1; normerr = Inf; s1 = s1try_ok;
    while true
        [s1, ~] = shock_run_arm(sh, scale, innov0B, exonB, initB, T, lastB);
        b2 = shock_base_of(sh.base_kind, s1, sim0B, rs0, lastB); npass = npass + 1;
        normerr = abs(b2 - target) / abs(target);
        if normerr < 0.01 || npass >= 4, break, end
        scale = scale * target / b2;
    end
    IMP(k) = scale; S1B{k} = s1;
    NOTE{k} = sprintf('two-pass (P66): b1=%.6g target=%.4g %d pass(es) err %.3f%%', b1, target, npass, 100*normerr);
    C = readtable(fullfile(csvdir, [sh.cert '.csv'])); C = C(C.regime == 0, :);
    C = shock_cert_derived(C);
    CTAB{k} = C;
    frep('ARM %-14s%-3s kind=%-6s exo={%s} impulse=%.8g\n  %s\n', sh.cert, sh.arm, sh.kind, strjoin(sh.exo,','), IMP(k), NOTE{k});
end
frep('\n');

% ============================================================ THE R0 COLUMN (per arm/leg)
% equivalence_battery.m's OWN ph_un rule, restated verbatim (that file is a SCRIPT): a
% certified peak in the last 5% of its own horizon is a PERMANENT shock and is compared at
% the horizon LEVEL, not at a peak (P40 C2). R0 is NEVER truncated to the inner window --
% it has no PE-derived terminal condition, and truncating it would break P2's byte-for-byte
% reproduction of the standing equivalence_report.txt.
PHQ = 0.95;
LEGNAMES = LEGS0(:,1);
nL = size(LEGS0,1);
R0 = struct();   % R0.(cert).(leg) = struct(val, q, ph_un, cert, certq, has_csv)
PATHS = cell(0, 4);   % ROW RDP-IRF (2026-12-05, register §1.-1243): every scored path, written to class_table_paths.csv for the paper's figures (no score reads it)
for k = 1:nA
    sh = ARMS(k);
    R0.(field_key(sh)) = struct();
    if SKIP(k), continue, end
    for j = 1:nL
        cname = LEGNAMES{j};
        if isempty(LEGS0{j,3}), continue, end   % NULL leg, no auspac object
        x = LEGS0{j,3}(S1B{k}, sim0B);
        PATHS(end+1, :) = {field_key(sh), cname, 'R0', x(:)'};   % ROW RDP-IRF
        if HASCSV(k) && ismember(cname, CTAB{k}.Properties.VariableNames)   % ROW 11.12: a CT_ONLY leg has no certificate column
            C = CTAB{k}; cv = C.(cname); HC = height(C);
            [~, cq] = max(abs(cv)); cp = cv(cq); clr = cv(end);
            ph_un = (cq >= PHQ*HC);
            % ROW RV17 (RDP review 2026-12-02, comment 215, D17; register 1.-1237): R0 is scored on ITS OWN extremum over the window W, as MCE and HY are, whatever
            % the certificate's peak quarter; the Q200 level is kept as 'lr' (a long-run read, the D0 probe's business). [superseded: when the certificate peaked
            % late (ph_un) R0 was scored at x(end), its Q200 LEVEL, so D3 compared a long-run level with the other regimes' peaks: the pinned R0 eps_wdr GDP
            % disagreement was that artefact and R0 eps_tot_perm's policy-rate disagreement was hidden by it]
            [~, tq] = max(abs(x(1:W))); tref = x(tq);
            if ph_un, cref = clr; qused = tq;
            else,     cref = cp;  qused = cq;
            end
            % ROW 11.16: AUSPAC's OWN argmax quarter (tq) is carried beside the cert quarter, because
            % R50's lobe rule (§1.-409) asks whether THE AUSPAC's argmax moved, and qused is production's.
            tqq = tq;   % ROW RV17: AUSPAC's own argmax in every case [superseded: NaN when ph_un]
            [lv0, lq0] = lead_lobe(x, W);   % R58b: the LEAD lobe
            R0.(field_key(sh)).(cname) = struct('val', tref, 'q', qused, 'ph_un', ph_un, ...
                'cert', cref, 'certq', cq, 'has_csv', true, 'boundary', (tq==W), 'tq', tqq, 'lead', lv0, 'leadq', lq0, 'lr', x(end));
        else
            [~, tq] = max(abs(x(1:W)));
            [lv0, lq0] = lead_lobe(x, W);   % R58b: the LEAD lobe
            R0.(field_key(sh)).(cname) = struct('val', x(tq), 'q', tq, 'ph_un', false, ...
                'cert', NaN, 'certq', NaN, 'has_csv', false, 'boundary', (tq==W), 'tq', tq, 'lead', lv0, 'leadq', lq0, 'lr', x(end));
        end
    end
end

if ct_r0only   % ROW LS1: the screen's dump, keyed as the full report's headers (cert + arm) and leg names
    frep('CLASS TABLE R0 SCREEN (CT_REGIMES=R0, ROW LS1): the R0 column only, T = %d; MCE and HY NOT RUN\n', T);
    for k = 1:nA
        sh = ARMS(k); fk = field_key(sh); if SKIP(k), continue, end
        for j = 1:nL
            cname = LEGNAMES{j}; if ~isfield(R0.(fk), cname), continue, end
            v = R0.(fk).(cname);
            frep('R0SCREEN | %s%s | %s | %+.6f | %d | %+.6f | %d\n', sh.cert, sh.arm, cname, v.val, v.q, v.lead, v.leadq);
        end
    end
    frep('CLASS TABLE R0 SCREEN: DONE\n'); fclose(fid); return
end
% ================================================================ THE PF COLUMN (per arm/leg)
S0 = pf_exhibit_setup(T);
frep('PF SETUP (pf_exhibit_setup, default shk): %d PAC hosts, beta=%.4f, PESTAR derived once at 2T=%d\n\n', ...
     S0.binfo.n_hosts, S0.binfo.beta, 2*T);
mlP_pf = S0.mlP;
DATE0 = dates('1900Q1'); rsF = DATE0:(DATE0+(T-1));
[LEGSf, SHADOWf] = shock_legs(rsF);
LEGSf(end+1, :) = {'i10y_ann_pp', '4*AU_I10Y_GAP', @(a,b) 4*(a.AU_I10Y_GAP(rsF).data - b.AU_I10Y_GAP(rsF).data)};   % ROW 11.12, CT_ONLY
mk_ds = @(oo) dseries(oo.endo_simul(:, mlP_pf+(1:T))', DATE0, M_.endo_names);
b0pf = S0.fullb; b0pf.guess = S0.ooT0.endo_simul;
[oo0pf, d0pf] = pf_solve_auspac(T, S0.a, b0pf);
okBasePF = d0pf.ok && d0pf.relres < 1e-10;
frep('PF NO-SHOCK REFERENCE: converged %s, relres %.3e : %s\n\n', string(d0pf.ok), d0pf.relres, string(okBasePF));
if ~okBasePF, allpass = false; end
s0_pf = mk_ds(oo0pf);

PF = struct();
for k = 1:nA
    sh = ARMS(k);
    PF.(field_key(sh)) = struct('absent', true, 'reason', '');
    if SKIP(k)
        PF.(field_key(sh)).reason = NOTE{k};
        continue
    end
    a_arm = S0.a;
    a_arm.ishk = find(ismember(S0.xnames, sh.exo));
    assert(numel(a_arm.ishk) == numel(sh.exo), 'class_table_probe: PF %s exo not found', sh.cert);
    assert(all(S0.a.x2p(a_arm.ishk) > 0), 'class_table_probe: PF %s exogenous not mapped (x2p=0)', sh.cert);
    a_arm.shock = IMP(k);
    switch sh.kind
      case 'res',   a_arm.shape = [1; zeros(T-1,1)];
      case 'level', a_arm.shape = ones(T,1);
      case 'decay', a_arm.shape = sh.decay .^ (0:T-1)';
    end
    % ⭐⭐⭐ LEDGER ROW 7.4 (2026-09-12, driver §4 Phase 7): THE FALLBACK ROUTE. The driver asks
    % that this probe's regime columns not read ABSENT, and it asks for that because a table that
    % silently omits its hardest cells OVERSTATES its own coverage -- and D2's INSIDE percentage is
    % computed over the cells that ARE scored, so a refusal FLATTERS the score. Two arms refuse at
    % HEAD and each has a DIFFERENT, ALREADY-RULED reason:
    %
    %   eps_pQ_nm / PF  ok=0 iter=201 relres=2.301e-11 (maxit=200).  ⛔ READ THE RESIDUAL: 2.3e-11
    %     is INSIDE the 1e-10 correctness wall this repo walls on everywhere. The only thing that
    %     failed is `d1.ok`, Dynare's INFINITY-NORM status -- the exact test §1.-95 named as
    %     defective, §1.-115 measured COSTING the principal's ruled convention ("the solve was
    %     finished and correct at iteration 4 and Dynare spent 197 more refusing to say so"), and
    %     §1.-117 / DECISION_RULE_P21-P22 REPLACED with the PER-EQUATION fixed point on the ramp
    %     path. The fallback re-solves through `pf_solve_pereq` -- the ruled route -- and accepts on
    %     the ramp's OWN rule (`pereq_mode` CONVERGED or STALLED) together with the UNCHANGED
    %     `relres < 1e-10` wall.
    %   eps_c / HY      the ramp dies at rung T=100.  Row 5.6i crossed SEED x SOLVER on exactly this
    %     refusal and measured the branch: the SEED `pf_solve_ramp` grow-continues from its rung-50
    %     SHOCKED solve is the operative factor, and `pf_solve_pereq` is EXONERATED -- its cell R2,
    %     the same solver given the CONVERGED no-shock path as a seed, reached `relres 8.140e-16`.
    %     The ramp DISCARDS `opt.guess` (pf_solve_ramp.m:55), so the seed set below never reaches
    %     the solver on that path; the fallback calls `pf_solve_pereq` directly so that it does.
    %
    % ⛔ WHAT IS NOT DONE, AND CLAUSE 4 IS WHY. No tolerance is widened, no `maxit` is raised, no
    %    window is truncated, and no acceptance rule is loosened IN PLACE. `o.pereq = 0` is the
    %    ramp's own setting copied verbatim, and `relres < 1e-10` is the same wall as before.
    % ⛔ IT CANNOT TOUCH A CONVERGING ARM. The branch is reached only after the primary solve has
    %    already refused, so every other arm's numbers are byte-identical to HEAD's.
    % ⚠ AND THE CELL IS LABELLED. A number produced by a different route than its neighbours must
    %    SAY so or the table quietly mixes two objects: the reason string carries FALLBACK-PEREQ.
    b1 = S0.fullb; b1.shock = true; b1.guess = oo0pf.endo_simul;
    [oo1, d1] = pf_solve_auspac(T, a_arm, b1);
    conv = d1.ok && isfinite(d1.relres) && d1.relres < 1e-10;
    route_pf = '';
    % ⭐ ROW N1.10 (2026-09-20, register §1.-487): A SECOND VALID STARTING POINT BEFORE THE PEREQ FALLBACK. MEASURED on battery L107A:
    % eps_pibar_au refused (iter 1 err 0.508 -> iter 2 err 45776 -> the lin_solve dead zone of row 11.15, 201 iterations, relres Inf).
    % It is a NUMERICAL KNIFE EDGE, not economics, and that was TESTED four ways with auspac/probes/mce_supply_diag.m on the SAME
    % compiled model and the SAME 2T terminal: a 1e-10 perturbation of ONE parameter solves it in 2 iterations (relres 1.4e-15);
    % either N1.10 leg switched off solves it in 2; and the as-built model solves it in 2 from the no-shock path re-solved off the
    % 2T seed instead of the T seed. The shock never moves AU_ELS_L, so both N1.10 legs are inert constants along its path.
    % ⛔ NOTHING IS WIDENED: same maxit, same dynatol, same 1e-10 correctness wall. Both no-shock paths solve the SAME problem to
    % ~1e-15, so the arm is still differenced against the ONE reference s0_pf. The route is printed and carried into the table.
    if ~conv && isfield(S0, 'oo2T0')
        why00 = sprintf('ok=%g iter=%g relres=%.3e', d1.ok, d1.iter, d1.relres);
        if ~exist('ooAltPF', 'var')
            bA = S0.fullb; bA.guess = S0.oo2T0.endo_simul; [ooAltPF, dAltPF] = pf_solve_auspac(T, S0.a, bA);
            assert(dAltPF.ok && dAltPF.relres < 1e-10, 'class_table_probe ROW N1.10: the alternative no-shock start did not converge');
        end
        b1r = S0.fullb; b1r.shock = true; b1r.guess = ooAltPF.endo_simul;
        [oo1r, d1r] = pf_solve_auspac(T, a_arm, b1r);
        okr = d1r.ok && isfinite(d1r.relres) && d1r.relres < 1e-10;
        frep('  ROW N1.10 RETRY (PF, %s%s): primary %s -> same solve from the 2T-seeded no-shock path: ok=%g iter=%g relres %.3e => %s\n', ...
             sh.cert, sh.arm, why00, d1r.ok, d1r.iter, d1r.relres, ternary(okr, 'ACCEPTED on the unchanged 1e-10 wall', 'still refused'));
        if okr, oo1 = oo1r; d1 = d1r; conv = true; route_pf = 'RETRY-2TSEED'; end
    end
    if ~conv
        why0 = sprintf('PF REFUSED: ok=%g iter=%g relres=%.3e (maxit=%g)', d1.ok, d1.iter, d1.relres, options_.simul.maxit);
        b2 = S0.fullb; b2.shock = true; b2.guess = oo0pf.endo_simul; b2.pereq = 0;
        [oo1b, d1b] = pf_solve_pereq(T, a_arm, b2);
        okfb = any(strcmp(d1b.pereq_mode, {'CONVERGED', 'STALLED'})) ...
               && isfinite(d1b.relres) && d1b.relres < 1e-10;
        frep('  ROW 7.4 FALLBACK (PF, %s%s): primary %s -> pf_solve_pereq mode %s iter %g relres %.3e => %s\n', ...
             sh.cert, sh.arm, why0, d1b.pereq_mode, d1b.iter, d1b.relres, ternary(okfb, 'ACCEPTED', 'STILL REFUSED'));
        if okfb
            oo1 = oo1b; d1 = d1b; conv = true; route_pf = 'FALLBACK-PEREQ';
        else
            PF.(field_key(sh)).reason = sprintf('%s; fallback pf_solve_pereq %s relres %.3e', ...
                why0, d1b.pereq_mode, d1b.relres);
            continue
        end
    end
    PF.(field_key(sh)).absent = false;
    PF.(field_key(sh)).route = route_pf;
    s1_pf = mk_ds(oo1);
    for j = 1:nL
        cname = LEGNAMES{j}; if isempty(LEGSf{j,3}), continue, end
        x = LEGSf{j,3}(s1_pf, s0_pf);
        PATHS(end+1, :) = {field_key(sh), cname, 'MCE', x(:)'};   % ROW RDP-IRF
        [~, q] = max(abs(x(1:W))); val = x(q);
        [lvp, lqp] = lead_lobe(x, W);   % R58b
        PF.(field_key(sh)).(cname) = struct('val', val, 'q', q, 'boundary', (q==W), 'lead', lvp, 'leadq', lqp);
    end
end
frep('\n');

% ================================================================ THE HY COLUMN (per arm/leg)
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');   % re-assert BACKWARD is current before re-baselining (hyb_class_shocks_probe.m's own order)
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initH, innov0H, exonH, lastH, ~] = auspac_baseline(2*T);
ishkH = find(strcmp(exonH, 'res_AU_I_GAP'));
assert(~isempty(ishkH), 'class_table_probe: res_AU_I_GAP not exogenous of the backward model');
BinitH = zeros(numel(enames), M_.maximum_lag);
for i = 1:numel(enames), BinitH(i,:) = initH{enames{i}}(lastH-M_.maximum_lag+1:lastH).data; end
XallH  = zeros(2*T, numel(xnamesB));
for j = 1:numel(xnamesB), XallH(:,j) = innov0H{xnamesB{j}}.data; end
% ⭐⭐⭐ ROW 11.6 (2026-09-13, register §1.-414): THIS PROBE BUILDS THE HYBRID MODEL IT SCORES.
% Until this row it compiled whatever `consumption_joint_hyb.mod` was on disk, and the only writer
% of that file is hyb_monetary_irf.m -- LAST inside run_pf_battery.m, a different MATLAB process,
% an earlier leg of run_step.sh. So the HY column of the D2/D3 instrument scored whatever the
% previous leg left behind. Row 8.1 met the LOUD form (the PF battery aborted, the stale file
% lacked 8.1's three new exogenous, and pf_map_auspac handed pf_solve_auspac:127 a zero index).
% ⛔ The SILENT form is worse: a COEFFICIENT-ONLY change leaves every name list identical, so
% nothing throws and this column simply scores THE PREVIOUS MODEL -- a wrong number, not a stop.
% ⇒ the coupling is REMOVED rather than detected: same builder, same arguments as the exhibit's,
% and the provenance is printed so the file this column scored is a fact in the report.
bHybCT = build_joint_mce(struct('mode', 'hybrid', 'fin', true));
frep('HY MODEL BUILT HERE (row 11.6; NOT inherited): mode=%s pac=%d fin.on=%d fin.H=%d\n', ...
     bHybCT.mode, bHybCT.pac, bHybCT.fin.on, bHybCT.fin.H);
dynare('consumption_joint_hyb', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
a0h = pf_map_auspac(enames, xnamesB, initH, lastH, BinitH, XallH, ishkH, eps_i_shock);
frep('HY SETUP (hyb_monetary_irf.m idiom): a0.ishk=%d, a0.shock=%.6f, a0.mlP=%d\n\n', a0h.ishk, a0h.shock, a0h.mlP);
mlP_hy = a0h.mlP;
mk_dsH = @(oo) dseries(oo.endo_simul(:, mlP_hy+(1:T))', DATE0, M_.endo_names);
opt = struct('tolmode', 'relative', 'auxinit', true, 'accept_relres', 1e-10);   % HY accept_relres (register 1.-650): rungs judged on the correctness wall (N1.2b/N1.6d)
a0h = pf_emref_attach(a0h, T, opt);   % ROW EM (register §1.-1206): the integral's references from the HY EM-off no-shock path at this horizon (pf_emref_attach)
[oo0hy, d0hy] = pf_solve_ramp(T, a0h, opt);
okBaseHY = d0hy.ok && d0hy.relres < 1e-10;
frep('HY NO-SHOCK REFERENCE: converged %s, relres %.3e : %s\n\n', string(d0hy.ok), d0hy.relres, string(okBaseHY));
if ~okBaseHY, allpass = false; end
hy_no_shock_ramp_failed = isfield(d0hy, 'rampfail');
if hy_no_shock_ramp_failed
    frep('  no-shock reference itself REFUSED at rung T=%d -- NO HY leg is computable at all.\n\n', d0hy.rampfail);
    allpass = false;
end
if ~hy_no_shock_ramp_failed, s0_hy = mk_dsH(oo0hy); end

HY = struct();
for k = 1:nA
    sh = ARMS(k);
    HY.(field_key(sh)) = struct('absent', true, 'reason', '');
    if SKIP(k)
        HY.(field_key(sh)).reason = NOTE{k};
        continue
    end
    if hy_no_shock_ramp_failed
        HY.(field_key(sh)).reason = 'HY REFUSED: shared no-shock reference itself never reached T';
        continue
    end
    a_arm = a0h;
    a_arm.ishk = find(ismember(xnamesB, sh.exo));
    assert(numel(a_arm.ishk) == numel(sh.exo), 'class_table_probe: HY %s exo not found', sh.cert);
    assert(all(a0h.x2p(a_arm.ishk) > 0), 'class_table_probe: HY %s exogenous not mapped (x2p=0)', sh.cert);
    a_arm.shock = IMP(k);
    switch sh.kind
      case 'res',   a_arm.shape = [1; zeros(T-1,1)];
      case 'level', a_arm.shape = ones(T,1);
      case 'decay', a_arm.shape = sh.decay .^ (0:T-1)';
    end
    b1 = opt; b1.shock = true; if d0hy.ok, b1.guess = oo0hy.endo_simul; end
    [oo1, d1] = pf_solve_ramp(T, a_arm, b1);
    % ROW 7.4's fallback, HY side -- the same device and the same clause-4 fence as the PF block
    % above; the ground here is row 5.6i's cell R2 (the ramp discards opt.guess, so the converged
    % no-shock seed must be handed to pf_solve_pereq directly).
    route_hy = '';
    conv = ~isfield(d1, 'rampfail') && d1.ok && isfinite(d1.relres) && d1.relres < 1e-10;
    if ~conv
        if isfield(d1, 'rampfail')
            why0 = sprintf('HY REFUSED: ramp died at rung T=%d (%s)', d1.rampfail, strjoin(cellstr(d1.rungmodes), ' -> '));
        else
            why0 = sprintf('HY REFUSED: ok=%g iter=%g relres=%.3e', d1.ok, d1.iter, d1.relres);
        end
        if ~d0hy.ok
            HY.(field_key(sh)).reason = sprintf('%s; no fallback: the no-shock reference is not converged, so there is no seed', why0);
            continue
        end
        b2 = opt; b2.shock = true; b2.guess = oo0hy.endo_simul; b2.pereq = 0;
        [oo1b, d1b] = pf_solve_pereq(T, a_arm, b2);
        okfb = any(strcmp(d1b.pereq_mode, {'CONVERGED', 'STALLED'})) ...
               && isfinite(d1b.relres) && d1b.relres < 1e-10;
        frep('  ROW 7.4 FALLBACK (HY, %s%s): primary %s -> pf_solve_pereq mode %s iter %g relres %.3e => %s\n', ...
             sh.cert, sh.arm, why0, d1b.pereq_mode, d1b.iter, d1b.relres, ternary(okfb, 'ACCEPTED', 'STILL REFUSED'));
        if okfb
            oo1 = oo1b; d1 = d1b; conv = true; route_hy = 'FALLBACK-PEREQ';
        else
            HY.(field_key(sh)).reason = sprintf('%s; fallback pf_solve_pereq %s relres %.3e', ...
                why0, d1b.pereq_mode, d1b.relres);
            continue
        end
    end
    HY.(field_key(sh)).absent = false;
    HY.(field_key(sh)).route = route_hy;
    s1_hy = mk_dsH(oo1);
    for j = 1:nL
        cname = LEGNAMES{j}; if isempty(LEGSf{j,3}), continue, end
        x = LEGSf{j,3}(s1_hy, s0_hy);
        PATHS(end+1, :) = {field_key(sh), cname, 'HY', x(:)'};   % ROW RDP-IRF
        [~, q] = max(abs(x(1:W))); val = x(q);
        [lvh, lqh] = lead_lobe(x, W);   % R58b
        HY.(field_key(sh)).(cname) = struct('val', val, 'q', q, 'boundary', (q==W), 'lead', lvh, 'leadq', lqh);
    end
end
frep('\n');

% ============================================================= CITATION SOURCES (CAUSE column)
% (a) equivalence_legs.csv `why`, keyed on (shock,leg) -- R0's own database.
LEGCSV = readtable(legcsvf, 'TextType', 'string');
% (b) equivalence_pin.txt DEFECT/RULED lines, keyed on (shock,leg).
pinlines = splitlines(fileread(eqpinf));
% (c) the register, grepped for a line naming BOTH the shock and the leg, cited by its
% nearest preceding "### 1.-NNN" header.
regtxt = fileread(regfile); reglines = splitlines(regtxt);
hdrq = find(~cellfun(@isempty, regexp(reglines, '^### 1\.-\d+', 'once')));

% ---- PRODUCTION verdicts, parsed from the STANDING equivalence_report.txt CLASS BANDS block.
% Needed for the INHERITED/AUSPAC-OWN split (§7.6(3)): "is production ALSO outside this band?" is a
% COMPUTED fact, not an attribution. ⚠ the standing block covers R0's rows only, so a leg absent
% from it yields prod verdict '' and the split is reported UNKNOWN rather than guessed.
PRODMAP = {};
try
    eqtxt0 = fileread(eqreportf);
    cb0 = regexp(eqtxt0, 'CLASS BANDS[^\n]*\n=+\n([\s\S]*?)\n\s*\d+ leg-bands read', 'tokens', 'once');
    if ~isempty(cb0)
        rws = regexp(cb0{1}, ['^\s*(\S+)\s+(\S+)\s+\S+\.\.\S+\s+[-+][0-9.]+ @Q\d+\s+(\S+)' ...
                              '\s+([-+][0-9.]+) @Q(\d+)\s+(\S+)'], 'tokens', 'lineanchors');
        for ii = 1:numel(rws)
            PRODMAP(end+1,:) = {rws{ii}{1}, rws{ii}{2}, sprintf('%s @Q%s', rws{ii}{4}, rws{ii}{5}), rws{ii}{6}};
        end
    end
catch
end
frep('PRODUCTION verdicts parsed from the standing CLASS BANDS block: %d row(s) -- used ONLY for\n', size(PRODMAP,1));
frep('the INHERITED/AUSPAC-OWN split, which is COMPUTED from them, never composed.\n\n');

% ==================================================================== THE TABLE ITSELF
frep('================================================================================\n');
frep('THE D-STYLE CLASS TABLE -- legs down, regimes (R0/PF/HY) across, class_bands.txt WARNINGS\n');
frep('================================================================================\n');
cbtxt = strsplit(fileread(cbf), newline);
n_cited = 0; n_unattr = 0; n_invented = 0; n_inherit = 0; n_unknown = 0; n_opposed = 0;
n_scorable = struct('R0',0,'PF',0,'HY',0); n_unscorable = struct('R0',{{}},'PF',{{}},'HY',{{}});
n_boundary = struct('PF',0,'HY',0);
CBROWS = {};   % for P2: {shock, leg, lo, hi, my_R0_val, my_R0_q, my_verdict}

for k = 1:nA
    sh = ARMS(k);
    fk = field_key(sh);
    frep('\n-- %s%s (%s) --------------------------------------------------------------\n', sh.cert, sh.arm, sh.label);
    if SKIP(k)
        frep('  ALL THREE REGIMES ABSENT: %s\n', NOTE{k});
        n_unscorable.R0{end+1} = sprintf('%s%s: structural-zero base', sh.cert, sh.arm);
        n_unscorable.PF{end+1} = sprintf('%s%s: structural-zero base', sh.cert, sh.arm);
        n_unscorable.HY{end+1} = sprintf('%s%s: structural-zero base', sh.cert, sh.arm);
        continue
    end
    frep('  %-28s %-9s %-24s %-9s %-24s %-9s %-24s\n', 'leg', 'band', 'R0', 'verdict', 'PF', 'verdict', 'HY (verdict)');
    for j = 1:nL
        cname = LEGNAMES{j};
        if isempty(LEGS0{j,3})
            frep('  %-28s NULL LEG (no auspac counterpart, all regimes)\n', cname);
            continue
        end
        % ---- band lookup for this (shock,leg) ----
        lo = NaN; hi = NaN; hasband = false;
        for q = 1:numel(cbtxt)
            ln = strtrim(cbtxt{q}); if isempty(ln) || ln(1) == '#', continue, end
            pp = strtrim(strsplit(ln, '|')); if numel(pp) < 5, continue, end
            if strcmp(pp{1}, sh.cert) && strcmp(pp{2}, cname)
                lo = str2double(pp{3}); hi = str2double(pp{4}); hasband = true; break
            end
        end
        % ---- R0 ----
        r0s = ''; r0v = 'NA';
        if isfield(R0.(fk), cname)
            m = R0.(fk).(cname); n_scorable.R0 = n_scorable.R0 + 1;
            % ⚠ m.q is the CERTIFICATE's argmax quarter (equivalence_battery's own convention),
            % NOT AUSPAC's own. Labelled as such so the column is not misread as a twin peak.
            % ROW 11.16: `AUSPAC-qN` = AUSPAC's own argmax quarter (read by check_three_regime's R50 test).
            qtag = ternary(m.ph_un, sprintf('Q%d(cert-q,horizon)', m.q), sprintf('Q%d(cert-q,auspac-q%d)', m.q, m.tq));
            r0s = sprintf('%+9.4f @%s', m.val, qtag);
            if hasband, r0v = band_verdict(m.val, lo, hi); end
        else
            n_unscorable.R0{end+1} = sprintf('%s%s/%s: not computed (SKIP)', sh.cert, sh.arm, cname);
            r0s = '(not computed)';
        end
        % ---- PF ----
        pfs = ''; pfv = 'NA';
        if PF.(fk).absent
            pfs = sprintf('ABSENT (%s)', PF.(fk).reason);
            n_unscorable.PF{end+1} = sprintf('%s%s: %s', sh.cert, sh.arm, PF.(fk).reason);
        elseif isfield(PF.(fk), cname)
            m = PF.(fk).(cname); n_scorable.PF = n_scorable.PF + 1;
            % ROW 7.4: a cell solved by the fallback route SAYS so, in the cell, every time.
            bnd = [ternary(m.boundary, ' BOUNDARY', '') ...
                   ternary(isfield(PF.(fk),'route') && ~isempty(PF.(fk).route), ' FB-PEREQ', '')];
            if m.boundary, n_boundary.PF = n_boundary.PF + 1; end
            pfs = sprintf('%+9.4f @Q%-3d%s', m.val, m.q, bnd);
            if hasband, pfv = band_verdict(m.val, lo, hi); end
        else
            pfs = '(no auspac object)'; n_unscorable.PF{end+1} = sprintf('%s%s/%s: no auspac object', sh.cert, sh.arm, cname);
        end
        % ---- HY ----
        hys = ''; hyv = 'NA';
        if HY.(fk).absent
            hys = sprintf('ABSENT (%s)', HY.(fk).reason);
            n_unscorable.HY{end+1} = sprintf('%s%s: %s', sh.cert, sh.arm, HY.(fk).reason);
        elseif isfield(HY.(fk), cname)
            m = HY.(fk).(cname); n_scorable.HY = n_scorable.HY + 1;
            bnd = [ternary(m.boundary, ' BOUNDARY', '') ...
                   ternary(isfield(HY.(fk),'route') && ~isempty(HY.(fk).route), ' FB-PEREQ', '')];
            if m.boundary, n_boundary.HY = n_boundary.HY + 1; end
            hys = sprintf('%+9.4f @Q%-3d%s', m.val, m.q, bnd);
            if hasband, hyv = band_verdict(m.val, lo, hi); end
        else
            hys = '(no auspac object)'; n_unscorable.HY{end+1} = sprintf('%s%s/%s: no auspac object', sh.cert, sh.arm, cname);
        end
        bandtxt = ternary(hasband, sprintf('%s..%s', num2str(lo), num2str(hi)), '(no band)');
        frep('  %-28s %-9s %-24s %-9s %-24s %-9s %-24s\n', cname, bandtxt, r0s, r0v, pfs, pfv, [hys ' (' hyv ')']);
        frep('      LEAD: R0 %s | PF %s | HY %s\n', leadstr(R0, fk, cname), leadstr(PF, fk, cname), leadstr(HY, fk, cname));   % R58b
        % ---- production's own verdict on this band (for the INHERITED/OWN split) ----
        prodv = ''; prods = '(not in the standing block)';
        if ~isempty(PRODMAP)
            ixp = find(strcmp(PRODMAP(:,1), sh.cert) & strcmp(PRODMAP(:,2), cname), 1);
            if ~isempty(ixp), prods = PRODMAP{ixp,3}; prodv = PRODMAP{ixp,4}; end
        end
        % ---- CAUSE, only for OUTSIDE ----------------------------------------------------
        % ⛔ CORRECTED 2026-09-07 BEFORE LANDING. The first build cited equivalence_legs.csv's
        % `why` for EVERY outside verdict and reported 64 of 64 CITED, 0 UNATTRIBUTED. That was a
        % CATEGORY ERROR: `why` explains the leg's PARITY verdict (AUSPAC against the CERTIFICATE),
        % while a class-band OUTSIDE is AUSPAC against the REFERENCE MODELS. Different questions --
        % and it produced e.g. `exports_pct` OUTSIDE in all three regimes with the cause reading
        % "inside the certificate band". A citation that is ALWAYS available discriminates nothing.
        % ⇒ the split below is COMPUTED from the PRODUCTION verdict already in this table, which is
        % also what SYNTHESIS §7.6(3) asks for (inherited vs own), and a citation is DEMANDED ONLY
        % where the miss is AUSPAC's OWN.
        verds = struct('R0', r0v, 'PF', pfv, 'HY', hyv);
        for rg = {'R0','PF','HY'}
            rgn = rg{1};
            if ~strcmp(verds.(rgn), 'OUTSIDE'), continue; end
            % ⛔ CORRECTED 2026-09-07 ON THE VERIFIER READ: "both OUTSIDE" does NOT imply AUSPAC
            % reproduces production. They can be outside on OPPOSITE SIDES (measured: eps_s/
            % policy_rate_ann_pp AUSPAC +0.2088 above hi against production -0.3615 below lo), or
            % outside the same side with OPPOSITE SIGNS. INHERITED now requires SAME SIDE and same
            % sign; otherwise it is OPPOSED, which is an AUSPAC-own miss of the worst kind, not an
            % inherited one. The side is COMPUTED from the band, never asserted.
            switch rgn, case 'R0', tvs = r0s; case 'PF', tvs = pfs; otherwise, tvs = hys; end
            tv = NaN; if ~isempty(regexp(tvs, '[-+][0-9.]+', 'once')), tv = str2double(regexp(tvs, '[-+][0-9.]+', 'match', 'once')); end
            pv = NaN; if ~isempty(regexp(prods, '[-+][0-9.]+', 'once')), pv = str2double(regexp(prods, '[-+][0-9.]+', 'match', 'once')); end
            sideT = ''; sideP = '';
            if hasband && isfinite(tv), sideT = ternary(tv > hi, 'ABOVE', ternary(tv < lo, 'BELOW', 'IN')); end
            if hasband && isfinite(pv), sideP = ternary(pv > hi, 'ABOVE', ternary(pv < lo, 'BELOW', 'IN')); end
            samesign = isfinite(tv) && isfinite(pv) && (sign(tv) == sign(pv));
            if isempty(prodv)
                n_unknown = n_unknown + 1;
                frep('      CAUSE[%s]: SPLIT UNKNOWN -- production''s verdict on this band is not in the standing CLASS BANDS block %s, so INHERITED-vs-AUSPAC-OWN cannot be computed and is NOT guessed.\n', rgn, prods);
            elseif strcmp(prodv, 'OUTSIDE') && ~(strcmp(sideT, sideP) && samesign)
                n_opposed = n_opposed + 1;
                frep('      CAUSE[%s]: ⛔ OPPOSED -- production is also OUTSIDE (%s) but NOT the same miss: auspac %s the band, production %s it%s. "Both outside" does NOT make this inherited; AUSPAC does NOT reproduce production here. AUSPAC-OWN of the worst kind.\n', ...
                     rgn, prods, sideT, sideP, ternary(samesign, '', ', and their SIGNS DIFFER'));
            elseif strcmp(prodv, 'OUTSIDE')
                % production is outside the same band: the miss is INHERITED, and that is a
                % COMPUTED fact from this table's own PRODUCTION column, not an attribution.
                n_inherit = n_inherit + 1;
                frep('      CAUSE[%s]: INHERITED -- production (cert) is OUTSIDE the SAME SIDE of this band (%s; both %s, same sign). COMPUTED from the PRODUCTION column and the band, not cited: AUSPAC reproduces production''s miss, so it is a ticket, not a auspac stage (§7.6(3)).\n', rgn, prods, sideT);
            else
                % production INSIDE, AUSPAC OUTSIDE: the miss is the AUSPAC'S OWN and needs a citation.
                % ⛔ CORRECTED ON THE VERIFIER READ: find_cause is keyed on (shock,leg) ONLY, so a
                % PF/HY miss was being cited to R0's PARITY `why`. That is the same category error
                % one level down. A citation drawn from an R0-only source may be quoted for R0; for
                % PF/HY it is marked REGIME-UNSPECIFIC so no reader mistakes it for a PF/HY cause.
                [ctxt, csrc] = find_cause(sh.cert, cname, LEGCSV, pinlines, reglines, hdrq);
                if ~isempty(ctxt) && ~strcmp(rgn, 'R0')
                    ctxt = sprintf('[REGIME-UNSPECIFIC: this source is R0-only and does not speak to %s] %s', rgn, ctxt);
                end
                if isempty(ctxt)
                    n_unattr = n_unattr + 1;
                    frep('      CAUSE[%s]: AUSPAC-OWN, UNATTRIBUTED (production INSIDE at %s; no equivalence_pin.txt row or register line names both %s and %s)\n', rgn, prods, sh.cert, cname);
                else
                    n_cited = n_cited + 1;
                    frep('      CAUSE[%s]: AUSPAC-OWN -- [%s] %s\n', rgn, csrc, wraptxt(ctxt, 100, 16));
                end
            end
        end
        if hasband
            CBROWS(end+1,:) = {sh.cert, cname, lo, hi, r0v}; %#ok<AGROW>
        end
    end
end
frep('\n');

% ==================================================================== P1: LEG SET IDENTITY
[LEGS_chk, ~] = shock_legs(rs0);
p1_names = LEGS_chk(:,1);
eqtxt = fileread(eqreportf);
blk = regexp(eqtxt, 'EPS_I —[^\n]*\n=+\n([\s\S]*?)\n=+\n', 'tokens', 'once');
p1_battery_names = {};
if ~isempty(blk)
    % bound leading whitespace to <=4 chars: a genuine leg row is printed at 2 leading
    % spaces (%-30s); a "tiers missed"/decomposition CONTINUATION line wraps at ~30-38
    % spaces and can otherwise false-match a fragment like "imports +0.033" as a leg name.
    rows = regexp(blk{1}, '^\s{1,4}(\S+)\s+[-+][0-9.]', 'tokens', 'lineanchors');
    for ii = 1:numel(rows), p1_battery_names{end+1} = rows{ii}{1}; end %#ok<AGROW>
end
% ROW 11.12: shock_legs' legs must be the table's PREFIX, and every extra leg must be on CT_ONLY (no unintended leg can ride in).
p1_pass = numel(LEGNAMES) >= numel(p1_names) && isequal(p1_names(:), LEGNAMES(1:numel(p1_names))) && ...
          all(ismember(LEGNAMES(numel(p1_names)+1:end), CT_ONLY)) && ~isempty(p1_battery_names) && ...
          all(ismember(p1_battery_names, p1_names));
frep('P1 %s -- the table''s leg set is shock_legs.m''s own LEGS(:,1) (%d legs), and every leg\n', pf(p1_pass), nL);
frep('   name parsed out of equivalence_report.txt''s EPS_I block (%d names) is a MEMBER of it.\n\n', numel(p1_battery_names));
if ~p1_pass, allpass = false; end

% ==================================================================== P2: CB REPRODUCTION
cbparsed = regexp(eqtxt, 'CLASS BANDS[^\n]*\n=+\n([\s\S]*?)\n\s*\d+ leg-bands read', 'tokens', 'once');
p2_pass = true; p2_n = 0; p2_mismatch = {}; p2_skipped = {};
if isempty(cbparsed)
    p2_pass = false;
    frep('P2 FAIL -- could not locate/parse the CLASS BANDS block in equivalence_report.txt\n\n');
else
    reportrows = regexp(cbparsed{1}, '^\s*(\S+)\s+(\S+)\s+\S+\.\.\S+\s+([-+][0-9.]+) @Q(\d+)\s+(\S+)', 'tokens', 'lineanchors');
    for ii = 1:numel(reportrows)
        rr = reportrows{ii}; rsh = rr{1}; rleg = rr{2}; rval = str2double(rr{3}); rq = str2double(rr{4}); rverd = rr{5};
        ix = find(strcmp(CBROWS(:,1), rsh) & strcmp(CBROWS(:,2), rleg), 1);
        if isempty(ix), p2_skipped{end+1} = sprintf('%s/%s', rsh, rleg); continue, end
        p2_n = p2_n + 1;
        fk = field_key_of(rsh, ARMS);
        if isempty(fk) || ~isfield(R0.(fk), rleg), continue, end
        mm = R0.(fk).(rleg);
        dval = abs(mm.val - rval); vmatch = strcmp(CBROWS{ix,5}, rverd);
        if dval > 1e-4 || ~vmatch
            p2_pass = false;
            p2_mismatch{end+1} = sprintf('%s/%s: mine %+.6f [%s] vs report %+.6f @Q%d [%s] (|diff|=%.3e)', ...
                rsh, rleg, mm.val, CBROWS{ix,5}, rval, rq, rverd, dval); %#ok<AGROW>
        end
    end
end
frep('P2 DISCLOSURE (a RETIRED control, row P0.1 §1.-580) %s -- my R0 column against the SEALED L135A CLASS BANDS block:\n', pf(p2_pass));
frep('   the reference instrument no longer runs, so a mismatch here is DRIFT SINCE L135A (the model moved), not a failed control.\n');
frep('   %d rows compared row-for-row (value to 1e-4, verdict string); %d mismatch(es)\n', p2_n, numel(p2_mismatch));
for ii = 1:numel(p2_mismatch), frep('   MISMATCH: %s\n', p2_mismatch{ii}); end
if ~isempty(p2_skipped)
    frep('   ⚠ DISCLOSED, not silent: %d standing row(s) had no counterpart in my band set and were\n', numel(p2_skipped));
    frep('     NOT compared -- %s. A skipped row is not a matching row.\n', strjoin(p2_skipped, ', '));
end
frep('\n');

% ==================================================================== P3: INNER WINDOW
frep('P3 -- every PF/HY extremum quoted above is argmax over Q1-%d ONLY; a leg whose argmax\n', W);
frep('   lands on Q%d is flagged BOUNDARY, not a peak (trap 4, §1.-350). PF boundary count = %d;\n', W, n_boundary.PF);
frep('   HY boundary count = %d. R0 is UNTRUNCATED for every leg with a certificate column (equivalence_battery.m''s own\n', n_boundary.HY);
frep('   convention, so P2 can reproduce the standing report byte-for-byte); an R0 leg WITHOUT a certificate column (eps_pQ_nm,\n');
frep('   eps_tp, eps_eff_bar and every i10y_ann_pp cell) takes its argmax over Q1-%d and is flagged BOUNDARY at Q%d like PF/HY\n', W, W);
frep('   (text corrected at row RV1.7, 2026-10-27; the computation is unchanged).\n\n');

% ==================================================================== P4: CAUSE COUNTS
frep('P4 ⭐⭐ CONTROL -- CAUSE COLUMN, split as SYNTHESIS §7.6(3) asks:\n');
frep('   INHERITED (production ALSO outside the band -- COMPUTED, not cited) : %d\n', n_inherit);
frep('   OPPOSED (production also outside but the OTHER side/sign -- auspac-own) : %d\n', n_opposed);
frep('   AUSPAC-OWN, CITED (production INSIDE; citation printed)              : %d\n', n_cited);
frep('   AUSPAC-OWN, UNATTRIBUTED (production INSIDE; no citation found)      : %d\n', n_unattr);
frep('   SPLIT UNKNOWN (production not in the standing block; NOT guessed)   : %d\n', n_unknown);
frep('   INVENTED (a mechanism composed here rather than cited)             : %d\n', n_invented);
% ⚠ the historical figure must count EVERY outside cell the first build cited, which includes
% the 7 now re-classed OPPOSED -- omitting them printed 57 against the row file's 64.
frep('   ⚠ THE FIRST BUILD OF THIS PROBE REPORTED %d CITED / 0 UNATTRIBUTED by quoting\n', n_inherit + n_opposed + n_cited + n_unattr + n_unknown);
frep('   equivalence_legs.csv''s `why` for EVERY outside verdict. That column answers auspac-vs-\n');
frep('   CERTIFICATE and a class band asks auspac-vs-REFERENCE-MODELS: a citation that is always\n');
frep('   available discriminates nothing, and it produced an OUTSIDE whose cause read "inside\n');
frep('   the certificate band". Corrected before landing; UNATTRIBUTED is now a real outcome.\n');
frep('   (INVENTED must be 0 by construction -- every printed cause is either a citation lookup\n');
frep('   hit or the literal string UNATTRIBUTED; nothing here composes a mechanism from memory).\n\n');
p4_pass = (n_invented == 0);
if ~p4_pass, allpass = false; end

% ==================================================================== P6: COVERAGE
frep('P6 ⚠ MEASURED -- per-regime coverage (scorable legs / total possible cells, and WHY each\n');
frep('   unscorable one is not):\n');
frep('   R0: %d scorable; %d unscorable\n', n_scorable.R0, numel(n_unscorable.R0));
for ii = 1:numel(n_unscorable.R0), frep('       %s\n', n_unscorable.R0{ii}); end
frep('   PF: %d scorable; %d unscorable\n', n_scorable.PF, numel(n_unscorable.PF));
for ii = 1:numel(n_unscorable.PF), frep('       %s\n', n_unscorable.PF{ii}); end
frep('   HY: %d scorable; %d unscorable\n', n_scorable.HY, numel(n_unscorable.HY));
for ii = 1:numel(n_unscorable.HY), frep('       %s\n', n_unscorable.HY{ii}); end
frep('\n');

% ==================================================================== P5: NO NEW SURFACE
[~, sha1rawX] = system(sprintf('cd %s && git --no-pager hash-object auspac/model/consumption_joint.mod', repo));
shaExit = strtrim(sha1rawX);
[~, dynstat] = system(sprintf('cd %s && git --no-pager status --porcelain -- archive', repo));
[~, pinExit] = system(sprintf('cd %s && git --no-pager status --porcelain -- auspac/aux/fx_phase_pin.txt auspac/aux/fx_q1_pos_pin.txt auspac/aux/equivalence_pin.txt', repo));
[~, legExit] = system(sprintf(['cd %s && git --no-pager status --porcelain -- ' ...
    'auspac/parity/equivalence_legs.csv auspac/parity/biphasic_legs.csv'], repo));
% ⭐⭐⭐ ROW 7.4 (2026-09-12): THE HARDCODED MODEL HASH IS REMOVED, AND IT IS EXACTLY THE HAZARD
% CLAUDE.md NAMES ("Never hardcode pin values into scripts or doc headers ... hardcoded baselines
% have silently decoupled from the model at least three times").
% P5's INVARIANT is that THIS PROBE MOVES NOTHING -- entry == exit. The literal `737d70bf9331` was
% row 5.2's model at row 5.2's vintage, and freezing it turned "the probe is clean" into "the model
% has not changed since 2026-09-07", which is a DIFFERENT CLAIM and one no probe should make. Row
% 7.6 legitimately moved the model (`+AU_TP_GAP`) and P5 duly read FAIL with entry == exit and
% every other leg green -- a false alarm that would have to be adjudicated at every future landing.
% ⇒ the invariant is asserted, the hash is PRINTED as provenance, and the vintage literal is kept
%   in the message as HISTORY so the change is visible rather than erased.
% ⭐⭐⭐ ROW 11.7 (2026-09-13, register §1.-414): THE FIFTH CONJUNCT IS GONE FROM THE VERDICT.
% `isempty(strtrim(legExit))` demanded that equivalence_legs.csv / biphasic_legs.csv be CLEAN
% RELATIVE TO HEAD. That is a statement about the WORKING TREE, not about this probe, and those two
% csvs are rewritten by the shock and equivalence batteries EARLIER in run_step.sh -- so on any
% battery carrying a live .mod change that moves a scored leg it read 0 and P5 FAILED BY
% CONSTRUCTION, tripping clause 4 on every Phase 8-11 row there will ever be. Measured on the
% archived L51A and L70A tables: entry == exit (the invariant HELD) while conjunct 5 read 0.
% ⛔ THIS IS ROW 7.4's DEFECT ONE CONJUNCT OVER -- that row removed a frozen model hash from this
%    same control because it "turned 'the probe is clean' into 'the model has not changed since
%    2026-09-07', which is a DIFFERENT CLAIM and one no probe should make".
% ⇒ row 7.4's own remedy: the INVARIANT is asserted, the tree state is PRINTED as provenance.
p5_pass = strcmp(shaEntry, shaExit) && ...
          isempty(strtrim(dynstat)) && strcmp(strtrim(pinEntry), strtrim(pinExit)) && ...
          strcmp(strtrim(legEntry), strtrim(legExit));
frep(['P5 %s -- mod_sha1 entry=%s exit=%s (EQUAL: this probe moved nothing -- the invariant.\n' ...
      '   The value is PRINTED, not walled: row 5.2''s frozen 737d70bf9331 was removed at row 7.4\n' ...
      '   because row 7.6 legitimately moved the model and a frozen literal turned "the probe is\n' ...
      '   clean" into "the model has not changed since 2026-09-07"); archive/ clean: %d;\n'], ...
     pf(p5_pass), shaEntry(1:12), shaExit(1:12), isempty(strtrim(dynstat)));
frep('   pin files (fx_phase/fx_q1_pos/equivalence_pin) byte-identical entry->exit: %d;\n', strcmp(strtrim(pinEntry), strtrim(pinExit)));
% ROW 11.7: print what is TESTED (the invariant, computed since row 5.2 but never printed) ...
frep('   equivalence_legs.csv/biphasic_legs.csv UNCHANGED BY THIS PROBE (entry==exit, THE INVARIANT): %d\n', ...
     strcmp(strtrim(legEntry), strtrim(legExit)));
% ... and print the working-tree state BESIDE it, labelled, as provenance and NOT as a verdict: a
% live .mod row legitimately moves scored legs, and that is not this probe's business.
frep('   [tree state, PRINTED not walled] those csvs clean vs HEAD: %d (0 is EXPECTED while a live\n', isempty(strtrim(legExit)));
frep('      .mod row is on the tree -- the shock/equivalence batteries rewrote them earlier in the battery)\n\n');
if ~p5_pass, allpass = false; end

frep('================================================================================\n');
frep('CLASS TABLE PROBE (ROW 9, ledger 5.2, L48P): %s -- P1=%s P4=%s P5=%s (P2/P3/P6 disclosure; P2 %s vs the sealed L135A block)\n', ...
     pf(allpass), pf(p1_pass), pf(p4_pass), pf(p5_pass), pf(p2_pass));
fclose(fid);
% ROW RDP-IRF (2026-12-05, register §1.-1243): the paths behind the table, first NQP quarters, one row per (arm, leg, regime),
% stamped with the model's mod_sha1, for documentation/rdp/tools/make_dd_irf_figs.py. Written after the report is closed, read by no score.
NQP = 80;
fp = fopen(fullfile(root, 'probes', 'class_table_paths.csv'), 'w');
fprintf(fp, '# class_table_probe paths, mod_sha1 %s, report run stamp %s, T = %d; values in each leg''s own unit (class_table_report.txt)\n', shaEntry, runStamp, T);
fprintf(fp, 'arm,leg,regime'); fprintf(fp, ',q%d', 1:NQP); fprintf(fp, '\n');
for ii = 1:size(PATHS, 1)
    v = PATHS{ii, 4}; v = v(1:min(NQP, numel(v)));
    fprintf(fp, '%s,%s,%s', PATHS{ii, 1}, PATHS{ii, 2}, PATHS{ii, 3}); fprintf(fp, ',%.6g', v); fprintf(fp, '\n');
end
fclose(fp);

if ~allpass
    error('class_table_probe: one or more controls FAILED -- see auspac/probes/class_table_report.txt');
end

% ======================================================================== LOCAL FNS
function [lv, lq] = lead_lobe(x, W)
% R58b (2026-09-14): the LEAD lobe -- the path's value at the FIRST quarter its |x| reaches 25 % of its own peak over the inner window.
xx = x(1:min(W, numel(x))); m = max(abs(xx));
if ~(m > 0), lv = 0; lq = 1; return, end
lq = find(abs(xx) >= 0.25*m, 1); lv = xx(lq);
end

function s = leadstr(S, fk, cname)
s = 'n.s.';
if ~isfield(S, fk) || (isfield(S.(fk), 'absent') && S.(fk).absent) || ~isfield(S.(fk), cname), return, end
m = S.(fk).(cname);
if isfield(m, 'lead'), s = sprintf('%+.4f @Q%d', m.lead, m.leadq); end
end

function s = pf(b)
if b, s = 'PASS'; else, s = 'FAIL'; end
end

function s = ternary(c, a, b)
if c, s = a; else, s = b; end
end

function s = field_key(sh)
% a valid MATLAB struct field name for (cert,arm), e.g. 'eps_ustar_A', 'eps_i_'
if isempty(sh.arm), s = sh.cert; else, s = sprintf('%s_%s', sh.cert, sh.arm); end
end

function fk = field_key_of(cert, ARMS)
% the class-bands block never disambiguates by arm (it has none) -- resolve to the
% PRIMARY arm of that cert name, matching equivalence_battery.m's own primary-only loop.
fk = '';
for ii = 1:numel(ARMS)
    if strcmp(ARMS(ii).cert, cert) && ARMS(ii).primary
        fk = field_key(ARMS(ii)); return
    end
end
end

function v = band_verdict(x, lo, hi)
% restated verbatim from equivalence_battery.m (a SCRIPT; cannot be called cross-file).
if ~isfinite(x), v = 'NA'; return, end
okl = isnan(lo) || x >= lo; okh = isnan(hi) || x <= hi;
if okl && okh, v = 'INSIDE'; else, v = 'OUTSIDE'; end
end

function s = wraptxt(t, w, ind)
words = strsplit(t); s = ''; line = '';
for ii = 1:numel(words)
    cand = strtrim([line ' ' words{ii}]);
    if numel(cand) > w
        s = [s line char(10) repmat(' ', 1, ind)]; %#ok<AGROW>
        line = words{ii};
    else
        line = cand;
    end
end
s = [s line];
end

function [txt, src] = find_cause(shock, leg, LEGCSV, pinlines, reglines, hdrq)
% find_cause -- THE CAUSE COLUMN's only source of text: a citation lookup, never an
% authored mechanism (ROW_5.2.md's own warning). Returns '' (UNATTRIBUTED) if none of the
% three sources name BOTH the shock and the leg on the same line.
txt = ''; src = '';
r = LEGCSV(strcmp(LEGCSV.shock, shock) & strcmp(LEGCSV.leg, leg), :);
if height(r) == 1 && strlength(r.why(1)) > 0
    txt = char(r.why(1)); src = 'equivalence_legs.csv'; return
end
for ii = 1:numel(pinlines)
    ln = pinlines{ii};
    if contains(ln, shock) && contains(ln, leg) && contains(ln, '|')
        txt = strtrim(ln); src = 'equivalence_pin.txt'; return
    end
end
for ii = 1:numel(reglines)
    ln = reglines{ii};
    if contains(ln, shock) && contains(ln, leg)
        hb = hdrq(hdrq <= ii);
        if ~isempty(hb)
            htxt = regexp(reglines{hb(end)}, '^### (1\.-\d+)', 'tokens', 'once');
            txt = sprintf('%s: %s', htxt{1}, strtrim(ln)); src = 'open project issues.md'; return
        end
    end
end
end
