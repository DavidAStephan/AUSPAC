% w32g_uip_probe — ladder row M11: WHICH TERM OF THE PORTED UIP OBJECT TURNS eps_g's EXCHANGE RATE?
% AUSPAC-INTERNAL ONLY. Run it UNDER row 3.2's build (apply_3_2.py applied), inside clause3_dryrun.sh
% --probe, which applies nothing itself and restores the tree afterwards (research/model_build/dd_twin_port/lean/ROW_M11.md).
%
% Row 3.2 (§1.-386) killed on eps_g/real_exchange_rate_pct: auspac_at_cert_peak -0.00072 -> +0.0537 at
% the certified quarter against cert -0.1276. That leg is AU_S_GAP + AU_S_BAR (shock_legs.m:86). Under
% 3.2, AU_S_GAP = au_s_rho*S(-1) - au_s_uip*(100*AU_PV_I_UIP) - au_s_tot*(PCOM_L-PCOM_BAR)
%                 + au_s_pi*(PI_GAP - PI_US_GAP) + res, and AU_PV_I_UIP is production's 15-term literal.
% This probe splits dS into ONE accumulated path per term -- each literal term's own contribution run
% through the same rho recursion -- so the paths SUM to dS exactly (control C2), and names the term(s)
% that carry the certified quarter.
%
% ⛔ NOTHING IS TYPED. The literal's coefficients are PARSED from auspac/blocks/financial.mod (the text
% apply_3_2.py wrote); the recursion's coefficients are pval(); C1 fails if the parsed literal does not
% reproduce the compiled AU_PV_I_UIP path, C2 if the S split does not reproduce dS -- so a term this
% probe fails to list cannot hide.
% CWD CONTRACT: CWD = auspac/model, called BY NAME (run_w32g_uip_probe.m).
% OUTPUT: $C3DRY_OUT/w32g_uip_probe_report.txt when run inside the dry run (so the restore cannot delete
% it), else probes/w32g_uip_probe_report_LIVE.txt.
assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'w32g_uip_probe: CWD must be auspac/model');
root = fileparts(pwd); repo = fileparts(root);
od = getenv('C3DRY_OUT');
if isempty(od), report = fullfile(root, 'probes', 'w32g_uip_probe_report_LIVE.txt');
else, report = fullfile(od, 'w32g_uip_probe_report.txt'); end
fid = fopen(report, 'w'); P = @(varargin) fprintf(fid, varargin{:});
P('M11 -- WHICH UIP TERM TURNS eps_g''s EXCHANGE RATE (research/model_build/dd_twin_port/lean/ROW_M11.md) -- %s\n', ...
  char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')));
[~, twh] = system(sprintf('cd %s && git hash-object auspac/model/consumption_joint.mod', repo));
P('AUSPAC .mod: git hash-object = %s ; auspac-internal, no production number read except the certified quarter\n', strtrim(twh));
assert(any(strcmp(M_.endo_names, 'AU_PV_I_UIP')), 'w32g_uip_probe: AU_PV_I_UIP is not in the compiled model -- row 3.2 is not applied');

% ---- the literal, PARSED from the block source ------------------------------------------------
terms = w32g_parse_literal(fileread(fullfile(root, 'blocks', 'financial.mod')));   % tested alone first (row M11)
P('LITERAL PARSED from blocks/financial.mod: %d terms (row 3.2 writes FIFTEEN)\n', numel(terms));
for j = 1:numel(terms), P('   %+.12f * %s\n', terms(j).coef, terms(j).txt); end

% ---- the eps_g arm, scaled exactly as the equivalence battery scales it -----------------------
T = 200;
[init, innov0, exon, last, ~] = auspac_baseline(T);
sim0 = simul_backward_model(init, T, innov0);
rs = (last+1):(last+T);
IX = readtable(fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', 'shock_index.csv'), 'TextType', 'string');
target = IX.target_size(strcmp(IX.shock, 'eps_g'));
SE = shock_defs('equivalence'); sh = SE(strcmp({SE.cert}, 'eps_g'));
% ⚠ THE BATTERY'S OWN TWO-PASS NORMALISATION, VERBATIM (equivalence_battery.m:119-153) -- C3 compares this
% probe's number with the battery's, so the procedure must be the battery's. The probe's first trial used a
% fixed pass-1 scale of 1.0, and a unit res_AU_G compounds through production's own government ECM
% (rho_g 0.85 against b0_g 0.05, P66) until the backward solver dies -- the battery steps DOWN for that reason.
p1 = 1.0; s1 = [];
while true
    try
        s1try = shock_run_arm(sh, p1, innov0, exon, init, T, last);
        if all(isfinite(s1try.AU_YER(rs).data)), s1 = s1try; break; end
    catch
    end
    p1 = p1 / 100;
    assert(p1 >= 1e-8, 'w32g_uip_probe: pass-1 probe failed at every scale down to 1e-8');
end
b1 = shock_base_of(sh.base_kind, s1, sim0, rs, last) / p1;
scale = target / b1; npass = 1;
while true
    s1 = shock_run_arm(sh, scale, innov0, exon, init, T, last);
    b2 = shock_base_of(sh.base_kind, s1, sim0, rs, last); npass = npass + 1;
    err = abs(b2 - target) / abs(target);
    if err < 0.01 || npass >= 4, break, end
    scale = scale * target / b2;
end
P('pass-1 probe scale %.0e (the battery''s step-down ladder)\n', p1);
P('eps_g: target %.4f (READ) ; scale %+.8g ; achieved err %.2e after %d passes\n', target, scale, err, npass);
d = @(v) s1.(v)(rs).data - sim0.(v)(rs).data;
L1 = @(x) [0; x(1:end-1)];

% ---- C1: the parsed literal reproduces the compiled AU_PV_I_UIP path -------------------------
dPV = d('AU_PV_I_UIP');
pvk = zeros(T, numel(terms));
for j = 1:numel(terms)
    x = dvar(terms(j).var, s1, sim0, rs, M_);
    if ~isempty(terms(j).var2), x = x - dvar(terms(j).var2, s1, sim0, rs, M_); end
    if terms(j).lag, x = L1(x); end
    pvk(:, j) = terms(j).coef * terms(j).mult * x;
end
c1r = max(abs(dPV - sum(pvk, 2)));
c1 = c1r < 1e-10;
P('\nCONTROL C1 -- the parsed literal reproduces the compiled AU_PV_I_UIP: max|dPV - sum| = %.3e : %s\n', c1r, string(c1));

% ---- C2: every S term accumulated through the same rho recursion, summing to dS ----------------
dS = d('AU_S_GAP'); dSB = d('AU_S_BAR');
rho = pval('au_s_rho'); uip = pval('au_s_uip'); spi = pval('au_s_pi'); stot = pval('au_s_tot');
drive = [-uip*100*pvk, spi*d('AU_PI_GAP'), -spi*d('AU_PI_US_GAP'), -stot*(d('AU_PCOM_L') - d('AU_PCOM_BAR'))];
names = [arrayfun(@(t) ['UIP ' t.txt], terms, 'UniformOutput', false), {'PRICE +au_s_pi*PI_GAP', 'PRICE -au_s_pi*PI_US_GAP', 'TOT'}];
C = zeros(size(drive));
for t = 1:T
    if t == 1, C(t, :) = drive(t, :); else, C(t, :) = rho*C(t-1, :) + drive(t, :); end
end
c2r = max(abs(dS - sum(C, 2)));
c2 = c2r < 1e-10;
P('CONTROL C2 -- the accumulated term paths sum to dS: max|dS - sum| = %.3e : %s ; dAU_S_BAR max|.| = %.3e\n', ...
  c2r, string(c2), max(abs(dSB)));

% ---- the certified quarter, READ from the certificate (the RER trough) --------------------------
CE = readtable(fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv', 'eps_g.csv'));
ce = CE.real_exchange_rate_pct(CE.regime == 0);
[~, cq] = max(abs(ce(1:min(60, numel(ce)))));
rer = dS + dSB;
[~, tq] = max(abs(rer(1:60)));
P('\neps_g/RER: cert %+.6f @Q%d ; auspac at that quarter %+.6f ; auspac argmax %+.6f @Q%d\n', ce(cq), cq, rer(cq), rer(tq), tq);

% ---- the split at the certified quarter and at AUSPAC's argmax, ranked -----------------------
for qq = [cq, tq]
    [~, ord] = sort(abs(C(qq, :)), 'descend');
    P('\nTERM PATHS AT Q%d (percent; sum = dS %+.6f):\n', qq, dS(qq));
    for j = ord(1:min(8, numel(ord)))
        P('   %-44s %+.6f  (%7.1f %% of dS)\n', names{j}, C(qq, j), 100*C(qq, j)/dS(qq));
    end
end
P('\nTHE DRIVERS (auspac deviations, the literal''s regressors) at Q1/Q4/Q8/Q12/Q17/Q24:\n');
for v = {'AU_I_GAP', 'AU_U_GAP', 'AU_YHAT_NM', 'AU_PI_GAP', 'AU_YHAT_DW_GAP', 'AU_S_GAP'}
    x = d(v{1}); P('   %-16s %+.5f %+.5f %+.5f %+.5f %+.5f %+.5f\n', v{1}, x(1), x(4), x(8), x(12), x(17), x(24));
end
[~, jmax] = max(C(cq, :) .* sign(rer(cq)));
P('\nM11 PROBE: C1 %s ; C2 %s ; the term carrying the certified quarter''s wrong sign: %s (%+.6f of %+.6f)\n', ...
  string(c1), string(c2), names{jmax}, C(cq, jmax), dS(cq));
fclose(fid);

function x = dvar(v, s1, sim0, rs, M_)
% a SIMULATED variable -> its deviation; a variable DECLARED EXOGENOUS in the joint model (AU_G_GAP, the
% frozen b_g_gap slot) -> 0 on this arm, which fires res_AU_G only; anything else is an error, never a 0.
if any(strcmp(s1.name, v)), x = s1.(v)(rs).data - sim0.(v)(rs).data;
elseif any(strcmp(M_.exo_names, v)), x = zeros(numel(rs), 1);
else, error('w32g_uip_probe: %s is neither simulated nor exogenous', v); end
end
