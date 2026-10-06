<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 073be762 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-05 -->
<!-- BEFORE triple (L33A): endo 372 (aux 66) | exo 122 | param 738 | mod_sha1 6d584195df63 | TOTALGAP 107 / INSIDE 18 | coverage 157/377 | Check Z 43 -->
<!-- snapshot: snapshot_pre_3_1_3_2/ (files listed in §5, NOT yet taken -- taken AFTER L34W, before this stage's apply script runs) -->
<!-- inputs: STAGE_SPEC_3_1_3_2_JOINT_v2.md; ADJUDICATION_3_1_L31B.md; PREREG_3_1_AU_PV_I.md +A1/A2; register §1.-288, §1.-306, §1.-317, §1.-319; PROVISIONAL_RULINGS.md R10-P/R3-P -->

# PREREG — LADDER ROWS 3.1 + 3.2 (+ Part D = row 1.3), ONE JOINT STAGE

## §0 THE OBJECT

**Two facts since the spec was written, folded in here (STOP conditions checked, none fired):**
1. **R10-P is APPLIED and LANDED on its own token `L34W`** (register §1.-319; `apply_r10p_wall.py`,
   SCRIPT 1, ran first, alone). All five `fx_ok` sites now read the window form
   (`min(irf_s(1:12))<0 && mean(irf_s(1:12))<0 && trough<=12 && twin_s_peak<0 && positives
   confined to Q1`). **This script (SCRIPT 2) does not touch those five predicate lines** — its
   own edits to `monetary_irf.m`, `rkb_channel_probe.m`, `fragility_probe.m`, `build_joint_mce.m`
   are attribution text and a retired-parameter name list, disjoint from the wall.
2. **M2 measured the R8 leg's certified channel: `alpha_s_rlong`** (the UIP leg's own
   contribution at Q16 is ≈ −5e-06, negligible against the certified +0.9186). Ruling **R13 is IN
   PROGRESS**; absent its register entry, the **default per clause 3 (§4 below) holds: the R8
   block stays IN FORCE at this stage**, and `eps_pibar_au/real_exchange_rate_pct` is scored
   **SIGN-NOT-LICENSED**, not a kill (P7). F2's sign claim is refined, not reversed, by M2:
   `i_gap = i_au − ibar` on `eps_pibar_au` is **negative Q1–Q12, positive from Q16** — the UIP
   leg's own sign therefore differs across the window, but the certified peak is at Q16 (positive
   `i_gap` there), so F2's conclusion (this leg alone does not carry the certified channel)
   **stands unchanged**.

**Base conventions in play** — production `s_gap` FRACTION vs twin `AU_S_GAP` PERCENT (100×log);
production `pv_i`/`pv_i_uip`/`i_gap`/`pi_*` PERCENT/q; `u_gap` production FRACTION vs twin pp;
`yhat_us` production FRACTION vs twin PERCENT; `dln_pcom` production PERCENT vs twin `AU_DPCOM`
FRACTION; `AU_S_BAR` on `au_pcom_norm`. `AU_PV_I` SS = 0 (deviation form, `ibar` passthrough);
`AU_PV_I_UIP` SS = 0 (no anchor, `build_pv_var.m:42`).

**Provisional rulings this stage depends on:** `R10-P` §1.-319 (ADOPTED, ABOVE, landed L34W —
Q1-only relaxation of `fx_ok`, `twin_s_peak<0` load-bearing); `R3-P` (ADOPTED §1.-312, unrelated
to this stage's own arithmetic but part of the twin's current structure); `R13` (**PENDING** —
the R8 block's status at this stage; M2's measurement above is its evidence, not its verdict; the
default in clause 3 below is what actually governs THIS stage absent a written entry).

### Part A — `AU_PV_I` (VERIFIED at L31B; carried VERBATIM from `STAGE_SPEC_3_1.md` §0/§1)
Production `au_pac.mod:2821-2825` (`PVMODE_i == 0`), `h = (1-κ₁₀)e'_{i_gap}(I-κ₁₀Φ)^{-1}Φ`,
κ₁₀ = 0.97. Fourteen twin terms, five bridges (`/100` on `AU_S_GAP`, `AU_S_GAP_LAG`, `AU_U_GAP`,
`AU_YHAT_US`; `*100` on `AU_DPCOM`), two deviation forms (`AU_IBAR - au_iss_dom`,
`AU_PI_M - au_pi_ss`), `piQ` dropped (0.00028 % of Σ|coef| = 7.652254). **Measured at L31B:
+0.2058 pp @Q2 vs certified +0.2080; `AU_I10Y_GAP(Q1) = 0` exactly; PF all OWN; Check H clean.**
Regressor END dates: `AU_U_GAP`, `AU_PI_M` end 2025Q4; every regressor at (−1) ⇒ history finite
through 2026Q1.

### Part B — `AU_PV_I_UIP` (NEW; production `au_pac.mod:2864`, `PVMODE_iuip == 0`)
Same construction, `beta_uip = 0.92`, weight `(1-beta_uip)`, flow selector `e_{i_gap}`, **no
anchor**, MINUS `h_us = wt·e_us'((I-βΦ)^{-1} - I)` (`e_us(pi_us_gap)=e_us(yhat_us)=0.5`,
`build_pv_var.m:69-74`), PLUS one contemporaneous REALISED term `-0.08*(i_us - ibar_us)` (`:75`).
**Sixteen production terms; the twin writes fifteen** (`piQ` dropped, 0.00026 %). Σ|coef| =
11.133936; WRITTEN 99.99974 %. Full regressor table: STAGE_SPEC_3_1_3_2_JOINT_v2.md §0 Part B
(reproduced byte-for-byte in the .mod comment, apply script A9).

**Declarations:** row 3.2 adds only `AU_I_US`, `AU_IBAR_US`, `AU_PI_US_GAP` beyond row 3.1's set,
and all three are already `var` in `financial.mod:85,87,89` — no declaration edit is owed. The
seven belief-core/frozen states AU_PV_I needs (`AU_G_GAP`, `AU_YHAT_NM`, `AU_QM_GAP`,
`AU_YHAT_NMK_GAP`, `AU_YHAT_DW_GAP`, `AU_U_GAP`, `AU_PI_M`, `AU_DPCOM`) ARE declared by this
stage's script (folded into A1, since the tree is currently fully reverted from row 3.1).

### Part C — the re-pointed UIP leg, and the ×100 bridge SETTLED BY ARITHMETIC
`AU_S_GAP = au_s_rho*AU_S_GAP(-1) - au_s_uip*AU_I10Y_GAP - au_s_tot*(...) + au_s_pi*AU_PI_GAP -
au_s_pi*AU_PI_US_GAP + res_AU_S_GAP` becomes `... - au_s_uip*(100*AU_PV_I_UIP) ...`, `au_s_uip`
RE-PORTED from the compiled 0.3400358480 (P64 calibration) to `pprod('alpha_s_uip') = 0.0185`.
`dyn_ols` parse precedent: `AU_RKB_GAP`'s live OLS carries `au_rkb_rpk*(AU_RP_K/100)` — a
parameter × (numeric × variable) inside a fixed term parses; `100*AU_PV_I_UIP` is the mirror
form. `au_s_uip` RETIREMENT stated exactly: NOT removed, NOT set to 0 — re-ported to 0.0185, and
`financial.m`'s `uip_free`/`P64OBJ`/`uip_cal` block is DELETED entire.

### Part D — row 1.3's `au_s_pi` ×100 bridge (T1), in the SAME stage — under R10-P(b), NOW LANDED
`au_s_pi = pprod('alpha_s_pi') * S_BRIDGE` (`S_BRIDGE = 100`, hoisted from its original
declaration point so `au_s_pi`'s earlier-executing port can read it — the ONE declaration, never
re-typed). Q1 arithmetic (M1): `s_gap(1) = au_s_pi·a/(1 - au_s_pi·g)` ⇒ **+4.4295e-03 %** with
Part D, **+4.17e-05 %** without. Production's own `s_gap(Q1)` on `eps_i` is **+3.735e-05 %**
(REGIME=0 only).

### Part E — THE R8 BLOCK: EMPTYING DEFERRED TO R13; DEFAULT IS "IN FORCE" (see §0 above, updated)
v1's mechanism ("a +1 pp target raises `ibar` faster than `i_au`") is FALSIFIED (F2): production's
`ibar` has no `pibar_au` loading. M2 (production-side probe) measured the certified channel is
`alpha_s_rlong` (row 3.3), not `alpha_s_uip·pv_i_uip` (this leg's own Q16 contribution ≈ −5e-06).
**Absent a written R13 entry, the R8 block IS IN FORCE at this stage** and the
`eps_pibar_au/real_exchange_rate_pct` flip is SIGN-NOT-LICENSED, not a kill.

### NOT CHANGED
Belief FORMS (mint files stamps-only; Check F frozen set); `alpha_s_rlong`, `alpha_s_nfa`,
`s_bar` (3.3); `AU_TP_GAP`/`AU_CP_GAP` into `AU_I10Y_GAP`; `FIN_DEFAULT = false`; `beta_uip`,
κ₁₀ READ; `au_s_rho`, `au_s_tot`, every OLS range; block ORDER; `dynare/` READ-ONLY; the five
`fx_ok` predicate lines (SCRIPT 1's, landed already on L34W). No coefficient tuned toward any
band.

## §1 THE CHANGE
See `apply_3_1_3_2_joint.py` (SCRIPT 2) for the anchor-by-anchor edit list — `financial.mod` A1
(var decl + A1b varexo fold-in), A2-A4 (retire au_i10y_i0/i1, re-point au_s_uip's placeholder),
A5-A7 (AU_I10Y_GAP restated, AU_PV_I 14-term literal), A8/A8b (AU_S_GAP's UIP leg re-pointed +
stale comment restated), A9 (AU_PV_I_UIP 15-term literal); `financial.m` B1 (retire EH-weight
assignment), B2 (the combined AU_PV_I + AU_PV_I_UIP history block, placed AFTER `dbase.AU_I_US`
at :310 — the v2 correction over row 3.1's own ADDENDUM A1), B3 (Part D's `au_s_pi` edit +
`S_BRIDGE` hoist), B4 (`port_s` gains `au_s_uip`), B5 (the joint OLS drops `au_s_uip` + C16),
B6 (the `uip_free`/P64OBJ block retired entire, C13b added), B7-B9 (report-line restatements),
B10 (the new report section: mass tables, C-D1, C14, C16), B11-B12 (comparator restatement,
cherrypick); `build_joint_mce.m` (F3, RE-APPLIED — the AU_PV_I-form pattern, message, guard,
header comment); `monetary_irf.m` (the attribution rewrite, both chains); `rkb_channel_probe.m`
(3 edits, the literal-not-parameter read); `fragility_probe.m` (1 edit, drop `au_i10y_i0`).

`--part-d` flag defaults ON (spec §4b's recommendation); `--no-part-d` is the mandatory
two-stage fallback under R10-P(c) (moot here since R10-P(b) is what landed on L34W).

## §2 PREDICTIONS
P1 endo 372→374 (aux 66) | exo 122 | param 738→736; mod_sha1 changes.
P2 compiled: 14-term AU_PV_I, 15-term AU_PV_I_UIP, AU_I10Y_GAP=AU_PV_I+res_AU_I10Y, AU_S_GAP with
`-au_s_uip*(100*AU_PV_I_UIP)`; au_i10y_i count 0; au_s_uip 0.0185.
P3 PILOT ALL PASS; BGP 0.013/0.022/0.020; mints stamps-only.
**P4** eps_i/10y +0.206 pp @Q2, band [+0.185,+0.215] — already HIT at L31B (+0.2058).
P4a AU_I10Y_GAP(Q1)=0 and AU_PV_I_UIP(Q1)=0 EXACTLY on every twin shock.
**P5** eps_i/RER peak −0.45±0.25 @Q4-Q9 (with Part D, −0.50±0.25) vs today −0.1269 @Q8, cert
−1.3202 @Q8.
**P6** (clause 1) irf_s(1) = +4.43e-03 with Part D at %.3e, EXACTLY M1's arithmetic. fx_ok TRUE
under R10-P(b) (LANDED L34W): min<0, mean<0, trough≤12, twin_s_peak<0, positives confined to Q1.
fx_strict printed FALSE.
**P7** (the R8 leg, UPDATED per M2) eps_pibar_au/RER: twin stays NEGATIVE at Q16 (predicted −0.05
to −0.60 with Part D); t1b_sign_ok 0→0, label stays T1:INVERTED. **Under R8-IN-FORCE (the
default, absent R13) this is SIGN-NOT-LICENSED, re-noted with its numbers, NOT a kill.** M2
measured the leg's own Q16 contribution ≈ −5e-06 against the certified +0.9186 — the certified
channel is alpha_s_rlong (row 3.3), confirming F2 rather than falsifying it.
P8 (row 1.3's five legs, Part D) stay sign-correct per §1.-280(3).
P9 eps_g/RER restored and strengthened (t1b_sign_ok stays 1) — a flip to 0 REVERTS on clause 3(b).
P10 eps_i/business_investment_pct back to L31B's 0.916× of certified.
P11 ≥120 of 145 legs move.
P12 (clause 1) PF every host OWN.
P13 Check H: two new residual-free rows CLEAN ~1e-15; ZIMIC AU_IB_NM_TARGET UNCHANGED.
P14 coverage 157→159; i_10y_eh stays SUBST; i_10y stays PARTIAL; s_gap PARTIAL.
P15 Check BR +11 rows; au_s_pi T1 row OPEN→EXPECTED [Part D].
P16 TOTALGAP 107±6 / INSIDE 18±4, every move ATTRIBUTED.
P17 FX_Q1_POS_PIN already written by SCRIPT 1 (L34W); this stage's measured irf_s(1) is compared
against it, not re-written by SCRIPT 2.

**P4b — THE FRAGILE PAIRS.** `eps_g/unemployment_rate_pp` and `eps_g/unemployment_gap_pp`, ratio
0.977521, t1b_sign_ok=1. Watched, not fragile: `eps_g/RER` (P9), `eps_pibar_au/RER` (sign_ok 0,
P7). Under the refined 3(b) an INVERTED label kills only if t1b_sign_ok changes 1→0.

## §3 CONTROLS
C1 (RE-SPECIFIED): RUN2 (au_s_uip=0) AU_S_GAP(1) = au_s_pi·(AU_PI_GAP(1)−AU_PI_US_GAP(1)) to
1e-9; first/last finite date of all 29 regressors (14+15, not deduplicated) + AU_I_US
carried-forward count/dates.
C2 whole-series law sweep, both laws, every finite index, 1e-12, NaN pattern asserted.
C3 sd(AU_PV_I)∈(0.02,3), sd(AU_PV_I_UIP)∈(0.05,6).
C4 no OLS moved; both new states finite over rangeRKB.
C5 (RE-SPECIFIED, `c5_phi_recompute.m`): recompute Φ + both h-vectors from `build_pv_var.m` in a
scratch clone; assert all 29 coefficients to 1e-12 INCLUDING the deviation-form pair, parser
`\*\(?(\w+)\(-1\)`.
C6 hand evaluation of both laws at three dates, all 29 term contributions printed.
C7 bridges VISIBLE in the compiled model (word-boundary regexps); NO bridge on
`AU_PI_US_GAP(-1)` or `(AU_I_US - AU_IBAR_US)`.
C8 retirement complete: `au_i10y_i` 0 everywhere; `uip_cal|P64OBJ|uip_free` 0 in `financial.m`.
C9 the §8.1 compiled grep (`check_cherrypick.py`).
C10 `pf_termpe` own-rate lines quoted before/after.
C11 `diff_legs.py` vs `equivalence_legs_BEFORE_3_1_3_2.csv` + WHOLE-TABLE t1b_sign_ok sweep.
C12 Check B stamps-only; Check F frozen set unchanged.
C13a `assert(pval('au_i_ss')==pval('au_iss_dom'))`; C13b
`assert(pval('au_s_uip')==pprod('alpha_s_uip'))`.
C14 THE Q1 DECOMPOSITION: the four coefficients (`au_s_uip`,`au_s_pi`,`au_s_rho`,`au_s_tot`)
feeding it are printed/asserted in `financial.m`'s report (B10); the simulated `irf_s(1)` itself
is measured in `parity/monetary_irf_report.txt` at battery time, per M1's pre-registered
arithmetic (P6) — `financial.m` builds history and ports parameters, it does not run a shock.
C15 the fx_ok DIAGNOSTIC (SCRIPT 1's, already landed on L34W): `fx_strict` prints FALSE at Q1 by
the predicted amount.
C16 `dyn_ols` name resolution both ways for `au_s_uip`,`au_s_pi`,`au_s_rho`,`au_s_tot`; the
`AU_S_GAP` OLS carries exactly one estimated parameter (`au_s_rho`) — asserted inline (B5) and
printed (B10).
C17 the R8 leg's t1b_sign_ok, label, twin_at_cert_peak, both lobes, printed before/after.
C18 THE R8 LICENCE CONTROL: the register entry deciding R13 is written and cited BEFORE the
adjudication reads the leg; absent one, member count is 1, leg scored SIGN-NOT-LICENSED.
C-D1 [Part D] `au_s_pi` = `alpha_s_pi * S_BRIDGE`, `S_BRIDGE` asserted ==1.00e2 to 1e-12.
C-W1/W2/W3 [SCRIPT 1, already run on L34W] — not this script's to re-run.

## §4 KILL CLAUSES — WRITTEN BEFORE THE BATTERY
1. `PILOT GATE` not ALL PASS / any BGP wall / a PF wall set regresses / any PF exhibit ABORTS /
   an own-rate REFUSAL on ANY host / `fx_ok` false in any regime under R10-P(b)'s LANDED predicate
   / `rb3a_probe` `K7-preview` ⇒ REVERT (restore `financial.mod`, `financial.m`,
   `monetary_irf.m`, `pf_monetary_irf.m`, `build_joint_mce.m`, `rb3a_probe.m`, `fragility_probe.m`,
   `convention_irf_probe.m`, `rkb_channel_probe.m` from `snapshot_pre_3_1_3_2/`; full restore
   battery). Widening the wall inside the stage is forbidden.
2. Check Z grows unadjudicated, or TOTALGAP/INSIDE worsens AND is unattributable ⇒ REVERT.
3. ⛔ **Any leg SIGN-FLIPS AWAY from its certificate ⇒ REVERT** (on a net-positive count too),
   with these pre-registered qualifications — **both sentences VERBATIM from
   `PREREG_2_4C_CG_K.md:145-146`:**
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
     licensed and a wrong sign kills.
   - **(b)** a flip `biphasic_legs.csv` labels `T1:LOBE-ORDER` with `t1b_sign_ok = 1` is pinned
     OPEN as a lobe-order switch, not a kill. ⚖ **Refined at §1.-299 (2026-09-03, carried FORWARD
     from row 2.5's revert, not applied backward): a `T1:INVERTED` label is a clause-3(b) kill
     only when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an `INVERTED` label
     whose `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path (lobe ratio ≥ 0.95), is
     the row 0.7 knife-edge class — pinned OPEN with both lobes' numbers, not a kill.**
   - **R13/R8-in-force default paragraph, VERBATIM from STAGE_SPEC_3_1_3_2_JOINT_v2.md §4:**
     "⚖ **THE R8 BLOCK'S STATUS AT THIS STAGE IS RULING R13, NOT THIS SPEC'S TO SETTLE.** v1
     asserted the block empties here; §-1 F2 falsifies its stated mechanism, and M2 measures which
     leg carries the certificate. **DEFAULT, absent a register entry: the R8 block IS IN FORCE
     for this stage and does NOT empty at it** (`equivalence_pin.txt:459`, §1.-288) —
     `eps_pibar_au/real_exchange_rate_pct` stays SIGN-NOT-LICENSED and P7's predicted negative
     value is re-noted, not a kill. **If the principal writes the emptying entry, the leg's sign
     IS licensed and P7's predicted NEGATIVE at the certified quarter is a clause-3 kill with no
     exemption** — in which case do not run the stage until R13 is decided."
     **Status at build time: M2 is DONE (channel = alpha_s_rlong); R13 is IN PROGRESS; the
     default above GOVERNS — the R8 block IS IN FORCE for this build.**
4. Any control (M1, M2, C1-C18, C-D1) fails ⇒ STOP.
5. Check H disagrees with either new residual-free identity, or the ZIMIC `AU_IB_NM_TARGET`
   ceiling moves ⇒ fix the construction, never the pin.

## §5 OUTCOME (2026-09-05, battery `L34A`; register §1.-321) -- REVERTED, restore `L34R`

| # | predicted | measured | verdict |
|---|---|---|---|
| P1 | `endo 374 (aux 66) \| exo 122 \| param 736`; `mod_sha1` changes | exactly that; `6d584195df63 -> 6ef474fb5a70` (`git hash-object` matches) | **HIT (exact)** |
| P2 | both literals compiled, `100*AU_PV_I_UIP` in `AU_S_GAP`, `au_i10y_i` 0, `au_s_uip` 0.0185 | `au_s_uip +0.0185000000`, `au_s_pi +1.0000000000` compiled (C14); C7 "five bridges visible" in both laws; 133 legs moved | **HIT** [compiled-grep line itself not quoted -- inferred] |
| P3 | PILOT ALL PASS; ranges/OLS reproduce L33A to 1e-10; mints stamps-only | no ABORT in any `L34A_*` log; terminal fixed point relres 1.133e-15 (wall 1e-10) | **HIT with gaps** -- BGP triple, mint stamps, `rangeOLS` not quoted; owed at L34B (moot on revert) |
| P4 | 10y +0.206 pp @Q2, band [+0.185,+0.215] | **+0.051449 %/q @Q2 = +0.2058 pp** vs certified +0.2062 | **HIT** (0.2 % of certified) -- MEASURED-PAYABLE, NOT PAID (reverted) |
| P4a | `AU_I10Y_GAP(Q1) = AU_PV_I_UIP(Q1) = 0` exactly | not printed; implied exactly by `eps_i/RER twin_hump = +2.5065e-06 @Q1` and the 10y peak at Q2 | **HIT** [inferred] |
| P4b | fragile set >=0.95 BEFORE = exactly `eps_g/unemployment_{rate,gap}` 0.9775 sign_ok 1 | BEFORE csv confirms exactly those two | **HIT on the pre-statement.** AFTER set is NEW: `eps_s/policy_{ann,qtr}` 0.977589 (sign_ok 1), `eps_ustar/consumption_pct` 0.960027 (sign_ok 1, new entrant), `eps_tot_perm/unemployment_{rate,gap}` 0.996494 (sign_ok 0, INVERTED, BEFORE ratio was 0.884 -- NOT pre-stated, verifier (b) correction); `eps_g/unemployment` left the set |
| P5 | `eps_i`/RER peak -0.45 +/- 0.25 @Q4-Q9 | **-0.596809 @Q8**, 45 % of certified -1.3202 (was 9.6 %) | **HIT** (inside band and window) |
| P6 (cl. 1) | `irf_s(1) = +4.43e-03`; wall TRUE; `fx_strict` FALSE | `irf_s(1) = +2.506e-06` (R0), `fx(1) = -1.503e-03` (PF); R10-P's five terms TRUE in both; `fx_strict` FALSE (R0) / TRUE (PF) | **MISS on the number (1770x), HIT on the wall.** M1's Q1 price puzzle explained: measured on the OLD model's contemporaneous 10y, now removed by this stage |
| P7 | R8 leg stays NEGATIVE at Q16 (-0.05...-0.60), t1b 0->0 | `twin_at_cert_peak +0.0515760`, sign CORRECT, t1b 0->1, label INVERTED->LOBE-ORDER | **MISS/TOWARD** -- the prediction MISSED (sign flipped, not stayed negative) but clause 3 scores the flip TOWARD; F2 is FALSIFIED by its own pre-registered falsifier; the R8 block STAYS AT 1 MEMBER regardless (§1.-320: empties at row 3.3, not here) with the admission-rationale LAPSE recorded (|twin| 0.0516 > 0.0459) |
| P8 | row 1.3's five legs no worse | `pop_bar/RER` +0.0261->+0.0765 (cert +0.0329, sign ok); `ustar/RER` +0.0266->+0.0424 (cert +0.0378); `eps_s/policy_{ann,qtr}` argmax RESTORED to the sign-correct lobe -0.1884 @Q9 (cert -0.36149), t1b 1->1; `eps_g/exports_pct` cert-quarter +0.0042->+0.0190 (4.5x further from cert -0.0578) and argmax flipped AWAY | **4 of 5 HIT, 1 MISS -- and this MISS IS THE KILL.** `eps_g/exports_pct` is one of row 1.3's five sign-licensed legs (PREREG:197-198), flipped AWAY at argmax (-0.017324 -> +0.028698 vs cert -0.057784), lobe ratio 0.6645 -- NOT FRAGILE, so the §1.-299 refinement's non-kill path does not reach it. Clause 3 TRIPPED |
| P9 | `eps_g/RER` `twin_at_cert_peak` -> ~ -0.2, t1b stays 1 | +0.0234635, t1b 1->0; argmax -0.037921 @Q6 (sign-correct, 30 % of cert) | **MISS on both halves.** Its embedded clause claim (that a bare t1b 1->0 would revert the stage) is WITHDRAWN as a mis-reading of clause 3(b), which gates on an INVERTED label that did not appear -- a §2 prediction cannot enlarge §4's kill list |
| P10 | `eps_i/business_investment_pct` back to 0.916x certified | **-2.153414 @Q10 vs cert -2.156765 @Q11 = 0.9984x, verdict INSIDE** | **HIT, better than predicted** -- MEASURED-PAYABLE, NOT PAID (reverted) |
| P11 | >=120 of 145 legs move | 133 | **HIT** |
| P12 (cl. 1) | PF every host OWN, in band | `AU_IB_NM` 0.036, `AU_IH` 0.175, `AU_PQ_NM` 0.000 -- all OWN | **HIT** |
| P13 | Check H two new clean rows; ZIMIC unchanged | Check H absent from the guard-sweep DELTA list => unchanged/PASS [inferred] | **HIT [inferred]** -- explicit numbers owed at L34B (moot on revert) |
| P14 | coverage 157->159 | 157 (pins not yet written); `check_coverage` re-runs PASS (157/377, UNADJ 0, SUM 377) | **MISS (moot)**, unchanged by the revert |
| P15 | Check BR +11 rows; T1 row OPEN->EXPECTED | `au_s_pi ... live ratio 100 : OPEN -- now satisfied` | **HIT on the measurement**; the registry note is a docs step -- BR stays FAIL(1)/OPEN by design after the revert |
| P16 | TOTALGAP 107 +/- 6 / INSIDE 18 +/- 4 | **107 / 18, both exactly at pin** | **HIT, with the CORRECT INSIDE ATTRIBUTION (verifier (b) correction):** INSIDE **enters** `eps_i/business_investment_pct` AND `eps_i/dwelling`; **leaves** `eps_pibar_au/gdp_pct` and `eps_tot_perm/cpi_inflation_qtr_pp`; `eps_i/consumption_pct` was already ATTRIBUTED in BOTH csvs. The adjudication's original attribution (`eps_i/IB` enters, `eps_i/consumption_pct` leaves) was WRONG for the reason, right on the net count; the whole 43->51 Check Z diff must be regenerated byte-exact from an archived BEFORE list, not reconstructed from notes |
| P17 | `FX_Q1_POS_PIN` written from the measured value | no live pin row written; reader parsed `#` history rows and reported BREACHED | **MISS -- instrument defect, fixed (ADDENDUM A3); re-applied on top of the L34R restore** |

**VERDICT: REVERTED (clause 3, `eps_g/exports_pct`).** Verifier read (b), fresh context, **STOP**: (1)
clause 3 IS TRIPPED as written on `eps_g/exports_pct` -- flips are scored at ARGMAX (`diff_legs.py:66`),
the leg is one of row 1.3's five sign-licensed legs and its flip is AWAY at lobe ratio 0.6645, below the
FRAGILE 0.95 threshold the §1.-299 refinement's non-kill path requires; (2) the clause-2 INSIDE
attribution was wrong (corrected at P16 above); (3) emptying the R8 block at §1.-321 contradicts the
ADOPTED §1.-320 (stays in force through the joint stage, empties at 3.3) -- the lapse is RECORDED, the
block stays at 1 member, and the twin's +0.0516 via a leg production measures at -5e-06 is a fidelity
discrepancy filed for row 3.3, not R13-P's falsifier. Orchestrator: verifier and adjudicator disagree on
LAND => **REVERT** (workflow §6); a provisional ruling overriding a pre-registered kill clause after the
measurement is the post-hoc move R13-P already rejected, so clause 3's exports-leg question is filed as
**R14** for the principal instead. Restored from `snapshot_pre_3_1_3_2/` (17 files) with the R10-P wall
(incl. the fixed `FX_Q1_POS_PIN` reader) RE-APPLIED on top; restore battery **`L34R`**. The stage's
findings SURVIVE the revert and are recorded at §1.-321 (T10/T1 MEASURED-PAYABLE, NOT PAID; the R8 leg's
sign restored but the block unchanged at 1 member; M1's Q1 price puzzle explained). New row **M3**
(pre-stage measurement, the `eps_g` exports/RER decomposition) and ruling candidate **R14** (three
halves) are filed; the recommended next stage is ONE joint 3.1+3.2+3.3 (+1.3), conditional on M3.

**Verifier read (a) (this prereg's own build, before L34A):** `STOP` -> `financial.mod` still carried the
live `au_i10y_i0`/`au_i10y_i1` lines the same diff deletes from the `parameters` list (a Dynare
preprocessor error at PILOT), caused by `apply_3_1_3_2_joint.py`'s idempotency guard treating an EMPTY
replacement as already-applied and silently skipping the deletion while still counting the anchor --
**lesson: an apply script's anchor tally is not evidence an edit landed; grep the anchors themselves
after the apply.** Fixed in the tree and in the script's `sub()` (a guard for empty replacements). Re-read:
**PASS** on items 1-10 (literals byte-equal, bridges, the P64 block deleted, history placement, Part D
hoist, the five wall lines untouched, `build_joint_mce` regex, Check MF classifier, pin history, clause-3
sentences verbatim, P4b live, snapshot 17 files, BEFORE csvs cmp-identical) -- see ADDENDUM A2 above.

## ADDENDUM A1 (2026-09-05; mid-build, before any battery run — three coordinator-directed additions to `apply_3_1_3_2_joint.py`, still dry run, anchors once, idempotent)

**(A10) `dd_twin/aux/check_mce_form.py`'s `FIN_OFF_PAT` keyed only on the pre-stage
`au_i10y_i0*AU_I_GAP` form.** After this stage, the fin-OFF (PF-of-record) `AU_I10Y_GAP` line
reads `AU_I10Y_GAP = AU_PV_I+res_AU_I10Y;` — a THIRD text shape the classifier had never seen,
and (per CLAUDE.md's "a gate report is not proof the gate ran" lesson) a guard that silently
returns `UNKNOWN` on a landed model is worse than one that was never built. Fixed by splitting
into `FIN_OFF_PAT_OLD` / `FIN_OFF_PAT_NEW`, both classifying `fin-OFF`; `derive_disk_form` now
returns `(disk_form, disk_form_detail)` and `main()` prints which sub-form matched. `FORM_A_PAT`
(`(1/\d+)\*(`) needed no change — it was already general. The SAME fix is applied to
`pf_gn_wedge_probe.m`'s `classifyMceForm` (MATLAB, same two-pattern OR, form label states which
matched). `m1_prestage_probe.m` was CHECKED (grepped at build time, asserted in the script) and
does **not** carry this pattern — no edit owed there, disclosed rather than silently skipped.
**Synthetic control** (MATLAB-free, runs at dry-run time, independent of any file on disk):
`AU_I10Y_GAP = AU_PV_I+res_AU_I10Y;` → `fin-OFF`; `AU_I10Y_GAP = (1/40)*(AU_I_GAP+...)` → `Form-A`;
the pre-stage AR(2) line → `fin-OFF` (unchanged). All three PASS.

**(A11) `dd_twin/aux/fx_q1_pos_pin.txt` — the R10-P ratchet's two live rows would BREACH by
construction.** L34W pinned the SHIPPED twin's negative Q1 (`R0 -4.1246e-02`, `PF -4.1258e-02`,
both against production's `+3.735e-05`). This stage's Part D predicts `irf_s(1) = +4.43e-03`
(positive) — a sign flip in the pinned quantity, which a RATCHET (grow-only) would score as a
false BREACH rather than the deliberate, pre-registered consequence of the stage (P6/P17). Per
spec v2 P17, the pin is RE-WRITTEN from the stage's own measured value: the two pre-stage rows are
kept as `#`-commented history with the note "pre-stage (shipped twin, L34W) — superseded at the
JOINT stage §1.-321: the stage's Q1 = the price leg alone once `AU_I10Y_GAP(Q1)=0`; re-pinned from
the measured value", and the live rows are DELETED so `monetary_irf.m`/`pf_monetary_irf.m` write
fresh `WRITTEN (first pin)` rows on their own first post-stage run. **§2 P17 (above) already
predicts the new pinned values** (+4.43e-03 R0; PF by the same M1 arithmetic); **C-W3 (§3, SCRIPT
1's) asserts the pinned value equals the battery's own measured `irf_s(1)` to 1e-12** — this
addendum does not weaken that control, it re-bases what the control is pinned against, on the
stage's own measurement, never a typed value.

**(A12) `dd_twin/blocks/financial.m` ~:925 — the STEP-A "INERT BY CONSTRUCTION" comment is now
false.** `AU_PV_I_UIP` reads `AU_I_US` at lag 0 (the contemporaneous `(AU_I_US-AU_IBAR_US)` term,
A9); the claim that `AU_I_US`'s only reader is a belief-VAR literal the twin does not carry is
FALSIFIED by this stage's own A9 literal. Comment-only fix: `[superseded 2026-09-05, §1.-321:
AU_PV_I_UIP reads AU_I_US at lag 0 (LADDER ROW 3.2)]` prepended, text otherwise unchanged (no
structural claim depends on this line — `check_structural_claims.py`'s Check E reads the .mod's
own "feeds nothing live" assertions, not this prose comment, so this is disclosure hygiene, not a
guard fix).

**Anchor counts after A10-A12 (dry run, both flag states):** `financial.mod` unchanged at 9;
`financial.m` 15 with `--part-d` / 12 without (+1 for A12 in both cases); `build_joint_mce.m` 4;
`monetary_irf.m` 1; `rkb_channel_probe.m` 3; `fragility_probe.m` 1; **NEW:** `check_mce_form.py` 3
(pattern split, classifier rewrite, print-site); `pf_gn_wedge_probe.m` 1; `fx_q1_pos_pin.txt` 1.
Verified on a scratch copy: `--apply` then `--apply` again is byte-identical (idempotent no-op on
the second pass); `check_mce_form.py` still `py_compile`s clean after the edit; real repo
confirmed untouched throughout (`git status --short` blank on all nine target files).


## ADDENDUM A2 (2026-09-05, verifier read (a) STOP → fixed before L34A)
- **STOP (verifier):** `financial.mod` still carried the LIVE lines `au_i10y_i0 = 0.10;` / `au_i10y_i1 = 0.05;` for two symbols the same diff deletes from the `parameters` list — a Dynare preprocessor error at PILOT. Cause: `apply_3_1_3_2_joint.py`'s idempotency guard `if new in s: return s` treats A3's EMPTY replacement as "already present" and silently skips the deletion while still counting the anchor. **Lesson: an apply script's anchor tally is not evidence an edit landed — grep the anchors themselves after the apply.** The orchestrator deleted both lines in the tree (`au_i10y_i` now appears in financial.mod only inside `[superseded]` comments); the script's `sub()` gains a guard for empty replacements (mirrored by the coder).
- **R13-P is ADOPTED (§1.-320):** §0's "R13 IN PROGRESS" is superseded — the R8 block IS IN FORCE at this stage by §1.-320; C18 prints register number **§1.-320** and member count **1**; P7 is scored SIGN-NOT-LICENSED, re-noted with its numbers, NOT a kill; if |twin| > 0.0459 the adjudication records that R8's admission rationale has lapsed (row 3.3's test becomes sign AND magnitude with a pre-stated band).
- **P17 vs A11:** A11 governs — the live FX_Q1_POS_PIN rows were deleted (history kept) so the battery writes first pins; the predicted Q1 (+4.43e-03 with Part D) lives in P6.
- Verifier read (a) otherwise PASS on items 1–10 (literals byte-equal, bridges, the P64 block deleted, history placement, Part D hoist, the five wall lines untouched, build_joint_mce regex, Check MF classifier, pin history, clause-3 sentences verbatim, P4b live, snapshot 17 files, BEFORE csvs cmp-identical).
