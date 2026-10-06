% h4_terminal_rule_probe -- LADDER ROW 4c-H4, a MEASUREMENT. Tag H4A.
% Spec: research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_4C_H4_TERMINAL_RULE.md.
% Measures what the §0 terminal rule (as shipped at §1.-333) and an AMENDED rule say about
% the SAME six runs, so the principal can rule R19 option (b). It EDITS NOTHING: the tracked
% parity leg dd_twin/parity/hyb_monetary_irf.m keeps its rule.
% ⚠ ORDER (the L38A/L38B lesson, transcribed from hyb_monetary_irf.m:152-183): backward
% compile -> twin_baseline -> Binit/Xall over the BACKWARD names -> hybrid compile ->
% pf_map_twin. calibrateresiduals needs the backward model; the hybrid carries lead auxiliaries
% the baseline lacks.
% ⚠ The FLOOR (FX_PHASE_TOL) is READ from dd_twin/aux/fx_phase_pin.txt, never typed (C-R3),
% and its sensitivity is DISCLOSED at tol/2 and 2*tol (C-R5). Selecting a tol to reach a
% verdict would be the clause-4 offence this row is most exposed to.
% ⚠ MATLAB may segfault at teardown after PF runs (§1.-66) -- judge by the report token.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'h4_terminal_rule_probe: CWD must be dd_twin/model');
root = fileparts(pwd); repo = fileparts(root);
report = fullfile(repo, 'research', 'model_build/dd_twin_port/ecb_ladder_2026-09-02', 'h4_terminal_rule_report_H4A.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('dd-twin ROW 4c-H4 -- the §0 TERMINAL RULE''s two defects + C-H8''s negative arm (tag H4A)\n');
frep('Spec: research/ecb_ladder_2026-09-02/STAGE_SPEC_4C_H4_TERMINAL_RULE.md\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
global M_ options_ %#ok<GVMIS>
allctrl = true; failNote = '';
mceFile = fullfile(root, 'model', 'consumption_joint_mce.mod');
hybFile = fullfile(root, 'model', 'consumption_joint_hyb.mod');
srcFile = fullfile(root, 'model', 'consumption_joint.mod');
doneGuard = fullfile(root, 'ledger', '4c_H4.done');

% ================================================================= C-R8 SCOPE at START
[~, hS0] = system(sprintf('git -C %s hash-object dd_twin/model/consumption_joint.mod', repo));
srcShaEntry = strtrim(hS0);
[~, st0] = system(sprintf('git -C %s status --porcelain', repo));
linesBefore = strsplit(st0, newline); linesBefore = linesBefore(~cellfun(@isempty, linesBefore));
reachable = @(L) L(cellfun(@(l) numel(l) > 3 && any(strncmp(strtrim(l(4:end)), {'archive/','data/','documentation/'}, 7)), L));
txtRefMce = fileread(mceFile);
txtRefHyb = ''; if isfile(hybFile), txtRefHyb = fileread(hybFile); end
doneAbsent0 = ~isfile(doneGuard);
frep('--- C-R8 SCOPE at START ---\n');
frep('  hash-object consumption_joint.mod = %s\n', srcShaEntry);
frep('  reachable-path status lines (archive/ data/ documentation/): %d\n', numel(reachable(linesBefore)));
frep('  dd_twin/4c_H4.done ABSENT at START: %d\n\n', doneAbsent0);

% ================================================================= C-R9 Check Z at START
[~, czTxt0] = system(sprintf('cd %s && python3 dd_twin/aux/check_equivalence.py 2>&1 | tail -1', repo));
frep('--- C-R9 Check Z + pin/leg sha1s at START ---\n  %s\n', strtrim(czTxt0));
shaOf = @(rel) strtrim(evalcSys(sprintf('git -C %s hash-object %s', repo, rel)));
sha0 = {shaOf('dd_twin/aux/equivalence_pin.txt'), shaOf('dd_twin/parity/equivalence_legs.csv'), ...
        shaOf('dd_twin/parity/biphasic_legs.csv'), shaOf('dd_twin/aux/fx_phase_pin.txt'), ...
        shaOf('dd_twin/aux/fx_q1_pos_pin.txt')};
shaNm = {'equivalence_pin.txt','equivalence_legs.csv','biphasic_legs.csv','fx_phase_pin.txt','fx_q1_pos_pin.txt'};
for k = 1:numel(sha0), frep('  %-24s %s\n', shaNm{k}, sha0{k}); end
frep('\n');

% ================================================================= C-R3 the floor is READ
pinTxt = fileread(fullfile(root, 'aux', 'fx_phase_pin.txt'));
tkTol = regexp(pinTxt, 'FX_PHASE_TOL\s*=\s*([0-9.]+)', 'tokens', 'once');
assert(~isempty(tkTol), 'h4: FX_PHASE_TOL not found in fx_phase_pin.txt (C-R3)');
TOL = str2double(tkTol{1});
tolRowTk = regexp(pinTxt, '\nR0 \| [^|]+\| ([0-9.eE+-]+) \|', 'tokens', 'once');
tolRow = NaN; if ~isempty(tolRowTk), tolRow = str2double(tolRowTk{1}); end
cr3 = abs(TOL - 0.02) < 1e-12 && abs(tolRow - TOL) < 1e-12;
frep('C-R3 (the floor is READ, never typed): FX_PHASE_TOL = %.6g from the pin header;\n', TOL);
frep('   the live R0 row''s own tol field = %.6g (must agree) ; == 0.02 to 1e-12 : %d\n', tolRow, cr3);
frep('   SEEN TO FAIL: point the regexp at a file carrying no FX_PHASE_TOL -- the assert above fires.\n');
frep('   C-R3 : %d\n\n', cr3);
if ~cr3, allctrl = false; failNote = [failNote 'C-R3; ']; end

% ================================================================= C-R7 C-H8's NEGATIVE ARM
% C-H8(i) asserts build_joint_mce() with no args rewrites consumption_joint_mce.mod
% byte-identically. It has only ever printed TRUE. Here the byte-comparison is shown to FAIL
% on a deliberately perturbed copy, made in a TEMP DIR -- the tracked file is never touched.
infoRef = build_joint_mce();
txtAfter = fileread(infoRef.file);
ch8a_pos = strcmp(txtAfter, txtRefMce);
tmpd = tempname; mkdir(tmpd);
perturbed = [txtRefMce sprintf('\n%% h4 perturbation (temp dir only)\n')];
pf_ = fullfile(tmpd, 'perturbed.mod'); fh = fopen(pf_, 'w'); fwrite(fh, perturbed); fclose(fh);
ch8a_neg = ~strcmp(fileread(pf_), txtRefMce);
frep('C-R7 (C-H8''s comparator, exercised in both directions):\n');
frep('   POSITIVE: build_joint_mce() no-args rewrites consumption_joint_mce.mod byte-identically : %d\n', ch8a_pos);
frep('   NEGATIVE: the same byte-comparison against a perturbed copy (temp dir %s,\n', tmpd);
frep('             tracked file untouched) returns DIFFERENT : %d\n', ch8a_neg);
frep('   ⚠ SCOPE, corrected at the verifier read (b) 2026-09-06: this exercises the COMPARATOR\n');
frep('   (strcmp discriminates), NOT the regeneration path C-H8 guards -- build_joint_mce never\n');
frep('   sees the perturbed copy. C-H8''s structural negative (perturb the generator''s own anchor\n');
frep('   at build_joint_mce.m''s regexp, hyb_monetary_irf.m:101-102) remains UNEXECUTED. Do not\n');
frep('   read this as "C-H8 now has a negative arm".\n');
cr7 = ch8a_pos && ch8a_neg;
frep('   C-R7 : %d\n\n', cr7);
if ~cr7, allctrl = false; failNote = [failNote 'C-R7; ']; end
delete(pf_); rmdir(tmpd);

% ================================================================= BUILD + BASELINE + MAP
bHyb = build_joint_mce(struct('mode','hybrid','fin',true));
frep('HYBRID BUILD: mode=%s pac=%d fin.on=%d fin.H=%d\n', bHyb.mode, bHyb.pac, bHyb.fin.on, bHyb.fin.H);
finRepTxt = fileread(fullfile(root, 'blocks', 'financial_block_report.txt'));
tkRho = regexp(finRepTxt, 'au_taylor_rho\s*=\s*([0-9.]+)', 'tokens', 'once');
assert(~isempty(tkRho), 'h4: au_taylor_rho not found (run D leadrho)');
LEADRHO_D = str2double(tkRho{1});
frep('RUN D leadrho READ (never typed): %.6f\n\n', LEADRHO_D);

dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
enames = M_.endo_names; xnames = M_.exo_names;
TBIG = 600;                                   % run E is the longest rung
[init, innov0, exon, last, bdesc] = twin_baseline(2*TBIG);
ishk = find(strcmp(exon, 'res_AU_I_GAP'));
pintxt = fileread(fullfile(repo, 'dd_twin', 'ported', 'CURRENT_IRF_PINS.txt'));
tkS = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
shock = str2double(tkS{1});
frep('BASELINE, READ from twin_baseline: res_carry=''%s'', res_window=%d, res_decay=%.3g, trend %s\n', ...
     bdesc.res_carry, bdesc.res_window, bdesc.res_decay, string(bdesc.trend));
frep('shock: +%.4f %%/q on res_AU_I_GAP at Q1 (pin convention, READ)\n\n', shock);
mlB = M_.maximum_lag;
Binit = zeros(numel(enames), mlB);
for i = 1:numel(enames), Binit(i,:) = init{enames{i}}(last-mlB+1:last).data; end
Xall = zeros(2*TBIG, numel(xnames));
for j = 1:numel(xnames), Xall(:,j) = innov0{xnames{j}}.data; end
dynare('consumption_joint_hyb', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
mlP = M_.maximum_lag;
a = pf_map_twin(enames, xnames, init, last, Binit, Xall, ishk, shock);
frep('a.ipe (PE_MCE_ index set) is EMPTY : %d\n\n', isempty(a.ipe));

% ================================================================= THE SIX RUNS
RELWALL = 1e-10;
runspec = {'A',200,'flat',NaN; 'B',300,'flat',NaN; 'C',400,'flat',NaN; 'D',200,'ar',LEADRHO_D; ...
           'E',600,'flat',NaN; 'F',250,'flat',NaN};
runres = struct('label',{},'T',{},'hump',{},'hump_q',{},'trough',{},'trough_q',{},'ratio',{},'ok',{});
frep('--- THE SWEEP (A-D are §0''s own four runs; E and F are NEW rungs, PRINTED AND NEVER WALLED) ---\n');
for r = 1:size(runspec,1)
    Tn = runspec{r,2};
    opt = struct('tolmode','relative','auxinit',true);
    if strcmp(runspec{r,3},'ar'), opt.leadterm = 'ar'; opt.leadrho = runspec{r,4}; end
    [oo0, d0] = pf_solve_ramp(Tn, a, opt);
    b1 = opt; b1.shock = true; if d0.ok, b1.guess = oo0.endo_simul; end
    [oo1, d1] = pf_solve_ramp(Tn, a, b1);
    iS = find(strcmp(M_.endo_names, 'AU_S_GAP'), 1);
    irfS = (oo1.endo_simul(iS, mlP+(1:Tn)) - oo0.endo_simul(iS, mlP+(1:Tn)))';
    [trough, trough_q] = min(irfS); [hump, hump_q] = max(irfS);
    ratio = max(hump,0) / max(abs(trough), eps);
    okR = d0.ok && d1.ok && d0.relres < RELWALL && d1.relres < RELWALL;
    runres(r) = struct('label',runspec{r,1},'T',Tn,'hump',hump,'hump_q',hump_q, ...
                       'trough',trough,'trough_q',trough_q,'ratio',ratio,'ok',okR);
    frep('  RUN %s: T=%-3d terminal=%-4s | no-shock relres %.3e shocked relres %.3e (wall %.0e) : %d\n', ...
         runspec{r,1}, Tn, runspec{r,3}, d0.relres, d1.relres, RELWALL, okR);
    frep('    hump %+.6f%% @Q%-3d | trough %+.6f%% @Q%-3d | ratio %.6f\n', hump, hump_q, trough, trough_q, ratio);
    if ~okR, allctrl = false; failNote = [failNote sprintf('C-R6-run%s; ', runspec{r,1})]; end
end
frep('\n');

% ---- C-R6 COLD negative control (guess-free base options, maxit 3) ----
[~, dNC] = pf_solve_twin(200, a, struct('tolmode','relative','auxinit',true,'shock',true,'maxit',3));
ncfired = ~(dNC.relres < RELWALL);
frep('C-R6 (solve correctness + NEGATIVE control): all six runs'' shocked and no-shock relres < %.0e (above)\n', RELWALL);
frep('   COLD control (guess-free base options, maxit=3): relres %.3e -- FIRED (did not converge) : %d\n', dNC.relres, ncfired);
frep('   C-R6 : %d\n\n', all([runres.ok]) && ncfired);
if ~ncfired, allctrl = false; failNote = [failNote 'C-R6-cold; ']; end

% ================================================================= C-R1 REPRODUCTION of L38C
repTxt = fileread(fullfile(root, 'parity', 'hyb_monetary_irf_report.txt'));
frep('--- C-R1 REPRODUCTION of L38C''s four runs (read by regexp from hyb_monetary_irf_report.txt) ---\n');
cr1 = true;
for r = 1:4
    lab = runres(r).label;
    blk = regexp(repTxt, ['RUN ' lab ':[^\n]*\n[^\n]*'], 'match', 'once');
    tkH = regexp(blk, 'hump\s+([+-][0-9.]+)% @Q([0-9]+)', 'tokens', 'once');
    tkT = regexp(blk, 'trough\s+([+-][0-9.]+)% @Q([0-9]+)', 'tokens', 'once');
    tkR = regexp(blk, 'ratio\s+([0-9.]+)', 'tokens', 'once');
    assert(~isempty(tkH) && ~isempty(tkT) && ~isempty(tkR), 'h4: could not read RUN %s from the L38C report (C-R1)', lab);
    hL = str2double(tkH{1}); hqL = str2double(tkH{2});
    tL = str2double(tkT{1}); tqL = str2double(tkT{2}); rL = str2double(tkR{1});
    % ⭐ RUN-2 AMENDMENT (orchestrator, 2026-09-06): run 1's walls were TYPED (1e-4 relative on
    % hump/ratio, 1e-6 on trough) and were FINER THAN THE SOURCE'S OWN PRINT. The L38C report
    % writes these with %.6f, so a quantity read back from it carries a half-ulp of 5e-7
    % ABSOLUTE -- on run C's hump of 7.89e-4 that is 6.3e-4 RELATIVE, and on the trough of
    % 0.10628 it is 4.7e-6 relative. Run 1 therefore printed four exact-to-the-digit matches
    % and scored them 0. This is row 4a-B3's L37A/L37B lesson (a 1e-15 wall against a
    % 14-decimal print) in a second instrument. The wall is now DERIVED from the print format:
    % absolute, 2 x the half-ulp of %.6f. Quarters stay exact.
    PRINTULP = 0.5e-6;            % half-ulp of the report's own %.6f
    WALLABS  = 2 * PRINTULP;      % derived, not typed to fit
    dH = abs(runres(r).hump - hL); dR = abs(runres(r).ratio - rL); dT = abs(runres(r).trough - tL);
    okr = dH < WALLABS && dR < WALLABS && dT < WALLABS && runres(r).hump_q == hqL && runres(r).trough_q == tqL;
    frep('  RUN %s: hump here %+.6f vs L38C %+.6f (|d| %.2e) | q %d vs %d | trough |d| %.2e | ratio here %.6f vs %.6f (|d| %.2e) | wall %.1e ABS (2 x the half-ulp of the report''s %%.6f) : %d\n', ...
         lab, runres(r).hump, hL, dH, runres(r).hump_q, hqL, dT, runres(r).ratio, rL, dR, WALLABS, okr);
    cr1 = cr1 && okr;
end
frep('   C-R1 : %d  (FAIL => STOP: the probe is not measuring L38C''s object)\n\n', cr1);
if ~cr1, allctrl = false; failNote = [failNote 'C-R1; ']; end

% ================================================================= C-R2 BOTH RULES
iA = 1; iB = 2; iC = 3; iD = 4;
[clsOld, condOld] = h4_classify(runres(iA), runres(iB), runres(iC), runres(iD), TOL, false);
[clsNew, condNew] = h4_classify(runres(iA), runres(iB), runres(iC), runres(iD), TOL, true);
frep('--- C-R2 BOTH RULES, ONE SET OF NUMBERS ---\n');
frep('  CURRENT rule (as shipped at §1.-333, hyb_monetary_irf.m):\n');
h4_print_conds(frep, condOld);
frep('  => CURRENT classification: %s\n\n', clsOld);
frep('  AMENDED rule (TERMINAL-1'' amplitude arm + PHASE-2'' hump floor, floor = FX_PHASE_TOL = %.6g READ):\n', TOL);
h4_print_conds(frep, condNew);
frep('  => AMENDED classification: %s\n\n', clsNew);

% ================================================================= C-R4 THREE VERDICTS
frep('--- C-R4 (the amended rule can still return ALL THREE verdicts: synthetics) ---\n');
mk = @(T,h,hq,tr,trq) struct('label','S','T',T,'hump',h,'hump_q',hq,'trough',tr,'trough_q',trq, ...
                             'ratio', max(h,0)/max(abs(tr),eps), 'ok', true);
% (a) must be TERMINAL-ARTEFACT: humps at the last column, D's ratio collapses, trough steady
sA = mk(200, 0.030, 200, -0.100, 8); sB = mk(300, 0.0015, 300, -0.100, 8);
sC = mk(400, 0.0008, 400, -0.100, 8); sD = mk(200, 0.003, 200, -0.100, 8);
[cA, ~] = h4_classify(sA, sB, sC, sD, TOL, true);
% (b) must be PHASE-PROPERTY: interior stable hump ABOVE the floor, ratios stable and material
pA = mk(200, 0.050, 60, -0.100, 8); pB = mk(300, 0.050, 61, -0.100, 8);
pC = mk(400, 0.0505, 59, -0.100, 8); pD = mk(200, 0.050, 60, -0.100, 8);
[cB, ~] = h4_classify(pA, pB, pC, pD, TOL, true);
% (c) must be UNDECIDED: interior humps ABOVE the floor but unstable ratios
uA = mk(200, 0.050, 60, -0.100, 8); uB = mk(300, 0.020, 120, -0.100, 8);
uC = mk(400, 0.090, 30, -0.100, 8); uD = mk(200, 0.048, 60, -0.100, 8);
[cC_, ~] = h4_classify(uA, uB, uC, uD, TOL, true);
% ⭐ RUN-3 AMENDMENT (verifier read (b), 2026-09-06): synthetics (a)-(c) classify IDENTICALLY
% under both rules, so they prove REACHABILITY (the amended rule can still return all three)
% and NOT DISCRIMINATION (that either new clause ever changes an answer). The verifier named
% the missing case exactly: an interior STABLE hump BELOW the floor, which the CURRENT rule
% calls PHASE-PROPERTY and the amended rule must call UNDECIDED. Added as (d), and every
% synthetic is now classified under BOTH rules with both verdicts printed.
dA = mk(200, 0.0010, 60, -0.100, 8); dB = mk(300, 0.0010, 61, -0.100, 8);
dC = mk(400, 0.00105, 59, -0.100, 8); dD = mk(200, 0.0010, 60, -0.100, 8);
[cD_old, ~] = h4_classify(dA, dB, dC, dD, TOL, false);
[cD_new, ~] = h4_classify(dA, dB, dC, dD, TOL, true);
[cA_old, ~] = h4_classify(sA, sB, sC, sD, TOL, false);
[cB_old, ~] = h4_classify(pA, pB, pC, pD, TOL, false);
[cC_old, ~] = h4_classify(uA, uB, uC, uD, TOL, false);
cr4 = strcmp(cA,'TERMINAL-ARTEFACT') && strcmp(cB,'PHASE-PROPERTY') && strcmp(cC_,'UNDECIDED') ...
      && strcmp(cD_old,'PHASE-PROPERTY') && strcmp(cD_new,'UNDECIDED');
frep('                                                     CURRENT rule      AMENDED rule\n');
frep('  (a) last-column humps + collapsing D             -> %-17s %-17s (expect amended TERMINAL-ARTEFACT)\n', cA_old, cA);
frep('  (b) interior stable hump ABOVE the floor         -> %-17s %-17s (expect amended PHASE-PROPERTY)\n', cB_old, cB);
frep('  (c) interior humps, unstable ratios              -> %-17s %-17s (expect amended UNDECIDED)\n', cC_old, cC_);
frep('  (d) interior STABLE hump BELOW the floor  ⭐      -> %-17s %-17s (expect PHASE-PROPERTY -> UNDECIDED)\n', cD_old, cD_new);
frep('   (a)-(c) classify the SAME under both rules: they prove REACHABILITY, not DISCRIMINATION.\n');
frep('   (d) is the DECISIVE case: PHASE-2''''s new floor changes the verdict. Without it C-R4 would\n');
frep('   show only that the amended rule can still say three things, never that either new clause\n');
frep('   ever does any work. [verifier read (b), 2026-09-06]\n');
frep('   C-R4 : %d  (a rule that always returns one verdict is not a rule; a clause that never\n', cr4);
frep('   changes an answer is not a clause)\n\n');
if ~cr4, allctrl = false; failNote = [failNote 'C-R4; ']; end

% ================================================================= C-R5 FLOOR SENSITIVITY
frep('--- C-R5 (the floor''s sensitivity, DISCLOSED not tuned; the probe never SELECTS a tol) ---\n');
for tfac = [0.5 1.0 2.0]
    [cX, ~] = h4_classify(runres(iA), runres(iB), runres(iC), runres(iD), TOL*tfac, true);
    frep('  tol = %.6g (%.1f x the ported value) -> AMENDED classification %s\n', TOL*tfac, tfac, cX);
end
frep('\n');

% ================================================================= P4/P5 the new rungs
frep('--- THE NEW RUNGS (P4, P5) ---\n');
frep('  P4: hump(E,T=600) %+.6e vs hump(C,T=400) %+.6e -- still decaying : %d ; ratio(E) %.6f < ratio(C) %.6f : %d\n', ...
     runres(5).hump, runres(3).hump, runres(5).hump < runres(3).hump, runres(5).ratio, runres(3).ratio, runres(5).ratio < runres(3).ratio);
frep('  P5: run F (T=250) hump_q %d (>= 248 : %d) ; ratio %.6f (>= tol %.6g : %d)\n\n', ...
     runres(6).hump_q, runres(6).hump_q >= 248, runres(6).ratio, TOL, runres(6).ratio >= TOL);

% ================================================================= RESTORE + C-R8/C-R9 END
bRestore = build_joint_mce(struct('fin', false)); %#ok<NASGU>
restoredMce = strcmp(fileread(mceFile), txtRefMce);
restoredHyb = isempty(txtRefHyb) || strcmp(fileread(hybFile), txtRefHyb);
[~, hS1] = system(sprintf('git -C %s hash-object dd_twin/model/consumption_joint.mod', repo));
srcShaExit = strtrim(hS1);
[~, st1] = system(sprintf('git -C %s status --porcelain', repo));
linesAfter = strsplit(st1, newline); linesAfter = linesAfter(~cellfun(@isempty, linesAfter));
scopeOK = strcmp(srcShaEntry, srcShaExit) && isequal(sort(reachable(linesBefore)), sort(reachable(linesAfter))) && ~isfile(doneGuard);
sha1 = {shaOf('dd_twin/aux/equivalence_pin.txt'), shaOf('dd_twin/parity/equivalence_legs.csv'), ...
        shaOf('dd_twin/parity/biphasic_legs.csv'), shaOf('dd_twin/aux/fx_phase_pin.txt'), ...
        shaOf('dd_twin/aux/fx_q1_pos_pin.txt')};
pinsOK = isequal(sha0, sha1);
[~, czTxt1] = system(sprintf('cd %s && python3 dd_twin/aux/check_equivalence.py 2>&1 | tail -1', repo));
frep('--- C-R8 SCOPE at END / C-R9 Check Z at END ---\n');
frep('  hash-object consumption_joint.mod = %s (== START: %d)\n', srcShaExit, strcmp(srcShaEntry, srcShaExit));
frep('  reachable-path status set-equal (START==END): %d\n', isequal(sort(reachable(linesBefore)), sort(reachable(linesAfter))));
frep('  consumption_joint_mce.mod restored to entry bytes: %d | consumption_joint_hyb.mod: %d\n', restoredMce, restoredHyb);
frep('  dd_twin/4c_H4.done ABSENT at END: %d\n', ~isfile(doneGuard));
frep('  Check Z: %s (START: %s)\n', strtrim(czTxt1), strtrim(czTxt0));
for k = 1:numel(sha1), frep('  %-24s %s (== START: %d)\n', shaNm{k}, sha1{k}, strcmp(sha0{k}, sha1{k})); end
frep('  C-R8 : %d | pins/legs unchanged : %d\n\n', scopeOK && restoredMce && restoredHyb, pinsOK);
if ~(scopeOK && restoredMce && restoredHyb && pinsOK), allctrl = false; failNote = [failNote 'C-R8; ']; end

if allctrl
    frep('H4: MEASURED -- CURRENT rule %s, AMENDED rule %s (floor FX_PHASE_TOL = %.6g READ from the pin); all controls PASS\n', ...
         clsOld, clsNew, TOL);
else
    frep('H4: FAIL -- %s\n', failNote);
end
fclose(fid);
fprintf('h4_terminal_rule_probe: report written to %s\n', report);

% ================================================================= LOCAL FUNCTIONS
% (the M6 lesson: a probe built from a template must CARRY the template's local functions)
function out = evalcSys(cmd)
[~, out] = system(cmd);
end

function [cls, cond] = h4_classify(rA, rB, rC, rD, tol, amended)
% §0's three-way rule. amended=false is the rule as shipped at §1.-333; amended=true adds
% TERMINAL-1's amplitude arm (a ratio below the pin's own tol is not a hump) and PHASE-2's
% hump floor (stability counts only above that tol). TERMINAL-2 and PHASE-1 are UNCHANGED.
lastcol = @(r) r.hump_q >= r.T - 2;
if amended
    t1parts = [lastcol(rA) || rA.ratio < tol, lastcol(rB) || rB.ratio < tol, lastcol(rC) || rC.ratio < tol];
else
    t1parts = [lastcol(rA), lastcol(rB), lastcol(rC)];
end
cond.T1 = all(t1parts); cond.T1parts = t1parts;
cond.T1txt = sprintf('[%d>=%d %d>=%d %d>=%d | ratios %.6f %.6f %.6f vs tol %.6g]', ...
    rA.hump_q, rA.T-2, rB.hump_q, rB.T-2, rC.hump_q, rC.T-2, rA.ratio, rB.ratio, rC.ratio, tol);
cond.T2 = (rD.ratio < 0.5*rA.ratio) && (abs(rD.trough - rA.trough) < 0.05*abs(rA.trough));
cond.T2txt = sprintf('[rD=%.6f 0.5*rA=%.6f | dtr=%.3e vs %.3e]', rD.ratio, 0.5*rA.ratio, ...
    abs(rD.trough - rA.trough), 0.05*abs(rA.trough));
hqs = [rA.hump_q, rB.hump_q, rC.hump_q];
cond.P1 = (max(hqs) - min(hqs) <= 2) && all(hqs < [rA.T, rB.T, rC.T] - 10);
cond.P1txt = sprintf('[hq %d %d %d, spread %d]', hqs(1), hqs(2), hqs(3), max(hqs)-min(hqs));
p2stable = abs(rC.ratio - rB.ratio) < 0.01;
if amended
    cond.P2 = p2stable && (min(rC.ratio, rB.ratio) >= tol);
else
    cond.P2 = p2stable;
end
cond.P2txt = sprintf('[|r(%d)-r(%d)|=%.6f | min ratio %.6f vs tol %.6g]', rC.T, rB.T, ...
    abs(rC.ratio - rB.ratio), min(rC.ratio, rB.ratio), tol);
if cond.T1 && cond.T2
    cls = 'TERMINAL-ARTEFACT';
elseif cond.P1 && cond.P2
    cls = 'PHASE-PROPERTY';
else
    cls = 'UNDECIDED';
end
end

function h4_print_conds(frep, c)
frep('     TERMINAL-1 : %-5s %s\n', string(c.T1), c.T1txt);
frep('     TERMINAL-2 : %-5s %s\n', string(c.T2), c.T2txt);
frep('     PHASE-1    : %-5s %s\n', string(c.P1), c.P1txt);
frep('     PHASE-2    : %-5s %s\n', string(c.P2), c.P2txt);
end
