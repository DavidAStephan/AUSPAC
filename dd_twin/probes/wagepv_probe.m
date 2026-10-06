% wagepv_probe -- ladder row 4b-M6 (research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_4B_M6_PV_U_MCE.md).
% Instrument stage: exercises the wage curve's forward slack PV under the twin's MCE/PF mode --
% build_joint_mce's opts.wagepv rewrite (AU_PVU_ANCH/AU_PVU_MCE), production's REGIME=1
% pv_u_gap_mce analogue (au_pac.mod:2693-2704). Default OFF (WAGEPV_DEFAULT = false); this probe
% runs the flag-ON path's controls THE BATTERY CANNOT (a battery never sets DD_TWIN_WAGEPV=1),
% so it substitutes for a first battery exactly as hybrid_exhibit_probe.m did for row 4c-H1.
%
% TEMPLATE: dd_twin/probes/hybrid_exhibit_probe.m (the C6-class self-test-first idiom, the
% B7-style restore-on-exit idiom, the byte-diff counter) + dd_twin/model/pf_exhibit_setup.m
% (backward compile -> twin_baseline -> Binit/Xall -> MCE compile -> pf_map_twin -> PESTAR --
% the ORDER whose violation cost row 4c-H3 two aborted batteries, L38A/L38B: the MCE model must
% be compiled AFTER twin_baseline, and Binit/Xall must be built over the BACKWARD model's names).
%
% ⚠ ENV-VAR PLUMBING (brief point 6). build_joint_mce.m reads DD_TWIN_WAGEPV itself
% (`opts.wagepv = WAGEPV_DEFAULT || strcmp(getenv('DD_TWIN_WAGEPV'),'1')`) whenever the caller
% does not pass opts.wagepv explicitly -- and pf_exhibit_setup.m:60's bare `build_joint_mce()`
% is exactly such a caller, so `run_pf_battery.m`'s WHOLE PF battery (which calls
% pf_phase2_probe -> pf_exhibit_setup -> build_joint_mce()) inherits the OS-level environment
% variable with NO code change. `run_step.sh` therefore does not need editing to "export" it:
% the export happens at the SHELL LAUNCH LINE, e.g.
%   DD_TWIN_WAGEPV=1 zsh dd_twin/run_step.sh L39A
% This probe sets/clears the same variable with MATLAB's own setenv/unsetenv so the ON and OFF
% paths are both exercised inside one session, without touching the committed default.
%
% ⚠ PRINTED ONLY. This probe must not create, read-to-gate, append to or rewrite any pin file.
% It writes only its own report and the two generated .mod files build_joint_mce.m already
% owns (consumption_joint_mce.mod, consumption_joint_hyb.mod), and restores both to their
% committed-default (flag-OFF) state on exit.
%
% CWD = dd_twin/model/, called BY NAME. MATLAB may segfault at teardown after PF runs (§1.-66)
% -- judge by the report token, never the exit code.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'wagepv_probe: CWD must be dd_twin/model');
root   = fileparts(pwd);                                  % dd_twin/
repo   = fileparts(root);                                 % repo root
report = fullfile(root, 'probes', 'wagepv_probe_report.txt');
fid    = fopen(report, 'w');
frep   = @(varargin) fprintf(fid, varargin{:});
frep('dd-twin WAGEPV PROBE -- ladder row 4b-M6 (instrument stage, tag L39A-pre; no battery\n');
frep('owed by this probe). Rule: STAGE_SPEC_4B_M6_PV_U_MCE.md.\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

kill = ''; allctrl = true;
global M_ options_

mceFile = fullfile(root, 'model', 'consumption_joint_mce.mod');
hybFile = fullfile(root, 'model', 'consumption_joint_hyb.mod');
srcFile = fullfile(root, 'model', 'consumption_joint.mod');

% ---- entry snapshot ----------------------------------------------------------------------
unsetenv('DD_TWIN_WAGEPV');
txtEntry = fileread(mceFile);                              % the committed default (OFF), as-is
txtHybEntry = ''; if isfile(hybFile), txtHybEntry = fileread(hybFile); end
[~, gitBeforeRaw] = system(sprintf('cd %s && git status --porcelain -- dd_twin/model', repo));

% ============================================================= C-BI: BOTH HASH BRANCHES
unsetenv('DD_TWIN_WAGEPV');
infoOff = build_joint_mce();
txtOff  = fileread(mceFile);
[~, offShaRaw] = system(sprintf('git hash-object %s', mceFile));
offSha = strtrim(offShaRaw);
cbi_off = strcmp(txtOff, txtEntry);
setenv('DD_TWIN_WAGEPV', '1');
infoOn = build_joint_mce();
[~, onShaRaw] = system(sprintf('git hash-object %s', mceFile));
onSha = strtrim(onShaRaw);
cbi_on_differs = ~strcmp(onSha, offSha);
frep('C-BI (both hash branches, the C6-class self-test this row is owed):\n');
frep('   flag-OFF hash : %s (matches entry copy on disk : %s)\n', offSha, string(cbi_off));
frep('   flag-ON  hash : %s (differs from flag-OFF : %s)\n', onSha, string(cbi_on_differs));
frep('   SEEN TO FAIL: the same line re-run on a SECOND flag-OFF build, which must print the\n');
frep('   SAME hash as the first (a control that only ever differs proves nothing either).\n');
unsetenv('DD_TWIN_WAGEPV');
build_joint_mce();
[~, offSha2Raw] = system(sprintf('git hash-object %s', mceFile));
offSha2 = strtrim(offSha2Raw);
cbi_off_repeats = strcmp(offSha, offSha2);
frep('   flag-OFF hash (second build) : %s (== first flag-OFF hash : %s)\n', offSha2, string(cbi_off_repeats));
cbi = cbi_off && cbi_on_differs && cbi_off_repeats && infoOn.wagepv.on && ~infoOff.wagepv.on;
frep('   infoOff.wagepv.on = %d | infoOn.wagepv.on = %d\n', infoOff.wagepv.on, infoOn.wagepv.on);
frep('   C-BI : %s\n\n', string(cbi));
if ~cbi && isempty(kill), kill = 'C-BI'; allctrl = false; end

% ============================================================= C-EQ
setenv('DD_TWIN_WAGEPV', '1');
infoOn = build_joint_mce();
txtOn  = fileread(mceFile);
eq1 = ~isempty(regexp(txtOn, 'AU_PVU_ANCH\s*=\s*[0-9.]+\*AU_PVU_ANCH\(-1\)\s*\+\s*\(1-[0-9.]+\)\*\(AU_U_GAP/100\)', 'once'));
eq2 = ~isempty(regexp(txtOn, 'AU_PVU_MCE\s*=\s*\(1-[0-9.]+\)\*\(\(AU_U_GAP/100\)\s*-\s*AU_PVU_ANCH\)\s*\+\s*[0-9.]+\*AU_PVU_MCE\(\+1\)', 'once'));
hostOffLine = regexp(txtOff, '^\s*diff\(log\(AU_W\)\)[^\n]*$', 'match', 'once', 'lineanchors');
hostOnLine  = regexp(txtOn,  '^\s*diff\(log\(AU_W\)\)[^\n]*$', 'match', 'once', 'lineanchors');
oneTokenSwap = strcmp(strrep(hostOffLine, 'AU_PV_U/100', 'AU_PVU_MCE/100'), hostOnLine);
pvLawLine = regexp(txtOn, '^\s*AU_PV_U\s*=[^\n]*$', 'match', 'once', 'lineanchors');
pvLawUnread = ~isempty(pvLawLine) && ~contains(hostOnLine, 'AU_PV_U/100') && contains(hostOnLine, 'AU_PVU_MCE/100');
frep('C-EQ (the two new equations + the rewritten host line, VERBATIM from the ON-path .mod):\n');
frep('   AU_PVU_ANCH equation carries (AU_U_GAP/100) : %s\n', string(eq1));
frep('   AU_PVU_MCE  equation carries (AU_U_GAP/100) : %s\n', string(eq2));
frep('   host line ON  : %s\n', strtrim(hostOnLine));
frep('   host line OFF, AU_PV_U/100->AU_PVU_MCE/100, == host line ON (au_w_kappa, /100 byte-\n');
frep('   identical) : %s\n', string(oneTokenSwap));
frep('   AU_PV_U''s own 13-term law still present in the .mod, unread by AU_W : %s\n', string(pvLawUnread));
frep('   SEEN TO FAIL: strip the /100 from either new equation and re-run the regexp above.\n');
ceq = eq1 && eq2 && oneTokenSwap && pvLawUnread;
frep('   C-EQ : %s\n\n', string(ceq));
if ~ceq && isempty(kill), kill = 'C-EQ'; allctrl = false; end

% ============================================================= C-LIT
pj = jsondecode(fileread(fullfile(repo, 'dd_twin', 'ported', 'model_object.json')));
betaWJson = pj.param(find(strcmp({pj.param.name}, 'beta_w'), 1)).value;
auTxt = fileread(fullfile(repo, 'archive', 'au_pac.mod'));
tkRho = regexp(auTxt, 'rho_pv_anchor\s*=\s*([0-9.]+)\s*;', 'tokens', 'once');
rhoRegex = str2double(tkRho{1});
clit = abs(infoOn.wagepv.bw - betaWJson) < 1e-15 && abs(infoOn.wagepv.rho - rhoRegex) < 1e-15;
frep('C-LIT (the two literals, READ never typed):\n');
frep('   beta_w:        info.wagepv.bw  = %.16g | model_object.json      = %.16g | |diff| = %.3e\n', ...
     infoOn.wagepv.bw, betaWJson, abs(infoOn.wagepv.bw - betaWJson));
frep('   rho_pv_anchor: info.wagepv.rho = %.16g | au_pac.mod:1938 regexp = %.16g | |diff| = %.3e\n', ...
     infoOn.wagepv.rho, rhoRegex, abs(infoOn.wagepv.rho - rhoRegex));
frep('   SEEN TO FAIL: compare against 0.97 instead of the read value.\n');
frep('   C-LIT : %s\n\n', string(clit));
if ~clit && isempty(kill), kill = 'C-LIT'; allctrl = false; end

% ============================================== the backward side + baseline, ONCE ==========
% ⚠ ORDER (the 4c-H3 lesson): the backward model compiles FIRST, twin_baseline/Binit/Xall are
% built over ITS names, and only THEN is any MCE variant compiled.
unsetenv('DD_TWIN_WAGEPV');
build_joint_mce();     % OFF back on disk before the backward compile (tidiness; unread by it)
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
Tmax = 400;                                          % the "2T" rung of C-T2T (T=200 vs 2T=400)
[init, innov0, exon, last, bdesc] = twin_baseline(Tmax);
enames = M_.endo_names; xnames = M_.exo_names;
ishk = find(strcmp(exon, 'res_AU_I_GAP'));
pintxt = fileread(fullfile(repo, 'dd_twin', 'ported', 'CURRENT_IRF_PINS.txt'));
tk = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
shock = str2double(tk{1});
frep('BASELINE, READ from twin_baseline: res_carry=''%s'', res_window=%d, res_decay=%.3g, trend %s\n', ...
     bdesc.res_carry, bdesc.res_window, bdesc.res_decay, string(bdesc.trend));
frep('shock: +%.4f %%/q on res_AU_I_GAP at Q1 (pin convention, READ)\n\n', shock);
mlB = M_.maximum_lag;
Binit = zeros(numel(enames), mlB);
for i = 1:numel(enames), Binit(i,:) = init{enames{i}}(last-mlB+1:last).data; end
Xall  = zeros(Tmax, numel(xnames));
for j = 1:numel(xnames), Xall(:,j) = innov0{xnames{j}}.data; end

% ============================================================= the OFF-path map (BEFORE)
dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
aOff = pf_map_twin(enames, xnames, init, last, Binit, Xall, ishk, shock);
mceOnlyBefore = sort(aOff.mceOnlyNonPE);

% ============================================================= the ON-path map (AFTER)
setenv('DD_TWIN_WAGEPV', '1');
infoOn2 = build_joint_mce();
dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
enamesOn = M_.endo_names;
aOn = pf_map_twin(enames, xnames, init, last, Binit, Xall, ishk, shock);
mlP = aOn.mlP;
mceOnlyAfter = sort(aOn.mceOnlyNonPE);
expected = sort([mceOnlyBefore; {'AU_PVU_ANCH'; 'AU_PVU_MCE'}]);
cmo = isequal(mceOnlyAfter, expected);
% ------------------------------------------------------ C-IPE numbers, captured HERE (ON-path
% M_ is current; C-HYB below recompiles M_ to the hybrid model and would otherwise stale this)
ipeOnCount = numel(find(startsWith(enamesOn, 'PE_MCE_')));
nHostsOn = infoOn2.n_hosts;

% ============================================== PESTAR at the LONGER rung (Tmax=400), HELD
% FIXED for both T=200 and T=400 solves (pf_exhibit_setup's own doctrine) =====================
[ooSeedMax, dSeedMax] = pf_solve_ramp(Tmax, aOn, struct('tolmode','relative','auxinit',true));
assert(dSeedMax.ok, 'wagepv_probe: the Tmax ramp seed did not converge');
pstarOpt = struct('tolmode','relative','auxinit',true, 'guess', ooSeedMax.endo_simul);
[oo400_0, d400_0, fpPS] = pf_solve_fp(Tmax, aOn, pstarOpt, infoOn2, 1e-4, 40);
assert(d400_0.ok, 'wagepv_probe: the terminal-condition fixed point did not converge');
PESTAR = d400_0.termPE;
fullb  = struct('tolmode','relative','auxinit',true,'termPE',PESTAR);

% ---- no-shock + shocked at Tmax=400 (reuse oo400_0 as the no-shock leg) --------------------
b1_400 = fullb; b1_400.shock = true; b1_400.guess = oo400_0.endo_simul;
[oo400_1, d400_1] = pf_solve_twin(Tmax, aOn, b1_400);

% ---- no-shock + shocked at T=200 (a separate ramp seed; PESTAR held FIXED from Tmax) --------
T200 = 200;
[ooSeed200, dSeed200] = pf_solve_ramp(T200, aOn, struct('tolmode','relative','auxinit',true));
assert(dSeed200.ok, 'wagepv_probe: the T=200 ramp seed did not converge');
b0_200 = fullb; b0_200.guess = ooSeed200.endo_simul;
[oo200_0, d200_0] = pf_solve_twin(T200, aOn, b0_200);
b1_200 = fullb; b1_200.shock = true; if d200_0.ok, b1_200.guess = oo200_0.endo_simul; end
[oo200_1, d200_1] = pf_solve_twin(T200, aOn, b1_200);

okAll = d400_0.ok && d400_1.ok && d200_0.ok && d200_1.ok && ...
        d400_0.relres < 1e-10 && d400_1.relres < 1e-10 && d200_0.relres < 1e-10 && d200_1.relres < 1e-10;
frep('SOLVES (ON path, correctness legs, not parity): T=400 no-shock relres %.3e (%s) | shocked\n', ...
     d400_0.relres, string(d400_0.ok));
frep('  relres %.3e (%s) | T=200 no-shock relres %.3e (%s) | shocked relres %.3e (%s) -- all < 1e-10 : %s\n\n', ...
     d400_1.relres, string(d400_1.ok), d200_0.relres, string(d200_0.ok), d200_1.relres, string(d200_1.ok), string(okAll));
if ~okAll && isempty(kill), kill = 'PF-SOLVE'; allctrl = false; end

% ============================================================= C-INIT / C-TERM
% Read from the FINAL returned oo of pf_solve_fp (oo400_0), not from the loop that wrote it.
iA = find(strcmp(enamesOn, 'AU_PVU_ANCH'), 1);
iU = find(strcmp(enamesOn, 'AU_U_GAP'), 1);
iM = find(strcmp(enamesOn, 'AU_PVU_MCE'), 1);
launchU = oo400_0.endo_simul(iU, mlP);
initDev = max(abs(oo400_0.endo_simul(iA, 1:mlP) - oo400_0.endo_simul(iU, 1:mlP)/100));
cinit = initDev < 1e-15;
frep('C-INIT: AU_PVU_ANCH(1:mlP) == AU_U_GAP(1:mlP)/100 to 1e-15 : max|dev| = %.3e (%s)\n', initDev, string(cinit));
frep('   AU_U_GAP(launch) = %.6f (the magnitude that was at risk, §0)\n', launchU);
frep('   SEEN TO FAIL: comment out edit A and re-print this deviation.\n');
frep('   C-INIT : %s\n\n', string(cinit));
if ~cinit && isempty(kill), kill = 'C-INIT'; allctrl = false; end

termMCE = abs(oo400_0.endo_simul(iM, end));
termDev = abs(oo400_0.endo_simul(iU, end)/100 - oo400_0.endo_simul(iA, end));
mceExactZero = (oo400_0.endo_simul(iM, end) == 0);
cterm = mceExactZero && (termMCE < 1e-4) && (termDev < 1e-4);
frep('C-TERM: AU_PVU_MCE(end) == 0 exactly : %s | |AU_PVU_MCE| at T = %.3e (< 1e-4 : %s)\n', ...
     string(mceExactZero), termMCE, string(termMCE < 1e-4));
frep('   |AU_U_GAP/100 - AU_PVU_ANCH| at T = %.3e (< 1e-4 : %s)\n', termDev, string(termDev < 1e-4));
frep('   SEEN TO FAIL: set the terminal to 1 and watch the second assert fire.\n');
frep('   C-TERM : %s\n\n', string(cterm));
if ~cterm && isempty(kill), kill = 'C-TERM'; allctrl = false; end

% ============================================================= C-T2T (beta_w truncation)
irf200 = local_eight_legs(enamesOn, oo200_0, oo200_1, mlP, T200);
irf400 = local_eight_legs(enamesOn, oo400_0, oo400_1, mlP, T200);   % SAME Q1-60 window
fields = fieldnames(irf200);
maxrel = 0; worstfield = '';
for fi = 1:numel(fields)
    v200 = irf200.(fields{fi})(1:60);
    v400 = irf400.(fields{fi})(1:60);
    rel = abs(v200 - v400) ./ max(abs(v400), 1e-8);
    [m, ~] = max(rel);
    if m > maxrel, maxrel = m; worstfield = fields{fi}; end
end
ct2t = maxrel < 1e-3;
frep('C-T2T (the beta_w = 0.98 truncation control): T=200 vs T=400, Q1-60 window, all eight legs\n');
frep('   worst relative difference = %.3e on leg ''%s'' (wall 1e-3) : %s\n', maxrel, worstfield, string(ct2t));
frep('   rationale: 0.98^199 ~ 1.8%% of a terminal error survives to Q1, far slower than the\n');
frep('   hosts'' (1-ec)*beta in [0.46, 0.90]. SEEN TO FAIL: run the comparison at T = 60.\n');
frep('   C-T2T : %s\n\n', string(ct2t));
if ~ct2t && isempty(kill), kill = 'C-T2T'; allctrl = false; end

% ============================================================= C-MO
frep('C-MO (a.mceOnlyNonPE, printed IN FULL before and after -- the WHOLE set, not just the two\n');
frep('   new names):\n');
frep('   BEFORE (%d): %s\n', numel(mceOnlyBefore), strjoin(mceOnlyBefore', ', '));
frep('   AFTER  (%d): %s\n', numel(mceOnlyAfter), strjoin(mceOnlyAfter', ', '));
frep('   AFTER == BEFORE union {AU_PVU_ANCH, AU_PVU_MCE} : %s\n', string(cmo));
frep('   every AFTER member has an explicit initial condition or no lag : the two new members do\n');
frep('   (pf_solve_twin edits A/B, C-INIT/C-TERM above); every other AFTER member is already in\n');
frep('   BEFORE and this stage does not touch it.\n');
frep('   SEEN TO FAIL: rename one new variable and re-run this comparison.\n');
frep('   C-MO : %s\n\n', string(cmo));
if ~cmo && isempty(kill), kill = 'C-MO'; allctrl = false; end

% ============================================================= C-NZ
sdMCE = std(oo400_0.endo_simul(iM, mlP+1:mlP+Tmax));
sdUG  = std(oo400_0.endo_simul(iU, mlP+1:mlP+Tmax)/100);
iPVUold = find(strcmp(enamesOn, 'AU_PV_U'), 1);
sdPVU = NaN; if ~isempty(iPVUold), sdPVU = std(oo400_0.endo_simul(iPVUold, mlP+1:mlP+Tmax)); end
cnz = (sdMCE > 1e-10) && (sdMCE < 1);
frep('C-NZ (dead-channel guard, Check J''s class): sd(AU_PVU_MCE) = %.3e over the whole solved\n', sdMCE);
frep('   window (> 1e-10 and < 1 : %s), beside sd(AU_U_GAP)/100 = %.3e and sd(AU_PV_U) = %.3e\n', ...
     string(cnz), sdUG, sdPVU);
frep('   SEEN TO FAIL: zero the (1-beta_w) weight.\n');
frep('   C-NZ : %s\n\n', string(cnz));
if ~cnz && isempty(kill), kill = 'C-NZ'; allctrl = false; end

% ============================================================= C-HYB
% ⚠ M_ is recompiled to the HYBRID model below -- every ON-path 'consumption_joint_mce' number
% needed later (C-IPE, C-MF's WAGEPV-off restore check) is already captured above.
setenv('DD_TWIN_WAGEPV', '1');
bHyb = build_joint_mce(struct('mode','hybrid','fin',true));
txtHybOn = fileread(hybFile);
chyb_bytes = isempty(txtHybEntry) || strcmp(txtHybOn, txtHybEntry);
nPvuMceHyb = numel(regexp(txtHybOn, 'AU_PVU_MCE', 'match'));
dynare('consumption_joint_hyb', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
aHyb = pf_map_twin(enames, xnames, init, last, Binit, Xall, ishk, shock);
chyb_ipe_empty = isempty(aHyb.ipe);
chyb_pemce_zero = isempty(find(startsWith(M_.endo_names, 'PE_MCE_'), 1));
chyb = chyb_bytes && (nPvuMceHyb == 0) && chyb_ipe_empty && chyb_pemce_zero && ~bHyb.wagepv.on;
frep('C-HYB (opts.wagepv = opts.wagepv && pac_on -- the hybrid skips this rewrite too, §0):\n');
frep('   consumption_joint_hyb.mod byte-identical to the pre-stage file : %s (%s if no pre-stage\n', ...
     string(chyb_bytes), tern_local(isempty(txtHybEntry), 'VACUOUSLY TRUE', 'measured'));
frep('   copy existed at entry) | grep -c AU_PVU_MCE in the hyb file = %d (want 0)\n', nPvuMceHyb);
frep('   a.ipe EMPTY (hybrid mode) : %s | PE_MCE_* count = 0 : %s | bHyb.wagepv.on : %d (want 0)\n', ...
     string(chyb_ipe_empty), string(chyb_pemce_zero), bHyb.wagepv.on);
frep('   SEEN TO FAIL: drop the && pac_on from edit 2.\n');
frep('   C-HYB : %s\n\n', string(chyb));
if ~chyb && isempty(kill), kill = 'C-HYB'; allctrl = false; end

% ============================================================= C-IPE
cipe = (ipeOnCount == nHostsOn);
frep('C-IPE (pf_termpe.m''s new assert, numel(ipe) == binfo.n_hosts): %d == %d : %s\n', ...
     ipeOnCount, nHostsOn, string(cipe));
frep('   a control against a FUTURE PE_MCE_-prefixed addition getting a silent zero terminal it\n');
frep('   was never classified for; AU_PVU_ANCH/AU_PVU_MCE deliberately do NOT carry the prefix.\n');
frep('   SEEN TO FAIL: temporarily prefix one new variable with PE_MCE_.\n');
frep('   C-IPE : %s\n\n', string(cipe));
if ~cipe && isempty(kill), kill = 'C-IPE'; allctrl = false; end

% ============================================================= RESTORE + C-MF
unsetenv('DD_TWIN_WAGEPV');
bRestore = build_joint_mce();
cRestoreMce = strcmp(fileread(mceFile), txtEntry);
[cmfStatus, cmfOut] = system(sprintf('cd %s && python3 dd_twin/aux/check_mce_form.py', repo));
cmf_pass = (cmfStatus == 0) && contains(cmfOut, 'CHECK MF (MCE form): PASS');
cmf_wagepv_field = contains(cmfOut, 'WAGEPV');
cmf = cmf_pass && cmf_wagepv_field;
frep('RESTORE: consumption_joint_mce.mod byte-identical to the entry copy (flag-OFF) : %s\n', string(cRestoreMce));
frep('C-MF (Check MF unaffected; the new field is additive, never FORM):\n');
frep('   check_mce_form.py exit %d, PASS token present : %s | sidecar prints a WAGEPV field : %s\n', ...
     cmfStatus, string(cmf_pass), string(cmf_wagepv_field));
frep('   SEEN TO FAIL: move the tag into FORM and watch S2 FAIL.\n');
frep('   C-MF : %s\n\n', string(cmf));
if ~cmf && isempty(kill), kill = 'C-MF'; allctrl = false; end
if ~cRestoreMce && isempty(kill), kill = 'RESTORE'; allctrl = false; end

% ============================================================= scope disclosure (informational)
[~, gitAfterRaw] = system(sprintf('cd %s && git status --porcelain -- dd_twin/model', repo));
frep('SCOPE (disclosed, not gated -- dd_twin/model git status): entry [%s] exit [%s]\n\n', ...
     strrep(strtrim(gitBeforeRaw), newline, ' | '), strrep(strtrim(gitAfterRaw), newline, ' | '));

% ---------------------------------------------------------------------- verdict
if isempty(kill) && allctrl
    frep('WAGEPV PROBE: PASS -- all controls C-BI, C-EQ, C-LIT, C-INIT, C-TERM, C-T2T, C-MO,\n');
    frep('  C-NZ, C-HYB, C-IPE, C-MF hold; the committed default is restored to flag-OFF.\n');
else
    frep('WAGEPV PROBE: FAIL at %s -- clause 4 STOP per the stage spec. The committed default is\n', kill);
    frep('  restored regardless (idempotent build_joint_mce() with the env var cleared).\n');
end
fclose(fid);
fprintf('wagepv_probe: report written to %s\n', report);
type(report);

function irf = local_eight_legs(names, oo0, oo1, mlP, T)
gv = @(nm, oo) oo.endo_simul(find(strcmp(names, nm), 1), mlP+(1:T))';
lg = @(nm) 100*(log(gv(nm, oo1)) - log(gv(nm, oo0)));
dg = @(nm) gv(nm, oo1) - gv(nm, oo0);
irf = struct();
irf.C   = lg('AU_HH_COR');
ibs1 = gv('AU_IB_M', oo1) + gv('AU_IB_NM', oo1);
ibs0 = gv('AU_IB_M', oo0) + gv('AU_IB_NM', oo0);
irf.IB  = 100*(log(ibs1) - log(ibs0));
irf.IH  = lg('AU_IH');
lvlP    = lg('AU_PQ');
irf.PI  = [lvlP(1); diff(lvlP)];
irf.U   = dg('AU_U_GAP');
irf.I10 = dg('AU_I10Y_GAP');
irf.S   = dg('AU_S_GAP');
irf.Y   = lg('AU_YER');
end

function s = tern_local(cond, a, b)
if cond, s = a; else, s = b; end
end
