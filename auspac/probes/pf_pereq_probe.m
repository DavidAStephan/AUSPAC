% pf_pereq_probe — rule DECISION_RULE_P19.md, PRE-REGISTERED. **PAYING §1.-95's DEBT**: does a
% PER-EQUATION stopping rule converge where the infinity-norm one stalled, and does it deliver the
% ruled `res_carry='hosts'`/12 convention?
%
% ⚠ AN ELEVENTH SUCCESSOR. CWD = auspac/model/, called BY NAME. ⚠⚠ PROTOTYPE ONLY — this probe
% calls the NEW `pf_solve_pereq.m` / `pf_solve_ramp_pereq.m`, which NOTHING IN THE BATTERY CALLS.
% `pf_solve_auspac.m`, `pf_solve_ramp.m` and every battery item are UNTOUCHED. No default moves, the
% 1e-10 correctness wall is untouched, no battery item is re-run, nothing is adopted.
%
% WHAT §1.-115 MEASURED, AND WHY THIS IS THE NEXT THING. The ruled convention flip was killed by the
% SHOCKED PF solves stalling at ramp rung T = 100: `absres` 2.047e-09 against `dynatol.f` 1.526e-09,
% at maxit 201 — WHILE `relres` = 1.346e-11, INSIDE the 1e-10 correctness wall. rule P18's `hosts_real`
% ladder (same session, register §1.-115) then closed course (b) on the SAME obstruction, with the SAME equation (`AU_PQ_O` @Q100)
% stalling even though `hosts_real` DROPS `res_AU_PQ`. So the obstruction is not which residuals are
% carried; it is the stopping rule.
%
% ⚠⚠ WHAT IS NOT YET ESTABLISHED, and legs A and B exist for it: (i) that the stall is a FLOOR
% rather than slow descent — a stall at maxit is equally consistent with both, and the §1.-112
% `t_div` error was exactly this class; (ii) that `perfect_foresight_solver` returns the UPDATED
% path when it stops at maxit without converging. **If (ii) fails, legs C-F are VOID, not failed.**
%
% D-LEGFAIL (rule P16 §2), D-PEREQ and D-FLOOR (rule P19 §4) are REFERRED TO, not restated.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_pereq_probe: CWD must be auspac/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'pf_pereq_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PF PER-EQUATION STOPPING-RULE PROBE (rule DECISION_RULE_P19.md, PRE-REGISTERED)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

T = 200; FP_TOL = 1e-4; FP_MAX = 40; RELWALL = 1e-10; TOLR = 1e-13;
REF_ABSRES = 2.047e-09;   % §1.-115: the stalled absres, hosts/12 @1e-13, rung T=100 shocked
REF_TOLF   = 1.526e-09;   % §1.-115: dynatol.f at that rung
REF_RELRES = 1.346e-11;   % §1.-115: its relres — INSIDE the 1e-10 wall
REF_LEGC_N = 1.177e-04;   % shipped LEG C under 'none' (PASS 16 K0 reproduction)

binfo = build_joint_mce();
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
enames = M_.endo_names; xnames = M_.exo_names; mlB = M_.maximum_lag;
pintxt = fileread(fullfile(fileparts(root), 'auspac', 'ported', 'CURRENT_IRF_PINS.txt'));
tk     = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
shock  = str2double(tk{1});

CFG = struct('hosts', struct('trend',true,'res_carry','hosts','res_window',12), ...
             'none',  struct('res_carry','none', 'trend',true));
AM = containers.Map();
for cv = {'hosts','none'}
    [ik, ivk, exk, lk] = auspac_baseline(2*T, CFG.(cv{1}));
    Bk = zeros(numel(enames), mlB);
    for i = 1:numel(enames), Bk(i,:) = ik{enames{i}}(lk-mlB+1:lk).data; end
    Xk = zeros(2*T, numel(xnames));
    for j = 1:numel(xnames), Xk(:,j) = ivk{xnames{j}}.data; end
    AM(cv{1}) = struct('init',ik,'last',lk,'B',Bk,'X',Xk,'ishk',find(strcmp(exk,'res_AU_I_GAP')));
end
dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');
mkA = @(cv) pf_map_auspac(enames, xnames, AM(cv).init, AM(cv).last, AM(cv).B, AM(cv).X, ...
                        AM(cv).ishk, shock);

% ---- PESTAR per convention, derived ONCE at 2T = 400 (pf_exhibit_setup's doctrine) -------
PS = containers.Map();
for cv = {'hosts','none'}
    aa = mkA(cv{1});
    o0 = struct('tolmode','relative','auxinit',true,'tolrel',TOLR);
    [ooS, dS] = pf_solve_ramp(2*T, aa, o0);
    o1 = o0; o1.guess = ooS.endo_simul;
    [~, dF] = pf_solve_fp(2*T, aa, o1, binfo, FP_TOL, FP_MAX);
    PS(cv{1}) = dF.termPE;
    frep('PESTAR@2T=400 (%s): seed relres %.3e | fp relres %.3e (ok %s, wall %.0e) : %s\n', ...
         cv{1}, dS.relres, dF.relres, string(dF.ok), RELWALL, string(dF.relres < RELWALL));
end
frep('\n');

base = @(cv) struct('tolmode','relative','auxinit',true,'termPE',PS(cv),'tolrel',TOLR);
aH = mkA('hosts'); aN = mkA('none');

% =========================================================================================
frep('§1 LEG A — IS THE STALL A FLOOR, OR SLOW DESCENT? (D-FLOOR, rule P19 §4)\n');
frep('  The §1.-115 stalling solve reproduced directly: hosts/12, tolrel = %.0e, the SHOCKED\n', TOLR);
frep('  ramp to T = 100 (pf_solve_ramp applies opt.maxit to the FINAL rung only, so the T = 50\n');
frep('  rung solves fully and the T = 100 rung is stopped at each budget below).\n');
frep('  §1.-115 reference at maxit 201: absres %.3e, tolf %.3e, relres %.3e\n\n', REF_ABSRES, REF_TOLF, REF_RELRES);
MAXITS = [1 2 4 8 16 32 64 128 201];
frep('  %6s %6s %12s %12s %12s  %s\n', 'maxit', 'ok', 'tolf', 'absres', 'relres', 'worst (rel)');
A = nan(numel(MAXITS), 3);
for m = 1:numel(MAXITS)
    o = base('hosts'); o.shock = true; o.maxit = MAXITS(m);
    try
        [~, d] = pf_solve_ramp(100, aH, o);
        A(m,:) = [d.absres, d.relres, double(d.ok)];
        frep('  %6d %6s %12.3e %12.3e %12.3e  %s @Q%d\n', MAXITS(m), string(d.ok), d.tolf, ...
             d.absres, d.relres, d.releq, d.relper);
    catch ME
        frep('  %6d ERRORED — %s\n', MAXITS(m), ME.message);
    end
end
last3 = A(end-2:end, 1); rel3 = A(end-2:end, 2);
absflat = all(isfinite(last3)) && (max(last3)-min(last3)) <= 0.05*max(last3);
relmoving = all(isfinite(rel3)) && (max(rel3)-min(rel3)) >  0.05*max(rel3);
frep('\n  last three rungs: absres spread %.2f%% (flat if <= 5%%), relres spread %.2f%%\n', ...
     100*(max(last3)-min(last3))/max(last3), 100*(max(rel3)-min(rel3))/max(rel3));
frep('  ⇒ D-FLOOR (absres at a floor WHILE relres still moving) : %s\n', string(absflat && relmoving));
if absflat && ~relmoving
    frep('  ⚠ BOTH are flat — the iterate has stopped moving altogether. That is a STALL of the\n');
    frep('    Newton itself, NOT an absolute-vs-relative normalisation story, and it would make\n');
    frep('    the per-equation rule the WRONG instrument. Recorded, not explained away.\n');
end

% =========================================================================================
frep('\n§2 LEG B — DOES THE ITERATE ADVANCE BETWEEN maxit-CAPPED CALLS? (P19 §2''s assumption)\n');
frep('  If perfect_foresight_solver returns the GUESS unchanged when it stops at maxit, the outer\n');
frep('  loop cannot advance and legs C-F are VOID rather than failed.\n');
voidB = true;
try
    o = base('hosts'); o.shock = true;
    [oo50, d50] = pf_solve_ramp(50, aH, o);                      % a converged rung to start from
    g0 = pf_grow_continue(oo50.endo_simul, aH.mlP, 50, 100, aH.mldP);
    o1 = o; o1.maxit = 1; o1.guess = g0;
    [ooA, dA] = pf_solve_auspac(100, aH, o1);
    o2 = o1; o2.guess = ooA.endo_simul;
    [ooB, dB] = pf_solve_auspac(100, aH, o2);
    dg1 = max(abs(ooA.endo_simul(:) - g0(:)));
    dg2 = max(abs(ooB.endo_simul(:) - ooA.endo_simul(:)));
    frep('  T = 50 rung: %s, relres %.3e (the warm start)\n', string(d50.ok), d50.relres);
    frep('  burst 1 (maxit 1): max|d endo| vs guess   = %.3e | relres %.3e (ok %s)\n', dg1, dA.relres, string(dA.ok));
    frep('  burst 2 (maxit 1): max|d endo| vs burst 1 = %.3e | relres %.3e (ok %s)\n', dg2, dB.relres, string(dB.ok));
    voidB = ~(dg1 > 0);
    frep('  ⇒ the iterate ADVANCES between capped calls : %s\n', string(dg1 > 0));
    if dg2 == 0 && dg1 > 0
        frep('  ⚠ burst 2 moved NOTHING while burst 1 did — the iterate is already at its fixed\n');
        frep('    point for this budget. Reported; it bounds what any outer loop can achieve.\n');
    end
catch ME
    frep('  LEG B ERRORED — %s\n', ME.message);
end
if voidB
    frep('\n⚠⚠ RULE P19 CLAUSE 1: P-EE2 FAILS. LEGS C-F ARE **VOID**, NOT FAILED — the outer-loop\n');
    frep('   design is not implementable through this interface. Reported and stopped.\n');
    frep('\nPF PER-EQ PROBE: VOID — the iterate does not advance between maxit-capped calls\n');
    fclose(fid); fprintf('pf_pereq_probe: report written to %s\n', report); return
end

% =========================================================================================
frep('\n§3 LEG C — THE PROTOTYPE on the solve that stalled, and LEG D its NEGATIVE CONTROL\n');
frep('  %-28s %-16s %6s %12s %12s\n', 'leg', 'D-PEREQ', 'outer', 'absres', 'relres');
CD = {'C prototype  (target 1e-10)', RELWALL, 60; ...
      'D neg control(target 1e-30)', 1e-30,   60};
for k = 1:2
    o = base('hosts'); o.shock = true; o.pereq = CD{k,2}; o.outer_max = CD{k,3};
    try
        [~, d] = pf_solve_ramp_pereq(100, aH, o);
        frep('  %-28s %-16s %6d %12.3e %12.3e\n', CD{k,1}, d.pereq_mode, d.outer, d.absres, d.relres);
        if k == 1
            frep('      descent path (outer, absres, relres), every burst:\n');
            for r = 1:size(d.hist,1)
                frep('        %3d  %11.3e  %11.3e  dynare_ok %d\n', d.hist(r,1), d.hist(r,2), d.hist(r,3), d.hist(r,4));
            end
        end
    catch ME
        frep('  %-28s ERRORED — %s\n', CD{k,1}, ME.message);
    end
end

% =========================================================================================
frep('\n§4 LEG E — THE PAYOFF: all FOUR solves under hosts/12 via the per-equation rule, then LEG C\n');
frep('  ⚠ FOUR, not one — §1.-115''s own lesson: a predicate over one solve cannot license an\n');
frep('  item that needs four.\n');
SOL = {'T=200 no shock','T=200 shocked','T=400 no shock','T=400 shocked'};
cfg = {T,false; T,true; 2*T,false; 2*T,true};
for cv = {'hosts','none'}
    aa = mkA(cv{1});
    if strcmp(cv{1},'none'), tag = 'LEG F, the SHIPPED control'; else, tag = 'LEG E, the ruled convention'; end
    frep('\n  --- res_carry = %s   [%s]\n', cv{1}, tag);
    frep('  %-14s %-16s %6s %12s %12s  %s\n', 'solve','D-PEREQ','outer','absres','relres','worst (rel)');
    OO = cell(4,1); okall = true;
    for s = 1:4
        o = base(cv{1}); if cfg{s,2}, o.shock = true; end
        o.pereq = RELWALL; o.outer_max = 60;
        try
            [ooK, d] = pf_solve_ramp_pereq(cfg{s,1}, aa, o);
            frep('  %-14s %-16s %6d %12.3e %12.3e  %s @Q%d', SOL{s}, d.pereq_mode, d.outer, ...
                 d.absres, d.relres, d.releq, d.relper);
            if isfield(d,'rampfail'), frep('   RAMP DIED AT RUNG T = %g', d.rampfail); end
            frep('\n');
            if strcmp(d.pereq_mode,'CONVERGED'), OO{s} = ooK; else, okall = false; end
        catch ME
            frep('  %-14s ERRORED — %s\n', SOL{s}, ME.message);
            okall = false;
        end
    end
    if okall
        iC  = find(strcmp(M_.endo_names, 'AU_HH_COR'));
        mlP = aa.mlP;
        irfM  = 100*(log(OO{2}.endo_simul(iC, mlP+1:mlP+T)) - log(OO{1}.endo_simul(iC, mlP+1:mlP+T)))';
        irf2v = 100*(log(OO{4}.endo_simul(iC, mlP+1:mlP+T)) - log(OO{3}.endo_simul(iC, mlP+1:mlP+T)))';
        w = 1:round(T/2);
        [mx, qmx] = max(abs(irf2v(w) - irfM(w)));
        hz = mx / max(abs(irfM(w)));
        frep('  => LEG C = %.3e (wall 1e-3) : %s, worst at Q%d\n', hz, string(hz < 1e-3), qmx);
        if strcmp(cv{1},'none')
            frep('     vs the shipped %.3e under the infinity-norm rule: %.2f%% move (P-EE6 band 5%%)\n', ...
                 REF_LEGC_N, 100*abs(hz-REF_LEGC_N)/REF_LEGC_N);
        end
    else
        frep('  => LEG C = NaN — NOT a value; at least one of the four is not CONVERGED (above)\n');
    end
end

frep('\n§5 STATED LIMITS\n');
frep('  - A PROTOTYPE. Nothing in the battery calls pf_solve_pereq/pf_solve_ramp_pereq, and this\n');
frep('    probe is NOT the re-pinning pass adopting them would require.\n');
frep('  - outer_max = 60, inner = 1. A NON-CONVERGED verdict is RELATIVE TO THAT BUDGET and is\n');
frep('    never a claim that no Newton could get there.\n');
frep('  - The inner Dynare wall is held LOOSE (tolrel 1e-11) on purpose, so it is not the binding\n');
frep('    stop inside a burst. That is the device, and it is also a confound to name: a loose\n');
frep('    inner wall means Dynare may declare success early within a burst.\n');
frep('  - LEG C here is pf_phase2_probe''s statistic recomputed, not that probe re-run. The full\n');
frep('    battery under a per-equation rule is UNMEASURED.\n');
frep('  - res_window is 12 throughout; window 1 is a different configuration (rule P16 §0.3).\n');
fclose(fid);
fprintf('pf_pereq_probe: report written to %s\n', report);
