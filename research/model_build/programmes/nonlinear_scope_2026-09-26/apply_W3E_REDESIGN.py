#!/usr/bin/env python3
"""apply_W3E_REDESIGN.py -- GUARD CHANGE for the principal: PF wall W3e becomes W3E-R (SPEC_W3E_R.md + Amendment 1;
ruling R109, register 1.-641).

W3e stops being a speed ratio (mean|dev PE| Q186-190 / peak <= 5e-2, T = 200) and certifies NEUTRALITY: after the gate's
permanent +10 % commodity-trend shock, every PAC host's TARGET-GROWTH deviation dg must decay, max(rho1, rho2) <= rho_bar,
on the fixed windows M Q96-105, L1 Q146-155, L2 Q196-205 (DW 50) of a T* = 320 solve whose witness at 380 agrees to 1 %.
rho_bar comes from the probe under R109 (twice the slower control's half-life, IH / N_MKT, capped at 0.995) and is
written into the gate as a constant -- it is NOT recomputed per run, so it cannot drift with the model.
The legacy ratio stays REPORTED at T = 200 (bit-identical arithmetic) and at T*.
Gate controls: K5 (AU_IB_M's known (1 - au_lambda_pcom) root, conditional on dev AU_ELS_L = 0), NC-R (a REAL permanent
pcom growth change through the whole model must FAIL: AU_IB_M max rho >= 0.999), NC4 and K5-neg (arithmetic sanity),
and the witness. Any of them failing, or any solve relres >= 1e-10, makes the gate VOID and prints `WALL W3e : false`.
Also two stale report labels (a fact fix, named in the register): "Trend-OFF" -> "Trend-ON" (trend-ON since §1.-88), and
"res_AU_PCOM" -> "res_AU_PCOM_BAR" (the TREND residual since P63).
check_three_regime.py: D5's and _live_open_walls' W3e regexes read the verdict only if EXACTLY ONE `WALL W3e` line exists.

Pre-asserts: the probe report reads `W3E-R PROBE: VALID | record: PASS` and carries the SELECTED line with the pre-ruled
geometry; consumption_joint.mod is blob 4a329d5e18f9... (the record); a sentinel refuses a second run; every anchor once.
Run from the repo root:   python3 research/model_build/programmes/nonlinear_scope_2026-09-26/apply_W3E_REDESIGN.py [--root <auspac dir>]
Then: python3 auspac/aux/check_auspac_claims.py ; the PF gate (or the next battery) ; Check W re-freeze ; register entry."""
import pathlib, re, subprocess, sys
HERE = pathlib.Path(__file__).resolve().parent
R = HERE.parents[1] / 'auspac'
if '--root' in sys.argv:
    R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'W3E-R (register 1.-641, R109)'

probe = (HERE / 'w3e_redesign_probe_report.txt').read_text()
if 'W3E-R PROBE: VALID | record: PASS' not in probe:
    sys.exit('apply_W3E_REDESIGN: the probe report does not read "W3E-R PROBE: VALID | record: PASS" -- refused')
m = re.findall(r'^SELECTED: geometry=G-B T\*=320 witness=380 M=96-105 L1=146-155 L2=196-205 DW=50 RHO=([0-9.]+)$', probe, re.M)
if len(m) != 1:
    sys.exit('apply_W3E_REDESIGN: the probe SELECTED line is not the pre-ruled G-B geometry exactly once -- refused')
RHO = m[0]
assert 0.9 < float(RHO) <= 0.995, RHO
blob = subprocess.run(['git', 'hash-object', str(R / 'model' / 'consumption_joint.mod')], capture_output=True, text=True).stdout
if not blob.startswith('4a329d5e18f9'):
    sys.exit(f'apply_W3E_REDESIGN: consumption_joint.mod is {blob[:12]}, not the record 4a329d5e18f9 the probe measured -- refused')


def edit(p, pairs):
    t = p.read_text()
    if SENT in t:
        sys.exit(f'apply_W3E_REDESIGN: {p.name} already carries the sentinel')
    for old, new, what in pairs:
        n = t.count(old)
        if n != 1:
            sys.exit(f'apply_W3E_REDESIGN: {p.name}: anchor for {what} found {n} times, expected 1')
        t = t.replace(old, new)
    return t


GATE = R / 'gates' / 'pf_gates_auspac.m'
g0 = GATE.read_text()
if SENT in g0:
    sys.exit('apply_W3E_REDESIGN: pf_gates_auspac.m already carries the sentinel')
i0 = g0.index('% W3e: PE reversion under the permanent shock; slow-ec hosts reported, not walled')
j0 = g0.index('if ~w3e, allpass = false; end', i0) + len('if ~w3e, allpass = false; end')
OLD_E5 = g0[i0:j0]
assert g0.count(OLD_E5) == 1 and OLD_E5.count('\n') < 40, 'E5 block boundaries'

NEW_E5 = r'''% ⚖ W3E-R (@@SENT@@): W3e certifies NEUTRALITY -- each PAC host's TARGET-GROWTH deviation dg under the
% permanent shock decays -- on fixed calendar windows of a T* solve whose witness T*+60 must agree to 1 %. The
% pre-W3E-R speed ratio is kept below as a REPORTED line. Inline loops only: a script-local function cannot see frep.
assert(W3R_TW == W3R_T + 60 && W3R_TW <= 2*T && W3R_W(3,2) <= W3R_T - 40 && mod(W3R_T - T, 60) == 0, ...
       'pf_gates_auspac: W3E-R geometry');
frep('  LEGACY speed ratio (REPORTED since W3E-R; the pre-W3E-R wall was 5e-2 for ec >= 0.05) at T = %d:\n', T);
w3h = S.binfo.hosts; w3n = S.binfo.n_hosts; w3leg = nan(2, w3n); w3ec = nan(1, w3n);
for w3k = 1:w3n
    w3ec(w3k) = M_.params(strcmp(M_.param_names, S.binfo.ec{w3k}));
    w3jm = find(strcmp(pen, ['PE_MCE_' w3h{w3k}]), 1);
    assert(~isempty(w3jm), 'pf_gates_auspac: no PE state matches host %s', w3h{w3k});
    w3dp = ooP.endo_simul(S.a.ipe(w3jm), S.mlP+(1:T)) - ooC.endo_simul(S.a.ipe(w3jm), S.mlP+(1:T));
    if max(abs(w3dp)) >= 1e-8, w3leg(1, w3k) = mean(abs(w3dp(Wrev))) / max(abs(w3dp)); end
end
% the T* and witness solves: controls GROWN in 60-q steps (W1's chain-B device), permanents warm from them
w3ok = true; w3sol = cell(0, 3); w3C = ooC.endo_simul; w3Tc = T;
for w3T = (T+60):60:W3R_TW
    w3b = S.fullb; w3b.guess = pf_grow_continue(w3C, S.mlP, w3Tc, w3T, S.a.mldP);
    [w3oc, w3d] = pf_solve_auspac(w3T, S.a, w3b); w3C = w3oc.endo_simul; w3Tc = w3T; w3ok = w3ok && w3d.relres < 1e-10;
    if any(w3T == [W3R_T W3R_TW])
        w3b = S.fullb; w3b.guess = w3C;
        [w3op, w3d] = pf_solve_auspac(w3T, aP, w3b); w3ok = w3ok && w3d.relres < 1e-10;
        w3sol(end+1, :) = {w3T, w3C, w3op.endo_simul}; %#ok<AGROW>
    end
end
% NC-R, the data-path negative control: a REAL permanent growth change in the commodity trend (+2.5e-4 every quarter)
w3aR = aP; w3aR.Xall(1:end, ipc) = w3aR.Xall(1:end, ipc) + 2.5e-4;
w3b = S.fullb; w3b.guess = w3sol{1, 3};
[w3or, w3d] = pf_solve_auspac(W3R_T, w3aR, w3b); w3ok = w3ok && w3d.relres < 1e-10;
w3sol(end+1, :) = {W3R_T, w3sol{1, 2}, w3or.endo_simul};          % rows: 1 = T*, 2 = witness, 3 = NC-R
w3E = nan(3, w3n, 3); w3rho = nan(3, w3n, 2); w3dust = false(3, w3n); w3c = nan(3, w3n); w3G = cell(1, w3n); w3LV = w3G;
for w3s = 1:3
    w3Ts = w3sol{w3s, 1};
    for w3k = 1:w3n
        w3it = find(strcmp(M_.endo_names, S.binfo.target{w3k}), 1);
        assert(~isempty(w3it), 'pf_gates_auspac: target %s', S.binfo.target{w3k});
        w3dv = w3sol{w3s, 3}(w3it, S.mlP+(1:w3Ts)) - w3sol{w3s, 2}(w3it, S.mlP+(1:w3Ts));
        w3g = [w3dv(1), diff(w3dv)];
        if w3s == 1, w3G{w3k} = w3g; w3LV{w3k} = w3dv; end
        w3pk = max(abs(w3g(1:W3R_W(3,2)))); w3M = zeros(1, 3);
        for w3w = 1:3
            w3E(w3s, w3k, w3w) = max(abs(w3g(W3R_W(w3w,1):W3R_W(3,2))));
            w3M(w3w) = mean(w3g(W3R_W(w3w,1):W3R_W(w3w,2)));
        end
        w3rho(w3s, w3k, :) = [w3E(w3s,w3k,2)/w3E(w3s,w3k,1), w3E(w3s,w3k,3)/w3E(w3s,w3k,2)].^(1/W3R_DW);
        w3dust(w3s, w3k) = w3pk < 1e-10 || w3E(w3s,w3k,2) <= 1e-6*w3pk || w3E(w3s,w3k,3) < 1e-12;
        w3den = w3M(1) + w3M(3) - 2*w3M(2);
        if numel(unique(sign(w3M))) == 1 && abs(w3den) >= 1e-3*abs(w3M(1))
            w3c(w3s, w3k) = (w3M(1)*w3M(3) - w3M(2)^2) / w3den;           % N2, the Aitken limit (REPORTED)
        end
        if w3s == 1
            w3jm = find(strcmp(pen, ['PE_MCE_' w3h{w3k}]), 1);
            w3dp = w3sol{1,3}(S.a.ipe(w3jm), S.mlP+(1:w3Ts)) - w3sol{1,2}(S.a.ipe(w3jm), S.mlP+(1:w3Ts));
            if max(abs(w3dp)) >= 1e-8, w3leg(2, w3k) = mean(abs(w3dp(Wrev))) / max(abs(w3dp)); end
        end
    end
end
for w3k = 1:w3n
    frep('    %-12s ec %.4f legacy speed ratio (REPORTED) T=%d %.3e | T*=%d %.3e\n', w3h{w3k}, w3ec(w3k), T, w3leg(1,w3k), W3R_T, w3leg(2,w3k));
end
frep('  W3E-R NEUTRALITY: dg of each PAC host''s TARGET, permanent minus control; windows M=Q%d-%d L1=Q%d-%d L2=Q%d-%d;\n', W3R_W');
frep('  W3E-R T* %d, witness %d; PASS iff max(rho1,rho2) <= %.5f (half-life %.0f q; ruling R109)\n', W3R_T, W3R_TW, W3R_RHO, log(0.5)/log(W3R_RHO));
w3e = w3ok; w3inv = 0; w3invok = true;
for w3k = 1:w3n
    if w3dust(1,w3k) ~= w3dust(2,w3k), w3invok = false; end
    if ~w3dust(1,w3k) && ~w3dust(2,w3k)
        w3inv = max(w3inv, max(abs(squeeze(w3E(2,w3k,:) - w3E(1,w3k,:))) ./ squeeze(w3E(2,w3k,:))));
    end
    if isnan(w3c(1,w3k)), w3n2 = 'ill-conditioned'; else, w3n2 = sprintf('%.3f', w3c(1,w3k)/w3E(1,w3k,3)); end
    if w3dust(1,w3k)
        w3v = 'DUST (converged)';
    else
        w3ok1 = max(w3rho(1,w3k,:)) <= W3R_RHO; w3e = w3e && w3ok1; w3v = char(string(w3ok1));
        w3v = strrep(strrep(w3v, 'true', 'PASS'), 'false', 'FAIL');
    end
    frep('    %-12s ec %.4f rho1 %.5f rho2 %.5f E(M) %.3e E(L1) %.3e E(L2) %.3e N2 c/E(L2) %-15s %s\n', ...
         w3h{w3k}, w3ec(w3k), w3rho(1,w3k,1), w3rho(1,w3k,2), w3E(1,w3k,1), w3E(1,w3k,2), w3E(1,w3k,3), w3n2, w3v);
end
w3invok = w3invok && w3inv < 1e-2;
frep('  W3E-R WITNESS T* vs T*+60: max envelope move %.2e (bar 1e-2) -- %s\n', w3inv, ...
     strrep(strrep(char(string(w3invok)), 'true', 'INVARIANT'), 'false', 'NOT INVARIANT, VOID'));
w3kb = find(strcmp(w3h, 'AU_IB_M'), 1); w3iel = find(strcmp(M_.endo_names, 'AU_ELS_L'), 1);
w3del = max(abs(w3sol{1,3}(w3iel, S.mlP+(1:W3R_T)) - w3sol{1,2}(w3iel, S.mlP+(1:W3R_T))));
w3gk = w3G{w3kb}; w3lk = w3LV{w3kb};
w3r5 = (max(abs(w3gk(56:60))) / max(abs(w3gk(21:60))))^(1/35);
w3k5 = abs(w3r5 - (1 - pval('au_lambda_pcom'))) <= 1e-3 && w3del < 1e-12;
w3r5n = (max(abs(w3lk(56:60))) / max(abs(w3lk(21:60))))^(1/35); w3k5n = w3r5n > 0.999;
frep('  W3E-R K5 known root AU_IB_M %.5f vs %.5f (max|dev AU_ELS_L| %.1e) -- %s | level-fed (arithmetic sanity) %.5f -- %s\n', ...
     w3r5, 1 - pval('au_lambda_pcom'), w3del, strrep(strrep(char(string(w3k5)), 'true', 'PASS'), 'false', 'FAILS'), ...
     w3r5n, strrep(strrep(char(string(w3k5n)), 'true', 'FIRES'), 'false', 'DOES NOT FIRE'));
w3sc = 0; w3nf = 0;
for w3k = 1:w3n
    if w3dust(1,w3k), continue; end
    w3sc = w3sc + 1; w3gs = w3G{w3k} + 20*w3E(1,w3k,2)*sign(w3G{w3k}(W3R_W(3,2))); w3Es = zeros(1,3);
    for w3w = 1:3, w3Es(w3w) = max(abs(w3gs(W3R_W(w3w,1):W3R_W(3,2)))); end
    w3nf = w3nf + (max([w3Es(2)/w3Es(1), w3Es(3)/w3Es(2)].^(1/W3R_DW)) > W3R_RHO);
end
w3nc4 = w3sc > 0 && w3nf == w3sc;
frep('  W3E-R NC4 (arithmetic sanity) synthetic permanent component: %d of %d scored hosts FAIL -- %s\n', w3nf, w3sc, ...
     strrep(strrep(char(string(w3nc4)), 'true', 'FIRES'), 'false', 'DOES NOT FIRE'));
w3ncr = max(w3rho(3,w3kb,:)) >= 0.999;
frep('  W3E-R NC-R (a real permanent commodity-trend growth change, +2.5e-4/q): AU_IB_M max rho %.5f >= 0.999 -- %s; N2 c %.3e\n', ...
     max(w3rho(3,w3kb,:)), strrep(strrep(char(string(w3ncr)), 'true', 'FIRES'), 'false', 'DOES NOT FIRE'), w3c(3,w3kb));
if ~(w3ok && w3invok && w3k5 && w3k5n && w3nc4 && w3ncr), void = true; w3e = false; end
frep('  WALL W3e : %s\n\n', string(w3e));
if ~w3e, allpass = false; end'''.replace('@@SENT@@', SENT)

# report-line rule: no new printed line may start with W2/W3a/W3b/W3c/W3e except the single WALL W3e line,
# and no W3E-R line may end in true/false (check_three_regime.py's regexes)
for fmt in re.findall(r"frep\('([^']*)'", NEW_E5):
    s = fmt.replace('\\n', '').strip()
    if re.match(r'(W2|W3a|W3b|W3c|W3e)\b', s):
        sys.exit(f'apply_W3E_REDESIGN: report-line rule broken by: {fmt}')
    if s.startswith('W3E-R') and re.search(r'(true|false)\s*$', s):
        sys.exit(f'apply_W3E_REDESIGN: a W3E-R line ends in true/false: {fmt}')
assert NEW_E5.count("frep('  WALL W3e : %s") == 1

t = edit(GATE, [
    ('% (§1.-66 — MATLAB segfaults at teardown after PF runs).\n',
     '% (§1.-66 — MATLAB segfaults at teardown after PF runs).\n'
     '% ⚖ ' + SENT + ': W3e certifies a MODEL property -- after a permanent LEVEL shock each PAC host\'s\n'
     '% TARGET GROWTH returns (dg -> 0) -- on fixed calendar windows at a horizon whose witness T*+60 must agree to 1 %.\n'
     '% The pre-W3E-R speed ratio is REPORTED at T = 200 and T*. R6\'s rule (no pin cites a number here) stands.\n', 'E1 header'),
    ("report = fullfile(root, 'gates', 'pf_gates_auspac_report.txt');\n",
     "report = fullfile(root, 'gates', 'pf_gates_auspac_report.txt');\n"
     "W3R_T = 320; W3R_TW = W3R_T + 60;                  % W3E-R verdict horizon and invariance witness (" + SENT + ")\n"
     "W3R_W = [96 105; 146 155; 196 205]; W3R_DW = 50;   % the fixed calendar windows M, L1, L2\n"
     "W3R_RHO = " + RHO + ";                               % R109: twice the slower control's (IH/N_MKT) half-life, cap 0.995 -- the probe's number\n",
     'E2 constants'),
    ("frep('HORIZON DISCLOSURE (§1.-85): forward numbers carry ~1.2e-04 relative. Trend-OFF\\n');\n"
     "frep('baseline; T = 200 inside coarse T_valid = 520; fine-Q59 caveat disclosed.\\n\\n');",
     "frep('HORIZON DISCLOSURE (§1.-85): forward numbers carry ~1.2e-04 relative. Trend-ON\\n');\n"
     "frep('baseline (§1.-88); T = 200 (W1-W3d, legacy W3e ratio), W3E-R at T* = %d (witness %d); coarse T_valid = 520; fine-Q59 caveat disclosed.\\n\\n', W3R_T, W3R_TW);",
     'E3 horizon disclosure'),
    ("on res_AU_PCOM, parity 2''s shock;\\n');",
     "on res_AU_PCOM_BAR, the TREND residual since P63; parity 2''s shock;\\n');", 'E4 shock label'),
    (OLD_E5, NEW_E5, 'E5 the W3e block'),
])
GATE.write_text(t)
print(f'apply_W3E_REDESIGN: edited {GATE.name} (5 anchors), W3R_RHO = {RHO}')

CTR = R / 'aux' / 'check_three_regime.py'
t = edit(CTR, [
    ("        m = re.search(r'^\\s*WALL W3e : (true|false)', pg, re.M)\n"
     "        walls.append(('PF wall W3e', m.group(1) == 'true' if m else None))",
     "        # " + SENT + ": the verdict is read only if EXACTLY ONE `WALL W3e` line exists\n"
     "        mm = re.findall(r'^\\s*WALL W3e : (true|false)\\s*$', pg, re.M)\n"
     "        walls.append(('PF wall W3e', mm[0] == 'true' if len(mm) == 1 else None))", 'D5 W3e'),
    ("    for w in ('W2', 'W3a', 'W3b', 'W3c', 'W3e'):\n"
     "        m = re.search(r'^\\s*(?:WALL )?%s\\b.*:\\s*(true|false)\\s*$' % re.escape(w), pg, re.M)\n"
     "        if m is None or m.group(1) == 'false':",
     "    for w in ('W2', 'W3a', 'W3b', 'W3c', 'W3e'):\n"
     "        mm = re.findall(r'^\\s*(?:WALL )?%s\\b.*:\\s*(true|false)\\s*$' % re.escape(w), pg, re.M)\n"
     "        m = mm[0] if (len(mm) == 1 or w != 'W3e') and mm else None   # " + SENT + ": W3e counted once\n"
     "        if m is None or m == 'false':", '_live_open_walls'),
])
CTR.write_text(t)
print(f'apply_W3E_REDESIGN: edited {CTR.name} (2 anchors)')
r = subprocess.run([sys.executable, str(R / 'aux' / 'check_auspac_claims.py')], capture_output=True, text=True)
print('Check T:', (r.stdout.strip().splitlines() or ['(no output)'])[-1])
print('apply_W3E_REDESIGN: DONE. Next: the PF gate / the phase battery re-scores the record under W3E-R.')
