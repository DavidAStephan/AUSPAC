% nl6_c1b_controls -- ROW NL6-C1b controls (SPEC_NL6-C.md, sec3 C-NL6-4 block-side / C-NL6-6, sec2 C1b no-shock
% bounds). POST-BUILD (apply_NL6C1b.py already applied to dd_twin), R0, T=200, CWD dd_twin/model. Same shock/
% snapshot mechanics as nl5_d3_controls.m / nl_baseline_snap.m.
%
% ⚠ NEEDS A PRE-BUILD REFERENCE, WHICH THIS SCRIPT DOES NOT AND MUST NOT CREATE (it can only run AFTER the row
% is applied, by which time "before" no longer exists on disk). Before applying apply_NL6C1b.py, from dd_twin/model:
%
%     NL_TAG=NL6C1bpre NL_SNAP=save matlab -batch "nl_baseline_snap"
%
% (nl_baseline_snap.m's own V list was extended by this row, ROW NL6-C1b, to add AU_NFA_GDP/AU_TB_GAP/AU_S_GAP --
% already landed in that file, NOT part of apply_NL6C1b.py's sentinel-gated dd_twin edits, since nl_baseline_snap.m
% is a research/ script, not a dd_twin one.) This writes
% research/model_build/programmes/nonlinear_scope_2026-09-26/nl_snap_NL6C1bpre.mat. If that file is missing, this script prints the
% instruction above and STOPS rather than inventing a "before" state.
%
% C-NL6-4 (SPEC_NL6-C.md sec6.1, restated): the two positive block-side counts are on blocks/financial.mod
% CODE LINES (comments stripped) -- this row's own share is "AU_SHE_X*(1 - exp(AU_X_GAP))" occurring 1x.
% "AU_YEN(-1)/AU_YEN occurs 2x" is a C1c-only count -- AU_YEN is ALREADY endogenous today (identities/model.inc's
% own nominal-GDP identity, cherrypicked into consumption_joint.mod; Dynare's aggregate.m promotes any name that
% is the LHS of an equation anywhere in the merged model to endogenous, overriding any block's OWN local varexo
% declaration of it -- financial.mod's new AU_SHE_X/AU_SHE_M are the SAME class, see the apply script). What C1c
% ADDS is a NEW occurrence of the literal substring "AU_YEN(-1)/AU_YEN" inside financial.mod's AU_NFA_GDP law,
% not AU_YEN's first equation. Not tested here; likewise the joint-side "AU_NFA_GDP(-1)*au_theta_nfa" count is
% C1c's, not C1b's -- SPEC_NL6-C.md sec6.1 is explicit that these are separate checks and this script only owns
% the one row it controls.
%
% C-NL6-6 (TB_GAP residual identically zero over the forward projection): res_AU_TB_GAP is UNCHANGED by this
% row (the third, untouched line of the AU_TB_GAP equation -- apply_NL6C1b.py's own edit note), so it is fed
% as an exogenous residual and MUST read exactly zero on every no-shock forward quarter, exactly as it did
% before this row (financial.m's ROW 3.7 history construction, R36: "each residual is solved by
% calibrateresiduals on history and is zero on every forward path").
%
% C1b no-shock bounds (SPEC_NL6-C.md sec2 "C1b: No-shock"): |Delta YER| < 0.005 %, |Delta U_GAP| < 0.002 pp,
% |Delta NFA| < 0.1 pp, comparing this row's own no-shock R0 baseline against the NL6C1bpre reference -- the
% SAME nl_baseline_snap.m idiom nl2_a3_t0.m / nl5_d2_controls.m already use, so "nothing moved" and "the edit
% was never applied" are told apart (sec2's own point: "An unapplied edit would give the same 'nothing moved',
% so C-NL6-4 and the mod_sha1 change separate the two").
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'nl6_c1b_controls: CWD must be dd_twin/model');
root = fileparts(pwd); repo = fileparts(root);
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_ %#ok<NUSED>
T = 200;
out = fullfile(repo, 'research', 'model_build/programmes/nonlinear_scope_2026-09-26', 'nl6_c1b_controls.txt');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid));
frep = @(varargin) fprintf(fid, varargin{:});
frep('nl6_c1b_controls | %s | R0 | T=%d | CWD=%s\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), T, pwd);

% ================================================================================================
% CONTROL C-NL6-4 (block-side, C1b's own share): blocks/financial.mod, CODE LINES ONLY.
% ================================================================================================
finmod = fullfile(root, 'blocks', 'financial.mod');
assert(isfile(finmod), 'nl6_c1b_controls: %s not found', finmod);
src = fileread(finmod);
codelines = regexprep(strsplit(src, newline), '//.*', '');
code = strjoin(codelines, newline);
target = 'AU_SHE_X*(1 - exp(AU_X_GAP))';
n_target = numel(strfind(code, target));
frep('\nCONTROL C-NL6-4 (block-side, blocks/financial.mod, code lines only):\n');
frep('  ''%s'' occurs %d x (expect 1)\n', target, n_target);
okC4 = (n_target == 1);
frep('  C-NL6-4 (C1b share): %s\n', string(okC4));
frep('  NOT TESTED HERE (C1c-only, SPEC_NL6-C.md sec6.1): ''AU_YEN(-1)/AU_YEN'' (expect 2x once C1c lands) and\n');
frep('  the joint-side ''AU_NFA_GDP(-1)*au_theta_nfa'' -> 0x count (C1c''s own row, not C1b''s).\n');
if ~okC4
    error('nl6_c1b_controls: CONTROL C-NL6-4 FAILED -- see %s', out);
end

% ================================================================================================
% dynare compile, R0 no-shock baseline.
% ================================================================================================
[~, sha] = system('git hash-object consumption_joint.mod');
frep('\nconsumption_joint.mod %s -- must differ from the record''s pre-row sha (SPEC_NL6-C.md sec2: mod_sha1\n', strtrim(sha));
frep('changes for C1b and C1c, not for C2).\n');
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[initB, innov0B, exonB, lastB] = twin_baseline(T);
s0 = simul_backward_model(initB, T, innov0B);
rs = (lastB+1):(lastB+T);

% ================================================================================================
% CONTROL C-NL6-6 (TB_GAP residual identically zero over the forward projection, this row's object).
% ================================================================================================
frep('\nCONTROL C-NL6-6 (TB_GAP residual identically zero, forward projection, R0):\n');
ii = find(strcmp(exonB, 'res_AU_TB_GAP'), 1);
assert(~isempty(ii), 'nl6_c1b_controls: res_AU_TB_GAP not an exogenous of the backward model');
resfwd = innov0B.data(:, ii);   % innov0B is ALREADY the T-period FORWARD-ONLY exogenous panel (nl5_t0.m's own
                                 % precedent: X1 = innov0B.data has exactly T rows, matched against shape_of(...,T))
maxabs = max(abs(resfwd));
frep('  max|res_AU_TB_GAP| over Q1-Q%d = %.3e (must be exactly 0)\n', T, maxabs);
okC6 = (maxabs == 0);
frep('  C-NL6-6: %s\n', string(okC6));
if ~okC6
    error('nl6_c1b_controls: CONTROL C-NL6-6 FAILED -- res_AU_TB_GAP is not identically zero on the projection; see %s', out);
end

% ================================================================================================
% C1b no-shock bounds vs the NL6C1bpre reference (nl_baseline_snap.m idiom).
% ================================================================================================
frep('\nC1b NO-SHOCK BOUNDS (SPEC_NL6-C.md sec2): |Delta YER| < 0.005 %%, |Delta U_GAP| < 0.002 pp, |Delta NFA| < 0.1 pp\n');
ref = fullfile(repo, 'research', 'model_build/programmes/nonlinear_scope_2026-09-26', 'nl_snap_NL6C1bpre.mat');
if ~isfile(ref)
    frep('  PRE-BUILD REFERENCE NOT FOUND at %s\n', ref);
    frep('  This script CANNOT invent a "before" state after the row has landed. Before applying apply_NL6C1b.py,\n');
    frep('  from dd_twin/model, run:\n');
    frep('      NL_TAG=NL6C1bpre NL_SNAP=save matlab -batch "nl_baseline_snap"\n');
    frep('  (nl_baseline_snap.m''s V list already carries AU_NFA_GDP/AU_TB_GAP/AU_S_GAP, ROW NL6-C1b.) Re-run this\n');
    frep('  script once that file exists. STOPPING -- printed instructions, not run.\n');
    fprintf('nl6_c1b_controls: pre-build reference missing -- see %s for the exact command\n', out);
else
    R = load(ref); Rs = R.S;
    Sn = struct(); Vn = {'AU_YER', 'AU_U_GAP', 'AU_NFA_GDP'};
    okv = true;
    for k = 1:numel(Vn)
        if ~isfield(Rs, Vn{k})
            frep('  reference %s is missing field %s -- was it saved BEFORE nl_baseline_snap.m''s V list was\n', ref, Vn{k});
            frep('  extended by ROW NL6-C1b? Re-save it and re-run. STOPPING.\n');
            okv = false;
        else
            Sn.(Vn{k}) = s0.(Vn{k})(rs).data;
        end
    end
    if okv
        dYER = 100*(log(Sn.AU_YER) - log(Rs.AU_YER));      % %% level, log-diff (nl_baseline_snap.m's own convention for a positive level)
        dU   = Sn.AU_U_GAP - Rs.AU_U_GAP;                  % pp, already a gap
        dNFA = Sn.AU_NFA_GDP - Rs.AU_NFA_GDP;               % pp, already PERCENT-of-GDP
        [mY, iY] = max(abs(dYER)); [mU, iU] = max(abs(dU)); [mN, iN] = max(abs(dNFA));
        frep('  max|Delta YER|   = %.6f %% at Q%d  (bound 0.005): %s\n', mY, iY, string(mY < 0.005));
        frep('  max|Delta U_GAP| = %.6f pp at Q%d (bound 0.002): %s\n', mU, iU, string(mU < 0.002));
        frep('  max|Delta NFA|   = %.6f pp at Q%d (bound 0.100): %s\n', mN, iN, string(mN < 0.100));
        okB = (mY < 0.005) && (mU < 0.002) && (mN < 0.100);
        frep('  C1b no-shock bounds: %s\n', string(okB));
        if ~okB
            frep('  FAILED -- a SPEC_NL6-C.md sec2 no-shock bound miss; report and let the principal adjudicate\n');
            frep('  against sec4''s kill clauses rather than reverting here (this is a controls script, not a gate).\n');
        end
    end
end

fprintf('nl6_c1b_controls -> %s\n', out);
