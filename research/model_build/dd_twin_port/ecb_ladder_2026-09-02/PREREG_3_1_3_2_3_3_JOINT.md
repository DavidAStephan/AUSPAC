<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-05 -->
<!-- BEFORE triple (L34C): endo 372 (aux 66) | exo 122 | param 738 | mod_sha1 6d584195df63 | TOTALGAP 107 / INSIDE 18 | coverage 157/377 | Check Z 43 -->
<!-- battery of record: L34C -->
<!-- snapshot: snapshot_pre_3_1_3_2_3_3/ (fifteen files, taken at HEAD before either script's --apply; equivalence_legs_BEFORE_3_1_3_2_3_3.csv / biphasic_legs_BEFORE_3_1_3_2_3_3.csv / checkZ_BEFORE_3_1_3_2_3_3.txt archived alongside, byte-identical to the L34C copies -- snapshot_pre_3_1_3_2/ STAYS untouched, the L34A history) -->
<!-- adopted rulings in force: R10-P (§1.-319, the fx_ok Q1 window wall, landed L34W) and R13-P
     (§1.-320, the R8 block STAYS IN FORCE through the joint 3.1+3.2 stage and EMPTIES at row 3.3
     -- EXECUTED by register entry §1.-323, written BEFORE this battery) -->
<!-- register entries this stage depends on: §1.-320 (R13-P adopted), §1.-321 (L34A reverted on
     clause 3, findings survive), §1.-322 (M3 measured, exports FX-owned, row 3.5 named/deferred),
     §1.-323 (THIS stage's R8-emptying entry, written first) -->
<!-- inputs: STAGE_SPEC_3_1_3_2_3_3_JOINT_v3.md (this prereg's §0 Part F/§1/§2/§3/§4 are pasted
     from it, per BUILD instruction); STAGE_SPEC_3_1_3_2_JOINT_v2.md §0 Parts A-D / §1 SCRIPT 2
     (carried by reference, not restated); PREREG_3_1_3_2_JOINT.md (+A1/A2/A3, the prereg shape
     for this stage's predecessor); PREREG_1_9_T20_TARGET_LAG.md + apply_1_9.py (idiom) -->

# PREREG — THE ONE JOINT LIVE STAGE: LADDER ROWS 3.1 + 3.2 + 3.3 (+ Part D = row 1.3)

Tags **L35A** (landing) / **L35R** (restore) / **L35B** (closing). Analyst spec v3 (Opus),
2026-09-05, filed VERBATIM by the orchestrator. Coder: this session (Sonnet).

## §0 THE OBJECT

### Parts A-D — carried from `STAGE_SPEC_3_1_3_2_JOINT_v2.md` §0 VERBATIM (`AU_PV_I`,
`AU_PV_I_UIP`, the re-pointed UIP leg, `au_s_pi`×`S_BRIDGE`). **Not restated; not re-derived.**
Their measured L34A outcomes are this stage's priors (10y +0.2058 pp @Q2 vs cert +0.2062;
eps_i/RER 9.6 %→45 % of certified; eps_i/IB 0.998× certified, INSIDE; the eps_s/policy pair's
argmax restored to its sign-correct lobe; T1 PAID). See `PREREG_3_1_3_2_JOINT.md` §0 Parts A-B
and `ADJUDICATION_3_1_3_2_L34A.md` for the full L34A measurement record.

### §-1 WHAT CHANGED FROM v2 (spec v3, verbatim)
1. **Row 3.3 joins the stage.** M2 (§1.-320) measured the R8 leg's certified carrier as
   `alpha_s_rlong` (24.0 % of the Q16 flow; the 76.7 % lag IS the accumulated rlong flows), not
   `alpha_s_uip·pv_i_uip` (−0.1 %) [stated, brief §ROW 3.3]. M3 (§1.-322) measured production's
   non-lag Q17 FX flow on `eps_g` as rlong 59.6 % / uip 25.9 % / pi 15.7 % [stated] — L34A's kill
   leg (`eps_g/exports_pct`) is FX-owned (P4 54.8 % + competitiveness 30.4 %) and neither uip nor
   rlong alone reaches the certified path [stated, M3 §4].
2. **The R8 block EMPTIES at this stage** by register entry §1.-323 under the ADOPTED R13-P
   (§1.-320) — a mechanical consequence of an adopted provisional ruling, not a new ruling. The
   leg's SIGN is licensed here; its MAGNITUDE band is pre-stated in §2 P7 as a DISCLOSURE.
3. **Everything L34A owed and did not print becomes a printing control** (C2, C4, C5's 29
   coefficients, C14, C17, C18, the Check-Z BEFORE archive). L34A's own adjudication defects
   (clause-2 attribution, P9's mis-read clause, P4b's missing pair) are fixed in §2/§3 here.

### Part F — ROW 3.3, THE `alpha_s_rlong` LEG, LEG BY LEG
Production `dynare/au_pac.mod:2878` (and the identical `:2894` forward branch), coefficient
`alpha_s_rlong = 0.02` (`:1245`) [stated]:
`- alpha_s_rlong * ( ((i_10y_eh(-1)-cp_gap(-1)-i_ss-tp_ss)-(pi_c(-1)-pi_ss_au)) - ((ibar_us(-1)-i_ss_us+ustp_gap(-1))-(pi_us(-1)-pi_ss_us)) )`

**`cp_gap` CANCELS EXACTLY** — `au_pac.mod:2833` `i_10y_eh = pv_i + tp + cp_gap + eps_10y`, so the
AU half is `(pv_i(-1) − i_ss) + (tp(-1) − tp_ss) + eps_10y(-1) − (pi_c(-1) − pi_ss_au)` [stated
from the two lines]. ⇒ **the twin needs NO `AU_CP_GAP` wiring**, and the twin bracket MUST NOT
read it (C-R2 greps for its absence).

| production term | unit class | prod SS | twin object (`file:line`) | twin base | bridge |
|---|---|---|---|---|---|
| `pv_i(-1) − i_ss` | PERCENT/q | 0 in dev | `AU_PV_I(-1)` — NEW at 3.1 (`financial.mod` A1/A7) | deviation, SS 0 (`AU_IBAR − au_iss_dom` passthrough) [stated, PREREG_3_1 §1] | none |
| `tp(-1) − tp_ss` | PERCENT/q | 0 in dev | `AU_TP_GAP(-1)` `financial.mod:611-615` | deviation, SS 0 | none |
| `eps_10y(-1)` | PERCENT/q | 0 | **DROPPED, disclosed** | — | — |
| `−(pi_c(-1) − pi_ss_au)` | PERCENT/q | `pi_ss_au = 0.625` | `−(AU_PI_C(-1) − au_pi_ss)` `prices.mod:1637-1643` | LEVEL %/q, deviation from the CONSTANT `au_pi_ss` (**not** from `AU_PIBAR`) | none |
| `ibar_us(-1) − i_ss_us` | PERCENT/q | `i_ss_us = 0.625` | `AU_IBAR_US(-1) − au_iss_us` `financial.mod:510-512` | level, AR to `au_iss_us` | none |
| `+ustp_gap(-1)` | PERCENT/q | 0 | `AU_USTP_GAP(-1)` `financial.mod:515-516` | SS 0, **identically 0 on history** (`coverage_map_pin:382`) [stated] | none |
| `−(pi_us(-1) − pi_ss_us)` | PERCENT/q | `pi_ss_us = 0.5` | `−(AU_PI_US(-1) − au_piss_us)` `financial.mod:524-525` | identity `AU_PI_US_GAP + AU_PIBAR_US` | none |
| LHS `s_gap` | **FRACTION** | 0 | `AU_S_GAP` **PERCENT** (100·log) | — | **`S_BRIDGE = 100`, IN THE COEFFICIENT** |

**THE ONE BRIDGE AND WHERE IT SITS.** The bracket is PERCENT/q on both sides ⇒ **no in-equation
bridge; the ABSENCE is asserted** (C7). The only class gap is the LHS one, and this block's
established, documented convention (`financial.mod:283-287`) puts it **in the coefficient,
computed from `S_BRIDGE` READ at `financial.m:626`, never typed** — exactly
`au_s_tot = beta_s_tot·S_BRIDGE·PCOM_BRIDGE` (`:651`) and Part D's `au_s_pi = alpha_s_pi·S_BRIDGE`
(C-D1). ⇒ **`au_s_rlong = pprod('alpha_s_rlong') * S_BRIDGE = 2.00`** [stated arithmetic].
Long-run gain on the bracket: `2.00/(1−0.775) = 8.889 %-per-%/q` [stated arithmetic].

**THE ADDITIVE PART IS `<one parameter>*<one variable>`.** The six-variable bracket is NAMED as
its own residual-free identity, `AU_RLONG_DIFF` (the bracket at `t`), read at `(−1)` in
`AU_S_GAP`. That is required, not stylistic: `AU_S_GAP` is a live `dyn_ols` host (`financial.m:619`)
and the only bracketed fixed-term precedent there is TWO variables
(`au_s_tot*(AU_PCOM_L - AU_PCOM_BAR)`); `financial.mod:379-386` records the parser dying on a
bracketed difference. `AU_RLONG_DIFF(-1)` is a single native lag ⇒ **endo +1, aux unchanged**
[inferred, standard Dynare].

**TWO STRUCTURAL ZEROS, WRITTEN OUT AND ASSERTED (trap 11 — both objects exist).** `AU_TP_GAP` is
asserted `std < 1e-12` on history (`financial.m:528-531`) because `au_beta1_tp = 0` and
`AU_USTP_GAP ≡ 0` [stated]; production's `tp` is frozen on the same two zeros
(`au_pac.mod:2819`, `beta1_tp = 0`) [stated] ⇒ **the correspondence is exact, not a wedge**, and
`AU_TP_GAP` contributes 0 to every scored leg. `AU_USTP_GAP` likewise. **On every DOMESTIC shock
the whole US half is identically 0** ⇒ the bracket reduces to
`AU_PV_I(-1) − (AU_PI_C(-1) − au_pi_ss)` [inferred from the three laws]. This is the arithmetic
every §2 prediction rests on.

**`eps_10y` DROPPED, and `res_AU_I10Y` REFUSED.** No certified shock in the 145-leg battery is
`eps_10y`, so the drop is exact in every scored IRF [inferred, strong]. The twin's `res_AU_I10Y`
is NOT `eps_10y`: it inverts on history to absorb the missing `tp`/`cp_gap` (`financial.m:1111`)
[stated], so building the AU half from `AU_I10Y_GAP + AU_TP_GAP` would **double-count `tp`** —
the hazard v2 §0 filed. ⇒ the twin bracket uses `AU_PV_I + AU_TP_GAP`, NOT `AU_I10Y_GAP`.

**THE HISTORY BASE, DISCLOSED.** Production's `pi_ss_au` is a model constant; the twin's
`AU_PI_C` history is data-driven with a drifting mean, so `(AU_PI_C − au_pi_ss)` is **not
zero-mean on history** where production's bracket has SS 0. Consequences, all disclosed and none
reversible into the IRFs: (i) a constant/level shift cancels exactly in every IRF (linear model)
— **no leg is affected**; (ii) `res_AU_S_GAP`'s history mean shifts (printed, C-R5); (iii) the
native `au_s_rho` OLS moves (the shipped value is PORTED at `:664` — nothing shipped changes,
C4); (iv) **the PF level path of `AU_S_GAP` inherits `8.889 ×` `AU_PI_C`'s own PF terminal
deviation from 0.625** — named in §2 P12 as the leading clause-1 risk. Re-centring on a launch
constant (the `au_rpk_launch` idiom) is REFUSED: it changes no IRF and hides the drift.

**Regressor END dates against `rangeOLS 1995Q1..2026Q1`:** `AU_PI_C` ends **2025Q4** (its input
`AU_PI_M` does) [inferred from v2 §0 Part A's stated `AU_PI_M` end date]; `AU_PV_I` ends
**2025Q4** [stated, v2 §0 Part A]; `AU_IBAR_US`/`AU_PIBAR_US`/`AU_USTP_GAP` are law-generated with
no data driver ⇒ panel end **2026Q1** [inferred]; `AU_PI_US_GAP` end date **[assumed-absent — C1
must PRINT it]**; `AU_TP_GAP` over the `h7` window [stated]. ⇒ `AU_RLONG_DIFF` last finite
**2025Q4**, read at `(−1)` ⇒ the `AU_S_GAP` RHS is finite through **2026Q1** ✓.

**THE OLS QUESTION, SETTLED.** After B4/B5 the `AU_S_GAP` `dyn_ols` at `financial.m:619` **is
still run** (it now estimates `au_s_rho` alone). ⇒ the new fixed term enters its RHS,
`AU_RLONG_DIFF`'s history must be on the dbase BEFORE `:619`, and **`au_s_rlong` must be DECLARED
at 2.00 in `financial.mod`** — exactly the A4 lesson from L34A. `au_pi_ss`'s `.mod` placeholder
(0.625, `:296`) already equals `pprod('pi_ss_au')`, so the OLS evaluates the right constant;
asserted anyway (C13).

**THE P65 §5 REFUSAL DOES NOT BIND, AND WHY.** `financial.mod:342-346` refused the port because
imposing it **on the AU half alone** drove the free contemporaneous rate coefficient to −2.74 at
t = −3.34 [stated]. Two things changed: (1) **both halves now exist** (M6 STAGE 5) — this is
production's exact differential, the same argument that licensed the `alpha_s_pi` port at
`financial.mod:362-370` [stated]; (2) after 3.2 the `AU_S_GAP` equation carries **no free OLS
coefficient** — `uip_free` and the P64 block are DELETED (B5) [stated, v2 §1 B5]. The measurement
is nonetheless **still OWED as a disclosure**: C-P65 re-runs it with the FULL differential in a
scratch copy. See §3.

**`alpha_s_nfa` STAYS NOT PORTED**, disclosed: `nfa_gdp` is ABSENT/DEFERRED
(`coverage_map_pin:778`) and the `theta_nfa`/`alpha_s_nfa` pairing is the closed C2 ruling of
2026-08-11 [stated]. `s_gap` stays **PARTIAL** with the one absent leg named.

**THE `s_bar` HALF OF LEDGER ROW 3.3 IS ALREADY DELIVERED.** `AU_S_BAR` is PORT
(`coverage_map_pin:385`, `financial.mod:437-438`, `×100` on the `au_pcom_norm` base — a CLOSED
item, not re-opened) and M3 measured `s_bar ≡ 0` on `eps_g` on both sides (max|·| = 0.000e+00)
[stated]. ⇒ **row 3.3 = the `alpha_s_rlong` leg only**; the s_bar half is a ledger WORDING fix
(§6).

**PF / MCE.** The bracket reads only LAGGED states, so `build_joint_mce.m`'s F3 transform (the
10y law only) is untouched [stated, v2 §1 C]; under fin ON and fin OFF alike `AU_S_GAP` reads the
same backward literal. `AU_PV_I(-1)` inside the bracket is read as the block's own state under
both (F3's regex re-points `AU_I10Y_GAP` only) [stated]. `rb3a_probe` K-legs and the five `fx_ok`
sites already carry the R10-P wall (L34W) [stated].

**NEW LOOPS, PRICED.** (i) `AU_S_GAP(-1)/100` inside `AU_PV_I` × `−au_s_rlong` = `−5.9e-05`/q —
negligible beside 3.2's already-measured `1.985e-4` [stated arithmetic]. (ii) **FX → import
prices → CPI → FX is NEW and is the real one:** `AU_PI_C` now feeds `AU_S_GAP` at LR gain +8.889
per %/q, and `AU_S_GAP` feeds `AU_PI_M` → `AU_PI_C` (row 2.2's live FX→CPI leg) [stated,
§1.-294]. Because `AU_PI_C` is a RATE, a permanent FX level shift gives a transitory rate
response ⇒ **no explosive level loop** [inferred]; production carries the identical structure and
is determinate [stated]. A BGP/determinacy failure at this stage means THIS loop — say so now.

### NOT CHANGED
Belief FORMS (mints stamps-only; Check F frozen set); `alpha_s_nfa`; `AU_S_BAR` and its
`au_pcom_norm` base (CLOSED); `AU_CP_GAP`; `AU_TP_GAP`/`AU_CP_GAP` into `AU_I10Y_GAP` (the
`res_AU_I10Y` double-count — filed, row 4a); `FIN_DEFAULT = false`; `rangeOLS`, `rangeRKB`,
`au_rkb_*`, every other OLS; **block ORDER** (financial already runs at PILOT 7c-ii after prices,
row 2.4b — `AU_PI_C` is the FOURTH foreign read, exactly the `AU_P_IB_L`/`AU_P_QNM_L`/
`AU_TAU_CIT_GAP` class, `financial.mod:178-185`) [stated]; row 3.5 (the competitiveness LEVEL)
NAMED and DEFERRED; `dynare/` READ-ONLY; no coefficient tuned toward any band. **Closed items
untouched:** `theta_cost=0`, `lambda_hyst=0`, `kappa_nfa=0`, `beta_s_tot=0.0003`,
`lambda_rw_lvl=0.055`, `theta_dem` LOCKED, `alpha_c_r=0`, the +1 PV restriction, the insulated
belief VAR, the m=1 MCE recursion, `ln_Leff_cyc`, the `s_bar` base, the `pQ_level` SUBST, R-B3's
`i_10y_eh` closure (3.1's `AU_PV_I` is the RULED route, not a re-opening).

## §1 THE CHANGE — TWO SCRIPTS, IN ORDER

### SCRIPT 1 — `apply_3_1_3_2_joint.py` RE-USED AS IS (1002 lines, `--part-d` default ON)
Every anchor **re-verified against the CURRENT tree** at BUILD time (grep-count = 1) BEFORE
re-use: **PASS, all 30 anchors OK(old=1), none moved.** The tree at BUILD time differed from
`snapshot_pre_3_1_3_2/` in exactly the five `fx_ok` sites (`monetary_irf.m`, `pf_monetary_irf.m`,
`fragility_probe.m`, `convention_irf_probe.m`, `rb3a_probe.m`) and the `FX_Q1_POS_PIN` reader
[stated, brief §WHAT L34A BUILT] — this script does not touch those lines, and none of its own
30 anchors sit inside them, so none moved. Applied (`--apply`) first, alone.

### SCRIPT 2 — `apply_3_3_rlong.py` (NEW; every anchor grep-counted = 1 before AND after)

| # | file | anchor line (verbatim, occurs ONCE) | new |
|---|---|---|---|
| R1 | `financial.mod` | `AU_TAU_CIT_GAP` (varexo block) | + `AU_PI_C` (the FOURTH foreign read, prices.mod:1637) |
| R2 | `financial.mod` | `AU_CG_K` (var block) | + `AU_RLONG_DIFF` + a short comment (full derivation at R6) |
| R3 | `financial.mod` | `au_rho_cg` + `au_rkb_cgk` (parameters) | + `au_s_rlong` |
| R4 | `financial.mod` | the `au_rkb_cgk = 0.78;` placeholder line | + `au_s_rlong = 2.00;` PORTED = alpha_s_rlong * S_BRIDGE |
| R5 | `financial.mod` | `- au_s_tot*(AU_PCOM_L - AU_PCOM_BAR)` | + `- au_s_rlong*AU_RLONG_DIFF(-1)` |
| R6 | `financial.mod` | `[name='AU_S_GAP']` | the `AU_RLONG_DIFF` comment + equation block, then `[name='AU_S_GAP']` |
| R7 | `financial.mod` | the P65 §5 `alpha_s_rlong ⛔ NOT PORTED` map lines | `[superseded 2026-09-05, ladder row 3.3]` + the two-reason paragraph |
| R8 | `financial.mod` | `⛔ alpha_s_rlong IS STILL NOT PORTED …` | `[superseded]` + the restated sentence |
| R9 | `financial.m` | `h7_win = sprintf(...)` | + the `AU_RLONG_DIFF` HISTORY block (C-R1/C-R2/C-R3) |
| R10 | `financial.m` | `alpha_s_rlong REMAINS NOT PORTED …` | `[superseded]` + the port sentence |
| R11 | `financial.m` | the `au_s_tot` line in `port_s` | + `au_s_rlong` entry |
| R12 | `financial.m` | the cherrypick list (as SCRIPT 1 leaves it) | + `'AU_RLONG_DIFF'` |
| R13 | `financial.m` | the `=== LADDER ROWS 3.1+3.2 (+1.3) ===` report header | renamed + the row-3.3 report block (C-R1..C-R6, C-P65, C-Q16) |
| R14 | `dd_twin/probes/fragility_probe.m` | the ARM_A parameter name-list | + `'au_s_rlong'` |

**The `AU_RLONG_DIFF` equation (R6), the exact text:**
```
  [name='AU_RLONG_DIFF']
  AU_RLONG_DIFF = ( AU_PV_I + AU_TP_GAP - (AU_PI_C - au_pi_ss) )
                - ( (AU_IBAR_US - au_iss_us) + AU_USTP_GAP - (AU_PI_US - au_piss_us) );
```
Its comment block states, in this order: production's line `au_pac.mod:2878` verbatim; the
`cp_gap` EXACT CANCELLATION from `:2833` and that this equation must never read `AU_CP_GAP`;
`eps_10y` dropped with its ground; the two written-out structural zeros with their asserted
grounds; every term's unit class = PERCENT/q on both sides ⇒ **NO in-equation bridge, and the
absence is asserted**; the LHS bridge lives in `au_s_rlong` per this block's convention;
RESIDUAL-FREE (Check H reads it); the `au_pi_ss` history-base disclosure and the `8.889×` PF
amplification.

**The HISTORY block (R9), specification:** `AU_RLONG_DIFF` is a STATIC identity — no own lag, no
seed. Compute it at every `t` where **all six inputs are finite**, `NaN` everywhere else; **never
flat-filled, never carried**; assert the NaN pattern equals the input-intersection mask exactly.
Reads `dbase.AU_PV_I`, `dbase.AU_TP_GAP`, `dbase.AU_IBAR_US`/`AU_USTP_GAP`/`AU_PI_US` and
`dbase.AU_PI_C` — all six exist by `:535` and all are **before `:619`** ✓. Guard:
`assert(isfield(dbase,'AU_PI_C'), 'financial ROW 3.3: AU_PI_C absent — this block runs at PILOT
7c-ii AFTER prices (financial.mod:182)')`.

**NAME COLLISIONS (`dyn_ols` resolves by SUBSTRING).** `au_s_rlong` against the live
`M_.param_names` **both ways**: no live name is a substring of `au_s_rlong`, and `au_s_rlong` is
a substring of none — in particular `au_s_rho` is NOT a prefix (`au_s_rh` vs `au_s_rl`) [stated
arithmetic; C16 re-checks against the LIVE list, never this line]. `AU_RLONG_DIFF` against the
compiled endo+exo list both ways: no twin variable contains `RLONG` [stated, grep]. `AU_PV_I`
remains a strict substring of `AU_PV_I_UIP` — word boundaries everywhere (carried from v2).

## §2 PREDICTIONS (instrument units; each with "what else would produce this number")

| # | prediction | what else would produce it |
|---|---|---|
| P1 | `endo 372 → 375 (aux 66)` \| `exo 122` \| `param 738 → 737`; `mod_sha1` changes | `endo 374` ⇒ `AU_RLONG_DIFF` not declared (= P2); `aux 67` ⇒ the bracket was read term-by-term instead of as one variable; `exo 123` ⇒ the `varexo AU_PI_C` foreign read leaked into the JOINT model |
| P2 | compiled: `AU_RLONG_DIFF` present with the six terms; `AU_S_GAP` carries `- au_s_rlong*AU_RLONG_DIFF(-1)`; `au_s_rlong = 2.000000` | absent = §8.1 cherrypick omission — byte-identical to a "0 of 145 legs" outcome; C9's compiled grep + C-R1's history sd + P11 separate them |
| P3 | PILOT ALL PASS; BGP 0.013/0.022/0.020; mints stamps-only; `rangeRKB`, `au_rkb_i10y`, `au_rkb_ar_L1` reproduce L34C to 1e-10 | a BGP move ⇒ the FX→`AU_PI_M`→`AU_PI_C`→FX loop (§0), NOT a missing bridge — C7 separates |
| **P4** | `eps_i`/10y **+0.206 pp @Q2**, band **[+0.185, +0.215]** (cert +0.2062; L34A +0.2058) | a compensating error pair — C5's 29-coefficient recompute + C6 separate |
| **P5** | `eps_i`/RER peak **−1.4, band [−2.2, −0.8] @Q4–Q10** (L34A −0.5968 @Q8 = 45 %; cert −1.3202 @Q8). This leg may now OVERSHOOT the certificate — TOWARD, a disclosure not a kill | a peak shallower than −0.7 ⇒ the bridge is missing (`au_s_rlong = 0.02`); a peak past −5 ⇒ the bridge applied twice — C7 + C-Q16 separate |
| **P6** (clause 1) | **`irf_s(1)` UNCHANGED by row 3.3**: R0 **+2.506e-06**, PF **−1.503e-03**, identical to L34A ± 1e-8, because `AU_RLONG_DIFF(Q0) = 0` in every IRF. `fx_ok` TRUE at all five sites under R10-P(b); `fx_strict` printed FALSE at Q1 only | ANY change at Q1 ⇒ the bracket read at `t` instead of `(-1)` — the sharpest single control |
| **P7** ⭐ **(the R8 leg, sign now LICENSED)** | `eps_pibar_au/real_exchange_rate_pct` at Q16: **POSITIVE**, centre **+1.0**, band **[+0.45, +1.60]** = 49–174 % of cert **+0.918572 @Q16**; `t1b_sign_ok` 0 → **1**; label leaves `T1:INVERTED` | **+0.05 ⇒ EITHER the leg did not land OR `S_BRIDGE` was omitted** (100× apart); C7 + C-Q16 separate. **≈ +100** ⇒ bridge applied twice |
| **P8** ⭐ **(`eps_g/exports_pct` — L34A's KILL leg; sign-LICENSED, row 1.3's five)** | Predicted `eps_g`/RER path Q4 −0.03, Q8 −0.04, Q12 −0.04, Q17 −0.03, Q19 −0.03, band **[−0.07, +0.005] at Q17–Q19**; exports at Q19 ≈ **−0.020, band [−0.045, +0.005]**; at the twin ARGMAX a NEGATIVE value ⇒ TOWARD, clause 3 NOT tripped | **BOTH DIRECTIONS stated now:** a POSITIVE value at the twin argmax = AWAY on a sign-licensed leg ⇒ clause 3 as written, REVERT (ratio 0.66 at L34A ≪ 0.95, the refined 3(b) exemption does NOT reach it) |
| P8b | `eps_g/imports_pct`: cert −0.533 @Q15, L34C twin +0.375 @Q4 (LOBE-ORDER, ratio 0.899, `t1b_sign_ok 1`). Predict the argmax lobe stays sign-consistent | a `t1b_sign_ok` 1 → 0 here is a clause-3(b) question at ratio 0.899 (< 0.95) — pre-stated |
| P8c | `eps_g/real_exchange_rate_pct` own label: L34A moved `t1b_sign_ok` **1 → 0 with label `none`** — a PHASE miss (Tier 2), NOT killed by §4's text. Predict recovery to **1** | a `1 → 0` with label `none` again ⇒ re-state, do not re-classify; escalate under R14 |
| P9 | Row 1.3's other four keep their L34A sign: `eps_pop_bar/RER` POSITIVE; `eps_ustar/RER` POSITIVE; `eps_s/policy_rate_{ann,qtr}` keeps its sign-correct lobe | any AWAY at argmax ⇒ clause 3, on a net-positive count too |
| P10 | `eps_i/business_investment_pct` **0.998× of cert** (L34A −2.1534 vs −2.1568, INSIDE) HELD | a move ⇒ the deeper RER (P5) reaching investment via deflators — ATTRIBUTE it, do not assume it |
| P11 | **≥ 130 of 145 legs move** (L34A moved 133 without rlong) | "0 of 145" = §8.1 — P2 + C9 separate |
| P12 (clause 1) | PF every host **OWN**: `AU_PQ_NM`, `AU_IH 0.173 ± 0.03`, `AU_IB_NM 0.020 → [0.005, 0.09]`; **`AU_S_GAP` is the new risk** — its PF own-rate now carries `8.889 ×` `AU_PI_C`'s own PF terminal deviation | an own-rate REFUSAL on any host = clause 1; a drift inside the wall but past its old width = R9's class, RECORDED |
| P13 | Check H: **three** new residual-free rows (`AU_PV_I`, `AU_PV_I_UIP`, `AU_RLONG_DIFF`) CLEAN ~1e-15, no pin row; ZIMIC `AU_IB_NM_TARGET` 4.708e-01 UNCHANGED | a non-clean row ⇒ `.m`/`.mod` disagree ⇒ clause 5: fix the construction, never the pin |
| P14 | coverage **157 → 159** (`pv_i`, `pv_i_uip` SUBST → PORT); `s_gap` stays PARTIAL (`alpha_s_nfa` named absent); `i_10y_eh` stays SUBST; `i_10y` stays PARTIAL; SUM 377 | 160 ⇒ `i_10y_eh` wrongly promoted; 158 ⇒ one PORT row not written |
| P15 | Check BR **+12 rows**; `au_s_pi` T1 row OPEN → EXPECTED; BR's by-design FAIL(1) ENDS | BR still FAIL(1) ⇒ Part D did not land |
| P16 | TOTALGAP **107 ± 8** / INSIDE **18 → 18–24**, every move ATTRIBUTED; Check Z **43 → 45 ± 6**, all growth adjudicated; the Check-Z BEFORE list ARCHIVED byte-exact | an unattributable INSIDE/TOTALGAP move ⇒ clause 2 |
| P17 | `FX_Q1_POS_PIN` RE-PINNED from THIS battery's measured Q1, production's +3.735e-05 printed beside it; never typed, never widened | a typed value ⇒ C-W3 fails |

**P4b — THE FRAGILE PAIRS, STATED BEFORE THE DATA** (`biphasic_legs.csv` at L34C):
- **ratio ≥ 0.95, the only pair:** `eps_g/unemployment_rate_pp` and `eps_g/unemployment_gap_pp`,
  ratio 0.977521, `t1b_sign_ok = 1` (`-` lobe; `equivalence_pin.txt:479-480` ACTIVE).
- **Pre-stated below threshold (crossed before):** `eps_s/policy_rate_{ann,qtr}` 0.940128 `t1b 1`
  LOBE-ORDER; `eps_g/imports_pct` 0.899308 `t1b 1` LOBE-ORDER; `eps_tot_perm/unemployment_{rate,gap}`
  0.883797 `t1b 0` (crossed to 0.996494 FIFTH time at L34A, pre-stated this time); `eps_g/exports_pct`
  0.811287 `t1b 0` (0.6645 at L34A); `eps_wdr/dwelling_investment_pct` 0.894794 `t1b 1`.
- **Watched, not fragile:** `eps_pibar_au/RER` (`t1b 0`, INVERTED — licensed at THIS stage),
  `eps_g/RER` (`t1b 1` LOBE-ORDER), `eps_c/RER`, `eps_wdr/RER` (`t1b 0`), `eps_i/RER` (`t1b 1`).
- **Under the refined 3(b) an `INVERTED` label kills only if `t1b_sign_ok` changes 1 → 0.**

## §3 CONTROLS (each traceable to the line computing its verdict; each sweeps the WHOLE series)
**Carried from v2, now MANDATORY-PRINTING:** C1, C2 (whole-series law sweep of BOTH new laws,
NaN pattern asserted), C3, C4 (`nat_s_rho`'s change PRINTED, OLS **nobs** before/after), C5 (all
29 coefficients to 1e-12), C6, C7, C8, C9, C10, C11, C12, C13, C14 (Q1 decomposition, before AND
after), C15, C16, C17, C18, C-D1, C-W1/W2/W3.

Row 3.3's own:
- **C-R1** `AU_RLONG_DIFF` whole-series law sweep, every finite index, 1e-12, evaluated
  independently of the generator; NaN mask asserted equal to the input intersection; first/last
  finite date PRINTED for all six inputs and for `AU_RLONG_DIFF`; `sd(AU_RLONG_DIFF)` printed
  beside `sd(AU_PV_I)`/`sd(AU_PI_C)`, asserted `> 1e-8`.
- **C-R2** the twin bracket does **not** read `AU_CP_GAP`: word-boundary grep = 0 in the compiled
  `AU_RLONG_DIFF` equation, `au_pac.mod:2833` cancellation quoted.
- **C-R3** the two structural zeros ASSERTED live: `std(AU_TP_GAP) < 1e-12`, `max|AU_USTP_GAP| == 0`,
  `pprod('beta1_tp') == 0`.
- **C-R4** bridges: `pval('au_s_rlong') == pprod('alpha_s_rlong')*S_BRIDGE` to 1e-12; assert NO
  `/100` or `*100` anywhere in the compiled `AU_RLONG_DIFF` equation or on `AU_RLONG_DIFF(-1)` in
  `AU_S_GAP`.
- **C-R5** the history-base disclosure: `mean`/`std` of `(AU_PI_C − au_pi_ss)`, of
  `AU_RLONG_DIFF`, and of `res_AU_S_GAP` **before and after** — implemented algebraically
  (the residual conditional on every OTHER ported leg IS the before-3.3 residual; adding back
  `au_s_rlong*AU_RLONG_DIFF(-1)` gives the after residual), no live parameter touched.
- **C-R6** the compiled `AU_S_GAP` OLS parsed the new term as FIXED: `oo_.ols.AU_S_GAP` carries
  exactly one estimated parameter (`au_s_rho`).
- **C-Q16** THE LEG DECOMPOSITION on `eps_pibar_au` and `eps_g`: measured by the battery's own
  IRF/shock probes (`financial.m` builds HISTORY and PORTS parameters, it does not run a shock —
  the C14 precedent).
- **C-P65** THE FREE-COEFFICIENT DISCLOSURE (a WARNING, never a gate): a scratch backslash-OLS
  (the `financial.m` `dbase_c` idiom, no `dyn_ols` call, no `M_.params` mutation) estimating a
  free coefficient on `AU_RLONG_DIFF(-1)` conditional on the ported legs; prints coefficient, se,
  t. **If `|t| ≥ 2` with the OPPOSITE sign, DISCLOSE and ESCALATE (name it R15)** — never blocks
  by itself.
- **C-Z0** the Check-Z BEFORE list archived byte-exact at the snapshot, `diff`ed in the digest.

## §4 KILL CLAUSES — WRITTEN BEFORE THE BATTERY (pasted VERBATIM from the spec)
1. `PILOT GATE` not ALL PASS / any BGP wall / a PF wall set regresses / any PF exhibit ABORTS /
   **an own-rate REFUSAL on ANY host** / `fx_ok` false in any regime at any of the five sites
   under R10-P(b) / `rb3a_probe` `K7-preview` ⇒ **REVERT** (restore from
   `snapshot_pre_3_1_3_2_3_3/`; full restore battery **L35R**). Widening a wall inside the stage
   is the forbidden move. An abort in the stage's own instrument code on a non-pinning call is
   diagnosed and re-run under an addendum; an abort in `pf_termpe`'s classification is clause 1.
2. Check Z grows **unadjudicated**, or TOTALGAP/INSIDE worsens AND is **unattributable** ⇒ REVERT.
3. ⛔ Any leg SIGN-FLIPS **AWAY** from its certificate ⇒ REVERT (on a net-positive count too),
   with these pre-registered qualifications — **both sentences VERBATIM:**
   - ⚖ **R8 (§1.-288):** a sign flip on a leg listed in the **R8 block** of
     `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry,
     with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every
     state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the
     block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a
     true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from
     the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit.
     Today the block holds one leg, `eps_pibar_au/real_exchange_rate_pct` (certified +0.9186
     @Q16 through `alpha_s_uip·pv_i_uip`; twin ±0.01 in every state measured), carried as
     **Phase 3's acceptance test** beside row 1.3's five legs (§1.-280(3)), where its sign IS
     licensed and a wrong sign kills. [superseded by §1.-320: the carrier is `alpha_s_rlong`]
   - **(b)** a flip `biphasic_legs.csv` labels `T1:LOBE-ORDER` with `t1b_sign_ok = 1` is pinned
     OPEN as a lobe-order switch, not a kill. ⚖ **Refined at §1.-299 (2026-09-03, carried
     FORWARD from row 2.5's revert, not applied backward): a `T1:INVERTED` label is a
     clause-3(b) kill only when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an
     `INVERTED` label whose `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path
     (lobe ratio ≥ 0.95), is the row 0.7 knife-edge class — pinned OPEN with both lobes' numbers,
     not a kill.**
   - ⚖ **THE R8 BLOCK EMPTIES AT THIS STAGE, BY REGISTER ENTRY `§1.-323`, WRITTEN BEFORE THE
     BATTERY'S ADJUDICATION READS THE LEG (C18).** Ground: R13-P (§1.-320, ADOPTED) — "the block
     stays IN FORCE at the JOINT 3.1+3.2 stage and **empties at row 3.3**, the block that carries
     the MEASURED channel `alpha_s_rlong`". Row 3.3 is IN this stage ⇒
     **`eps_pibar_au/real_exchange_rate_pct`'s sign IS LICENSED HERE and a wrong sign at Q16 is a
     clause-3 kill with no exemption.** The 5 %-of-certified admission rationale has already
     LAPSED (§1.-321: |twin| 0.0516 > 0.0459 at L34A) [stated]. **The MAGNITUDE band
     [+0.45, +1.60] is a DISCLOSURE, not a wall** — CLAUDE.md: comparator bands are warnings; a
     miss obliges re-verification and a plain statement of the distance, never tuning. **If the
     leg lands wrong-signed at Q16, R13-P's own falsifier fires** ("row 3.3 landing with the leg
     still wrong-signed at Q16") and the adjudication must (i) REVERT on clause 3, and (ii)
     record that R13-P's channel attribution is falsified and refer R13 back to the principal —
     it must NOT re-admit the leg to the block, which takes a register entry.
4. Any control (C1–C18, C-D1, C-W1/W2/W3, C-R1..C-R6, C-Q16, C-P65's *execution*, C-Z0) fails ⇒
   **STOP**.
5. Check H disagrees with any of the three residual-free identities, or the ZIMIC
   `AU_IB_NM_TARGET` ceiling moves ⇒ **fix the construction, never the pin.**

**Comparator warnings — disclose, never clausal:** Tier-3 class bands; the RBA year-ended-CPI
band; the AU event-study 10y band; the RER OBJECT MISMATCH (twin nominal TWI gap vs a real
certificate); the `policy_rate_*` object mismatch — **which P7's and P8's arithmetic both turn
on**; P7's magnitude band; P5's possible overshoot; C-P65's t-stat.

## ADDENDUM A1 (2026-09-05, verifier read (a) PASS, written BEFORE the L35A battery; transcribed by the orchestrator from the verifier's return after the Sonnet coder was cut by a rate limit)
1. **C13 as written is WITHDRAWN as a control.** The prereg claims `au_pi_ss` is "asserted anyway (C13)"; no such assertion exists in code (`financial.m:1002` sets it from `pprod` unasserted; only C13a/C13b exist). The fact stands by construction — the `.mod` placeholders `au_pi_ss` 0.625 / `au_iss_us` 0.625 / `au_piss_us` 0.5 equal the compiled production values per `model_facts` — and the DIGEST prints the three compiled values beside `pprod`'s; a later stage may add the assert.
2. **Check BR at L35A.** P15's "+12 rows" is SCRIPT 1's count. If Check V tags `au_s_rlong` PORTED, Check BR's S3 backlog rises by ONE at L35A (`check_unit_bridges.py:75`) until a `unit_bridges_pin.txt` row (`au_s_rlong`, factor 100, EXPECTED — the LHS-class bridge per `financial.mod:306-310`) is written at the DOCS step on LAND. **A BR FAIL(1) of that origin at L35A is NOT clause 4**; the digest must quote BR's finding text so the origin is visible.
3. **P4b, one more watched pair below the threshold:** `eps_ustar/consumption_pct` (ratio 0.914808 today, `t1b_sign_ok 1`, no label; the L34A new entrant at 0.960027) — a `t1b_sign_ok` 1 → 0 there kills regardless of fragility.
4. Provenance: the clause-3(b) parenthetical "(2026-09-03, carried FORWARD from row 2.5's revert, not applied backward)" the verifier flagged had been restored (lines 314–320, whitespace-normalised VERBATIM against `PREREG_1_9_T20_TARGET_LAG.md:41`) before its read completed.

## ADDENDUM A2 (2026-09-05, own-controls ABORT #1, L35A)
**Failing line:** `dd_twin/blocks/financial.m:797` — `assert(isfield(dbase, 'AU_PI_C'), 'financial ROW 3.3: AU_PI_C absent -- this block runs at PILOT 7c-ii AFTER prices (financial.mod:182)');`, fired at PILOT step 7c-ii. **Diagnosis** (orchestrator, in MATLAB, on the on-disk dbase): `ismember('AU_PI_C', d.name)` = `1` (finite 1993Q2..2025Q4) but `isfield(d, 'AU_PI_C')` = `0` — `dbase` is a `dseries` OBJECT, so `isfield` is ALWAYS false regardless of content; the data was present the whole time. Per spec §4 clause 1, this is "an abort in the stage's own instrument code on a non-pinning call" — diagnosed and re-run under this addendum, not a model or history defect. **Fix (one line):** the guard now reads `assert(ismember('AU_PI_C', dbase.name), ...)` (same message), with a comment noting `isfield` is false on every `dseries` — the same trap `m1_prestage_probe`'s C0 avoided by testing `dbase.name`. Applied in both `dd_twin/blocks/financial.m:797` and `apply_3_3_rlong.py`'s R9 text so the script and the tree agree; the script's post-fix dry run reports `NOOP(new present)` for all 15 anchors. **Re-tagging:** the landing battery becomes **L35B** (`L35A`'s tag is spent on the aborted run and is never reused), the closing pass **L35C**, the restore on a revert **L35R**. The aborted `L35A.done` is kept on disk as the record but is **NOT committed** — left untracked until `L35B` lands.

## §5 OUTCOME (2026-09-05, battery L35B; register §1.-324) — REVERTED, restore L35R; PHASE 3 PARKED

## 1. §5 OUTCOME

| # | predicted | measured | verdict |
|---|---|---|---|
| P1 | `endo 375 (aux 66)\|exo 122\|param 737`, sha changes | exactly that; `6d584195df63→74ec895497d3` `D:12,17` | **HIT (exact)** |
| P2 | `AU_RLONG_DIFF` six terms; `−au_s_rlong*AU_RLONG_DIFF(-1)`; `au_s_rlong=2.000000` | compiled verbatim `Q:14,18`; `au_s_rlong=2.0000000000` `Q:22` | **HIT (compiled-grep quoted)** |
| P3 | PILOT ALL PASS; BGP 0.013/0.022/0.020; mints stamps-only; `rangeRKB`/`au_rkb_*` reproduce | ALL PASS, walls exact `[V3]`; `au_rkb_i10y/ar_L1 +0.6133093029/+0.3209452385` unchanged `D:76`; Check F PASS `D:102` | **HIT** (mint stamps [inferred] from Check F) |
| P4 | 10y **+0.206 pp @Q2**, band [+0.185,+0.215] | **+0.051449 %/q @Q2 = +0.2058 pp** vs cert +0.2062 `D:60` | **HIT** (0.2 % of cert) |
| P5 | `eps_i`/RER peak −1.4, band [−2.2,−0.8] @Q4–Q10 | **−1.0368 @Q8** vs cert −1.3202 @Q8 = **78.5 %** `D:47` | **HIT** (band + window) |
| P6 | `irf_s(1)` unchanged ±1e-8: R0 +2.506e-06, PF −1.503e-03; `fx_ok` TRUE ×5; `fx_strict` FALSE at Q1 | R0 **+2.506449e-06 byte-identical**; PF **−1.757628e-03** (Δ 2.5e-04); five sites TRUE `D:63`; `fx_strict` R0 false / PF true `D:64` | **HIT on R0 + the wall; MISS on the PF number.** Its named falsifier ("bracket read at t") is REFUTED: compiled `(-1)` `Q:14` + R0 byte-identity; PF Q1 moves because PF is a global terminal-condition solve [inferred, strong] |
| **P7** | R8 leg @Q16 POSITIVE, centre +1.0, band [+0.45,+1.60]; `t1b` 0→1; leaves INVERTED | **+1.269535 @Q16 = argmax**, cert +0.918572 ⇒ **138.2 %**, `t1b` **0→1**, label INVERTED→'' `Q:34,68`, `D:30,43` | **HIT** (inside band; 138 % is the pre-stated DISCLOSURE, not a wall) |
| **P8** | `eps_g`/RER Q4/Q8/Q12/Q17/Q19 ≈ −0.03/−0.04/−0.04/−0.03/−0.03, band [−0.07,+0.005] @Q17–19; exports @Q19 ≈ −0.020 [−0.045,+0.005] | RER −0.0293/−0.0341/**+0.1246**/**+0.0428**/−0.0074 `Q:76-81`; exports Q19 **+0.032112**, argmax **+0.085209 @Q15** `Q:114` | **MISS** (Q12/Q17 outside; exports outside). Its embedded clause claim rests on "ratio 0.66 ≪ 0.95" — **the measured ratio is 0.9967** `D:28`, so the premise is falsified; §4 is applied to the measurement, not the prediction (L34A's P9 lesson, symmetric) |
| P8b | `eps_g/imports_pct` argmax lobe stays sign-consistent | LOBE-ORDER→LOBE-ORDER, `t1b` 1→1, ratio 0.899→0.827, +0.3754→+0.3741 @Q4 `D:46` | **HIT** |
| P8c | `eps_g`/RER `t1b` recovers to 1 | **1→0 again**, label LOBE-ORDER→**INVERTED**, ratio 0.9887, +0.0094@Q26→+0.1320@Q13 `D:45` | **MISS** — no argmax sign flip; escalated under R14(ii), not re-classified |
| P9 | row 1.3's other four keep sign: `pop_bar`/RER +, `ustar`/RER +, `eps_s/policy` pair sign-correct | `pop_bar`/RER **−0.5079@Q8** (cert +0.0329) `D:31`; `ustar`/RER **−0.5228@Q8** (cert +0.0378) `D:37`; policy pair **−0.2115/−0.0529 @Q9** sign-correct `D:32-33` | **2 of 4 MISS — and both MISSes are clause-3 kills under §4's own text** |
| P10 | `eps_i`/IB 0.998× HELD | −2.2822@Q10 vs cert −2.1568@Q11 = **1.0582×, verdict INSIDE** `D:48,66` | **HIT on the verdict, MISS on the ratio**; attributed to the deeper RER (P5) reaching investment — exactly P10's own named mechanism [inferred] |
| P11 | ≥130 of 145 move | **133 changed, 12 flips** `D:23` | **HIT** (and P2/C9 separate it from §8.1) |
| P12 | every PF host OWN; `AU_IH` 0.173±0.03; `AU_IB_NM` [0.005,0.09]; `AU_S_GAP` the new risk | `AU_IB_NM` 0.025, `AU_IH` 0.163, `AU_PQ_NM` 0.000 `D:19`,`[V3]`; **no `pf_termpe: AU_S_GAP` line, grep 0** `D:19` | **HIT**; the predicted `AU_S_GAP` PF risk did not materialise as a host |
| P13 | three residual-free rows CLEAN; ZIMIC unchanged | `CHECK H: PASS`, none of the three in the 7 flagged rows; ZIMIC 4.708e-01 **unchanged** `D:88` | **HIT** |
| P14 | coverage 157→159 | not printed; `CHECK C: FAIL (1)` = the one-battery pin lag `D:102` | **NOT MEASURED** (docs-step, as at L31B/L34A) |
| P15 | Check BR +12 rows; `au_s_pi` row OPEN→EXPECTED; FAIL(1) ends | still FAIL(1); text is the pre-existing `au_s_pi` T1 row, "live ratio 100, expected 100" `D:103` | **MISS (docs-step)**; A1 item 2's conditional did **not** fire — Check V shows `au_s_rlong` untagged `D:103` |
| P16 | TOTALGAP 107±8 / INSIDE 18→18–24; Check Z 43→45±6 | TOTALGAP **108** ✓; INSIDE **17** ✗; Check Z **56** ✗ `D:91` | **PARTIAL MISS** — see clause 2 |
| P17 | `FX_Q1_POS_PIN` re-pinned from measured, production printed beside | R0 +2.506449e-06, PF −1.757628e-03 written from measured, prod +3.735e-05 printed `D:65` | **HIT on the write, DEFECT on the ratchet**: SCRIPT 1's anchor edit commented out L34C's two live rows, so the reader wrote "first" pins `[V3]` — an instrument regression, disclosed |
| P4b | ≥0.95 set BEFORE = exactly `eps_g/unemployment_{rate,gap}` 0.9775 `t1b 1` | confirmed (it **left** the set, 0.978→0.889 `D:99`); A1(3) `eps_ustar/consumption_pct` `t1b` 1→1 ✓ `D:56` | **HIT on the pre-statement.** AFTER ≥0.95 set is NEW: `eps_g/exports_pct` 0.9967, `eps_g/RER` 0.9887, `eps_tot_perm/unemployment_{gap,rate}` 0.9584, `eps_ustar/consumption_pct` 0.9558 |

## 3. CLAUSES

**1 — NOT TRIPPED.** PILOT ALL PASS, BGP walls exact, PARITY 1 TIER 1 STRUCTURAL PASS `[V3]`; `fx_ok` TRUE at all five R10-P sites `D:63`; `rb3a` fx_ok preview true `D:63`; no ABORTED/UNREGENERATED `D:15`; three PF hosts of record **OWN** `D:19`. The three `REFUSED` lines are the standing non-record classifier scratch pass — L34C's log carries the identical six `[V3]`, so **no own-rate REFUSAL on a host** `D:19`.

**2 — NOT TRIPPED (with one printed gap).** Check Z 43→56 (+13), attributed line by line from `D:93-99`: **+3** retirement notes (`eps_wdr/RER`, `eps_s/cpi_inflation_yy_pp`, `eps_pibar_au/RER` pinned DEFECTs no longer appear — all three because the rlong leg gave those legs a real, sign-correct response); **+7** new UNPINNED DEFECTs (`eps_c/exports_pct`, `eps_ustar/exports_pct`, `eps_ustar/RER`, `eps_pop_bar/RER` — host **financial**, mechanism the new `−au_s_rlong*AU_RLONG_DIFF(-1)` leg in `AU_S_GAP`; `eps_i/gdp_pct` — host **ib_nm/GDP identity**, the IB chain re-shaped by the deeper RER; `eps_tot_perm/unemployment_{rate,gap}` — host **employment**, the knife-edge pair's argmax crossing, sixth crossing); **−3** the same three findings removed; **+1** S4 `TOTALGAP ROSE`; **+1** S5 `INSIDE FELL`; **+3/4** S7 FRAGILE/knife-edge entries. **12 of 13 attributed by name; 1 is ARITHMETICALLY UNRECONCILED** because the digest's S7 block quotes "FRAGILE new findings 0→3" beside four legs plus three new knife-edge legs `D:99` — a digest-formatting gap, not a model event [stated]. TOTALGAP 107→108: DEFECT 43→47, UNPORTED 64→61, attributed to `eps_i/gdp_pct` ATTRIBUTED→DEFECT `D:49`. **INSIDE 18→17: `eps_i/business_investment_pct` ENTERS (`D:48`); the TWO LEAVERS ARE NOT PRINTED** — attributable by **mechanism** (all candidates are legs the rlong channel moved) but not by row: the four candidates are `eps_c/exports_pct` (before 0.987× of cert `D:27`), `eps_pop_bar/RER` (0.82×), `eps_ustar/RER` (0.77×), `eps_ustar/exports_pct` (0.87×) [inferred]. Clause 2 does not trip on this — the mechanism is named — but **the per-leg verdict transition must be PRINTED before any re-land** (L34A defect 2's standing requirement).

**3 — ⛔ TRIPPED, three times, on legs no exemption reaches.** Flips scored at ARGMAX (`diff_legs.py:66`, the `reported` column). All twelve, from `D:27-38`:

| leg | label b→a | `t1b` | ratio (after) | argmax b→a vs cert | dir | §4 as written |
|---|---|---|---|---|---|---|
| `eps_pop_bar/RER` | ''→**INVERTED** | **1→0** | 0.6466 | +0.0269@Q12 → **−0.5079@Q8**, cert +0.0329@Q11 | **AWAY** | **KILL** — refinement sentence 1: INVERTED **is** a kill when `t1b` CHANGES 1→0; ratio < 0.95 so sentence 2's row-0.7 path is unavailable; R8 empty, no exemption. Row 1.3 leg (P9), sign LICENSED |
| `eps_ustar/RER` | ''→**INVERTED** | **1→0** | 0.6614 | +0.0290@Q12 → **−0.5228@Q8**, cert +0.0378@Q10 | **AWAY** | **KILL** — identical grounds; row 1.3 leg (P9), sign LICENSED |
| `eps_ustar/exports_pct` | ''→**INVERTED** | **1→0** | 0.9017 | +0.2649@Q200 → **−0.2961@Q11**, cert +0.3032@Q8 | **AWAY** | **KILL** — clause 3's head reaches *any* leg; refinement sentence 1 kills on the 1→0 change; 0.9017 < 0.95 |
| `eps_g/exports_pct` | ''→INVERTED | 0→0 | **0.9967** | −0.0173@Q3 → +0.0852@Q15, cert −0.0578@Q19 | AWAY | **NOT a kill as written**: `t1b` did not change 1→0, and the measured ratio is **FRAGILE ≥ 0.95** (`D:28`; independently `check_equivalence` S7 lists it as a knife-edge leg at 0.997, `D:99`) ⇒ refinement sentence 2, row 0.7's class, **pinned OPEN with both lobes**. Applied exactly as at L34A, where the same second sentence exempted `eps_tot_perm` on its MEASURED 0.9965 |
| `eps_tot_perm/unemployment_gap_pp` | ''→INVERTED | 0→0 | 0.9584 | +0.0335@Q21 → −0.0312@Q6, cert +0.0889@Q13 | AWAY | **NOT a kill** — refinement sentence 2, row 0.7 class, **sixth crossing**; pinned OPEN with both lobes |
| `eps_tot_perm/unemployment_rate_pp` | ''→LOBE-ORDER | 0→**1** | 0.9584 | same path, cert +0.0687@Q11 | AWAY | **NOT a kill** — 3(b) sentence 1 (LOBE-ORDER with `t1b`=1), pinned OPEN |
| `eps_c/exports_pct` | ''→LOBE-ORDER | 1→1 | 0.5839 | −0.0672@Q1 → +0.1382@Q13, cert −0.0681@Q1 | AWAY | **NOT a kill** — 3(b) LOBE-ORDER with `t1b`=1, pinned OPEN. ⚠ a 0.987×-of-cert leg lost |
| `eps_pibar_au/RER` (R8) | INVERTED→'' | **0→1** | 0.3936 | −0.0090@Q23 → **+1.2695@Q16**, cert +0.9186@Q16 | **TOWARD** | not a kill; sign LICENSED here by §1.-323; 138.2 % is a DISCLOSURE |
| `eps_pibar_au/exports_pct` | LOBE-ORDER→'' | 1→1 | 0.3361 | −0.0359@Q6 → **+0.8137@Q19**, cert +0.5423@Q17 | **TOWARD** | not a kill (sign restored) |
| `eps_s/policy_rate_ann_pp` | LOBE-ORDER→'' | 1→1 | 0.9474 | +0.2060@Q29 → **−0.2115@Q9**, cert −0.3615@Q12 | **TOWARD** | not a kill; row 1.3 leg RESTORED (58 % of cert) |
| `eps_s/policy_rate_qtr_pp` | LOBE-ORDER→'' | 1→1 | 0.9474 | +0.0515@Q29 → **−0.0529@Q9**, cert −0.0904@Q12 | **TOWARD** | not a kill; restored |
| `eps_wdr/RER` | INVERTED→'' | **0→1** | 0.7747 | −0.0042@Q19 → **+0.0248@Q15**, cert +0.0195@Q11 | **TOWARD** | not a kill (127 % of cert) |

Whole-table `t1b` sweep `D:40` — **1→0 (5)**: `eps_ustar/exports_pct`, `eps_ustar/RER`, `eps_pop_bar/RER` (the three kills above); plus **`eps_c/RER`** (LOBE-ORDER→INVERTED, ratio 0.5817, +0.0121@Q29 → +0.2378@Q11 vs cert −0.0240 — **no argmax sign flip**, 10× further wrong in magnitude) and **`eps_g/RER`** (LOBE-ORDER→INVERTED, ratio 0.9887, +0.0094@Q26 → +0.1320@Q13 vs cert −0.1276 — **no argmax sign flip**) `D:45,53`. Both are ruled by L34A's reading of 3(b) applied symmetrically — *3(b) is a qualification on a head sentence whose subject is "a flip"; with no flip there is nothing for it to exempt, and nothing for it to kill* — so **NOT clause-3 kills**, but they are precisely **R14(ii)'s object, now with an INVERTED label and an AWAY-in-magnitude argmax**: referred, not ruled. **0→1 (3)**: `eps_pibar_au/RER`, `eps_wdr/RER`, `eps_tot_perm/unemployment_rate_pp` — all improvements.
**Clause 3 is TRIPPED on `eps_pop_bar/RER` and `eps_ustar/RER` (two of row 1.3's five sign-LICENSED legs) and on `eps_ustar/exports_pct`. I do not argue past it.**

**4 — TRIPPED (STOP) on the printing obligation.** §3 v3 declared C1–C18/C-D1/C-W1-3 **MANDATORY-PRINTING** precisely because L34A did not print them; **C5, C8, C17, C18, C-W1/W2/W3, C1, C2, C3, C6, C7(3.1/3.2 half) did not print** `D:84`. Under L34A's narrower reading ("no control declared a failure") this would be NOT TRIPPED; the verdict does not turn on it, since clause 3 is tripped. No control that ran reported a failure.

**5 — NOT TRIPPED.** `CHECK H: PASS`, all three residual-free identities clean and absent from the flagged list, ZIMIC ceiling 4.708e-01 unchanged `D:88`.

**ADDENDUM (verifier read (b)) — two corrections to clauses 1 and 2 above; the body stands, these two supersede:**

## (1) CLAUSE 2 — my "two leavers not printed" was WRONG. I own it; it repeats L34A's defect (1).
The INSIDE lists **are** printed: `dd_twin/L34C_equiv.log` (18 rows) and `dd_twin/L35B_equiv.log:1394` (17 rows) [stated, verifier]. Diffed by certificate value: **4 ENTRANTS / 5 LEAVERS**, net −1 ⇒ 18 → 17. Three of my four "candidates" were **never INSIDE**; `eps_pop_bar/RER`, `eps_ustar/RER` and `eps_ustar/exports_pct` were DEFECT/ATTRIBUTED before the stage, so my inference invented a transition that did not occur.

| move | leg | verdict after | host | mechanism |
|---|---|---|---|---|
| ENTER | `eps_i/business_investment_pct` | INSIDE 1.058× (`D:48,66`) | ib_nm | the rlong channel's deeper RER (−1.0368 @Q8, `D:47`) reaching investment via deflators — **ATTRIBUTED** |
| ENTER | `eps_i/dwelling_investment_pct` (`L35B_equiv.log:1075`) | INSIDE | housing | same deeper RER through the dwelling deflator; consistent with S3 UNPORTED housing 4→3 (`D:94`) — **ATTRIBUTED** |
| ENTER | `eps_s/unemployment_rate_pp` (`:627`) | INSIDE | employment | the FX block's new persistence on the monetary shock (R0 `s_gap` peak −1.0368 @Q8 vs −0.5968 at L34A) feeding activity → unemployment — **ATTRIBUTED [inferred, mechanism named, not decomposed]** |
| ENTER | `eps_s/cpi_inflation_yy_pp` (`:636`) | INSIDE | prices | the retired pinned DEFECT of `D:93`; FX→`AU_PI_M`→`AU_PI_C` with the deeper, more persistent `s_gap` — **ATTRIBUTED** |
| LEAVE | `eps_c/exports_pct` (`:523`) | DEFECT | exports | flip #1 of the twelve (−0.0672@Q1 → +0.1382@Q13 vs cert −0.0681, `D:27`); the rlong RER path through the exports FX legs — **ATTRIBUTED** |
| LEAVE | `eps_s/gdp_pct` (`:568`) | ATTRIBUTED(unported:imports) −1.4300 @Q5 | imports | the deeper monetary RER moves imports, an UNPORTED block (S3 imports 3→4, `D:94`) — **ATTRIBUTED** |
| LEAVE | `eps_s/exports_pct` (`:613`) | ATTRIBUTED(unported:exports) −4.1360 @Q4 | exports | same RER path at ≈0.66 %/% (M3's gain, `Q:115`); S3 exports 4→5 (`D:94`) — **ATTRIBUTED** |
| LEAVE | `eps_pibar_au/gdp_pct` (`:662`) | ATTRIBUTED(unported:ib_nm) +0.9310 @Q20 | ib_nm | the R8 leg's own +1.2695 @Q16 RER path (`Q:34`) propagating to GDP through an unported IB chain — **ATTRIBUTED** |
| LEAVE | `eps_tot_perm/cpi_inflation_qtr_pp` (`:1363`) | ATTRIBUTED(unported:pQ) +0.2103 @Q1 | pQ | S3 pQ 2→3 (`D:94`); the ToT shock's price path through an unported pQ leg — **ATTRIBUTED** |

**Clause 2 verdict, restated: NOT TRIPPED, and now on printed evidence, not inference.** All nine INSIDE transitions and the TOTALGAP +1 (`eps_i/gdp_pct` ATTRIBUTED→DEFECT, `D:49`) are attributed to a named host and mechanism; **none is UNATTRIBUTABLE**. Check Z 43→56 stands as adjudicated (12 of 13 named; the 13th is the digest's S7 formatting gap, `D:99`). My earlier "the per-leg verdict transition must be PRINTED before any re-land" is **withdrawn — it was already printed and I did not read the log**; the standing requirement is instead that an adjudication read `*_equiv.log` directly rather than reconstruct verdict transitions from `diff_legs` ratios.

## (2) CLAUSE 1 — the FX_Q1_POS_PIN ratchet was **NOT MEASURED**, not "not tripped".
SCRIPT 1's anchor edit had already commented out L34C's two live rows (`fx_q1_pos_pin.txt:18-19`: R0 −4.124619e-02, PF −4.125805e-02, "HOLDS" at `L34C_pf.log:7217`) [stated, verifier], so the reader found 0 live R0 rows and wrote "first" pins (`D:65`). **Had the rows been live, the ratchet FIRES at both sites by the reader's own arithmetic**: `monetary_irf.m:415` / `pf_monetary_irf.m:335` set `fx_ok=false` when measured > pinned + tol, and measured R0 +2.506e-06 and PF −1.7576e-03 both exceed −0.0412 + 2e-9 [stated]. So: **clause 1 is NOT MEASURED against the FX_Q1_POS_PIN ratchet** (it remains NOT TRIPPED on every other leg — PILOT, BGP, PF own-rates, the five `fx_ok` sites, `rb3a` K7-preview). This is not an "instrument regression" in the sense I wrote it; the substantive fact is structural: **a ratchet pinned at L34W on the CONTEMPORANEOUS-10y model's Q1 (−0.0412) cannot be passed by ANY lagged-10y stage without a hand re-pin**, because row 3.1 removes the contemporaneous channel that produced −0.0412. That is a ruling question inside R10-P's scope; I name it and do not answer it: **R17 (the principal's) — the FX_Q1_POS_PIN's first re-pin on a lagged-10y battery: by adjudicated re-pin with the reason recorded, or by a re-derived tolerance?** I re-pin nothing and rule nothing. **P6 and P17 as written were incompatible with the L34C pin state** — both predicted a re-pin at the measured value, which the ratchet as written forbids without adjudication; their verdicts in §1 stand as scored, with that incompatibility now recorded as a spec defect, mine. The L35R restore of the two live rows is **correct and must not be skipped**.
**Re-land condition (c), added:** R17 answered (or an adjudicated re-pin with its reason written) before any battery that lands a lagged 10y, else clause 1 is unmeasurable at Q1 on that battery.

## 4. VERDICT: **REVERT** — restore battery **L35R** from `snapshot_pre_3_1_3_2_3_3/`
Clause 3 as written, on three AWAY argmax flips carrying a `t1b_sign_ok` **1→0** with an **INVERTED** label — the §1.-299 refinement's own kill trigger — two of them on row-1.3 sign-licensed legs. No exemption in §4 reaches them (R8 is empty; the fragile path requires ratio ≥ 0.95 and they are 0.6466 / 0.6614 / 0.9017). Restore must also **re-instate L34C's two live `FX_Q1_POS_PIN` rows** that SCRIPT 1's anchor edit turned into comments `[V3]` — a ratchet must not be widened by deletion.

**FINDINGS THAT SURVIVE (measurement, not model — a re-land keeps all of them):**
1. **The R8 leg is PAID at 138.2 % of certified, sign CORRECT, at the certified quarter = argmax**: +1.269535 vs +0.918572 @Q16, inside the pre-stated [+0.45,+1.60] `Q:34,68`.
2. **R13-P's channel attribution is CONFIRMED by its own falsifier not firing**: twin shares @Q16 lag 77.4 % / rlong 21.8 % / pi 3.8 % / uip −3.0 % against production's 76.7 / 24.0 / −0.5 / −0.1 `Q:61-65`; the self-test drops the rlong leg by exactly −0.2768770 `Q:41`. The carrier is `alpha_s_rlong`, not `alpha_s_uip·pv_i_uip`.
3. **The 10y is paid again on the 3.3 model**: +0.2058 pp @Q2 vs cert +0.2062 `D:60`.
4. **`eps_i`/IB stays INSIDE** at 1.058× `D:48,66`; **`eps_i`/RER reaches 78.5 % of certified** (9.6 % → 45 % → 78.5 %) `D:47`.
5. **The rlong bracket reproduces production's**: on `eps_g` @Q17 twin bracket +0.009433 vs production ≈ +0.00875 (8 %) `Q:94`,`[V3]`; the rlong leg twin −0.0139 vs production −0.0175, both sign-correct `Q:80`.
6. **M3's gain reading is CONFIRMED, not falsified**: 0.6595 × mean(`AU_S_GAP` Q10–Q19 = +0.074803) = +0.049333 against a measured exports Q19 +0.032112 — sign and 65 % of size `Q:115`. **The exports leg follows the RER path at ≈0.66 %/%; the defect is the RER path's sign on `eps_g`, not an exports-block sign error.**
7. **The `eps_g` uip leg's wrong sign is an UPSTREAM, ALREADY-PINNED defect transmitted by a now-correct FX block**: `AU_PV_I_UIP` is negative on `eps_g` because the twin's policy rate FALLS (cert +0.062369 @Q11 vs twin −0.016798 @Q22, pinned DEFECT "inherits the worse Taylor input `unemployment_gap_pp` → employment"), so the uip leg DEPRECIATES (+0.0206 @Q17) where production's APPRECIATES (−0.0076) `[V3]`, `Q:101,108`.
8. **The P65 §5 refusal's ground is measured GONE**: with both halves present the free coefficient on `AU_RLONG_DIFF(-1)` is −0.095 (se 1.199, t −0.08) — same sign as the ported −2.00, not the −2.74 at t −3.34 that refused the AU-half-only port `D:78`.
9. Check H clean on all three new identities; every C-Q16 identity/self-test/US-half exact `D:88`, `Q:29-41,74-87`.

**RE-LAND CONDITIONS (two, in order).** (a) **The kill legs are UNATTRIBUTED BY MEASUREMENT.** C-Q16 decomposed only `eps_pibar_au` and `eps_g`; `eps_pop_bar` and `eps_ustar` — the two shocks that killed the stage — were never decomposed. Leading hypothesis [inferred, from the spec's own §0 disclosure (iv)]: on a PERMANENT shock the twin's `AU_PI_C` deviates persistently from the CONSTANT `au_pi_ss`, and the bracket's 8.889 %-per-%/q LR gain turns that into a large permanent appreciation where the certificate has a small depreciation — the spec disclosed this risk in the **PF** direction and it bit in the **IRF** direction. **Name it M4** (new measurement row): the six-leg `AU_S_GAP` decomposition on `eps_ustar` and `eps_pop_bar`, twin and production side by side, with the `pi_dom`-vs-`AU_PV_I` split at argmax. Nothing re-lands before M4 says which term owns the −0.52. (b) **For the exports leg** the object is the `eps_g` **policy-rate sign** — the twin's Taylor input `unemployment_gap_pp` ← employment — which is upstream of the FX block and already a pinned DEFECT; the FX block is now correct and faithfully transmits it. That object is owned by the **policy/employment** blocks and has no row: **name it row 3.6 — the `eps_g` policy-rate sign object**, which parks with Phase 3 (below).

**ADDENDUM re-land conditions (supersedes the two-condition list above):** **Re-land conditions, now three:** (a) **M4** measured; (b) row **3.6**'s object owned; (c) **R17** answered or an adjudicated re-pin written. The verdict — **REVERT, Phase 3 PARKED** — is unchanged; neither correction touches clause 3.

## 5. THE PHASE RULE — **MET; PARK PHASE 3**
Three consecutive REVERTs inside Phase 3: **L31B** (row 3.1, §1.-306), **L34A** (joint 3.1+3.2+1.3, §1.-321), **L35B** (this stage). M1/M2/M3 were MEASUREMENTS and L34W/L33A were landings of Phase-4a/wall rows — neither breaks the run, and no Phase-3 stage landed between the three [stated]. ⇒ session prompt §E: **PARK Phase 3** — ledger rows **3.1, 3.2, 3.3, 1.3 → PARKED** (snapshots `snapshot_pre_3_1_3_2/` and `snapshot_pre_3_1_3_2_3_3/` kept, both scripts kept, the L35B `.done` kept as the measurement record), **3.4, 3.5, 3.6 → PARKED-BEHIND**, and the ladder takes the next phase's unblocked rows (4a-B8 the `fx_phase` ratchet; the remaining 4a/4b rows) plus **M4** as a parked-phase measurement. R14 and R16 run in parallel and gate nothing.
**The §1.-323 emptying, on a revert.** The entry was executed by register entry and **a battery revert does not undo a register entry** — the block stays at **0 members** [stated, §1.-288's rule that membership changes only by register entry]. What the register must record: (i) §1.-323 stands; (ii) the leg is re-noted an **OPEN DEFECT** carrying BOTH numbers — the shipped model's −0.0090@Q23 and the **measured +1.269535 @Q16 (138.2 % of cert) with the carrier live**; (iii) the sign-licensed test **stands** for the next battery that carries `alpha_s_rlong`. Re-admitting the leg to the block would take a further register entry, which nothing here proposes ⇒ **no ruling is required for the default**. If the principal prefers the block re-admitted while the carrier is out of the shipped model, that is **R16 — does a REVERT that removes the carrier re-open R8 membership? (named, not ruled; a consequence of R13-P)**.

## 6. PINS
| row | old | new | reason |
|---|---|---|---|
| all ratchet pins | — | **NO EDITS** | REVERT: coverage/unit_bridges/identity_history/TOTALGAP/INSIDE/FRAGILE all revert with the battery |
| `fx_q1_pos_pin.txt` | L34C's two live rows commented out by SCRIPT 1 | **RESTORE the two live rows** (R0 −4.124619e-02, PF −4.125806e-02) | a ratchet widened by deletion is an instrument regression `[V3]`; part of L35R, not a new pin |
| `equivalence_pin.txt` R8 block | 0 members (§1.-323) | **0 members, UNCHANGED**; the leg re-noted OPEN DEFECT with −0.0090@Q23 shipped **and +1.269535@Q16 measured-with-carrier** | §1.-288: membership only by register entry |

**ADDENDUM — pin table wording fix:**
`equivalence_pin.txt` R8 block: **0 members by register (§1.-323)**; the one DEFECT line at `equivalence_pin.txt:464` is **still physically present because the file is unedited on a revert** (`D:84`). Not a contradiction and not a pin edit.
