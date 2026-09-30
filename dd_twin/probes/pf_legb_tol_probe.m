% pf_legb_tol_probe — PASS 5 (rule DECISION_RULE_O.md, PRE-REGISTERED). IS LEG B's FAILURE A
% STOPPING RULE OR THE SOLUTION?
%
% PASS 4 pinned the pinned record (it worked — the staged-attribution rows came out BIT-IDENTICAL)
% and the flip then delivered WALL T7 -0.00507 PASS, parity 2 / cutover / pilot gate / PF phase-0 /
% PF E2/E3 all green, every parity-1 sign wall intact, and PF LEG C IMPROVED 1.177e-04 -> 7.539e-05.
% It was killed by ONE leg: LEG B, PF solution accuracy, relres 5.153e-10 against a 1e-10 wall — in
% 4 iterations, with the ABSOLUTE residual passing comfortably (3.607e-09 vs a derived 2.582e-08).
%
% §1.-95's doctrine says dynatol.f is a STOPPING rule and d.relres is the CORRECTNESS test, so LEG B
% failing means the Newton STOPPED before correctness was reached — and tightening a stopping rule
% is the OPPOSITE of widening a wall.
% ⚠ BUT THE GAP IS 10^6, NOT A MARGIN: the shipped baseline reaches 5.252e-16 and the convention
% 5.153e-10. That is not the look of a solve stopped one iteration early, and the honest alternative
% is that the carried residuals leave the stacked system WORSE CONDITIONED, in which case no
% stopping rule reaches the wall. Which it is, is the whole content of this probe.
%
% ⚠ NO RE-FLIP IN THIS PASS, whatever the outcome — a third flip attempt is not licensed by a
% diagnostic. Report-only; the default stays 'none'.
% CWD = dd_twin/model/, called BY NAME (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'pf_legb_tol_probe: CWD must be dd_twin/model');
root   = fileparts(pwd);
report = fullfile(root, 'probes', 'pf_legb_tol_probe_report.txt');
fid = fopen(report, 'w'); frep = @(varargin) fprintf(fid, varargin{:});
frep('dd-twin PF LEG-B TOLERANCE PROBE (§1.-107 PASS 5; rule DECISION_RULE_O.md, PRE-REGISTERED)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

T = 200; RELWALL = 1e-10; SHIPPED = 5.252e-16; KILLED = 5.153e-10;
binfo = build_joint_mce(); %#ok<NASGU>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
enames = M_.endo_names; xnames = M_.exo_names; mlB = M_.maximum_lag;
pintxt = fileread(fullfile(fileparts(root), 'dd_twin', 'ported', 'CURRENT_IRF_PINS.txt'));
tk     = regexp(pintxt, '100bp eps_i[^=\n]*=\s*([0-9.]+)/q', 'tokens', 'once');
shock  = str2double(tk{1});

BASE = {'none', struct('res_carry','none', 'trend', true); 'hosts/12', struct('trend', true, 'res_carry','hosts','res_window',12)};
A = cell(2,1);
for k = 1:2
    [ik, ivk, exk, lk] = twin_baseline(2*T, BASE{k,2});
    Bk = zeros(numel(enames), mlB);
    for i = 1:numel(enames), Bk(i,:) = ik{enames{i}}(lk-mlB+1:lk).data; end
    Xk = zeros(2*T, numel(xnames));
    for j = 1:numel(xnames), Xk(:,j) = ivk{xnames{j}}.data; end
    A{k} = struct('init',ik,'last',lk,'B',Bk,'X',Xk,'ishk',find(strcmp(exk,'res_AU_I_GAP')));
end
dynare('consumption_joint_mce', 'nopreprocessoroutput', 'notime');

TOLS = [1e-12 1e-13 1e-14 1e-15];
LEGS = [{1, 1e-12}; num2cell([repmat(2, numel(TOLS), 1), TOLS(:)])];
R = repmat(struct('base','','tolrel',0,'relres',NaN,'absres',NaN,'tolf',NaN,'iter',NaN,'err',''), size(LEGS,1), 1);
for k = 1:size(LEGS,1)
    b = LEGS{k,1}; tr = LEGS{k,2};
    R(k).base = BASE{b,1}; R(k).tolrel = tr;
    try
        a = pf_map_twin(enames, xnames, A{b}.init, A{b}.last, A{b}.B, A{b}.X, A{b}.ishk, shock);
        [~, d] = pf_solve_ramp(T, a, struct('tolmode','relative','auxinit',true,'tolrel',tr));
        R(k).relres = d.relres; R(k).absres = d.absres; R(k).tolf = d.tolf;
        if isfield(d,'iter'), R(k).iter = d.iter; end
    catch ME
        R(k).err = ME.message;
    end
end

frep('§1 THE LEGS — LEG B''s own call, pf_solve_ramp(T = %d, ., tolmode ''relative'', auxinit)\n\n', T);
frep('  %-9s %9s %12s %12s %12s %7s %7s\n', 'baseline','tolrel','dynatol.f','relres','absres','iter','< wall');
for k = 1:numel(R)
    if isempty(R(k).err)
        frep('  %-9s %9.0e %12.3e %12.3e %12.3e %7g %7s\n', R(k).base, R(k).tolrel, R(k).tolf, ...
             R(k).relres, R(k).absres, R(k).iter, string(isfinite(R(k).relres) && R(k).relres < RELWALL));
    else
        frep('  %-9s %9.0e   ERRORED — %s\n', R(k).base, R(k).tolrel, R(k).err);
    end
end
frep('\n  correctness wall RELWALL = %.0e. Carried in: the SHIPPED baseline reads %.3e and the\n', RELWALL, SHIPPED);
frep('  PASS-4 killed configuration read %.3e.\n', KILLED);

ctrl = R(1); hosts = R(2:end);
frep('\n§2 THE PRE-REGISTERED PREDICTIONS (DECISION_RULE_O.md, stated before this ran)\n');
pP1 = isfinite(ctrl.relres) && abs(log10(ctrl.relres) - log10(SHIPPED)) < 1;
frep('  P-P1  the ''none'' control reproduces LEG B (~%.2e): %.3e : %s\n', SHIPPED, ctrl.relres, string(pP1));
pP2 = isfinite(hosts(1).relres) && abs(hosts(1).relres - KILLED) < 0.2*KILLED;
frep('  P-P2  ''hosts'' at tolrel 1e-12 reproduces %.3e +/- 20%%: %.3e : %s\n', KILLED, hosts(1).relres, string(pP2));
hv = [hosts.relres];
pP3 = all(isfinite(hv)) && all(diff(hv) <= 1e-14 + 0*hv(2:end));
frep('  P-P3  relres falls MONOTONICALLY as tolrel tightens: ');
for k = 1:numel(hosts), frep('%.2e ', hosts(k).relres); end
frep(': %s\n', string(pP3));
pP4 = any(isfinite(hv) & (hv < RELWALL));
frep('  P-P4  some tolrel brings ''hosts'' BELOW %.0e : %s\n', RELWALL, string(pP4));

frep('\n§3 THE PRE-REGISTERED RULE (DECISION_RULE_O.md), applied\n');
if ~pP1
    verdict = 'VOID — the control did not reproduce LEG B';
    frep('  clause 4. Nothing is concluded.\n');
elseif pP4
    ok = find(isfinite(hv) & (hv < RELWALL), 1);
    verdict = sprintf('STOPPING RULE — tolrel %.0e brings LEG B inside the wall; PASS 6 licensed', hosts(ok).tolrel);
    frep('  clause 1: LEG B''s failure is a STOPPING RULE, not the solution. PASS 6 is licensed:\n');
    frep('  re-flip with tolrel = %.0e, full battery, rule N''s kill clauses UNCHANGED.\n', hosts(ok).tolrel);
    frep('  ⚠ THE TIGHTENED tolrel MUST THEN APPLY TO EVERY LEG, control and shipped alike, and the\n');
    frep('  shipped ''none'' numbers must be RE-PUBLISHED. A stopping rule changed for one\n');
    frep('  configuration only would be exactly the tuning this pass exists to avoid.\n');
elseif ~pP3
    verdict = 'INCONCLUSIVE — relres is not monotone in the stopping rule';
    frep('  clause 3: the measurement is not reading what it claims. Report and stop.\n');
else
    verdict = 'CONDITIONING — the convention cannot reach the correctness wall at ANY stopping rule';
    frep('  clause 2: the carried residuals leave the stacked system unable to reach the wall. That\n');
    frep('  is a REAL PROPERTY of the convention, not a harness artefact. The ship question goes to\n');
    frep('  the principal with it: the LEVEL exhibits can pass res_carry = ''hosts'' explicitly while\n');
    frep('  the shipped default stays ''none''.\n');
end

frep('\n§4 STATED LIMITS\n');
frep('  - ONE leg (LEG B''s T = 200 unshocked solve). LEG B''s verdict also reads the shocked and 2T\n');
frep('    solves; a tolrel that fixes this one is not yet shown to fix those, which is why clause 1\n');
frep('    licenses a FULL BATTERY pass and not a default flip.\n');
frep('  - Tightening a stopping rule costs iterations. Wall-clock is not measured here.\n');
frep('  - NO RE-FLIP WAS DONE IN THIS PASS, whatever the verdict above says is licensed.\n');

frep('\n');
frep('PF LEG-B TOLERANCE PROBE: %s\n', verdict);
fclose(fid); type(report);
