% u2_i10y_park_probe — U2: WHICH OF TWO CANDIDATES CARRIES THE -0.103 PARK?
%
% §8-§9 of research/model_build/dd_twin_port/u1_2026-09-01/FINDINGS_U1_U3.md reduced the "AU_I_H/G/F_GAP complex at
% -0.103, all three IDENTICAL" from three symptoms to ONE object, statically: the three
% equations are character-for-character identical apart from the LHS, so at the fixed point
% all three EQUAL AU_I10Y_GAP. And
%       AU_I10Y_GAP = au_i10y_i0*AU_I_GAP + au_i10y_i1*AU_I_GAP(-1) + res_AU_I10Y
% with au_i10y_i1 = 0 EXACTLY, so there are exactly TWO candidates:
%   (a) 0.4854*AU_I_GAP  parking off zero  -> a MODEL property
%   (b) res_AU_I10Y      a calibrated varexo -> NOT a model property at all
% This probe decides between them, and CHECKS THE STATIC CLAIM at the same time.
% CWD CONTRACT: CWD = dd_twin/model/ (t4_fiscal_dedrift_probe.m's own contract).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'u2_probe: CWD must be dd_twin/model');
report = fullfile(fileparts(fileparts(pwd)), 'research', 'model_build/dd_twin_port/u1_2026-09-01', ...
                  'U2_I10Y_PARK_PROBE_REPORT.txt');
fid  = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('U2 — THE -0.103 PARK, DECOMPOSED. research/model_build/dd_twin_port/u1_2026-09-01/FINDINGS_U1_U3.md §8-§10.\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

T = 400;
[init0, iv0, ~, last0, desc0] = twin_baseline(T, struct('res_carry','none', 'trend', true));
sim0 = simul_backward_model(init0, T, iv0);
frep('baseline: shipped defaults, trend=true, res_carry ''none'', T=%d\n', T);
frep('resolved: eff_regime=%s qnm_dedrift=%s\n\n', desc0.eff_regime, desc0.qnm_dedrift_mode);

global M_
pv  = @(nm) M_.params(strcmp(M_.param_names, nm));
fet = @(v) u2_fetch(v, sim0.name, sim0, iv0, last0, T);
LATE = (T-39):T;  lw = @(x) mean(x(LATE));

NMS = {'AU_I_H_GAP','AU_I_G_GAP','AU_I_F_GAP','AU_I10Y_GAP','AU_I_GAP','res_AU_I10Y'};
V = struct();
frep('LATE-WINDOW MEANS (last 40q of a T=%d no-shock trend-ON projection):\n', T);
for k = 1:numel(NMS)
    x = lw(fet(NMS{k})); V.(NMS{k}) = x;
    frep('  %-14s %+.6f\n', NMS{k}, x);
end

% ---- CONTROL U2-C1: the STATIC claim. The three asset gaps must be IDENTICAL to each other
% AND equal to AU_I10Y_GAP at the fixed point. This is the claim §8 made from the .mod text
% alone; if the run disagrees, the static reading was wrong and §8 must be withdrawn.
d3 = max(abs([V.AU_I_H_GAP - V.AU_I_G_GAP, V.AU_I_G_GAP - V.AU_I_F_GAP]));
dfp = max(abs([V.AU_I_H_GAP, V.AU_I_G_GAP, V.AU_I_F_GAP] - V.AU_I10Y_GAP));
frep('\nCONTROL U2-C1 (the STATIC claim, and it can fail):\n');
frep('  max pairwise |H-G|,|G-F|            = %.3e   (identical laws => ~0)\n', d3);
frep('  max |asset gap - AU_I10Y_GAP|       = %.3e   (fixed point X = I10Y)\n', dfp);
frep('  U2-C1 the three ARE one object      : %d\n', d3 < 1e-6);
frep('  U2-C1 and they EQUAL AU_I10Y_GAP    : %d\n', dfp < 1e-3);

% ---- THE DECOMPOSITION: exactly two terms, and they must sum to AU_I10Y_GAP.
i0 = pv('au_i10y_i0'); i1 = pv('au_i10y_i1');
legA = i0 * V.AU_I_GAP;
legB = V.res_AU_I10Y;
frep('\nTHE DECOMPOSITION  AU_I10Y_GAP = au_i10y_i0*AU_I_GAP + au_i10y_i1*AU_I_GAP(-1) + res:\n');
frep('  au_i10y_i0 = %.12f ; au_i10y_i1 = %.12f (must be 0)\n', i0, i1);
frep('  (a) STRUCTURAL  au_i10y_i0*AU_I_GAP = %+.6f\n', legA);
frep('  (b) RESIDUAL    res_AU_I10Y         = %+.6f\n', legB);
frep('      sum                              = %+.6f  vs AU_I10Y_GAP %+.6f  (resid %.3e)\n', ...
     legA+legB, V.AU_I10Y_GAP, (legA+legB) - V.AU_I10Y_GAP);
tot = abs(legA) + abs(legB);
if tot > 0
    frep('      share STRUCTURAL %.1f %% ; share RESIDUAL %.1f %%\n', ...
         100*abs(legA)/tot, 100*abs(legB)/tot);
end
frep('\n⇒ VERDICT: ');
if abs(legB) > abs(legA)
    frep('the park is carried by the CALIBRATED RESIDUAL res_AU_I10Y.\n');
    frep('  ⛔ THAT IS NOT A MODEL PROPERTY. It is a value calibrateresiduals backs out of\n');
    frep('  history so the data satisfies the equation, and it would move with the data\n');
    frep('  vintage. The "biggest open measurement" would then be a residual, not a defect.\n');
else
    frep('the park is carried by the STRUCTURAL leg 0.4854*AU_I_GAP.\n');
    frep('  ⇒ the policy-rate gap itself parks off zero on a no-shock baseline, which IS a\n');
    frep('  model property and is the real lead. Next hop: AU_I_GAP''s own law.\n');
end
frep('\n⚠ au_rho_i_asset = %.4f => half-life %.1f quarters, which is WHY the symptom is\n', ...
     pv('au_rho_i_asset'), log(0.5)/log(pv('au_rho_i_asset')));
frep('  "late-window": the three gaps are still converging to a common value, not diverging.\n');
frep('\n⛔ NOT CLAIMED: AU_Y_GAP +6.7 %% and AU_REV_RES_GAP +1.30 are separate rows of the\n');
frep('  same lead and are NOT shown to share this cause.\n');
fclose(fid);
type(report);

function x = u2_fetch(v, nms, sim0, iv0, last0, T)
    if ismember(v, nms), s = sim0.(v); else, s = iv0.(v); end
    x = s(last0:(last0+T)).data;
    % ⚠⚠ REPAIRED 2026-09-01 (PHASE 0), AND THE REPAIR IS ITSELF PART OF THE ANSWER.
    % The original assert demanded finiteness over the WHOLE fetch window last0:(last0+T),
    % whose FIRST element is the last HISTORY quarter (2025Q4). That killed this probe on its
    % first run — at `res_AU_I10Y`, the very series it was written to measure. MEASURED, not
    % inferred: `res_AU_I10Y` is NaN over ALL 115 history quarters (1997Q2..2025Q4) because it
    % is one of the 68 exogenous Dynare reports as "missing in the database" — it is NEVER
    % CALIBRATED — while over the 400-quarter projection it is finite and EXACTLY ZERO.
    % ⇒ the correct window for the assert is the PROJECTION, which is the only part any
    % statistic in this probe reads (LATE = (T-39):T maps to indices 361:400, i.e. periods
    % last0+360..last0+399, all projection). The history slot is reported, never asserted:
    % an uncalibrated residual is legitimately absent from history and that is a FINDING about
    % the model, not a fault in the fetch. ⛔ NOT WIDENED TO SILENCE IT — a non-finite value
    % anywhere in the projection still aborts, which is the case that would matter.
    assert(all(isfinite(x(2:end))), 'u2_probe: %s non-finite IN THE PROJECTION', v);
    if ~isfinite(x(1))
        fprintf(['u2_probe: %s is non-finite in the last HISTORY quarter (uncalibrated on ' ...
                 'history); the projection is finite and is what is measured.\n'], v);
    end
end
