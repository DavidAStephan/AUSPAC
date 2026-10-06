# ⛔⛔ WORKFLOW — M4: LABOUR + NOMINAL + FX, AND THE TWO REPAIRS M3 STAGE C LEFT NAMED

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 5b3065d7 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

**Invoke:** *"read and implement research/model_build/dd_twin_port/WORKFLOW_dd_twin_M4_LABOUR_NOMINAL_FX.md"*

⭑⭑⭑ **THE STANDING PROGRAMME IS `research/model_build/dd_twin_port/WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md`. READ IT
FIRST.** This opens its **M4**. Then read `research/model_build/dd_twin_port/dd_twin_irf_replication_2026-08-24/`:
`FINDINGS_M3_STAGE_C.md` (what STAGE C did, what it broke, and how it was repaired),
`DECISION_RULE_M3C.md` (the pre-registration to imitate), and `FINDINGS_M3_STAGE_B.md`.

---

## §0 STATE — verify every line before trusting it

- Repo head **`5b3065d7`**, tree **DIRTY** with M3 STAGE C, **nothing committed**.
- **Check B MEAN(LIVE) = 95.9 %**: `c` **99.20**, `pQ_nm` **88.55**, `ib_m` **100.00**.
  MEAN(RESYNC) **99.6 %**. Sign **26/26** on LIVE. `c` is at its **exact arithmetic ceiling**
  (`FINDINGS_M3_STAGE_C.md` §4).
- ⛔ **`pQ_nm` at 88.55 % is now the only LIVE block below 90 %**, and its `MISSING` list is
  `tau_GST_gap 4.84 %`, `s_gap_lag 3.46 %`, `s_gap 2.84 %`, `pibar_au 0.19 %`, `pi_m 0.11 %` —
  **four of those five are M4 work** (§2).
- ⚠ Verify the guard and battery state yourself; do not trust this line.
- ⛔ **`eps_s/consumption_pct` IS WRONG-SIGNED** (+0.650 @Q32 against a certificate −0.295 @Q6),
  landed at M3 STAGE C and **unadjudicated**. §2.2b is the probe.
- **GUARDS: B/S/V/C/L/R/T PASS; Y 1 hit PRE-EXISTING; X FAIL(2) BOTH PRE-EXISTING; Z FAIL(32).**

## §1 ⚖ THE DECISIONS STILL OUTSTANDING — the principal's, now stale by three sessions

1. **TOTALGAP 99 → 103 and INSIDE 12 → 8**, left FAILING on purpose at §1.-176. STAGE B moved
   neither; STAGE C moved neither. **The four INSIDE departures still need adjudicating
   individually.** ⛔ Do not re-pin either ratchet as a side effect of any step.
2. **Whether re-estimation opens per-phase instead of waiting for M8** (§1.-173's standing
   question).

---

## §2 THE WORK — and §2.1/§2.2 are REPAIRS, not new ports. Do them FIRST.

### 2.1 ⛔⛔ `dwelling.mod`'s LIVE `AU_IH_HAT` MULTIPLIES TWO FROZEN STATES
`AU_IH_HAT` is **cherrypicked**, so STAGE B's C7 put the four-sector BELIEF combination into the
**joint model** as the live law. There `AU_YHAT_NMK_GAP` and `AU_YHAT_DW_GAP` are **`varexo` —
frozen under a shock** `[stated: consumption_joint.mod:1167 + its varexo block]`. ⇒
**`w_qn_nmk + w_qn_dw = 0.2777` of dwelling's live income elasticity is multiplied by states that
do not move** — Check J's class, created by a change that fixed Check J's class in the belief
layer.

⚠ **And production's LIVE `ih_hat` does not read the combination at all**: `au_pac.mod:2192` reads
`ln_Leff_cyc(-1)*a_ih_y`, the exogenous trend labour supply. So the twin's live `AU_IH_HAT` is the
*belief* law doing double duty.

⭑ **The repair is the one M3 STAGE C already made for `c` (C6b) and the shape is proven:** split
the state into a BELIEF law (four-sector, what the mint sees) and a LIVE law (Zimic-renamed,
cherrypicked) that ports production's own live equation. **Check B was BIT-IDENTICAL across that
split for `c`**, which is the control that it is a live-side-only repair.
⚠ **The dwelling case is HARDER than the consumption case and must not be copied blindly:** `c`'s
live law reads `yhat_au`, and the twin's `AU_Y_GAP` *is* the aggregate gap, so the port was exact.
`ih`'s live law reads `ln_Leff_cyc`, and the twin carries `AU_ELS_L` — **which is already the
`AU_DWL_TARGET` O-target's driver.** Loading it twice may double-count. **Scope it before writing
it**, and if it cannot be written, that is a finding, not a licence.
⛔ **The other three ported target laws are CLEAN** — `AU_N_HAT`, `AU_IB_NM_HAT`, `AU_PQ_HAT` read
only endogenous states `[stated]`. **The repair is confined to `ih`.**

### 2.2 ⛔ CHECK B's `STATE` MAP HAS THE `AU_QM_GAP` DEFECT IN THREE MORE PLACES
No entry exists for `AU_S_GAP`, `AU_S_GAP_LAG` or `AU_PIBAR`, so each is counted **twice in
opposite directions** — `EXTRA` on the twin side and `MISSING` on production's. The cost of fixing
it is **measured, not guessed** (`FINDINGS_M3_STAGE_C.md` §3): the rows become `INERT` wherever
production's `|h| ≥ H_FLOOR` — `ih` `s_gap` +3.35e-4 and `s_gap_lag` −4.81e-4, `ib_nm` `s_gap_lag`
+1.46e-4 — each failing the Check B ratchet on a DORMANT-RESYNC block and each needing an
`EXPECTED` verdicts row naming M4. ⭑ **So it should land WITH §2.3, which is what pays it**, not
before.

### 2.2b ⛔⛔ **THE OPEN QUESTION M3 STAGE C HANDS OVER: WHY DOES THE CORE MIGRATION INVERT `eps_s/consumption_pct`?**
Measured, four trees, `FINDINGS_M3_STAGE_C.md` §7.5: baseline −0.660 @Q10 → **C1–C5 alone
+0.650 @Q32**, and neither amendment moves it materially. **A verified port inverted a tier-1
sign.** ⭑ **The probe is cheap and decisive and should be M4's first act**: four of the six states
`c`'s expectation newly loads (`AU_YHAT_NMK_GAP`, `AU_YHAT_DW_GAP`, `AU_G_GAP`, `AU_S_GAP_LAG`)
are **`varexo` in the joint model** and therefore identical in the shocked and unshocked runs — so
they **cannot** contribute to an IRF difference. That leaves **seven candidates**: the newly-loaded
`AU_QM_GAP`, `AU_YHAT_US`, `AU_DPCOM`, and the changed loadings on `AU_Y_GAP`, `AU_U_GAP`,
`AU_PI_GAP`, `AU_I_GAP`. **Zero them one at a time in the host's expectation and read the leg.**

### 2.3 THE MILESTONE ITSELF — `pi_m`, the VA deflator, and `a_n_rw`
Standing programme §6 item 4. `belief_core_decl.inc:11` names `pi_m` as the M4 blocker, and it is
the **single** object that unblocks the whole FX belief chain: production's
`var_pi_m` → `beta_pc_m*(pi_m(-1) - pibar_au(-1))` → `pi_au_gap` is the ONLY route by which
`s_gap`, `s_gap_lag` and `pibar_au` carry any weight `[stated: aux_consumption.mod:216,:192]`.
⇒ **emitting `pi_m` into the core is what makes §2.2's three states real rather than inert**, and
it is worth `s_gap_lag 3.46 % + s_gap 2.84 % + pibar_au 0.19 % + pi_m 0.11 %` of `pQ_nm` and
`0.42 %` of `c`.
⚠ `au_pac.mod:3056` is a **two-way weighted composite** — read it before assuming a shape.
⛔ **`piQ` is a `DATA:` blocker, not an M4 one** (the non-mining VA deflator; the twin's `AU_PQ` is
`au_cpi`, `build_dbase.m:57`). Do not proxy it.

---

## §3 SMALLER ITEMS, EACH INDEPENDENT
1. **`c`'s `AU_PI_GAP` at 0.27×** is the only `scale` row left in `c` and it moved the WRONG WAY at
   both STAGE C stages (0.34 → 0.33 → 0.27). It is **0.344 % of the block**, so it cannot move
   REPRODUCED much — but it is unexplained, and it is the MIRROR of §3.2: everything else is
   ~1.28× too STRONG while this is ~3.7× too WEAK.
2. ⭑ **NINE ROWS IN `c` LAND AT THE SAME 1.27–1.28×.** A uniform factor across the whole gap block
   is not a per-leg coefficient error. `[inferred]` the candidate is the **disclosed
   `b_yhat_nm → AU_Y_GAP` substitution** (production's is the NON-MINING gap, the twin's the
   AGGREGATE). **NOT CLAIMED** — no test in STAGE C separates it from a discount or host-chain
   difference. **Designing that test is a good first probe**, and it may be cheap: the same
   uniform factor should appear in `pQ_nm` and `ih` if it is the substitution.
3. **The tracked twin model object was committed ONE BUILD STALE** at `5b3065d7` — its stamp says
   `mod_sha1 e7700e96…` while the committed `consumption_joint.mod` hashes to `c0e0cd69…`
   (`FINDINGS_M3_STAGE_C.md` §8). **Nothing checks a stamp against the file it stamps**, and the
   staleness propagated into a driver's §0 as the twin's identity. A `--check` leg on
   `export_twin_model_object` or a Check V section closes it.
4. **Check Y's `fiscal.m:36` hit** has been carried, unadjudicated, for four sessions.
4b. ⛔⛔ **CHECK X HAS BEEN FAILING AND UNREPORTED FOR AT LEAST TWO SESSIONS.** §1.-176/-177 and the
   M3C driver all list the guard set without it. `S3 AU_DPOP_BAR` (employment's) and `S4` — whose
   pin says `n=100` while the count was **113 at `5b3065d7`** and is **125 now** (the 12 added by
   M3 STAGE C are all accounted for, `FINDINGS_M3_STAGE_C.md` §7.3a). **The pin was deliberately
   NOT raised.** ⭑ **Add X to the guard list you report, whatever else you do** — a guard nobody
   runs is worse than one that fails.
5. **`PORT_SPEC_c.md`'s `res_c_*` rows in `claim_names_pin.txt`** now carry a reason that is wrong
   in the other direction ("does not exist YET" — they existed then and do not now). A
   `[superseded]` correction in the spec, not a pin edit.

## §4 WHAT IS **NOT** IN THIS STEP
⛔ **The `AU_Y_GAP → yhat_nm` SUBSTITUTION REMAINS.** M3 fixed the *distribution* three times over
(core, `var_ih`, `var_yh`). Retiring the substitution needs a genuine **non-mining market VA
series** and is a `DATA:` question nobody has scoped. **Do not claim it.**
⛔ **No re-estimation** (§1.-136; that is M8).

## §5 HOW TO RUN IT
```
zsh dd_twin/run_block_check.sh <block> <tag>    # block -> build_joint -> Check B, <1 min
zsh dd_twin/run_step.sh <tag>                   # the full battery, ~15 min
python3 dd_twin/aux/nc_m3c_control.py           # M3C's equal-gaps control, still re-runnable
python3 dd_twin/aux/regen_prod_h.py --validate  # the comparator's own control, MATLAB-free
```
⛔⛔ **`consumption` IS HEAD-OF-CHAIN AND `run_block_check.sh consumption` IS INVALID.** It saves
`data/dbase_updated.mat` from `dbase.mat`, so running it alone drops every later block's series.
**Use `run_pilot.m`** (README P49 trap 1). STAGE C hit this and it is why its runs are pilots.
⭑ **`build_joint` must run before Check B is read** — Check B reads the JOINT model.
⭑ **A shared-file change means EVERY core block must be re-run before Check B is read.**

## §6 THE TRAPS THESE THREE SESSIONS PAID FOR — read before touching anything
1. ⛔⛔⛔ **A CHERRYPICKED TARGET LAW IS A LIVE EQUATION, AND THE BELIEF FORM DOES NOT BELONG IN
   IT.** M3 STAGE C's C6 put production's four-sector BELIEF `var_yh` into the joint model, where
   two of the four states are `varexo` — routing 27.8 % of the live income channel through states
   that do not move. ⭑ **Ask of every ported target law: is it cherrypicked, and are the states it
   reads ENDOGENOUS in the joint model?** §2.1 is the same defect still live in `dwelling`.
   ⚠⚠ **AND DO NOT INHERIT THE CAUSAL CLAIM THAT WAS ATTACHED TO THIS TRAP AND WITHDRAWN.** I
   first published this routing as the mechanism of STAGE C's `eps_s/consumption_pct` sign
   inversion. **Measured: it is not.** Removing the routing left the leg wrong-signed, and the
   inversion is C1–C5's — the core migration itself (`FINDINGS_M3_STAGE_C.md` §7.1a/§7.5). **The
   routing is a real defect worth fixing on its own terms; it is not the cause of that leg.**
2. ⛔⛔ **PRODUCTION OFTEN HAS TWO LAWS FOR ONE STATE — THE COMPANION'S AND THE LIVE ONE — AND
   THEY DIFFER BY DESIGN.** `yh_ratio_hat`: belief `aux_consumption.mod:227-228` (four-sector),
   live `au_pac.mod:2137` (`yhat_au`, one aggregate). **Read BOTH before porting either.** The
   Zimic rename idiom exists for exactly this and this block now uses it three times.
3. ⛔⛔ **CHECK B CANNOT SEE AN IRF REGRESSION, AND TOTALGAP CAN HIDE ONE.** STAGE C raised `c`
   from 83.30 to 99.20 % *while inverting a tier-1 leg*, and **`TOTALGAP` and `INSIDE` were BOTH
   UNCHANGED** across the change. ⭑ **DIFF THE LEG VERDICTS, NOT THE TOTALS** — one leg of 136
   moved and no aggregate showed it. The helper is four lines over
   `dd_twin/parity/equivalence_legs.csv` against `git show HEAD:` of the same file.
4. ⛔ **A REGRESSION THAT ARRIVES INSIDE A NET IMPROVEMENT IS INVISIBLE TO A RATCHET.** §2.1's
   defect landed at STAGE B, whose battery moved DEFECT 31 → 29. Nothing pointed at it.
5. ⛔ **CONSUMERS READ PARAMETER NAMES.** Retiring `a1_i` aborted the first STAGE C pilot at
   `monetary_irf.m:491`, and `phase_probe.m` carried the same stale name and would have printed
   `NOT FOUND` **SILENTLY**. **Grep every retired name across `parity/`, `probes/`, `gates/`
   before running** — only one of the two failed loudly.
6. ⛔ **A `...` CONTINUATION LINE IS NOT A PLACE FOR A COMMENT** (`pe_eval_names.m` says so in
   capitals). I did it anyway inside the §6.5 fix and caught it only by re-reading the edit.
7. ⭑ **A CONTROL MUST SURVIVE THE CHANGE IT AUTHORISES.** `nc_m3c_control.py`'s L4 leg checked
   disclosure sentences that the migration then deleted **by design**, so it would have failed for
   its own reasons on the second run. It now accepts either wording. **Write the post-change form
   into the control before you run it.**
8. ⭑ **CLASSIFY FROM THE EQUATION THE INSTRUMENT READS, NOT FROM THE NAME OR THE OTHER LAW**
   (§1.-177(3), and §6.2 above is the same lesson from the live side).

## §7 NON-NEGOTIABLES
Production (`dynare/`) is **READ-ONLY and never re-run**. **Do NOT re-estimate during the port**
(§1.-136; that is M8). **Do NOT substitute an object for a missing one** — a missing object is a
`DATA:`/milestone blocker and the block stops. **Pre-register before editing** (P3.a), with a
control that runs BEFORE anything is scored and that is shown to FAIL on a negative control.
Comparator bands are WARNINGS; gate walls BLOCK. Mark claims `[stated]` / `[inferred]` /
`[assumed-absent]`. **Record a kill as fully as a landing, and report what got WORSE as
prominently as what improved. When a measurement refutes something you published, WITHDRAW IT IN
THE RECORD.** **Never commit, push, branch or stash unless the user asks.**
