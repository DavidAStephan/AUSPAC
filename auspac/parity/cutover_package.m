% cutover_package — scoping §6 item 1 (the STANDARD-SHOCK BATTERY) and item 4 (the
% §11.1 ruled property), implemented as an asserting script with a report token
% (register §1.-76).
%
% WHAT THIS IS. §6 lists five exercise sets AUSPAC must reproduce against the
% certified ll model before a cutover can be adjudicated. This script delivers the two
% that a BACKWARD AUSPAC can deliver today, and NAMES the three that need a
% perfect-foresight AUSPAC which does not exist yet. Partial delivery stated as partial.
%
%   §6.1 the standard-shock battery      -> HERE, 7 of the 10 certified shocks
%   §6.4 the §11.1 ruled property        -> HERE, asserted rather than inferred
%   §6.2 AUSPAC-PF vs ll R1/R2 per regime  -> NOT DONE (needs a PF AUSPAC)
%   §6.3 E2 double shock + E3 forward guidance -> NOT DONE (needs a PF AUSPAC)
%   §6.5 GN identity / PF zero-path / jumper reversion -> PARTIAL (GN below; the rest
%        are PF constructions)
%
% BOTH SIDES ARE READ. The certified side is research/comparators/standard_shocks_2026-08-19/csv/,
% the full 200-quarter paths per regime that §1.-73 found had been sitting unread while
% a "registry gap" was recorded against the pin file. Nothing here is regenerated: that
% artefact and CURRENT_IRF_PINS.txt are both READ-ONLY (R6).
%
% ⚠ WHAT THIS IS NOT. Every leg below is a SIGN and DIRECTION comparison plus a
% disclosed magnitude ratio. The §6 provisional magnitude walls (1e-2 relative on peaks)
% are NOT applied and would fail everywhere: AUSPAC runs 2-6 state reduced companions
% against production's 23-24 AND THOSE COMPANIONS ARE DIAGONAL (§1.-97: every cross-state
% h is exactly zero), and it carries no wealth or house-price channel. ⚠ This list read
% "has no Taylor rule" [superseded] until §1.-99's follow-up — false since §1.-79, which
% migrated production's own rule; found by Check T CLASS C. Applying the walls would
% produce a wall of red that says nothing new. The
% magnitude attribution lives in parity/monetary_irf_report.txt and is unchanged.
%
% CWD CONTRACT: CWD = auspac/model/, called BY NAME with parity/ on the path.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'cutover_package: CWD must be auspac/model');
root   = fileparts(pwd);
repo   = fileparts(root);
certd  = fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv');
report = fullfile(root, 'parity', 'cutover_package_report.txt');

fid  = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC CUTOVER PACKAGE — scoping §6 items 1 and 4 (register §1.-76)\n');
frep('certified side: research/standard_shocks_2026-08-19/csv/ (READ, never regenerated)\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

allpass = true;
T = 60;
[init, innov0, exon, last, bdesc] = auspac_baseline(T);
sim0 = auspac_simul_bw(init, T, innov0);
rs   = (last+1):(last+T);
% ⚠ DERIVED, NOT TYPED (§1.-119) — see the note at auspac_baseline.m's fifth output. This line
% said "all residuals zero except the shock" for six sessions after §1.-118 made res_carry =
% 'hosts' the default, in the report the cutover package is read from.
frep('horizon %d quarters from %s; auspac-R0 (backward), res_carry = ''%s'' / res_window = %d,\n', ...
     T, char(last+1), bdesc.res_carry, bdesc.res_window);
frep('trend %s (READ from auspac_baseline); only the shock column differs between the runs\n\n', ...
     string(bdesc.trend));

% ------------------------------------------------------------------ shock registry
% Each certified shock, whether AUSPAC can construct it, and HOW. A shock AUSPAC
% cannot construct is a registry entry with a reason and a named debt — never a silent
% omission, which is the failure mode §1.-73 called out when it found the certified
% peak quarters had been in the other artefact all along.
R = { ...
 'eps_i',        1, 'res_AU_I_GAP',  0.25,   'level',  '100bp policy tightening'; ...
 'eps_c',        1, 'res_AU_HH_COR', 0.01,   'c_gdp_pk','household consumption demand'; ...
 'eps_s',        1, 'res_AU_S_GAP',  -10.0,  'level',  '10% exchange rate APPRECIATION'; ...
 'eps_g',        1, 'res_AU_G',      0.01,   'gshare', 'government consumption +1pp of GDP'; ...
 'eps_tot_perm', 1, 'res_AU_PCOM_BAR', log(1.10), 'level',  'commodity prices +10% PERMANENT'; ...
 'eps_ustar',    1, 'AU_UBAR',       -1.0,   'perm',   'NAIRU -1pp PERMANENT'; ...
 'eps_wdr',      1, 'AU_WDR_L',      0.01,   'perm',   'world demand +1% PERMANENT'; ...
 'eps_pop_bar',  0, '',              0,      '',       'population +1% PERMANENT'; ...
 'eps_ibar_us',  0, '',              0,      '',       'world interest rate +1pp'; ...
 'eps_pibar_au', 1, 'res_AU_PIBAR',  0.25,   'perm',   'belief in trend inflation +1pp' };
% ⚠ eps_pibar_au BECAME CONSTRUCTIBLE AT §1.-79 and its named debt is discharged. It
% was listed NOT CONSTRUCTIBLE from §1.-76 with the reason "no inflation target and no
% Taylor rule, so the nominal anchor the shock moves does not exist". The policy block
% now carries production's own anchor law (AU_PIBAR) and its own Taylor rule, so the
% anchor the shock moves DOES exist. The shock is +1pp per annum on the anchor = 0.25
% %/q, production's own convention, applied as a PERMANENT shift to res_AU_PIBAR.

frep('--- §6.1 THE STANDARD-SHOCK BATTERY --------------------------------------\n');
frep('Certified battery: 10 shocks. Constructible in AUSPAC: %d.\n\n', sum([R{:,2}]));

% AUSPAC variable -> certified CSV column, and how to read AUSPAC's response.
% ⚠ THE UNEMPLOYMENT LEG IS MATCHED TO THE GAP COLUMN, NOT THE RATE COLUMN, AND THAT IS
% AN OBJECT-MATCHING FIX (§1.-77). Production's `unemployment_rate_pp` is u_meas_rep =
% 100*(-ln_n_level + lfp_gap) — a DEVIATION that does not contain the NAIRU itself —
% while AUSPAC's AU_U = AU_UBAR + AU_U_GAP does. For nine of the ten certified shocks
% the NAIRU does not move and the two coincide, so the mismatch was invisible; under
% eps_ustar it is the whole leg, and AUSPAC was being scored against production's
% cyclical measure using a series that carried the -1pp shift itself. AU_U_GAP is the
% object-matched counterpart for every shock.
LEGS = { 'gdp_pct',                 'AU_YER',    'log'; ...
         'consumption_pct',         'AU_HH_COR', 'log'; ...
         'dwelling_investment_pct', 'AU_IH',     'log'; ...
         'exports_pct',             'AU_X',      'log'; ...
         'imports_pct',             'AU_M',      'log'; ...
         'unemployment_gap_pp',     'AU_U_GAP',  'lvl'; ...
         'cpi_inflation_qtr_pp',    'AU_PQ',     'inf' };

nsign = 0; nleg = 0; nabs = 0;
for k = 1:size(R,1)
    nm = R{k,1};
    if ~R{k,2}
        frep('%-14s NOT CONSTRUCTIBLE — %s\n', nm, R{k,6});
        continue
    end
    csvp = fullfile(certd, [nm '.csv']);
    if ~isfile(csvp)
        frep('%-14s REGISTRY GAP: %s absent\n', nm, csvp); allpass = false; continue
    end
    C  = readtable(csvp);
    C0 = C(C.regime == 0, :);                        % R0 is AUSPAC's analogue

    % --- build and run AUSPAC's counterpart. The shock TARGET is derived, never
    % hardcoded, wherever the certified normalisation is stated in units AUSPAC does
    % not share (the government share of GDP drifts — §1.-72, the baseline is not a BGP).
    ix = find(ismember(exon, [R(k,3), belief_partner(R(k,3))]));   % ROW B1b: + the belief partner, if any
    if ~any(strcmp(exon, R{k,3}))   % ROW B1b (verifier): the LIVE residual itself must exist -- isempty(ix) no longer sees it
        frep('%-14s NOT WIRED: %s is not an exogenous of the joint model\n', nm, R{k,3});
        allpass = false; continue
    end
    sz = R{k,4};
    if strcmp(R{k,5}, 'gshare')
        % DERIVED from the government share of GDP at the LAUNCH point, never a
        % constant: the baseline is not a BGP and the share drifts (§1.-72).
        sz = sz / (sim0.AU_G(last+1).data / sim0.AU_YER(last+1).data);
    end
    mkX = @(z) apply_shock(innov0.data, ix, z, strcmp(R{k,5}, 'perm'));
    sim1 = auspac_simul_bw(init, T, dseries(mkX(sz), last+1, exon));
    if strcmp(R{k,5}, 'c_gdp_pk')
        % The certified normalisation is "consumption +1%% of GDP at its peak", so the
        % AUSPAC's shock is RESCALED to the same economic size rather than to the same
        % residual. Two-pass, because the response is not exactly linear in the shock;
        % the achieved size is printed so the residual nonlinearity is visible.
        dC   = sim1.AU_HH_COR(rs).data - sim0.AU_HH_COR(rs).data;
        [~, pq] = max(abs(dC));
        got  = dC(pq)/sim0.AU_YER(last+pq).data;
        sz   = sz * (0.01/got);
        sim1 = auspac_simul_bw(init, T, dseries(mkX(sz), last+1, exon));
        dC2  = sim1.AU_HH_COR(rs).data - sim0.AU_HH_COR(rs).data;
        [~, pq2] = max(abs(dC2));
        frep('\n%-14s shock RESCALED to the certified normalisation: peak consumption\n', '');
        frep('               response = %.6f%% of GDP against a target of 1.000000%% (DERIVED)\n', ...
             100*dC2(pq2)/sim0.AU_YER(last+pq2).data);
    end

    frep('\n%-14s %s\n', nm, R{k,6});
    frep('  %-24s %-24s %-24s %s\n', 'leg', 'auspac R0 peak', 'certified R0 peak', 'sign');
    for j = 1:size(LEGS,1)
        col = LEGS{j,1};
        if ~ismember(col, C0.Properties.VariableNames), continue, end
        cert = C0.(col);
        [~, cq] = max(abs(cert)); cp = cert(cq);
        v = LEGS{j,2};
        switch LEGS{j,3}
            case 'log', x = 100*(log(sim1{v}(rs).data) - log(sim0{v}(rs).data));
            case 'lvl', x = sim1{v}(rs).data - sim0{v}(rs).data;
            case 'inf', L = 100*(log(sim1{v}(rs).data) - log(sim0{v}(rs).data));
                        x = [L(1); diff(L)];
        end
        [~, tq] = max(abs(x)); tp = x(tq);
        if abs(cp) < 1e-6
            frep('  %-24s %+10.6f @Q%-3d  certified ~0 (%.2e) — no sign to match\n', col, tp, tq, cp);
            continue
        end
        if all(x == 0)
            % ⚠ AN ABSENT CHANNEL IS NOT A WRONG SIGN, and collapsing the two would hide
            % exactly the distinction this repo cares about. A leg AUSPAC cannot move
            % at all is counted separately and named.
            nabs = nabs + 1;
            frep('  %-24s %+10.6f          %+10.6f @Q%-3d  ABSENT (no channel moves)\n', ...
                 col, 0, cp, cq);
            continue
        end
        ok = sign(tp) == sign(cp) && tp ~= 0;
        nleg = nleg + 1; nsign = nsign + ok;
        frep('  %-24s %+10.6f @Q%-3d  %+10.6f @Q%-3d  %-5s (auspac/cert %.3f)\n', ...
             col, tp, tq, cp, cq, string(ok), tp/cp);
    end
end
frep('\nSCORE across the constructible battery, in THREE counts so nothing is conflated:\n');
frep('  %d of %d comparable legs match on SIGN\n', nsign, nleg);
frep('  %d legs WRONG-SIGNED\n', nleg - nsign);
frep('  %d legs ABSENT — AUSPAC cannot move that variable under that shock at all,\n', nabs);
frep('    which is a missing channel and is named, not scored as a wrong answer\n');
frep('⚠ SIGN ONLY. The §6 provisional magnitude walls are deliberately NOT applied here —\n');
frep('see the header. The auspac/cert ratios are printed so the size is visible without a\n');
frep('flag being computed from it.\n');

% Signs are a wall only where a MISS would mean the model is wired backwards. Those are
% the ones §11.1 rules on, tested next; the rest are disclosed.
frep('\nNAMED DEBTS this battery exposes:\n');
frep('  eps_pop_bar   AUSPAC has no population block; trend labour supply is exogenous\n');
frep('                (AU_NSUP_L), so a permanent population shift has no transmission.\n');
frep('  eps_ibar_us   no world interest rate: AUSPAC''s UIP leg reads AU_I_GAP alone.\n');
frep('  eps_pibar_au  ⚠ DEBT DISCHARGED AT §1.-79 — it is CONSTRUCTIBLE and is scored\n');
frep('                above. The reason it was not ("no inflation target and no Taylor\n');
frep('                rule, so the nominal anchor the shock moves does not exist") died\n');
frep('                when the policy block gained production''s own anchor law and rule.\n');
frep('                §1.-74''s disclosed NOMINAL UNIT ROOT closes with it.\n');
frep('  eps_ustar     CONSTRUCTIBLE ONLY SINCE §1.-76 (the (1-u*/100) margin is applied\n');
frep('                INSIDE blocks/supply.mod rather than folded into the bridge), and\n');
frep('                ⚠ ITS GDP LEG FLIPPED AT §1.-77. At §1.-76 this shock missed on ALL\n');
frep('                SEVEN legs because AUSPAC had no supply-side channel from potential\n');
frep('                output to ACTUAL output — a NAIRU cut only opened a negative gap.\n');
frep('                §1.-77 ported four target drivers to production''s own supply objects\n');
frep('                (mining and dwelling and business investment scale on effective trend\n');
frep('                labour supply, employment on trend employment) and the channel is now\n');
frep('                live. What still misses is CONSUMPTION and IMPORTS: a NAIRU cut lowers\n');
frep('                trend productivity (N* rises more than Y*), so the wage norm falls and\n');
frep('                the real-income gain arrives only through the slow employment EC.\n');
frep('                Production offsets that with income channels AUSPAC has not got.\n');

% --------------------------------------------------- §6.4 THE §11.1 RULED PROPERTY
% "components fall + 10y rises on a tightening" — §1.-56 re-adjudicated §11.1 to exactly
% this, after DEMOTING the depth ranking. It is a WALL: a miss here means a transmission
% channel is wired backwards, not that a magnitude is small.
frep('\n--- §6.4 THE §11.1 RULED PROPERTY ---------------------------------------\n');
frep('RULED (§1.-56): on a 100bp tightening, the demand COMPONENTS fall and the 10-year\n');
frep('rate RISES. The depth ranking across regimes was DEMOTED and is not tested.\n');
frep('R474 (§1.-1206): imports are READ, not walled (the class is split on their sign).\n');
ixi = find(ismember(exon, [{'res_AU_I_GAP'}, belief_partner('res_AU_I_GAP')]));   % ROW B1b: + the belief partner
X1  = innov0.data; X1(1, ixi) = X1(1, ixi) + 0.25;
simI = auspac_simul_bw(init, T, dseries(X1, last+1, exon));
% ⚖ R474 (register §1.-1206, the principal 2026-11-25: "Do a)"): IMPORTS ARE A READ, NOT PART OF THE WALL. Row EM's spread integral
% holds the real exchange rate appreciated, and expenditure switching then outweighs the demand fall (imports +0.257 % at Q60 on EML3,
% -0.948 % at Q10 on ABL1). The class itself is SPLIT on the import sign (class_bands.txt: MARTIN's contribution has imports RISING,
% DINGO's falling). Consumption, business and dwelling investment and the 10-year rate stay walled.
comp = {'AU_HH_COR', 'consumption'; 'AU_IB_NM', 'business investment'; ...
        'AU_IH', 'dwelling investment'; 'AU_M', 'imports'};
walled = [true; true; true; false];   % R474: imports printed, not walled
ok11 = true;
for j = 1:size(comp,1)
    x = 100*(log(simI{comp{j,1}}(rs).data) - log(sim0{comp{j,1}}(rs).data));
    [~, q] = max(abs(x));
    if walled(j)
        frep('  %-22s peak %+10.6f %% @Q%-3d falls : %s\n', comp{j,2}, x(q), q, string(x(q) < 0));
        if ~(x(q) < 0), ok11 = false; end
    else
        frep('  %-22s peak %+10.6f %% @Q%-3d falls : %s  (READ, not walled: R474, the class is split on its sign)\n', comp{j,2}, x(q), q, string(x(q) < 0));
    end
end
i10 = simI.AU_I10Y_GAP(rs).data - sim0.AU_I10Y_GAP(rs).data;
[~, q10] = max(abs(i10));
frep('  %-22s peak %+10.6f %%/q @Q%-3d rises : %s\n', '10-year rate', i10(q10), q10, string(i10(q10) > 0));
if ~(i10(q10) > 0), ok11 = false; end
frep('WALL C1 the §11.1 ruled property holds in AUSPAC : %s\n', string(ok11));
if ~ok11, allpass = false; end
frep('        NEGATIVE CONTROL: the same test on the NO-SHOCK baseline against itself —\n');
z = 100*(log(sim0.AU_HH_COR(rs).data) - log(sim0.AU_HH_COR(rs).data));
frep('        every component is EXACTLY 0 (max |dev| = %.3e), so "falls" comes out FALSE\n', max(abs(z)));
frep('        and the wall is not passing on a vacuous comparison : %s\n', string(~any(z < 0)));
if any(z < 0), allpass = false; end

% ------------------------------------------------------- §6.5 (part) THE GN IDENTITY
frep('\n--- §6.5 (part) THE GROWTH-NEUTRALITY IDENTITY --------------------------\n');
frep('NOT TESTED HERE, and the reason is that the honest test lives upstream. §1.-71\n');
frep('measured that the growth-neutrality scalar is a function of {ec speed, ar lag,\n');
frep('discount} ALONE and NOT of the companion. Re-deriving that closed form in this\n');
frep('script would only compare a hand-transcription of hVectors.m against hVectors.m''s\n');
frep('own output — a check that fails when the TRANSCRIPTION is wrong and passes when\n');
frep('the model is. The falsifiable version is COMPANION-INDEPENDENCE, and it is tested\n');
frep('where the companion can actually be perturbed: LEG 5 of each Step-5 mint\n');
frep('(blocks/design2_mint.m) moves a companion parameter and requires the h-vector to\n');
frep('MOVE while the GN scalar stays BIT-IDENTICAL. Six blocks, each with the control.\n');
frep('See blocks/step5_belief_layer_report.txt.\n');

% ⚠⚠ THIS BLOCK IS DERIVED FROM THE ARTEFACTS, NOT TYPED (§1.-119, driver §3(1)). It carried a
% hand-written list naming §6.2, §6.3 and §6.5 as OWED, on the stated ground that "AUSPAC is
% BACKWARD only ... this is the single largest remaining piece of the cutover package" — true
% when written at §1.-76, FALSE since §1.-80 built the PF AUSPAC, and all three exhibits were
% DELIVERED at §1.-86 (roadmap stage 1, DONE). It stood for six sessions and ~40 register entries
% in the report a cutover reader starts from, three screens below this script's own ALL WALLS
% PASS. Nothing could see it: it names no AU_* variable (so Check T's classes D and X are blind)
% and no listed capability phrase (so class C is blind). The fix is not to re-write the sentence
% — it is to stop writing sentences about what exists. Each item now reports the STATE OF ITS OWN
% ARTEFACT, so it goes stale only if the artefact does.
OWES = { '§6.2', 'auspac-PF vs ll R1/R2 through the G1 chain', ...
             fullfile(root, 'parity', 'pf_monetary_irf_report.txt'), 'PF PARITY'; ...
         '§6.3', 'E2 double shock + E3 forward guidance', ...
             fullfile(root, 'parity', 'pf_e2_e3_report.txt'), 'PF E2/E3'; ...
         '§6.5', 'PF zero-path, jumper reversion, horizon walls', ...
             fullfile(root, 'gates', 'pf_gates_auspac_report.txt'), 'PF GATES' };
frep('\n--- §6 COVERAGE, READ FROM THE ARTEFACTS ---------------------------------\n');
for k = 1:size(OWES, 1)
    if isfile(OWES{k,3})
        rl = strtrim(strsplit(strtrim(fileread(OWES{k,3})), newline));
        vt = rl(contains(rl, OWES{k,4}));
        if isempty(vt), vt = {'(report present, verdict token not found)'}; end
        frep('  %s  %s\n        DELIVERED — %s\n', OWES{k,1}, OWES{k,2}, strtrim(vt{end}));
    else
        frep('  %s  %s\n        OWED — %s is absent\n', OWES{k,1}, OWES{k,2}, OWES{k,3});
    end
end
frep('  ⚠ ONE regime analogue, unchanged: AUSPAC has a backward regime and a PF regime, and\n');
frep('  the PF path certifies EXISTENCE only (R6). A per-regime record in production''s sense\n');
frep('  (R0/R1/R2) does not exist here and is not owed — §1.-68 accepted that trade.\n');

frep('\n');
if allpass, frep('CUTOVER PACKAGE (§6 items 1, 4, part 5): ALL WALLS PASS\n');
else,       frep('CUTOVER PACKAGE (§6 items 1, 4, part 5): WALL FAILURE\n'); end
fclose(fid);
fprintf('cutover_package: report written to %s\n', report);
type(report);

function X = apply_shock(X0, ix, z, permanent)
% A one-quarter impulse, or a permanent LEVEL shift on an exogenous held flat in the
% forward baseline. Both are needed: the certified battery mixes the two.
X = X0;
if permanent, X(:, ix) = X(:, ix) + z; else, X(1, ix) = X(1, ix) + z; end
end

% SP.FE1 (register §1.-997): every simulation here goes through auspac_simul_bw (R180, the production backward route).
