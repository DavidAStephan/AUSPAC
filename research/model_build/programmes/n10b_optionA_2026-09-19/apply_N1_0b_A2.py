#!/usr/bin/env python3
"""ROW N1.0b OPTION (A), COMPLETE — PRINCIPAL RULING R69 (register §1.-464) implemented in the
shape §1.-465 measured, and approved by the principal 2026-09-19 (*"implement what you recommend"*).

⭐ SUPERSEDES `apply_N1_0b_A.py`, which it contains. Apply ONE of the two, never both.

## The design, in one paragraph
`au_g_c/g/ib/ih/m/x/y` were doing TWO jobs. They are the PROJECTION's de-drift rate — where R69 is
right that they must be the auspac's own forward BGP — and they are the de-drift that BUILT the auspac's
HISTORY gap objects, where production's 0.75 is right and is what makes those objects mean-zero
(measured §1.-465: `AU_YHAT_NM` mean −0.000986, `AU_YHAT_DOM` −0.000453, `AU_Y_GAP` +0.000098).
⇒ **The nine identity de-drifts move to the varexo `AU_G_QNM`** — production's rate on HISTORY, the
auspac's BGP on the PROJECTION — exactly the S1/S2/S10 idiom `supply.mod:262` names when it says *"one
constant cannot serve a 0.75-history and a ~0.556 projection"*. **`au_g_*` keep R69's derived rate**
for everything else: the estimated PAC/ECM host anchors (all of which carry a `res_*`), the relative
pairings, and the identities whose history the block builders rebuild from `pval` and which therefore
follow the parameter automatically.

⭐ No new series and no new projection machinery: `AU_G_QNM` is already declared in `supply.mod`
(S10) and `fiscal.mod` (T4), already built by `build_dbase.m`, and already extended at `g_y*` by
`auspac_baseline`'s `qnm_dedrift_mode`. Only `exports.mod` gains the declaration.

## The nine, and why each is in the list
They are exactly the rows Dynare's launch consistency check named when `au_g_*` alone moved, plus
`WALL 12`'s — i.e. exactly the residual-free identities whose HISTORY is built in `build_dbase.m`
from production's constants, plus the two whose history `fiscal.m` builds from `ero`:

    supply.mod   AU_K_DW_G   AU_YHAT_DOM   AU_HD_GAP
    exports.mod  AU_XDD
    fiscal.mod   AU_K_G_G    AU_K_G_L      AU_QN_G_L    AU_W_G_GAP   AU_W_G_RES

⛔ Their histories then need NO change: `build_dbase.m` already de-drifts them at production's
constants, which IS `AU_G_QNM`'s history (the one-rate premise `supply.m` asserts). The one
exception is `fiscal.m`'s `ero`, which built `AU_W_G_GAP`/`AU_W_G_RES` and must read the series too.

## Two defects found on the way, both fixed here
1. **`gder`'s trend window.** `auspac_baseline.m:107-110` re-binds `dbase`, calibrates residuals from
   `firstinv+2` and merges, so `dbase_full` starts **1996Q4** and every trend drift was derived
   there — not on the 1994Q1 slice `auspac_bgp_rate` reproduces. `AU_LSUP_L` drift 0.381016 vs
   0.377618 ⇒ auspac BGP **0.556016 vs 0.552618**. A trend's drift must not depend on when the
   residuals begin, so the TRENDS now derive from `dbase_trend` — the trends' own history — and
   `auspac_bgp_rate` matches the projection BY CONSTRUCTION, which is what R69's "derive, never type"
   actually requires.
2. **`fiscal.m`'s `ero` ordering.** `ero` is computed at `:121`, but `au_g_y` is not ported until
   `b1map` at `:438`. It has therefore always used `fiscal.mod`'s literal 0.75 — masked while the
   ported value was also 0.75. Now it reads the `AU_G_QNM` series, which is what its equations read.

    python3 research/model_build/programmes/n10b_optionA_2026-09-19/apply_N1_0b_A2.py --root . [--revert]

Every anchor is asserted to match EXACTLY ONCE; the script writes nothing unless all of them do, and
--revert round-trips byte-exactly.
"""
import argparse, sys, pathlib

EDITS = [

# ======================================================================================
# PART A — auspac_baseline: derive the TREND drifts from the trends' own history.
# ======================================================================================
 ('auspac/parity/auspac_baseline.m',
  """global M_ options_

root = fileparts(pwd);                                    % auspac/""",
  """global M_ options_

root = fileparts(pwd);                                    % auspac/

% ⭐ ROW N1.0b / R69 (register §1.-465): `blocks/` ON THE PATH, ONCE, HERE — NOT AT THE CALL SITES.
% The R69 guard below calls `auspac_bgp_rate`, which lives in auspac/blocks/. Only `run_pilot` adds
% that folder; every other launcher of this function (run_lr_probe, pf_exhibit_setup, monetary_irf,
% the gates) lists the folders IT needs, so the guard aborted with "Undefined function
% 'auspac_bgp_rate'" the first time the probe ran. ⛔ Fixing that by adding a line to each launcher is
% the move CLAUDE.md names as wrong — it multiplies the call sites and the next launcher forgets.
% Self-locating from THIS file, so it survives a move and fixes every caller at once.
if isempty(which('auspac_bgp_rate'))
    addpath(fullfile(fileparts(fileparts(mfilename('fullpath'))), 'blocks'));
end
assert(~isempty(which('auspac_bgp_rate')), ...
       'auspac_baseline: auspac_bgp_rate is not on the path and auspac/blocks/ does not supply it');"""),
 ('auspac/parity/auspac_baseline.m',
  """dbase = dbase(dates('1994Q1'):dbase.dates(end));

mv   = intersect(dbase.name, [M_.endo_names; M_.exo_names]);""",
  """dbase = dbase(dates('1994Q1'):dbase.dates(end));

% ⭐⭐⭐ ROW N1.0b / R69 (register §1.-465): THE TREND DRIFTS ARE DERIVED FROM **THIS** DBASE, NOT
% FROM `dbase_full`. Measured 2026-09-19: `:107` below re-binds `dbase` to the inversion window and
% `:110` merges the residuals, which start at `firstinv+2`, so `dbase_full` begins 1996Q4 — and the
% projection was deriving every trend drift THERE. `AU_LSUP_L` reads 0.377618 %/q on this slice and
% 0.381016 on that one, so the auspac's BGP was 0.556016 while `auspac_bgp_rate` (the build-time source
% the block builders use) returned 0.552618. ⛔ A TREND'S DRIFT MUST NOT DEPEND ON WHEN THE
% RESIDUALS BEGIN. Deriving here makes build time and baseline time the same number by
% construction, which is what R69's "DERIVE, NEVER TYPE" actually requires — and the assert after
% the derivation loop below checks it rather than assuming it.
dbase_trend = dbase;

mv   = intersect(dbase.name, [M_.endo_names; M_.exo_names]);"""),

 ('auspac/parity/auspac_baseline.m',
  """        h = dbase_full{TRENDS{k}}.data;
        h = h(isfinite(h));""",
  """        % ⭐ ROW N1.0b / R69: THE TWO BGP TRENDS derive from `dbase_trend` — see the note beside its
        % assignment — and ONLY those two, deliberately. R69's correction is worth 0.0034 %%/q and is
        % about the BGP sum; it has no business re-basing the window any OTHER trend is derived on.
        % ⚠ THE HAZARD IS LATENT, NOT LIVE, AND THE DISTINCTION IS THE POINT. `AU_WDR_L` under
        % `wdr_window` 'half2'/'full' takes `h(floor(end/2):end)` of whatever `h` it is handed, so a
        % wider `h` SILENTLY REDEFINES WHAT "TRAILING HALF" MEANS — measured on this dbase, world
        % demand 0.818388 -> 1.012762 %%/q, a 24 %% rise. Those are RULED objects (§1.-83/-84) and
        % re-basing one is a separate decision with its own measurement owed. ⛔ It is NOT live
        % today: `wdrwin` DEFAULTS TO 'bgp' at :471, under which AU_WDR_L reads gder.AU_EFF_L +
        % gder.AU_LSUP_L and this exception changes nothing. (The prose at :443 still says the
        % default is 'half2'. It is STALE — the code says 'bgp'. I believed the comment over the
        % code for one diagnostic cycle; that is the trap this repo names as its dominant failure.)
        % ⚠ `AU_NSUP_L` ('bgp') and `AU_QM_TREND` ('bgp') need no exception — they READ gder.AU_LSUP_L
        % and gder.AU_EFF_L, so they follow the corrected rates automatically.
        if any(strcmp(TRENDS{k}, {'AU_EFF_L', 'AU_LSUP_L'}))
            h = dbase_trend{TRENDS{k}}.data;
        else
            h = dbase_full{TRENDS{k}}.data;
        end
        h = h(isfinite(h));"""),

 ('auspac/parity/auspac_baseline.m',
  """        gder.(TRENDS{k}) = g;
        X0(:, j) = Xterm(last).data(j) + g * (1:T)';
    end
    if strcmp(wdrded, 'bgp')""",
  """        gder.(TRENDS{k}) = g;
        X0(:, j) = Xterm(last).data(j) + g * (1:T)';
    end
    % ⭐⭐⭐ ROW N1.0b / R69 (register §1.-464/-465) — BUILD TIME AND BASELINE TIME CANNOT DIVERGE,
    % AND NOTHING USED TO CHECK IT. The compiled `au_g_*` are set by the block builders from
    % `auspac_bgp_rate`; the projection extends the trends from `gder` just above. Those are two
    % encodings of the SAME rate, they never met, and for seven weeks the constant sat at
    % production's 0.75 while the extrapolation ran at ~0.556. `AU_K_DW_G`'s fixed point is
    % `growth(AU_IH) - de-drift`, so the disagreement parked it at -0.0019 and that CONSTANT entered
    % the accumulating `AU_Q_NM_DEM_L` every quarter — a linear drift by construction, and the whole
    % of the baseline's non-closure (ROW_N1.5.md / N1.6).
    % ⚠ It reads the dbase THIS function derived from, so the two cannot differ by sample. The
    % `terminal` regime has no `auspac_bgp_rate` counterpart and is skipped rather than approximated.
    if any(strcmp(effreg, {'rba', 'full'}))
        if strcmp(effreg, 'rba'), r69reg = 'rba'; else, r69reg = 'derived'; end
        r69proj = 100 * (gder.AU_EFF_L + gder.AU_LSUP_L);
        r69rate = auspac_bgp_rate(dbase_trend, r69reg);
        assert(abs(r69rate - r69proj) < 1e-12, ...
               ['auspac_baseline (ROW N1.0b / R69): auspac_bgp_rate returns %.9f %%/q but this ' ...
                'projection extends the trends at %.9f %%/q. They must be the same routine''s ' ...
                'answer — auspac_bgp_rate exists to reproduce THIS recipe exactly.'], r69rate, r69proj);
        r69par = M_.params(strcmp(M_.param_names, 'au_g_y'));
        assert(abs(r69par - r69proj) < 1e-10, ...
               ['auspac_baseline (ROW N1.0b / R69): the COMPILED au_g_y is %.9f %%/q but this ' ...
                'projection extends the trends at %.9f %%/q. THAT DISAGREEMENT IS THE DEFECT R69 ' ...
                'RULES OUT. The constants are set at BUILD time by the block builders, so re-run ' ...
                'the pilot rather than patching M_.params here: a runtime mutation is wiped by ' ...
                'the next dynare() call.'], r69par, r69proj);
    end
    if strcmp(wdrded, 'bgp')"""),

# ======================================================================================
# PART B — auspac_bgp_rate: the shared name set, and a slice that survives a shorter dbase.
# ======================================================================================
 ('auspac/blocks/auspac_bgp_rate.m',
  """% It REPRODUCES `auspac_baseline`'s recipe exactly (auspac_baseline.m:563-572, :100):""",
  """% ⭐ ROW N1.0b (register §1.-465): "reproduces exactly" WAS FALSE UNTIL 2026-09-19 and is true
% now. `auspac_baseline` derived its trend drifts from `dbase_full`, which begins where the calibrated
% residuals begin (1996Q4), not on this 1994Q1 slice — `AU_LSUP_L` 0.381016 there against 0.377618
% here, so the projection ran at 0.556016 while this function returned 0.552618. `auspac_baseline` now
% derives from `dbase_trend` (the trends' own history) and ASSERTS the two agree after its
% derivation loop, so the claim below is checked on every baseline rather than believed.
%
% It REPRODUCES `auspac_baseline`'s recipe exactly (auspac_baseline.m:563-572, :100):"""),

 ('auspac/blocks/auspac_bgp_rate.m',
  """% auspac_baseline.m:100 truncates before deriving; match it or the rates differ by sample.
d = dbase_in(dates('1994Q1'):dbase_in.dates(end));""",
  """% auspac_baseline.m:100 truncates before deriving; match it or the rates differ by sample.
% ⚠ CLAMPED: a caller may hand in a dbase that already starts later (auspac_baseline passes its own),
% and an unclamped range errors with "Subsample cannot start before ..." instead of deriving.
d = dbase_in(max(dates('1994Q1'), dbase_in.dates(1)):dbase_in.dates(end));"""),

 ('auspac/blocks/auspac_bgp_rate.m',
  """det = struct();
det.g_LSUP = drift('AU_LSUP_L');""",
  """det = struct();
% ⭐ R69's SCOPE, IN ONE PLACE. The PRODUCTION-side parameter names whose auspac counterparts
% (au_<name>) take this derived rate instead of production's value. The twelve seam sites that
% assign them read THIS list rather than each keeping a copy, so the set cannot drift between them —
% which is how `fiscal` came to assign `au_g_ih` from a site a 7-site map had missed.
% ⛔ NOT here, and each for its own reason: `g_pop` (a different object, from supply_calib), `g_km`
% (mining/wages' own BGP2 rate), `g_world`/`g_qnm`/`g_iad` (retired to varexos, S1/S2/S10).
det.names  = {'g_y', 'g_c', 'g_ib', 'g_ih', 'g_g', 'g_x', 'g_m'};
det.g_LSUP = drift('AU_LSUP_L');"""),

# ======================================================================================
# PART C — the twelve assigning sites take the auspac's derived BGP (R69 proper).
# ======================================================================================
 ('auspac/blocks/business_inv.m',
  """set_param_value('au_g_ib', pprod('g_ib'));
assert(abs(pval('au_g_ib') - pprod('g_ib')) < 1e-12, ...
    'business_inv STEP L1: au_g_ib did not land production''s g_ib.');""",
  """% ⭐ ROW N1.0b / PRINCIPAL RULING R69 (register §1.-464): au_g_ib is the AUSPAC's own balanced-growth
% rate, not production's g_ib. Production's g_y = g_prod + g_pop = 0.75 is a DIFFERENT economy's
% number; the auspac projects on the RBA's long-run productivity assumption plus its own derived
% labour supply. AU_IB_STAR_L's history below is rebuilt FROM this parameter, so the .mod law and
% the history stay paired whichever value it takes. DERIVED, NEVER TYPED.
g_bgp_n10b = auspac_bgp_rate();
set_param_value('au_g_ib', g_bgp_n10b);
assert(abs(pval('au_g_ib') - g_bgp_n10b) < 1e-12, ...
    'business_inv STEP L1: au_g_ib did not land the auspac''s derived BGP rate (ROW N1.0b / R69).');"""),

 ('auspac/blocks/exports.m',
  """port_x = struct( ...
    'au_ecm_pac_x', pprod('b0_x'), ...""",
  """% ⭐ ROW N1.0b / R69 (register §1.-464): the five growth constants below take the AUSPAC's own
% derived BGP rate, not production's g_*. Everything else in port_x stays production's and the
% port_ok control below is unchanged in meaning — it still checks each field landed its source.
% ⛔ AU_XDD's de-drift is NOT one of them: it moved to the varexo AU_G_QNM (register §1.-465),
% because its history is built at production's rate in build_dbase.m and must stay there.
g_bgp_n10b = auspac_bgp_rate();
port_x = struct( ...
    'au_ecm_pac_x', pprod('b0_x'), ..."""),
 ('auspac/blocks/exports.m',
  """    'au_g_x',       pprod('g_x'), ...""",
  """    'au_g_x',       g_bgp_n10b, ...        % ROW N1.0b / R69: the auspac's own BGP, not production's g_x"""),
 ('auspac/blocks/exports.m',
  """    'au_g_c',       pprod('g_c'), ...
    'au_g_ib',      pprod('g_ib'), ...
    'au_g_ih',      pprod('g_ih'), ...
    'au_g_g',       pprod('g_g'), ...""",
  """    'au_g_c',       g_bgp_n10b, ...        % ROW N1.0b / R69 (these four too)
    'au_g_ib',      g_bgp_n10b, ...
    'au_g_ih',      g_bgp_n10b, ...
    'au_g_g',       g_bgp_n10b, ..."""),

 ('auspac/blocks/imports.m',
  """port_m = struct( ...
    'au_ecm_pac_m', pprod('b0_m_ne'), ...""",
  """% ⭐ ROW N1.0b / R69 (register §1.-464): au_g_m takes the AUSPAC's own derived BGP rate. ⛔ The
% g_iad_val seam below is NOT touched — it re-derives Sum_i w_iad_i*g_i against the AU_G_IAD
% HISTORY, which is production's g_y/100 by the S2 paired-seam ruling and stays so.
g_bgp_n10b = auspac_bgp_rate();
port_m = struct( ...
    'au_ecm_pac_m', pprod('b0_m_ne'), ..."""),
 ('auspac/blocks/imports.m',
  """    'au_g_m',       pprod('g_m'), ...""",
  """    'au_g_m',       g_bgp_n10b, ...        % ROW N1.0b / R69: the auspac's own BGP, not production's g_m"""),

 ('auspac/blocks/fiscal.m',
  """pprod_e = @(nm) PJe.param(find(strcmp({PJe.param.name}, nm), 1)).value;""",
  """pprod_e = @(nm) PJe.param(find(strcmp({PJe.param.name}, nm), 1)).value;
% ⭐⭐ ROW N1.0b / PRINCIPAL RULING R69 (register §1.-464): the seven growth constants
% au_g_c/g/ib/ih/m/x/y are the AUSPAC's own balanced-growth rate, never production's g_*. This file
% assigns five of them from SIX different sites — e7map, f7map, b1map, d8map, port_g and f5names —
% four of which are bulk loops over cell arrays, which is why a 7-site map missed them and
% aggregate() refused the build with "More than one assigment for parameter au_g_ih". The name set
% lives in auspac_bgp_rate's `det.names`, so it cannot drift between the sites. DERIVED, NEVER TYPED.
[g_bgp_n10b, bgp_n10b] = auspac_bgp_rate();"""),
 ('auspac/blocks/fiscal.m',
  """for k = 1:size(e7map, 1)
    set_param_value(e7map{k,2}, pprod_e(e7map{k,1}));
    d = abs(pval(e7map{k,2}) - pprod_e(e7map{k,1}));""",
  """for k = 1:size(e7map, 1)
    % ROW N1.0b / R69: the growth constants take the auspac's derived BGP; every other name lands
    % production's value. The worst-diff assert below is UNCHANGED IN MEANING — it still checks
    % each parameter landed the source it was supposed to, which is what made this map a control.
    if ismember(e7map{k,1}, bgp_n10b.names), e7src = g_bgp_n10b; else, e7src = pprod_e(e7map{k,1}); end
    set_param_value(e7map{k,2}, e7src);
    d = abs(pval(e7map{k,2}) - e7src);"""),
 ('auspac/blocks/fiscal.m',
  """for k = 1:size(f7map, 1)
    set_param_value(f7map{k,2}, pprod_e(f7map{k,1}));
    d = abs(pval(f7map{k,2}) - pprod_e(f7map{k,1}));""",
  """for k = 1:size(f7map, 1)
    % ROW N1.0b / R69: g_ih -> au_g_ih takes the auspac's derived BGP; the rest stay production's.
    if ismember(f7map{k,1}, bgp_n10b.names), f7src = g_bgp_n10b; else, f7src = pprod_e(f7map{k,1}); end
    set_param_value(f7map{k,2}, f7src);
    d = abs(pval(f7map{k,2}) - f7src);"""),
 ('auspac/blocks/fiscal.m',
  """for k = 1:size(b1map, 1)
    set_param_value(b1map{k,2}, pprod_e(b1map{k,1}));
    d = abs(pval(b1map{k,2}) - pprod_e(b1map{k,1}));""",
  """for k = 1:size(b1map, 1)
    % ROW N1.0b / R69: g_y and g_g take the auspac's derived BGP; rho_nt stays production's.
    % ⭐ AU_POT_TREND's history below is rebuilt from pval('au_g_y'), so the .mod law and the
    % hand-built history stay paired at whatever value this lands (Check H's question).
    if ismember(b1map{k,1}, bgp_n10b.names), b1src = g_bgp_n10b; else, b1src = pprod_e(b1map{k,1}); end
    set_param_value(b1map{k,2}, b1src);
    d = abs(pval(b1map{k,2}) - b1src);"""),
 ('auspac/blocks/fiscal.m',
  """for k = 1:size(d8map, 1)
    set_param_value(d8map{k,2}, pprod_e(d8map{k,1}));
    d = abs(pval(d8map{k,2}) - pprod_e(d8map{k,1}));""",
  """for k = 1:size(d8map, 1)
    % ROW N1.0b / R69: g_y takes the auspac's derived BGP; the five others stay production's.
    if ismember(d8map{k,1}, bgp_n10b.names), d8src = g_bgp_n10b; else, d8src = pprod_e(d8map{k,1}); end
    set_param_value(d8map{k,2}, d8src);
    d = abs(pval(d8map{k,2}) - d8src);"""),
 ('auspac/blocks/fiscal.m',
  """port_g = struct('au_ecm_pac_g', pprod('b0_g'), 'au_g_pac_L1', pprod('rho_g'), 'au_g_g', pprod('g_g'));""",
  """% ROW N1.0b / R69: au_g_g is the auspac's own BGP; the two ECM speeds stay production's.
port_g = struct('au_ecm_pac_g', pprod('b0_g'), 'au_g_pac_L1', pprod('rho_g'), 'au_g_g', g_bgp_n10b);"""),
 ('auspac/blocks/fiscal.m',
  """for k = 1:numel(f5names)
    tw = ['au_' f5names{k}];
    set_param_value(tw, pprod(f5names{k}));
    d = abs(pval(tw) - pprod(f5names{k}));""",
  """for k = 1:numel(f5names)
    tw = ['au_' f5names{k}];
    % ROW N1.0b / R69: g_y takes the auspac's derived BGP; the ten others stay production's.
    if ismember(f5names{k}, bgp_n10b.names), f5src = g_bgp_n10b; else, f5src = pprod(f5names{k}); end
    set_param_value(tw, f5src);
    d = abs(pval(tw) - f5src);"""),

 ('auspac/blocks/supply.m',
  """m5worst = 0; m5worstname = '';
for k = 1:numel(m5names)
    tw = ['au_' m5names{k}];
    assignp(tw, pprod(m5names{k}));
    d = abs(pval(tw) - pprod(m5names{k}));""",
  """% ⭐⭐ ROW N1.0b / PRINCIPAL RULING R69 (register §1.-464): SEVEN of the fifty-one names below are
% the growth constants g_y/g_c/g_ib/g_ih/g_g/g_x/g_m, and they take the AUSPAC's own derived
% balanced-growth rate rather than production's 0.75. They sit inside this cell array rather than in
% a direct call, which is why the first wiring pass missed them and aggregate() refused the build.
% The name set is auspac_bgp_rate's own `det.names`, shared with the five other builders so it cannot
% drift. DERIVED, NEVER TYPED — typing the number re-creates the defect at the next window revision.
% ⛔ The AU_G_IAD and AU_G_QNM history seams below are NOT touched: those are varexos whose HISTORY
% is production's constant by the S2/S10 rulings, and they still read pprod. Nine identity de-drifts
% moved ONTO AU_G_QNM for exactly that reason (register §1.-465).
[g_bgp_n10b, bgp_n10b] = auspac_bgp_rate();
m5worst = 0; m5worstname = '';
for k = 1:numel(m5names)
    tw = ['au_' m5names{k}];
    if ismember(m5names{k}, bgp_n10b.names), m5src = g_bgp_n10b; else, m5src = pprod(m5names{k}); end
    assignp(tw, m5src);
    d = abs(pval(tw) - m5src);"""),
 ('auspac/blocks/supply.m',
  """for k = 1:size(l2map,1)
    set_param_value(l2map{k,2}, pprod(l2map{k,1}));
    d = abs(pval(l2map{k,2}) - pprod(l2map{k,1}));
    if d > l2worst, l2worst = d; l2worstname = l2map{k,2}; end
end
% ⭐ CONTROL L2-C2 -- the three coefficients are production's, READ not typed.""",
  """for k = 1:size(l2map,1)
    % ROW N1.0b / R69: g_y and g_ib take the auspac's derived BGP; delta_k stays production's.
    if ismember(l2map{k,1}, bgp_n10b.names), l2src = g_bgp_n10b; else, l2src = pprod(l2map{k,1}); end
    set_param_value(l2map{k,2}, l2src);
    d = abs(pval(l2map{k,2}) - l2src);
    if d > l2worst, l2worst = d; l2worstname = l2map{k,2}; end
end
% ⭐ CONTROL L2-C2 -- each of the three landed its OWN source, READ not typed: au_delta_k
% production's, au_g_y and au_g_ib the auspac's derived BGP (ROW N1.0b / R69)."""),

# ======================================================================================
# PART D — fiscal.m: the T4 history recursion AND `ero` read the series their equations read.
# ======================================================================================
 ('auspac/blocks/fiscal.m',
  """ero = exp(-(pval('au_g_y') + pval('au_pi_ss'))/100);
rws = pval('au_rho_wealth_smooth');
gg  = pval('au_g_g')/100; gc = pval('au_g_c')/100;
gib = pval('au_g_ib')/100; gih = pval('au_g_ih')/100;
% ---- T4 (PREREG_T4_FISCAL_DEDRIFT.md): the B_F/B_G/B_H equations now read the varexo
% AU_G_QNM in their flow de-drifts. ⛔ THE EQUATIONS AND THIS HISTORY RECURSION MUST AGREE:
% the recursion below keeps the constants (gg/gc/gib/gih), which is bit-identical to the
% series ONLY while the one-rate premise holds — seam-asserted here, not assumed (the
% supply.m pattern; a divergence means production split its rates and the port must stop).
gqh = dbase.AU_G_QNM.data;
gqh = gqh(isfinite(gqh));
assert(all(abs(gqh/100 - gg) < 1e-12) && abs(gc-gg) < 1e-15 && abs(gib-gg) < 1e-15 ...
       && abs(gih-gg) < 1e-15, ...
       'fiscal: dbase AU_G_QNM/100 does not equal the g_j constants — the T4 paired seam broke');
fprintf('fiscal: AU_G_QNM history = %.6f %%/q (= the g_j constants, seam-asserted; T4)\\n', gqh(1));""",
  """rws = pval('au_rho_wealth_smooth');
% ---- T4 (PREREG_T4_FISCAL_DEDRIFT.md): the B_F/B_G/B_H equations read the varexo AU_G_QNM in
% their flow de-drifts. ⛔ THE EQUATIONS AND THIS HISTORY RECURSION MUST AGREE.
% ⭐⭐ ROW N1.0b / R69 (register §1.-465) CHANGED HOW THAT IS SECURED. This recursion used to keep
% the au_g_* CONSTANTS and ASSERT they equalled the AU_G_QNM series — a seam that held only because
% both happened to carry production's 0.75, which its own comment said out loud. R69 retires that
% coincidence: au_g_* are now the auspac's OWN balanced-growth rate while AU_G_QNM's HISTORY stays
% production's g_qnm under the S10 paired-seam ruling, because ONE CONSTANT CANNOT SERVE A
% 0.75-HISTORY AND A ~0.556 PROJECTION (supply.mod:262, imports.mod:62). ⇒ the recursion now READS
% THE SERIES THE EQUATION READS, so the seam holds BY CONSTRUCTION at any value of au_g_*, and what
% is asserted is the thing that is actually assumed: that the AU_G_QNM history is a single rate.
gqh = dbase.AU_G_QNM.data;
gqh = gqh(isfinite(gqh));
assert(~isempty(gqh) && max(abs(gqh - gqh(1))) < 1e-12, ...
       ['fiscal: the AU_G_QNM history is not a single constant (spread %.3e) — the T4 flow ' ...
        'de-drift has no ONE rate to read and this recursion cannot be written in closed form'], ...
       max(abs(gqh - gqh(1))));
gg = gqh(1)/100; gc = gg; gib = gg; gih = gg;
% ⛔⛔ AND A SECOND DEFECT, FOUND 2026-09-19 AND FIXED HERE — `ero` READ AN UNPORTED PARAMETER.
% AU_W_G_GAP/AU_W_G_RES discount by exp(-(au_g_y + au_pi_ss)/100) and this recursion builds their
% HISTORY, so the two must use the same number. But `ero` sits ~300 lines ABOVE b1map, this file's
% first assignment of au_g_y, so it silently read fiscal.mod's LITERAL 0.75 — invisible for as long
% as the ported value was also 0.75, and exposed the moment R69 moved it. au_g_y is therefore
% ported HERE, at its first reader; b1map re-assigns the same value below and is idempotent.
% ⭐ WHY THIS PAIR STAYS ON THE CONSTANT while seven sibling identities moved to AU_G_QNM
% (register §1.-465): they never had the two-era problem. Their history is built HERE, from the
% parameter, so it follows au_g_y automatically — the AU_POT_TREND class, not the build_dbase one.
% ⛔ AND MOVING THEM WAS MEASURED TO BE WORSE: on AU_G_QNM the erosion factor CHANGES VALUE AT THE
% LAUNCH DATE (0.75 history -> the BGP on the projection) inside a FORWARD-LOOKING wealth
% accumulator, and the MCE terminal-condition seed stopped converging at T=200 (~50 min, 1979 PF
% solves, no cache written). cum_B_G is already this model's fragile object (§1.-462's x42/x242).
set_param_value('au_g_y', g_bgp_n10b);
ero = exp(-(pval('au_g_y') + pval('au_pi_ss'))/100);
fprintf('fiscal: AU_G_QNM history = %.6f %%/q (T4 flow de-drifts, READ from the series); ero on au_g_y = %.6f %%/q\\n', gqh(1), pval('au_g_y'));"""),

# ======================================================================================
# PART E — the nine identity de-drifts move to AU_G_QNM.
# ======================================================================================
 # --- supply.mod (AU_G_QNM already declared there, S10) --------------------------------
 ('auspac/blocks/supply.mod',
  """  [name='AU_K_DW_G']
  AU_K_DW_G = (1 - au_delta_h - au_g_y/100)*AU_K_DW_G(-1)
            + (au_delta_h + au_g_y/100)*(diff(log(AU_IH)) - au_g_ih/100);""",
  """  // ⭐⭐ ROW N1.0b / R69 (register §1.-465): the de-drift is the varexo AU_G_QNM, not au_g_*.
  // THIS EQUATION IS WHERE THE BASELINE'S NON-CLOSURE LIVED. Its AR coefficient and its loading
  // sum to 1, so its fixed point is `growth(AU_IH) - de-drift`, and a de-drift that disagrees with
  // what AU_IH actually grows at parks it off zero forever — that CONSTANT then enters the
  // accumulating AU_Q_NM_DEM_L every quarter, a linear drift by construction (N1.6, 94 % attributed).
  // ⛔ IT NEEDS BOTH ERAS AND A PARAMETER CANNOT GIVE THEM: build_dbase.m builds this history at
  // production's rate (0.75, what the data actually did) and the projection must de-drift at the
  // auspac's own BGP (~0.553, what the trends are extended at). AU_G_QNM carries exactly that split.
  [name='AU_K_DW_G']
  AU_K_DW_G = (1 - au_delta_h - AU_G_QNM/100)*AU_K_DW_G(-1)
            + (au_delta_h + AU_G_QNM/100)*(diff(log(AU_IH)) - AU_G_QNM/100);"""),
 ('auspac/blocks/supply.mod',
  """  [name='AU_YHAT_DOM']
  AU_YHAT_DOM = au_w_c*(AU_DLN_C - au_g_c/100)
              + au_w_ib*(diff(log(AU_IB)) - au_g_ib/100)
              + au_w_ih*(diff(log(AU_IH)) - au_g_ih/100)
              + (1 - au_w_nm_g)*au_w_gc*(diff(log(AU_G)) - au_g_g/100)
              + au_w_gi*(diff(log(AU_IG)) - au_g_g/100)
              + au_w_x*(diff(log(AU_X)) - au_g_x/100)
              - au_w_m*(diff(log(AU_M)) - au_g_m/100)""",
  """  // ⭐⭐ ROW N1.0b / R69 (register §1.-465): every de-drift here is the varexo AU_G_QNM, not the
  // au_g_* constants. This is a GAP object and its zero point is the de-drift: measured over
  // 1994Q1-2026Q1 its history mean is -0.000453 at production's 0.75 and would be +0.001293 at the
  // auspac's BGP — +0.175 pp of permanent bias in an object that is also a PAC regressor. The history
  // keeps production's rate (build_dbase.m:1139 builds it there) and the projection takes the BGP.
  [name='AU_YHAT_DOM']
  AU_YHAT_DOM = au_w_c*(AU_DLN_C - AU_G_QNM/100)
              + au_w_ib*(diff(log(AU_IB)) - AU_G_QNM/100)
              + au_w_ih*(diff(log(AU_IH)) - AU_G_QNM/100)
              + (1 - au_w_nm_g)*au_w_gc*(diff(log(AU_G)) - AU_G_QNM/100)
              + au_w_gi*(diff(log(AU_IG)) - AU_G_QNM/100)
              + au_w_x*(diff(log(AU_X)) - AU_G_QNM/100)
              - au_w_m*(diff(log(AU_M)) - AU_G_QNM/100)"""),
 ('auspac/blocks/supply.mod',
  """  AU_HD_GAP = au_rho_hd*AU_HD_GAP(-1) + (diff(AU_POP_L) - au_g_pop/100) - (diff(log(AU_KH)) - au_g_ih/100) + res_AU_HD_GAP;""",
  """  // ROW N1.0b / R69 (register §1.-465): the DWELLING leg de-drifts by the varexo AU_G_QNM, whose
  // history is production's rate — the same constant build_dbase.m:670 built this history with, so
  // WALL 12 inverts to machine zero at any value of au_g_*. ⛔ au_g_pop STAYS: trend population is
  // a different object with its own source (supply_calib), not one of R69's seven.
  AU_HD_GAP = au_rho_hd*AU_HD_GAP(-1) + (diff(AU_POP_L) - au_g_pop/100) - (diff(log(AU_KH)) - AU_G_QNM/100) + res_AU_HD_GAP;"""),
 # --- supply.mod: the AU_G_QNM declaration note, broadened -------------------------------
 ('auspac/blocks/supply.mod',
  """// History ≡ production's g_qnm = 0.75 (the same constant build_dbase's QDEM recursion
// uses — paired, seam-asserted in supply.m WITH the one-rate premise assert); the
// projection carries g_y* under auspac_baseline's qnm_dedrift_mode.
AU_G_QNM""",
  """// History ≡ production's g_qnm = 0.75 (the same constant build_dbase's QDEM recursion
// uses — paired, seam-asserted in supply.m WITH the one-rate premise assert); the
// projection carries g_y* under auspac_baseline's qnm_dedrift_mode.
// ⭐⭐ ROW N1.0b / R69 (register §1.-465) BROADENED ITS ROLE, and the name is now narrower than
// the object. It is THE AUSPAC'S ONE GROWTH RATE for every de-drift whose HISTORY IS HAND-BUILT IN
// build_dbase.m AT PRODUCTION'S CONSTANT — since 2026-09-19 seven identities, not just the demand
// one, and the test for membership is exactly that (not "every de-drift"):
//   supply.mod   AU_K_DW_G   AU_YHAT_DOM   AU_HD_GAP   AU_Q_NM_DEM_L
//   exports.mod  AU_XDD
//   fiscal.mod   AU_K_G_G  AU_K_G_L  AU_QN_G_L  (and the B_F/B_G/B_H flow de-drifts, T4)
// ⛔ NOT AU_W_G_GAP / AU_W_G_RES, and the exclusion is MEASURED, not stylistic. Their history is
// built in fiscal.m FROM the parameter, so it follows au_g_y automatically — they never had the
// two-era problem. Put on this varexo, their erosion factor CHANGES VALUE AT THE LAUNCH DATE inside
// a forward-looking wealth accumulator and MCE's terminal seed stopped converging at T=200.
// ⛔ CONSEQUENCE WORTH KNOWING BEFORE YOU TOUCH `qnm_dedrift_mode`: that option now governs the
// dwelling accumulator and the public-capital chain as well as the demand identity. Its 'bgp'
// default is the ruled setting; anything else is a joint sensitivity across all of them.
// ⛔ WHY A VAREXO AND NOT au_g_*: ONE CONSTANT CANNOT SERVE A 0.75-HISTORY AND A ~0.556 PROJECTION
// (the S1/AU_G_WORLD class, stated for g_iad at :262). R69 moved au_g_* to the auspac's own BGP, so
// the constants stopped being able to do the history half — measured as nine residual-free
// identities breaking by exactly the 0.197382 %/q difference (§1.-465).
AU_G_QNM"""),
 ('auspac/blocks/supply.mod',
  """// PREREG_S10_ONE_RATE.md): the demand identity's rate is now the varexo AU_G_QNM above —
// its one reader was AU_Q_NM_DEM_L's READD, which now shares the identity's ONE rate. The
// other g_j stay: their remaining readers are host anchors, fiscal relative pairings and
// accumulation/discount constants (the prereg's STAY rows), not the identity.""",
  """// PREREG_S10_ONE_RATE.md): the demand identity's rate is now the varexo AU_G_QNM above —
// its one reader was AU_Q_NM_DEM_L's READD, which now shares the identity's ONE rate. The
// other g_j stay: their remaining readers are host anchors, fiscal relative pairings and
// accumulation/discount constants (the prereg's STAY rows), not the identity.
// ⭐ [superseded 2026-09-19, ROW N1.0b / R69, register §1.-465] The STAY set is SMALLER than that
// sentence says. Nine further identity de-drifts moved onto AU_G_QNM — the ones whose HISTORY is
// hand-built at production's constant (listed at the AU_G_QNM declaration above). What genuinely
// STAYS on these constants: the estimated PAC/ECM host anchors (every one carries a res_*), the
// relative pairings (au_g_g - au_g_y), and the identities whose history the block builders rebuild
// from pval and which therefore follow the parameter automatically. Those constants now carry the
// auspac's OWN BGP, not production's 0.75.""",),

 # --- exports.mod ----------------------------------------------------------------------
 ('auspac/blocks/exports.mod',
  """AU_IB_M
AU_IB_NM
AU_IH
AU_G
res_AU_X""",
  """AU_IB_M
AU_IB_NM
AU_IH
AU_G
// ---- ROW N1.0b / R69 (register §1.-465): the auspac's ONE growth rate (declared and built at S10
// in supply/build_dbase — a cross-block read here, resolved by the joint model exactly as
// AU_QNM_CYC above). AU_XDD's de-drifts read it so the HISTORY keeps production's rate, which is
// the constant build_dbase.m:966 built AU_XDD_BASE with, while the PROJECTION de-drifts at the
// auspac's own BGP. %/q; the /100 bridges stay visible in the equation.
AU_G_QNM
res_AU_X"""),
 ('auspac/blocks/exports.mod',
  """  [name='AU_XDD']
  AU_XDD = au_xdd_c*(AU_DLN_C - au_g_c/100)
         + au_xdd_ib*(diff(log(AU_IB)) - au_g_ib/100)
         + au_xdd_ih*(diff(log(AU_IH)) - au_g_ih/100)
         + au_xdd_g*(diff(log(AU_G)) - au_g_g/100)
         + au_xdd_x*(diff(log(AU_X)) - au_g_x/100);""",
  """  // ROW N1.0b / R69 (register §1.-465): the five de-drifts are the varexo AU_G_QNM, not au_g_*.
  // build_dbase.m:966-968 builds AU_XDD_BASE at production's constants, so a parameter carrying the
  // auspac's BGP put -5.4019e-05 into this residual-free identity — measured, and exactly
  // -Sum(au_xdd)*Δg/100. The varexo keeps the history and moves only the projection.
  [name='AU_XDD']
  AU_XDD = au_xdd_c*(AU_DLN_C - AU_G_QNM/100)
         + au_xdd_ib*(diff(log(AU_IB)) - AU_G_QNM/100)
         + au_xdd_ih*(diff(log(AU_IH)) - AU_G_QNM/100)
         + au_xdd_g*(diff(log(AU_G)) - AU_G_QNM/100)
         + au_xdd_x*(diff(log(AU_X)) - AU_G_QNM/100);"""),

 # --- fiscal.mod (AU_G_QNM already declared there, T4) ---------------------------------
 ('auspac/blocks/fiscal.mod',
  """// %/q, /100 bridges visible in the equations. The relative pairings (au_g_g − au_g_y),
// the exp(−(g_y+π)/100) discounting and every host anchor STAY on the constants.""",
  """// %/q, /100 bridges visible in the equations.
// ⭐ [amended 2026-09-19, ROW N1.0b / R69, register §1.-465] T4's sentence here — "the relative
// pairings (au_g_g − au_g_y), the exp(−(g_y+π)/100) discounting and every host anchor STAY on the
// constants" — STILL HOLDS, but the constants are no longer production's 0.75: R69 moved them to
// the auspac's own BGP. What DID move to AU_G_QNM is this block's three build_dbase-built identities
// AU_K_G_G, AU_K_G_L and AU_QN_G_L, whose HISTORY is hand-built at production's rate.
// ⛔ THE DISCOUNTING WAS TRIED ON AU_G_QNM AND IT WAS MEASURED WORSE, so it is back on au_g_y:
// AU_W_G_GAP/AU_W_G_RES have their history built in fiscal.m FROM the parameter, so they follow it
// automatically and never had the two-era problem. On the varexo the erosion factor CHANGES VALUE
// AT THE LAUNCH DATE inside a forward-looking wealth accumulator, and MCE's terminal-condition seed
// stopped converging at T=200 (~50 min, 1979 PF solves, no cache written). cum_B_G is already this
// model's fragile object (§1.-462's x42/x242), which is the standing reason to leave it alone.
// ⚠ fiscal.m ports au_g_y at `ero`, its FIRST reader — `ero` used to read it ~300 lines above
// b1map and so silently took fiscal.mod's literal 0.75.""",),
 ('auspac/blocks/fiscal.mod',
  """  [name='AU_K_G_G']
  AU_K_G_G = (1 - au_delta_k_g - au_g_y/100)*AU_K_G_G(-1)
           + (au_delta_k_g + au_g_y/100)*(diff(log(AU_IG)) - au_g_g/100);""",
  """  // ROW N1.0b / R69 (register §1.-465): the BGP loading and the de-drift are the varexo AU_G_QNM.
  // build_dbase.m:1186-1187 builds this history at production's rate; the projection needs the
  // auspac's. Measured breach when a constant tried to do both: -1.3008e-04.
  [name='AU_K_G_G']
  AU_K_G_G = (1 - au_delta_k_g - AU_G_QNM/100)*AU_K_G_G(-1)
           + (au_delta_k_g + AU_G_QNM/100)*(diff(log(AU_IG)) - AU_G_QNM/100);"""),
 ('auspac/blocks/fiscal.mod',
  """  [name='AU_K_G_L']
  AU_K_G_L = AU_K_G_L(-1) + AU_K_G_G + au_g_y/100;""",
  """  // ROW N1.0b / R69 (register §1.-465): trends at the varexo AU_G_QNM, paired with build_dbase.m
  // :1188. Measured breach when a constant tried to do both: +1.9738e-03, i.e. EXACTLY Δg/100.
  [name='AU_K_G_L']
  AU_K_G_L = AU_K_G_L(-1) + AU_K_G_G + AU_G_QNM/100;"""),
 ('auspac/blocks/fiscal.mod',
  """  [name='AU_QN_G_L']
  AU_QN_G_L = AU_QN_G_L(-1) + au_w_gc*au_w_nm_g*(diff(log(AU_G)) - au_g_g/100)
            + au_w_gi*au_n_gi*(diff(log(AU_IG)) - au_g_g/100);""",
  """  // ROW N1.0b / R69 (register §1.-465): both de-drifts are the varexo AU_G_QNM, paired with
  // build_dbase.m:1192-1193. Measured breach when a constant tried to do both: -2.2933e-04.
  [name='AU_QN_G_L']
  AU_QN_G_L = AU_QN_G_L(-1) + au_w_gc*au_w_nm_g*(diff(log(AU_G)) - AU_G_QNM/100)
            + au_w_gi*au_n_gi*(diff(log(AU_IG)) - AU_G_QNM/100);"""),
]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--root', required=True)
    ap.add_argument('--revert', action='store_true')
    a = ap.parse_args()
    touched = {}
    pairs = [(f, b, x) for f, x, b in EDITS] if a.revert else EDITS
    for i, (rel, old, new) in enumerate(pairs, 1):
        p = pathlib.Path(a.root) / rel
        s = touched.get(p, p.read_text())
        n = s.count(old)
        if n != 1:
            sys.exit(f'apply_N1_0b_A2: anchor {i} ({rel}) matched {n} times (expected 1) — '
                     f'REFUSING, nothing written.')
        touched[p] = s.replace(old, new)
    for p, s in touched.items():
        p.write_text(s)
    print(f'apply_N1_0b_A2: {"REVERTED" if a.revert else "APPLIED"} {len(EDITS)}/{len(EDITS)} '
          f'anchors across {len(touched)} files')


if __name__ == '__main__':
    main()
