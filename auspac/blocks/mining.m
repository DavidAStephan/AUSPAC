% AUSPAC mining block estimation (register §1.-70 Step 3). Runs with CWD =
% auspac/blocks/. Reads ../data/dbase_updated.mat, so it runs AFTER consumption;
% cherrypicks to ../simulation/estimation/mining/ and re-saves dbase_updated.
% RNG seeded: pac.estimate.nls 'annealing' is stochastic.

rng(20260820, 'twister');

dbase = dseries(fullfile('..', 'data', 'dbase_updated.mat'));
dbase.AU_IB_M_tmp = log(dbase.AU_IB_M);   % the O-target block is written in logs

% Ranges are DERIVED. Mining investment ends a quarter before the consumption
% panel, so a hardcoded 2026Q1 would estimate off a NaN row.
ib_ok    = find(isfinite(dbase.AU_IB_M.data) & isfinite(dbase.AU_PCOM_L.data) ...
              & isfinite(dbase.AU_ELS_L.data));   % §1.-77: the target now carries AU_ELS_L
firstobs = dbase.dates(ib_ok(1));
lastobs  = dbase.dates(ib_ok(end));
rangeOLS = max(firstobs, dates('1995Q1')):lastobs;
rangePAC = (rangeOLS(1)+5):lastobs;

if isfolder(sprintf('%s/+mining', pwd())), rmdir('+mining', 's'); end
if isfolder(sprintf('%s/mining', pwd())), rmdir('mining', 's'); end

dynare('mining', 'nopreprocessoroutput', 'notime')

% ---- P63 (R3): production values READ from model_object.json (never typed) ------------
PJ    = jsondecode(fileread(fullfile('..', '..', 'auspac', 'ported', 'model_object.json')));
pprod = @(nm) PJ.param(find(strcmp({PJ.param.name}, nm), 1)).value;
assert(pprod('sigma_ibm') == 0, 'P63: production sigma_ibm is nonzero — a rate leg must be ported into the target.');
set_param_value('au_lambda_q_us', pprod('lambda_q_us'));
for nm = {'lambda_pcom','rho_pcom','b_us_pcom','delta_k_m','g_y','kappa_qk_m'}
    set_param_value(['au_' nm{1}], pprod(nm{1}));
end
for k = 4:16, set_param_value(sprintf('au_w_ttb%d', k), pprod(sprintf('w_ttb%d', k))); end

% ---- BGP2 (2026-08-31, PREREG_BGP2_ONE_RATE.md): au_g_km, the mining-capital BGP rate ----
% DERIVED never typed (except the RBA 0.175, an imposed institutional assumption with its
% citation, §1.-221): the rate mining capex grows at on AUSPAC's OWN balanced path,
% g_EFF(rba) + g_LSUP. Replaces production's au_g_y = 0.75 in the DLN_KM/KM_L chain and in
% wages.mod's mspill de-drift (same constant in both blocks, guarded by Check D).
g_km = auspac_bgp_rate(dbase);   % ROW MC6a (2026-11-29, review finding F10 item 2, register 1.-1222): the SAME read of trend labour supply as auspac_bgp_rate (the 1994Q1-onward slice), so au_g_km = au_g_y and AU_DLN_KM rests at zero; [superseded] the whole-sample mean, 0.550825 against 0.553681 (the derivation seam register 1.-225 disclosed: AU_DLN_KM rested at +2.86e-5 a quarter and AU_QNM_CYC integrated it)
assert(isfinite(g_km) && g_km > 0.3 && g_km < 0.8, 'BGP2: derived au_g_km = %.4f is implausible', g_km);
set_param_value('au_g_km', g_km);
% ⛔ THE .mod<->HISTORY SEAM, GUARDED MECHANICALLY: the DLN_KM chain is residual-free, so the
% law's constant and build_dbase's must be IDENTICAL. Re-run the recursion here with the
% COMPILED constant over the stored history and assert against the stored series.
dkm_chk = dbase.AU_DLN_KM.data; ibm_chk = dbase.AU_IB_M.data;
dln_chk = [NaN; diff(log(ibm_chk))];
rec = zeros(size(ibm_chk)); dkm_par = pval('au_delta_k_m'); gkm_par = pval('au_g_km');
for t = 2:numel(ibm_chk)
    if isfinite(dln_chk(t))
        rec(t) = (1 - dkm_par - gkm_par/100)*rec(t-1) + (dkm_par + gkm_par/100)*(dln_chk(t) - gkm_par/100);
    else
        rec(t) = rec(t-1);
    end
end
seam = max(abs(rec(isfinite(dkm_chk)) - dkm_chk(isfinite(dkm_chk))));
% ⭐ ROW SP.DN3 (R349, register §1.-1038): THE SEAM RESTATED. With the mining capital on the ABS stock the dbase DLN_KM is no longer the residual-free recursion (it carries res_AU_DLN_KM, mining.mod), so
% the seam becomes: the dbase DLN_KM EQUALS the B2 growth dlog(AU_KM_ABS) - au_g_km/100 (the COMPILED constant) to 1e-12, and the law's residual is REPORTED. [superseded 2026-10-27, row SP.DN3] the assert
% below, seam < 1e-9, which now runs only with AUSPAC_DN3_KM=0 (no AU_KM_ABS on the dbase).
dn3_on = any(strcmp(dbase.name, 'AU_KM_ABS'));
if dn3_on
    dn3_x = [NaN; diff(log(dbase.AU_KM_ABS.data))] - gkm_par/100; dn3_x(1) = 0; dn3_f = isfinite(dkm_chk);
    dn3_seam = max(abs(dn3_x(dn3_f) - dkm_chk(dn3_f)));
    assert(dn3_seam < 1e-12, ['SP.DN3 SEAM: the dbase AU_DLN_KM is not dlog(AU_KM_ABS) - the compiled au_g_km/100 (max |diff| %.3e) — build_dbase.m and mining.mod carry DIFFERENT constants'], dn3_seam);
    dn3_r = nan(size(dkm_chk)); dn3_r(2:end) = dkm_chk(2:end) - ((1 - dkm_par - gkm_par/100)*dkm_chk(1:end-1) + (dkm_par + gkm_par/100)*(dln_chk(2:end) - gkm_par/100));
    dn3_r = dn3_r(isfinite(dn3_r));
    assert(std(dn3_r) < 0.003 && max(abs(dn3_r)) < 0.012 && abs(mean(dn3_r)) < 0.0005, 'SP.DN3: res_AU_DLN_KM moments out of the scope''s range (sd %.5f, max %.5f, mean %+.5f; expect sd ~0.0011, max ~0.0051, mean ~0)', std(dn3_r), max(abs(dn3_r)), mean(dn3_r));
    fprintf('mining ROW SP.DN3: SEAM restated -- dbase AU_DLN_KM = dlog(AU_KM_ABS) - g/100 to %.1e; the linear law''s residual on history: sd %.5f mean %+.5f max |.| %.5f (%d quarters)\n', dn3_seam, std(dn3_r), mean(dn3_r), max(abs(dn3_r)), numel(dn3_r));
else
assert(seam < 1e-9, ['BGP2 SEAM: the compiled au_g_km recursion does not reproduce the dbase''s ' ...
    'AU_DLN_KM (max |diff| %.3e) — build_dbase.m and mining.mod carry DIFFERENT constants'], seam);
end

% ---- ⭐⭐⭐ M6 STAGE 7 STEP J: production's CHINA IP GAP (au_pac.mod:3088) and its dln_pcom leg.
% ⛔ coverage_map_pin.txt adjudicated dln_pcom PARTIAL on "no cn_gap series — a DATA blocker".
% Production's own equation refutes it: cn_gap = rho_cn*cn_gap(-1) + eps_cn, SS = 0, EXACTLY TWO
% drivers (its lag and eps_cn) and NO DATA. Same class as b_yhat_nmk_gap's withdrawn BLOCKED row.
j8map = {'rho_cn','au_rho_cn'; 'b_cn_pcom','au_b_cn_pcom'};
j8worst = 0; j8worstname = '';
for k = 1:size(j8map,1)
    set_param_value(j8map{k,2}, pprod(j8map{k,1}));
    d = abs(pval(j8map{k,2}) - pprod(j8map{k,1}));
    if d > j8worst, j8worst = d; j8worstname = j8map{k,2}; end
end
assert(j8worst < 1e-12, 'mining STEP J (J1): port failed, worst |diff| %.3e on %s', j8worst, j8worstname);
% ⭐ CONTROL J2 -- THE HISTORY IS ZERO, AND THE PREMISE IS ASSERTED SEPARATELY FROM THE ZERO.
% AU_CN_GAP has SS = 0 and only its own unfired shock, so a zero history is EXPECTED and DERIVED
% (trap 21) -- the `== 0` form, not the `> 0` form that would abort a CORRECT port. But a zero
% PERSISTENCE would be a different failure entirely: the state could not carry a shock at all.
assert(pprod('rho_cn') ~= 0, ...
    'mining STEP J (J2): production rho_cn is EXACTLY zero — AU_CN_GAP could not carry a shock.');
assert(pprod('b_cn_pcom') ~= 0, ...
    'mining STEP J (J2): production b_cn_pcom is EXACTLY zero — this would be a Check J row, not a port.');
dbase.AU_CN_GAP = dseries(zeros(dbase.nobs,1), dbase.dates(1), 'AU_CN_GAP');
dbase.res_AU_CN = dseries(zeros(dbase.nobs,1), dbase.dates(1), 'res_AU_CN');
dbase.res_AU_PCOM_STEP = dseries(zeros(dbase.nobs,1), dbase.dates(1), 'res_AU_PCOM_STEP');   % REVIEW ROW 1.0: zero on history
% ⭐⭐⭐ CONTROL J3 -- THE LEG REACHES THE LIVE EQUATION AND **NOT THE MINT**, AND THE MIDDLE
% CLAUSE IS THE LOAD-BEARING ONE. ⛔ mining.mod does NOT include the belief core: it carries ONE
% AU_DPCOM which is BOTH the live law AND an eqtags MEMBER of esat_mining. So "the belief law is
% untouched" is not available as a reason here. What makes this safe is a property of var_model:
% THE COMPANION MATRIX SPANS ONLY THE MEMBER STATES, so a non-member regressor contributes
% NOTHING to the minted h-vector. That is also why Check B already reads ib_m 100.00 % despite
% this equation carrying a US leg production's pure-AR(1) var_dln_pcom does not have.
% ⇒ AU_CN_GAP must stay OUT of the eqtags list, and this asserts it.
% ⛔ MEASURED ON CODE LINES ONLY. Trap 22 has been paid TWICE this session -- STEP G2's D4 fired
% on 18 comment occurrences of `diff(`, and STEP I's I-C3 aborted on the comment explaining a
% rejected name. The comment above this equation names AU_CN_GAP repeatedly.
j8_src  = fileread('mining.mod');
j8_ln   = splitlines(j8_src);
j8_code = strjoin(j8_ln(~startsWith(strtrim(j8_ln), '//')), newline);
assert(count(j8_code, 'au_b_cn_pcom*AU_CN_GAP(-1)/100') == 1, ...
    'mining STEP J (J3): the China leg is not present exactly once in mining.mod''s live AU_DPCOM.');
j8_tags = extractBetween(j8_code, 'eqtags = [', ']');
assert(numel(j8_tags) == 1 && ~contains(j8_tags{1}, 'AU_CN_GAP'), ...
    ['mining STEP J (J3): AU_CN_GAP is an eqtags MEMBER of esat_mining. It must not be — a member ' ...
     'would put a leg into the minted h-vector that production''s pure-AR(1) var_dln_pcom lacks.']);
j8_core = fileread(fullfile('belief_core_eqns.inc'));
assert(~contains(j8_core, 'AU_CN_GAP'), 'mining STEP J (J3): AU_CN_GAP reached the shared belief core.');
fprintf('STEP J: au_rho_cn %.4f / au_b_cn_pcom %.4f; AU_CN_GAP zero on history, NOT an esat_mining member\n', ...
        pval('au_rho_cn'), pval('au_b_cn_pcom'));

% ---- ⭐ M6 STAGE 7 STEP L1: production's cf_ibm_gap (au_pac.mod:2387), the UNFOLD of theta_ibm.
% Production has no `theta_ibm`. It has TWO named objects -- the resource-rent share s_rent_m and
% the cash-flow loading theta_ibm_cf -- and AUSPAC carried only their product, so half of mining
% GOS accruing to the FIXED factor was invisible in AUSPAC's files. Both are READ, never typed.
% ⛔ ABOVE THE dyn_ols CALL (run-rule 11): dyn_ols PARSES the .mod, so the new state needs a
% history before it runs.
l1map = {'s_rent_m','au_s_rent_m'; 'theta_ibm_cf','au_ibm_cf_load'};
l1worst = 0; l1worstname = '';
for k = 1:size(l1map,1)
    set_param_value(l1map{k,2}, pprod(l1map{k,1}));
    d = abs(pval(l1map{k,2}) - pprod(l1map{k,1}));
    if d > l1worst, l1worst = d; l1worstname = l1map{k,2}; end
end
assert(l1worst < 1e-12, 'mining STEP L1: port failed, worst |diff| %.3e on %s', l1worst, l1worstname);
% ⭐⭐⭐ CONTROL L1-C1 -- THE UNFOLD IS ASSERTED WITH `==`, NOT A TOLERANCE, AND THAT IS THE POINT.
% (1 - au_s_rent_m) is exactly 0.5; multiplication by 0.5 is exact in IEEE-754 (a halving); and
% nearest(1.9898)/2 == nearest(0.9949) because the rounding grid on [1,2) is exactly twice that on
% [0.5,1). So au_ibm_cf_load*(0.5*P) == theta_ibm*P for EVERY double P, and the live target's
% arithmetic is unchanged bit for bit. A tolerance here would hide a genuine re-scale; `==` cannot.
assert(pval('au_ibm_cf_load')*(1 - pval('au_s_rent_m')) == pval('theta_ibm'), ...
    ['mining STEP L1 (C1): the unfold is NOT bit-exact -- au_ibm_cf_load*(1-au_s_rent_m) = %.17g ' ...
     'against theta_ibm = %.17g. The live target''s arithmetic has changed and P4 is refuted.'], ...
    pval('au_ibm_cf_load')*(1 - pval('au_s_rent_m')), pval('theta_ibm'));
% ⛔ theta_ibm STAYS LIVE: it is the BELIEF law's coefficient (mining.mod's AU_IB_M_O, an
% esat_mining eqtags member = production's var_ib_m). Asserting it is still there is asserting
% that this step unfolded the LIVE target and left the companion alone.
l1_src  = fileread('mining.mod');
l1_ln   = splitlines(l1_src);
l1_code = strjoin(l1_ln(~startsWith(strtrim(l1_ln), '//')), newline);
assert(count(l1_code, 'AU_IB_M_O = theta_ibm*(AU_PCOM_GAP(-1) + AU_PCOM_BAR(-1) - au_bm_theta_rer*(AU_PCOM_BAR(-1) - au_bm_pcom_norm) + AU_S_GAP(-1)/100)') == 1, ...   % R369 (register §1.-1059): the A$ companion law
    'mining STEP L1 (C1): the BELIEF law no longer carries theta_ibm -- the unfold hit the wrong equation.');
assert(count(l1_code, 'theta_ibm*AU_PCOM_L') == 0, ...
    'mining STEP L1 (C1): the live target still carries the FOLDED theta_ibm -- the rewrite half-landed.');
% ⭐⭐ CONTROL L1-C2 -- THE NON-MEMBER ARGUMENT, ASSERTED. §2.6.1 of the driver: mining.mod does
% NOT include the belief core, so "the belief law is untouched" is not by itself the safety
% argument. What makes a new live regressor safe for the mint is a property of var_model -- THE
% COMPANION MATRIX SPANS ONLY THE MEMBER STATES, so a non-member contributes nothing to the minted
% h-vector. AU_CF_IBM_GAP must stay OUT of the eqtags list. Same control STEP J wrote for AU_CN_GAP.
% ⛔ MEASURED ON CODE LINES ONLY (trap 22/37): the comment above the equation names it four times.
l1_tags = extractBetween(l1_code, 'eqtags = [', ']');
assert(numel(l1_tags) == 1 && ~contains(l1_tags{1}, 'AU_CF_IBM_GAP'), ...
    ['mining STEP L1 (C2): AU_CF_IBM_GAP is an eqtags MEMBER of esat_mining. It must not be -- a ' ...
     'member would put a leg into the minted h-vector that production''s var_ib_m lacks.']);
l1_core = fileread(fullfile('belief_core_eqns.inc'));
assert(~contains(l1_core, 'AU_CF_IBM_GAP'), 'mining STEP L1 (C2): AU_CF_IBM_GAP reached the shared belief core.');
% HISTORY. The cash flow is a deterministic map of AU_PCOM_L, so its history is that map -- and it
% MUST carry variation: this is a LIVE object with data behind it, so the `> 0` form is the right
% one here (trap 29's boundary; a `== 0` control would pass on a broken port).
l1_cf = (1 - pval('au_s_rent_m')) * dbase.AU_PCOM_AUD_L.data;   % ROW SP.H5 (register §1.-920): cash flow in REAL A$
dbase.AU_CF_IBM_GAP = dseries(l1_cf, dbase.dates(1), 'AU_CF_IBM_GAP');
l1_cff = l1_cf(isfinite(l1_cf));
assert(std(l1_cff) > 1e-8, ...
    'mining STEP L1: CONTROL -- AU_CF_IBM_GAP has no variation (std %.3e); the cash-flow leg is dead', std(l1_cff));
fprintf('STEP L1 mining: au_s_rent_m %.4f au_ibm_cf_load %.4f; unfold BIT-EXACT vs theta_ibm %.6f; AU_CF_IBM_GAP std %.4f\n', ...
        pval('au_s_rent_m'), pval('au_ibm_cf_load'), pval('theta_ibm'), std(l1_cff));

% ---- ⭐ M6 STAGE 8b TRANCHE 1: production's ln_K_m (au_pac.mod:2410), the mining capital LEVEL.
% Accumulated from AU_DLN_KM. Zero start: the object is a LEVEL whose own level is never read (it
% is UNWIRED). [superseded] NL7-F2 2026-09-27: AU_KM_L is now read cross-block by AU_NLEAF_M (supply.mod) -- unwired WITHIN mining.mod only, so only its increments carry meaning here. ⛔ Built here, ABOVE the dyn_ols call
% (run-rule 11) and BELOW the dbase load that supplies AU_DLN_KM (run-rule 29).
%
% ⭐⭐⭐ THE RE-TREND RATE IS au_g_km AND NOT au_g_y — CORRECTED 2026-09-01 (U1), AND CHECK H IS
% WHAT FOUND IT. This line was written at §1.-204 (STAGE 8b, commit 6d8b112b) against the
% equation as it then stood, which re-trended at au_g_y. ⛔ BGP2 (§1.-222..-225, commit
% 1cc38a7e) MOVED THE EQUATION TO au_g_km AND DID NOT MOVE THIS LINE — the `.m`/`.mod`
% replication rule (run-rule 8) missed by one file, which is precisely Check H's founding class.
% ⭑ WHY au_g_km IS THE RIGHT RATE HERE, THOUGH PRODUCTION USES g_y: production's ln_K_m
% (au_pac.mod:2411) re-trends a RAW dln_k_m at g_y, but BGP2 DE-DRIFTS AUSPAC's AU_DLN_KM by
% au_g_km/100 (mining.mod:337), so the level must RE-TREND at THE SAME RATE or it is not the
% capital level at all — mining.mod:416 says exactly that. The de-drift and the re-trend are one
% decision, and CONTROL 8b-C5 below reads the rate OUT OF THE .mod rather than trusting this line.
% ⚠ MEASURED COST OF THE MISMATCH, exactly: (au_g_km - au_g_y)/100 = -0.0020026 per quarter, which
% is Check H's reported max residual 2.003e-03 to five significant figures, and the identical
% 0.0020026 that has been sitting in every PF Newton-failure diagnostic since 08-31.
b8_dkm = dbase.AU_DLN_KM.data;
b8_inc = b8_dkm + pval('au_g_km')/100;
b8_inc(~isfinite(b8_inc)) = 0;
b8_kml = cumsum(b8_inc);
% ⭐ ROW SP.DN3 (R349): AU_KM_L = log of the ABS-anchored stock (the data level; [superseded 2026-10-27] the zero-start cumsum, an arbitrary origin). The level is inert in the joint model (only AU_NLEAF_M reads it and
% AU_NADJ_M absorbs a shift exactly); the increments are what carry meaning, and they must still satisfy the law: AU_KM_L(t) - AU_KM_L(t-1) = AU_DLN_KM(t) + au_g_km/100 to 1e-12.
if dn3_on
    b8_kml = log(dbase.AU_KM_ABS.data);
    dn3_i = diff(b8_kml) - b8_inc(2:end); assert(max(abs(dn3_i(isfinite(dn3_i)))) < 1e-12 && all(isfinite(b8_kml)), 'mining ROW SP.DN3: AU_KM_L = log(AU_KM_ABS) does not satisfy KM_L(t) - KM_L(t-1) = DLN_KM + g/100 (max %.3e)', max(abs(dn3_i)));
end
dbase.AU_KM_L = dseries(b8_kml, dbase.dates(1), 'AU_KM_L');
% ---- ⭐⭐ CONTROL 8b-C5 (U1, 2026-09-01): THE HISTORY'S RE-TREND RATE IS READ OUT OF THE .mod.
% The defect this replaces was invisible for a day because TWO FILES each held the rate and only
% one was updated. So the rate is no longer asserted equal to a name typed here -- it is PARSED
% from mining.mod's own AU_KM_L equation, and the history is rebuilt to match whatever that says.
% ⚠ trap 56: the pattern is built by CONCATENATION, never through sprintf.
c5_src = fileread('mining.mod');
c5_eq  = regexp(c5_src, ['\[name=''AU_KM_L''\](.*?);'], 'tokens', 'once');
assert(~isempty(c5_eq), '8b-C5: could not locate the AU_KM_L equation in mining.mod.');
c5_rate = regexp(regexprep(c5_eq{1}, '\s+', ''), ...
                 ['\+' '(au_g_[A-Za-z0-9_]+)' '/100'], 'tokens', 'once');
assert(~isempty(c5_rate), ...
    '8b-C5: mining.mod''s AU_KM_L equation has no `+ au_g_*/100` re-trend term to match.');
assert(strcmp(c5_rate{1}, 'au_g_km'), ...
    ['8b-C5: mining.mod re-trends AU_KM_L at `%s` but this history is built with au_g_km. ' ...
     'The .m/.mod replication rule (run-rule 8) has been missed again -- rebuild the history ' ...
     'from the .mod''s rate, do not change this assert.'], c5_rate{1});
fprintf('8b-C5: AU_KM_L re-trend rate READ from mining.mod = %s (history matches)\n', c5_rate{1});

% ⭐ CONTROL 8b-C4 -- an accumulator must accumulate: finite everywhere and NOT constant.
b8_km = dbase.AU_KM_L.data;
assert(all(isfinite(b8_km)), 'mining STAGE 8b: AU_KM_L is not finite');
assert(std(b8_km) > 1e-8, 'mining STAGE 8b: AU_KM_L is constant (std %.3e); the accumulator is dead', std(b8_km));
% ⭐ CONTROL 8b-C2 -- UNWIRED WITHIN mining.mod, asserted STRUCTURALLY (trap 40), on code lines only (trap 22). [superseded] NL7-F2 2026-09-27: AU_KM_L IS read cross-block by AU_NLEAF_M (supply.mod); this control only ever asserted no reader IN THIS FILE.
b8_ln  = splitlines(fileread('mining.mod'));
b8_hit = strtrim(b8_ln(~startsWith(strtrim(b8_ln), '//') & contains(b8_ln, 'AU_KM_L')));
b8_ok  = strcmp(b8_hit,'AU_KM_L') | startsWith(b8_hit,'[name=''AU_KM_L''') | startsWith(b8_hit,'AU_KM_L =') | startsWith(b8_hit,'AU_KM_TGAP =');   % REVIEW ROW 1.5 (register §1.-1169): the capital-stock gap is its ONE reader in this file
assert(all(b8_ok), ['mining STAGE 8b (C2): AU_KM_L is READ by another equation in mining.mod ' ...
    '(offending line: "%s"). It is ported UNWIRED -- its production reader ln_QN_m is in a later wave. [superseded] NL7-F2 2026-09-27: AU_KM_L now has a cross-block reader, AU_NLEAF_M (supply.mod); this message describes mining.mod-internal wiring only.'], ...
    strjoin(b8_hit(~b8_ok), ' | '));
fprintf('STAGE 8b mining: AU_KM_L accumulated (std %.4f), UNWIRED within mining.mod [superseded] NL7-F2 2026-09-27: cross-block reader AU_NLEAF_M exists\n', std(b8_km));

% ======================================================================================
% ⭐ M6 STAGE 8 DEEP PUSH, TRANCHE B1 — THE THREE FOREIGN PRICE LEVELS.
% au_pac.mod :2620 pcm_f_level, :2651 p_oil_usd_level, :2657 p_fuel_usd_level.
% ⛔ ABOVE THE dyn_ols CALL (run-rule 13) and BELOW the dbase load that supplies AU_DPCOM,
% AU_PCOM_BAR and AU_PIBAR_US. ⭐ AU_PIBAR_US is safe to read here because run_pilot.m runs
% `financial_anchors` (PILOT 4b, ladder row 2.4b's hoist) BEFORE `mining`, so its history is already in
% dbase_updated. [superseded 2026-09-03, row 2.4b] it was `financial` itself at 4b (:131 vs :140); the
% financial block now runs at 7c-ii, AFTER prices, and financial.m asserts the hoisted series equals its own.
% ⚠ ASSERTED rather than assumed, because that ordering is a property of another file.
% ======================================================================================
b1map = {'beta_fp','au_beta_fp'; 'beta_pcmf_us','au_beta_pcmf_us'; ...
         'beta_pcmf_com','au_beta_pcmf_com'; 'pi_ss_us','au_piss_us'};
b1worst = 0; b1worstname = '';
for k = 1:size(b1map, 1)
    set_param_value(b1map{k,2}, pprod(b1map{k,1}));
    d = abs(pval(b1map{k,2}) - pprod(b1map{k,1}));
    if d > b1worst, b1worst = d; b1worstname = b1map{k,2}; end
end
assert(b1worst < 1e-12, 'mining B1: port failed, worst |diff| %.3e on %s', b1worst, b1worstname);

b1_dpcom = dbase.AU_DPCOM.data;
b1_pbar  = dbase.AU_PCOM_BAR.data;
b1_pius  = dbase.AU_PIBAR_US.data;
assert(any(isfinite(b1_pius)), ...
    ['mining B1: AU_PIBAR_US has no finite history. run_pilot.m must run `financial_anchors` (the row 2.4b ' ...
     'hoist at 4b) BEFORE `mining`; if that order changed, AU_PCM_F_L cannot be built here.']);

% ⭐⭐⭐ eps_tot_perm WITHOUT A CARRIER, AND IT IS AN IDENTITY RATHER THAN AN APPROXIMATION.
% p_oil_usd_level and p_fuel_usd_level BOTH read production's eps_tot_perm, and the container
% forbids one residual in two equations. AU_PCOM_BAR = AU_PCOM_BAR(-1) + res_AU_PCOM_BAR is
% production's pcom_bar ported (the pin calls it "the eps_tot_perm carrier"), so
%     eps_tot_perm == AU_PCOM_BAR - AU_PCOM_BAR(-1)    at every date, in every simulation.
b1_eps = [NaN; diff(b1_pbar)];

% x100: production's dln_pcom and these price levels are PERCENT; AUSPAC's AU_DPCOM and
% AU_PCOM_BAR are FRACTION (build_dbase.m:153 sets AU_PCOM_L = log(pcom)). The bridge is here
% and in mining.mod, at the point of use, never inside a coefficient.
b1_oil_inc  = 100*b1_dpcom;   % REVIEW ROW 1.1 (2026-11-10): the law reads 100*dAU_PCOM_L, which AU_DPCOM is on history. [superseded] + 100*b1_eps
b1_fuel_inc = pval('au_beta_fp')*b1_oil_inc;
b1_pcmf_inc = pval('au_beta_pcmf_us')*([NaN; b1_pius(1:end-1)] - pval('au_piss_us')) ...   % ROW RV2.2: no bridge (identically zero on history, asserted below)
            + pval('au_beta_pcmf_com')*100*[NaN; b1_dpcom(1:end-1)];
b1_oil_inc(~isfinite(b1_oil_inc))   = 0;
b1_fuel_inc(~isfinite(b1_fuel_inc)) = 0;
b1_pcmf_inc(~isfinite(b1_pcmf_inc)) = 0;
dbase.AU_P_OIL_USD_L  = dseries(cumsum(b1_oil_inc),  dbase.dates(1), 'AU_P_OIL_USD_L');
dbase.AU_P_FUEL_USD_L = dseries(cumsum(b1_fuel_inc), dbase.dates(1), 'AU_P_FUEL_USD_L');
dbase.AU_PCM_F_L      = dseries(cumsum(b1_pcmf_inc), dbase.dates(1), 'AU_PCM_F_L');
dbase.res_AU_P_FUEL_USD_L = dseries(zeros(dbase.nobs,1), dbase.dates(1), 'res_AU_P_FUEL_USD_L');
dbase.res_AU_PCM_F_L      = dseries(zeros(dbase.nobs,1), dbase.dates(1), 'res_AU_PCM_F_L');
% ⭐ ROW SP.H5F (register §1.-931, audit H5 remainder): the three foreign price LEVELS on data (data/foreign_prices_q.csv): oil = real Brent, fuel = the
% 6457 fuel import price in real US$, PCM_F = the trading-partner price behind the RBA real TWI. Zero at the first quarter (this accumulator family's
% convention), carried flat beyond the data; residuals on history = the data's change minus the law's increment. On history the laws' increments
% double-count the commodity change (AU_DPCOM = dAU_PCOM_L and dAU_PCOM_BAR = dAU_PCOM_L, register §1.-930); the residuals absorb it.
% [superseded 2026-10-21, row SP.H5F] the cumulated law increments above.
h5f_T = auspac_cut(readtable(fullfile('..', '..', 'data', 'foreign_prices_q.csv'), 'TextType', 'string'), 'foreign_prices_q.csv');
h5f_k = str2double(extractBefore(h5f_T.date, 'Q'))*4 + str2double(extractAfter(h5f_T.date, 'Q')) - 1;
h5f_q1 = sscanf(char(dbase.dates(1)), '%dQ%d'); h5f_kr = h5f_q1(1)*4 + h5f_q1(2) - 1 + (0:dbase.nobs-1)';
for h5f_c = {{'AU_P_OIL_USD_L', 'oil_usd_real', b1_oil_inc, 'res_AU_P_OIL_USD_L'}, {'AU_P_FUEL_USD_L', 'fuel_usd_real', b1_fuel_inc, 'res_AU_P_FUEL_USD_L'}}
    h5f = h5f_c{1}; h5f_lv = arrayfun(@(k) h2a_pick(h5f_T.(h5f{2}), h5f_k, k), h5f_kr);
    h5f_f1 = find(isfinite(h5f_lv), 1); h5f_f2 = find(isfinite(h5f_lv), 1, 'last');
    assert(~isempty(h5f_f1) && h5f_f1 == 1, 'mining ROW SP.H5F: %s does not cover the first dbase quarter', h5f{2});
    h5f_lv(h5f_f2+1:end) = h5f_lv(h5f_f2); h5f_lv = h5f_lv - h5f_lv(1);
    h5f_res = [0; diff(h5f_lv)] - [0; h5f{3}(2:end)];
    dbase.(h5f{1}) = dseries(h5f_lv, dbase.dates(1), h5f{1}); dbase.(h5f{4}) = dseries(h5f_res, dbase.dates(1), h5f{4});
    fprintf('mining ROW SP.H5F: %s on DATA (%s) -- residual mean %+.3f sd %.3f\n', h5f{1}, h5f{2}, mean(h5f_res(2:end)), std(h5f_res(2:end)));
end
% ⭐ ROW SP.H5F-b (register §1.-931, PREREG_SP_H5F Addendum C): the foreign-competitor price on data NET of pi_ss_us -- the PCM_F law moves only with US
% inflation's DEVIATION from its steady state, so its history is the trading-partner price behind the RBA real TWI less that trend. Zero at the first quarter.
h5fb_lv = arrayfun(@(k) h2a_pick(h5f_T.pf_tp, h5f_k, k), h5f_kr); h5fb_f2 = find(isfinite(h5fb_lv), 1, 'last');
assert(isfinite(h5fb_lv(1)), 'mining ROW SP.H5F-b: the trading-partner price does not cover the first dbase quarter');
h5fb_lv(h5fb_f2+1:end) = h5fb_lv(h5fb_f2); h5fb_lv = h5fb_lv - h5fb_lv(1) - pval('au_piss_us')*(0:dbase.nobs-1)';
h5fb_res = [0; diff(h5fb_lv)] - [0; b1_pcmf_inc(2:end)];
dbase.AU_PCM_F_L = dseries(h5fb_lv, dbase.dates(1), 'AU_PCM_F_L'); dbase.res_AU_PCM_F_L = dseries(h5fb_res, dbase.dates(1), 'res_AU_PCM_F_L');
fprintf('mining ROW SP.H5F-b: AU_PCM_F_L on DATA net of pi_ss_us -- residual mean %+.3f sd %.3f\n', mean(h5fb_res(2:end)), std(h5fb_res(2:end)));

% ⛔⛔ TWO HISTORY CONVENTIONS THAT ARE NOT MINE AND MUST BE ASSERTED, NOT ASSUMED.
% (1) financial.m:162 sets AU_PIBAR_US to the CONSTANT au_piss_us on history ("production gives
%     them AR laws toward a CALIBRATED SS with no data behind them"), so the US-inflation leg
%     (AU_PIBAR_US(-1) - au_piss_us) IS EXACTLY ZERO on history. AU_PCM_F_L's history is
%     therefore its commodity leg alone. The leg is WRITTEN OUT rather than dropped -- a channel
%     only a shock can open must still be visible (financial.m's own AU_H_STAR_GAP idiom) --
%     and the zero is asserted so a nonzero becomes a finding rather than a surprise.
% (2) build_dbase.m:868 sets AU_PCOM_BAR = AU_PCOM_L ("bar = level, gap zero"), so ON HISTORY
%     res_AU_PCOM_BAR and AU_DPCOM are THE SAME SERIES and the oil level's two legs coincide:
%     its history is 200*diff(AU_PCOM_L), not production's two independent innovations. ⭐ IN
%     SIMULATION THEY SEPARATE CORRECTLY, because res_AU_PCOM_BAR is its own shock there. This
%     is a property of AUSPAC's history convention, disclosed rather than discovered later.
b1_uslag = [NaN; b1_pius(1:end-1)] - pval('au_piss_us');
b1_uslag = b1_uslag(isfinite(b1_uslag));
assert(max(abs(b1_uslag)) < 1e-12, ...
    ['mining B1: AU_PIBAR_US is no longer constant on history (max |dev| %.3e). The ' ...
     'US-inflation leg of AU_PCM_F_L is now LIVE on history -- re-read financial.m:162 and ' ...
     'confirm the level is the one production means before trusting AU_PCM_F_L.'], ...
    max(abs(b1_uslag)));

% ⭐ CONTROL B1-C3 -- an accumulator must accumulate (trap 21: an inert port scores like a
% perfect one). Finite everywhere, and NOT constant. ⚠ All three survive this test through
% their COMMODITY leg only, per (1) above.
for nm = {'AU_P_OIL_USD_L','AU_P_FUEL_USD_L','AU_PCM_F_L'}
    d = dbase.(nm{1}).data;
    assert(all(isfinite(d)), 'mining B1: %s is not finite', nm{1});
    assert(std(d) > 1e-8, 'mining B1: %s is constant (std %.3e); the accumulator is dead', ...
        nm{1}, std(d));
end

% ⛔⛔ CONTROL B1-C1 -- A SELF-ASSERTING DEBT GUARD, and it is the price of not building a
% carrier. The eps_tot_perm identity above holds ONLY while AU_PCOM_BAR is a driftless random
% walk whose single innovation is res_AU_PCOM_BAR. THE DAY IT GAINS A DRIFT OR A SECOND DRIVER,
% AU_P_OIL_USD_L and AU_P_FUEL_USD_L SILENTLY STOP READING PRODUCTION'S SHOCK -- no gate would
% catch it, because both equations would still solve, still revert and still be in band.
% ⚠ Measured on CODE, not on the comments describing it (rule 19), and STRUCTURALLY: the exact
% RHS, not a count.
b1_ln   = splitlines(fileread('mining.mod'));
b1_code = strtrim(b1_ln(~startsWith(strtrim(b1_ln), '//')));
b1_bar  = b1_code(startsWith(b1_code, 'AU_PCOM_BAR ='));
assert(numel(b1_bar) == 1, ...
    'mining B1 (C1): expected exactly one AU_PCOM_BAR law in mining.mod, found %d', numel(b1_bar));
b1_rhs  = erase(strtrim(erase(extractAfter(b1_bar{1}, '='), ';')), ' ');
assert(strcmp(b1_rhs, 'AU_PCOM_BAR(-1)+res_AU_PCOM_BAR'), ...
    ['mining B1: CONTROL C1 FIRED -- AU_PCOM_BAR is no longer a driftless RW (RHS is now "%s"). ' ...
     'AU_P_OIL_USD_L and AU_P_FUEL_USD_L read (AU_PCOM_BAR - AU_PCOM_BAR(-1)) AS production''s ' ...
     'eps_tot_perm; that identity is now BROKEN. Build an explicit carrier before going further.'], ...
    b1_rhs);

% ⭐ CONTROL B1-C2 -- UNWIRED WITHIN mining.mod, asserted STRUCTURALLY on code lines only (the 8b-C2 pattern). [superseded] NL7-F2 2026-09-27: all three now have cross-block readers -- AU_P_OIL_USD_L/AU_P_FUEL_USD_L/AU_PCM_F_L are read by AU_P_OIL_AUD_L/AU_P_FUEL_AUD_L/AU_PCM_AUD_L (prices.mod); this control only ever asserted no reader IN THIS FILE.
% ⛔⛔ WORD BOUNDARIES ARE LOAD-BEARING HERE AND I CAUGHT THIS BEFORE RUNNING IT (rule 20).
% A plain `contains` matches res_AU_P_FUEL_USD_L and res_AU_PCM_F_L -- the equations' OWN
% residuals -- so the control would have aborted a CORRECT port on its own shock name. That is
% trap 22's class exactly, and the fiscal.m counterpart of this control was worse: `contains AU_G_GAP`
% hits AU_TAU_G_GAP seven times. Matched with explicit non-word lookaround, never `contains`.
for nm = {'AU_P_OIL_USD_L','AU_P_FUEL_USD_L','AU_PCM_F_L'}
    b1_pat = ['(?<![A-Za-z0-9_])' nm{1} '(?![A-Za-z0-9_])'];
    h  = b1_code(~cellfun(@isempty, regexp(b1_code, b1_pat, 'once')));
    ok = strcmp(h, nm{1}) | startsWith(h, ['[name=' char(39) nm{1} char(39)]) ...
       | startsWith(h, [nm{1} ' =']);
    assert(all(ok), ['mining B1 (C2): %s is READ by another equation in mining.mod ' ...
        '(offending line: "%s"). All three are ported UNWIRED [superseded] NL7-F2 2026-09-27: all now have cross-block readers in prices.mod (AU_P_OIL_AUD_L/AU_P_FUEL_AUD_L/AU_PCM_AUD_L); this control only asserts no reader IN mining.mod. and the tranche predicts ' ...
        '0 of 136 parity legs move.'], nm{1}, strjoin(h(~ok), ' | '));
end
fprintf('B1 mining: 3 foreign price levels accumulated, UNWIRED within mining.mod [superseded] NL7-F2 2026-09-27: cross-block readers exist in prices.mod (oil std %.4f)\n', ...
    std(dbase.AU_P_OIL_USD_L.data));

% Target: constant estimated, commodity elasticity imposed at theta_ibm (in the .mod).
dbase = dyn_ols(dbase, {'AU_MINING_TARGET', 'AU_IB_M_O'}, {'AU_MINING_TARGET'}, {}, ...
                {{'au_mining_tar_const'}}, rangeOLS);
% ⭐ REVIEW ROW 1.5 (register §1.-1169; first review A3): the capital-stock gap's history and its centring constant. AU_IB_M_O's history is the target
% just fitted; AU_KM_L is the ABS-anchored stock (SP.DN3). The constant is the mean over the target's range, so the gap is zero on average there.
mk_raw = dbase.AU_IB_M_O.data - dbase.AU_KM_L.data; mk_in = false(size(mk_raw)); mk_in(find(dbase.dates == rangeOLS(1), 1):find(dbase.dates == rangeOLS(end), 1)) = true; mk_in = mk_in & isfinite(mk_raw);
assert(nnz(mk_in) >= auspac_min_obs(100), 'mining REVIEW ROW 1.5: the capital-stock gap is finite on %d quarters of the target range', nnz(mk_in));
mk_c = mean(mk_raw(mk_in)); set_param_value('au_km_tgap_c', mk_c);
dbase.AU_KM_TGAP = dseries(mk_raw - mk_c, dbase.dates(1), 'AU_KM_TGAP');
fprintf('mining REVIEW ROW 1.5: au_km_tgap_c = %+.6f; the gap at 2003Q1 / 2008Q1 / 2012Q4 / 2016Q4 / last = %+.3f / %+.3f / %+.3f / %+.3f / %+.3f (sd %.3f, %d quarters)\n', mk_c, ...
        dbase.AU_KM_TGAP(dates('2003Q1')).data, dbase.AU_KM_TGAP(dates('2008Q1')).data, dbase.AU_KM_TGAP(dates('2012Q4')).data, dbase.AU_KM_TGAP(dates('2016Q4')).data, mk_raw(find(mk_in, 1, 'last')) - mk_c, std(mk_raw(mk_in)), nnz(mk_in));

% The O-target's perceived-law drift, estimated equation by equation rather than by
% SUR. SUR needs a nonsingular cross-equation residual covariance and there is none
% here: the O-target is an exact affine map of the commodity price, so the two
% equations' residuals are perfectly collinear (measured — see the note in
% mining.mod). Equation-by-equation OLS is not a workaround for a broken tool, it is
% the estimator that fits this structure.
% ⚠ au_pcom_drift is GONE, not merely unestimated (§1.-82). AU_PCOM_L is a DRIFTLESS
% RW — production's pcom_bar form. The drift estimate was +0.010012/q and
% SIGNIFICANT; it is imposed away on a THEORY TARGET (a relative price cannot grow
% without bound on a BGP), with the full argument beside the equation in mining.mod.
% ⛔ THE au_ib_m_o_drift OLS IS GONE WITH THE PARAMETER (M2, PORT_SPEC_ib_m.md §7.2).
% AU_IB_M_O is no longer an estimated RW+drift: it is production's var_ib_m, a STATIC map of the
% commodity level at theta_ibm, PORTED. There is no native speed left in it to estimate, and
% estimating a ported law would be the 1.-136 violation this programme exists to avoid.
% ---- M2: the belief gap's AR speed, PORTED. ⛔ NOT pprod('rho_pcomgap'): the compiled
% rho_pcomgap is DEAD AND DIVERGENT (Check N S1's own worked example). The load-bearing value is
% production's own 1 - lambda_pcom, which is what its level-EC actually runs at.
set_param_value('au_rho_pcomgap', 1 - pprod('lambda_pcom'));
% ⭐ R369 (register §1.-1059): the A$ companion's three constants -- the live law's persistence rho_s, AU_S_BAR's commodity loading theta_rer_com and its
% norm (the mean of the finite AU_PCOM_BAR history, financial_anchors.m's rule) -- READ, never typed.
set_param_value('au_bm_s_rho', pprod('rho_s')); set_param_value('au_bm_theta_rer', pprod('theta_rer_com'));
r369_pcb = dbase.AU_PCOM_BAR.data; set_param_value('au_bm_pcom_norm', mean(r369_pcb(isfinite(r369_pcb))));
assert(abs(pval('au_bm_s_rho') - pprod('rho_s')) < 1e-12 && abs(pval('au_bm_theta_rer') - pprod('theta_rer_com')) < 1e-12, 'mining R369: the A$ companion constants did not land');
assert(abs(pval('au_rho_pcomgap') - (1 - pprod('lambda_pcom'))) < 1e-12, ...
    'M2: au_rho_pcomgap did not take');

% ---- M2: AU_PCOM_GAP needs a dbase HISTORY -- PAC's NLS reads a series for every var_model
% member. ⛔ NOT the live identity AU_PCOM_L - AU_PCOM_BAR: build_dbase.m:639 sets bar = level on
% the whole panel, so that is IDENTICALLY ZERO and a constant series mints a loading of exactly
% zero -- the very defect (h = 0) this port exists to remove. Run the state's OWN LAW on observed
% forcing instead, the AU_IH_HAT / AU_G_GAP idiom.
rho_pg = 1 - pprod('lambda_pcom');
d      = dbase.AU_DPCOM.data;
g      = nan(size(d));
i0     = find(isfinite(d), 1);
g(i0)  = 0;
for t = i0+1:numel(d)
    if isfinite(d(t-1)), g(t) = rho_pg*g(t-1) + d(t-1);
    else,                g(t) = g(t-1); end
end
g = g - mean(g(isfinite(g)));                     % SS = 0, as production's pcom_gap is
% ⭐ ROW SP.DN8 (R349, register §1.-1038; PREREG_SP_D.md): THE HISTORY IS THE LIVE IDENTITY ON THE DATA. [superseded 2026-10-27, row SP.DN8] the AR(0.90) proxy above
% (the lines from `rho_pg` to `g - mean(g)`) and its "mints a loading of exactly zero" rationale: (1) the joint model already uses the identity -- pe_eval_names lists
% AU_PCOM_GAP ("DEFINITIONAL in the joint model") ahead of pac_expectation_pac_mining, so the baseline inversion, the launch state and res_AU_IB_M are computed on the zero
% gap (control P3a below); (2) the mint reads the companion's parameters, not data (control P2 below); the AR history fed only the NLS native fit, a comparator whose speeds are
% ported over it unconditionally. Check H's CONVENTION row (identity_history_pin.txt) recorded this tension. AUSPAC_DN8_PCOM_GAP=0 keeps the proxy (control C0).
dn8_on = ~strcmp(getenv('AUSPAC_DN8_PCOM_GAP'), '0');
if dn8_on
    g = dbase.AU_PCOM_L.data - dbase.AU_PCOM_BAR.data;   % the identity on the data (build_dbase.m: BAR = L, so exactly zero where both are finite)
end
dbase.AU_PCOM_GAP = dseries(g, dbase.dates(1), 'AU_PCOM_GAP');
if dn8_on
    % ⭐ CONTROL SP.DN8-P1 -- the WHOLE stored series equals the identity (not only the indices the lines above wrote), to 0.0, and no NaN where both inputs are finite.
    dn8_L = dbase.AU_PCOM_L.data; dn8_B = dbase.AU_PCOM_BAR.data; dn8_S = dbase.AU_PCOM_GAP.data; dn8_f = isfinite(dn8_L) & isfinite(dn8_B);
    assert(any(dn8_f) && all(isfinite(dn8_S(dn8_f))) && all(isnan(dn8_S(~dn8_f))), 'mining ROW SP.DN8 (P1): AU_PCOM_GAP is not finite exactly where AU_PCOM_L and AU_PCOM_BAR are both finite');
    assert(max(abs(dn8_S(dn8_f) - (dn8_L(dn8_f) - dn8_B(dn8_f)))) == 0, 'mining ROW SP.DN8 (P1): AU_PCOM_GAP is not AU_PCOM_L - AU_PCOM_BAR');
    % ⭐ CONTROL SP.DN8-P3a -- scope fact 1: the joint model's evaluated history is the identity because pe_eval_names puts AU_PCOM_GAP BEFORE the mining expectation.
    if isempty(which('pe_eval_names')), addpath(fullfile(fileparts(mfilename('fullpath')), '..')); end
    dn8_pe = pe_eval_names(); dn8_ia = find(strcmp(dn8_pe, 'AU_PCOM_GAP')); dn8_ib = find(strcmp(dn8_pe, 'pac_expectation_pac_mining'));
    assert(isscalar(dn8_ia) && isscalar(dn8_ib) && dn8_ia < dn8_ib, 'mining ROW SP.DN8 (P3a): pe_eval_names no longer evaluates AU_PCOM_GAP before pac_expectation_pac_mining -- fact 1 fails, STOP');
    fprintf('mining ROW SP.DN8: AU_PCOM_GAP history = AU_PCOM_L - AU_PCOM_BAR (max |gap| %.1e over %d quarters; the proxy had sd %.4f); P1 and P3a pass\n', max(abs(dn8_S(dn8_f))), nnz(dn8_f), std(g(dn8_f)));
else
    assert(std(dbase.AU_PCOM_GAP.data(isfinite(dbase.AU_PCOM_GAP.data))) > 0, ...
        'AU_PCOM_GAP has no variation -- it would mint a loading of exactly zero');
end

% PAC host by NLS.
dbase.res_AU_IB_M = dseries(nan(dbase.nobs, 1), dbase.dates(1), 'res_AU_IB_M');
pac.initialize('pac_mining');
pac.update.expectation('pac_mining');
pac.estimate.nls('AU_MINING_PAC', eparams_m, dbase, rangePAC, 'annealing');

% ---- the NATIVE fit (comparator), then the PORT, then the RE-MINT (§1.-143(5)) ---------
nat_ec_m = pval('au_ecm_pac_mining'); nat_L1_m = pval('au_ib_m_pac_L1'); nat_pc_m = pval('au_ib_m_pcom_sr');
global oo_; nat_T_m = oo_.pac.pac_mining.student; nat_N_m = oo_.pac.pac_mining.parnames;   % ROW DB2.2: the native fit's t (vs zero), for the anchor tests in the report
nat_kg_m = pval('au_ib_m_kgap');   % REVIEW ROW 1.5: the capital-stock gap's native loading (its t is in nat_T_m)
% ⭐ REVIEW ROW 1.5 (R434 delegation, register §1.-1169; first review A3): WHAT SHIPS. AUSPAC_MK selects it (default below):
%   'ported'  production's three speeds and NO capital-stock gap (the record before this row);
%   'native'  the joint NLS fit above, all four;
%   a number  the flow error-correction speed HELD at that value, the other three re-estimated conditional on it (the employment block's idiom).
% DEFAULT '0.03' (CALIBRATED, disclosed): at the native speed 0.0037 the mining capital cycle is so lightly damped that long-run rows are still MOVING
% at 200 quarters (Tier D MK1: AU_IB on the supply arms, AU_X on the appreciation arm); at 0.03 they settle (Tier D MK2) and the boom and fall-back
% remain (+2.3 %% of business investment at Q24-Q32, +1.7 %% at Q80 on a permanent +10 %% commodity rise). 0.03 is inside one standard error of the
% unrestricted OLS estimate (0.013, s.e. 0.017, register §1.-1169) and far below the ported 0.1269 the data reject (t against the anchor -71).
mk_mode = getenv('AUSPAC_MK'); if isempty(mk_mode), mk_mode = '0.03'; end
mk_b0 = str2double(mk_mode);
if strcmp(mk_mode, 'ported')
    set_param_value('au_ecm_pac_mining', pprod('b0_ibm'));
    set_param_value('au_ib_m_pac_L1',    pprod('b1_ibm'));
    set_param_value('au_ib_m_pcom_sr',   pprod('b3_ibm'));   % b3_ibm*(dln_pcom/100): percent->fraction, so 1:1 on diff(AU_PCOM_AUD_L) (the host reads the A$ index since SP.H5; label RV1.7)
    set_param_value('au_ib_m_kgap', 0);
elseif strcmp(mk_mode, 'native')
elseif isfinite(mk_b0)
    assert(mk_b0 > 0 && mk_b0 < 1, 'mining REVIEW ROW 1.5: AUSPAC_MK = %s is not a speed', mk_mode);
    set_param_value('au_ecm_pac_mining', mk_b0);
    mk_ep = struct('au_ib_m_pac_L1', nat_L1_m, 'au_ib_m_pcom_sr', nat_pc_m, 'au_ib_m_kgap', nat_kg_m);
    pac.estimate.nls('AU_MINING_PAC', mk_ep, dbase, rangePAC, 'annealing');
    assert(abs(pval('au_ecm_pac_mining') - mk_b0) < 1e-12, 'mining REVIEW ROW 1.5: the conditional NLS moved the held speed');
else
    error('mining REVIEW ROW 1.5: AUSPAC_MK = %s is not ''ported'', ''native'' or a number', mk_mode);
end
mk_T = oo_.pac.pac_mining.student; mk_N = oo_.pac.pac_mining.parnames;   % the t-statistics of whichever NLS ran last
fprintf('mining REVIEW ROW 1.5 (%s): ships ec %+.6f  L1 %+.6f  pcom_sr %+.6f  kgap %+.6f | native ec %+.6f  L1 %+.6f  pcom_sr %+.6f  kgap %+.6f\n', mk_mode, ...
        pval('au_ecm_pac_mining'), pval('au_ib_m_pac_L1'), pval('au_ib_m_pcom_sr'), pval('au_ib_m_kgap'), nat_ec_m, nat_L1_m, nat_pc_m, nat_kg_m);
for mk_k = 1:numel(mk_N), fprintf('mining REVIEW ROW 1.5 (%s): last NLS %-20s t %+.2f\n', mk_mode, mk_N{mk_k}, mk_T(mk_k)); end
% ---- S9 R1 PROBE SWITCH (default OFF, asserted inert; PREREG_S9_R1_SPEED_ADJUDICATION.md) ----
% Declines the port overwrite above for this host when AUSPAC_R1_NATIVE names it, so the
% expectation re-mint below runs on the NATIVE fit and port_ok correctly goes FALSE (C-R1b).
r1_probe = r1_native('mining', {'au_ecm_pac_mining', nat_ec_m; 'au_ib_m_pac_L1', nat_L1_m; 'au_ib_m_pcom_sr', nat_pc_m});
pac.update.expectation('pac_mining');
port_ok = abs(pval('au_ecm_pac_mining') - pprod('b0_ibm')) < 1e-12 && abs(pval('au_ib_m_pac_L1') - pprod('b1_ibm')) < 1e-12 ...
       && abs(pval('au_ib_m_pcom_sr') - pprod('b3_ibm')) < 1e-12 && abs(pval('au_lambda_pcom') - pprod('lambda_pcom')) < 1e-12;

% pac.print is what writes the .inc artefacts read below. It is guarded because it
% crashes on COMPOSITE targets (print_expectations.m:442, measured on consumption);
% mining's target is simple, so this is expected to succeed — the guard is there so
% a shipped-code failure can never take down a run after the mint has succeeded and
% before the report token is written.
try
    pac.print('pac_mining', 'AU_MINING_PAC');
    pacprint_ok = true;
catch ME_print
    pacprint_ok = false;
    fprintf('NOTE pac.print failed on the mining target: %s\n', ME_print.message);
end

% ⭐ CONTROL SP.DN8-P2 (R349) -- scope fact 2: the PAC mint does not read data, so the minted h_pac_mining_* vector must equal the PRIOR run's report (read here, before it is
% rewritten below) to 1e-15 (the report prints %+.16f). A failure means the h-vector DID depend on the AU_PCOM_GAP history: STOP. Retire this control when a later row legitimately re-mints.
% ⭐ R369 (register §1.-1059) IS the legitimate re-mint this control names: it is skipped exactly when the prior report predates the A$ companion (no
% h_pac_mining_var_AU_S_GAP_lag_1 line), and runs again from the next pilot on.
r369_prior = ''; if isfile('mining_block_report.txt'), r369_prior = fileread('mining_block_report.txt'); end
% ⭐ REVIEW ROW 1.5 (register §1.-1169) is a legitimate re-mint too: the h-vector is a function of the host's speed and lag, so the control is skipped
% exactly when the prior report shipped a different speed or lag (it runs again from the next pilot on).
mk_pe = regexp(r369_prior, 'au_ecm_pac_mining\s*=\s*([-+0-9.eE]+)', 'tokens', 'once'); mk_pl = regexp(r369_prior, 'au_ib_m_pac_L1\s*=\s*([-+0-9.eE]+)', 'tokens', 'once');
mk_remint = isempty(mk_pe) || isempty(mk_pl) || abs(str2double(mk_pe{1}) - pval('au_ecm_pac_mining')) > 5e-11 || abs(str2double(mk_pl{1}) - pval('au_ib_m_pac_L1')) > 5e-11;
if isfile('mining_block_report.txt') && mk_remint
    fprintf('mining ROW SP.DN8 (P2): SKIPPED -- REVIEW ROW 1.5 re-mint (the prior report shipped a different speed or lag)\n');
elseif isfile('mining_block_report.txt') && ~contains(r369_prior, 'h_pac_mining_var_AU_S_GAP_lag_1')
    fprintf('mining ROW SP.DN8 (P2): SKIPPED -- the R369 re-mint run (the prior report predates the A$ companion)\n');
elseif isfile('mining_block_report.txt')
    dn8_txt = fileread('mining_block_report.txt'); dn8_w = 0; dn8_n = 0;
    for i = 1:numel(M_.param_names)
        nm = M_.param_names{i};
        if startsWith(nm, 'h_pac_mining')
            dn8_t = regexp(dn8_txt, ['\n\s*' nm '\s*=\s*([-+0-9.eE]+)'], 'tokens', 'once');
            assert(~isempty(dn8_t), 'mining ROW SP.DN8 (P2): the prior report carries no %s', nm);
            dn8_w = max(dn8_w, abs(M_.params(i) - str2double(dn8_t{1}))); dn8_n = dn8_n + 1;
        end
    end
    assert(dn8_n >= 5 && dn8_w < 1e-15, 'mining ROW SP.DN8 (P2): the minted h_pac_mining vector moved by %.3e over %d names against the prior report -- the mint READS the gap history, STOP', dn8_w, dn8_n);
    fprintf('mining ROW SP.DN8 (P2): minted h_pac_mining_* (%d names) equal the prior report, max |diff| %.1e\n', dn8_n, dn8_w);
end
fid = fopen('mining_block_report.txt', 'w');
fprintf(fid, 'AUSPAC mining block — mining business investment, SIMPLE kind=dl PAC target\n');
fprintf(fid, 'run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));
fprintf(fid, 'estimation range: target/companion %s..%s, host %s..%s (DERIVED from the data)\n\n', ...
        char(rangeOLS(1)), char(rangeOLS(end)), char(rangePAC(1)), char(rangePAC(end)));
fprintf(fid, 'declared kind = %s   (§1.-46: dl can NEVER be inferred; Dynare would have said dd)\n\n', ...
        M_.pac.pac_mining.kind);
fprintf(fid, '=== PORTED (READ from auspac/ported/model_object.json — never typed; rule P63 under R3) ====\n');
fprintf(fid, '  REVIEW ROW 1.5 (register 1.-1169), the HOST ships the set AUSPAC_MK = %s -- NOT the port, unless that reads ''ported'':\n', mk_mode);
fprintf(fid, '  %-24s = %+.10f   <- the flow error-correction speed: HELD (CALIBRATED) when AUSPAC_MK is a number; production b0_ibm = %+.4f\n', 'au_ecm_pac_mining', pval('au_ecm_pac_mining'), pprod('b0_ibm'));
fprintf(fid, '  %-24s = %+.10f   <- ESTIMATED conditional on the held speed (NLS); production b1_ibm = %+.4f\n', 'au_ib_m_pac_L1', pval('au_ib_m_pac_L1'), pprod('b1_ibm'));
fprintf(fid, '  %-24s = %+.10f   <- ESTIMATED conditional on the held speed (NLS), on diff(AU_PCOM_AUD_L); production b3_ibm = %+.4f\n', 'au_ib_m_pcom_sr', pval('au_ib_m_pcom_sr'), pprod('b3_ibm'));
fprintf(fid, '  %-24s = %+.10f   <- ESTIMATED conditional on the held speed (NLS): the loading on the capital-stock gap AU_KM_TGAP(-1); native joint fit %+.6f\n', 'au_ib_m_kgap', pval('au_ib_m_kgap'), nat_kg_m);
for mk_k = 1:numel(mk_N), fprintf(fid, '    last NLS t: %-20s %+.2f\n', mk_N{mk_k}, mk_T(mk_k)); end
fprintf(fid, '  %-24s = %+.10f   <- the sample mean of AU_IB_M_O - AU_KM_L (DERIVED), so the gap is zero on average over the target range\n', 'au_km_tgap_c', pval('au_km_tgap_c'));
fprintf(fid, '  %-24s = %+.10f   <- lambda_pcom (level-to-trend EC, au_pac.mod:2376)\n', 'au_lambda_pcom', pval('au_lambda_pcom'));
fprintf(fid, '  %-24s = %+.10f   <- rho_pcom (:3085)\n', 'au_rho_pcom', pval('au_rho_pcom'));
fprintf(fid, '  %-24s = %+.10f   <- lambda_q_us (:2323): the US gap''s own law, so the projection does not hold it flat\n', 'au_lambda_q_us', pval('au_lambda_q_us'));
fprintf(fid, '  %-24s = %+.10f   <- b_us_pcom on AU_YHAT_US/100 (percent gap -> fraction growth)\n', 'au_b_us_pcom', pval('au_b_us_pcom'));
fprintf(fid, '  %-24s = %+.10f   <- delta_k_m (mining PIM)\n', 'au_delta_k_m', pval('au_delta_k_m'));
fprintf(fid, '  %-24s = %+.10f   <- kappa_qk_m (capacity returns to reproducible capital)\n', 'au_kappa_qk_m', pval('au_kappa_qk_m'));
fprintf(fid, '  au_w_ttb4..16 <- w_ttb4..16 (time-to-build weights), sum %.6f\n', sum(arrayfun(@(k) pval(sprintf('au_w_ttb%d',k)), 4:16)));
fprintf(fid, '  PORT LANDED (live values equal production''s to 1e-12) : %s\n', string(port_ok));
if r1_probe
    fprintf(fid, ['%s S9 R1 PROBE ACTIVE — the port overwrite was DECLINED for this host, so the\n' ...
                  '  live speeds above are the block''s OWN NATIVE FIT. PROBE RUN, never a landed\n' ...
                  '  configuration; PORT LANDED reads false BY DESIGN (control C-R1b, S9 R1).\n'], char(9888));
end
fprintf(fid, 'NATIVE FIT — comparator only, re-derived from data this cycle (no "="):\n');
fprintf(fid, '  au_ecm_pac_mining native %+.10f   ported %+.10f   ratio %.2fx\n', nat_ec_m, pval('au_ecm_pac_mining'), pval('au_ecm_pac_mining')/nat_ec_m);
fprintf(fid, '  au_ib_m_pac_L1    native %+.10f   ported %+.10f\n', nat_L1_m, pval('au_ib_m_pac_L1'));
fprintf(fid, '  au_ib_m_pcom_sr   native %+.10f   ported %+.10f\n', nat_pc_m, pval('au_ib_m_pcom_sr'));
anchor_test(fid, 'au_ecm_pac_mining', nat_ec_m, nat_T_m(strcmp(nat_N_m, 'au_ecm_pac_mining')), pval('au_ecm_pac_mining'), length(rangePAC), sprintf('%s..%s', char(rangePAC(1)), char(rangePAC(end))), 'NLS native fit');   % ROW DB2.2
anchor_test(fid, 'au_ib_m_pac_L1', nat_L1_m, nat_T_m(strcmp(nat_N_m, 'au_ib_m_pac_L1')), pval('au_ib_m_pac_L1'), length(rangePAC), sprintf('%s..%s', char(rangePAC(1)), char(rangePAC(end))), 'NLS native fit');   % ROW DB2.2
anchor_test(fid, 'au_ib_m_pcom_sr', nat_pc_m, nat_T_m(strcmp(nat_N_m, 'au_ib_m_pcom_sr')), pval('au_ib_m_pcom_sr'), length(rangePAC), sprintf('%s..%s', char(rangePAC(1)), char(rangePAC(end))), 'NLS native fit');   % ROW DB2.2
fprintf(fid, 'NOT PORTED, S-3: b_cn_pcom %+.4f on the China gap (no series). rho_ibm_aux %+.4f is DEAD in\n', pprod('b_cn_pcom'), pprod('rho_ibm_aux'));
fprintf(fid, '  BOTH files and is deliberately NOT written -- it would re-destroy the -b0 slot (M2).\n');
fprintf(fid, 'M2 TARGET-LAW PORT: var_ib_m as an EQUATION (aux_business_inv_m.mod:189). The companion goes\n');
fprintf(fid, '  1 state -> 4 (AU_PCOM_GAP/BAR/AU_DPCOM). au_rho_pcomgap = 1-lambda_pcom = %+.4f PORTED;\n', pval('au_rho_pcomgap'));
fprintf(fid, '  au_ib_m_o_drift RETIRED with the RW law that cancelled the -b0 slot.\n');
fprintf(fid, 'HISTORY CONVENTION: AU_PCOM_BAR = AU_PCOM_L on the panel (gap zero, launch gap zero); the capacity\n');
fprintf(fid, 'chain AU_DLN_KM/AU_QNM_CYC is built in data/build_dbase.m from AU_IB_M with a zero start.\n\n');
fprintf(fid, 'estimated:\n');
for nm = {'au_mining_tar_const'}
    fprintf(fid, '  %-24s = %+.10f\n', nm{1}, pval(nm{1}));
end
fprintf(fid, '\nported (READ from the compiled model):\n');
fprintf(fid, '  %-24s = %+.10f   (production s_rent_m -- resource-rent share of mining GOS to the\n', ...
        'au_s_rent_m', pval('au_s_rent_m'));
fprintf(fid, '                              FIXED factor; au_pac.mod:1543)\n');
fprintf(fid, '  %-24s = %+.10f   (production theta_ibm_cf -- target loading on the quasi-rent cash\n', ...
        'au_ibm_cf_load', pval('au_ibm_cf_load'));
fprintf(fid, '                              flow; au_pac.mod:1544. NO /100: production divides cf_ibm_gap\n');
fprintf(fid, '                              by 100 because pcom_level is PERCENT; AU_PCOM_L is a plain log)\n');
fprintf(fid, '  M6 STAGE 7 STEP L1: these two UNFOLD theta_ibm, which production does not have.\n');
fprintf(fid, '  au_ibm_cf_load*(1-au_s_rent_m) = %+.10f == theta_ibm, asserted BIT-EXACT (==, not a\n', ...
        pval('au_ibm_cf_load')*(1 - pval('au_s_rent_m')));
fprintf(fid, '  tolerance). theta_ibm STAYS as the BELIEF law''s coefficient -- a different equation.\n');
fprintf(fid, '\nimposed (disclosed):\n');
fprintf(fid, '  %-24s = %+.10f   (= theta_ibm_cf*(1-s_rent_m)/100 * 100, production 1.9898/0.5)\n', ...
        'theta_ibm', pval('theta_ibm'));
fprintf(fid, '  %-24s = %+.10f\n', 'au_beta_discount_mining', pval('au_beta_discount_mining'));
fprintf(fid, '  %-24s = %+.10f   (unit elasticity on AU_ELS_L — production writes ln_Leff_cyc into\n', ...
        'au_ibm_leff', pval('au_ibm_leff'));
fprintf(fid, '                              ib_m_hat at EXACTLY 1, au_pac.mod:2389; §1.-77. It reached the joint\n');
fprintf(fid, '                              model with no tag until Check V (§1.-102) — a SILENT PORT for 12 sessions)\n');
fprintf(fid, '  au_pcom_drift REMOVED — AU_PCOM_L is a DRIFTLESS RW (§1.-82, production''s\n');
fprintf(fid, '  pcom_bar form, au_pac.mod:2374). The dyn_ols estimate +0.010012/q was on the\n');
fprintf(fid, '  NOMINAL A$ series [superseded: SIGNIFICANT]; on the real US$ series the drift is +0.00333/q, t 0.59\n');
fprintf(fid, '  (RDP review E6, comment 221a, register 1.-1236). A THEORY TARGET either way (a relative price cannot grow\n');
fprintf(fid, '  without bound on a BGP; the history rides res_AU_PCOM as permanent shocks to\n');
fprintf(fid, '  a driftless trend). Full argument beside the equation in mining.mod. It was\n');
fprintf(fid, '  100%% of the mining target''s +0.9961%%/q projection drift (§1.-81).\n');
fprintf(fid, '\n(the old "comparators vs production" table is the NATIVE FIT section above since P63)\n');
fprintf(fid, '\nOUTSIDE the target, disclosed: ln_Leff_cyc (production''s third driver). No supply\n');
fprintf(fid, 'block exists in AUSPAC, so the mining EC pins the commodity trend alone.\n');
fprintf(fid, 'NOT declared: any kind-ll gap component. Production''s sigma_ibm = 0, so mining''s\n');
fprintf(fid, 'target carries no stationary content and a component would be zero-loaded (Check J).\n');
fprintf(fid, '\nminted PAC expectation parameters:\n');
for i = 1:numel(M_.param_names)
    nm = M_.param_names{i};
    if startsWith(nm, 'h_pac_mining') || contains(nm, 'growth_neutrality')
        fprintf(fid, '  %-52s = %+.16f\n', nm, M_.params(i));
    end
end
incp = fullfile('mining','model','pac-expectations','pac_mining-expression.inc');
if isfile(incp)
    fprintf(fid, '\nunrolled PAC expectation:\n%s\n', fileread(incp));
else
    fprintf(fid, '\nunrolled PAC expectation: .inc ABSENT (pac.print ok = %s)\n', string(pacprint_ok));
end
fprintf(fid, '\n§1.-77 — THE §1.-72 NAMED DEBT IS PAID. That entry disclosed ln_Leff_cyc as\n');
fprintf(fid, 'OUTSIDE the target because AUSPAC had no supply block, so "AUSPAC''s mining EC\n');
fprintf(fid, 'pins the commodity trend alone". The target now carries AU_ELS_L — AUSPAC''s\n');
fprintf(fid, 'effective trend labour supply — at coefficient au_ibm_leff = %.4f, IMPOSED,\n', pval('au_ibm_leff'));
fprintf(fid, 'because production writes ln_Leff_cyc into ib_m_hat with coefficient EXACTLY 1\n');
fprintf(fid, '(au_pac.mod:2389): desired mining capital scales one-for-one with the effective\n');
fprintf(fid, 'labour-supply input, so capital DEEPENS with population, the NAIRU, participation\n');
fprintf(fid, 'and hours. This is one of three legs of AUSPAC''s first SUPPLY -> DEMAND channel.\n');
fprintf(fid, '\n=== M6 STAGE 7 STEP J: cn_gap (au_pac.mod:3088) ===\n');
for k = 1:size(j8map,1)
    fprintf(fid, '  %-14s = %+.16g   <- production %s\n', j8map{k,2}, pval(j8map{k,2}), j8map{k,1});
end
fprintf(fid, '⛔⛔ A `DATA blocker` THAT WAS NOT ONE. coverage_map_pin.txt held dln_pcom at PARTIAL\n');
fprintf(fid, '   because "production''s b_cn_pcom China-IP leg is absent (no cn_gap series) — a DATA\n');
fprintf(fid, '   blocker". Production''s own equation refutes it: cn_gap = rho_cn*cn_gap(-1) + eps_cn,\n');
fprintf(fid, '   SS = 0, EXACTLY TWO drivers (its lag and eps_cn), NO DATA. The AU_H_STAR_GAP /\n');
fprintf(fid, '   AU_USTP_GAP / AU_LFP_STAR_GAP idiom -- a channel only a shock can open.\n');
fprintf(fid, '   ⇒ dln_pcom moves PARTIAL -> PORT, and cn_gap is a new PORT row: TWO for one edit.\n');
fprintf(fid, '⭐ A LIVE CHANNEL AT b_cn_pcom = 1.0014 (China IP -> commodity prices -> mining, ToT,\n');
fprintf(fid, '   exports), and STILL zero predicted IRF movement: AU_CN_GAP is identically zero on\n');
fprintf(fid, '   history and eps_cn is not one of the ten certified shocks. Both halves are the point.\n');
fprintf(fid, '⛔ THE /100 ON THE US LEG IS NOT A 100x SEAM and the check is recorded in mining.mod:\n');
fprintf(fid, '   AU_DPCOM is diff(AU_PCOM_L), a PLAIN LOG DIFFERENCE (FRACTION), where production''s\n');
fprintf(fid, '   dln_pcom is %%/q. b_us*(100*yhat_us)/100 = b_us*(AU_YHAT_US/100), exactly the line.\n');
fprintf(fid, '⭑ J3 asserts AU_CN_GAP is NOT an esat_mining eqtags member. mining.mod has ONE AU_DPCOM\n');
fprintf(fid, '   serving as BOTH the live law and a companion member, so the mint is only safe\n');
fprintf(fid, '   because a NON-MEMBER regressor contributes nothing to the companion matrix.\n');

fprintf(fid, '\n=== M6 STAGE 8 DEEP PUSH, TRANCHE B1: THREE FOREIGN PRICE LEVELS ===\n');
fprintf(fid, '  au_pac.mod:2651 p_oil_usd_level  -> AU_P_OIL_USD_L    PERCENT, x100 bridge visible\n');
fprintf(fid, '  au_pac.mod:2657 p_fuel_usd_level -> AU_P_FUEL_USD_L   PERCENT\n');
fprintf(fid, '  au_pac.mod:2620 pcm_f_level      -> AU_PCM_F_L        PERCENT\n');
fprintf(fid, '  ONE PARAMETER PER LINE (rule 17), each READ from model_object.json, never typed:\n');
fprintf(fid, '  %-24s = %+.16g   <- production beta_fp\n',        'au_beta_fp',       pval('au_beta_fp'));
fprintf(fid, '  %-24s = %+.16g   <- production beta_pcmf_us\n',   'au_beta_pcmf_us',  pval('au_beta_pcmf_us'));
fprintf(fid, '  %-24s = %+.16g   <- production beta_pcmf_com\n',  'au_beta_pcmf_com', pval('au_beta_pcmf_com'));
fprintf(fid, '  %-24s = %+.16g   <- production pi_ss_us\n',       'au_piss_us',       pval('au_piss_us'));
fprintf(fid, '  eps_tot_perm NEEDED NO CARRIER: AU_PCOM_BAR is production''s pcom_bar, a driftless\n');
fprintf(fid, '  RW, so (AU_PCOM_BAR - AU_PCOM_BAR(-1)) IS eps_tot_perm identically at every date.\n');
fprintf(fid, '  CONTROL B1-C1 (AU_PCOM_BAR still a driftless RW -- the identity debt guard): PASS\n');
fprintf(fid, '  CONTROL B1-C2 (all three UNWIRED within mining.mod, structural, code lines only) [superseded] NL7-F2 2026-09-27: cross-block readers now exist in prices.mod : PASS\n');
fprintf(fid, '  CONTROL B1-C3 (all three accumulate: finite and non-constant)               : PASS\n');
fprintf(fid, '  CONTROL B1-C4 (AU_PIBAR_US still CONSTANT on history, so the US leg is 0)  : PASS\n');
fprintf(fid, '  ⚠ TWO HISTORY CONVENTIONS DISCLOSED, not discovered later: AU_PIBAR_US is a\n');
fprintf(fid, '  constant on history (financial.m:162), so AU_PCM_F_L moves through its\n');
fprintf(fid, '  COMMODITY leg alone; and AU_PCOM_BAR = AU_PCOM_L on history\n');
fprintf(fid, '  (build_dbase.m:868), so the oil level''s two legs COINCIDE on history and\n');
fprintf(fid, '  separate only in simulation, where res_AU_PCOM_BAR is its own shock.\n');
fprintf(fid, '  PRODUCTION OWN /100 ON THE US-INFLATION LEG IS REPRODUCED VERBATIM. It makes that\n');
fprintf(fid, '  leg 100x smaller than the neighbouring commodity leg scale. archive/ is READ-ONLY;\n');
fprintf(fid, '  recorded so the question stays visible rather than silently fixed.\n');

cherrypick('mining', fullfile('..', 'simulation', 'estimation', 'mining'), ...
    {'AU_MINING_PAC', 'AU_MINING_TARGET', 'AU_CF_IBM_GAP', 'AU_KM_L', 'AU_KM_TGAP', 'AU_YHAT_US', 'AU_PCOM_L', 'AU_PCOM_BAR', 'AU_DPCOM', 'AU_CN_GAP', 'AU_PCOM_GAP_LIVE', 'AU_DLN_KM', 'AU_DLN_KM_L1', 'AU_DLN_KM_L2', 'AU_DLN_KM_L3', 'AU_DLN_KM_L4', 'AU_DLN_KM_L5', 'AU_DLN_KM_L6', 'AU_DLN_KM_L7', 'AU_DLN_KM_L8', 'AU_DLN_KM_L9', 'AU_DLN_KM_L10', 'AU_DLN_KM_L11', 'AU_DLN_KM_L12', 'AU_DLN_KM_L13', 'AU_DLN_KM_L14', 'AU_DLN_KM_L15', 'AU_QNM_CYC', ...
     ... % M6 STAGE 8 DEEP PUSH, TRANCHE B1 -- rule 15 / trap 22: the name goes in THIS list
     ... % in the SAME EDIT as the equation, or the port reaches the joint model as a varexo
     ... % with every guard passing.
     'AU_P_OIL_USD_L', 'AU_P_FUEL_USD_L', 'AU_PCM_F_L'}, false);

% ================= BGP1 (2026-08-31, PREREG_BGP_COHERENCE.md; production F1b) =================
% The h expectation's own-target slot must be fed the COMMODITY COMPONENT of the target --
% production's own REGIME=0 form, au_pac.mod:2396: the -b0 loading multiplies
% theta_ibm_cf*(1-s_rent_m)*pcom_level(-1)/100, "what the companion actually forecasts, NOT
% the full ib_m_hat". Its F1b comment names the failure the un-patched joint had: "Feeding it
% the FULL target would cancel the EC completely and so ZERO the long-run effect of every
% target driver the companion does not carry -- above all ln_Leff_cyc." The cherrypick's Zimic
% rename (AU_IB_M_tmp->AU_IB_M_O) collapses belief-law and live-law into one symbol, so the
% UNPATCHED unfolding fed the h literal the full trending target: measured, the host then has
% NO balanced growth path and projection capex is EXACTLY FLAT (bgp_split_probe 2026-08-31,
% register 1.-223(2)). The patch rewrites the generated .inc AFTER cherrypick, guarded both
% sides; theta_ibm deliberately does not reach the joint (S7L1), so the joint-available bridge
% au_ibm_cf_load*(1-au_s_rent_m) = theta_ibm is used and ASSERTED numerically first.
assert(abs(pval('au_ibm_cf_load')*(1 - pval('au_s_rent_m')) - pval('theta_ibm')) < 1e-12, ...
    'mining BGP1 patch: the joint-side bridge cf_load*(1-s_rent) no longer equals theta_ibm');
% ⭐ ROW AU2.G2 (2026-11-15, audit 2: research/model_build/programmes/close_out_2026-11-13/evidence/audit2/FINDINGS.md): pac_mining's growth-neutrality term reads diff(AU_ELS_L(-1)) (mining.mod), the trend part of the target, NOT the whole target. That is the target's trend part ONLY because
% the target carries AU_ELS_L at au_ibm_leff = 1 (its other term, au_ibm_cf_load*AU_CF_IBM_GAP, is the commodity component the companion forecasts). Any other au_ibm_leff makes the term the wrong fraction of the drift.
assert(pval('au_ibm_leff') == 1, 'mining ROW AU2.G2: au_ibm_leff = %g, want exactly 1 -- the growth-neutrality term diff(AU_ELS_L(-1)) stands for the target trend part only at unit loading', pval('au_ibm_leff'));
incf = fullfile('..', 'simulation', 'estimation', 'mining', 'model.inc');
inctxt = fileread(incf);
oldterm = 'h_pac_mining_var_AU_IB_M_O_lag_1*AU_IB_M_O(-1)';
newterm = 'h_pac_mining_var_AU_IB_M_O_lag_1*(au_ibm_cf_load*(1-au_s_rent_m)*(AU_PCOM_L(-1)+(AU_S_GAP(-1)+AU_S_BAR(-1))/100+au_theta_feer*AU_FEER_L(-1)))';   % R369: the A$ component (TOTAL real rate) net of the exogenous wedge
% ⭐ ROW MF (2026-11-10, the principal on FINDINGS.md 'Mining follow-up'): ... and NET OF AU_S_BAR's FEER PART (+au_theta_feer*AU_FEER_L, i.e.
% -(-100*au_theta_feer*AU_FEER_L)/100). The companion (line 150) carries AU_S_BAR's commodity part only; the FEER part (R429) is a target driver
% it does not carry, so feeding it here at h = -ecm cancelled the EC and zeroed its long-run effect on R0 mining (this block's BGP1 failure,
% measured: home-only supply R0 +1.00 vs target +1.59). It now reaches mining through the EC, as AU_ELS_L and AU_XUSD_W do.
assert(count(inctxt, oldterm) == 1, ...
    'mining BGP1 patch: expected exactly ONE pre-image in model.inc, found %d', count(inctxt, oldterm));
inctxt = strrep(inctxt, oldterm, newterm);
assert(count(inctxt, newterm) == 1 && count(inctxt, oldterm) == 0, ...
    'mining BGP1 patch: post-image check failed');
fh = fopen(incf, 'w'); fwrite(fh, inctxt); fclose(fh);

fprintf(fid, '\nBGP1 F1b PATCH (2026-08-31): the h own-target slot in the cherrypicked\n');
fprintf(fid, '  pac_expectation now multiplies the COMMODITY COMPONENT of the target,\n');
fprintf(fid, '  au_ibm_cf_load*(1-au_s_rent_m)*AU_PCOM_L(-1) = %.4f*AU_PCOM_L(-1),\n', ...
    pval('au_ibm_cf_load')*(1 - pval('au_s_rent_m')));
fprintf(fid, '  production''s own REGIME=0 form (au_pac.mod:2396, the F1b comment). Unpatched,\n');
fprintf(fid, '  the joint fed the FULL trending target into the -b0 slot and the host had no\n');
fprintf(fid, '  balanced growth path (projection capex exactly flat). Guarded: pre-image\n');
fprintf(fid, '  count==1, post-image count==1, bridge identity < 1e-12.\n');
fprintf(fid, '  ROW MF (2026-11-10): the slot reads AU_S_BAR NET OF its FEER part (+au_theta_feer*AU_FEER_L(-1)),\n');
fprintf(fid, '  the A$ conversion the companion forecasts; FEER_L reaches mining through the EC.\n');
fprintf(fid, '  ROW AU2.G2 (2026-11-15): the growth-neutrality term is %.7f*diff(AU_ELS_L(-1)), the trend part of the target, not the whole target (au_ibm_leff = %g, asserted 1).\n', pval('pac_mining_pac_growth_neutrality_correction'), pval('au_ibm_leff'));

fprintf(fid, '\nMINING BLOCK: PORTED\n');
fclose(fid);

dbase.save(fullfile('..', 'data', 'dbase_updated'), 'mat');
fprintf('mining block: estimated, cherrypicked\n');
type('mining_block_report.txt');
