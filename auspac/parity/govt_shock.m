% govt_shock — PARITY EXERCISE 3: a 1pp-of-GDP government spending shock (register
% §1.-75). Opened by the fiscal block, and it is the first parity exercise that tests
% AUSPAC's DEMAND MULTIPLIER rather than a rate or a relative price.
%
% Both sides are READ at run time. The certified side is the pin file's `1pp govt
% eps_g` section, which carries a fuller set of legs than the monetary section does —
% yhat_au, ln_C, ln_IB, ln_N, pi_au and piQ — and the shock CONVENTION is read from
% the same file rather than assumed.
%
% ⚠ WHAT THIS EXERCISE IS EXPECTED TO GET WRONG, STATED BEFORE IT RUNS. Production's
% certified answer has government spending CROWDING OUT private demand: ln_C peaks
% −0.359% and ln_IB −0.418% while GDP peaks +0.582%. Crowding out needs a policy
% REACTION — production's Taylor rule raises the rate, which lifts the long rate and
% the user cost. AUSPAC's policy block is a REDUCED-FORM AR (§1.-72, disclosed from
% the day it was built): nothing in it responds to output, so AUSPAC has no crowding
% out and its private components should RISE with GDP. If they do, the sign misses on
% ln_C and ln_IB are NOT defects to chase — they are the missing Taylor rule, and they
% close when a rule migrates rather than when anything here is retuned.
%
% ⚠⚠⚠ THAT PREDICTION WAS FALSIFIED AT §1.-79. The rule migrated — production's own
% form, freely estimated, landing close to production's own coefficients — and the legs
% still miss. The paragraph above is left standing because it is the record of what was
% predicted; the report says plainly what happened instead, and re-attributes.
%
% CWD CONTRACT: CWD = auspac/model/, called BY NAME with parity/ on the path.
% Judge by govt_shock_report.txt's final token.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'govt_shock: CWD must be auspac/model');
root    = fileparts(pwd);
repo    = fileparts(root);
pinfile = fullfile(repo, 'auspac', 'ported', 'CURRENT_IRF_PINS.txt');
report  = fullfile(root, 'parity', 'govt_shock_report.txt');

fid = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC PARITY EXERCISE 3 — 1pp-of-GDP government spending shock (auspac-R0 vs certified ll R0)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

allpass = true;
pintxt  = fileread(pinfile);

% ------------------------------------------------ the certified side (READ)
cert = struct('name', {}, 'peak', {}, 'q', {});
pats = { 'yhat_au', '1pp govt eps_g\s*:\s*yhat_au\s+peak ([-+][0-9.]+)% @Q(\d+)'; ...
         'ln_C',    '1pp govt eps_g\s*:\s*ln_C\s+peak ([-+][0-9.]+)% @Q(\d+)'; ...
         'ln_IB',   '1pp govt eps_g\s*:\s*ln_IB\s+peak ([-+][0-9.]+)% @Q(\d+)'; ...
         'ln_N',    '1pp govt eps_g\s*:\s*ln_N\s+peak ([-+][0-9.]+)% @Q(\d+)'; ...
         'pi_au',   '1pp govt eps_g\s*:\s*pi_au\s+peak ([-+][0-9.]+) %/q @Q(\d+)' };
for k = 1:size(pats,1)
    tok = regexp(pintxt, pats{k,2}, 'tokens', 'once');
    if isempty(tok)
        frep('REGISTRY GAP: no certified `1pp govt eps_g` line for %s\n', pats{k,1});
    else
        cert(end+1) = struct('name', pats{k,1}, 'peak', str2double(tok{1}), ...
                             'q', str2double(tok{2})); %#ok<SAGROW>
    end
end
assert(~isempty(cert), 'govt_shock: no certified eps_g legs found in the pin file');

frep('CERTIFIED ll R0 (pin file, `1pp govt eps_g` section):\n');
for k = 1:numel(cert)
    frep('  %-10s peak %+8.4f @Q%d\n', cert(k).name, cert(k).peak, cert(k).q);
end

% ------------------------------------------------------- AUSPAC side (SIMULATED)
T = 60;
[init, innov0, exon, last] = auspac_baseline(T);
sim0 = auspac_simul_bw(init, T, innov0);

% THE SHOCK SIZE IS DERIVED, not hardcoded. The certified convention is 1pp OF GDP;
% AUSPAC's instrument is government spending GROWTH, so the conversion is the
% government share of GDP at the launch point — read off the no-shock baseline, not
% off a constant, because the share drifts (§1.-72: the baseline is not a BGP).
gshare = sim0.AU_G(last+1).data / sim0.AU_YER(last+1).data;
shock  = 0.01 / gshare;                        % 1% of GDP as a log-change in G
ishk   = find(strcmp(exon, 'res_AU_G'));
assert(~isempty(ishk), 'govt_shock: res_AU_G is not an exogenous of the joint model');
X1 = innov0.data; X1(1, ishk) = X1(1, ishk) + shock;
sim1 = auspac_simul_bw(init, T, dseries(X1, last+1, exon));

rs   = (last+1):(last+T);
dl   = @(v) 100*(log(sim1{v}(rs).data) - log(sim0{v}(rs).data));
irf_Y = dl('AU_YER'); irf_C = dl('AU_HH_COR'); irf_N = dl('AU_N'); irf_G = dl('AU_G');
irf_IB = 100*(log(sim1.AU_IB_M(rs).data + sim1.AU_IB_NM(rs).data) ...
            - log(sim0.AU_IB_M(rs).data + sim0.AU_IB_NM(rs).data));
irf_P  = dl('AU_PQ'); irf_pi = [irf_P(1); diff(irf_P)];

frep('\nshock: +1pp of GDP on government consumption = %.4f in log(G) at Q1\n', shock);
frep('       (government share of GDP at the launch point %s = %.4f, DERIVED)\n', ...
     char(last+1), gshare);
frep('horizon: %d quarters from %s\n\n', T, char(last+1));

legs = {'yhat_au', irf_Y; 'ln_C', irf_C; 'ln_IB', irf_IB; 'ln_N', irf_N; 'pi_au', irf_pi};
frep('AUSPAC R0:\n');
frep('  %-10s %-22s %-22s %s\n', 'leg', 'twin peak', 'certified peak', 'sign match');
for k = 1:size(legs,1)
    x = legs{k,2};
    [~, iq] = max(abs(x)); tp = x(iq);
    ix = find(strcmp({cert.name}, legs{k,1}), 1);
    if isempty(ix)
        frep('  %-10s %+8.6f @Q%-3d      (no certified line)\n', legs{k,1}, tp, iq);
        continue
    end
    [sgn, sc_g] = sign_wall(tp, cert(ix).peak);
    if ~sc_g, frep('   ⚠ SIGN NOT SCORED: certified peak %+.6g is below the harness floor %.0e — production says nothing happens, so this wall is DISARMED (row KE2, §1.-378)\n', cert(ix).peak, negl_floor()); end

    frep('  %-10s %+8.6f @Q%-3d      %+8.4f @Q%-3d      %s\n', ...
         legs{k,1}, tp, iq, cert(ix).peak, cert(ix).q, string(sgn));
    if strcmp(legs{k,1}, 'yhat_au')
        gdp_sgn = sgn; gdp_peak = tp; gdp_q = iq;
    end
end

% --- WALL G1: GDP must RISE on a spending increase. This is the one leg of this
% exercise that is a WALL rather than a disclosure: it is the demand identity plus a
% positive impulse, and if it failed the multiplier would be wired backwards.
frep('\nWALL G1 GDP RISES on a government spending increase : %s\n', string(gdp_sgn && gdp_peak > 0));
if ~(gdp_sgn && gdp_peak > 0), allpass = false; end

% --- WALL G2: the IMPACT multiplier is the identity's, exactly. At Q1 nothing else in
% the demand identity has moved except through the contemporaneous accelerators, so
% dY must equal dG plus those. Stated as the exact level identity rather than a ratio.
% §1.-79: what the newly migrated Taylor rule actually does under this shock. Measured
% here so the attribution below is arithmetic rather than assertion.
dR = sim1.AU_I_GAP(rs).data    - sim0.AU_I_GAP(rs).data;
dL = sim1.AU_I10Y_GAP(rs).data - sim0.AU_I10Y_GAP(rs).data;
dU = sim1.AU_U_GAP(rs).data    - sim0.AU_U_GAP(rs).data;
[~, dR_q] = max(abs(dR)); dR_pk = dR(dR_q);
[~, dL_q] = max(abs(dL)); dL_pk = dL(dL_q);
[~, dU_q] = max(abs(dU)); dU_pk = dU(dU_q);

dG_lvl = sim1.AU_G(last+1).data - sim0.AU_G(last+1).data;
dY_lvl = sim1.AU_YER(last+1).data - sim0.AU_YER(last+1).data;
dIH_lvl = sim1.AU_IH(last+1).data - sim0.AU_IH(last+1).data;
dM_lvl  = sim1.AU_M(last+1).data  - sim0.AU_M(last+1).data;
dC_lvl  = sim1.AU_HH_COR(last+1).data - sim0.AU_HH_COR(last+1).data;
dX_lvl  = sim1.AU_X(last+1).data  - sim0.AU_X(last+1).data;
dIB_lvl = (sim1.AU_IB_M(last+1).data + sim1.AU_IB_NM(last+1).data) ...
        - (sim0.AU_IB_M(last+1).data + sim0.AU_IB_NM(last+1).data);
% ⭐ ROW SP.K4 (register §1.-862): the wall summed only part of the model's GDP identity (AU_YER = C + IB_M + IB_NM + IH + X - M + G + IG +
% IV_L + REST_DEM + res + C_RDEV). The omitted terms move on impact -- inventories through AU_BUF_M, government investment, the rest of
% demand -- and their sum (6.2e-4 on the record, 9.6e-4 once business investment read final demand contemporaneously) is what the old line
% called a residual. The wall now checks the FULL identity, at the same tolerance; the omitted terms are printed.
dd = @(v) sim1.(v)(last+1).data - sim0.(v)(last+1).data;
dIG_lvl = dd('AU_IG'); dIV_lvl = dd('AU_IV_L'); dCR_lvl = dd('AU_C_RDEV');   % AU_REST_DEM and res_AU_YER are EXOGENOUS: identical in both runs
id_err = abs(dY_lvl - (dC_lvl + dIB_lvl + dIH_lvl + dX_lvl - dM_lvl + dG_lvl + dIG_lvl + dIV_lvl + dCR_lvl));
id_ok  = id_err < 1e-4*abs(dY_lvl) + 1e-6;
frep('WALL G2 the impact response satisfies the demand identity EXACTLY:\n');
frep('        dY %.6f vs dC %.6f + dIB %.6f + dIH %.6f + dX %.6f - dM %.6f + dG %.6f\n', ...
     dY_lvl, dC_lvl, dIB_lvl, dIH_lvl, dX_lvl, dM_lvl, dG_lvl);
frep('        + dIG %.6f + dIV_L %.6f + dC_RDEV %.6f (ROW SP.K4: the full identity; REST_DEM and res exogenous, unmoved)\n', dIG_lvl, dIV_lvl, dCR_lvl);
frep('        |residual| = %.3e : %s\n', id_err, string(id_ok));
if ~id_ok, allpass = false; end
frep('        impact multiplier dY/dG = %.4f\n', dY_lvl/dG_lvl);

% ------------------------------------------------------------- the attribution
frep('\n--- ATTRIBUTION ---\n');
frep('THE CROWDING-OUT LEGS ARE EXPECTED TO MISS ON SIGN, and it was written down before\n');
frep('the run. Production''s certified answer has ln_C at %+.3f%% and ln_IB at %+.3f%% while\n', ...
     cert(strcmp({cert.name},'ln_C')).peak, cert(strcmp({cert.name},'ln_IB')).peak);
frep('GDP rises — that is CROWDING OUT, and it needs a policy REACTION.\n');
frep('\n⚠⚠⚠ §1.-79 MIGRATED THE TAYLOR RULE AND THESE LEGS DID NOT CLOSE. THE PREDICTION\n');
frep('THAT THEY WOULD IS THEREFORE FALSIFIED, AND IT IS RECORDED HERE RATHER THAN QUIETLY\n');
frep('RESTATED. §1.-75 wrote, and this script''s own header repeated: "the sign misses on\n');
frep('ln_C and ln_IB are NOT defects to chase — they are the missing Taylor rule, and they\n');
frep('close when a rule migrates". The rule has migrated. It is production''s own form at\n');
frep('freely estimated coefficients that come out close to production''s (rho 0.9616 vs\n');
frep('0.9576, beta_u 0.5954 vs 0.6440, alpha 1.0700 vs a calibrated 0.3001), and the legs\n');
frep('still miss.\n');
frep('\nWHAT THE RULE ACTUALLY DOES HERE, MEASURED rather than asserted:\n');
frep('  policy rate  AU_I_GAP   peak %+.6f %%/q @Q%d\n', dR_pk, dR_q);
frep('  long rate    AU_I10Y_GAP peak %+.6f %%/q @Q%d\n', dL_pk, dL_q);
frep('  unemployment AU_U_GAP   peak %+.6f pp  @Q%d\n', dU_pk, dU_q);
% ⛔⛔ M6 STAGE 3: THIS SENTENCE WAS A HARDCODED CLAIM ABOUT THREE NUMBERS PRINTED ONE
% LINE ABOVE IT, AND GATE G4 MADE IT FALSE WHILE THE NUMBERS REGENERATED CORRECTLY.
% It read: "The rule REACTS and in the right direction — spending raises output,
% unemployment falls, the rate rises." [superseded] After the Okun retirement the same
% run printed unemployment +0.43 pp and the policy rate -0.045 %/q directly above it.
% ⭑ THE FIX IS NOT TO RESTATE THE SENTENCE. It is to DERIVE it, so it cannot go stale
% again — the project's own rule that a superseded tool which still runs is a hazard and
% one that checks itself against the artefact is not.
frep('The rule REACTS: unemployment %s and the policy rate %s. ⭑ DERIVED from the three\n', ...
     sgnword(dU_pk, 'RISES', 'FALLS'), sgnword(dR_pk, 'RISES', 'FALLS'));
frep('numbers above, never asserted — this sentence was hardcoded until M6 STAGE 3 and\n');
frep('gate G4 falsified it while the numbers themselves stayed correct.\n');
if dU_pk > 0
    frep('⛔⛔ AND THE UNEMPLOYMENT SIGN IS WRONG AGAINST THE CERTIFICATE, which has a\n');
    frep('SPENDING INCREASE LOWERING unemployment. This is M6 STAGE 3''s headline cost and it\n');
    frep('is NAMED, not absorbed: AUSPAC''s AU_U_GAP is now production''s identity in the\n');
    frep('EMPLOYMENT gap (au_pac.mod:2684), and production determines that gap at :2196 as a\n');
    frep('FOUR-SECTOR composite whose NON-MARKET leg ln_N_nmk carries share_n_nmk = 0.31 —\n');
    frep('the very sector government spending drives. AUSPAC''s single aggregate employment\n');
    frep('host has no non-market leg at all, so spending cannot reach employment the way\n');
    frep('production''s does. ⇒ BLOCKED ON STAGE 8 (gate G12, the quasi-industries), and the\n');
    frep('coverage pin records it as ln_n_level | AU_N_LEVEL | SUBST.\n');
end
frep('The reaction is not enough to overturn the direct demand boost:\n');
frep('consumption''s only rate channel is the kind-ll AU_I_GAP component of its target at\n');
frep('au_c_tw_i, and business investment''s is AU_RKB_GAP through the long rate, both small\n');
frep('against a 1pp-of-GDP spending impulse. ⚠ AND THE EH DERIVATION UNDERSTATES THE LONG\n');
frep('RATE''S JOB HERE IN THE OTHER DIRECTION: blocks/financial.m excludes the rule''s own\n');
frep('reaction legs from the expected policy path (a NAMED DEBT stated there), so the\n');
frep('long rate is an upper bound on a tightening but the user-cost channel into IB is\n');
frep('still AUSPAC''s weakest — 6.2%% of certified on the monetary shock.\n');
frep('SO THE ATTRIBUTION MOVES: from "no policy reaction" to "the rate channels the\n');
frep('reaction has to work through are too weak". That is a DIFFERENT debt, it is named,\n');
frep('and nothing here may be retuned toward these legs.\n');
frep('\nWhat this exercise DOES test, and it is new: AUSPAC''s demand multiplier and the\n');
frep('identity that carries it. Every previous parity exercise ran through a rate or a\n');
frep('relative price; this one runs through the demand side alone.\n');
frep('\nR6: not conformance evidence for production, in either direction.\n');

frep('\n');
if allpass
    frep('PARITY 3 (1pp government spending): WALLS PASS — crowding-out legs miss, attributed\n');
else
    frep('PARITY 3 (1pp government spending): WALL FAILURE\n');
end
fclose(fid);
fprintf('govt_shock: report written to %s\n', report);
type(report);

function w = sgnword(x, pos, neg)
% ⭑ One place where a sign becomes a word, so no report sentence can disagree with the
% number it sits beside. M6 STAGE 3.
if x > 0, w = pos; elseif x < 0, w = neg; else, w = 'does not move'; end
end

% SP.FE1 (register §1.-997): every simulation here goes through auspac_simul_bw (R180, the production backward route).
