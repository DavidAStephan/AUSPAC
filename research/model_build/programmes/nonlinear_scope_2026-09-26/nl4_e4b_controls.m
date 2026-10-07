% nl4_e4b_controls -- ROW NL4-E4b controls C-LIVE, C-LAUNCH, C-NS, C-CARRY, C-W3
% (SPEC_NL4-E4b_AMENDMENT.md sec1 item 6 / sec3 items 3-4,6-9). CWD auspac/model, called BY NAME,
% R0 ONLY (F6: HY-S/C-HY are lr_probe.m's own arms, run separately per the amendment's per-row
% gate list; this script never touches HY/MCE). Never `run()` this file; it forces its own fresh
% `dynare('consumption_joint', ...)` compile, matching nl4_e4a_controls.m's own idiom.
%
% USAGE (CWD auspac/model):
%   NL_TAG=<name> [NL_SNAP=save|compare] [NL_REF=<name>] matlab -batch "nl4_e4b_controls"
%   NL_SNAP defaults to 'save'. Call ONCE on the PRE tree (before apply_NL4E4b.py --root <real
%   auspac> runs) with NL_SNAP=save NL_TAG=E4bpre -- this is the ONLY call that can read C-LAUNCH's
%   pre state, because before the build AU_LOWE_R_* do not exist as compiled endogenous names, so
%   only `last`/`dates(1)` (scalars every build carries) are saved, never the R-vector itself. Call
%   AGAIN on the POST tree with NL_SNAP=compare NL_REF=E4bpre to score C-LAUNCH, C-NS and C-CARRY;
%   C-LIVE and the disclosure-only C-W3 run on every call once the joint compiles (SKIPPED with a
%   clear message before the row is built).
%
% Per-run output: research/model_build/programmes/nonlinear_scope_2026-09-26/evidence_E4b/controls_<NL_TAG>.txt
% (the task's own required path -- NOT nl4_e4a_controls.m's flat research/ layout).
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'nl4_e4b_controls: CWD must be auspac/model');
root = fileparts(pwd); repo = fileparts(root);
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'blocks'));
global M_ options_ %#ok<NUSED>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;

tag = getenv('NL_TAG'); assert(~isempty(tag), 'nl4_e4b_controls: set NL_TAG');
snap = getenv('NL_SNAP'); if isempty(snap), snap = 'save'; end
outdir = fullfile(repo, 'research', 'model_build/programmes/nonlinear_scope_2026-09-26', 'evidence_E4b');
if ~isfolder(outdir), mkdir(outdir); end
txtf = fullfile(outdir, ['controls_' tag '.txt']);
matf = fullfile(outdir, ['controls_' tag '.mat']);
fid = fopen(txtf, 'w');
fprintf(fid, 'nl4_e4b_controls | tag=%s | %s | CWD=%s\n', tag, char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), pwd);
[~, sha] = system('git hash-object consumption_joint.mod'); fprintf(fid, 'consumption_joint.mod %s\n', strtrim(sha));

% ================================================================================================
% C-LIVE (amendment sec1 item 6 / sec3 item 3, P3): order-independent token counts on the
% COMPILED joint's OWN AU_PI_AU line and the four AU_LOWE_R_* lines (Dynare's aggregation can
% reorder operands, F3(c)'s lesson from the E4a build -- this is exactly why it is written
% order-independent rather than trusting the source's own token order).
% ================================================================================================
jm = fullfile(pwd, 'consumption_joint.mod');   % CWD is auspac/model -- where build_joint.m writes it
okC_live = false;
if isfile(jm)
    jt = fileread(jm);
    m = regexp(jt, "\[blockname='',name='AU_PI_AU'\](.*?;)", 'tokens', 'once');
    if isempty(m)
        m = regexp(jt, "\[name='AU_PI_AU'\](.*?;)", 'tokens', 'once');   % fallback tag form
    end
    if isempty(m)
        fprintf(fid, '\nC-LIVE: [name=''AU_PI_AU''] not found in the joint -- STOP\n');
    else
        eqj = m{1};
        n_log = numel(regexp(eqj, 'log\(', 'match'));
        n_exp = numel(regexp(eqj, 'exp\(', 'match'));
        n_r = struct();
        for rj = {'FOOD','EN','RENT','CORE'}
            n_r.(rj{1}) = numel(regexp(eqj, ['AU_LOWE_R_' rj{1} '\(-1\)'], 'match'));
        end
        n_old = numel(regexp(eqj, 'AU_PI_AU_FOOD\*au_cpi_w_food', 'match')) + numel(regexp(eqj, 'au_cpi_w_food\*AU_PI_AU_FOOD', 'match'));
        okC_live = (n_log == 1) && (n_exp == 4) && (n_r.FOOD == 1) && (n_r.EN == 1) && (n_r.RENT == 1) && (n_r.CORE == 1) && (n_old == 0);
        rlines_ok = true;
        for rj = {'FOOD','EN','RENT','CORE'}
            hasline = ~isempty(regexp(jt, ['\[.*name=''AU_LOWE_R_' rj{1} '''\]'], 'once'));
            rlines_ok = rlines_ok && hasline;
            fprintf(fid, '  [name=''AU_LOWE_R_%s''] line exists : %s\n', rj{1}, string(hasline));
        end
        fprintf(fid, '\nC-LIVE (joint AU_PI_AU line, order-independent):\n');
        fprintf(fid, '  log( occurs %d x (expect 1)                          : %s\n', n_log, string(n_log == 1));
        fprintf(fid, '  exp( occurs %d x (expect 4)                          : %s\n', n_exp, string(n_exp == 4));
        fprintf(fid, '  AU_LOWE_R_FOOD(-1)/EN(-1)/RENT(-1)/CORE(-1) each 1x  : %s\n', string(n_r.FOOD==1 && n_r.EN==1 && n_r.RENT==1 && n_r.CORE==1));
        fprintf(fid, '  retired-form token occurs %d x (expect 0)           : %s\n', n_old, string(n_old == 0));
        okC_live = okC_live && rlines_ok;
        fprintf(fid, '  C-LIVE: %s\n', string(okC_live));
    end
else
    fprintf(fid, '\nC-LIVE SKIPPED -- %s not found (joint not yet rebuilt on this stage)\n', jm);
end

% ================================================================================================
% C-LAUNCH (sec3 item 4, F2's implementation): [init,~,~,last] = auspac_baseline(T) pre and post.
% Requires: last unchanged; init.dates(1) unchanged; max_j |init.AU_LOWE_R_j(last)| <= 1e-12.
% Negative: the same read at last-1 exceeds 1e-8 (the base is launch-zero, NOT last-1-zero).
% ================================================================================================
T = 4;   % only the launch STATE is read; no forward simulation needed for C-LAUNCH
[initC, ~, ~, lastC] = auspac_baseline(T);
S = struct('tag', tag, 'last', lastC, 'dates1', initC.dates(1));
have_lowe = all(ismember({'AU_LOWE_R_FOOD','AU_LOWE_R_EN','AU_LOWE_R_RENT','AU_LOWE_R_CORE'}, initC.name));
if have_lowe
    rj_last  = [initC.AU_LOWE_R_FOOD(lastC).data, initC.AU_LOWE_R_EN(lastC).data, initC.AU_LOWE_R_RENT(lastC).data, initC.AU_LOWE_R_CORE(lastC).data];
    rj_lastm1 = [initC.AU_LOWE_R_FOOD(lastC-1).data, initC.AU_LOWE_R_EN(lastC-1).data, initC.AU_LOWE_R_RENT(lastC-1).data, initC.AU_LOWE_R_CORE(lastC-1).data];
    S.rj_last = rj_last; S.rj_lastm1 = rj_lastm1;
    fprintf(fid, '\nC-LAUNCH (post state): last=%s dates(1)=%s max|R(last)|=%.3e (bar 1e-12) : %s\n', ...
        char(lastC), char(initC.dates(1)), max(abs(rj_last)), string(max(abs(rj_last)) <= 1e-12));
    fprintf(fid, '  NEGATIVE (same read at last-1): max|R(last-1)|=%.3e (must exceed 1e-8) : FIRES=%s\n', ...
        max(abs(rj_lastm1)), string(max(abs(rj_lastm1)) > 1e-8));
else
    fprintf(fid, '\nC-LAUNCH (pre state, F2): AU_LOWE_R_* not yet compiled -- saving only last=%s dates(1)=%s\n', char(lastC), char(initC.dates(1)));
end

% ================================================================================================
% C-NS (sec3 item 7): the R0 no-shock path, T=200. wedge(t) = AU_PI_AU(t) - Sum w_j*pi_j(t) (the
% retired linear form, recomputed from the compiled joint's OWN component series so this control is
% independent of prices.m's internal lw_lin). Bar: max|wedge| >= 1.145e-4 %/q (half T0's history
% no-shock max, nl4_e4_t0.txt). Negative (disclosed, not re-run here): 0 on the PRE tree, since the
% retired linear form and the Lowe form are identical whenever no AU_LOWE_R_* history exists yet.
% ================================================================================================
TNS = 200;
[initB, innov0B, ~, lastB] = auspac_baseline(TNS);
s0 = simul_backward_model(initB, TNS, innov0B);
rs = (lastB+1):(lastB+TNS);
okC_ns = false; wedge_max = NaN;
if have_lowe && all(ismember({'AU_PI_AU','AU_PI_AU_FOOD','AU_PI_AU_EN','AU_PI_AU_CORE','AU_PIBAR','AU_PI_Q_DW'}, s0.name))
    pv = @(n) M_.params(find(strcmp(M_.param_names, n), 1));
    wfood = pv('au_cpi_w_food'); wen = pv('au_cpi_w_en'); wrent = pv('au_cpi_w_rent'); wcore = 1 - wfood - wen - wrent;
    lin = wfood*s0.AU_PI_AU_FOOD(rs).data + wen*s0.AU_PI_AU_EN(rs).data ...
        + wrent*(s0.AU_PIBAR(rs).data + s0.AU_PI_Q_DW(rs).data) + wcore*s0.AU_PI_AU_CORE(rs).data;
    wedge = s0.AU_PI_AU(rs).data - lin;
    wedge_max = max(abs(wedge));
    okC_ns = wedge_max >= 1.145e-4;
    fprintf(fid, '\nC-NS (R0 no-shock, T=%d): max|AU_PI_AU - Sum w*pi_j| = %.6e %%/q (floor 1.145e-4) : %s\n', TNS, wedge_max, string(okC_ns));
else
    fprintf(fid, '\nC-NS SKIPPED -- AU_LOWE_R_* / component series not compiled (pre-build state)\n');
end
S.wedge_max = wedge_max;

% ================================================================================================
% C-CARRY (sec3 item 9 / F1 disclosure): default-path res_AU_PQ_C == 0 exactly on the projection
% (F1: auspac_baseline.m:272 res_carry='rebase' default, :148 zeroes every res_*). Under
% AUSPAC_RES_CARRY=hosts the SAME projection carries a window mean; this prints both readings.
% ================================================================================================
if ismember('res_AU_PQ_C', initB.name)
    respqc = initB.res_AU_PQ_C(rs).data;
    default_zero = all(respqc == 0);
    fprintf(fid, '\nC-CARRY (env AUSPAC_RES_CARRY=%s): res_AU_PQ_C on the projection: all==0 : %s (max|.|=%.3e)\n', ...
        getenv('AUSPAC_RES_CARRY'), string(default_zero), max(abs(respqc)));
    if have_lowe && exist('wedge', 'var')
        fprintf(fid, '  disclosure (F1): under AUSPAC_RES_CARRY=hosts the carried window mean would move by approximately -mean(Delta J) over the carry window (not independently re-derived here; C-NS''s own wedge series is the DIRECT reading)\n');
    end
else
    fprintf(fid, '\nC-CARRY SKIPPED -- res_AU_PQ_C not found on this dseries\n');
end

% ================================================================================================
% C-W3 (sec3 item 9, disclosure only): per-host epsilon read from the gate's OWN
% pf_gates_auspac_report.txt (E(M)/E(L1)/E(L2)), if a battery has already regenerated it on this
% tree. Not computed independently here -- this is a READ of the gate's own printed numbers, on
% the amendment's own instruction ("C-W3: ... disclosure only").
% ================================================================================================
rep = fullfile(root, 'gates', 'pf_gates_auspac_report.txt');
if isfile(rep)
    rt = fileread(rep);
    hostlines = regexp(rt, '(?m)^\s*(AU_\w+)\s+ec\s+[\d.]+\s+rho1\s+([\d.]+)\s+rho2\s+([\d.]+)\s+E\(M\)\s+([\d.eE+-]+)\s+E\(L1\)\s+([\d.eE+-]+)\s+E\(L2\)\s+([\d.eE+-]+)', 'tokens');
    fprintf(fid, '\nC-W3 (disclosure only, read from %s):\n', rep);
    for hli = 1:numel(hostlines)   % explicit index, not a cell-array for-loop (avoids the
                                   % row/column-iteration ambiguity of `for x = some_1xN_cell`)
        h = hostlines{hli};
        fprintf(fid, '  %-10s rho1=%s rho2=%s E(M)=%s E(L1)=%s E(L2)=%s\n', h{1}, h{2}, h{3}, h{4}, h{5}, h{6});
    end
    if isempty(hostlines)
        fprintf(fid, '  (no W3E-R host lines matched the report''s current format -- read it by hand)\n');
    end
else
    fprintf(fid, '\nC-W3 SKIPPED -- %s not found (no battery has run on this tree yet)\n', rep);
end

if strcmp(snap, 'compare')
    ref = getenv('NL_REF'); assert(~isempty(ref), 'nl4_e4b_controls: NL_SNAP=compare needs NL_REF');
    R = load(fullfile(outdir, ['controls_' ref '.mat'])); R = R.S;
    okC_launch_last = isequal(lastC, R.last);
    okC_launch_dates1 = isequal(initC.dates(1), R.dates1);
    fprintf(fid, '\nC-LAUNCH COMPARE vs ref=%s: last unchanged : %s ; dates(1) unchanged : %s\n', ...
        ref, string(okC_launch_last), string(okC_launch_dates1));
end

fclose(fid);
save(matf, 'S');
fprintf('nl4_e4b_controls: tag=%s -> %s\n', tag, txtf);
type(txtf);
