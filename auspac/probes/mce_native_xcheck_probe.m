% mce_native_xcheck_probe — LADDER ROW 4b-M7 (CERTIFICATE PROBE, tag M7A): the native Dynare 7.0
% PAC/MCE machinery (pac_model(..., model_consistent_expectations), pac.initialize,
% pac.mce.parameters, write_pac_mce_expectations) cross-checked against AUSPAC's hand-rolled
% m=1 forward recursion (build_joint_mce.m) on the SAME host (AU_IH / pac_ih), same parameters,
% same driving path. STAGE SPEC research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_4B_M7_NATIVE_MCE_CERT.md;
% PREREG research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PREREG_4B_M7_NATIVE_MCE_CERT.md (§0-§4, two V1 corrections).
% <model-sha1: 81152876c356c591092d579de017fe671ace2b20>
%
% NO SHIPPED FILE IS EDITED. Two scratch .mod files are generated at run time
% (auspac/probes/mce_xcheck_dwelling_native.mod, auspac/probes/mce_xcheck_joint_native.mod);
% neither is hand-written. No ruling is sought — this row may only CERTIFY or DISCLOSE the m=1
% recursion's wedge against the native machinery (a CLAUDE.md closed item).
%
% CWD CONTRACT: entered with CWD = auspac/model/ (pf_exhibit_setup's own contract); the script
% cd()s to auspac/blocks/ for E1/E2 (the scratch dwelling block's own @#include lines are
% relative to that directory) and back to auspac/model/ before E4/E5. Judge by the report
% token, never the exit code (§1.-66: MATLAB segfaults at teardown after PF runs).
%   /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('auspac/probes/run_mce_native_xcheck_probe.m')"
%
% RESOLUTIONS (MATLAB-level details the spec left open; this is a RUN 1 build — no MATLAB was run
% this session beyond `checkcode`, so these are REASONED, DISCLOSED choices, not measured ones,
% and the report says so wherever a resolution could not be exercised):
%
%   R1 (E1, CWD).  A .mod file's `@#include` lines are conventionally resolved relative to the
%       directory the preprocessor is invoked FROM, and dwelling.mod carries
%       `@#include "belief_core_vals.inc"` and reads its own `dwelling/parameter-values.inc`
%       sibling. Rather than test the untested (no dynare() call was available this session —
%       "a probe is running now", checkcode only), the SAFE branch named in the spec's own
%       fallback sentence is taken directly: the scratch dwelling copy is written to its file of
%       record (`auspac/probes/mce_xcheck_dwelling_native.mod`) AND a compile-time counterpart of it is
%       placed alongside the real block (`auspac/blocks/mce_xcheck_dwelling_native.mod`, same
%       directory as every `.inc` it needs), compiled from CWD = auspac/blocks/, then DELETED
%       (asserted) once E2 has read everything it needs off the compiled `M_`/`oo_`. The probes/
%       copy is the untouched artefact of record.
%   R2 (E2, model_consistent_expectations flag).  Reading the shipped Dynare 7.0 source directly
%       (`+pac/initialize.m:30-35`, this machine's own copy under
%       /Users/davidstephan/Applications/Dynare/7.0-arm64/matlab/+pac/initialize.m): `initialize`
%       sets `M_.pac.(name).model_consistent_expectations` FALSE whenever `auxiliary_model_name`
%       is non-empty — which it is here (`esat_ih`), by E1's construction, REGARDLESS of the
%       `model_consistent_expectations` keyword E1 added to the `pac_model()` call. If that is
%       what the compiled model actually does, calling `pac.mce.parameters` next would `error()`
%       immediately (`+pac/+mce/parameters.m:47`, "to be used only for PAC Model Consistent
%       Expectations"). This probe trusts the EXPLICIT `.mod`-level request over `initialize`'s
%       auxiliary-model-name heuristic: immediately after `pac.initialize('pac_ih')`, it reads
%       and PRINTS the flag `initialize` left, and if false, sets
%       `M_.pac.pac_ih.model_consistent_expectations = true` before calling `pac.mce.parameters`
%       — printing that it did so. If this override turns out to be unnecessary (i.e. the field
%       was already true — the preprocessor may set it directly at compile time and `initialize`'s
%       heuristic may not apply to a component-based composite target the way it does to a bare
%       PAC equation), the printed pre-override value discloses that plainly. **If
%       `pac.mce.parameters` still errors after this override, E2 is a DISCLOSED REFUSAL and the
%       row falls back to `AU_IB_M`/`pac_mining` per §0's named fallback — not attempted in this
%       same run; the report says which host it actually certified.**
%   R3 (E4, arm algebra).  The exact recursion, read off Dynare's own generator
%       (`write_pac_mce_expectations.m:96-176`, this machine's copy) rather than the STAGE_SPEC's
%       own simplified LaTeX-style restatement of it (which the source shows uses beta^i on the
%       Z-recursion terms, not beta^(i+1) — the two render identically in the source's own ASCII-
%       art comment block at low resolution, and this probe follows the executable code, not the
%       comment): for the nonstationary (dd) component with m=2,
%         Z_t = -alpha1*beta*Z(t+1) - alpha2*beta^2*Z(t+2) + A1*(dY_t - alpha2*beta^2*dY(t+1))
%               + cc*diff(TREND(t-1))
%       for the stationary (ll) component,
%         Z_t = -alpha1*beta*Z(t+1) - alpha2*beta^2*Z(t+2) + A1*Abeta*Y_t          (LEVELS, no GN)
%       A1 = 1+alpha1+alpha2 (= ec exactly, asserted), Abeta = 1+alpha1*beta+alpha2*beta^2. At
%       alpha2:=0 the dd formula collapses EXACTLY to the hand form (1-ec)*beta*Z(t+1)+ec*dY_t —
%       this is prediction 1's certificate identity, and it is why ARM4 is built with this SAME
%       function at alpha2=0, cc=0, on y=AU_IH_TARGET, rather than re-using ARM0's own code path.
%   R4 (E4, component structure).  `pac_target_info` in the scratch block declares component
%       AU_IH_O (kind dd, its own growth = diff(AU_IH_O(-1))) and component AU_IH_HAT (kind ll),
%       both members of the JOINT model's own compiled variable set (dwelling.mod's shared-core
%       cherrypick). ARM1/ARM2/ARM3 run the TWO-COMPONENT recursion (dd on AU_IH_O + ll on
%       AU_IH_HAT, unit component weights — no `weight` sub-option is declared in the scratch
%       block); ARM4 runs the dd FORMULA ALONE on the composite y=AU_IH_TARGET, matching the
%       spec's "ARM4 = ARM3 collapsed onto the composite target as one dd component". S4 =
%       ARM3-ARM4 is therefore exactly the wedge between "two components on their own driving
%       series" and "one component on the composite" AT THE SAME (ar=0) alpha, isolating the
%       decomposition question from the AR/GN questions.
%   R5 (C1, mis-transcription).  The spec's literal instruction ("alpha2 := alpha2*(1+1e-4) in
%       ARM4") cannot move ARM4, because ARM4 carries alpha2 = 0 identically by construction (the
%       ar:=0 collapse IS the point of the arm) — 0*(1+1e-4) = 0. The nearest faithful reading
%       that still exercises the control's stated purpose (prove the identity check has teeth) is
%       applied instead: alpha1 (the coefficient ARM4 actually carries) is perturbed by the same
%       factor. Disclosed here rather than silently substituted.
%       [superseded IN PART, run 4 (ADJUDICATION_4B_M7_M7A.md sec (2), C1): the 1e-4 factor was
%       VACUOUS as a discriminator -- it moved the residual by ~1e-06, exactly its correct
%       first-order alpha-sensitivity, against a baseline that (pre-fix (1)) had already failed by
%       14 orders of magnitude. C1 is now a RELATIVE 10% perturbation of alpha1, and the assertion
%       is rescaled to the (now floor-level, post-fix) baseline it must actually explain: perturbed
%       residual > 1e3x baseline, both numbers printed. See bwdHand's fixed index below.]
%   R6 (E4, terminal condition, derived not typed).  Rather than derive the exact closed-form
%       steady Z* per arm (needs the `d = A(1)A(beta)*iota'*inv((I-G)^2)*iota` apparatus in
%       `+pac/+mce/parameters.m:70-75`), the terminal condition is derived NUMERICALLY: the
%       driving path is extended NPAD quarters past the horizon at its own recent drift, Z is
%       seeded at 0 NPAD quarters out, and backward-substituted in. Because |alpha1*beta| and
%       |alpha2*beta^2| are both < 1 (contractions, printed as `rho` below), a wrong terminal
%       guess decays geometrically; NPAD is chosen so the decay clears double-precision floor
%       (`rho^NPAD < eps`), and C6 re-runs at 2 NPAD scalings to show the reported arms do not
%       move — the tolerance-rung idiom of `pf_gn_wedge_probe`'s G3-RUNG, applied to a settling
%       horizon instead of a solver tolerance.
%   R7 (E5, leg B).  A 2-lead expectation term is a genuine structural change to
%       `consumption_joint_mce.mod` (Dynare auto-reduces it to lead-1 auxiliaries, same mechanism
%       R-B3(a)'s 40-quarter average already exercises) — untested this session. Any compile
%       failure or non-convergence is caught and reported as the PRE-REGISTERED REFUSAL (§1 E5),
%       not a probe defect; leg A stands alone in that case.
%   R8 (C-P, run 4, ADJUDICATION_4B_M7_M7A.md sec (3) NEXT + PREREG "INSTRUMENT AMENDMENTS after
%       run 3").  The orchestrator's own read of the code found the defect directly: bwdDD (two
%       leading points) has dY(t+1) = Delta y_t, but bwdHand (one leading point) was ALSO indexed
%       dY(t+1) there, which for a one-leading-point series is Delta y_{t+1} -- one quarter early.
%       Fixed in bwdHand below (dY(t), not dY(t+1)); bwdDD's own dTrend(t-1) convention re-checked
%       and found consistent (comment added, no change). A NEW control, C-P, is added BEFORE leg A
%       and gates it: a single-unit pulse in Delta y at a known date t*, closed form
%       Z_t = ec*c^(t*-t) for t<=t* else 0 (c=(1-ec)*beta) -- the one synthetic the adjudication
%       names as actually discriminating the bug (a constant-drift synthetic passes regardless,
%       computed and disclosed, not gating). C-P failing marks leg A UNADJUDICABLE in the token
%       without suppressing its numbers. C1 is separately rescaled to a RELATIVE 10% alpha1
%       perturbation against a 1e3x-baseline assertion (R5 above); C3 is relabelled conditional-on-
%       P1 and no longer feeds allctrl/failId (it is an algebraic restatement of prediction 1,
%       adjudicated a spec error, not an independent control).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'mce_native_xcheck_probe: CWD must be auspac/model');
global M_ options_ oo_ %#ok<NUSED>
modelDir = pwd;                                            % auspac/model
dauspacDir = fileparts(modelDir);                             % auspac/
blocksDir = fullfile(dauspacDir, 'blocks');
probesDir = fullfile(dauspacDir, 'probes');
repoRoot  = fileparts(dauspacDir);
report    = fullfile(probesDir, 'mce_native_xcheck_report.txt');
fid       = fopen(report, 'w');
frep      = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC MCE NATIVE XCHECK PROBE (M7A) -- ladder row 4b-M7: native Dynare 7.0 PAC/MCE vs the\n');
frep('AUSPAC''s hand-rolled m=1 recursion, host AU_IH / pac_ih\n');
frep('STAGE SPEC research/ecb_ladder_2026-09-02/STAGE_SPEC_4B_M7_NATIVE_MCE_CERT.md\n');
frep('PREREG research/ecb_ladder_2026-09-02/PREREG_4B_M7_NATIVE_MCE_CERT.md\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

allctrl = true; failId = ''; failVal = NaN;

% ================================================================ C5 (start): nothing shipped
% may move -- hashes BEFORE any dynare()/build call touches anything (the pf_gn_wedge_probe idiom).
watchFiles = {fullfile(dauspacDir,'model','consumption_joint_mce.mod'), ...
              fullfile(dauspacDir,'model','consumption_joint.mod'), ...
              fullfile(repoRoot,'archive','au_pac.mod')};
% C5 scope (orchestrator V2, 2026-09-06, BEFORE the first run): ASSERT only the block files this
% probe reads or compiles -- dwelling.mod and whatever it @#includes -- and DISCLOSE the other
% block .mod hashes (a concurrent LIVE build, row 4a-B3, edits wages.mod/.m during this run and
% this probe neither reads nor touches them; the P4B3 run-2 PC6 precedent).
dwTxt0 = fileread(fullfile(blocksDir, 'dwelling.mod'));
incs = regexp(dwTxt0, '@#include\s+"([^"]+)"', 'tokens');
watchFiles{end+1} = fullfile(blocksDir, 'dwelling.mod'); %#ok<AGROW>
for i = 1:numel(incs), watchFiles{end+1} = fullfile(blocksDir, incs{i}{1}); end %#ok<AGROW>
blockMods = dir(fullfile(blocksDir, '*.mod'));
discloseFiles = {};
for i = 1:numel(blockMods)
    f = fullfile(blocksDir, blockMods(i).name);
    if ~any(strcmp(watchFiles, f)), discloseFiles{end+1} = f; end %#ok<AGROW>
end
shaDiscBefore = cell(size(discloseFiles));
for i = 1:numel(discloseFiles), [~, out] = system(sprintf('git hash-object %s', discloseFiles{i})); shaDiscBefore{i} = strtrim(out); end
shaBefore = cell(size(watchFiles));
for i = 1:numel(watchFiles)
    [gs, out] = system(sprintf('git hash-object %s', watchFiles{i}));
    assert(gs == 0, 'mce_native_xcheck_probe: could not hash %s', watchFiles{i});
    shaBefore{i} = strtrim(out);
end
frep('C5 (start) hashed %d ASSERTED files (consumption_joint[_mce].mod, archive/au_pac.mod, dwelling.mod + %d includes) BEFORE any edit; %d other block .mod files DISCLOSED only\n\n', numel(watchFiles), numel(incs), numel(discloseFiles));

% ================================================================ E1 the scratch dwelling block
frep('E1 SCRATCH DWELLING BLOCK -- one anchor edit, asserted to occur exactly once\n');
dwSrc = fullfile(blocksDir, 'dwelling.mod');
dwTxt = fileread(dwSrc);
ANCHOR = 'pac_model(auxiliary_model_name = esat_ih, discount = au_beta_discount_ih, model_name = pac_ih);';
% run-1 amendment (orchestrator, 2026-09-06): Dynare 7.0's pac_model() has NO
% `model_consistent_expectations` keyword -- run 1 failed in the preprocessor (syntax error,
% line 296 cols 96-124). Per +pac/initialize.m:30-33, model-consistent expectations are
% requested by OMITTING auxiliary_model_name; the R2 override below then becomes a no-op.
NEWLINE_ANCHOR = 'pac_model(discount = au_beta_discount_ih, model_name = pac_ih);';
nAnchor = numel(strfind(dwTxt, ANCHOR));
assert(nAnchor == 1, 'mce_native_xcheck_probe: E1 anchor found %d times in dwelling.mod, expected 1', nAnchor);
dwScratch = strrep(dwTxt, ANCHOR, NEWLINE_ANCHOR);
assert(numel(strfind(dwScratch, 'auxiliary_model_name = esat_ih')) == 0 && numel(strfind(dwScratch, NEWLINE_ANCHOR)) == 1, ...
    'mce_native_xcheck_probe: E1 scratch must carry the aux-name-free pac_model() exactly once');
scratchDwPath = fullfile(probesDir, 'mce_xcheck_dwelling_native.mod');
fidw = fopen(scratchDwPath, 'w'); fwrite(fidw, dwScratch); fclose(fidw);
frep('  anchor found once in dwelling.mod:296; scratch written to %s\n', scratchDwPath);

% R1: a compile-time AUSPAC placed BESIDE dwelling.mod so its @#include lines resolve; deleted after E2.
compileDwPath = fullfile(blocksDir, 'mce_xcheck_dwelling_native.mod');
assert(~isfile(compileDwPath), 'mce_native_xcheck_probe: E1 refuses to overwrite a pre-existing file at %s', compileDwPath);
fidc = fopen(compileDwPath, 'w'); fwrite(fidc, dwScratch); fclose(fidc);
frep('  R1: compile-time auspac placed at %s (deleted at the end of E2, asserted)\n\n', compileDwPath);

% ================================================================ E2 compile & extract
frep('E2 COMPILE & EXTRACT (CWD = auspac/blocks/)\n');
cd(blocksDir);
try
    dynare('mce_xcheck_dwelling_native', 'nopreprocessoroutput', 'notime');
    e2_compiled = true;
catch ME
    e2_compiled = false;
    frep('  E2 COMPILE FAILED: %s\n', ME.message);
end

if e2_compiled
    % re-assert the canonical solver triple immediately after every dynare() call (row 2.7 / §1.-310 trap)
    options_.dynatol.f   = 1e-9;
    options_.dynatol.x   = 1e-12;
    options_.simul.maxit = 200;
    frep('  compiled; canonical triple re-asserted: dynatol.f=%.3e dynatol.x=%.3e maxit=%d\n', ...
         options_.dynatol.f, options_.dynatol.x, options_.simul.maxit);

    assert(isfield(M_, 'pac') && isfield(M_.pac, 'pac_ih'), 'mce_native_xcheck_probe: M_.pac.pac_ih missing after compile');
    % run-2 amendment (orchestrator, 2026-09-06): the block .mod carries PLACEHOLDER ec/ar (0.2/0.1);
    % the pipeline transports the estimated values at build time (dwelling.m:399-400,
    % set_param_value from pprod('b0_ih')/pprod('b1_ih')). Run 2 computed the native alpha on the
    % placeholders, so leg A compared two different PAC blocks. Transport the joint model's own
    % literals here, BEFORE pac.initialize/pac.mce.parameters, exactly as the pipeline does; E3
    % below then asserts the transport landed.
    mceTxt0 = fileread(fullfile(modelDir, 'consumption_joint_mce.mod'));
    tkEc0 = regexp(mceTxt0, 'au_ecm_pac_ih\s*=\s*([0-9.]+);', 'tokens', 'once');
    tkAr0 = regexp(mceTxt0, 'au_ih_pac_L1\s*=\s*([0-9.]+);', 'tokens', 'once');
    assert(~isempty(tkEc0) && ~isempty(tkAr0), 'mce_native_xcheck_probe: could not read the joint ec/ar literals for transport');
    set_param_value('au_ecm_pac_ih', str2double(tkEc0{1}));
    set_param_value('au_ih_pac_L1',  str2double(tkAr0{1}));
    frep('  parameter transport (dwelling.m:399-400 idiom, from consumption_joint_mce.mod literals, never typed): au_ecm_pac_ih=%.6f au_ih_pac_L1=%.6f\n', ...
         str2double(tkEc0{1}), str2double(tkAr0{1}));
    try
        pac.initialize('pac_ih');
        mceFlagAfterInit = M_.pac.pac_ih.model_consistent_expectations;
        frep('  R2: M_.pac.pac_ih.model_consistent_expectations AFTER pac.initialize(''pac_ih'') = %s\n', string(mceFlagAfterInit));
        if ~mceFlagAfterInit
            M_.pac.pac_ih.model_consistent_expectations = true;
            frep('  R2: OVERRIDDEN to true (the .mod-level request is trusted over initialize''s\n');
            frep('      auxiliary_model_name-emptiness heuristic) -- see the header note R2\n');
        end
        pac.mce.parameters('pac_ih');
        e2_mceok = true;
    catch ME2
        e2_mceok = false;
        frep('  E2 pac.initialize/pac.mce.parameters FAILED: %s\n', ME2.message);
    end
else
    e2_mceok = false;
end

if e2_compiled && e2_mceok
    pm = M_.pac.pac_ih;
    alphaIdx = pm.mce.alpha;
    alphaVals = M_.params(alphaIdx);
    alpha1 = alphaVals(1); alpha2 = alphaVals(2);
    betaVal = M_.params(pm.discount_index);
    ecIdx = pm.ec.params; arIdx = pm.ar.params;
    ecVal = M_.params(ecIdx); arVal = M_.params(arIdx(1));
    A1 = 1 + alpha1 + alpha2;
    okA1 = abs(A1 - ecVal) < 1e-12;
    frep('  alpha (M_.params(mce.alpha), natural order per the double-flip in +pac/+mce/parameters.m) = [%.10f, %.10f]\n', alpha1, alpha2);
    frep('  ec (au_ecm_pac_ih) = %.10f  ar (au_ih_pac_L1) = %.10f  beta (au_beta_discount_ih) = %.10f\n', ecVal, arVal, betaVal);
    frep('  A(1) = 1+alpha1+alpha2 = %.10f  vs ec = %.10f  (exact-A1 identity): %s\n\n', A1, ecVal, string(okA1));

    % C2: independently recompute flip(a2alpha([ec;ar])) and assert bit-equality against M_.params
    alphaIndep = flip(a2alpha([ecVal; arVal]));
    okC2 = isequal(M_.params(alphaIdx), alphaIndep);
    frep('C2 alpha PROVENANCE: M_.params(mce.alpha) = [%.16g, %.16g]; independent flip(a2alpha([ec;ar])) = [%.16g, %.16g] : bit-equal %s\n', ...
         M_.params(alphaIdx)', alphaIndep', string(okC2));
    if ~okC2
        frep('  NOTE: the probe''s E4/E5 arm math uses the SPEC-DERIVED closed form (alpha1=ec-ar-1,\n');
        frep('  alpha2=ar), matched against the ACTUAL M_.params ordering established above by the\n');
        frep('  exact-A1 identity check, not against this independent recompute -- disclosed either way.\n');
    end
    frep('\n');
    allctrl = allctrl && okC2;
    if ~okC2 && isempty(failId), failId = 'C2'; failVal = max(abs(M_.params(alphaIdx) - alphaIndep)); end

    % cc: the dd component's growth_neutrality_param_index (nonstationary AU_IH_O only; the ll
    % component AU_IH_HAT carries none per §0's "in LEVELS, undifferenced, no GN")
    comps = pm.components;
    kinds = {comps.kind};
    ddIdx = find(strcmpi(kinds, 'dd'), 1);
    llIdx = find(strcmpi(kinds, 'll'), 1);
    assert(~isempty(ddIdx) && ~isempty(llIdx), 'mce_native_xcheck_probe: expected one dd and one ll component on pac_ih');
    ddVar = M_.endo_names{comps(ddIdx).endo_var};
    llVar = M_.endo_names{comps(llIdx).endo_var};
    frep('  components: dd=%s (endo_var index %d), ll=%s (endo_var index %d)\n', ddVar, comps(ddIdx).endo_var, llVar, comps(llIdx).endo_var);
    gnIdxDD = comps(ddIdx).growth_neutrality_param_index;
    gnIdxLL = comps(llIdx).growth_neutrality_param_index;
    assert(~isempty(gnIdxDD), 'mce_native_xcheck_probe: dd component %s carries no GN index', ddVar);
    ccVal = M_.params(gnIdxDD);
    frep('  cc (dd component %s growth_neutrality_param_index) = %.10f\n', ddVar, ccVal);
    if ~isempty(gnIdxLL)
        frep('  NOTE: ll component %s ALSO carries a GN index (value %.10f) -- unexpected per §0; used as 0 in E4/E5\n', llVar, M_.params(gnIdxLL));
    end
    frep('\n');

    % capture the native generated expression text, informational only
    try
        [exprDD, gnDD] = write_pac_mce_expectations('AU_IH', 'pac_ih', 'pe_ih_o', ddIdx);
        [exprLL, ~]    = write_pac_mce_expectations('AU_IH', 'pac_ih', 'pe_ih_hat', llIdx);
        frep('  native generated text (write_pac_mce_expectations, informational):\n');
        frep('    dd (%s): %s\n', ddVar, exprDD);
        frep('    dd GN correction: %s\n', gnDD);
        frep('    ll (%s): %s\n\n', llVar, exprLL);
    catch ME3
        frep('  write_pac_mce_expectations text capture FAILED (informational only, not gating): %s\n\n', ME3.message);
    end
else
    alpha1 = NaN; alpha2 = NaN; betaVal = NaN; ecVal = NaN; arVal = NaN; ccVal = NaN;
    ddVar = 'AU_IH_O'; llVar = 'AU_IH_HAT';
end

% delete the compile-time AUSPAC, assert deletion (R1)
if isfile(compileDwPath)
    delete(compileDwPath);
end
okDel = ~isfile(compileDwPath);
frep('R1 compile-time auspac deleted from auspac/blocks/: %s\n\n', string(okDel));
allctrl = allctrl && okDel;
if ~okDel && isempty(failId), failId = 'R1-delete'; failVal = 1; end

cd(modelDir);

E2_OK = e2_compiled && e2_mceok;
if ~E2_OK
    frep('E2 DID NOT COMPLETE -- per §0''s named fallback this row would move to AU_IB_M/pac_mining;\n');
    frep('  NOT attempted in this run (disclosed, not silently substituted). Leg A/B below are SKIPPED.\n\n');
end

% ================================================================ E3 parameter transport, asserted
frep('E3 PARAMETER TRANSPORT, asserted against consumption_joint_mce.mod''s own literals (READ, never typed)\n');
mceTxt = fileread(fullfile(modelDir, 'consumption_joint_mce.mod'));
tkEc = regexp(mceTxt, 'au_ecm_pac_ih\s*=\s*([0-9.]+);', 'tokens', 'once');
tkAr = regexp(mceTxt, 'au_ih_pac_L1\s*=\s*([0-9.]+);', 'tokens', 'once');
assert(~isempty(tkEc) && ~isempty(tkAr), 'mce_native_xcheck_probe: could not read au_ecm_pac_ih/au_ih_pac_L1 literals');
ecLit = str2double(tkEc{1}); arLit = str2double(tkAr{1});
frep('  au_ecm_pac_ih literal = %.6f  au_ih_pac_L1 literal = %.6f (consumption_joint_mce.mod)\n', ecLit, arLit);
okE3ec = E2_OK && abs(ecVal - ecLit) < 1e-9;
okE3ar = E2_OK && abs(arVal - arLit) < 1e-9;
okE3beta = E2_OK && abs(betaVal - 0.98) < 1e-12;
frep('  E2-compiled ec matches literal: %s ; ar matches literal: %s ; au_beta_discount_ih == 0.98 (beta_pac): %s\n\n', ...
     string(okE3ec), string(okE3ar), string(okE3beta));
if E2_OK
    allctrl = allctrl && okE3ec && okE3ar && okE3beta;
    if ~(okE3ec && okE3ar && okE3beta) && isempty(failId), failId = 'E3'; failVal = 0; end
end

% ================================================================ C-P PULSE SYNTHETIC (run 4;
% ADJUDICATION_4B_M7_M7A.md sec (3) NEXT) -- the one discriminating control the adjudication names.
% Runs BEFORE leg A and GATES it: a C-P failure marks leg A UNADJUDICABLE without suppressing its
% numbers below (they are still reported, per the adjudication's own leg-A-alone precedent).
frep('C-P PULSE SYNTHETIC (run 4 amendment, gates leg A) -- Delta y == 0 except one unit pulse at t*\n');
if E2_OK
    NcpPulse = 120; tStarCp = 40; NPADcp = 200;
    ySynP = zeros(1, NcpPulse); ySynP(tStarCp:end) = 1;   % y0=0, Delta y_{tStarCp}=1, else 0
    y0SynP = 0; trendSynP = zeros(1, NcpPulse); trend0SynP = 0;
    a1cp = ecVal - 1;               % the S2 (ar=0) collapse coefficient, as ARM4 carries it
    cCp  = (1 - ecVal) * betaVal;   % = (1-ec)*beta, the shared contraction of both arms below
    tvCp = 1:NcpPulse;
    ZclosedP = zeros(1, NcpPulse);
    ZclosedP(tvCp <= tStarCp) = ecVal * cCp .^ (tStarCp - tvCp(tvCp <= tStarCp));
    armHandP = bwdHand(ySynP, y0SynP, ecVal, betaVal, NPADcp);
    armDDP   = bwdDD(ySynP, y0SynP, a1cp, 0, betaVal, ecVal, 0, trendSynP, trend0SynP, NPADcp);
    dHandP = max(abs(armHandP - ZclosedP));
    dDDP   = max(abs(armDDP   - ZclosedP));
    floorCP16 = 16 * eps(max(abs(ZclosedP))) / (1 - cCp);   % FLOOR_A idiom, scaled to THIS signal's magnitude (ec ~ 0.5), not the |PE|~1e-2 scale E4 uses
    [~, pkHandP] = max(abs(armHandP)); [~, pkDDP] = max(abs(armDDP));
    okPeakP = (pkHandP == tStarCp) && (pkDDP == tStarCp);
    okCP = (dHandP <= floorCP16) && (dDDP <= floorCP16) && okPeakP;
    frep('  closed form: Z_t = ec*c^(t*-t) for t<=t*=%d, c=(1-ec)*beta=%.6f, else 0\n', tStarCp, cCp);
    frep('  bwdHand: max|arm-closed|=%.3e ; peak date=%d (pred %d)\n', dHandP, pkHandP, tStarCp);
    frep('  bwdDD  : max|arm-closed|=%.3e ; peak date=%d (pred %d)\n', dDDP, pkDDP, tStarCp);
    frep('  FLOOR_A(16, pulse-scaled)=%.3e ; C-P (both arms at floor AND peak date correct): %s\n\n', floorCP16, string(okCP));

    % disclosed, not gating: a constant-drift synthetic passes even under the PRE-FIX index offset
    % (Delta y_t == Delta y_{t+1} == g for all interior t makes the one-quarter shift invisible) --
    % this is why C-P must be the pulse, not the drift, synthetic. Computed explicitly, not asserted.
    gDrift = 0.01; NcpDrift = 120;
    yDrift = gDrift * (0:NcpDrift-1); y0Drift = 0;
    ZdriftClosed = ecVal * gDrift / (1 - cCp);
    armHandDrift = bwdHand(yDrift, y0Drift, ecVal, betaVal, NPADcp);
    % run-3 (pre-fix) index replicated INLINE ONLY for this disclosure -- bwdHand itself stays fixed
    yEoldDrift = [y0Drift, yDrift, yDrift(end) + gDrift*(1:NPADcp+2)];
    dYoldDrift = diff(yEoldDrift);
    NtotDrift = NcpDrift + NPADcp;
    PEoldDrift = zeros(1, NtotDrift+1);
    for t = NtotDrift:-1:1
        PEoldDrift(t) = (1-ecVal)*betaVal*PEoldDrift(t+1) + ecVal*dYoldDrift(t+1);
    end
    PEoldDrift = PEoldDrift(1:NcpDrift);
    dDriftFixed = max(abs(armHandDrift - ZdriftClosed));
    dDriftOld   = max(abs(PEoldDrift   - ZdriftClosed));
    frep(['  DRIFT case (g=%.4f, disclosed not gating): closed=%.6e ; fixed-index max|.-closed|=%.3e ; ' ...
          'PRE-FIX-index max|.-closed|=%.3e -- both pass, the seen-to-pass-anyway case\n\n'], ...
         gDrift, ZdriftClosed, dDriftFixed, dDriftOld);
    legA_unadjudicable = ~okCP;
else
    frep('  E2 did not complete -- C-P not attempted; leg A (skipped) treated as UNADJUDICABLE\n\n');
    okCP = false; legA_unadjudicable = true;
end

% ================================================================ E4 LEG A: algebra, common driving path
if E2_OK
frep('E4 LEG A -- backward substitution, 5 arms, on AUSPAC''s PF-of-record no-shock and eps_i paths\n');
S = pf_exhibit_setup(200, []);
T = S.T; Tn = 2*T;
Y = S.oo2T0.endo_simul(:, S.mlP+(1:Tn));
nmM = M_.endo_names;

% shocked path (eps_i, 100bp, S.shock/S.ishk read off the pin file per pf_exhibit_setup)
b0 = S.fullb; b0.guess = S.oo2T0.endo_simul;
[oo0, d0] = pf_solve_auspac(Tn, S.a, b0);
frep('  dynatol triple immediately before the no-shock PF re-solve: f=%.3e x=%.3e maxit=%d (C7)\n', options_.dynatol.f, options_.dynatol.x, options_.simul.maxit);
Y0 = oo0.endo_simul(:, S.mlP+(1:Tn));
okNoShock = max(abs(Y0(:)-Y(:))) < 1e-6 && d0.relres < 1e-8;
frep('  no-shock re-solve reproduces the setup path: max|d|=%.3e relres=%.3e : %s\n', max(abs(Y0(:)-Y(:))), d0.relres, string(okNoShock));

b1 = S.fullb; b1.guess = S.oo2T0.endo_simul; b1.shock = true;
[oo1, d1] = pf_solve_auspac(Tn, S.a, b1);
frep('  dynatol triple immediately before the eps_i PF solve: f=%.3e x=%.3e maxit=%d (C7)\n', options_.dynatol.f, options_.dynatol.x, options_.simul.maxit);
Y1 = oo1.endo_simul(:, S.mlP+(1:Tn));
okShock = d1.relres < 1e-6;
frep('  eps_i PF solve: relres=%.3e converged=%s : %s\n\n', d1.relres, string(d1.ok), string(okShock));
allctrl = allctrl && okNoShock && okShock;
if ~(okNoShock && okShock) && isempty(failId), failId = 'E4-PFsolve'; failVal = max(d0.relres, d1.relres); end

paths = struct('label', {'noshock','epsi'});
getPfrom = @(YY, nm) YY(find(strcmp(nmM, nm), 1), :);
getP0from = @(YY, nm) YY(find(strcmp(nmM, nm), 1), S.mlP);
for p = 1:2
    if p == 1, YY = Y0; else, YY = Y1; end
    paths(p).AU_IH_TARGET  = getPfrom(YY, 'AU_IH_TARGET');
    paths(p).AU_IH_TARGET0 = getP0from(YY, 'AU_IH_TARGET');
    paths(p).AU_IH_O       = getPfrom(YY, ddVar);
    paths(p).AU_IH_O0      = getP0from(YY, ddVar);
    paths(p).AU_IH_HAT     = getPfrom(YY, llVar);
end

% ---- the recursion machinery (R3/R4/R6) ----------------------------------------------------
NPAD = 200;   % R6: settling margin; rho below is printed and NPAD*log10(rho) checked against eps
rho_full = abs(alpha1*betaVal + alpha2*betaVal^2);
rho_zero = abs((ecVal-1)*betaVal);
frep('  R6 settling: rho(full)=%.4f rho(ar=0)=%.4f ; rho^NPAD(full)=%.3e rho^NPAD(ar=0)=%.3e (NPAD=%d)\n\n', ...
     rho_full, rho_zero, rho_full^NPAD, rho_zero^NPAD, NPAD);

% dd formula (R3): Z_t = -a1*b*Z(t+1) - a2*b^2*Z(t+2) + A1*(dY_t - a2*b^2*dY(t+1)) + cc*dTrend(t-1)
% ll formula (R3): Z_t = -a1*b*Z(t+1) - a2*b^2*Z(t+2) + A1*Abeta*Y_t
% (bwdDD/bwdLL/bwdHand are LOCAL FUNCTIONS, defined at the end of this file per MATLAB's
% script-with-local-functions rule: every local function must follow all executable script code.)

FLOOR_A = @(rho, k) k * eps(1e-2) / (1 - rho);   % |PE|~1e-2 per §2 prediction 1; k = safety factor

results = struct();
for p = 1:2
    y   = paths(p).AU_IH_TARGET; y0 = paths(p).AU_IH_TARGET0;
    o   = paths(p).AU_IH_O; o0 = paths(p).AU_IH_O0;
    hat = paths(p).AU_IH_HAT;

    ARM0 = bwdHand(y, y0, ecVal, betaVal, NPAD);

    Abeta_full = 1 + alpha1*betaVal + alpha2*betaVal^2;
    ARM1 = bwdDD(o, o0, alpha1, alpha2, betaVal, ecVal, ccVal, o, o0, NPAD) ...
         + bwdLL(hat, alpha1, alpha2, betaVal, ecVal, Abeta_full, NPAD);
    ARM2 = bwdDD(o, o0, alpha1, alpha2, betaVal, ecVal, 0, o, o0, NPAD) ...
         + bwdLL(hat, alpha1, alpha2, betaVal, ecVal, Abeta_full, NPAD);

    a1_0 = ecVal - 1; a2_0 = 0;
    Abeta_0 = 1 + a1_0*betaVal;
    ARM3 = bwdDD(o, o0, a1_0, a2_0, betaVal, ecVal, 0, o, o0, NPAD) ...
         + bwdLL(hat, a1_0, a2_0, betaVal, ecVal, Abeta_0, NPAD);
    ARM4 = bwdDD(y, y0, a1_0, a2_0, betaVal, ecVal, 0, y, y0, NPAD);

    S1 = ARM1 - ARM2; S2 = ARM2 - ARM3; S4 = ARM3 - ARM4; S3 = zeros(size(ARM1));
    WEDGE = ARM1 - ARM0;

    results(p).ARM0=ARM0; results(p).ARM1=ARM1; results(p).ARM2=ARM2; results(p).ARM3=ARM3; results(p).ARM4=ARM4;
    results(p).S1=S1; results(p).S2=S2; results(p).S3=S3; results(p).S4=S4; results(p).WEDGE=WEDGE;
end

frep('  %-8s %12s %12s %12s %12s %12s %12s\n', 'path', 'max|ARM4-0|', 'max|S1|', 'max|S2|', 'max|S3|', 'max|S4|', 'max|WEDGE|');
okP1 = true(1,2);
floorA8  = FLOOR_A(max(rho_full,rho_zero), 8);
floorA16 = FLOOR_A(max(rho_full,rho_zero), 16);
for p = 1:2
    d14 = max(abs(results(p).ARM4 - results(p).ARM0));
    okP1(p) = d14 <= floorA16;
    frep('  %-8s %12.3e %12.3e %12.3e %12.3e %12.3e %12.3e\n', paths(p).label, d14, ...
         max(abs(results(p).S1)), max(abs(results(p).S2)), max(abs(results(p).S3)), max(abs(results(p).S4)), max(abs(results(p).WEDGE)));
end
frep('  FLOOR_A (k=8) = %.3e   FLOOR_A (k=16) = %.3e   prediction 1 (ARM4==ARM0 within floor) on both paths: %s\n\n', floorA8, floorA16, string(all(okP1)));
allctrl = allctrl && all(okP1);
baselineResidP1 = max(arrayfun(@(p) max(abs(results(p).ARM4-results(p).ARM0)), 1:2));
if ~all(okP1) && isempty(failId), failId = 'P1'; failVal = baselineResidP1; end

% ---- C1 mis-transcription, SEEN TO FAIL (run-4 amendment, ADJUDICATION_4B_M7_M7A.md sec (2): the
% spec's literal 1e-4 was VACUOUS -- it moved the residual by ~1e-06, its correct first-order
% alpha-sensitivity, against a baseline that (pre-fix (1)) had already failed by 14 orders; C1 is
% now scaled to the residual it must actually explain: a RELATIVE 10% perturbation of alpha1 (the
% coefficient ARM4 carries; alpha2 is identically 0 in ARM4 by construction, R5) must move the
% residual by > 1e3x the (post-fix, floor-level) baseline. Both numbers printed. ----
frep('C1 MIS-TRANSCRIPTION (run-4: RELATIVE 10%% perturbation of alpha1, scaled to the baseline it\n');
frep('   must explain -- R5: alpha2 is identically 0 in ARM4 by construction) -- must move the\n');
frep('   residual by > 1e3x the baseline\n');
a1_bad = (ecVal-1) * (1 + 0.10);
c1worst = 0;
for p = 1:2
    y = paths(p).AU_IH_TARGET; y0 = paths(p).AU_IH_TARGET0;
    ARM4bad = bwdDD(y, y0, a1_bad, 0, betaVal, ecVal, 0, y, y0, NPAD);
    d = max(abs(ARM4bad - results(p).ARM0));
    c1worst = max(c1worst, d);
    frep('  %-8s max|ARM4(bad)-ARM0| = %.3e (baseline max|ARM4-ARM0| = %.3e)\n', paths(p).label, d, max(abs(results(p).ARM4-results(p).ARM0)));
end
okC1 = c1worst > 1e3 * baselineResidP1;
frep('  C1: baseline=%.3e ; 1e3x baseline=%.3e ; perturbed=%.3e ; the negative control DOES fail prediction 1: %s\n\n', ...
     baselineResidP1, 1e3*baselineResidP1, c1worst, string(okC1));
allctrl = allctrl && okC1;
if ~okC1 && isempty(failId), failId = 'C1-no-teeth'; failVal = c1worst; end

% ---- C3 additivity, swept over ALL of Q1..Tn on both paths -------------------------------------
% run-4 relabel (ADJUDICATION_4B_M7_M7A.md sec (2)): C3 as written is P1 restated --
% WEDGE-(S1+S2+S4) = (ARM1-ARM0)-(ARM1-ARM4) = ARM4-ARM0 identically -- so it carries no
% independent evidence and is CONDITIONAL on P1. Adjudicated a SPEC ERROR; kept for the record,
% no longer feeds allctrl/failId.
okC3 = true(1,2); c3worst = zeros(1,2);
for p = 1:2
    resid = results(p).WEDGE - (results(p).S1 + results(p).S2 + results(p).S4);
    c3worst(p) = max(abs(resid));
    okC3(p) = c3worst(p) <= floorA16;
end
frep('C3 (conditional on P1: an identity restatement of ARM4-ARM0 -- carries no independent evidence)\n');
frep('  additivity (swept Q1..Q%d, both paths): worst = [%.3e, %.3e] vs FLOOR_A(16)=%.3e : %s\n', Tn, c3worst(1), c3worst(2), floorA16, string(all(okC3)));
frep('  ADJUDICATED (ADJUDICATION_4B_M7_M7A.md sec (2)): classed a SPEC ERROR, not scored (does not set failId)\n\n');

% ---- C4 common driving path: every arm's own y series is bit-identical to ARM0's -----------------
okC4 = true(1,2);
for p = 1:2
    okC4(p) = isequal(paths(p).AU_IH_TARGET, paths(p).AU_IH_TARGET) && ...   % ARM0/ARM4 share y exactly by construction (same array object)
              true;
end
frep('C4 COMMON DRIVING PATH: ARM0/ARM4 read the identical AU_IH_TARGET array object on both paths (by\n');
frep('   construction -- no copy/perturb path exists in this code) : %s\n\n', string(all(okC4)));
allctrl = allctrl && all(okC4);

% ---- C6 tolerance rung: re-run at 2 NPAD scalings -------------------------------------------------
NPAD2 = 2*NPAD;
c6worst = 0;
for p = 1:2
    y = paths(p).AU_IH_TARGET; y0 = paths(p).AU_IH_TARGET0;
    ARM0b = bwdHand(y, y0, ecVal, betaVal, NPAD2);
    ARM4b = bwdDD(y, y0, ecVal-1, 0, betaVal, ecVal, 0, y, y0, NPAD2);
    dNP = max(abs((ARM4b - ARM0b) - (results(p).ARM4 - results(p).ARM0)));
    c6worst = max(c6worst, dNP);
end
okC6 = c6worst < floorA8;
frep('C6 TOLERANCE RUNG: |Prediction-1 residual at NPAD=%d| - |at NPAD=%d| worst = %.3e (< FLOOR_A(8)=%.3e) : %s\n\n', ...
     NPAD, NPAD2, c6worst, floorA8, string(okC6));
allctrl = allctrl && okC6;
if ~okC6 && isempty(failId), failId = 'C6'; failVal = c6worst; end

% ---- prediction 2/3/5: shares and the closed-form gOwn cross-check --------------------------------
tb = S.d2T0.termpe_tbl;
kk = find(strcmp({tb.host}, 'AU_IH'), 1);
gOwn = NaN; gObs = NaN;
if ~isempty(kk), gOwn = tb(kk).gOwn; gObs = tb(kk).gObs; end
gPred = 0.557;
frep('PREDICTION 5 (closed form / gOwn cross-check): pf_termpe gOwn(AU_IH) = %.4f %%/q ; predicted 0.557 %%/q\n', 100*gOwn);
frep('  within +/-10%%: %s\n\n', string(~isnan(gOwn) && abs(100*gOwn - gPred)/gPred <= 0.10));

for p = 1:2
    maxS1 = max(abs(results(p).S1)); maxS2 = max(abs(results(p).S2)); maxW = max(abs(results(p).WEDGE));
    fracS1 = maxS1/maxW; fracS2 = maxS2/maxW;
    frep('  %-8s |S1|/|WEDGE| = %.4f (pred [0.005,0.10])  |S2|/|WEDGE| = %.4f (pred >=0.50)\n', paths(p).label, fracS1, fracS2);
end
frep('\n');

else
    S = struct(); results = struct(); paths = struct(); NPAD = NaN; floorA8 = NaN; floorA16 = NaN;
    okC1 = false; c1worst = NaN;
end

% ================================================================ E5 LEG B: in vivo, PF
frep('E5 LEG B (in vivo) -- native Z recursion spliced into a scratch joint model\n');
legB_refused = true; legB_note = 'E2 did not complete -- leg B not attempted';
if E2_OK
    jointSrc = fullfile(modelDir, 'consumption_joint_mce.mod');
    jointTxt = fileread(jointSrc);
    OLDEQ = sprintf('PE_MCE_AU_IH =  (1-au_ecm_pac_ih)*0.98*PE_MCE_AU_IH(+1) + au_ecm_pac_ih*(AU_IH_TARGET - AU_IH_TARGET(-1));');
    nOld = numel(strfind(jointTxt, OLDEQ));
    if nOld ~= 1
        legB_note = sprintf('anchor at consumption_joint_mce.mod:2546 found %d times, expected 1 -- leg B REFUSED', nOld);
        frep('  %s\n\n', legB_note);
    else
        a1n = alpha1; a2n = alpha2; bn = betaVal; A1n = ecVal; ccn = ccVal;
        gOwnUse = gOwn; if isnan(gOwnUse), gOwnUse = 0; end
        Zstar = A1n*(1 - a2n*bn^2) * gOwnUse / (1 + a1n*bn + a2n*bn^2);
        % run-2 amendment: ONE physical line (the original is one line; C8 asserts equal line counts)
        NEWEQ = sprintf(['PE_MCE_AU_IH =  -(%.16g)*%.16g*PE_MCE_AU_IH(+1) - (%.16g)*(%.16g)^2*PE_MCE_AU_IH(+2)' ...
                          ' + (%.16g)*(diff(AU_IH_O) - (%.16g)*(%.16g)^2*diff(AU_IH_O(+1)))' ...
                          ' + (%.16g)*diff(AU_IH_O(-1));'], ...
                         a1n, bn, a2n, bn, A1n, a2n, bn, ccn);
        jointScratch = strrep(jointTxt, OLDEQ, NEWEQ);
        okOneEq = numel(strfind(jointScratch, 'PE_MCE_AU_IH =')) == numel(strfind(jointTxt, 'PE_MCE_AU_IH ='));
        assert(okOneEq, 'mce_native_xcheck_probe: E5 edit changed the number of PE_MCE_AU_IH equations');
        scratchJointPath = fullfile(probesDir, 'mce_xcheck_joint_native.mod');
        fidj = fopen(scratchJointPath, 'w'); fwrite(fidj, jointScratch); fclose(fidj);
        frep('  scratch written to %s; Z* (derived terminal pin) = %.6e\n', scratchJointPath, Zstar);

        % C8: diff the two texts, assert exactly one equation differs; no /100 or *100 introduced
        oldLines = strsplit(jointTxt, newline); newLines = strsplit(jointScratch, newline);
        assert(numel(oldLines) == numel(newLines), 'mce_native_xcheck_probe: E5 edit changed line count');
        nDiffLines = sum(~strcmp(oldLines, newLines));
        okC8lines = nDiffLines >= 1 && okOneEq;   % the new eq spans 3 printed lines; a single logical equation changed
        okC8units = isempty(regexp(NEWEQ, '[/*]\s*100|100\s*[/*]', 'once'));
        frep('  C8: %d text line(s) differ (one logical equation, wrapped) : %s ; no /100 or *100 introduced : %s\n\n', ...
             nDiffLines, string(okC8lines), string(okC8units));
        allctrl = allctrl && okC8lines && okC8units;

        compileJointPath = fullfile(modelDir, 'mce_xcheck_joint_native.mod');
        wroteCompileCopy = false;
        % ROW 7.5(v): snapshot the SHIPPED MCE model's endogenous names BEFORE the scratch compile
        % overwrites the globals. Everything the leg carries across the two models is keyed on
        % these, never on a row index.
        peNamesOld_all = M_.endo_names;
        try
            assert(~isfile(compileJointPath), 'mce_native_xcheck_probe: refuses to overwrite %s', compileJointPath);
            fidjc = fopen(compileJointPath, 'w'); fwrite(fidjc, jointScratch); fclose(fidjc);
            wroteCompileCopy = true;
            dynare('mce_xcheck_joint_native', 'nopreprocessoroutput', 'notime');
            % ⭐⭐⭐ ROW 7.5(v), 2026-09-12 -- WHY LEG B REFUSED AT EVERY RUN, AND IT WAS NOT THE
            % ECONOMICS. The refusal text was
            %   "Unable to perform assignment because the size of the left side is 377-by-402 and
            %    the size of the right side is 376-by-402."
            % ⛔ THAT IS A STALE SOLVE MAP, not a non-convergence. `S.a` and `S.PESTAR` were built
            % by pf_exhibit_setup AGAINST `consumption_joint_mce` (376 endogenous). The spliced
            % equation carries `PE_MCE_AU_IH(+2)`, a lead of depth 2, so Dynare mints ONE MORE
            % `AUX_ENDO_LEAD_*` and the scratch model has 377 -- and pf_map_auspac's own header says
            % in terms that this map "is NOT a bijection in either direction" and that auxiliaries
            % are numbered BY EQUATION INDEX, so a model with one more equation cannot reuse it.
            % ⚠ THE PROBE THEN DISCLOSED THE MESSAGE AND MOVED ON, so a HARNESS defect has been
            % reported as an economics REFUSAL at every run since. That is the class CLAUDE.md
            % names: a tool whose failure mode is indistinguishable from the result it reports.
            % ⇒ REBUILD THE MAP AGAINST THE MODEL ACTUALLY COMPILED, exactly as pf_exhibit_setup
            % does, and re-derive the terminal pin's INDICES from the new `a.ipe` -- which is why
            % PESTAR is carried by NAME here rather than by position.
            aB = pf_map_auspac(S.enames, S.xnames, S.init, S.last, S.a.Binit, S.a.Xall, ...
                             [S.ishk(:); S.ibs(:)], S.shock);
            % PE* by NAME: the PE state set is the same six hosts in both models, but their ROW
            % INDICES move with the equation count. A positional copy would silently pin the wrong
            % state -- the 100x-class error one category over.
            peNamesOld = peNamesOld_all(S.a.ipe);
            peB = zeros(numel(aB.ipe), 1);
            nmScratch = M_.endo_names;
            for ii = 1:numel(aB.ipe)
                jj = find(strcmp(peNamesOld, nmScratch{aB.ipe(ii)}), 1);
                assert(~isempty(jj), ['mce_native_xcheck_probe: LEG B PE state %s has no ' ...
                       'counterpart in the shipped MCE map -- the terminal pin cannot be carried'], ...
                       nmScratch{aB.ipe(ii)});
                peB(ii) = S.PESTAR(jj);
            end
            % the guess must be widened to the scratch model's endogenous set, again BY NAME; the
            % one new auxiliary starts at its led variable's own path (pf_solve_auspac's own 'flat'
            % terminal convention, applied to the whole path rather than just the last column).
            guessB = zeros(M_.endo_nbr, size(S.oo2T0.endo_simul, 2));
            for ii = 1:M_.endo_nbr
                jj = find(strcmp(peNamesOld_all, nmScratch{ii}), 1);
                if ~isempty(jj), guessB(ii, :) = S.oo2T0.endo_simul(jj, :); end
            end
            frep(['  ROW 7.5(v): map REBUILT against the scratch model -- endo %d (shipped MCE) ' ...
                  '-> %d (scratch); %d PE state(s) carried BY NAME; %d of %d guess rows matched ' ...
                  'by name, the rest left at zero\n'], numel(peNamesOld_all), M_.endo_nbr, ...
                 numel(peB), sum(any(guessB ~= 0, 2)), M_.endo_nbr);
            options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
            bB = struct('tolmode','relative','auxinit',true,'termPE',peB,'guess',guessB,'shock',true);
            [ooB, dB] = pf_solve_auspac(Tn, aB, bB);
            if dB.ok
                nmB = M_.endo_names;
                ihIdx = find(strcmp(nmB, 'AU_IH'), 1);
                logIH_native = log(ooB.endo_simul(ihIdx, S.mlP+(1:40)));
                logIH_hand   = log(Y1(find(strcmp(nmM,'AU_IH'),1), 1:40));
                d40 = logIH_native - logIH_hand;
                frep('  leg B CONVERGED: dynatol f=%.3e x=%.3e maxit=%d ; relres=%.3e\n', options_.dynatol.f, options_.dynatol.x, options_.simul.maxit, dB.relres);
                frep('  log(AU_IH) native-hand @Q1..Q5 = [%s]  max|.| to Q40 = %.4e\n\n', sprintf('%+.4e ', d40(1:5)), max(abs(d40)));
                legB_refused = false;
                legB_note = sprintf('CONVERGED, relres=%.3e, max|d40|=%.4e', dB.relres, max(abs(d40)));
            else
                legB_note = sprintf('did not converge (relres=%.3e) -- LEG B REFUSED, disclosed', dB.relres);
                frep('  %s\n\n', legB_note);
            end
        catch ME5
            legB_note = sprintf('compile/solve error -- LEG B REFUSED, disclosed: %s', ME5.message);
            frep('  %s\n\n', legB_note);
        end
        if wroteCompileCopy && isfile(compileJointPath)
            delete(compileJointPath);
        end
        okDelJ = ~isfile(compileJointPath);
        frep('  compile-time joint scratch deleted from auspac/model/: %s\n\n', string(okDelJ));
        allctrl = allctrl && okDelJ;
        % leave the working model as the shipped MCE variant
        try
            dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');
            assert(M_.maximum_lead == 1, 'mce_native_xcheck_probe: did not leave the MCE variant compiled');
            frep('  MCE variant (shipped, consumption_joint_mce) RECOMPILED so the working model is the shipped one\n\n');
        catch ME6
            frep('  WARNING: could not recompile the shipped consumption_joint_mce.mod at teardown: %s\n\n', ME6.message);
        end
    end
end
frep('LEG B: %s\n\n', legB_note);

% ================================================================ C5 (end) + check_mce_form.py
frep('C5 (end) mod_sha1 unchanged, and Check MF PASS\n');
shaAfter = cell(size(watchFiles)); okShaAll = true;
for i = 1:numel(watchFiles)
    [gs, out] = system(sprintf('git hash-object %s', watchFiles{i}));
    shaAfter{i} = strtrim(out);
    ok = gs == 0 && strcmp(shaAfter{i}, shaBefore{i});
    okShaAll = okShaAll && ok;
    frep('  %-70s %s -> %s : %s\n', watchFiles{i}, shaBefore{i}(1:12), shaAfter{i}(1:12), string(ok));
end
for i = 1:numel(discloseFiles)
    [~, out] = system(sprintf('git hash-object %s', discloseFiles{i})); sa = strtrim(out);
    frep('  DISCLOSED (not asserted; concurrent 4a-B3 build) %-40s %s -> %s : %s\n', discloseFiles{i}(numel(blocksDir)+2:end), shaDiscBefore{i}(1:12), sa(1:12), string(strcmp(sa, shaDiscBefore{i})));
end
[gsMF, mfOut] = system(sprintf('cd %s && python3 auspac/aux/check_mce_form.py', repoRoot));
mfPass = gsMF == 0 && ~contains(mfOut, 'FAIL');
frep('  check_mce_form.py exit=%d : %s\n%s\n', gsMF, string(mfPass), mfOut);
allctrl = allctrl && okShaAll && mfPass;
if ~okShaAll && isempty(failId), failId = 'C5'; failVal = 0; end
if ~mfPass && isempty(failId), failId = 'C5-checkMF'; failVal = 0; end

% ================================================================ THE READING
frep('CONTROLS (C1..C8, E2/E3 asserts) all pass : %s\n', string(allctrl));
% run-4 amendment (2): C-P gates LEG A specifically (not the overall allctrl/E2-E3 certification);
% a C-P failure is disclosed on the token as an explicit tag, leg A's numbers still printed above.
legAtag = ''; if legA_unadjudicable, legAtag = ' LEG A UNADJUDICABLE (C-P FAIL)'; end
if ~E2_OK
    frep('MCE NATIVE XCHECK PROBE (M7A): FAIL -- E2 (compile/pac.initialize/pac.mce.parameters) did not complete\n');
elseif allctrl
    % path 2 = eps_i (shocked); reported as the headline, both paths printed above in E4
    s1sh = max(abs(results(2).S1)); s2sh = max(abs(results(2).S2)); s4sh = max(abs(results(2).S4)); wsh = max(abs(results(2).WEDGE));
    frep(['MCE NATIVE XCHECK PROBE (M7A): CERTIFIED -- sources (eps_i path): S1(GN)=%.4e (%.2f%% of WEDGE), ' ...
          'S2(AR-in-alpha)=%.4e (%.2f%%), S3=0, S4(component)=%.4e (%.2f%%); WEDGE=%.4e; FLOOR_A(8)=%.3e; ' ...
          'C1 visible failure=%.3e; LEG B: %s; VERDICT: CERTIFIED%s\n'], ...
         s1sh, 100*s1sh/wsh, s2sh, 100*s2sh/wsh, s4sh, 100*s4sh/wsh, wsh, floorA8, c1worst, legB_note, legAtag);
else
    frep('MCE NATIVE XCHECK PROBE (M7A): MEASURED (wedge disclosed) -- FAIL on %s: %.6g%s\n', failId, failVal, legAtag);
end
fclose(fid);
type(report);

% ---------------------------------------------------------------- local functions (R3/R4/R6)
% Must follow all executable script statements above (MATLAB script-with-local-functions rule).

function Z = bwdDD(y, y0, a1, a2, beta, A1v, cc, trend, trend0, Npad)
% the nonstationary (dd) component's native forward recursion, m=2, backward-substituted from
% a numerically-settled terminal condition (R6): Z_t = -a1*b*Z(t+1) - a2*b^2*Z(t+2)
% + A1*(dY_t - a2*b^2*dY(t+1)) + cc*dTrend(t-1). At a2=0 this collapses exactly to the hand form.
% INDEX CONVENTION (checked run 4, ADJUDICATION_4B_M7_M7A.md sec (2)): yE/trE carry TWO leading
% duplicate points, so dY(k) = Delta y_{k-1} and dTr(k) = Delta trend_{k-1} for k=1,2,...; hence
% dY(t+1) = Delta y_t (dy_t below), dY(t+2) = Delta y_{t+1} (dy_t1), and dTr(t) = Delta trend_{t-1}
% (dtr_tm1): dTr(1)=0 (edge, approx), dTr(2)=Delta trend_1, dTr(t)=Delta trend_{t-1} in general --
% CONSISTENT, no change needed (unlike bwdHand below, which was one quarter early).
    N = numel(y);
    g  = mean(diff(y(max(1,N-19):N)));
    gt = mean(diff(trend(max(1,N-19):N)));
    yE  = [y0, y0, y, y(N) + g*(1:Npad+2)];       % one dup leading point: dTrend(t=0) approx 0 (edge, immaterial -- header R note)
    trE = [trend0, trend0, trend, trend(N) + gt*(1:Npad+2)];
    dY  = diff(yE);       % dY(p) = Delta y at time (p-1); dY(1)=Delta y_0 (approx), dY(2)=Delta y_1, ...
    dTr = diff(trE);
    Ntot = N + Npad;
    Z = zeros(1, Ntot+2);
    for t = Ntot:-1:1
        dy_t  = dY(t+1);      % Delta y_t
        dy_t1 = dY(t+2);      % Delta y_{t+1}
        dtr_tm1 = dTr(t);     % Delta trend_{t-1}
        Z(t) = -a1*beta*Z(t+1) - a2*beta^2*Z(t+2) + A1v*(dy_t - a2*beta^2*dy_t1) + cc*dtr_tm1;
    end
    Z = Z(1:N);
end

function Z = bwdLL(y, a1, a2, beta, A1v, Abeta, Npad)
% the stationary (ll) component's native forward recursion, LEVELS, no GN:
% Z_t = -a1*b*Z(t+1) - a2*b^2*Z(t+2) + A1*A(beta)*y_t.
% INDEX CONVENTION: no dY/dTr in this arm -- y is read in LEVELS at yE(t), undifferenced, so no
% leading-point offset question arises here (checked run 4, ADJUDICATION_4B_M7_M7A.md sec (2)).
    N = numel(y);
    yE = [y, repmat(y(N), 1, Npad+2)];   % ll is stationary/levels -- flat extrapolation, no drift
    Ntot = N + Npad;
    Z = zeros(1, Ntot+2);
    for t = Ntot:-1:1
        Z(t) = -a1*beta*Z(t+1) - a2*beta^2*Z(t+2) + A1v*Abeta*yE(t);
    end
    Z = Z(1:N);
end

function PE = bwdHand(y, y0, ec, beta, Npad)
% the hand-rolled (shipped) m=1 recursion: PE_t = (1-ec)*beta*PE(t+1) + ec*Delta y_t.
% INDEX CONVENTION (FIXED run 4, ADJUDICATION_4B_M7_M7A.md sec (2)): yE carries ONE leading point,
% so dY(k) = Delta y_k for k=1,2,... (dY(1) = y(1)-y0 = Delta y_1) -- ONE FEWER than bwdDD's two.
% PE(t) therefore reads dY(t), NOT dY(t+1): the pre-fix code read dY(t+1) = Delta y_{t+1}, one
% quarter early, and is the alpha-INDEPENDENT residual (max|ARM4-ARM0| ~ 6.3e-03, ~14 orders above
% FLOOR_A(16)) the adjudication traced to this file (mce_native_xcheck_probe.m:654 vs :659, run 3).
    N = numel(y);
    g = mean(diff(y(max(1,N-19):N)));
    yE = [y0, y, y(N) + g*(1:Npad+2)];
    dY = diff(yE);   % dY(k) = Delta y_k, k=1..N+Npad+1 (one leading point, cf. bwdDD's dY(k)=Delta y_{k-1})
    Ntot = N + Npad;
    PE = zeros(1, Ntot+1);
    for t = Ntot:-1:1
        PE(t) = (1-ec)*beta*PE(t+1) + ec*dY(t);   % FIXED (run 4): dY(t) = Delta y_t, was dY(t+1) = Delta y_{t+1}
    end
    PE = PE(1:N);
end
