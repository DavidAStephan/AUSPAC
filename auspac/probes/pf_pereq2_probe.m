% pf_pereq2_probe — rule DECISION_RULE_P20.md, PRE-REGISTERED. Rule P19's clause 4 fired: the
% per-equation stopping rule FIXED the solve that killed the ruled flip and BROKE a T = 400 solve
% the infinity-norm rule got right. This probe tests whether that was the PROTOTYPE's own defect.
%
% ⚠ A TWELFTH SUCCESSOR. `pf_pereq_probe.m` and its report are UNTOUCHED. CWD = auspac/model/,
% called BY NAME. ⚠⚠ PROTOTYPE ONLY — nothing in the battery calls pf_solve_pereq /
% pf_solve_ramp_pereq. No default moves, the 1e-10 correctness wall is untouched, nothing adopted.
%
% WHAT P19 MEASURED (all under res_carry = 'hosts'/12, tolrel 1e-13, PESTAR@2T=400):
%   T=200 shocked — THE SOLVE THAT KILLED THE FLIP — infinity-norm NON-CONVERGED at 201 iterations;
%     per-equation CONVERGED in 3 outer bursts at relres 5.528e-16.  ⭑ the debt is payable.
%   T=400 no shock / shocked — infinity-norm reached 5.641e-13; per-equation STALLED at ramp rung
%     T = 250, relres 2.357e-10 / 2.381e-10, worst AU_PQ_O @Q233/234.  ⚠ WORSE than the old rule.
%
% ⚠⚠⚠ THE DIAGNOSIS THIS PROBE TESTS. P19's pf_solve_ramp_pereq applied the 1e-10 target at EVERY
% rung, so each intermediate rung stopped as soon as it was MERELY GOOD ENOUGH and handed the next
% one a WORSE WARM START. `pf_solve_ramp` already knew not to do this — it applies opt.maxit to the
% FINAL RUNG ONLY. P19's copy carried that convention for outer_max and NOT for the target itself.
% This is §1.-111's mechanism running BACKWARDS, in code I wrote one pass earlier.
%
% D-LEGFAIL (rule P16 §2) and D-PEREQ (rule P19 §4) are REFERRED TO, not restated.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_pereq2_probe: CWD must be auspac/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'pf_pereq2_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PF PER-EQUATION STOPPING RULE, PASS 2 (rule DECISION_RULE_P20.md, PRE-REGISTERED)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

T = 200; FP_TOL = 1e-4; FP_MAX = 40; RELWALL = 1e-10; TOLR = 1e-13;
REF_LEGC_N = 1.177e-04;   % shipped LEG C under 'none' (PASS 16 K0 reproduction control)
REF_P19_T400 = 2.357e-10; % P19's stalled hosts T=400 no-shock relres, at rung T=250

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
base = @(cv) struct('tolmode','relative','auxinit',true,'termPE',PS(cv),'tolrel',TOLR);

SOL = {'T=200 no shock','T=200 shocked','T=400 no shock','T=400 shocked'};
cfg = {T,false; T,true; 2*T,false; 2*T,true};

frep('\n§1 THE CORRECTED PROTOTYPE — mid_pereq = 0 (intermediate rungs run to their STALL)\n');
frep('  Final rung judged against pereq = %.0e, unchanged. midmodes = what each INTERMEDIATE rung\n', RELWALL);
frep('  did (P-FF4''s object: if none STALLED, the option changed nothing and P-FF1 is\n');
frep('  uninterpretable).\n');
LEGC = containers.Map();
for cv = {'hosts','none'}
    aa = mkA(cv{1});
    if strcmp(cv{1},'none'), tag = 'P-FF3, the SHIPPED control'; else, tag = 'P-FF1/P-FF2, the ruled convention'; end
    frep('\n  --- res_carry = %s   [%s]\n', cv{1}, tag);
    frep('  %-14s %-16s %6s %12s %12s  %-22s %s\n', 'solve','D-PEREQ','outer','absres','relres','worst (rel)','intermediate rungs');
    OO = cell(4,1); okall = true;
    for s = 1:4
        o = base(cv{1}); if cfg{s,2}, o.shock = true; end
        o.pereq = RELWALL; o.mid_pereq = 0; o.outer_max = 60;
        try
            [ooK, d] = pf_solve_ramp_pereq(cfg{s,1}, aa, o);
            mm = '';
            if isfield(d,'midmodes') && ~isempty(d.midmodes), mm = strjoin(cellstr(d.midmodes), ','); end
            frep('  %-14s %-16s %6d %12.3e %12.3e  %-22s %s', SOL{s}, d.pereq_mode, d.outer, ...
                 d.absres, d.relres, sprintf('%s @Q%d', d.releq, d.relper), mm);
            if isfield(d,'rampfail'), frep('   RAMP DIED AT RUNG T = %g', d.rampfail); end
            frep('\n');
            if strcmp(d.pereq_mode,'CONVERGED'), OO{s} = ooK; else, okall = false; end
        catch ME
            frep('  %-14s ERRORED — %s\n', SOL{s}, ME.message);
            okall = false;
        end
    end
    if okall
        iC = find(strcmp(M_.endo_names, 'AU_HH_COR')); mlP = aa.mlP;
        irfM  = 100*(log(OO{2}.endo_simul(iC, mlP+1:mlP+T)) - log(OO{1}.endo_simul(iC, mlP+1:mlP+T)))';
        irf2v = 100*(log(OO{4}.endo_simul(iC, mlP+1:mlP+T)) - log(OO{3}.endo_simul(iC, mlP+1:mlP+T)))';
        w = 1:round(T/2);
        [mx, qmx] = max(abs(irf2v(w) - irfM(w)));
        hz = mx / max(abs(irfM(w)));
        LEGC(cv{1}) = hz;
        frep('  => LEG C = %.3e (wall 1e-3) : %s, worst at Q%d\n', hz, string(hz < 1e-3), qmx);
        if strcmp(cv{1},'none')
            frep('     vs the shipped %.3e: %.2f%% move (P-FF3 band 5%%) : %s\n', REF_LEGC_N, ...
                 100*abs(hz-REF_LEGC_N)/REF_LEGC_N, string(abs(hz-REF_LEGC_N) <= 0.05*REF_LEGC_N));
        end
    else
        LEGC(cv{1}) = NaN;
        frep('  => LEG C = NaN — NOT a value; at least one of the four is not CONVERGED (above)\n');
    end
end

frep('\n§2 P-FF5 — THE RESTATED NEGATIVE CONTROL\n');
frep('  ⚠ P19''s leg D failed at the FIRST rung (target 1e-30 applied everywhere), so it never\n');
frep('  reached the final-rung path it was meant to control. Restated: mid_pereq = 0 so the ramp\n');
frep('  gets to the final rung, and pereq = 1e-30 there so the final rung cannot pass.\n');
try
    o = base('hosts'); o.shock = true; o.pereq = 1e-30; o.mid_pereq = 0; o.outer_max = 60;
    [~, dNC] = pf_solve_ramp_pereq(T, mkA('hosts'), o);
    mm = ''; if isfield(dNC,'midmodes') && ~isempty(dNC.midmodes), mm = strjoin(cellstr(dNC.midmodes), ','); end
    frep('  D-PEREQ %s at outer %d, relres %.3e; intermediate rungs: %s', dNC.pereq_mode, dNC.outer, dNC.relres, mm);
    if isfield(dNC,'rampfail'), frep('; RAMP DIED AT RUNG T = %g', dNC.rampfail); end
    frep('\n  ⇒ the control FIRES (final rung does not reach 1e-30) : %s\n', ...
         string(~strcmp(dNC.pereq_mode,'CONVERGED')));
    if isfield(dNC,'rampfail') && dNC.rampfail < T
        frep('  ⚠ IT STILL DIED BEFORE THE FINAL RUNG (T = %g < %d) — the restatement did NOT reach\n', dNC.rampfail, T);
        frep('    its object either. Recorded as a control that does not test what it claims.\n');
    end
catch ME
    frep('  NEGATIVE CONTROL ERRORED — %s\n', ME.message);
end

frep('\n§3 STATED LIMITS\n');
frep('  - A PROTOTYPE. Nothing in the battery calls it; this is not the re-pinning pass adoption\n');
frep('    would require, and LEG C here is pf_phase2_probe''s statistic recomputed, not that probe run.\n');
frep('  - outer_max = 60 at the final rung and per intermediate rung; every NON-CONVERGED verdict\n');
frep('    is RELATIVE TO THAT BUDGET.\n');
frep('  - mid_pereq = 0 means an intermediate rung runs to its STALL. A stall is detected as a\n');
frep('    relative move in relres below 1e-3 over a burst, which is a HEURISTIC, not a proof that\n');
frep('    the iterate is at a fixed point.\n');
frep('  - Only two conventions and one horizon pair. The full battery under a per-equation rule is\n');
frep('    UNMEASURED.\n');

h = NaN; n = NaN;
if isKey(LEGC,'hosts'), h = LEGC('hosts'); end
if isKey(LEGC,'none'),  n = LEGC('none');  end
if isfinite(h) && h < 1e-3
    frep('\nPF PER-EQ PROBE 2: MEASURED — CLAUSE 1, the per-equation rule DELIVERS hosts/12 (LEG C %.3e)\n', h);
else
    frep('\nPF PER-EQ PROBE 2: MEASURED — CLAUSE 2, hosts/12 still does NOT deliver LEG C (P19 ref %.3e)\n', REF_P19_T400);
end
fclose(fid);
fprintf('pf_pereq2_probe: report written to %s\n', report);
