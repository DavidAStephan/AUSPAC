% hyb_monetary_irf — ladder row 4c-H3 (research/model_build/dd_twin_port/ecb_ladder_2026-09-02/
% STAGE_SPEC_4C_H3_HYBRID_EXHIBIT.md). Promotes row 4c-H1's PRINTED-ONLY hybrid exhibit
% (auspac/probes/hybrid_exhibit_probe.m) into a BATTERY LEG WITH WALLS: eight sign legs
% vs certified R1 AND R2, employment falls, fx_ok (R10-P's five-term form), fx_phase_ok,
% and two `HY` pin rows (auspac/aux/fx_q1_pos_pin.txt, auspac/aux/fx_phase_pin.txt).
%
% A NEW script, not the probe promoted (E2's decision): hybrid_exhibit_probe.m is the
% landed record of 4c-H1's measurement and its contract is printed-only, no pin touched
% (:15-17), asserted by a control that LANDED (C8 there). Mutating it into a pin writer
% would rewrite a landed exhibit's contract. The probe stays byte-identical; this script
% is built FROM its construction (C6->C-H8, C7->C-H9, the eight-leg table, fx_ok, fx_phase).
%
% QUESTION 1 (§0): is fx_phase ratio 0.338312 a PHASE PROPERTY or a TERMINAL-CONDITION
% ARTEFACT (Q200 = T exactly, the AUX_ENDO_LEAD_* terminal chain held flat beyond T+1)?
% Runs A (T=200,flat) / B (T=300,flat) / C (T=400,flat) / D (T=200, opt.leadterm='ar',
% opt.leadrho = the Taylor own-lag persistence, READ from financial_block_report.txt,
% never typed) decide it IN CODE, printing TERMINAL-ARTEFACT / PHASE-PROPERTY / UNDECIDED.
% Runs B/C/D are for THIS QUESTION ONLY: never walled (walling a leg at a horizon the
% exhibit does not publish would convert a horizon change into a leg change).
%
% QUESTION 2 (§0): the two `HY` pin rows. `fx_q1_pos_pin.txt | HY` — the Q1 element of
% irf.S may not GROW past pinned+tol. `fx_phase_pin.txt | HY` — max(hump,0)/max(|trough|,
% eps) over the WHOLE T=200 path may not GROW past pinned+tol; in ALL THREE §0 outcomes
% this row carries the full-path ratio at the exhibit's own T=200 (same object as R0/PF);
% ONLY on UNDECIDED is the row NOT WRITTEN this stage (the pre-declared fallback).
%
% NOTHING SHIPPED CHANGES: consumption_joint.mod, consumption_joint_mce.mod (restored
% fin-OFF, C-H9), pf_monetary_irf.m, monetary_irf.m, every .mod equation, the R0/PF pin
% rows, FIN_DEFAULT=false, R-B3(a)/R1 are all untouched. No equation, no parameter, no
% data regressor, no OLS range, no cherrypick entry, no dyn_ols call, no PAC additive
% term, no history is created (§0).
%
% CWD CONTRACT: CWD = auspac/model/, called BY NAME (run_pf_battery.m's contract, run
% LAST because it compiles a different .mod). Judge by the report token — MATLAB may
% segfault at teardown after PF runs (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'hyb_monetary_irf: CWD must be auspac/model');
root   = fileparts(pwd);                                  % auspac/
repo   = fileparts(root);                                 % repo root
report = fullfile(root, 'parity', 'hyb_monetary_irf_report.txt');

% ---- E2.1: the standing PF PHASE-2 token is load-bearing --------------------------
p2 = fileread(fullfile(root, 'probes', 'pf_phase2_report.txt'));
assert(contains(p2, 'PF PHASE-2 PROBE: PASS'), ...
       ['hyb_monetary_irf: PF PHASE-2 PROBE is not at PASS -- a hybrid exhibit built on a ' ...
        'terminal condition in question would be a fabricated number']);

fid  = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PARITY EXHIBIT §6.3 -- HYBRID monetary 100bp IRF, WALLED (ladder row 4c-H3).\n');
frep('Register: STAGE_SPEC_4C_H3_HYBRID_EXHIBIT.md. Battery tag: see the .done token that lists this report (no tag is typed here -- verifier (b), L38C).\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
frep('PF PHASE-2 PROBE: PASS asserted (load-bearing precondition, E2.1).\n\n');

allpass = true; void = false; t1_ok = true; kill = '';

mceFile = fullfile(root, 'model', 'consumption_joint_mce.mod');
srcFile = fullfile(root, 'model', 'consumption_joint.mod');
hybFile = fullfile(root, 'model', 'consumption_joint_hyb.mod');

global M_ options_

% ---- C-H9 entry snapshot -----------------------------------------------------------
[~, srcShaEntryRaw] = system(sprintf('git hash-object %s', srcFile));
srcShaEntry = strtrim(srcShaEntryRaw);
[~, gitBeforeRaw] = system(sprintf('cd %s && git status --porcelain -- auspac/model', repo));

% ============================================================ E2.2: C-H8 SELF-TEST FIRST
% Transcribed from hybrid_exhibit_probe.m's C6 (:60-97): build_joint_mce() with NO ARGS
% must write a file byte-identical to the entry copy of consumption_joint_mce.mod, and a
% second no-arg call must agree field-for-field, value-for-value (isequaln, not isequal --
% the run-1 lesson: isequal(NaN,NaN) is false and fin.H is NaN under fin-OFF).
txtRef = fileread(mceFile);
infoRef = build_joint_mce();
txtAfterDefault = fileread(infoRef.file);
ch8a = strcmp(txtAfterDefault, txtRef);
infoRef2 = build_joint_mce();
fn1 = fieldnames(infoRef); fn2 = fieldnames(infoRef2);
ch8b = isequal(fn1, fn2); ch8bMsg = '';
if ch8b
    for i = 1:numel(fn1)
        if ~isequaln(infoRef.(fn1{i}), infoRef2.(fn1{i}))
            ch8b = false; ch8bMsg = [ch8bMsg sprintf('%s differs; ', fn1{i})]; %#ok<AGROW>
        end
    end
end
ch8c = strcmp(infoRef.file, mceFile) && exist([mceFile(1:end-4) '.PRODUCER.txt'], 'file') == 2;
sidecarTxt = '';
if ch8c
    sidecarTxt = fileread([mceFile(1:end-4) '.PRODUCER.txt']);
    % ROW 10.4: the expected FORM is the DECLARED form of record, READ from build_joint_mce.m's FIN_DEFAULT (Check MF's method), never typed.
    fdtok = regexp(fileread(which('build_joint_mce')), 'FIN_DEFAULT\s*=\s*(true|false)\s*;', 'tokens', 'once');
    declForm = 'fin-OFF'; if ~isempty(fdtok) && strcmp(fdtok{1}, 'true'), declForm = 'Form-A'; end
    ch8c = ~isempty(fdtok) && contains(sidecarTxt, ['FORM ' declForm]);
end
ch8 = ch8a && ch8b && ch8c;
frep('C-H8 (E1 is inert on the default path, MANDATORY, runs FIRST):\n');
frep('   (i)   build_joint_mce() with NO ARGS: written file byte-identical to the entry copy\n');
frep('         of consumption_joint_mce.mod : %s\n', string(ch8a));
frep('   (ii)  info struct field NAMES+VALUES identical on a second no-arg call (isequaln) : %s%s\n', ...
     string(ch8b), tern(isempty(ch8bMsg), '', [' (' ch8bMsg ')']));
frep('   (iii) sidecar reads the DECLARED form of record (FIN_DEFAULT) : %s\n', string(ch8c));
if ~isempty(sidecarTxt), frep('         sidecar: %s\n', strtrim(sidecarTxt)); end
% ⛔ ROW 4c-H7 (2026-09-07, register §1.-363): THE SENTENCE THAT STOOD HERE WAS FALSE. It read
% "SEEN TO FAIL (not executed -- structural): inserting one space into the anchor line at
% build_joint_mce.m's regexp would break (i) loudly, at the match itself." The anchor it named is
% the au_omega_pibar override, which sits inside `if opts.anchor` with ANCHOR_DEFAULT = false --
% and C-H8(i) calls build_joint_mce() WITH NO ARGS, so that block is never reached. Perturbing it
% leaves the output byte-identical (h7_ch8_negative_report.txt, arm `named`). The negative arm is
% now EXECUTED, on anchors that ARE on the no-args path.
% ⚠ DATED BEFORE BEING CALLED FALSE (trap §6.4): git log -S puts the sentence at 6bae1e1f
% (2026-09-06, row 4c-H3), where ANCHOR_DEFAULT was ALREADY false, and -S"ANCHOR_DEFAULT = true"
% returns nothing in the file's history. So it is FALSE, not [SUPERSEDED] -- it was never true.
frep('   SEEN TO FAIL (EXECUTED at row 4c-H7, probes/h7_ch8_negative_report.txt): perturbing the\n');
frep('   equation-append anchor (build_joint_mce.m:209) makes (i) report FALSE and SILENTLY --\n');
frep('   107186 bytes against the tracked 108115, no error at all.\n');
frep('   ⛔ The var-declaration anchor (:202) is NOT an example of (i) firing: it is caught one\n');
frep('   step EARLIER by the generator''s own assert (:208), which aborts before ch8a is computed.\n');
frep('   ⛔ And the au_omega_pibar anchor this line USED to name is INERT here -- it is inside\n');
frep('   `if opts.anchor` and ANCHOR_DEFAULT = false, so the no-args path never reaches it.\n');
frep('   C-H8 : %s\n\n', string(ch8));
if ~ch8, void = true; kill = 'C-H8'; end

% ---- build the HYBRID variant (E2.2 tail) -------------------------------------------
bHyb = build_joint_mce(struct('mode', 'hybrid', 'fin', true));
txtHyb = fileread(bHyb.file);
frep('HYBRID BUILD: mode=%s pac=%d fin.on=%d fin.H=%d file=%s\n\n', ...
     bHyb.mode, bHyb.pac, bHyb.fin.on, bHyb.fin.H, bHyb.file);

% ---- C-H11 (the newline) ------------------------------------------------------------
ch11a = ~isempty(txtHyb) && txtHyb(end) == newline;
ch11b = strcmp(fileread(mceFile), txtRef);   % the mce file's bytes are unchanged by this build
ch11 = ch11a && ch11b;
frep('C-H11 (the newline): hyb file''s last byte is newline (E1''s fix) : %s | mce file bytes\n', string(ch11a));
frep('   unchanged by this build : %s | C-H11 : %s\n', string(ch11b), string(ch11));
frep('   SEEN TO FAIL: the L36P artefact on disk before E1 did not end in \\n (verifier note).\n\n');
if ~ch11, allpass = false; kill = tern(isempty(kill), 'C-H11', kill); end

% ============================================================ E2.3: COMPILE + INVARIANTS
% H READ from financial_block_report.txt (never typed) -- also the source of run D's
% opt.leadrho (the Taylor own-lag persistence), read once, used twice.
finRepTxt = fileread(fullfile(root, 'blocks', 'financial_block_report.txt'));
hLineHit = contains(finRepTxt, 'H = 40 quarters');
tkRho = regexp(finRepTxt, 'au_taylor_rho\s*=\s*([0-9.]+)', 'tokens', 'once');
assert(~isempty(tkRho), 'hyb_monetary_irf: au_taylor_rho line not found in financial_block_report.txt');
LEADRHO_D = str2double(tkRho{1});
frep('H IS READ (never typed): info.fin.H = %d (want 40) | ''H = 40 quarters'' line present : %s\n', ...
     bHyb.fin.H, string(hLineHit));
frep('RUN D''s opt.leadrho IS READ (never typed) from financial_block_report.txt''s Taylor\n');
frep('  own-lag persistence line (''au_taylor_rho = %s...''): leadrho = %.6f\n\n', ...
     tkRho{1}, LEADRHO_D);

dynare('consumption_joint_hyb', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;  % re-assert (dynare() resets every compile)
mlP = M_.maximum_lag;
nLeadAux = 0; if isfield(M_, 'aux_vars') && ~isempty(M_.aux_vars), nLeadAux = sum([M_.aux_vars.type] == 0); end
noPeMce = isempty(find(startsWith(M_.endo_names, 'PE_MCE_'), 1));
% ⚖ R372 (register §1.-1059, R371/R372 §1.-1061): the expected AUX_ENDO_LEAD count is READ from the generated file, never typed -- Dynare makes (L-1) lead auxiliaries for
% each endogenous series whose longest lead is L >= 2. Form A had one such chain (AU_I_GAP, H-2 = 38); R366's neutral-rate leg adds AU_IBAR's.
r72on = M_.endo_names(1:M_.orig_endo_nbr); ldt = regexp(txtHyb, '([A-Za-z_]\w*)\(\+(\d+)\)', 'tokens'); ldm = containers.Map();
for r72q = 1:numel(ldt), if any(strcmp(r72on, ldt{r72q}{1})), r72k = str2double(ldt{r72q}{2}); if ~isKey(ldm, ldt{r72q}{1}) || ldm(ldt{r72q}{1}) < r72k, ldm(ldt{r72q}{1}) = r72k; end, end, end
ldn = keys(ldm); ldL = cell2mat(values(ldm)); lch = ldn(ldL >= 2); expLead = sum(max(ldL - 1, 0));
ncFires = (nLeadAux ~= expLead - (bHyb.fin.H - 2));   % NEGATIVE CONTROL: dropping one H-1 chain from the expectation must break the equality
c4 = (M_.maximum_lead == 1) && (M_.orig_maximum_endo_lead == bHyb.fin.H - 1) ...
     && (nLeadAux == expLead) && ncFires && noPeMce;
frep('COMPILE INVARIANTS: maximum_lead = %d (want 1) | orig_maximum_endo_lead = %d (want H-1=%d)\n', ...
     M_.maximum_lead, M_.orig_maximum_endo_lead, bHyb.fin.H-1);
frep('   AUX_ENDO_LEAD count = %d (want %d, READ: the lead chains %s, (L-1) each; R372) | maximum_lag = %d | PE_MCE_* count = 0 : %s\n', ...
     nLeadAux, expLead, strjoin(lch, ', '), mlP, string(noPeMce));
frep('   R372 negative control: one H-1 chain dropped from the expectation (%d) is REJECTED : %s\n', expLead - (bHyb.fin.H - 2), string(ncFires));
frep('   invariants : %s\n\n', string(c4));
if ~c4, void = true; kill = tern(isempty(kill), 'compile-invariants', kill); end

% ============================================================ E2.4: BASELINE + SHOCK, READ
% One baseline built at 2*Tmax so a single Xall/Binit serves all four runs (pf_map_auspac
% indexes a.Xall(1:Tn,:); Tmax=400 covers run C, the longest).
% L38A abort (orchestrator, 2026-09-06): auspac_baseline's calibrateresiduals must run on the
% BACKWARD joint model (one residual per equation); the hybrid model was current here and it
% aborted ("Each residual should appear in only one equation"). hybrid_exhibit_probe.m:181-213
% compiles the backward model, takes the baseline, THEN compiles the hybrid -- same order here.
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;  % re-assert
% L38B abort: Binit/Xall must be built over the BACKWARD model's names (the baseline carries no
% AUX_ENDO_LEAD auxiliaries); pf_map_auspac (auxinit=true) maps them onto the hybrid afterwards --
% hybrid_exhibit_probe.m:181-224's exact order: names -> baseline -> Binit/Xall -> hybrid compile -> map.
enames = M_.endo_names; xnames = M_.exo_names;
Tmax = 400;
[init, innov0, exon, last, bdesc] = auspac_baseline(2*Tmax);
ishk   = find(ismember(exon, [{'res_AU_I_GAP'}, belief_partner('res_AU_I_GAP')]));   % ROW B1b: + the belief partner
assert(numel(ishk) == 2, 'hyb_monetary_irf ROW B1b: expected res_AU_I_GAP AND res_bs_i_gap among the exogenous');
pintxt = fileread(fullfile(repo, 'auspac', 'ported', 'CURRENT_IRF_PINS.txt'));
tk     = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
shock  = str2double(tk{1});
frep('BASELINE, READ from auspac_baseline: res_carry = ''%s'', res_window = %d, res_decay = %.3g,\n', ...
     bdesc.res_carry, bdesc.res_window, bdesc.res_decay);
frep('   trend %s, eff_regime %s, rest_g %s\n', string(bdesc.trend), bdesc.eff_regime, bdesc.rest_g);
frep('shock: +%.4f %%/q on res_AU_I_GAP at Q1 (pin convention, READ)\n\n', shock);

mlB   = mlP;
Binit = zeros(numel(enames), mlB);
for i = 1:numel(enames), Binit(i,:) = init{enames{i}}(last-mlB+1:last).data; end
Xall  = zeros(2*Tmax, numel(xnames));
for j = 1:numel(xnames), Xall(:,j) = innov0{xnames{j}}.data; end
% back to the HYBRID model for the PF map and every solve below
dynare('consumption_joint_hyb', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;  % re-assert
a = pf_map_auspac(enames, xnames, init, last, Binit, Xall, ishk, shock);
frep('a.ipe (PE_MCE_ index set) is EMPTY : %s\n\n', string(isempty(a.ipe)));

% ============================================================ E2.5: THE §0 TERMINAL SWEEP
% Runs A (T=200,flat) / B (T=300,flat) / C (T=400,flat) / D (T=200, leadterm=ar,
% leadrho=Taylor persistence). Each solved no-shock then shocked; five statistics
% (hump/hump_q/trough/trough_q/ratio) computed over irf.S = dg('AU_S_GAP') at each run's
% own T. RELWALL = 1e-10 (C-H6).
RELWALL = 1e-10;
runspec = {'A', 200, 'flat', NaN; 'B', 300, 'flat', NaN; 'C', 400, 'flat', NaN; 'D', 200, 'ar', LEADRHO_D};
% ⚡ ROW DB0.6 (2026-10-07, register §1.-737; auspac/BATTERY_TIERS.md §5 item 3): HYB_TIER=landing runs A and D only. Runs B/C
%   (T = 300/400 flat) are the horizon-ladder EXHIBIT and the §0 terminal classification's inputs; run A carries every sign, phase
%   and ratchet wall and run D the lead-term variant. In the landing tier the classification reads RECORD TIER ONLY and the
%   hump-by-window table lists the runs executed. The record tier (run_step.sh, HYB_TIER unset) is unchanged.
HYB_LANDING = strcmp(getenv('HYB_TIER'), 'landing');
if HYB_LANDING
    runspec = runspec([1 4], :);
    frep('RUNS B/C (T = 300/400 flat): record tier only (HYB_TIER=landing; the horizon ladder exhibit and the §0 terminal\n');
    frep('  classification are re-solved by the RECORD tier). C-H6 is evaluated on the runs executed; every sign, phase and\n');
    frep('  ratchet wall reads run A, as always. Row DB0.6, register §1.-737.\n\n');
end
nruns = size(runspec, 1);
runres = struct('label',{},'T',{},'hump',{},'hump_q',{},'trough',{},'trough_q',{},'ratio',{}, ...
                 'oo0',{},'oo1',{},'d0',{},'d1',{},'irfS',{});
frep('--- E2.5 THE §0 TERMINAL SWEEP (four runs, same model, same shock, same baseline) ---\n');
for r = 1:nruns
    Tn = runspec{r,2};
    opt = struct('tolmode','relative','auxinit',true,'accept_relres',1e-10);   % HY accept_relres (register 1.-650): rungs judged on the correctness wall (N1.2b/N1.6d)
    if strcmp(runspec{r,3}, 'ar')
        opt.leadterm = 'ar'; opt.leadrho = runspec{r,4};
    end
    aR = pf_emref_attach(a, Tn, opt);   % ROW EM (register §1.-1206): the integral's references from the HY EM-off no-shock path at this horizon (pf_emref_attach) -- per run: horizon and lead term differ
    [oo0, d0] = pf_solve_ramp(Tn, aR, opt);
    b1 = opt; b1.shock = true; if d0.ok, b1.guess = oo0.endo_simul; end
    [oo1, d1] = pf_solve_ramp(Tn, aR, b1);
    gv  = @(nm, oo) oo.endo_simul(find(strcmp(M_.endo_names, nm), 1), mlP+(1:Tn))';
    dg  = @(nm) gv(nm, oo1) - gv(nm, oo0);
    irfS = dg('AU_S_GAP');
    [trough, trough_q] = min(irfS); [hump, hump_q] = max(irfS);
    ratio = max(hump, 0) / max(abs(trough), eps);
    runres(r).label = runspec{r,1}; runres(r).T = Tn; runres(r).hump = hump; runres(r).hump_q = hump_q;
    runres(r).trough = trough; runres(r).trough_q = trough_q; runres(r).ratio = ratio;
    runres(r).oo0 = oo0; runres(r).oo1 = oo1; runres(r).d0 = d0; runres(r).d1 = d1; runres(r).irfS = irfS;
    okR = d0.ok && d1.ok && d0.relres < RELWALL && d1.relres < RELWALL;
    frep('  RUN %s: T=%-3d terminal=%-4s leadrho=%s | no-shock relres %.3e shocked relres %.3e (wall %.0e) : %s\n', ...
         runspec{r,1}, Tn, runspec{r,3}, tern(strcmp(runspec{r,3},'ar'), sprintf('%.6f',runspec{r,4}), 'n/a'), ...
         d0.relres, d1.relres, RELWALL, string(okR));
    frep('    hump %+.6f%% @Q%-3d | trough %+.6f%% @Q%-3d | ratio %.6f\n', ...
         hump, hump_q, trough, trough_q, ratio);
    if ~okR, void = true; kill = tern(isempty(kill), sprintf('C-H6-run%s', runspec{r,1}), kill); end
end
frep('\n');

% ---- C-H6 (solve correctness on ALL FOUR runs + the COLD negative control) ----------
% Run-1 lesson (probe/pf_monetary_irf.m precedent): the COLD control must NOT copy a
% guess-carrying opt -- guess-free BASE options, maxit=3, off run A's map.
ncOpt = struct('tolmode','relative','auxinit',true,'shock',true,'maxit',3);
[~, dNC] = pf_solve_auspac(200, a, ncOpt);
ncfired = ~(dNC.relres < RELWALL);
ch6 = all(arrayfun(@(x) x.d0.ok && x.d1.ok && x.d0.relres < RELWALL && x.d1.relres < RELWALL, runres)) && ncfired;
frep('C-H6 (SOLVE CORRECTNESS + NEGATIVE CONTROL): relres < %.0e on all %d run(s) executed (%s)'' shocked and\n', RELWALL, nruns, strjoin({runres.label}, ','));
frep('   no-shock solves (printed above) | COLD control (guess-free base options, maxit=3, off\n');
frep('   run A''s map): relres %.3e -- the wall FIRES (seen to fail by construction) : %s\n', ...
     dNC.relres, string(ncfired));
frep('   C-H6 : %s\n\n', string(ch6));
if ~ch6, void = true; kill = tern(isempty(kill), 'C-H6', kill); end

% ---- THE RULE (§0), evaluated IN CODE -----------------------------------------------
% the pin's floor is read in BOTH tiers: C-H12 (a wall) and the pin logic need it (DB0L1 aborted here on the first cut)
pinTxtR19 = fileread(fullfile(root, 'aux', 'fx_phase_pin.txt'));
tkTolR19  = regexp(pinTxtR19, 'FX_PHASE_TOL\s*=\s*([0-9.]+)', 'tokens', 'once');
assert(~isempty(tkTolR19), 'hyb_monetary_irf: FX_PHASE_TOL not found in fx_phase_pin.txt (R19 b'')');
RULE_TOL = str2double(tkTolR19{1});
if HYB_LANDING   % ⚡ ROW DB0.6: the §0 rule needs runs B/C -- record tier only
classification = 'RECORD TIER ONLY'; rcond = struct();
frep('THE RULE (§0 AS AMENDED under R19 option (b''), adopted §1.-338): RECORD TIER ONLY -- runs B/C are not solved under\n');
frep('  HYB_TIER=landing, so the classification is not evaluated here; the pin logic below reads run A''s full-path ratio as always.\n\n');
else
hqA = runres(1).hump_q; hqB = runres(2).hump_q; hqC = runres(3).hump_q;
TA = runres(1).T; TB = runres(2).T; TC = runres(3).T;
rA = runres(1).ratio; rB = runres(2).ratio; rC = runres(3).ratio; rD = runres(4).ratio;
trA = runres(1).trough; trD = runres(4).trough;
% ⚖ R19 OPTION (b'), ADOPTED §1.-338: the floor is READ from the pin, never typed here, and it
% is the same FX_PHASE_TOL the HY row is written with below (asserted equal at C-H12).
[classification, rcond] = classify_terminal_rule(hqA, hqB, hqC, TA, TB, TC, rA, rB, rC, rD, trA, trD, RULE_TOL);
frep('THE RULE (§0 AS AMENDED under R19 option (b''), adopted §1.-338), evaluated IN CODE.\n');
frep('  The floor is READ from fx_phase_pin.txt: FX_PHASE_TOL = %.6g (a PORT from check_bk_var.m:176).\n', RULE_TOL);
frep('  cond TERMINAL-1'' (hq >= T-2 OR ratio < tol, for A/B/C)  : %s %s\n', string(rcond.T1), rcond.T1txt);
frep('  cond TERMINAL-2  (r(D) < 0.5*r(200) & |trD-trA| < 5%%|trA|) : %s %s\n', string(rcond.T2), rcond.T2txt);
frep('  cond PHASE-1     (hq stable +/-2, interior hq < T-10)     : %s %s\n', string(rcond.P1), rcond.P1txt);
frep('  cond PHASE-2''    (|rC-rB| < 0.01 AND min(rB,rC) >= tol)   : %s %s\n', string(rcond.P2), rcond.P2txt);
frep('  CLASSIFICATION : %s\n\n', classification);
end   % HYB_LANDING (ROW DB0.6)

% ---- C-H12 (R19 b'): the rule's floor and the pin's own tolerance are ONE number ------
tolRowR19 = regexp(pinTxtR19, '\nR0 \| [^|]+\| ([0-9.eE+-]+) \|', 'tokens', 'once');
ch12a = ~isempty(tolRowR19) && abs(str2double(tolRowR19{1}) - RULE_TOL) < 1e-12;
ch12b = abs(RULE_TOL - 0.02) < 1e-12;   % the ported value; a CHECK, never an assignment
ch12 = ch12a && ch12b;
frep('C-H12 (R19 b'': the amended rule''s floor IS the pin''s own tolerance, not a second number):\n');
frep('   FX_PHASE_TOL read from the pin header = %.6g ; the live R0 row''s own tol field = %s\n', ...
     RULE_TOL, tern(isempty(tolRowR19), 'ABSENT', tolRowR19{1}));
frep('   they agree to 1e-12 : %s | equals production''s ported 0.02 : %s\n', string(ch12a), string(ch12b));
frep('   SEEN TO FAIL: edit either the header constant or the R0 row''s tol field and they diverge.\n');
frep('   C-H12 : %s\n\n', string(ch12));
if ~ch12, void = true; kill = tern(isempty(kill), 'C-H12', kill); end

% ---- R19 (b')'s SECOND HALF: the hump reported as TWO NAMED OBJECTS, every run -------
% §1.-337 measured that the reported hump is a max over a last-column excursion and a
% stationary interior feature, and that which one wins alternates with T. Printing only the
% max let a classification turn on their crossing with nothing in the report naming it.
% ⭐ ROW 4c-H6 (§1.-341's own filed fix): the T-2 cut is a WINDOW boundary, chosen to agree with
% TERMINAL-1', and the terminal excursion is WIDER than three quarters -- so the middle column
% reported that excursion's SHOULDER at three of four runs (91-97 % of the adjacent last column)
% and showed the stationary object at ONE horizon. The column is therefore renamed to what it
% actually is, and the STATIONARY OBJECT is now reported at its OWN identifying coordinate --
% a fixed quarter, DERIVED (never typed) as the interior argmax of the LONGEST run, where the
% terminal excursion has decayed furthest and the two objects are most separated -- and printed
% at EVERY T, so its T-invariance is visible in one table instead of inferred across rows.
% ⚠ REPORTING ONLY, still: nothing here enters classify_terminal_rule or the pin.
% ⚠ NO CUT IS CHOSEN FROM THE EXCURSION'S DECAY. Narrowing the window by a decay constant would
% be selecting a threshold in a row whose subject is a threshold -- clause 4's own offence.
[~, iLong] = max([runres.T]);
spLong = split_hump(runres(iLong).irfS, runres(iLong).T);
qStat = spLong.int_q;                       % DERIVED from the longest run, not typed
frep('THE HUMP, BY WINDOW AND BY OBJECT (R19 b'' as completed at row 4c-H6; REPORTING ONLY --\n');
frep('the HY pin row still carries the FULL-PATH ratio at the exhibit''s own T, the same object\n');
frep('as R0 and PF). The stationary quarter Q%d is DERIVED as the interior argmax of the longest\n', qStat);
frep('run (T = %d), where the terminal excursion has decayed furthest; it is NOT typed and NOT\n', runres(iLong).T);
frep('a threshold, and it enters no verdict.\n');
frep('  run |  T  | last-column window (T-2..T) | interior-window max (1..T-3) | STATIONARY OBJECT @Q%-3d | which window wins | full-path\n', qStat);
for rr = 1:numel(runres)
    sp = split_hump(runres(rr).irfS, runres(rr).T);
    st = NaN; stR = NaN;
    if qStat >= 1 && qStat <= numel(runres(rr).irfS)
        st = runres(rr).irfS(qStat); stR = max(st, 0) / max(abs(sp.trough), eps);
    end
    frep('   %s  | %3d | %+.6f%% @Q%-3d r=%.6f | %+.6f%% @Q%-3d r=%.6f | %+.6f%% r=%.6f | %-11s | %+.6f%% @Q%-3d r=%.6f\n', ...
         runres(rr).label, runres(rr).T, sp.term_hump, sp.term_q, sp.term_ratio, ...
         sp.int_hump, sp.int_q, sp.int_ratio, st, stR, sp.winner, ...
         sp.full_hump, sp.full_q, sp.full_ratio);
end
frep('  READING IT: the middle column is a WINDOW maximum, not an object -- where the terminal\n');
frep('  excursion is wider than three quarters it reports that excursion''s own shoulder. The\n');
frep('  STATIONARY OBJECT column is the object, at one fixed quarter, on every horizon.\n\n');

% ---- C-H5 (the terminal classification is seen to fail) ----------------------------
% Synthetic triple 1: interior, stable hump ABOVE the floor -> must classify PHASE-PROPERTY.
v1 = classify_terminal_rule(50, 50, 50, 200, 300, 400, 0.30, 0.300, 0.305, 0.05, -0.12, -0.001, RULE_TOL);
% Synthetic triple 2: hump AT each T (the boundary signature) -> must classify TERMINAL-ARTEFACT.
v2 = classify_terminal_rule(200, 300, 400, 200, 300, 400, 0.34, 0.50, 0.60, 0.10, -0.12, -0.119, RULE_TOL);
% ⭐ Synthetic triple 3 (R19 b', from row 4c-H4's C-R4 as sharpened by its verifier read):
% an interior STABLE hump BELOW the floor. The rule as first written called this
% PHASE-PROPERTY; the amended rule must call it UNDECIDED. This is the ONLY synthetic in
% which either new clause changes an answer -- without it C-H5 shows reachability, not
% discrimination, which is exactly the gap the 4c-H4 verifier named.
v3 = classify_terminal_rule(60, 61, 59, 200, 300, 400, 0.010, 0.010, 0.0105, 0.010, -0.100, -0.100, RULE_TOL);
ch5 = strcmp(v1, 'PHASE-PROPERTY') && strcmp(v2, 'TERMINAL-ARTEFACT') && strcmp(v3, 'UNDECIDED');
frep('C-H5 (the terminal classification is SEEN TO FAIL / SEEN TO PASS on synthetics):\n');
frep('   synthetic 1 (interior, stable hq=50 all T, ratios 0.30 >> tol) -> %s (want PHASE-PROPERTY)\n', v1);
frep('   synthetic 2 (hq = T for A/B/C, rD<0.5*rA, trough near-unmoved) -> %s (want TERMINAL-ARTEFACT)\n', v2);
frep('   synthetic 3 (interior stable hump BELOW the floor, r ~ 0.010) -> %s (want UNDECIDED; the\n', v3);
frep('     old rule called this PHASE-PROPERTY -- this is the DISCRIMINATING case)\n');
frep('   C-H5 : %s\n\n', string(ch5));
if ~ch5, void = true; kill = tern(isempty(kill), 'C-H5', kill); end

% ============================================================ E2.6: THE EIGHT LEGS (T=200,
% run A), pf_monetary_irf.m:215-224's exact construction, R1/R2 READ (hybrid_exhibit_probe.m
% :272-314's idiom), never typed.
oo0 = runres(1).oo0; oo1 = runres(1).oo1; T = 200; W = 1:60;
gv  = @(nm, oo) oo.endo_simul(find(strcmp(M_.endo_names, nm), 1), mlP+(1:T))';
lg  = @(nm) 100*(log(gv(nm, oo1)) - log(gv(nm, oo0)));
dg  = @(nm) gv(nm, oo1) - gv(nm, oo0);

irf = struct();
irf.C  = lg('AU_HH_COR');
ibs1 = gv('AU_IB_M', oo1) + gv('AU_IB_NM', oo1);
ibs0 = gv('AU_IB_M', oo0) + gv('AU_IB_NM', oo0);
irf.IB = 100*(log(ibs1) - log(ibs0));
irf.IH = lg('AU_IH');
lvlP   = lg('AU_PQ');
irf.PI = [lvlP(1); diff(lvlP)];
irf.U  = dg('AU_U_GAP');
irf.I10= dg('AU_I10Y_GAP');
irf.S  = runres(1).irfS;                          % == dg('AU_S_GAP'), already computed at E2.5
irf.Y  = lg('AU_YER');
irf.N  = lg('AU_N');

% ---- FX Q1 DECOMPOSITION (row 3.2's M0, the ground any HY re-pin ruling must stand on) --------
% PRINTED, NEVER GATING. §1.-382 decomposed R0's Q1 FX and found it 100.04 % the calibrated
% -au_s_uip*AU_I10Y_GAP term, but said HY "is not this object": HY's AU_I10Y_GAP is a 40-quarter
% FORWARD average. So HY's own Q1 is measured here, term by term, from the compiled HY model's
% parameters (M_.params, never typed) and this run's paths. At Q1 the lag term is 0 by construction
% (both runs share the initial condition) and res_AU_S_GAP is not shocked. Whichever UIP object the
% compiled model carries is used: AU_I10Y_GAP before row 3.2, 100*AU_PV_I_UIP after it.
% The residual is a CONTROL: it fires if the compiled AU_S_GAP carries a term not listed here.
prm   = @(nm) M_.params(strcmp(M_.param_names, nm));
q1of  = @(x) x(1);
if any(strcmp(M_.endo_names, 'AU_PV_I_UIP'))
    q1uip = -prm('au_s_uip')*100*q1of(dg('AU_PV_I_UIP')); q1lab = '-au_s_uip*(100*AU_PV_I_UIP)';
else
    q1uip = -prm('au_s_uip')*q1of(dg('AU_I10Y_GAP'));     q1lab = '-au_s_uip*AU_I10Y_GAP';
end
q1pi   =  prm('au_s_pi')*q1of(dg('AU_PI_GAP'));
q1pius = -prm('au_s_pi')*q1of(dg('AU_PI_US_GAP'));
q1tot  = -prm('au_s_tot')*(q1of(dg('AU_PCOM_L')) - q1of(dg('AU_PCOM_BAR')));
q1ru   = 0;   % ROW EU (register §1.-1208): the real-rate UIP increment; its reference is exogenous and common to both runs
if any(strcmp(M_.endo_names, 'AU_RUX')), q1ru = -prm('au_ru_on')*100*q1of(dg('AU_RUX')); end
% ROW UF (register §1.-1210): row EU's law is the (1-au_frb_on) branch, so its terms above are weighted by it; the FR-BDF branch adds the
% discounted sum's term (its lag term is 0 at Q1, as above) and the premium (0 unless res_AU_S_GAP is shocked). Without the row: weight 1, no terms.
q1w = 1; q1frb = 0; q1prem = 0;
if any(strcmp(M_.endo_names, 'AU_PV_FRB'))
    q1w    = 1 - prm('au_frb_on');
    q1frb  = -prm('au_frb_on')*(1 - prm('au_fr_rho'))*prm('au_frs_on')*q1of(dg('AU_PV_FRB'));
    q1prem = q1of(dg('AU_S_PREM'));
end
q1uip = q1w*q1uip; q1pi = q1w*q1pi; q1pius = q1w*q1pius; q1tot = q1w*q1tot; q1ru = q1w*q1ru;
if any(strcmp(M_.param_names, 'au_stc_on')), q1tot = q1tot - prm('au_frb_on')*prm('au_stc_on')*prm('au_s_tot')*(q1of(dg('AU_PCOM_L')) - q1of(dg('AU_PCOM_BAR'))); end   % ROW ST (register 1.-1229): the commodity-cycle leg inside the FR-BDF branch
q1res  = irf.S(1) - (q1uip + q1pi + q1pius + q1tot + q1ru + q1frb + q1prem);
frep('FX Q1 DECOMPOSITION (HY, run A; printed, never gating): irf.S(1) = %+.9e\n', irf.S(1));
if any(strcmp(M_.endo_names, 'AU_PV_FRB'))
    frep('   ROW UF: row EU''s terms below are weighted by (1-au_frb_on) = %g\n', q1w);
    frep('   %-30s = %+.9e  (%8.4f %%)\n', '-au_frb_on*(1-au_fr_rho)*PV_FRB', q1frb, 100*q1frb/irf.S(1));
    frep('   %-30s = %+.9e  (%8.4f %%)\n', 'AU_S_PREM', q1prem, 100*q1prem/irf.S(1));
end
frep('   %-30s = %+.9e  (%8.4f %% of irf.S(1)) ; au_s_uip = %.10f\n', q1lab, q1uip, 100*q1uip/irf.S(1), prm('au_s_uip'));
frep('   %-30s = %+.9e  (%8.4f %%)\n', '-au_ru_on*100*(AU_RUX-ref)', q1ru, 100*q1ru/irf.S(1));
frep('   %-30s = %+.9e  (%8.4f %%)\n', '+au_s_pi*AU_PI_GAP', q1pi, 100*q1pi/irf.S(1));
frep('   %-30s = %+.9e  (%8.4f %%)\n', '-au_s_pi*AU_PI_US_GAP', q1pius, 100*q1pius/irf.S(1));
frep('   %-30s = %+.9e  (%8.4f %%)\n', '-au_s_tot*(PCOM_L-PCOM_BAR)', q1tot, 100*q1tot/irf.S(1));
frep('   residual (a term not listed)   = %+.3e : decomposition complete to 1e-10 : %s\n\n', q1res, string(abs(q1res) < 1e-10));

pinfile = fullfile(repo, 'auspac', 'ported', 'CURRENT_IRF_PINS.txt');
tk = regexp(pintxt, '\n\s*MCE\s+([-+][0-9.]+)\s+([-+][0-9.]+)\s+([-+][0-9.]+)\s+([-+][0-9.]+)', 'tokens', 'once');
r1 = struct('lnC',str2double(tk{1}), 'lnIB',str2double(tk{2}), 'lnIH',str2double(tk{3}), 'i10y_ann',str2double(tk{4}));
tk = regexp(pintxt, '\n\s*HYBRID\s+([-+][0-9.]+)\s+([-+][0-9.]+)\s+([-+][0-9.]+)\s+([-+][0-9.]+)', 'tokens', 'once');
r2 = struct('lnC',str2double(tk{1}), 'lnIB',str2double(tk{2}), 'lnIH',str2double(tk{3}), 'i10y_ann',str2double(tk{4}));
sec1 = extractBetween(pintxt, '== full-MCE (REGIME=1) monetary ==', '== regime ordering'); sec1 = sec1{1};
sec2 = extractBetween(pintxt, '== HYBRID (REGIME=2) monetary ==',   '== full-MCE');       sec2 = sec2{1};
v = regexp(sec1, '100bp eps_i: u_gap peak ([-+][0-9.]+) pp @Q(\d+)', 'tokens', 'once');
r1.ugap = str2double(v{1}); r1.ugap_q = str2double(v{2});
v = regexp(sec1, '100bp eps_i: s_gap peak ([-+][0-9.]+)% @Q(\d+)', 'tokens', 'once');
r1.sgap = str2double(v{1}); r1.sgap_q = str2double(v{2});
v = regexp(sec1, 'yhat_au trough ([-+][0-9.]+)% @Q(\d+)', 'tokens', 'once');
r1.yhat = str2double(v{1}); r1.yhat_q = str2double(v{2});
v = regexp(sec2, '100bp eps_i: u_gap peak ([-+][0-9.]+) pp @Q(\d+)', 'tokens', 'once');
r2.ugap = str2double(v{1}); r2.ugap_q = str2double(v{2});
v = regexp(sec2, '100bp eps_i: s_gap peak ([-+][0-9.]+)% @Q(\d+)', 'tokens', 'once');
r2.sgap = str2double(v{1}); r2.sgap_q = str2double(v{2});
v = regexp(sec2, 'yhat_au trough ([-+][0-9.]+)% @Q(\d+)', 'tokens', 'once');
r2.yhat = str2double(v{1}); r2.yhat_q = str2double(v{2});
csvfile = fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', 'eps_i.csv');
Sall = readtable(csvfile);
cs = struct();
for rg = [1 2]
    Sr = Sall(Sall.regime == rg, :);
    for cc = {'gdp_pct','consumption_pct','business_investment_pct','dwelling_investment_pct', ...
              'cpi_inflation_qtr_pp','unemployment_gap_pp','real_exchange_rate_pct'}
        x = Sr.(cc{1});
        [~, ix] = max(abs(x));
        cs.(sprintf('r%d_%s', rg, cc{1})) = [x(ix), Sr.quarter(ix)];
    end
end

legs = { ...
  'consumption',    irf.C,  r1.lnC,                 cs.r1_consumption_pct(2),           r2.lnC,   '%';
  'business inv',   irf.IB, r1.lnIB,                cs.r1_business_investment_pct(2),   r2.lnIB,  '%';
  'dwelling inv',   irf.IH, r1.lnIH,                cs.r1_dwelling_investment_pct(2),   r2.lnIH,  '%';
  'prices (pi)',    irf.PI, cs.r1_cpi_inflation_qtr_pp(1), cs.r1_cpi_inflation_qtr_pp(2), cs.r2_cpi_inflation_qtr_pp(1), '%/q';
  'unemployment',   irf.U,  r1.ugap,                r1.ugap_q,                          r2.ugap,  'pp';
  'term structure', 4*irf.I10, r1.i10y_ann,         NaN,                                r2.i10y_ann, 'pp ann';
  'exchange rate',  irf.S,  r1.sgap,                r1.sgap_q,                          r2.sgap,  '%';
  'GDP',            irf.Y,  cs.r1_gdp_pct(1),       cs.r1_gdp_pct(2),                   cs.r2_gdp_pct(1), '%'};

frep('--- E2.6 THE EIGHT LEGS (T=200, run A), pf_monetary_irf.m:215-224''s exact construction.\n');
frep('    R1 AND R2 columns READ from the two certified artefacts, never typed.\n');
frep('  %-15s %-14s %-16s %-9s %-6s %-16s %-9s %-6s\n', 'leg', 'hyb-PF peak', 'certified R1', 'rel-R1', 'sign', 'certified R2', 'rel-R2', 'sign');
sok_all = true(size(legs,1),1);
for L = 1:size(legs,1)
    x = legs{L,2};
    [~, q] = max(abs(x(W)));
    pk = x(q);
    cr1 = legs{L,3}; cq1 = legs{L,4}; cr2 = legs{L,5};
    rel1 = abs(pk - cr1) / abs(cr1);
    rel2 = abs(pk - cr2) / abs(cr2);
    [s1ok, sc_h1] = sign_wall(pk, cr1);
    if ~sc_h1, frep('   ⚠ SIGN NOT SCORED: certified peak %+.6g is below the harness floor %.0e — production says nothing happens, so this wall is DISARMED (row KE2, §1.-378)\n', cr1, negl_floor()); end

    [s2ok, sc_h2] = sign_wall(pk, cr2);
    if ~sc_h2, frep('   ⚠ SIGN NOT SCORED: certified peak %+.6g is below the harness floor %.0e — production says nothing happens, so this wall is DISARMED (row KE2, §1.-378)\n', cr2, negl_floor()); end

    sok_all(L) = s1ok && s2ok;
    if isnan(cq1)
        frep('  %-15s %+8.4f %-4s     %+8.4f       %8.4f %-6s %+8.4f       %8.4f %-6s\n', ...
             legs{L,1}, pk, legs{L,6}, cr1, rel1, string(s1ok), cr2, rel2, string(s2ok));
    else
        frep('  %-15s %+8.4f %-4s @Q%-3d %+8.4f @Q%-4d %8.4f %-6s %+8.4f       %8.4f %-6s\n', ...
             legs{L,1}, pk, legs{L,6}, q, cr1, cq1, rel1, string(s1ok), cr2, rel2, string(s2ok));
    end
end
frep('\n');

% ============================================================ E2.7: THE WALLS
% t1_ok folds EXACTLY as pf_monetary_irf.m:256/436/442 folds its own.
for L = 1:size(legs,1)
    if ~sok_all(L), t1_ok = false; allpass = false; end
end
[~, qn] = max(abs(irf.N(W)));
empFalls = irf.N(qn) < 0;
frep('employment (AU_N): peak %+.4f%% @Q%d -- sign leg: employment FALLS : %s\n\n', irf.N(qn), qn, string(empFalls));
if ~empFalls, t1_ok = false; allpass = false; end

% ---- fx_ok, R10-P's exact five-term form (pf_monetary_irf.m:281-286) ----------------
fx = irf.S(1:12);
[~, qs] = max(abs(irf.S(W)));
FX_WIN = 12;
[~, fx_tq] = min(irf.S);
pos = find(fx > 0);
fx_strict = all(fx <= 0);
fx_ok = (min(fx) < 0) && (mean(fx) < 0) && (fx_tq <= FX_WIN) && (irf.S(qs) < 0) && ...
        (isempty(pos) || isequal(pos, 1));
frep('WALL fx_ok (R10-P''s five-term form, pf_monetary_irf.m:281-286): %s   [path Q1/Q2/Q4/Q8/Q12 = %+.4f/%+.4f/%+.4f/%+.4f/%+.4f]\n', ...
     string(fx_ok), irf.S(1), irf.S(2), irf.S(4), irf.S(8), irf.S(12));
frep('  strict all(fx<=0) [diagnostic, not gating] : %s ; fx(1) = %+.3e ; pos quarters Q1..Q12 = [%s]\n\n', ...
     string(fx_strict), fx(1), num2str(pos(:)'));
if ~fx_ok, t1_ok = false; allpass = false; end

% ---- C-H4 (the SIGN walls are seen to fail) -----------------------------------------
scratchLegs = legs;
scratchLegs{1,2} = -scratchLegs{1,2};   % negate the consumption leg's series
sok_scratch = true(size(scratchLegs,1),1);
for L = 1:size(scratchLegs,1)
    x = scratchLegs{L,2};
    [~, q] = max(abs(x(W))); pk = x(q);
    s1ok = pk ~= 0 && sign(pk) == sign(scratchLegs{L,3});
    s2ok = pk ~= 0 && sign(pk) == sign(scratchLegs{L,5});
    sok_scratch(L) = s1ok && s2ok;
end
t1_ok_scratch = all(sok_scratch) && empFalls && fx_ok;
ch4 = ~t1_ok_scratch;   % the SCRATCH t1_ok must go FALSE -- a wall that never fails is not a wall
frep('C-H4 (the SIGN walls are SEEN TO FAIL): negating the consumption leg''s series in a\n');
frep('   scratch copy of the leg table -> t1_ok(scratch) = %s (want false; real t1_ok = %s)\n', ...
     string(t1_ok_scratch), string(t1_ok));
frep('   C-H4 : %s\n\n', string(ch4));
if ~ch4, void = true; kill = tern(isempty(kill), 'C-H4', kill); end

% ---- C-H1 (independent recomputation of the fx_phase ratio) ------------------------
% Sweeps the WHOLE printed irf.S (T=200), never the W=1:60 sub-path the eight-leg loop wrote.
ratio_indep = max(max(irf.S), 0) / max(abs(min(irf.S)), eps);
[fxp_trough, fxp_tq] = min(irf.S); [fxp_hump, fxp_hq] = max(irf.S);
fxp_ratio = max(fxp_hump, 0) / max(abs(fxp_trough), eps);
ch1a = abs(ratio_indep - fxp_ratio) < 1e-12;
ratio_W = max(max(irf.S(W)), 0) / max(abs(min(irf.S(W))), eps);
% ⭐⭐⭐ ROW 11.10 (2026-09-13, register §1.-415): THE "SEEN TO FAIL" CLAUSE NO LONGER RIDES ON THE
% LIVE PATH'S SHAPE. It used to be `abs(ratio_W - fxp_ratio) > 1e-12` -- "the sub-path ratio must be a
% DIFFERENT number" -- which is a valid discriminator ONLY while the hump lies BEYOND W. When the hump
% and trough both sit inside W the two ratios are equal FOR A CORRECT SCRIPT TOO, so the control could
% not tell a correct whole-series computation from a buggy W-only one, and it failed the correct case.
% MEASURED at battery L71A (row 8.4): the port moved the HY hump to Q36, inside W, ratio_W == fxp_ratio
% to 0.000e+00, ch1a TRUE, and the exhibit went VOID on a control whose own real test had passed.
% ⇒ the discrimination moves onto a SYNTHETIC path built here, exactly as C-H3 and C-H4 build theirs:
%   a LARGE hump beyond W and a SMALLER one inside it, so the whole-series and W ratios differ BY
%   CONSTRUCTION, and the whole-series expression must return the full-path value, not the sub-path
%   one. That fires on EVERY run, whatever the live path happens to be doing.
nS1   = numel(irf.S);
wEnd1 = max(W);
assert(wEnd1 + 10 <= nS1, 'C-H1 row 11.10: the printed series (%d) is too short to place a hump beyond W (%d)', nS1, wEnd1);
s_syn1                = zeros(nS1, 1);
s_syn1(5)             = -1.00;   % the trough, inside W
s_syn1(wEnd1 - 5)     = +0.25;   % a SMALLER hump, inside W
s_syn1(wEnd1 + 10)    = +0.80;   % the LARGER hump, BEYOND W  -> full-path ratio 0.80, W ratio 0.25
syn_full1 = max(max(s_syn1), 0)    / max(abs(min(s_syn1)), eps);
syn_W1    = max(max(s_syn1(W)), 0) / max(abs(min(s_syn1(W))), eps);
ch1b = abs(syn_full1 - syn_W1) > 1e-12;             % the synthetic IS discriminating (self-test)
ch1c = abs(syn_full1 - 0.80) < 1e-12 && abs(syn_W1 - 0.25) < 1e-12;   % and the whole-series form wins
ch1 = ch1a && ch1b && ch1c;
live_discrim1 = abs(ratio_W - fxp_ratio) > 1e-12;
frep('C-H1 (independent recomputation, whole series): max(irf.S,0)/|min(irf.S)| recomputed\n');
frep('   independently = %.12f vs script''s fxp_ratio = %.12f | |diff| = %.3e (wall 1e-12) : %s\n', ...
     ratio_indep, fxp_ratio, abs(ratio_indep-fxp_ratio), string(ch1a));
frep('   SEEN TO FAIL on a SYNTHETIC path (row 11.10; hump %.2f beyond W, %.2f inside, trough %.2f):\n', 0.80, 0.25, -1.00);
frep('   whole-series ratio = %.12f vs W-only ratio = %.12f, differ by %.3e (must exceed 1e-12) : %s\n', ...
     syn_full1, syn_W1, abs(syn_full1-syn_W1), string(ch1b));
frep('   and the whole-series form returns the FULL-path value (0.80), not the sub-path one (0.25) : %s\n', string(ch1c));
frep('   [live path, PRINTED not walled] W=1:60 ratio = %.12f vs full-path %.12f -> this path is %s\n', ...
     ratio_W, fxp_ratio, string(tern(live_discrim1, 'DISCRIMINATING', 'VACUOUS (hump inside W -- EXPECTED, not a fault)')));
frep('   C-H1 : %s\n\n', string(ch1));
if ~ch1, void = true; kill = tern(isempty(kill), 'C-H1', kill); end

% ---- C-H3 (the ratchet is seen to fail) ---------------------------------------------
fxp_test_path = [-1 -0.5 1.05];
fxp_test_ratio = max(max(fxp_test_path),0) / max(abs(min(fxp_test_path)),eps);
% ⚖ R19 (b'), §1.-338: the tolerance is now READ from the pin ONCE (RULE_TOL, above) and used
% BOTH by the amended classification rule and by the ratchet/pin-writing path below, so the two
% can never drift apart. C-H12 asserts the read value against the live R0 row's own tol field.
FX_PHASE_TOL = RULE_TOL;   % was a typed 0.02 until R19 (b'); the value is unchanged, its SOURCE is not
% VERIFIER FIX (read (a)): the FIRST term must test against the HY pin's OWN ratio
% (fxp_ratio, computed at :389), not against a bare 0 -- 0+FX_PHASE_TOL could never
% distinguish "breaches the pin" from "breaches zero", which is vacuous once fxp_ratio > 0.
ch3 = (fxp_test_ratio > fxp_ratio + FX_PHASE_TOL) && (fxp_test_ratio > 0.929477 + FX_PHASE_TOL);  % must BREACH both, i.e. return false-against-holds
frep('C-H3 (the ratchet is SEEN TO FAIL): synthetic [-1 -0.5 1.05] -> ratio %.6f -- BREACHES\n', fxp_test_ratio);
frep('   the HY pin''s OWN ''holds'' test (>%.6f+0.02) AND production''s (>0.929477+0.02,\n', fxp_ratio);
frep('   pf_monetary_irf.m:366-371''s block) : %s\n', string(ch3));
frep('   C-H3 : %s\n\n', string(ch3));
if ~ch3, void = true; kill = tern(isempty(kill), 'C-H3', kill); end

% ============================================================ E2.8: THE TWO `HY` PIN BLOCKS
% Write-first-then-ratchet, transcribed from pf_monetary_irf.m:302-347 and :372-434, with the
% two required changes: (i) per-line startsWith(strtrim(l),'HY ') reader, assert(sum<=1), in
% BOTH files -- never the PF Q1 reader's substring regexp; (ii) fresh variable names (`hytxt`).

% ---- fx_q1_pos_pin.txt | HY -- unconditional in all three §0 outcomes ---------------
tol = 2*options_.dynatol.f;                      % READ from the solver, never typed
m1_report = fullfile(repo, 'research', 'model_build/dd_twin_port/ecb_ladder_2026-09-02', 'm1_prestage_report_RUN6.txt');
m1_txt = fileread(m1_report);
tokm1 = regexp(m1_txt, 's_gap path Q1\.\.Q4 = ([-+0-9.eE]+)', 'tokens', 'once');
assert(~isempty(tokm1), 'hyb_monetary_irf: production Q1 s_gap not found in m1_prestage_report_RUN6.txt');
prod_s_q1 = str2double(tokm1{1});
% ⚖ R49 (2026-09-13, §1.-409): the two disclosure flags, declared before either pin block can set
% them. Neither enters TIER 1; both are printed in the token.
fx_q1_hy_breach = false; fx_phase_hy_breach = false;
pinfile_q1 = fullfile(root, 'aux', 'fx_q1_pos_pin.txt');
hytxt = fileread(pinfile_q1);
q1txt_before = hytxt;   % ROW 3.2: C-H10's reference -- this run's own start state (see C-H10)
hy_raw = strsplit(hytxt, sprintf('\n'));
hy_is_comment = ~cellfun('isempty', regexp(hy_raw, '^\s*(#|$)', 'once'));
hy_live = hy_raw(~hy_is_comment);
hy_live = hy_live(~cellfun(@(l) isempty(strtrim(l)), hy_live));
hy_is_hy = cellfun(@(l) startsWith(strtrim(l), 'HY '), hy_live);
assert(sum(hy_is_hy) <= 1, 'fx_q1_pos_pin.txt: %d live HY rows -- a re-pin must REPLACE, never append', sum(hy_is_hy));
frep('FX_Q1_POS_PIN reader (per-line startsWith(''HY ''), never the PF substring regexp):\n');
frep('   %d comment lines skipped, live rows found = %d, live HY rows = %d\n', ...
     sum(hy_is_comment), numel(hy_live), sum(hy_is_hy));
q1_written_val = irf.S(1);
if ~any(hy_is_hy)
    % ⭐ THE FIRST WRITE MUST STAMP TOO (row R1R2, verifier pass 9). A legitimate first write
    % emitted no `# RE-PIN` line, so check_stage S4 would reject the row it had just written -- and,
    % chained with the deletion path S4 now blocks, this branch was the RESET: an empty ratchet let
    % it re-pin in ANY direction with no R2/R3/R5 check and nothing in the file to show it. Stamping
    % here makes the first write provable on the same footing as a re-pin.
    fh = fopen(pinfile_q1, 'a');
    fprintf(fh, '# RE-PIN %s by hyb_monetary_irf.m (FIRST WRITE, no prior row): HY (none) -> %.12e | tol (none) -> %.3e | dir NO-GROW\n', ...
            datestr(now, 'yyyy-mm-ddTHH:MM:SS'), q1_written_val, tol);
    fprintf(fh, 'HY | %.12e | %.3e | %.6e\n', q1_written_val, tol, prod_s_q1);
    fclose(fh);
    fx_q1_hy_ok = true;
    frep('FX_Q1_POS_PIN: WRITTEN (first HY pin, appended) -- irf.S(1) = %+.6e, tol = %.3e\n\n', q1_written_val, tol);
    q1_pin_readback = q1_written_val;
else
    hy_row = hy_live{hy_is_hy};
    hytok = strsplit(hy_row, '|');
    assert(numel(hytok) == 4, 'fx_q1_pos_pin.txt: HY row must have exactly 4 fields, got %d', numel(hytok));
    q1_pinned = str2double(hytok{2}); q1_pintol = str2double(hytok{3});
    q1_pin_readback = q1_pinned;
    q1_ruled = false;
    if q1_written_val > q1_pinned + q1_pintol
        % ⚖ ROW 3.2: the ruled verb (repin_ruled_row.m). HY is covered ONLY by a ruling whose scope
        % token names HY -- R25's (amendment R25a) is [R0,PF], so under it alone the breach STANDS
        % (fx_q1_hy_ok false), with one printed "do NOT cover" note. R30's token is [HY].
        [q1_ruled, q1_ruled_rb, q1_ruled_note] = repin_ruled_row(pinfile_q1, 'HY', q1_written_val, 'hyb_monetary_irf.m');
        % ⚖ R49 (2026-09-13, §1.-409): the Q1 LEVEL ratchet is a DISCLOSURE, not a kill. The breach
        % is still computed and still PRINTED below; it no longer fails TIER 1. The HY exhibit's own
        % `fx_ok` (the five-term window form, R10-P) is UNTOUCHED and still blocks, so a wrong FX
        % sign in the hybrid regime still stops a row dead.
        fx_q1_hy_ok = true;
        fx_q1_hy_breach = ~q1_ruled;
        if q1_ruled
            q1_pin_readback = q1_ruled_rb;
            frep('FX_Q1_POS_PIN: BREACHED -- irf.S(1) = %+.6e > pinned %+.6e + tol %.3e (RE-PINNED UNDER A RULING)\n', ...
                 q1_written_val, q1_pinned, q1_pintol);
        else
            frep('FX_Q1_POS_PIN: BREACHED -- irf.S(1) = %+.6e > pinned %+.6e + tol %.3e (fx_q1_hy_ok = false)\n', ...
                 q1_written_val, q1_pinned, q1_pintol);
        end
        frep('   %s\n\n', q1_ruled_note);
    elseif q1_written_val < q1_pinned - q1_pintol
        fx_q1_hy_ok = true;
        frep('FX_Q1_POS_PIN: RE-PIN candidate -- irf.S(1) = %+.6e < pinned %+.6e (shrunk; not rewritten)\n\n', ...
             q1_written_val, q1_pinned);
    else
        fx_q1_hy_ok = true;
        frep('FX_Q1_POS_PIN: HOLDS -- irf.S(1) = %+.6e within pinned %+.6e +/- tol %.3e\n\n', ...
             q1_written_val, q1_pinned, q1_pintol);
    end
    % ⭐⭐⭐ THE ARMED RE-PIN PATH (ladder row 1.2b, §1.-374, PRINCIPAL RULING 2 of 2026-09-08).
    % UNARMED THIS IS A NO-OP and the ratchet behaves exactly as it did before repin_hy_row.m
    % existed. ARMED (AUSPAC_REPIN names this file), THE RUN replaces the row at %%.12e -- which
    % is what check_stage S4 demands ("written BY A RUN, never by a build") and what THIS FILE's
    % own assert above demands ("a re-pin must REPLACE, never append"), and which no line
    % performed until now. ⛔ NEVER ON A BREACH: a re-pin may not launder the failure the ratchet
    % exists to raise. See repin_hy_row.m for the four refusals and repin_hy_row_control.m for
    % the controls, every one of which can be seen to fail.
    if q1_ruled
        frep('   RE-PIN (routine, repin_hy_row.m): NOT ATTEMPTED -- the row was just re-pinned under a ruling.\n\n');
    elseif fx_q1_hy_ok
        [~, q1_pin_readback, q1_repin_note] = repin_hy_row(pinfile_q1, q1_written_val, tol, prod_s_q1);
        frep('   %s\n\n', q1_repin_note);
    else
        frep('   RE-PIN: NOT ATTEMPTED -- the ratchet is BREACHED; a re-pin may never launder a failure.\n\n');
    end
end
% ⚖ R49 (§1.-409): the HY Q1 LEVEL pin is a DISCLOSURE ratchet; the HY `fx_ok` (R10-P's five-term
% window form) is untouched and still blocks. Both breaches print in the token below.
% C-H2 for this pin: the just-written/read field 2 equals the printed measurement to 1e-12.
ch2a = abs(q1_pin_readback - q1_written_val) < 1e-12 || ~any(hy_is_hy);   % first write: trivial by construction
frep('C-H2 (fx_q1_pos_pin.txt): HY field 2 == printed measurement to 1e-12 : %s\n\n', string(ch2a));

% ---- fx_phase_pin.txt | HY -- gated on the §0 classification ------------------------
fxp_pinfile = fullfile(root, 'aux', 'fx_phase_pin.txt');
phtxt_before = fileread(fxp_pinfile);   % ROW 3.2: C-H10's reference -- read before this run writes it
if strcmp(classification, 'UNDECIDED')
    fx_phase_hy_ok = true;
    frep('FX_PHASE_PIN | HY: DEFERRED -- classification UNDECIDED (§0''s pre-declared fallback).\n');
    frep('   ratio %.6f PRINTED, NOT WRITTEN this stage; fx_phase_ok forced true for HY; the row\n', fxp_ratio);
    frep('   is filed for the principal.\n\n');
    ch2b = true;   % nothing written -- C-H2 vacuous
else
    hyphtxt = fileread(fxp_pinfile);
    hyph_raw = strsplit(hyphtxt, sprintf('\n'));
    hyph_is_comment = ~cellfun('isempty', regexp(hyph_raw, '^\s*(#|$)', 'once'));
    hyph_live = hyph_raw(~hyph_is_comment);
    hyph_live = hyph_live(~cellfun(@(l) isempty(strtrim(l)), hyph_live));
    hyph_is_hy = cellfun(@(l) startsWith(strtrim(l), 'HY '), hyph_live);
    assert(sum(hyph_is_hy) <= 1, 'fx_phase_pin.txt: %d live HY rows -- a re-pin must REPLACE, never append', sum(hyph_is_hy));
    frep('FX_PHASE_PIN reader (per-line startsWith(''HY ''), never the PF substring regexp):\n');
    frep('   %d comment lines skipped, live rows found = %d, live HY rows = %d\n', ...
         sum(hyph_is_comment), numel(hyph_live), sum(hyph_is_hy));
    if ~any(hyph_is_hy)
        % ⭐ THE FIRST WRITE MUST STAMP TOO (row R1R2, verifier pass 9). A legitimate first write
        % emitted no `# RE-PIN` line, so check_stage S4 would reject the row it had just written -- and,
        % chained with the deletion path S4 now blocks, this branch was the RESET: an empty ratchet let
        % it re-pin in ANY direction with no R2/R3/R5 check and nothing in the file to show it. Stamping
        % here makes the first write provable on the same footing as a re-pin.
        fh = fopen(fxp_pinfile, 'a');
        fprintf(fh, '# RE-PIN %s by hyb_monetary_irf.m (FIRST WRITE, no prior row): HY (none) -> %.12e | tol (none) -> %.3e | dir NO-GROW\n', ...
                datestr(now, 'yyyy-mm-ddTHH:MM:SS'), fxp_ratio, FX_PHASE_TOL);
        fprintf(fh, 'HY | %.12e | %.3e | %.6e\n', fxp_ratio, FX_PHASE_TOL, 0.929477);
        fclose(fh);
        fx_phase_hy_ok = true;
        ph_readback = fxp_ratio;
        frep('FX_PHASE_PIN: WRITTEN (first HY pin, appended) -- ratio = %.6f (full T=200 path,\n', fxp_ratio);
        frep('   classification %s), tol = %.3e\n\n', classification, FX_PHASE_TOL);
    else
        hyph_row = hyph_live{hyph_is_hy};
        hyphtok = strsplit(hyph_row, '|');
        assert(numel(hyphtok) == 4, 'fx_phase_pin.txt: HY row must have exactly 4 fields, got %d', numel(hyphtok));
        ph_pinned = str2double(hyphtok{2}); ph_pintol = str2double(hyphtok{3});
        ph_readback = ph_pinned;
        if fxp_ratio > ph_pinned + ph_pintol
            fx_phase_hy_ok = true;        % ⚖ R49 (§1.-409): DISCLOSURE, not a kill
            fx_phase_hy_breach = true;
            frep('FX_PHASE_PIN: BREACHED -- ratio = %.6f > pinned %.6f + tol %.3e (R49: DISCLOSURE, does NOT set fx_phase_hy_ok false)\n\n', ...
                 fxp_ratio, ph_pinned, ph_pintol);
        elseif fxp_ratio < ph_pinned - ph_pintol
            fx_phase_hy_ok = true;
            frep('FX_PHASE_PIN: RE-PIN candidate -- ratio = %.6f < pinned %.6f (shrunk; not rewritten)\n\n', ...
                 fxp_ratio, ph_pinned);
        else
            fx_phase_hy_ok = true;
            frep('FX_PHASE_PIN: HOLDS -- ratio = %.6f within pinned %.6f +/- tol %.3e\n\n', ...
                 fxp_ratio, ph_pinned, ph_pintol);
        end
        % ⭐⭐⭐ THE ARMED RE-PIN PATH (ladder row 1.2b, §1.-374, PRINCIPAL RULING 2 of 2026-09-08).
        % UNARMED THIS IS A NO-OP and the ratchet behaves exactly as it did before repin_hy_row.m
        % existed. ARMED (AUSPAC_REPIN names this file), THE RUN replaces the row at %%.12e -- which
        % is what check_stage S4 demands ("written BY A RUN, never by a build") and what THIS FILE's
        % own assert above demands ("a re-pin must REPLACE, never append"), and which no line
        % performed until now. ⛔ NEVER ON A BREACH: a re-pin may not launder the failure the ratchet
        % exists to raise. See repin_hy_row.m for the four refusals and repin_hy_row_control.m for
        % the controls, every one of which can be seen to fail.
        if fx_phase_hy_ok
            [~, ph_readback, ph_repin_note] = repin_hy_row(fxp_pinfile, fxp_ratio, FX_PHASE_TOL, 0.929477);
            frep('   %s\n\n', ph_repin_note);
        else
            frep('   RE-PIN: NOT ATTEMPTED -- the ratchet is BREACHED; a re-pin may never launder a failure.\n\n');
        end
    end
    ch2b = abs(ph_readback - fxp_ratio) < 1e-12 || ~any(hyph_is_hy);
end
frep('  fx_phase hump = %+.6f%% @Q%d | trough = %+.6f%% @Q%d | ratio (GATES if written) = %.6f\n', ...
     fxp_hump, fxp_hq, fxp_trough, fxp_tq, fxp_ratio);
frep('  fx_phase_ok (HY) = %s\n', string(fx_phase_hy_ok));
frep('C-H2 (fx_phase_pin.txt): HY field 2 == printed measurement to 1e-12 (or vacuous under\n');
frep('   UNDECIDED) : %s\n\n', string(ch2b));
ch2 = ch2a && ch2b;
% ⚖ R49 (§1.-409): the HY phase pin is a DISCLOSURE ratchet too.
frep('\n⚖ R49 DISCLOSURE RATCHETS (computed and printed exactly as before; NEVER gating):\n');
frep('   FX_Q1_POS_PIN[HY] breach = %s ; FX_PHASE_PIN[HY] breach = %s\n', ...
     string(fx_q1_hy_breach), string(fx_phase_hy_breach));

% ============================================================ E2.9: RESTORE fin-OFF
bRestore = build_joint_mce();   % ROW 10.4: restore the DECLARED form of record, not a typed fin-OFF
ch9_restore = strcmp(fileread(bRestore.file), txtRef);
[~, srcShaExitRaw] = system(sprintf('git hash-object %s', srcFile));
srcShaExit = strtrim(srcShaExitRaw);
[~, gitAfterRaw] = system(sprintf('cd %s && git status --porcelain -- auspac/model', repo));
gitBeforeLines = strsplit(strtrim(gitBeforeRaw), newline);
gitAfterLines  = strsplit(strtrim(gitAfterRaw), newline);
newLines = setdiff(gitAfterLines, gitBeforeLines);
allowedNew = {'?? auspac/model/consumption_joint_hyb.mod', '?? auspac/model/consumption_joint_hyb.PRODUCER.txt', ...
              '?? auspac/model/consumption_joint_mce.PRODUCER.txt', ''};
extraNew = newLines(~ismember(strtrim(newLines), strtrim(allowedNew)));
% ⭐⭐⭐ C-H9 CARRIED A TYPED MODEL-VINTAGE CONSTANT, AND DID NOT PRINT IT (ladder row 1.2b,
% §1.-374, PRINCIPAL RULING 2). Until 2026-09-08 this line read
%     ch9 = strcmp(entry,exit) && strncmp(srcShaEntry,'737d70bf9331',12) && isempty(extraNew) && ch9_restore;
% Four conjuncts, of which the report printed THREE. The hidden one pinned the model to ONE
% VINTAGE -- the pre-row-1.2b `737d70bf9331` -- so on L56B the artefact showed FOUR legs `true`
% beside `C-H9 : false` and the cause was in no line of the report. Two defects, and the second
% is the worse: (i) a vintage literal fires on the CORRECT state after ANY landing and has no
% true-positive mode reachable without reverting the model -- a false-positive generator, not a
% gate, and unlike RB3A's K0 it had no documented refresh procedure; (ii) an unprinted conjunct
% makes its own failure UNDIAGNOSABLE FROM THE ARTEFACT. ⇒ the vintage becomes a PRINTED STAMP
% and leaves the pass/fail; the gate keeps exactly what its own name claims -- nothing shipped
% moved DURING THIS RUN -- via entry==exit, no stray git lines, and a byte-identical restore.
% NOTHING THAT COULD EVER HAVE CAUGHT A REAL DEFECT IS REMOVED, and the hash stays in the
% artefact for any reader. Control: hyb_ch9_vintage_control.m.
ch9 = strcmp(srcShaEntry, srcShaExit) && isempty(extraNew) && ch9_restore;
frep('C-H9 (nothing shipped moved): consumption_joint.mod hash entry=%s exit=%s : %s\n', ...
     srcShaEntry, srcShaExit, string(strcmp(srcShaEntry, srcShaExit)));
frep('   MODEL VINTAGE STAMP (PRINTED, NOT A WALL -- see the note above): %s\n', srcShaEntry(1:12));
frep('   mce file restored byte-identical to entry : %s | new git-status lines beyond the\n', string(ch9_restore));
frep('   generated/gitignored set : %s\n', tern(isempty(extraNew), '(none)', strjoin(extraNew, ' | ')));
frep('   consumption_joint_hyb.mod DELIBERATELY LEFT ON DISK (E2.9/E5) : %s\n', string(isfile(hybFile)));
frep('   C-H9 : %s\n\n', string(ch9));
if ~ch9, void = true; kill = tern(isempty(kill), 'C-H9', kill); end

% ============================================================ C-H7 (S4 cannot SKIP)
% Runs check_mce_form.py three times: hyb present, hyb moved aside, a PE_MCE_-contaminated
% copy in its place -- each restored before the next.
cmfScript = fullfile(repo, 'auspac', 'aux', 'check_mce_form.py');
[st1, out1] = system(sprintf('cd %s && python3 %s', repo, cmfScript));
ok1 = (st1 == 0) && contains(out1, '[S4 hybrid: PASS]');

hybBak = [hybFile '.chh7bak'];
movefile(hybFile, hybBak);
[st2, out2] = system(sprintf('cd %s && python3 %s', repo, cmfScript));
ok2 = (st2 == 0) && contains(out2, '[S4 hybrid: SKIPPED]');
movefile(hybBak, hybFile);

origHyb = fileread(hybFile);
fh = fopen(hybFile, 'w');
fwrite(fh, [origHyb newline 'PE_MCE_AU_HH_COR = 0.5*PE_MCE_AU_HH_COR(+1);' newline]);
fclose(fh);
[st3, out3] = system(sprintf('cd %s && python3 %s', repo, cmfScript));
ok3 = (st3 == 1) && contains(out3, '[S4 hybrid: FAIL]');
fh = fopen(hybFile, 'w'); fwrite(fh, origHyb); fclose(fh);   % restore the real file, byte-identical

ch7 = ok1 && ok2 && ok3;
frep('C-H7 (S4 cannot SKIP silently -- three invocations of check_mce_form.py):\n');
frep('   (1) hyb present         : exit %d, [S4 hybrid: PASS]    found : %s\n', st1, string(ok1));
frep('   (2) hyb moved aside     : exit %d, [S4 hybrid: SKIPPED] found : %s\n', st2, string(ok2));
frep('   (3) PE_MCE_-contaminated: exit %d, [S4 hybrid: FAIL]    found : %s (E5a promotion, seen to fail)\n', st3, string(ok3));
frep('   C-H7 : %s\n\n', string(ch7));
if ~ch7, void = true; kill = tern(isempty(kill), 'C-H7', kill); end

% ============================================================ C-H10 (pins not widened by
% deletion, and the token diff -- the two-file re-print + counts + substring test; the
% .done token-diff itself is a battery-DIGEST-level control, run_step.sh/run_guard_sweep.sh,
% not reproducible inside this MATLAB script -- disclosed rather than fabricated.)
q1txt_after = fileread(pinfile_q1);
phtxt_after = fileread(fxp_pinfile);
frep('C-H10 (pins re-printed VERBATIM after the run):\n');
frep('--- auspac/aux/fx_q1_pos_pin.txt ---\n%s\n', q1txt_after);
frep('--- auspac/aux/fx_phase_pin.txt ---\n%s\n', phtxt_after);
q1_lines = strsplit(strtrim(q1txt_after), newline);
q1_comment_n = sum(~cellfun('isempty', regexp(q1_lines, '^\s*#', 'once')));
q1_live_n = sum(~cellfun('isempty', regexp(q1_lines, '^\s*\w+\s*\|', 'once')));
ph_lines = strsplit(strtrim(phtxt_after), newline);
ph_comment_n = sum(~cellfun('isempty', regexp(ph_lines, '^\s*#', 'once')));
ph_live_n = sum(~cellfun('isempty', regexp(ph_lines, '^\s*\w+\s*\|', 'once')));
frep('   fx_q1_pos_pin.txt: %d comment lines skipped, live rows found = %d\n', q1_comment_n, q1_live_n);
frep('   fx_phase_pin.txt : %d comment lines skipped, live rows found = %d\n', ph_comment_n, ph_live_n);
% numel(f)==4 assert result on the live rows just parsed above
q1_live_rows = q1_lines(~cellfun('isempty', regexp(q1_lines, '^\s*\w+\s*\|', 'once')));
q1_field_ok = all(cellfun(@(l) numel(strsplit(l,'|')) == 4, q1_live_rows));
ph_live_rows = ph_lines(~cellfun('isempty', regexp(ph_lines, '^\s*\w+\s*\|', 'once')));
ph_field_ok = all(cellfun(@(l) numel(strsplit(l,'|')) == 4, ph_live_rows));
frep('   numel(fields)==4 on every live row : fx_q1_pos_pin %s | fx_phase_pin %s\n', ...
     string(q1_field_ok), string(ph_field_ok));
% HY-tag substring test, BOTH WAYS: R0/PF/HY pairwise non-containing.
tags = {'R0','PF','HY'};
subOk = true;
for ii = 1:3, for jj = 1:3, if ii~=jj && contains(tags{ii}, tags{jj}), subOk = false; end, end, end
frep('   HY-tag substring test (R0/PF/HY pairwise non-containing, BOTH ways) : %s\n', string(subOk));

% VERIFIER FIX (read (a)): the R0/PF rows of BOTH pin files are compared IN-SCRIPT, never
% deferred to the digest.
% ⛔ ROW 3.2 (2026-09-11): the reference WAS the fixed copy in snapshot_pre_4c_H3/. That encoded
% "R0/PF have not changed since row 4c-H3", which any LEGITIMATE R0/PF re-pin earlier in the same
% battery falsifies -- monetary_irf (pilot) and pf_monetary_irf (PF battery) both run BEFORE this
% script -- so the HY exhibit would VOID on every landing that re-pins R0/PF. The control's purpose
% is "THIS RUN does not touch the R0/PF rows", and its reference is now this run's OWN start state,
% read before any write here (q1txt_before at the fx_q1 reader, phtxt_before at the fx_phase one).
extract_row = @(txt, tag) regexp(txt, ['^' tag ' \|[^\n]*'], 'match', 'once', 'lineanchors');   % [^\n]*, never .*$ (MATLAB's . matches newline; the M3/4c-H1 trap, fourth time)
q1_R0_ok = strcmp(extract_row(q1txt_before,'R0'), extract_row(q1txt_after,'R0'));
q1_PF_ok = strcmp(extract_row(q1txt_before,'PF'), extract_row(q1txt_after,'PF'));
ph_R0_ok = strcmp(extract_row(phtxt_before,'R0'), extract_row(phtxt_after,'R0'));
ph_PF_ok = strcmp(extract_row(phtxt_before,'PF'), extract_row(phtxt_after,'PF'));
frep('   R0/PF ROWS unchanged BY THIS RUN (vs the pin text this run read before writing; byte-identical, IN-SCRIPT):\n');
frep('     fx_q1_pos_pin.txt R0 : %s | PF : %s\n', tern(q1_R0_ok,'PASS','FAIL'), tern(q1_PF_ok,'PASS','FAIL'));
frep('     fx_phase_pin.txt  R0 : %s | PF : %s\n', tern(ph_R0_ok,'PASS','FAIL'), tern(ph_PF_ok,'PASS','FAIL'));
rowsUnchanged = q1_R0_ok && q1_PF_ok && ph_R0_ok && ph_PF_ok;
frep('   token diff against the last green .done -- a battery-DIGEST-level control, not\n');
frep('   reproducible inside this script; disclosed, not fabricated.\n');
ch10 = q1_field_ok && ph_field_ok && subOk && rowsUnchanged;
frep('   C-H10 : %s\n\n', string(ch10));
if ~ch10, void = true; kill = tern(isempty(kill), 'C-H10', kill); end

% ============================================================ E2.10: THE TOKEN
nT3 = size(legs,1);
t3out = 0;
for L = 1:size(legs,1)
    x = legs{L,2}; [~, q] = max(abs(x(W))); pk = x(q);
    cr1 = legs{L,3}; rel1 = abs(pk-cr1)/abs(cr1);
    if rel1 >= 5e-2, t3out = t3out + 1; end
end
frep('--- E2.10 THE TOKEN (rule P25 K3: never a bare pass) ---\n');
if void
    frep('HYB PARITY (§6.3 monetary, hybrid-PF vs certified R1/R2): VOID -- a correctness leg\n');
    frep('  or a mandatory-printing control failed at %s; nothing is adjudicated from this run.\n', kill);
elseif allpass && t1_ok
    frep('HYB PARITY (§6.3 monetary, hybrid-PF vs certified R1/R2): TIER 1 STRUCTURAL WALLS PASS;\n');
    frep('  %d of %d TIER-3 COMPARATORS OUTSIDE BAND\n', t3out, nT3);
else
    frep('HYB PARITY (§6.3 monetary, hybrid-PF vs certified R1/R2): TIER 1 STRUCTURAL MISS --\n');
    frep('  a SIGN, employment, fx_ok or fx_phase leg failed (%d of %d legs also outside the\n', t3out, nT3);
    frep('  tier-3 band)\n');
end
frep('\nQ200-CLASSIFICATION FOR THE RECORD: %s\n', classification);
fclose(fid);
fprintf('hyb_monetary_irf: report written to %s\n', report);
type(report);

% ---- local functions -----------------------------------------------------------------
function s = tern(cond, a, b)
if cond, s = a; else, s = b; end
end

function [verdict, cond] = classify_terminal_rule(hqA, hqB, hqC, TA, TB, TC, rA, rB, rC, rD, trA, trD, tol)
% §0 THE RULE THAT DECIDES — AS AMENDED UNDER R19 OPTION (b'), ADOPTED AT §1.-338.
%
% ⭐ WHY IT WAS AMENDED (row 4c-H4, §1.-337). The rule as first written asked only WHERE the
% hump is, and the hump is a MAX OVER A PATH that carries two unrelated objects: a last-column
% excursion whose amplitude is NON-MONOTONE in T (+0.027816 % @Q200 at T=200, below +0.000789 %
% at T=250, back up to +0.001470 % @Q300 at T=300, below again at T=400 and T=600), and a
% STATIONARY interior feature at Q135 (+0.000789 %, ratio 0.007421, identical at T = 250/400/600).
% Whichever is larger is what gets reported, so a whole classification hinged on their crossing.
% At T=400 the interior feature wins and hqC = 135, which is what made TERMINAL-1 read a
% collapsing excursion as evidence AGAINST the terminal reading. Both arms below close that:
%
%   TERMINAL-1'  each of A/B/C satisfies  hq >= T-2  OR  ratio < tol
%                (either the hump tracks the last column, or it has fallen below what the pin
%                 can resolve from zero — a ratio under tol is not a hump the pin distinguishes)
%   PHASE-2'     adds  min(rB, rC) >= tol
%                (a stability test with no floor certifies "the phase property is stable"
%                 exactly when there is no phase property left to be stable)
%
% ⚠ THE FLOOR IS NOT CHOSEN BY THIS RULE. `tol` is FX_PHASE_TOL, READ by the caller from
% auspac/aux/fx_phase_pin.txt, itself a PORT typed from check_bk_var.m:176 / check_bk.m:120 —
% production's own tolerance. Row 4c-H4 measured the amended verdict INVARIANT at tol/2, tol
% and 2*tol, and its C-R4 shows the amendment DISCRIMINATES (an interior stable hump BELOW the
% floor classifies PHASE-PROPERTY under the old rule and UNDECIDED under this one).
% TERMINAL-2 and PHASE-1 are UNCHANGED.
assert(nargin >= 13 && isfinite(tol) && tol > 0, ...
    'classify_terminal_rule: the R19(b'') floor is mandatory and must be READ from the pin');
lastcolA = (hqA >= TA-2); lastcolB = (hqB >= TB-2); lastcolC = (hqC >= TC-2);
cond.T1 = (lastcolA || rA < tol) && (lastcolB || rB < tol) && (lastcolC || rC < tol);
cond.T1txt = sprintf('[%d>=%d %d>=%d %d>=%d | ratios %.6f %.6f %.6f vs tol %.6g]', ...
    hqA, TA-2, hqB, TB-2, hqC, TC-2, rA, rB, rC, tol);
cond.T2 = (rD < 0.5*rA) && (abs(trD - trA) < 0.05*abs(trA));
cond.T2txt = sprintf('[rD=%.6f 0.5*rA=%.6f | dtr=%.3e vs %.3e]', rD, 0.5*rA, abs(trD-trA), 0.05*abs(trA));
cond.P1 = (abs(hqA-hqB) <= 2) && (abs(hqB-hqC) <= 2) && (abs(hqA-hqC) <= 2) && ...
          (hqA < TA-10) && (hqB < TB-10) && (hqC < TC-10);
cond.P1txt = sprintf('[hq %d %d %d]', hqA, hqB, hqC);
cond.P2 = (abs(rC - rB) < 0.01) && (min(rB, rC) >= tol);
cond.P2txt = sprintf('[|rC-rB|=%.6f | min(rB,rC)=%.6f vs tol %.6g]', abs(rC-rB), min(rB,rC), tol);
if cond.T1 && cond.T2
    verdict = 'TERMINAL-ARTEFACT';
elseif cond.P1 && cond.P2
    verdict = 'PHASE-PROPERTY';
else
    verdict = 'UNDECIDED';
end
end

function s = split_hump(irfS, T)
% ⭐ R19 OPTION (b')'s SECOND HALF, adopted at §1.-338: report the LAST-COLUMN EXCURSION and the
% INTERIOR FEATURE as two named objects, so a classification can never again turn on which of
% them is momentarily larger without anyone being able to see it. The split is at T-2, the same
% boundary TERMINAL-1 already uses, so the decomposition and the rule agree by construction.
% ⚠ REPORTING ONLY. The pin's object is unchanged — the HY row still carries the FULL-PATH
% ratio at the exhibit's own T, the same object as the R0 and PF rows (§0 QUESTION 2). Changing
% what the pin measures would break comparability with R0/PF, which this row does not do.
n = numel(irfS);
s.trough = min(irfS); [~, s.trough_q] = min(irfS);
[s.full_hump, s.full_q] = max(irfS);
s.full_ratio = max(s.full_hump, 0) / max(abs(s.trough), eps);
iTerm = max(1, min(n, T-2)):min(n, T);
[s.term_hump, kt] = max(irfS(iTerm)); s.term_q = iTerm(1) + kt - 1;
s.term_ratio = max(s.term_hump, 0) / max(abs(s.trough), eps);
iInt = 1:max(1, min(n, T-3));
[s.int_hump, ki] = max(irfS(iInt)); s.int_q = iInt(1) + ki - 1;
s.int_ratio = max(s.int_hump, 0) / max(abs(s.trough), eps);
s.winner = 'INTERIOR'; if s.term_hump >= s.int_hump, s.winner = 'LAST-COLUMN'; end
end
