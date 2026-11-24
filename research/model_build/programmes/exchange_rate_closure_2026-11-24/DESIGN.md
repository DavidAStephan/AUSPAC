<!-- model-sha1: d6723eef6c6a9686033baa162f24b3ec1385ffdc | repo-head: 33b76c4 | flags:  | written: 2026-11-24 -->

# Programme SW: how the model closes, and what the exchange rate should do

The principal, 2026-11-24: "design a thorough workflow to test all the different options you have just outlined, one at a time".
This is a DESIGN. Nothing in it has been run, and nothing under `auspac/` changes until the principal picks an option at the end (stage S7).
The name comes from the Swan diagram: two targets (internal and external balance) and two instruments.

## 0. The question

AUSPAC's equilibrium real exchange rate, `AU_S_BAR` (`auspac/model/consumption_joint.mod:2705`), has four feed-forward legs:
- the commodity trend at the ported 0.214;
- world demand against home supply, `AU_FEER_L`, 0.589, derived by Marshall-Lerner;
- public absorption, `AU_ABS_L`, 1.8 (row GA, CALIBRATED by a rule);
- the slower commodity part, `AU_PCIB_L`, 0.211 (row AB, CALIBRATED by the solved-level rule).

The two calibrated legs exist because the policy rule (`:2522`) has no integral and the neutral rate does not move. Nothing else can clear a
permanent shift in demand for non-mining output, so the exchange rate is doing INTERNAL balance and external balance is left over: net
foreign assets settle at -12.2 % of quarterly GDP (about -3 % of annual GDP) after a permanent +10 % commodity rise (register §1.-1205).

Every peer gives the jobs out the other way round, or has a channel AUSPAC lacks:
- **Murphy:** the long-run real rate is pinned by external balance (foreign liabilities stable as a share of GDP), with UIP on long rates;
- **AUS-M** (`references/ausm/`, equation F1): a nominal TWI tied to an expected rate 10 years ahead, 10-year UIP, and purchasing-power
  parity on relative prices;
- **RBA small models:** an estimated error-correction on the terms of trade and the real rate differential;
- **FR-BDF and ECB-BASE:** competitiveness through the price level.

The programme asks, for each option, ONE question: **does it close internal AND external balance on every permanent shock, without
leaving tails after temporary shocks, and without breaking what the model gets right today?**

## 1. What has already been measured (do not re-run blind)

| Option | Measured before | Result | What is different this time |
|---|---|---|---|
| Integral on the output gap inside `AU_S_BAR` | §1.-516 option (a), 2026-09-22, scratch copy, R0 | Closes the world-demand arm (gap +0.095 -> +0.006 %), BUT a temporary 100 bp shock leaves the equilibrium rate +0.53 % weaker at Q20 and +0.06 % at Q200 (LR3 tails). A leaky integral trades one defect for the other. | Not re-run as such; it is the reference point for B2's cost. |
| Moving neutral rate (R321's subject) | §1.-1171 (row GA), re-test | Not settled after 25 years; the adjustment falls on investment and consumption; a faster integral (0.10) overshoots (GDP -0.29 %). R321 stands. | It was tested ALONE, with the exchange rate still on internal balance. Here it is tested with the exchange rate moved to external balance (S3). |
| Foreign-asset leg in the gap law | rows 3.7 and RI.J; removed by AB2 (R470) | 1.9e-4 then 5e-4; "never identified"; with it row AB had to over-appreciate (0.273 against 0.211). | As the SOLE long-run anchor (A1), and at sizes large enough to anchor. |
| Plain jump elasticity 0.46 (no slow part) | RVINV2 / RVIW1, 2026-11-23 | Closes the R0 commodity gap; the forward walls pass; twice the early contraction. | Re-read on the S3/S4 winner (S5). |

## 2. The options, one line each

- **A. External anchor (Murphy's long run):** the real rate's long run is pinned by net foreign assets; GA and AB come out.
- **B. Internal balance to the policy side:** an integral in the rule, a moving neutral rate, or a neutral rate that reads the fundamentals.
- **A+B. The Murphy assignment:** A and B together, the full swap of jobs.
- **C. An estimated RBA-type long run:** the real TWI on the commodity trend and the real rate differential, estimated on history.
- **D. Timing:** jump against slow build; the size of the response to a TEMPORARY commodity move; overshooting.
- **E. A nominal exchange-rate equation (AUS-M / ECB form):** UIP plus a long-run anchor; the real rate comes out of prices, so the
  price-level channel comes back.

Options A, B, C and E are alternatives for the CLOSURE. D applies to whichever closure wins.

## 3. The common instruments and scorecard (the same for every option)

### 3.1 Runs

| Run | Tool | Time | What it gives |
|---|---|---|---|
| Tier D, R0 + MCE | `DEV_PATCH=<sw_*.py> DEV_MCE=1 zsh auspac/run_dev.sh SW<id>` | ~4 min | The class panel in both regimes against the record, then the R0 LR mini |
| Permanent-arm panel | `tools/sw_perm_panel.sh` (built in S0.2) | ~5 min | The paths of every permanent arm in R0 at Q20, 40, 80, 200, 400, on the patched workspace joint |
| Long-run rows, 18 arms, R0 | `MINI_REGIMES=R0 MINI_ARMS=<18> run_mini.sh` in the workspace | ~2 min | LR1 to LR4 rows; diffed against ABL1 with `tools/a3/lr_diff.py` |
| Solved-level probe | `tools/a3/solved_level_probe.m` (target switch added in S0.4) | ~1 min a shock | The equilibrium shift that closes a stated target |
| Forward walls, alone | as `ABL1_pf_gates` | ~1 h | W1, W2, W3e. **FINALISTS ONLY** (S3, S5) |
| Workspace pilot | `run_pilot.m` in `~/AUSPAC_devws` | ~25 min | Only where an option is RE-ESTIMATED (C; E if it reaches a build) |

### 3.2 The scorecard

Bars are pre-registered here. A comparator is a WARNING (CLAUDE.md); a wall BLOCKS.

| # | Metric | Read on | Bar | Kind |
|---|---|---|---|---|
| S1 | Internal balance: unemployment gap, mean over Q361-400 | every permanent arm, incl. the new private-demand arm | within 0.01 pp | target |
| S2 | External balance: change in NFA against the no-shock path at Q400, and convergence (Q380 to Q400) | every permanent arm | within 2 % of quarterly GDP (0.5 % annual), converged | target |
| S3 | Memory of temporary shocks: new LR3 failures against ABL1 | 18-arm LR rows | 0 new, or each one owned by a strip | target |
| S4 | Monetary transmission per +100 bp: real-rate peak, CPI y/y trough, GDP trough | R0 and MCE | within 20 % of ABL1 | comparator |
| S5 | Commodity, long run: total real-rate elasticity | eps_tot_perm | 0.40 (`beer_t0`, own series); RBA 0.46-0.90 on the terms of trade | comparator |
| S6 | Commodity, short run: impact response to a TEMPORARY move; overshoot sign | eps_tot (temporary) | RBA 0.15-0.6 on impact; overshoots | comparator |
| S7 | Long-run gain on a standing real rate differential | from the gap law | RBA 1.2-1.9 % per point | comparator |
| S8 | Class signs lost or gained against ABL1 | R0 and MCE panels | read every one; none lost without a reason | read |
| S9 | Regime consistency: R0 against MCE on the permanent arms | panel | read | read |
| S10 | Convergence: R0, MCE (Tier D); W1, W2, W3e (finalists) | | must pass | **wall** |
| S11 | Parsimony: calibrated-by-rule parameters in the exchange-rate block | the patch | fewer is better (ABL1: 2) | read |
| S12 | History: is the gap law's residual stationary (ADF), and do new states stay zero on history | where S_GAP or the history changes | read | read |

**The new arm.** No permanent private-demand arm exists today [assumed-absent until S0.2 checks the class table's ARM list]. §1.-516 and
the row AB review both name it as the uncovered case. S0.2 builds it as a permanent consumption-host residual, held for ever. It is the
test that separates a real closure from a list of shock-specific legs.

## 4. Rules for every stage

1. **One option at a time,** each built on the SAME base B0 (S0.3), with its own null control. Combinations only in S3, from winners.
2. **Pre-register before running.** Each stage file (`stages/S<n>.md`) carries the form, the variant grid, numeric predictions for the
   scorecard rows and the kill clauses, written before the first run. Adjudicate clause by clause after.
3. **Dev workspace only** (`~/AUSPAC_devws`, patches in `tools/`). Nothing under `auspac/` is edited before S7. One MATLAB at a time;
   `caffeinate -ims`; `pgrep -f 'MATLAB_R2026[a]'`.
4. **Compare a patch with its NULL PATCH,** not with the record (memory: Tier D's null is up to 0.005 off the record).
5. **A disclosure's cause needs a strip.** Attribute a new LR failure by switching the leg off in the same run.
6. **Short stages, a read at every gate.** No stage chains into the next without a written read in `LOG.md`. No multi-hour chains (the
   principal, 11-12 and 11-14).
7. **Closed rulings touched,** all soft barriers under the principal's 11-12 ruling: reopen with a test and record it.
   - §1.-516 (option (a) set aside);
   - R321 (moving neutral rate);
   - row GA's ruling (§1.-1171) and R470 (row AB), both of which option A removes;
   - row NF / R431 (NFA stationary by dilution);
   - `kappa_nfa = 0` (CLAUDE.md closed list): S0.5 establishes what it is before any option is near it.

## 5. The stages

### S0. Instruments, the base and the size of the conflict (~1.5 h)

- **S0.1 Null control.** A no-op `DEV_PATCH` on ABL1, R0 + MCE. Expect 0 cells differ against its own record panel.
- **S0.2 Permanent-arm panel.** `tools/sw_perm_panel.sh` wraps `shock_dump_probe.m` (`SD_CERTS`, `SD_VARS`, `SD_Q`, `SD_BASE`) on the
  workspace joint, for:
  - every permanent arm in the LR set;
  - `eps_tot_perm`;
  - the new private-demand arm.

  Variables: unemployment and output gaps, inflation against target, policy-rate gap, `AU_S_GAP`, `AU_S_BAR`, the total real rate,
  `AU_NFA_GDP` (printed in quarterly AND annual units), the trade-balance gap, GDP, consumption, business investment, exports, imports.
  It is run on ABL1 as the first row of the scorecard.
- **S0.3 The base B0.** ABL1 with `au_ga_on` and `au_pcib_theta` set to zero through a DEV_SET (a counterfactual [superseded as a value: the model carries 1 and 0.211]), so each option's own job is visible. Read on the
  panel: the standing gaps the two legs were built to close come back (the commodity arm about -0.06 pp; sustained public spending, as
  before row GA). B0 is a measuring base, not a candidate.
- **S0.4 How big is the conflict?** Add a target switch to `solved_level_probe.m` (`SL_TARGET=ugap|nfa`). For `eps_tot_perm`, `eps_g`,
  `eps_wdr_perm` and the private-demand arm, on B0, solve two equilibrium shifts:
  - (i) the one that zeroes the unemployment gap (internal);
  - (ii) the one that returns NFA to the no-shock path (external).

  Where (i) and (ii) agree, the assignment question is moot for that shock. Where they differ, the difference is the size of the problem
  A+B must solve. **This is the most informative single number in the programme; read it before building any option.**
- **S0.5 `kappa_nfa`.** Read-only: what `kappa_nfa` does in `archive/au_pac.mod`, and its closed verdict in the register's §5. State
  whether any option below touches the same mechanism.

**Gate S0:** the null is exact; the panel reproduces ABL1's long-run numbers (commodity arm NFA -12.2, unemployment gap +0.0002); the
conflict table is written.

### S1. Option A, the external anchor, alone (~1.5 h)

Built on B0. Two forms, each a small grid.
- **A1, a risk premium in the gap law:** `au_s_nfa` in {1.9e-4 (ported), 5e-4 (RI.J), 1e-3, 2e-3, 5e-3}. The existing leg
  (`:2675`) reads `AU_NFA_GDP(-1) - AU_NFA_BAR(-1)`.
- **A2, an anchor on the equilibrium level (Murphy):** a new term in `AU_S_BAR`, `+100*sw_theta_x*AU_NFX_L`, with
  `AU_NFX_L = sw_rho_x*AU_NFX_L(-1) + (1-sw_rho_x)*(AU_NFA_BAR - AU_NFA_GDP)/100`. A lower stock depreciates the equilibrium.
  Grid: theta in {0.5, 1, 2}, rho in {0.9, 0.95}. Zero on history by construction, as rows GA and AB.

Predictions to register:
- S2 closes on every permanent arm for the larger sizes.
- S1 REOPENS on the commodity and public-spending arms, to at least B0's size: the anchor fights internal balance where S0.4 says the
  two shift-sizes differ.
- S4 is unchanged within 5 %, since the anchor is slow.

Kills:
- NFA oscillates or has not converged by Q400 on any arm;
- R0 or MCE fails to converge;
- more than 3 new LR3 failures not owned by a strip.

**Read:** A alone is not expected to win. Its purpose is to find the smallest anchor that delivers S2, and its side-effects, for S3.

### S2. Option B, internal balance on the policy side, alone (~1.5 h)

Built on B0, with no external anchor. Three forms.
- **B1, an inflation integral in the rule (a price-level term):** `AU_I_GAP += sw_k_pl*AU_PL_GAP(-1)`, with
  `AU_PL_GAP = AU_PL_GAP(-1) + AU_PI_GAP_TAR`. Grid `sw_k_pl` in {0.005, 0.01, 0.02}. Note row 11.14 ties the price level to its own
  de-drifted path: S2's stage file must check the two do not double-count.
- **B2, a moving neutral rate (the R321 form):** `AU_RSTAR = sw_rho_r*AU_RSTAR(-1) + sw_k_r*AU_U_GAP(-1)` entering the rule's
  intercept. Grid: k in {0.02, 0.05, 0.10}, rho in {1, 0.98}. This repeats §1.-1171 deliberately, as the reference for S3.
- **B3, a neutral rate on the fundamentals:** the smoothed states rows GA and AB built (`AU_ABS_L`, `AU_PCIB_L`) MOVE from `AU_S_BAR`
  into the neutral rate, `AU_RSTAR = sw_g_r*AU_ABS_L + sw_c_r*AU_PCIB_L`. The coefficients are calibrated by the solved-level rule on
  the unemployment gap, as before, but now through the rate. The exchange rate then responds through the UIP present value, as in every
  peer, not by a direct leg. No integral, so no tail.

Predictions to register:
- B1 and B2 close S1 on every arm, including private demand, at the §1.-516 cost (LR3 tails; S3 fails) and §1.-1171's slow settling.
- B3 closes S1 on the commodity and public-spending arms only, with no tails, and leaves private demand open.
- S2 (external) is not closed by any B form alone.

Kills:
- MCE fails or becomes indeterminate;
- S4 moves more than 20 % (the rule's transmission is changed, not only its long run);
- GDP overshoots by more than 0.2 % on any permanent arm (the §1.-1171 failure).

### S3. A+B, the Murphy assignment (~1.5 h, plus forward walls ~2 h)

- The best two A variants × the best two B variants: four cells on the full scorecard, R0 and MCE.
- **Success means all of the following:**
  - S1 and S2 met on EVERY permanent arm, including private demand;
  - S3 with 0 unowned new failures;
  - S4 within 20 %;
  - S10 passes.
- **The forward walls** (W1, W2, W3e) run alone on the best one or two cells. W3e is the wall that saw row AB's original problem.
- **Read the S0.4 table against the result:** where internal and external shifts differed, the cell must show the policy side carrying
  the difference.

### S4. Option C, an estimated RBA-type long run (~3 h; a workspace pilot)

- **What changes.** The equilibrium rate's commodity and absorption legs are replaced by an equation estimated on history in
  `auspac/blocks/financial.m` (workspace copy): the real TWI on the commodity trend (or the terms of trade) and the real rate
  differential, error-correction form, sample 1993-2026, with an RBA-style dummy test for 1999-2002.
- **Evidence to reproduce first:** `beer_t0.txt` 0.404 (se 0.021); RBA RDP 2005-11 0.629; the 2018 Bulletin 0.46-0.60.
- **History.** C changes history (the gap is no longer the ported one), so it runs the WORKSPACE PILOT, re-estimating the gap law. It
  does not fit Tier D.
- **Built with the best B form from S2,** since C is a long-run anchor in place of A and still needs the policy side for internal balance.
- **Predictions:**
  - S5 lands near 0.40 by construction;
  - S12: the gap's residual is stationary, unlike at 0.214 (ADF -1.84 / -2.35 there);
  - S2 is NOT guaranteed: an estimated relation has no external-balance property.
- **Kill:** the estimate is not significant, or has the wrong sign. Under the coefficient policy it is then imposed or dropped, and that
  choice is disclosed.

### S5. Option D, timing, on the S3 or S4 winner (~2 h, plus forward walls ~1 h)

- **D1, jump against slow build:** if a commodity long-run part survives the winner, set its smoothing to 0 (jump). The plain 0.46 jump
  passed the walls before (RVIW1).
- **D2, the temporary commodity response:** `au_s_tot` (3 today; about 0.03 on impact) toward the RBA's 0.15-0.6 on impact. Prefer the
  estimate from C's equation where one exists; otherwise a grid {3, 10, 20}, disclosed as calibrated.
- **D3, overshooting:** read the real rate's first eight quarters on `eps_tot_perm`. The RBA papers find it overshoots; ABL1 builds the
  other way.
- **Kill:** D2 above about 10 moves the per-100 bp CPI trough more than 20 % (an S4 read), or breaks a class sign that holds today.

### S6. Option E, a nominal exchange-rate prototype (one to two sessions; a decision gate, not a landing)

- **Form (AUS-M / ECB).** The nominal TWI follows UIP on the belief present value of the rate differential, plus a long-run anchor:
  `e = e_anchor + PV(i - i*) - rp`, with `e_anchor = s_eq + (p - p*)`.
  - Here `s_eq` is the S3 or S4 winner's long run.
  - The real rate is `e + p* - p`, from prices.
  - This removes the identity in `AU_E_L` (`:2993`) that offsets home inflation one for one, so a rise in home prices appreciates the
    real rate, and the price-level channel the peers use comes back.
- **E0, scope first (read-only):** list every equation that reads `AU_S_GAP`, `AU_S_BAR`, `AU_E_L` or `AU_RER_PQ_GAP`; the history
  build of each; the belief-VAR states the UIP present value carries.
- **E1, prototype:** R0 then MCE in the workspace, on the full scorecard.
- **Gate.** If E closes S1 for the private-demand arm WITHOUT a policy integral (the price-level channel doing the work), it is the
  structurally preferred answer and becomes its own programme. If not, stop and record it.

### S7. Adjudication, then one landing path

- **The table:** one row per surviving variant, every scorecard row, plus the two costs that matter for a model of record: calibrated
  parameters by rule (S11), and which permanent shocks remain uncovered.
- **A recommendation to the principal.** The choice is the principal's.
- **Then one path:** apply in the live tree → pilot → launch recalibration → Check RC → light battery → landing tail.
  - The FULL battery owed since §1.-1198 is best run here, since this changes the closure.
  - Rows GA and AB are removed in the same landing if option A or C wins; their disclosures, register entries and pins follow.

## 6. Cost and order

| Stage | Runs | Time |
|---|---|---|
| S0 | null, panel, B0, conflict table, read | ~1.5 h |
| S1 | 11 variants × (Tier D + panel) | ~1.5 h |
| S2 | about 10 variants | ~1.5 h |
| S3 | 4 cells + walls on 1-2 | ~3.5 h |
| S4 | estimation + workspace pilot + scorecard | ~3 h |
| S5 | about 6 variants + walls on 1 | ~3 h |
| S6 | scope + prototype | 1-2 sessions |
| S7 | write-up; landing battery if chosen | ~2 h + battery |

That is about two to three days of runs in stage-sized pieces. S0.4 can change the order: if the internal and external shifts agree on
every arm, A+B buys little and C or E move up.

## 7. Stated limits

- The scorecard reads R0 and MCE. HY is read only at a landing.
- The private-demand arm is a construct: no class band exists for it.
- Bars S1 and S2 are this design's own. They are pre-registered so they cannot be tuned after the fact, but they are not rulings; a
  change is the principal's.
- S6 is a prototype. A nominal exchange-rate model is a programme, and this design does not commit to one.
