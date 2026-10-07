% nl4_e4a_controls -- ROW NL4-E4a controls C-Q1M (+ its wiring sub-check) and NEG-1
% (SPEC_NL4-E4a_AMENDMENT_R119.md sec3 item 2), plus C-LIVE (sec3 item 6) once the joint has been
% rebuilt. CWD auspac/model, called BY NAME.
%
% g = au_ecm_pac_m*(AU_M_O - log AU_M), read at the LAUNCH quarter ('last') from auspac_baseline's
% own `init` return. Only the launch STATE is needed (no forward simulation), so T is kept small.
%
% THE WIRING IDENTITY, PROVED ALGEBRAICALLY (not merely asserted) so this script never needs
% ybar's numeric value: N0 (auspac/parity/auspac_baseline.m, ROW NL4-E4a) sets, for res_AU_M_O,
%   D = Dm - ybar,   Dm = log(AU_M(last)) - AU_M_O_hist(last)   (the launch-quarter distance),
% and (mode 'T') shifts init.AU_M_O's WHOLE history by af = D. So
%   init.AU_M_O(last) = AU_M_O_hist(last) + Dm - ybar,
%   g = ecm*(init.AU_M_O(last) - log AU_M(last)) = ecm*(Dm - ybar - (log AU_M(last) - AU_M_O_hist(last)))
%     = ecm*(Dm - ybar - Dm) = -ecm*ybar   (Dm cancels EXACTLY by its own construction).
% Forcing ybar = 0 therefore makes g == 0 to machine precision IF AND ONLY IF the wiring holds --
% the SAME identity the spec states as "post-state g + ecm*ybar = 0", tested at the point ybar=0
% rather than by computing ybar independently (method disclosed, not asserted).
% ⚠ MEASURED, not assumed: auspac_baseline.m's ybar is NOT just the window-mean AU_Y_GAP gated by
% AUSPAC_REBASE_YGAP -- after that branch it is REASSIGNED `ybar = ybar - yup` (yup, the calibrated
% steady-state scalar from rebase_calibration.txt / AUSPAC_REBASE_YUP). So reaching ybar==0 needs
% BOTH AUSPAC_REBASE_YGAP=0 AND AUSPAC_REBASE_YUP=0 forced together (an earlier draft of this script
% assumed AUSPAC_REBASE_YGAP=0 alone sufficed and was WRONG by exactly -yup; fixed before use, not
% after a false pass). Also computed: the SAME quantity with AUSPAC_REBASE_TGTSHIFT=0 ALSO forced --
% this disables the whole init-shift, so g_ygap0_notgt must NOT be 0 (the negative half of the
% wiring test, spec sec3 item 2(a)).
%
% NEG-1 (spec sec3 item 2(b)): call this script twice, once per state (RB0, POST), with env
% AUSPAC_REBASE_MLAUNCH=0 BOTH times (N0's OWN edit reverts to the OLD window-mean rebase for
% res_AU_M_O in that case), and difference the two SAVED `g` values -- must exceed 1e-10, or the
% control cannot fire (STOP, per the spec). Read `g` (not g_ygap0) for this comparison: NEG-1
% asks whether the STRUCTURAL change between the two states (the exact AU_IAD_L law, the
% re-estimated au_imp_tar_const) is visible to this same instrument once N0 itself is turned off.
%
% USAGE (CWD auspac/model):
%   NL_TAG=<name> [NL_SNAP=save|compare] [NL_REF=<name>] matlab -batch "nl4_e4a_controls"
%   NL_SNAP defaults to 'save'. NL_SNAP=compare needs NL_REF (a previously saved NL_TAG) and
%   reports |Delta g| against the 1e-10 bar (C-Q1M) or simply prints it (NEG-1's own comparison,
%   which the caller judges against "must exceed 1e-10", the OPPOSITE sense from C-Q1M).
%
% Per-run output: research/model_build/programmes/nonlinear_scope_2026-09-26/nl4_e4a_g_<NL_TAG>.{mat,txt}.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'nl4_e4a_controls: CWD must be auspac/model');
root = fileparts(pwd); repo = fileparts(root);
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'blocks'));
global M_ options_ %#ok<NUSED>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;

T = 4;   % only `init` (the launch state) is read; no forward simulation needed for C-Q1M/NEG-1
jecm = find(strcmp(M_.param_names, 'au_ecm_pac_m'), 1);
assert(~isempty(jecm), 'nl4_e4a_controls: au_ecm_pac_m not compiled');
ecm = M_.params(jecm);
assert(isfinite(ecm), 'nl4_e4a_controls: au_ecm_pac_m is not finite');

gfun = @(iv) ecm*(iv.AU_M_O.data(end) - log(iv.AU_M.data(end)));

[init0, ~, ~, ~] = auspac_baseline(T);
g = gfun(init0);

% auspac_baseline.m's ybar is NOT simply the window-mean AU_Y_GAP: after the AUSPAC_REBASE_YGAP branch
% it is REASSIGNED `ybar = ybar - yup` (yup, the calibrated steady-state scalar from
% rebase_calibration.txt / AUSPAC_REBASE_YUP). So AUSPAC_REBASE_YGAP=0 alone zeros only the window-mean
% component and leaves ybar == -yup, not 0 -- MEASURED here (an EARLIER draft of this script
% assumed AUSPAC_REBASE_YGAP=0 alone gave ybar==0 and was WRONG, per this project's r0_supply_diag
% precedent of measuring before asserting). AUSPAC_REBASE_YUP=0 is ALSO forced, on top of
% AUSPAC_REBASE_YGAP=0, to reach the true ybar==0 point.
yg_saved = getenv('AUSPAC_REBASE_YGAP'); ts_saved = getenv('AUSPAC_REBASE_TGTSHIFT'); yup_saved = getenv('AUSPAC_REBASE_YUP');
setenv('AUSPAC_REBASE_YGAP', '0'); setenv('AUSPAC_REBASE_YUP', '0');
[initA, ~, ~, ~] = auspac_baseline(T);
g_ygap0 = gfun(initA);
setenv('AUSPAC_REBASE_TGTSHIFT', '0');   % on TOP of YGAP=0/YUP=0 -- must BREAK g_ygap0's ==0 (sec3 item 2(a))
[initB, ~, ~, ~] = auspac_baseline(T);
g_ygap0_notgt = gfun(initB);
if isempty(yg_saved), setenv('AUSPAC_REBASE_YGAP', ''); else, setenv('AUSPAC_REBASE_YGAP', yg_saved); end
if isempty(ts_saved), setenv('AUSPAC_REBASE_TGTSHIFT', ''); else, setenv('AUSPAC_REBASE_TGTSHIFT', ts_saved); end
if isempty(yup_saved), setenv('AUSPAC_REBASE_YUP', ''); else, setenv('AUSPAC_REBASE_YUP', yup_saved); end

tag = getenv('NL_TAG'); assert(~isempty(tag), 'nl4_e4a_controls: set NL_TAG');
snap = getenv('NL_SNAP'); if isempty(snap), snap = 'save'; end
outdir = fullfile(repo, 'research', 'model_build/programmes/nonlinear_scope_2026-09-26');
matf = fullfile(outdir, ['nl4_e4a_g_' tag '.mat']);
txtf = fullfile(outdir, ['nl4_e4a_g_' tag '.txt']);

fid = fopen(txtf, 'w');
fprintf(fid, 'nl4_e4a_controls | tag=%s | %s | CWD=%s\n', tag, char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), pwd);
fprintf(fid, 'env AUSPAC_REBASE_MLAUNCH=%s (empty = default, N0 ON)\n', getenv('AUSPAC_REBASE_MLAUNCH'));
fprintf(fid, 'au_ecm_pac_m = %.15g\n', ecm);
fprintf(fid, 'g (default env)                    = %+.15e\n', g);
fprintf(fid, 'g_ygap0 (YGAP=0 + YUP=0, true ybar=0) = %+.15e   (wiring, sec3 item 2(a): must be 0 to 1e-12 when MLAUNCH is ON)\n', g_ygap0);
fprintf(fid, 'g_ygap0_notgt (+ TGTSHIFT=0)        = %+.15e   (must NOT be 0 -- disabling tgtshift breaks the wiring)\n', g_ygap0_notgt);
if isempty(getenv('AUSPAC_REBASE_MLAUNCH')) || strcmp(getenv('AUSPAC_REBASE_MLAUNCH'), '1')
    okwire = abs(g_ygap0) < 1e-12; okbreak = abs(g_ygap0_notgt) >= 1e-12;
    fprintf(fid, 'WIRING (a): |g_ygap0| < 1e-12 : %s\n', string(okwire));
    fprintf(fid, 'WIRING (a), negative half: |g_ygap0_notgt| >= 1e-12 (TGTSHIFT=0 breaks it) : %s\n', string(okbreak));
end
fclose(fid);

S = struct('g', g, 'g_ygap0', g_ygap0, 'g_ygap0_notgt', g_ygap0_notgt, 'ecm', ecm, ...
           'mlaunch', getenv('AUSPAC_REBASE_MLAUNCH'), 'tag', tag);
save(matf, 'S');

if ~strcmp(snap, 'compare')
    fprintf('nl4_e4a_controls: saved tag=%s -> %s\n', tag, matf);
    type(txtf);
else
    ref = getenv('NL_REF'); assert(~isempty(ref), 'nl4_e4a_controls: NL_SNAP=compare needs NL_REF');
    R = load(fullfile(outdir, ['nl4_e4a_g_' ref '.mat'])); R = R.S;
    dg = g - R.g;
    fid2 = fopen(txtf, 'a');
    fprintf(fid2, '\nCOMPARE tag=%s (MLAUNCH=%s) vs ref=%s (MLAUNCH=%s): g %+.15e -> %+.15e, delta g = %+.6e\n', ...
        tag, getenv('AUSPAC_REBASE_MLAUNCH'), ref, R.mlaunch, R.g, g, dg);
    fprintf(fid2, '  C-Q1M bar |delta g| < 1e-10           : %s   (use this reading when MLAUNCH is default/ON in BOTH states)\n', string(abs(dg) < 1e-10));
    fprintf(fid2, '  NEG-1 bar |delta g| >= 1e-10           : %s   (use this reading when MLAUNCH=0 in BOTH states)\n', string(abs(dg) >= 1e-10));
    fprintf(fid2, '  NEG-1 must NOT be within +-10%% of 2.57e-4 (P8): %s (ratio %.4f)\n', ...
        string(abs(abs(dg) - 2.57e-4) / 2.57e-4 >= 0.10), dg / 2.57e-4);
    fclose(fid2);
    fprintf('nl4_e4a_controls: tag=%s vs ref=%s -> delta g %+.6e\n', tag, ref, dg);
    type(txtf);
end

% ================================================================================================
% C-LIVE (spec sec3 item 6), order-independent, on the COMPILED joint's AU_IAD_L line -- run here
% because this script has already forced a fresh `dynare('consumption_joint', ...)` compile above,
% which regenerates model/consumption_joint.mod (build_joint.m, called from run_pilot.m's own
% sequence) reflecting whichever apply-script stage has landed. F3(c): Dynare's aggregation
% reorders operands, so the token order in the SOURCE (imports.mod) is NOT the order in the joint
% -- these three checks are written order-independent for exactly that reason.
% ================================================================================================
jm = fullfile(pwd, 'consumption_joint.mod');   % CWD is auspac/model -- where build_joint.m writes it, NOT auspac root
if isfile(jm)
    jt = fileread(jm);
    m = regexp(jt, "\[blockname='',name='AU_IAD_L'\](.*?;)", 'tokens', 'once');   % the joint's OWN tag form (verified against the compiled consumption_joint.mod)
    fidc = fopen(txtf, 'a');
    if isempty(m)
        fprintf(fidc, '\nC-LIVE: [name=''AU_IAD_L''] not found in the joint -- STOP\n');
        okC1 = false; okC2 = false; okC3 = false;
    else
        eqj = m{1};
        n1 = numel(regexp(eqj, 'mu_iad_c\*AU_HH_COR', 'match')) + numel(regexp(eqj, 'AU_HH_COR\*mu_iad_c', 'match'));
        n2 = numel(regexp(eqj, 'au_iad_lvl0', 'match'));
        n3 = numel(regexp(eqj, '\<w_iad_(c|ibnm|ibm|ih|g|x|ig)\>', 'match'));
        okC1 = (n1 == 1); okC2 = (n2 == 1); okC3 = (n3 == 0);
        fprintf(fidc, '\nC-LIVE (joint AU_IAD_L line, order-independent):\n');
        fprintf(fidc, '  (mu_iad_c*AU_HH_COR | AU_HH_COR*mu_iad_c) occurs %d x (expect 1) : %s\n', n1, string(okC1));
        fprintf(fidc, '  au_iad_lvl0 occurs %d x (expect 1)                               : %s\n', n2, string(okC2));
        fprintf(fidc, '  w_iad_(c|ibnm|ibm|ih|g|x|ig) occurs %d x (expect 0)              : %s\n', n3, string(okC3));
    end
    fprintf(fidc, '  C-LIVE: %s\n', string(okC1 && okC2 && okC3));
    fclose(fidc);
    fprintf('nl4_e4a_controls: C-LIVE %s (see %s)\n', string(okC1 && okC2 && okC3), txtf);
else
    fprintf('nl4_e4a_controls: C-LIVE SKIPPED -- %s not found (joint not yet rebuilt on this stage)\n', jm);
end
