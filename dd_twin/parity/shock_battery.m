% shock_battery — STAGE 1 of the RDP driver (research/sessions_archive/NEXT_SESSION_dd_twin_RDP.md §2/§3):
% the SIX certified standard shocks that had no twin-vs-certified comparison, plus the
% recorded NULL-PORT VERDICT for the one that cannot have one.
%
% Rule: research/paper_rdp/dd_twin_rdp_2026-08-23/DECISION_RULE_P40.md, pre-registered before this
% file was written and NOT edited afterwards.
%
% WHAT THIS IS AND IS NOT. It is a NEW report. It writes nothing that the sealed parity
% record contains (dd_twin/parity/frozen_parity_record/MANIFEST.txt reads SEALED: yes), it
% re-runs no battery item, and it reads production without executing it. Driver §4
% non-negotiables 2 and 4: production is the ARCHIVED CERTIFIED REFERENCE VINTAGE — reading
% it is required, editing or RE-RUNNING it is not permitted, because the CSVs already ARE
% that vintage's output and a re-run would create a third artefact able to disagree with
% both the CSVs and the pin file.
%
% THE ANCHOR IS VERIFIED RATHER THAN ASSUMED (driver §2): `git hash-object archive/au_pac.mod`
% must still equal 81152876c356c591092d579de017fe671ace2b20. If it does not, the CSVs are
% stale and THAT is the finding — the assertion below is the whole point, not a formality.
%
% THE THREE TIERS ARE §1.-120's, UNCHANGED AND NOT RE-LITIGATED:
%   TIER 1 STRUCTURAL  sign of the peak (or of the long-run level, see C2).  BLOCKS.
%   TIER 2 PHASE       peak-quarter exactness.                              BLOCKS.
%   TIER 3 MAGNITUDE   relative miss vs the RETAINED 1e-2 band.  COMPARATOR, NO FLAG.
%
% CWD CONTRACT: runs with CWD = dd_twin/model/, called BY NAME with parity/ on the path —
% never via run(). Judge by shock_battery_report.txt's final token, never the exit code
% (§1.-66: MATLAB R2026a segfaults at teardown), and only after the run has settled.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'shock_battery: CWD must be dd_twin/model');
root    = fileparts(pwd);                                  % dd_twin/
repo    = fileparts(root);                                 % repo root
csvdir  = fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv');
pinfile = fullfile(repo, 'dd_twin', 'ported', 'CURRENT_IRF_PINS.txt');
report  = fullfile(root, 'parity', 'shock_battery_report.txt');

assert(isfolder(csvdir), 'shock_battery: certified CSV battery not found at %s', csvdir);

fid  = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});

frep('dd-twin STAGE 1 — THE SIX REMAINING CERTIFIED SHOCKS, plus the eps_ibar_us NULL PORT\n');
frep('driver research/NEXT_SESSION_dd_twin_RDP.md §2; rule DECISION_RULE_P40.md (pre-registered)\n');
frep('run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

% ================================================================= THE ANCHOR
% ⚠ git hash-object, NOT shasum -a 1: it prefixes "blob <len>\0" and a reader who recomputes
% the wrong way reads a mismatch as corruption (PORT_COMPLETE.md §5).
ANCHOR = '81152876c356c591092d579de017fe671ace2b20';
[st, out] = system(sprintf('cd %s && git hash-object archive/au_pac.mod', repo));
livehash = strtrim(out);
anchor_ok = (st == 0) && strcmp(livehash, ANCHOR);
frep('\nCERTIFIED ANCHOR (driver §2 — verify the anchor, do NOT re-run production):\n');
frep('  git hash-object archive/au_pac.mod = %s\n', livehash);
frep('  archived reference vintage        = %s\n', ANCHOR);
frep('  ANCHOR HOLDS : %s   %s\n', string(anchor_ok), ...
     "(if false: the CSVs are stale and THAT is the finding — not a formality)");
assert(anchor_ok, ['shock_battery: the ll reference vintage has MOVED. The certified CSVs ' ...
                   'are no longer its output. STOP and record it (driver §2).']);

% ============================================ the certified normalisation index (READ)
IX = readtable(fullfile(csvdir, 'shock_index.csv'), 'TextType', 'string');
getix = @(nm) IX(strcmp(IX.shock, nm), :);

% =================================================================== the twin baseline
% ⚠ T = 200 matches the certified horizon EXACTLY, so quarter k means the same thing on both
% sides. It is longer than every existing parity exercise (T = 60) and longer than §1.-77's
% baseline-share validity note (~Q137) — legitimate ONLY because every leg here is a
% DIFFERENCE of two simulations from the same baseline, so a common drift cancels. Rule P40
% K2 is the kill clause if that turns out to be wrong.
T  = 200;
[init, innov0, exon, last, bdesc] = twin_baseline(T);
sim0 = simul_backward_model(init, T, innov0);
rs   = (last+1):(last+T);

frep('\nTWIN BASELINE (READ from twin_baseline, never typed — §1.-119):\n');
frep('  T = %d quarters from %s ; res_carry = ''%s'' ; res_window = %d ; res_decay = %.3g\n', ...
     T, char(last+1), bdesc.res_carry, bdesc.res_window, bdesc.res_decay);
frep('  trend %s ; eff_regime ''%s'' ; rest_g ''%s''\n', ...
     string(bdesc.trend), bdesc.eff_regime, bdesc.rest_g);
frep('  ⚠ the residual-carry convention is INERT here: every leg DIFFERENCES two simulations\n');
frep('    from the same baseline, so a carried residual cancels exactly (parity 1''s property).\n');

% ============================================================ C1: THE LEG MAP
% Certified column -> twin object. ONE column has NO twin counterpart and is NAMED AND PRINTED
% AS NULL rather than silently dropped (rule P40 C1). The map itself lives in shock_legs.m.
%   govt_investment_pct            [superseded 2026-09-02, ladder row 0.1] was NULL on the ground
%                                  "the twin's fiscal block carries AU_G only; no public
%                                  investment" -- FALSE since M5 STEP B+C (fiscal.mod:346 carries
%                                  production's dln_ig law on AU_IG). NOW SCORED on AU_IG.
%   cpi_inflation_yy_pp            ADDED 2026-09-02 (row 0.1): the year-ended leg, derived on BOTH
%                                  sides by the same 4-quarter sum (shock_cert_derived.m).
%   gdp_deflator_inflation_qtr_pp  ⛔ THE GROUND STATED HERE WAS FALSE AND IS CORRECTED IN
%                                  shock_legs.m (register §1.-270): the AU_PQ SPLIT made
%                                  AU_PQ_NM the PAC host AND put it in the panel. The leg
%                                  stays NULL on a DIFFERENT and true ground -- the certified
%                                  column is production's piQ, a GDP deflator including the
%                                  MINING slice, and the twin has only a NON-MINING VA
%                                  deflator. ⚠ It is the largest unscored impulse on
%                                  eps_tot_perm (+1.1888 @Q1). See shock_legs.m's note.
dl  = @(s1, s0, v) 100*(log(s1{v}(rs).data) - log(s0{v}(rs).data));
dlv = @(s1, s0, v) s1{v}(rs).data - s0{v}(rs).data;
dib = @(s1, s0) 100*(log(s1.AU_IB_M(rs).data + s1.AU_IB_NM(rs).data) ...
                   - log(s0.AU_IB_M(rs).data + s0.AU_IB_NM(rs).data));
% quarterly CPI-inflation DEVIATION, parity 1's own construction: the price-level deviation
% differenced, with Q1 read against a ZERO pre-shock deviation. `diff([0; d])` is exactly
% parity 1's `[d(1); diff(d)]` and uses builtins only.
dpi = @(s1, s0) diff([0; dl(s1, s0, 'AU_PQ')]);

[LEGS, SHADOW] = shock_legs(rs);   % factored out at rule P51 §4 — a NO-OP asserted by token identity (P51-A);
                                   % SHADOW (ladder row 0.1): printed beside a NULL leg, never scored
% §1.-250: the Check Z ratchet, READ ONCE and READ-ONLY. Its TEXT is never imported --
% only the fact that a row exists and its verdict word (see load_zpin's header).
ZPIN = load_zpin();

% ================================================== THE ATTRIBUTION REGISTRY (rule P40 C6)
% ⛔ WRITTEN BEFORE THE FIRST RUN AND FROZEN BY KILL CLAUSE K6. Adding an entry after seeing
% a miss it would excuse converts a NEW FINDING into an attributed one, which is the
% laundering §1.-125 refused. A genuinely new attribution is recorded in the FINDINGS memo as
% a NEW FINDING WITH A PROPOSED ATTRIBUTION — a different and honest thing.
%
% ⚠⚠⚠ K6 RESTATED 2026-08-24 (RULING R4-2, principal-DELEGATED; register §1.-156). K6 forbids
% ADDING an attribution, or WIDENING an existing one, after seeing the miss it would excuse. It
% does NOT protect an entry whose factual basis a LANDED PORT has eliminated: leaving such an
% entry frozen keeps a FALSE EXCUSE alive, which hides a live IRF gap and is the opposite of
% what this battery measures. A correction that NARROWS or REMOVES an excuse is PERMITTED, must
% CITE THE PORT that paid the grounds, and must be recorded in that step's findings. The
% anti-laundering direction stays closed; only the strictening direction opens.
% Three entries were corrected under that restatement at P64 — each marked [R4-2] below.
%
% Each entry declares WHICH TIERS IT CAN EXCUSE, because a magnitude absence does not excuse
% a SIGN miss and saying otherwise is what makes a registry a rubber stamp.
%   {shock or '*', leg or '*', tiers, text}
ATTR = {
 % ---- leg-level, any shock -------------------------------------------------------------
 '*','consumption_pct','23', ['§1.-125 (C): consumption phase is UNREACHABLE at any host speed in ' ...
   'the twin-to-production range, RULED and RED. Magnitude: yh_ratio_hat is 54.6 % of production''s ' ...
   'consumption expectation and the twin carries no income-ratio belief state (§1.-119).']
 '*','business_investment_pct','23', ['§1.-125 (A) SPEED-EXPLAINED (S-3): the certified quarter is ' ...
   'reachable at au_ecm_pac_binv ~0.0848, recorded as a sized opportunity and NOT chased. ' ...
   'Magnitude: the §1.-79 D2 weak-rate-channel debt, measured at ~14 % of AU_IB_NM''s peak ' ...
   'through user cost with ~87 % from the §1.-78 accelerator.']
 '*','dwelling_investment_pct','23', ['§1.-125 (A) SPEED-EXPLAINED (S-3): reachable at ' ...
   'au_ecm_pac_ih ~0.1827. Magnitude: ih''s a_ih_ph / a_ih_pnew house-price legs are MEASURED ' ...
   'ABSENT AND PERMANENT — the twin has no house-price index and no IH deflator (§1.-96).']
 '*','cpi_inflation_qtr_pp','23', ['§1.-125 (C): the price peak is UNREACHABLE at any speed in ' ...
   'range, RULED and RED. Magnitude: AU_PIW_GAP carries production''s DOMINANT price loading ' ...
   '(a_pQ_w = 0.4367); DRIVERLESS until P50 (§1.-138) — its realized law is now live and ' ...
   'CHECK X passes on it.']
 '*','exports_pct','3', ['[R4-2, CORRECTED 2026-08-24] The prior text — "exports'' w_x_res / ' ...
   'w_x_ag are 61.6 %% of that block''s weight and are MEASURED ABSENT (§1.-100): the twin''s ' ...
   'AU_X_O carries world demand alone" — was PAID AT P64 (§1.-154): AU_X_O now carries the ' ...
   'mining-capacity leg at w_x_res and the farm weight rides the world-demand trend. What ' ...
   'REMAINS is narrower: farm capacity ln_Q_ag has no twin series and is substituted; price ' ...
   'competitiveness is the AU_S_GAP proxy, not production''s deflator ratio.']
 '*','unemployment_rate_pp','3', ['object difference, disclosed: production''s u_meas_rep is a ' ...
   'CYCLICAL deviation 100*(-ln_n_level + lfp_gap) (au_pac.mod:2739) carrying a PARTICIPATION leg ' ...
   'the twin has no counterpart for; the twin''s AU_U is a LEVEL.']
 '*','unemployment_gap_pp','3', ['the unemployment gap is derived from the output gap through ' ...
   'au_okun, so it inherits the whole magnitude gap of the output response and carries no ' ...
   'independent magnitude information (parity 1''s standing statement).']
 '*','govt_consumption_pct','123', ['⭑ OPPOSITE SIGN BY CONSTRUCTION, and it is a wiring fact not ' ...
   'a defect: the twin''s AU_G_O = au_fisc_tar_const + au_g_share*log(AU_YER(-1)) is a SHARE RULE ' ...
   'on lagged GDP, so government spending MOVES WITH GDP. Production''s ln_G has NO output-gap ' ...
   'feedback at all — au_pac.mod:1475 reads `phi_g = 0; // RETIRED 2026-08-18 (register §1.-60, ' ...
   'principal-directed; was -0.1 calibrated-untested)` — so what remains on production''s side is ' ...
   'the tau_G transfer stabiliser at alpha_tauG_y = 0.05 and the debt rule. ⚠ THIS ENTRY SAID ' ...
   '"phi_g = -0.1 (COUNTERcyclical)" UNTIL RULE P46: I copied the value out of a §1.-57-era ' ...
   'register paragraph instead of running model_facts.py, which is the failure mode CLAUDE.md ' ...
   'names as this project''s dominant one. Value now READ from the compiled model.']
 '*','real_exchange_rate_pct','123', ['object mismatch + a one-driver equation: the twin''s ' ...
   'AU_S_GAP is a NOMINAL TWI gap and production''s is a REAL exchange-rate gap; and the twin''s ' ...
   'AU_S_GAP = au_s_rho*AU_S_GAP(-1) - au_s_uip*AU_I10Y_GAP has EXACTLY ONE driver, the domestic ' ...
   'long rate. No terms-of-trade leg, no world rate, no trade balance.']
 '*','policy_rate_ann_pp','3', ['the BELIEF/REALIZED persistence wedge (§1.-79), which is ' ...
   'production''s own design and not a defect: the twin''s realized Taylor rule runs against a ' ...
   'reduced perceived law, exactly production''s insulated-belief-VAR split.']
 '*','policy_rate_qtr_pp','3', 'as policy_rate_ann_pp — the same object at the quarterly bridge.'
 '*','imports_pct','3', ['[R4-2, CORRECTED 2026-08-24] The prior text — "the twin''s AU_M_O ' ...
   'reads absorption AU_IAD_L alone" — was PAID AT P64 (§1.-154): AU_M_O now carries the ' ...
   'S-gap and output-gap legs at production''s own timing. What REMAINS is the 5 %% energy ' ...
   'sub-block folded into one series, the absent q_iad_* within-leg intensities, and the ' ...
   'relative import price carried by the AU_S_GAP proxy rather than p_M_ne_level.']
 % ---- shock-level ----------------------------------------------------------------------
 'eps_ustar','*','23', ['⚠⚠ D1, THE CIRCULAR NAIRU, AND IT IS PRODUCTION''S DEFECT AS MUCH AS THE ' ...
   'TWIN''S: potential output is defined off a gap that is itself measured against potential ' ...
   '(§1.-76). A NAIRU shock in a model whose NAIRU is gap-identified is exactly where that debt ' ...
   'becomes visible. PLUS a CONVENTION MISMATCH the normalisation cannot remove: production''s ' ...
   'u_star_gap is AR(rho_ustar = 0.97) and STATIONARY; the twin''s AU_UBAR is an exogenous LEVEL ' ...
   'with no law at all. ARM B measures the size of that mismatch. DO NOT FIX D1 HERE.']
 'eps_pop_bar','*','23', ['⚠ POPULATION IS CARRIED TWICE (§1.-96, a disclosed debt): AU_POP_L is ' ...
   'log total population and reaches ONLY AU_HD_GAP, in DIFFERENCES; AU_NSUP_L / AU_LSUP_L are ' ...
   'trend labour supply and are the ONLY population content in AU_ELS_L, hence in potential ' ...
   'output and the three investment targets. PLUS n_nm''s population leg was KILLED at K7 on a ' ...
   'perceived persistence of 0.9863, above the MEASURED kind-ll ceiling (§1.-99).']
 'eps_wdr','*','3', ['[R4-2, NARROWED 2026-08-24] The first half — "the twin has ONE ' ...
   'world-demand channel, AU_X_O = ... + au_x_wdr*AU_WDR_L(-1)" — was PAID AT P64 (§1.-154): ' ...
   'the export target now carries the capacity and competitiveness legs too, and the ' ...
   'coefficient is au_x_wdr_eff. The SECOND half SURVIVES and is the live grounds: production ' ...
   'ALSO routes world demand into MARKET POTENTIAL through kappa_xq (CURRENT_IRF_PINS.txt''s ' ...
   'own eps_wdr note; §1.-58 A6 / the theta-zero closure), which is why its permanent ' ...
   'world-demand boom opens almost no gap. That channel is STILL ABSENT — P68''s object.']
 'eps_pibar_au','*','23', ['the twin''s AU_PIBAR is an ENDOGENOUS AR with an indexation term ' ...
   '(au_lambda_pibar, au_omega_pibar on lagged actual CPI inflation), so a residual impulse is ' ...
   'not a clean permanent target step; production''s pibar_au is its own exogenous process.']
 'eps_s','*','3', ['the twin''s FX object is a NOMINAL TWI gap shocked in its own residual, ' ...
   'against a certified REAL exchange rate 100*s_gap + s_bar. The Q1 normalisation is exact; ' ...
   'everything after it runs through two different objects'' own persistence.']
};

% ======================================================= THE SHOCK DEFINITIONS
% ⚠ FACTORED OUT AT RULE P41 §1 into parity/shock_defs.m, because phase_attribution.m needs
% the SAME table and a second copy would drift. The refactor is asserted to be a NO-OP for
% every number in this report (rule P41 K4).
S = shock_defs();

% ============================================================ the run
BAND    = 1e-2;     % the RETAINED reference band — printed, no longer a flag (§1.-120)
NEGL    = negl_floor();   % C3: certified peaks below this are CERT-NEGLIGIBLE (no sign flag).
                    % READ from dd_twin/parity/negl_floor.m (row KE2, §1.-378), no longer typed.
NEGL_ESC= 5e-2;     % C3: ... unless the TWIN peaks above this, which ESCALATES to a finding
PHQ     = 0.95;     % C2: a certified peak in the last 5 % of the horizon => PHASE UNAVAILABLE

t1_ok = true; t2_ok = true;
tot = struct('legs',0,'t1p',0,'t1f',0,'t2p',0,'t2f',0,'t3n',0,'t3out',0, ...
             'negl',0,'esc',0,'phun',0,'null',0,'unattr',0,'attr',0, ...
             'dup',0,'zcov',0,'nonprim',0);   % §1.-250 E4 reclassifiers, each counted SEPARATELY
UNATTR = {};   ESC = {};   NORMFAIL = {};

pintxt = fileread(pinfile);
% the REGIME=0 conditional-shock section ONLY: the pin file repeats eps_wdr under REGIME=2 and
% REGIME=1 later, and an unanchored search would silently read the wrong regime.
r0 = regexp(pintxt, '== REGIME=0 other conditional shocks ==(.*?)\n== ', 'tokens', 'once');
r0txt = ''; if ~isempty(r0), r0txt = r0{1}; end
suptxt = regexp(pintxt, '== supply-side multipliers \(REGIME=0[^\n]*\n(.*?)\n== ', 'tokens', 'once');
if isempty(suptxt), suptxt = {''}; end

for k = 1:numel(S)
    sh = S(k);
    ixr = getix(sh.cert);
    assert(height(ixr) == 1, 'shock_battery: %s not in shock_index.csv', sh.cert);
    target = ixr.target_size;

    frep('\n\n');
    frep('================================================================================\n');
    frep('%s — %s\n', upper(sh.cert), sh.label);
    frep('================================================================================\n');
    frep('  certified normalisation : %s -> %+.4f   (impulse_R0 used by production = %.8g)\n', ...
         string(ixr.normalised_to), target, ixr.impulse_R0);
    frep('  twin instrument         : %s  [%s]\n', strjoin(sh.exo, ' + '), sh.kind);
    frep('  note                    : %s\n', sh.note);
    if ~sh.primary
        frep('  ⚠ THIS ARM IS NOT THE PRIMARY. Its tier-1/tier-2 verdicts are PRINTED and do NOT\n');
        frep('    enter the token (rule P40 C5, fixed before the run).\n');
    end

    % ---- certified side: the CSV, regime 0 ------------------------------------------
    C = readtable(fullfile(csvdir, [sh.cert '.csv']));
    C = shock_cert_derived(C);   % ladder row 0.1: appends cpi_inflation_yy_pp (carries CONTROL L01-C1)
    C = C(C.regime == 0, :);
    assert(height(C) > 0, 'shock_battery: no regime-0 rows for %s', sh.cert);
    HC = height(C);

    % ---- twin side: two-pass normalisation ------------------------------------------
    % ⚠ THE TWIN IS NONLINEAR, so scaling an impulse does not scale the response. Pass 1
    % measures `base` at a trial size; pass 2 runs at target/base; the ACHIEVED
    % normalisation is then RECOMPUTED and printed. Rule P40 §2(3) / K3.
    trial = 1.0;
    [s1, ~]    = shock_run_arm(sh, trial, innov0, exon, init, T, last);
    b1         = shock_base_of(sh.base_kind, s1, sim0, rs, last);
    if abs(b1) < 1e-12
        frep('\n  ⛔ NORMALISATION BASE IS %.3e — BELOW THE 1e-12 FLOOR.\n', b1);
        frep('     That is make_shock_csvs.m''s OWN skip criterion, applied to the twin: the\n');
        frep('     certified normalisation (%s) is UNDEFINED for this arm because the twin\n', string(ixr.normalised_to));
        frep('     object it is defined on DOES NOT MOVE under this instrument.\n');
        frep('     This arm produces NO comparable legs and is reported as a MEASURED STRUCTURAL\n');
        frep('     FACT, not as a failure. See the arm''s note above.\n');
        % Still worth showing what the arm DOES do, unnormalised, since that is the finding.
        frep('\n     WHAT THE ARM DOES DO, at the trial impulse %+.4g (UNNORMALISED, so magnitudes\n', trial);
        frep('     are not comparable — the SHAPE is the point):\n');
        for j = 1:size(LEGS,1)
            if isempty(LEGS{j,3}), continue, end
            x = LEGS{j,3}(s1, sim0);
            [~, iq] = max(abs(x));
            if abs(x(iq)) < 1e-10, continue, end
            frep('       %-30s peak %+11.6f @Q%-4d  Q%d %+11.6f\n', ...
                 LEGS{j,1}, x(iq), iq, T, x(end));
        end
        continue
    end
    scale = target / b1 * trial;
    [s1, dbg] = shock_run_arm(sh, scale, innov0, exon, init, T, last);
    b2        = shock_base_of(sh.base_kind, s1, sim0, rs, last);
    normerr   = abs(b2 - target) / abs(target);
    frep('\n  NORMALISATION (two-pass, because the twin is NONLINEAR):\n');
    frep('    pass 1 impulse %+.6g -> base %+.6g ; scale = target/base = %+.6g\n', trial, b1, scale);
    frep('    pass 2 impulse %+.6g -> ACHIEVED base %+.6g against a target of %+.6g\n', scale, b2, target);
    frep('    achieved normalisation error = %.4f %% (rule P40 K3 wall 1 %%) : %s\n', ...
         100*normerr, string(normerr < 0.01));
    frep('    %s\n', dbg);
    if normerr >= 0.01
        NORMFAIL{end+1} = sh.cert; %#ok<SAGROW>
        frep('    ⚠⚠ K3: TIER 3 COMPARATORS FOR THIS SHOCK ARE **NOT LIKE-FOR-LIKE** and are\n');
        frep('       marked so at every leg. TIER 1 and TIER 2 survive — sign and peak quarter\n');
        frep('       are invariant to a monotone rescale.\n');
    end

    % ---- the legs -------------------------------------------------------------------
    frep('\n  %-30s %-24s %-24s %s\n', 'certified leg', 'CERTIFIED (R0)', 'TWIN', 'verdicts');
    frep('  %s\n', repmat('-', 1, 100));
    for j = 1:size(LEGS,1)
        cname = LEGS{j,1};
        cv = C.(cname);
        [~, cq] = max(abs(cv)); cp = cv(cq); clr = cv(end);

        if isempty(LEGS{j,3})
            tot.null = tot.null + 1;
            frep('  %-30s %+10.6f @Q%-4d      <NULL — no twin counterpart>   NULL LEG, NAMED\n', ...
                 cname, cp, cq);
            % ladder row 0.1: the SHADOW read -- the ruled substitute, PRINTED and NOT SCORED (R2 open)
            sj = find(strcmp(SHADOW(:,1), cname), 1);
            if ~isempty(sj)
                xs = SHADOW{sj,3}(s1, sim0); [~, sq] = max(abs(xs));
                frep('  %30s   shadow %-44s %+10.6f @Q%-4d  REPORTED, NOT SCORED\n', '', SHADOW{sj,2}, xs(sq), sq);
            end
            continue
        end

        x = LEGS{j,3}(s1, sim0);
        [~, tq] = max(abs(x)); tp = x(tq); tlr = x(end);

        % --- C2: phase unavailable on a monotone permanent response
        ph_un = (cq >= PHQ*HC);
        if ph_un
            cref = clr; tref = tlr; qtag = sprintf('Q%d level', HC);
        else
            cref = cp;  tref = tp;  qtag = sprintf('peak @Q%d', cq);
        end

        % --- C4: the one shock-specific object break
        obj_break = strcmp(sh.cert, 'eps_ustar') && strcmp(cname, 'unemployment_rate_pp');

        % --- C3: cert-negligible
        negl = abs(cref) < NEGL;
        esc  = negl && abs(tref) > NEGL_ESC;

        rel = abs(tref - cref) / max(abs(cref), realmin);
        sgn_ok = (tref ~= 0) && (sign(tref) == sign(cref));
        ph_ok  = (tq == cq);

        tot.legs = tot.legs + 1;
        v = '';
        if obj_break
            v = 'OBJECT-MISMATCH/UNAVAILABLE';
            tot.phun = tot.phun + 1;
        elseif negl
            tot.negl = tot.negl + 1;
            v = 'CERT-NEGLIGIBLE (no sign flag)';
            if esc, tot.esc = tot.esc + 1; ESC{end+1} = sprintf('%s%s / %s', sh.cert, armtag(sh), cname); v = [v ' ⛔ ESCALATED']; end %#ok<SAGROW>
        else
            % TIER 1
            if sgn_ok, tot.t1p = tot.t1p + 1; v = 'T1 sign PASS';
            else,      tot.t1f = tot.t1f + 1; v = 'T1 sign MISS';
                if sh.primary, t1_ok = false; end
            end
            % TIER 2
            if ph_un
                tot.phun = tot.phun + 1;
                v = [v ' ; T2 PHASE UNAVAILABLE (cert peaks at the horizon)'];
            elseif ph_ok
                tot.t2p = tot.t2p + 1; v = [v ' ; T2 phase PASS'];
            else
                tot.t2f = tot.t2f + 1; v = [v sprintf(' ; T2 phase MISS (twin Q%d)', tq)];
                if sh.primary, t2_ok = false; end
            end
            % TIER 3 — comparator, no flag
            tot.t3n = tot.t3n + 1;
            if ~(rel < BAND), tot.t3out = tot.t3out + 1; end
        end

        frep('  %-30s %+10.6f %-13s %+10.6f @Q%-4d  %s\n', ...
             cname, cref, qtag, tref, tq, v);
        % ladder row 2.1: a registered SHADOW beside a SCORED leg (the CORE read on the CPI legs)
        % -- REPORTED, NOT SCORED; nothing below reads xs2.
        sj2 = find(strcmp(SHADOW(:,1), cname), 1);
        if ~isempty(sj2)
            xs2 = SHADOW{sj2,3}(s1, sim0); [~, sq2] = max(abs(xs2));
            frep('  %30s   shadow %-44s %+10.6f @Q%-4d  REPORTED, NOT SCORED\n', '', SHADOW{sj2,2}, xs2(sq2), sq2);
        end
        if ~negl && ~obj_break
            nl = ''; if normerr >= 0.01, nl = ' ⚠ NOT LIKE-FOR-LIKE (K3)'; end
            frep('  %30s   T3 relative miss %.4f = %.0fx the %.0e band — COMPARATOR, NO FLAG%s\n', ...
                 '', rel, rel/BAND, BAND, nl);
        end

        % --- C6: attribution, for every leg that misses a BLOCKING tier
        missed = (~negl && ~obj_break) && ((~sgn_ok) || (~ph_un && ~ph_ok));
        if missed
            need = '';
            if ~sgn_ok, need = [need '1']; end
            if ~ph_un && ~ph_ok, need = [need '2']; end
            [ok, txt] = attribute(ATTR, sh.cert, cname, need);
            if ok
                tot.attr = tot.attr + 1;
                frep('  %30s   ATTRIBUTED: %s\n', '', wrapt(txt, 74, 37));
            else
                % ---- §1.-250: THREE READ-ONLY RECLASSIFICATIONS BEFORE "NEW FINDING" ----
                % ⛔ None of these adds or widens an ATTR entry (rule P40 K6). Each puts a leg
                % the registry does not cover into a NAMED, SEPARATELY COUNTED class, decided
                % by MEASUREMENT at run time. The four counts below always sum to the number
                % of registry-uncovered misses, so nothing is hidden by the split.
                [isdup, dupwhy] = dup_check(LEGS, j, s1, sim0, x);
                zv = zpin_lookup(ZPIN, sh.cert, cname);
                if isdup
                    % (a) MECHANICAL DUPLICATE: the twin carries ONE object here, so counting
                    % this leg again counts the same evidence twice.
                    tot.dup = tot.dup + 1;
                    frep('  %30s   ⊂ DUPLICATE, NOT A SECOND FINDING (tier(s) %s): %s\n', '', need, dupwhy);
                elseif ~sh.primary
                    % (b) NON-PRIMARY ARM. The banner above already states that this arm's
                    % tier-1/2 verdicts are PRINTED and do NOT enter the token (rule P40 C5).
                    % The unattributed count is DERIVED from those same verdicts, so counting
                    % it in the token contradicted the banner. Printed, not counted.
                    tot.nonprim = tot.nonprim + 1;
                    frep('  %30s   ⊘ NON-PRIMARY ARM (tier(s) %s) — printed, and NOT in the token,\n', '', need);
                    frep('  %30s      matching this arm''s own banner (rule P40 C5).\n', '');
                elseif ~isempty(zv)
                    % (c) ALREADY ADJUDICATED IN THE CHECK Z PIN. A leg with a written verdict
                    % in equivalence_pin.txt is not a NEW finding; it is an OPEN one with a
                    % home. ⛔ The pin's TEXT is not copied here -- the reader is sent to the
                    % pin, so the two cannot drift apart (§1.-166).
                    tot.zcov = tot.zcov + 1;
                    frep('  %30s   ↪ ALREADY ADJUDICATED (tier(s) %s): Check Z pin carries this leg,\n', '', need);
                    frep('  %30s      verdict %s. Read dd_twin/aux/equivalence_pin.txt — the note is\n', '', zv);
                    frep('  %30s      NOT copied here, so it cannot drift from its own pin.\n', '');
                else
                    tot.unattr = tot.unattr + 1;
                    UNATTR{end+1} = sprintf('%s%s / %-30s  tiers %s missed  (cert %+.6f @Q%d, twin %+.6f @Q%d)', ...
                                            sh.cert, armtag(sh), cname, need, cref, cq, tref, tq); %#ok<SAGROW>
                    frep('  %30s   ⛔ UNATTRIBUTED — NEW FINDING (tier(s) %s). No registry entry covers\n', '', need);
                    frep('  %30s      this leg at this tier, and the registry is FROZEN (rule P40 K6).\n', '');
                    if ~isempty(dupwhy)
                        frep('  %30s      %s\n', '', dupwhy);
                    end
                end
            end
        end
    end

    % ---- the certified cross-check, where a second artefact carries the quantity ------
    frep('\n  CERTIFIED CROSS-CHECK — the CSV against dd_twin/ported/CURRENT_IRF_PINS.txt.\n');
    frep('    Driver §2: two independently generated certified artefacts must agree, and if\n');
    frep('    they ever stop that is itself a finding.\n');
    xc = crosscheck(sh.cert, C, r0txt, suptxt{1}, ixr);
    if isempty(xc)
        frep('    REGISTRY GAP: the pin file carries no REGIME=0 line for %s. Reported as a\n', sh.cert);
        frep('    VISIBLE GAP rather than silence — the CSV is the sole certified source here.\n');
    else
        for q = 1:numel(xc)
            frep('    %-28s pin %+11.6f   csv %+11.6f   |diff| %.3e : %s\n', ...
                 xc(q).name, xc(q).pin, xc(q).csv, abs(xc(q).pin - xc(q).csv), string(xc(q).ok));
            if ~xc(q).ok, t1_ok = false; end
        end
    end
end

% ================================================= eps_ibar_us: THE NULL-PORT VERDICT
frep('\n\n');
frep('================================================================================\n');
frep('EPS_IBAR_US — NULL-PORT VERDICT (driver §2; the §1.-100 / §1.-127 form)\n');
frep('================================================================================\n');
frep('\nWHAT THE TWIN DOES NOT HAVE, DERIVED FROM THE COMPILED MODEL RATHER THAN RESTATED:\n');
wr = who_reads_world_rate(root);
frep('  exogenous variables of consumption_joint matching a world/foreign interest rate : %d\n', wr.exo);
frep('  endogenous variables matching the same                                          : %d\n', wr.endo);
frep('  the twin''s ONLY exchange-rate equation, read from the compiled model:\n');
frep('    %s\n', wr.fx);
frep('  the twin''s ONLY foreign driver of any kind: AU_YHAT_US, entering exports''\n');
frep('  short-run leg at au_x_us. There is no foreign INTEREST RATE anywhere in the twin.\n');
frep('\n  ⭑ RETROSPECTIVE NEGATIVE CONTROL — a detector reading 0 proves nothing unless it can\n');
frep('    be seen reading NON-zero. The control is not written for the purpose: it is\n');
frep('    PRODUCTION''S OWN hand-written archive/au_pac.mod, which carries ibar_us and i_us.\n');
frep('    same pattern, same code path, over au_pac.mod''s declarations : %d match(es)\n', wr.ctrl);
frep('    CONTROL FIRES : %s   (if false, the 0/0 above is the detector failing silently —\n', string(wr.ctrl_fires));
frep('    the §1.-56 "a control that does not visibly FAIL proves nothing" failure mode)\n');
frep('\nTHE VERDICT: **NULL PORT.** production''s eps_ibar_us reaches the AUD through a UIP\n');
frep('differential between the domestic and the world rate. The twin''s FX equation is a\n');
frep('REDUCED-FORM UIP with EXACTLY ONE driver, the domestic long rate AU_I10Y_GAP — there is\n');
frep('no foreign leg for a world-rate shock to enter. No twin counterpart exists and none is\n');
frep('synthesised here.\n');
frep('\nDOES THE QUESTION SURVIVE THE MIGRATION? **YES, and it is a real absence, not a form\n');
frep('change.** production''s certified eps_ibar_us moves the RER +2.10 %% @Q9 and exports\n');
frep('+1.05 %% @Q10 — the largest FX response of any shock in the battery bar eps_s itself.\n');
frep('A model without the channel cannot answer a question about it.\n');
frep('\n⛔ WHY NOT SIMPLY SYNTHESISE ONE. Two measured reasons, not preferences:\n');
frep('  (1) §1.-86: CLOSED-LOOP RATE FORCING KILLS THE TWIN — force the ANCHOR, never the\n');
frep('      rate. A synthetic world-rate leg wired into AU_S_GAP is exactly that shape.\n');
frep('  (2) Wiring a channel at an invented weight is the CHECK J failure mode this project\n');
frep('      names three historical instances of (uc_h_gap, beta1_tp, b_s_gap). The twin has\n');
frep('      no estimated foreign-rate elasticity, so any weight would be fabricated.\n');
frep('\nTHE FALSIFIER, so this verdict is refutable rather than merely asserted:\n');
frep('  **This verdict is FALSE if any equation of dd_twin/model/consumption_joint.mod reads a\n');
frep('  foreign or world interest rate.** The count above is recomputed on every run of this\n');
frep('  script and is 0/0; if it is ever nonzero, this section is wrong and must be rewritten\n');
frep('  as a comparison. It is ALSO falsified if a twin block gains an estimated foreign-rate\n');
frep('  elasticity — at which point the channel exists and the null port is retired, not\n');
frep('  amended.\n');
frep('\nSCOPE — do not overclaim it. The twin is not FX-blind: eps_s runs above, and parity 1''s\n');
frep('fx_ok leg passes. What is absent is the FOREIGN RATE specifically.\n');

% ================================================================== the summary
frep('\n\n');
frep('================================================================================\n');
frep('SUMMARY — the three tiers, and the attribution ledger\n');
frep('================================================================================\n');
frep('  comparable legs evaluated                       : %d\n', tot.legs);
frep('  NULL legs (no twin counterpart, NAMED)          : %d\n', tot.null);
frep('  CERT-NEGLIGIBLE (|cert| < %.0e, no sign flag)   : %d\n', NEGL, tot.negl);
frep('    of which ESCALATED (twin > %.0e anyway)       : %d\n', NEGL_ESC, tot.esc);
frep('  PHASE UNAVAILABLE / OBJECT-MISMATCH             : %d\n', tot.phun);
frep('\n  TIER 1 STRUCTURAL (BLOCKS)  sign            PASS %d / MISS %d\n', tot.t1p, tot.t1f);
frep('  TIER 2 PHASE      (BLOCKS)  peak quarter    PASS %d / MISS %d\n', tot.t2p, tot.t2f);
frep('  TIER 3 MAGNITUDE  (COMPARATOR, NO FLAG)     %d of %d legs outside the %.0e band\n', ...
     tot.t3out, tot.t3n, BAND);
frep('    ⚠⚠ THE TWIN HAS NO BLOCKING TEST THAT ITS RESPONSES ARE THE RIGHT SIZE. That is\n');
frep('       what the §1.-120 ruling bought and it is disclosed at every read.\n');
frep('\n  ATTRIBUTION (driver criterion 1: every leg measured-attributed or it is not done)\n');
frep('    blocking-tier misses ATTRIBUTED to a frozen registry entry : %d\n', tot.attr);
frep('    ⛔ UNATTRIBUTED — NEW FINDINGS                             : %d\n', tot.unattr);
% ⭐ §1.-250: the three read-only reclassifications, PRINTED BESIDE the count they moved so a
% reader can always reconstruct the old number. ⛔ NOTHING IS HIDDEN BY THE SPLIT: these four
% numbers sum to every miss the ATTR registry does not cover.
frep('    ⊂ duplicate of a sibling leg (measured, not named)         : %d\n', tot.dup);
frep('    ⊘ non-primary arm — printed, not in the token (P40 C5)     : %d\n', tot.nonprim);
frep('    ↪ already adjudicated in the Check Z pin (read-only)       : %d\n', tot.zcov);
frep('      -- registry-uncovered misses, total                      : %d\n', ...
     tot.unattr + tot.dup + tot.nonprim + tot.zcov);
% ⭐ AND THE CONTROLS ON THOSE THREE RULES, RUN AND PRINTED EVERY TIME. D-2 and D-4 are the
% load-bearing ones: they are the demonstration that the collapse can REFUSE, which today's
% six shocks never exercise (all six declared siblings do collapse).
frep('\n    CONTROLS on the §1.-250 reclassifiers (D-2/D-4 MUST refuse; D-5 must not resolve):\n');
DSL = dup_selftest(ZPIN);
for dz = 1:numel(DSL), frep('      %s\n', DSL{dz}); end
if ~all(cellfun(@(s) ~isempty(strfind(s, ': true')), DSL)) %#ok<STREMP>
    frep('      ⛔ A RECLASSIFIER CONTROL FAILED — the split above cannot be believed.\n');
end
if ~isempty(UNATTR)
    frep('\n    THE NEW FINDINGS, in full. Each is a miss that traces to NO named, already-measured\n');
    frep('    absence. The driver''s own words: "a miss that does not is a NEW FINDING and\n');
    frep('    matters more." They are adjudicated in the pass''s FINDINGS memo, NOT by adding a\n');
    frep('    registry entry after the fact (rule P40 K6).\n');
    for q = 1:numel(UNATTR), frep('      %s\n', UNATTR{q}); end
end
if ~isempty(ESC)
    frep('\n    ESCALATED CERT-NEGLIGIBLE LEGS — production says nothing happens and the twin says\n');
    frep('    something does. This is the failure mode a negligibility threshold must not hide,\n');
    frep('    and the escalation is why the threshold is safe to use:\n');
    for q = 1:numel(ESC), frep('      %s\n', ESC{q}); end
end
if ~isempty(NORMFAIL)
    frep('\n    K3 — shocks whose normalisation missed 1 %%: %s\n', strjoin(NORMFAIL, ', '));
end

frep('\n  ⛔ WHAT THIS DOES NOT CLAIM (driver §1''s explicit non-requirements):\n');
frep('     NOT that the twin''s magnitudes match production — measured permanently absent\n');
frep('     (§1.-119/-120). NOT that phase matches — RED on all four parity-1 legs and RULED\n');
frep('     (§1.-125). NOT that D1 is settled, NOT that AU_PIW_GAP works. Nothing here is\n');
frep('     conformance evidence for production, in either direction (R6).\n');

frep('\n');
if t1_ok && t2_ok
    frep('SHOCK BATTERY (6 shocks + 1 null port): TIER 1+2 WALLS PASS; %d of %d TIER-3 COMPARATORS OUTSIDE BAND; %d UNATTRIBUTED\n', ...
         tot.t3out, tot.t3n, tot.unattr);
elseif t1_ok
    frep('SHOCK BATTERY (6 shocks + 1 null port): TIER 1 STRUCTURAL PASS; TIER 2 PHASE MISS; %d of %d TIER-3 COMPARATORS OUTSIDE BAND; %d UNATTRIBUTED\n', ...
         tot.t3out, tot.t3n, tot.unattr);
else
    frep('SHOCK BATTERY (6 shocks + 1 null port): TIER 1 STRUCTURAL MISS on %d leg(s); TIER 2 PHASE MISS on %d; %d of %d TIER-3 COMPARATORS OUTSIDE BAND; %d UNATTRIBUTED\n', ...
         tot.t1f, tot.t2f, tot.t3out, tot.t3n, tot.unattr);
end
fclose(fid);
fprintf('shock_battery: report written to %s\n', report);
type(report);


% ===================================================================== local functions
% ⚠ A MATLAB SCRIPT'S LOCAL FUNCTION DOES NOT SEE THE SCRIPT'S WORKSPACE (§1.-131). Every
% one of these takes what it needs as an argument; none reads a caller variable.

function s = armtag(sh)
% P41 §0.3: a ledger row must identify its ARM. `eps_ustar / cpi_inflation_qtr_pp` appeared
% TWICE in P40's escalated list — once for ARM A and once for ARM B — with nothing to tell
% them apart. A ledger whose rows are not uniquely identified is one you cannot act on.
if isempty(sh.arm), s = ''; else, s = [' (ARM ' sh.arm ')']; end
end

function [ok, txt] = attribute(ATTR, shock, leg, need)
% A registry entry covers a miss only if it covers EVERY tier that missed. A magnitude
% absence does not excuse a SIGN miss, and saying otherwise is what makes a registry a
% rubber stamp (rule P40 C6).
ok = false; txt = '';
for r = 1:size(ATTR, 1)
    if ~(strcmp(ATTR{r,1}, '*') || strcmp(ATTR{r,1}, shock)), continue, end
    if ~(strcmp(ATTR{r,2}, '*') || strcmp(ATTR{r,2}, leg)),   continue, end
    if all(ismember(need, ATTR{r,3}))
        ok = true;
        if isempty(txt), txt = ATTR{r,4}; else, txt = [txt '  ALSO: ' ATTR{r,4}]; end
    end
end
end

function s = wrapt(t, w, ind)
% Wrap an attribution to width w, indenting continuation lines by `ind`.
words = strsplit(strtrim(t)); s = ''; ln = '';
for i = 1:numel(words)
    if isempty(ln), cand = words{i}; else, cand = [ln ' ' words{i}]; end
    if numel(cand) > w && ~isempty(ln)
        s = [s ln newline repmat(' ', 1, ind) '   ']; ln = words{i};
    else
        ln = cand;
    end
end
s = [s ln];
end

function out = crosscheck(shock, C, r0txt, suptxt, ixr)
% The SECOND certified artefact. Only some shocks have pin-file lines; where none exists the
% caller prints a VISIBLE REGISTRY GAP rather than skipping in silence.
out = struct('name', {}, 'pin', {}, 'csv', {}, 'ok', {});
NUMP = '([-+][0-9.]+)';
switch shock
  case 'eps_wdr'
    P = { 'ln_Q  peak',  ['PERM \+1% world demand eps_wdr: ln_Q\s+peak ' NUMP '% @Q(\d+)'], 'gdp_pct'
          'ln_C  peak',  ['PERM \+1% world demand eps_wdr: ln_C\s+peak ' NUMP '% @Q(\d+)'], 'consumption_pct'
          'ln_IB peak',  ['PERM \+1% world demand eps_wdr: ln_IB\s+peak ' NUMP '% @Q(\d+)'], 'business_investment_pct'
          'ln_X  peak',  ['PERM \+1% world demand eps_wdr: ln_X\s+peak ' NUMP '% @Q(\d+)'], 'exports_pct'
          'ln_M  peak',  ['PERM \+1% world demand eps_wdr: ln_M\s+peak ' NUMP '% @Q(\d+)'], 'imports_pct'
          's_gap peak',  ['PERM \+1% world demand eps_wdr: s_gap\s+peak ' NUMP '% @Q(\d+)'], 'real_exchange_rate_pct' };
    for k = 1:size(P,1)
        tk = regexp(r0txt, P{k,2}, 'tokens', 'once');
        if isempty(tk), continue, end
        pv = str2double(tk{1}); pq = str2double(tk{2});
        cv = C.(P{k,3});
        out(end+1) = struct('name', P{k,1}, 'pin', pv, 'csv', cv(pq), ...
                            'ok', abs(pv - cv(pq)) < 5e-4); %#ok<AGROW>
    end
  case 'eps_pop_bar'
    tk = regexp(suptxt, ['\+1% pop \(eps_pop_bar one-off = 0\.01\*\(1-rho_pop\) = ([0-9.]+)\):' ...
                         ' ln_Q @Q40 ' NUMP '% ; @Q200 ' NUMP '%'], 'tokens', 'once');
    if ~isempty(tk)
        cv = C.gdp_pct;
        out(end+1) = struct('name', 'ln_Q @Q40',  'pin', str2double(tk{2}), 'csv', cv(40), ...
                            'ok', abs(str2double(tk{2}) - cv(40)) < 5e-4); %#ok<AGROW>
        out(end+1) = struct('name', 'ln_Q @Q200', 'pin', str2double(tk{3}), 'csv', cv(end), ...
                            'ok', abs(str2double(tk{3}) - cv(end)) < 5e-4); %#ok<AGROW>
        % ⭑ the IMPULSE itself cross-checked, which nothing else in this repo does: the pin
        % file states 0.01*(1-rho_pop) and shock_index.csv states what production actually used.
        out(end+1) = struct('name', 'impulse_R0', 'pin', str2double(tk{1}), ...
                            'csv', ixr.impulse_R0, ...
                            'ok', abs(str2double(tk{1}) - ixr.impulse_R0) < 5e-7); %#ok<AGROW>
    end
end
end

function wr = who_reads_world_rate(root)
% DERIVED, NOT RESTATED (§1.-119's lesson): the null-port verdict's central claim is
% recomputed from the compiled joint model on every run.
%
% ⭑ AND IT CARRIES ITS OWN RETROSPECTIVE NEGATIVE CONTROL (driver §4 non-negotiable 7:
% "EVERY NEW WALL NEEDS A VISIBLE-FAILING CONTROL, preferably RETROSPECTIVE"). A detector
% that returns zero proves nothing unless it can be shown to return NON-zero on an object
% that genuinely has the thing. The control is not written for the purpose: it is
% PRODUCTION'S OWN au_pac.mod, which carries ibar_us and i_us, and it must come back > 0.
% If the control ever reads 0, the 0/0 above is the detector failing silently — the exact
% "a control that does not visibly FAIL proves nothing" failure mode (§1.-56).
t = fileread(fullfile(root, 'model', 'consumption_joint.mod'));
pat = '(?i)(IBAR_US|I_US|R_US|WORLD_RATE|FOREIGN_RATE|RSTAR|I_STAR)';
% ⚠ `.` MATCHES NEWLINE in MATLAB regexp by default, so a lazy `(.*?);` over a multi-line
% declaration block is correct here but only because the block genuinely ends at the first
% `;`. The declarations are one name per line (`varexo\n\tAU_EFF_L\n\t...;`).
ex = regexp(t, 'varexo(.*?);', 'tokens', 'once'); if isempty(ex), ex = {''}; end
en = regexp(t, '\nvar\s(.*?);',  'tokens', 'once'); if isempty(en), en = {''}; end
wr.exo  = numel(regexp(ex{1}, pat, 'match'));
wr.endo = numel(regexp(en{1}, pat, 'match'));
% the FX equation, read off the compiled model rather than quoted
fx = regexp(t, 'name=''AU_S_GAP''\]\s*\n([^\n]*)', 'tokens', 'once');
wr.fx = ''; if ~isempty(fx), wr.fx = strtrim(fx{1}); end
% the retrospective control, on production's own hand-written .mod
pt = fileread(fullfile(fileparts(root), 'archive', 'au_pac.mod'));
pex = regexp(pt, 'varexo(.*?);', 'tokens', 'once'); if isempty(pex), pex = {''}; end
pen = regexp(pt, '\nvar\s(.*?);',  'tokens', 'once'); if isempty(pen), pen = {''}; end
wr.ctrl = numel(regexp(pex{1}, pat, 'match')) + numel(regexp(pen{1}, pat, 'match'));
wr.ctrl_fires = wr.ctrl > 0;
end


% ============================================================== E4 RECLASSIFIERS (§1.-250)
% ⭐⭐⭐ WHY THESE EXIST, AND WHY NONE OF THEM IS A REGISTRY ENTRY. The battery printed 19
% UNATTRIBUTED legs. All nineteen were EXPLAINED in FINDINGS_E4_ATTRIBUTION.md, and the count
% still read 19, correctly: rule P40 K6 forbids ADDING an ATTR entry after seeing the miss it
% would excuse, which is the laundering §1.-125 refused. ⛔ NOTHING BELOW ADDS OR WIDENS AN
% `ATTR` ENTRY. Each is a READ-ONLY reclassification of a leg the registry does not cover,
% into a class that is named, counted separately, and printed at every read — so the number
% moves because the leg is put in the RIGHT BUCKET, never because an excuse was invented.
%
% ⚠ AND EVERY ONE IS DECIDED BY MEASUREMENT AT RUN TIME, NOT BY NAME. A name-keyed collapse
% would keep collapsing after the thing that justified it stopped being true — the §1.-166
% decay class. The duplicate test below measures the two series and REFUSES to collapse when
% they differ, which is exactly what must happen when a shock moves the NAIRU.

function P = dup_pairs()
% THE DECLARED SIBLING CANDIDATES. Declaring the candidates keeps the collapse from ever
% widening on its own; the RATIO and the residual wall are what actually authorise it, and
% they are measured per shock in dup_check below.
%   {leg, its SIBLING, the exact ratio leg/sibling, why}
P = {
 'unemployment_gap_pp', 'unemployment_rate_pp', 1, ...
   ['AU_U = AU_UBAR_EFF + AU_U_GAP (consumption_joint.mod:2399), so the twin''s two ' ...
    'unemployment legs are THE SAME SERIES unless the shock moves the NAIRU. When it does ' ...
    '(eps_ustar), the ratio test below FAILS and the leg is counted in full — which is the ' ...
    'whole reason this is measured rather than keyed on the name.']
 'policy_rate_qtr_pp',  'policy_rate_ann_pp',  0.25, ...
   ['the quarterly policy leg is the annual one divided by 4 — a unit bridge, not a second ' ...
    'measurement. Measured at 4.0000 on BOTH the certified and twin sides in all six shocks.']
 };
end

function [isdup, why] = dup_check(LEGS, j, s1, sim0, x)
% Is leg j a MECHANICAL DUPLICATE of a sibling leg in the same shock? MEASURED: the twin
% series must equal ratio*sibling to a relative wall of 1e-4. Returns why, for printing.
% ⚠ The test is on the TWIN side, because that is where the double-count is: the certified
% legs may legitimately differ (a different peak quarter) while the twin carries ONE object.
isdup = false; why = '';
P = dup_pairs();
for r = 1:size(P,1)
    if ~strcmp(LEGS{j,1}, P{r,1}), continue, end
    k = find(strcmp(LEGS(:,1), P{r,2}), 1);
    if isempty(k) || isempty(LEGS{k,3}), return, end
    y = LEGS{k,3}(s1, sim0);
    if numel(y) ~= numel(x), return, end
    sc = max(abs(y)); if sc <= 0, return, end
    resid = max(abs(x - P{r,3}*y)) / sc;
    if resid < 1e-4
        isdup = true;
        why = sprintf('DUPLICATE of %s (twin = %.4g x sibling, worst relative residual %.2e < 1e-4)', ...
                      P{r,2}, P{r,3}, resid);
    else
        % ⭐ PRINTED, NOT SILENT: a declared sibling that does NOT collapse is the interesting
        % case (the shock moved the NAIRU), and it must be visible that the test was tried.
        why = sprintf('(declared sibling %s does NOT collapse here: residual %.2e >= 1e-4 — counted in full)', ...
                      P{r,2}, resid);
    end
    return
end
end

function Z = load_zpin()
% READ dd_twin/aux/equivalence_pin.txt — the CHECK Z ratchet — and return the (shock, leg)
% pairs that already carry a WRITTEN, INDEPENDENTLY ADJUDICATED verdict.
% ⛔⛔ READ-ONLY, AND THE TEXT IS DELIBERATELY NOT IMPORTED. Copying a Z note into this
% battery's ATTR registry would be exactly the P40 K6 laundering the registry exists to
% prevent. What is imported is the FACT that a row exists and its VERDICT WORD, so a reader
% is sent to the pin rather than shown a second copy that can drift from it (§1.-166).
Z = {};
f = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'aux', 'equivalence_pin.txt');
if ~isfile(f), return, end
L = strsplit(fileread(f), newline);
for i = 1:numel(L)
    ln = strtrim(L{i});
    if isempty(ln) || ln(1) == '#', continue, end
    p = strsplit(ln, '|');
    if numel(p) < 4 || ~strcmp(strtrim(p{1}), 'DEFECT'), continue, end
    Z(end+1,:) = {strtrim(p{2}), strtrim(p{3}), strtrim(p{4})}; %#ok<AGROW>
end
end

function v = zpin_lookup(Z, shock, leg)
v = '';
for r = 1:size(Z,1)
    if strcmp(Z{r,1}, shock) && strcmp(Z{r,2}, leg), v = Z{r,3}; return, end
end
end

function L = dup_selftest(ZPIN)
% ⭐⭐⭐ THE CONTROL ON THE RECLASSIFIERS. §1.-56: a control that does not visibly FAIL proves
% nothing — and these reclassifiers REMOVE LEGS FROM A PUBLISHED COUNT, which is precisely the
% kind of change that must be demonstrable in both directions.
% ⚠ WHY SYNTHETIC. On today's six shocks every declared sibling DOES collapse, so the REFUSING
% case has no live example. That is exactly when a synthetic one becomes mandatory: without it
% the collapse would be a rule nobody has ever seen decline, and a rule that always fires is
% indistinguishable from a rule keyed on the name.
L = {};
b = (1:40)'/10;
    function rec(tag, pass, txt)
        L{end+1} = sprintf('%-5s %-64s : %s', tag, txt, string(pass)); %#ok<AGROW>
    end
G = cell(2,3);
% D-1 an EXACT sibling collapses.
G(1,:) = {'unemployment_gap_pp',  [], @(a,c) b};
G(2,:) = {'unemployment_rate_pp', [], @(a,c) b};
rec('D-1', dup_check(G,1,1,1,b), 'an exact twin sibling -> COLLAPSES');
% D-2 ⭐ THE ONE THAT MATTERS: a shock that MOVES THE NAIRU makes the gap and the rate
% different objects, and the collapse must REFUSE. This is the case the live report cannot
% exercise today.
G(2,:) = {'unemployment_rate_pp', [], @(a,c) b + 0.5};
rec('D-2', ~dup_check(G,1,1,1,b), 'a NAIRU-moving shock (series diverge) -> REFUSES to collapse');
H = cell(2,3);
% D-3 the quarterly/annual bridge at exactly 1/4 collapses.
H(1,:) = {'policy_rate_qtr_pp', [], @(a,c) b/4};
H(2,:) = {'policy_rate_ann_pp', [], @(a,c) b};
rec('D-3', dup_check(H,1,1,1,b/4), 'the policy leg at exactly ann/4 -> COLLAPSES');
% D-4 a policy leg that is NOT the /4 bridge must REFUSE — the ratio is asserted, not assumed.
H(2,:) = {'policy_rate_ann_pp', [], @(a,c) b*3};
rec('D-4', ~dup_check(H,1,1,1,b/4), 'a policy leg that is NOT ann/4 -> REFUSES to collapse');
% D-5 the Z-pin lookup must not resolve a name that is not in the pin, or every miss would
% silently acquire a verdict it does not have.
rec('D-5', isempty(zpin_lookup(ZPIN,'eps_zzz','no_such_leg_pp')), ...
    'a bogus (shock, leg) does NOT resolve in the Check Z pin');
% D-6 ... and it MUST resolve one that is, or the reclassification is vacuous and its count
% would silently be zero.
rec('D-6', ~isempty(zpin_lookup(ZPIN,'eps_s','imports_pct')), ...
    'a real pinned pair (eps_s / imports_pct) DOES resolve');
end
