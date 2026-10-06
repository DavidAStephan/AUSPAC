# PREREG — **LADDER ROW 4b-M5, PART (a): EXPLAIN p = 1.27. WHERE DOES THE PRICE HOST's PERFECT-FORESIGHT DRIFT OF 1.35 %/q COME FROM — THE JOINT MODEL's NOMINAL ANCHOR, THE NO-SHOCK BASELINE's CONVENTION, OR THE WAY `pf_termpe` BUILDS THE TERMINAL CONDITION? A MEASUREMENT STAGE: NO MODEL CHANGE, NO CLAUSE 3.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: a7bb04e8 (tree CLEAN, PUSHED; §1.-291 the latest entry) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-03 -->
<!-- twin BEFORE (battery L23B): endo 362 (aux 66) | exo 121 | param 723 | mod_sha1 e24c88a3244f | coverage 149/377 -->
<!-- BEFORE snapshot: equivalence_legs_BEFORE_4BM5A.csv + biphasic_legs_BEFORE_4BM5A.csv (copied after L23B, before any edit) -->
<!-- PRE-STAGE FILES: snapshot_pre_4BM5/ (pf_termpe.m, build_joint_mce.m, pf_phase2_probe.m at the L23B state — NONE is edited in part (a); the snapshot is part (b)'s restore set) -->

## §0 THE QUESTION, AS THE LEDGER FILED IT
Ledger row 4b-M5 (T18), re-scoped by §1.-290: *"explain the p = 1.27, then classify the price host on its own target
law."* On the L23B state `pf_termpe` prints `AU_PQ_NM (AU_PQ_TARGET) gObs +1.3509e-02 -> NOMINAL (distance 0.604 of
the 0.45 wall, p 1.27177)`: the price host's early-window drift on the 2T = 400 no-shock perfect-foresight path is
1.35 %/q, ABOVE the classifier's nominal rate `gN = gR + au_pi_ss/100 = 1.181e-2` and more than twice `au_pi_ss/100 =
6.25e-3`. §1.-290(3) offered one reading — *"the P1 / `omega_pibar` / GN-on-a-trending-target class, surfacing through
the PF instrument's limit"* — and marked it `[inferred]`. This stage measures it. Three candidate owners of the 1.35, each
with a test that can come back the other way:

| owner | what would show it | test |
|---|---|---|
| **(I) the instrument** — `pf_termpe`'s terminal condition (PE* pinned at `gN`) feeds the drift it then classifies | the early-window drift MOVES when the price host's terminal pin is changed and nothing else is | A6: re-solve the default path with the price host's PE* at `gN` (today), `gP = au_pi_ss/100`, `gR`, and 0 |
| **(II) the baseline convention** — `twin_baseline` carries `res_AU_W` and `res_AU_PQ_NM` as PERMANENT constants (`res_carry = 'hosts'`, DEFAULT since §1.-118), into a block with the disclosed nominal-level unit root D3 | the drift is the SAME on the BACKWARD no-shock path (which carries the same residuals and has no PE states), and it FALLS when the nominal pair is dropped (`'hosts_real'`) or every residual is zeroed (`'none'`) | A4 (backward vs PF, same baseline, same window) and A5 (PF under `'hosts_real'` and `'none'`) |
| **(III) the joint model's nominal anchor** — the `omega_pibar = 0.30` loop and the wage law's own terms sustain inflation above `pi_ss` under the forward transform regardless of what is carried | the drift survives A5's zeroing and A4 shows the backward path sits nearer `pi_ss`; the `omega = 0` override (A7) removes a measurable share | A3 (wage-law term decomposition over the window), A7 |

They are not exclusive. The deliverable is the SHARE of each, with numbers, and the reading `[stated]` from those numbers.

## §1 WHAT IS BUILT — one probe, no model change
`dd_twin/probes/pf_price_host_rate_probe.m` → `dd_twin/probes/pf_price_host_rate_probe_report.txt`. It runs
`pf_exhibit_setup(200, bwfn)` (the exhibits' own chain: default baseline, MCE build, PESTAR at 2T = 400, so its
default path IS the battery's), with `bwfn` running the BACKWARD twin over the same 400 quarters on the same baseline
while the backward model is current. Then:

- **A1 per host, gObs against its OWN target law's rate** (SYNTHESIS T18's second option, measured before it is built).
  The trend half of each target is READ from the compiled backward host equation, from the argument of its
  growth-neutrality term `pac_<x>_component1_pac_growth_neutrality_correction*diff(<TREND>(-1))` — five hosts carry
  one (`AU_HH_OCOR_L`, `AU_IB_NM_O`, `AU_IH_O`, `AU_N_O`, `AU_PQ_O`); `AU_IB_M`'s target IS its `_O`. Per host: gObs
  (target drift, the classifier's window Q100–Q200), gTrend (the trend half's drift, same window), the gap half's
  drift, the typed `gR`/`gN`/`gP`, `p`, the four-window profile of BOTH halves, the late window (75–95 %) and the
  tail, and PE* as pinned today against PE* at the own rate (the instrument's current mis-pin per host).
- **A2 the nominal block over the classification window**, PF path AND backward path: `100·dlog(AU_PQ_NM)`,
  `100·dlog(AU_PQ)`, `AU_PI_AU`, `AU_PI_C`, `AU_PIBAR`, `AU_PI_GAP`, `AU_I_GAP`, `AU_U_GAP`, `AU_PI_M`,
  `100·dlog(AU_W)`, `100·ΔAU_PROD_TR`, `AU_RW_L`, `AU_PQ_HAT`; plus the anchor and realised inflation at the four
  window midpoints.
- **A3 the wage law decomposed term by term over the window** (the compiled `diff(log(AU_W))` equation, the carried
  `res_AU_W` among the terms, the sum asserted equal to the LHS), and `AU_PQ_O`'s identity `ΔPQ_O = au_pq_ulc·(Δlog W(−1)
  − ΔPROD_TR(−1))` — so the price target's drift is shown as wage drift minus productivity drift, term by term.
- **A4 backward vs PF**, same baseline, same window, same statistics.
- **A5 two counterfactual baselines under PF**: `res_carry = 'hosts_real'` (the nominal pair dropped, the §1.-109
  switch) and `'none'`; each a full chain (baseline → map → ramp T → ramp 2T → fixed point) and its backward path.
- **A6 terminal-pin sensitivity** on the default baseline: the converged 2T path re-solved with the price host's PE*
  at `ec·g/(1−(1−ec)β)` for g ∈ {`gN` (today's), `gP`, `gR`, 0}, every other host's PE* untouched; the early-window
  drift, realised inflation over the window, and max |Δ log AU_PQ_NM| over Q1–100 and Q380–400 against the default.
- **A7 the anchor override** (`build_joint_mce(struct('anchor', true))`, the 2026-08-30 instrument, `omega_pibar = 0`
  in the forward variant only): the same chain, the anchor's level, the drift. The default MCE build is REBUILT at the
  end so the working file is the shipped one.

## §2 PREDICTIONS — bands in the instrument's units (log points per quarter unless stated)
| # | prediction | if it fails |
|---|---|---|
| **A-P1** (reproduction) | A1's `AU_PQ_NM` row reproduces L23B's line: gObs 1.3509e-02 ± 1e-5, p 1.2718 ± 1e-3, `gR` 5.560e-3 ± 1e-5 | the probe is not on the battery's path ⇒ STOP, fix the probe |
| **A-P2** (gap half stationary) | for `AU_PQ_NM`, \|gObs − gTrend\| < 2.81e-3 (= 0.45·`au_pi_ss`/100, today's wall width) and \|gap-half drift\| < 5e-4; `AU_PQ_O`'s four-window spread/\|mean\| < 0.10 | the target's drift is NOT its trend half's ⇒ "own rate" is not derivable from the target law; part (b) cannot take that route |
| **A-P3** (T18's employment case) | `AU_N`: gTrend(`AU_N_O`) = 3.81e-3 ± 1e-4 = gObs ± 1e-4; PE* at the own rate is 30–35 % BELOW the pinned PE* (the 46 % of T18 restated on the current path) | — (a measurement) |
| **A-P4** ⭐ (the instrument test, A6) | with the price host's PE* moved to `gP`, `gR`, or 0, the early-window drift of `AU_PQ_TARGET` moves by **< 1e-5** (< 0.1 % of gObs) and max \|Δ log AU_PQ_NM\| over Q1–100 is < 1e-6; the terminal 20 quarters move (half-life 2.2 q) | a move ≥ 2.81e-3 ⇒ the instrument OWNS a wall's width of the drift ⇒ part (b) is a different stage (the terminal condition itself), stated in the OUTCOME |
| **A-P5** ⭐ (the baseline test, A4) | the BACKWARD no-shock path's `AU_PQ_TARGET` drift over Q100–200 is within 2.81e-3 of the PF path's ⇒ the 1.35 is a property of the BASELINE + model, not of the transform | the backward path near `gP` (within 2.81e-3 of 6.25e-3) ⇒ the transform is the owner, and the reading is (III) |
| **A-P6** (the carried nominal pair, A5) | under `'hosts_real'` the PF drift falls TOWARD `gP`: the excess over `gP` (1.351e-2 − 6.25e-3 = 7.26e-3) shrinks by **at least half**; under `'none'` by at least as much again or the same | the excess survives `'none'` by more than half ⇒ (II) is a minority and (III) owns it |
| **A-P7** (the anchor loop, A7) | `AU_PIBAR` exactly 0.6250 at every window midpoint (the override reaches the model); the drift's excess over `gP` falls by **15–40 %** (2026-08-30 measured 28 % of the spread on the old spiral path) | < 5 % ⇒ the `omega_pibar` reading of §1.-290(3) is refuted on this path |
| **A-P8** (the wage law, A3) | the terms sum to the LHS to 1e-10 over the window; the carried `res_AU_W` and the anchor term `au_w_anchor·AU_PIBAR/100` are the two largest positive contributions; the level ECM `−au_ecm_pac_w·AU_RW_L(−1)` is negative and small | a term missing ⇒ the decomposition is wrong, fix the probe (the LHS check is the control) |

## §3 CONTROLS — each can be seen to fail
- **A-C1** the trend-half parse finds EXACTLY five GN terms and maps `AU_IB_M` to its own target; every parsed name is
  an endogenous of the MCE model (asserted).
- **A-C2** `p` re-derived from gObs/gR/gN in the same row of `S.d2T0.termpe_tbl`, worst |err| < 1e-12 (C-B4's form).
- **A-C3** A6's first leg (g = `gN`, the shipped value) re-solves from the converged guess to the SAME path: max |Δ| <
  1e-9 over every variable and quarter. If the no-op moves the path, A6's other three legs measure the solver, not the pin.
- **A-C4** A3's term sum equals the compiled LHS over the window to 1e-10 (the decomposition reads every term).
- **A-C5** under `'none'` every `res_*` column of the baseline's exogenous path is exactly zero over Q1–400; under
  `'hosts_real'` `res_AU_W` and `res_AU_PQ_NM` are exactly zero and `res_AU_HH_COR` is not (the switch reached the baseline).
- **A-C6** A7's `AU_PIBAR` at the four midpoints equals `au_pi_ss` to 1e-4 (the override reached the model, as in NBPF4).

## §4 STOPPING RULES — a measurement stage
No model file is edited. There is NO clause 3 (no leg is scored; the backward 145-leg battery is untouched by
construction — `diff_legs.py` against `equivalence_legs_BEFORE_4BM5A.csv` must read 0 of 145 as a control of that
claim). Any control failing ⇒ STOP and fix the probe before reading a number. A probe leg that errors is recorded
verbatim in the report (the error is the measurement, trap 33) and does not abort the others.

## §5 WHAT THE OUTCOME DECIDES FOR PART (b)
- A-P4 holds (the instrument does not own the drift) AND A-P2 holds (the target's drift IS its trend half's) ⇒ part (b)
  lands **"derive g per host from its own target law"**: `pf_termpe` names each host's rate as the drift of the trend
  half its GN term names, keeps the 0.45·(gN − gR) wall WIDTH unchanged as the test that the gap half is stationary
  (|gObs − gOwn| < wall), keeps the typed `gR`/`gN`/`p` as REPORTED diagnostics (the band instrument reads `p`), and
  adds the sustained-drift test as a reported margin. The 1.35 is then recorded as a property of the baseline + model,
  with A5/A7's shares, and REFERRED UP as a §8 ruling on the nominal anchor under perfect foresight (rows 4b-M4 / 4d).
- A-P4 fails ⇒ the terminal condition itself is the defect; part (b) is that repair, re-pre-registered.
- A-P2 fails ⇒ no per-host rate is derivable; row 4b-M5 → RULED (refer up), row 2.2 stays BLOCKED, stated plainly.

---

# OUTCOME — **MEASURED. THE 1.35 %/q IS THE JOINT MODEL's ON THE SHIPPED BASELINE, NOT THE INSTRUMENT's (0.00 %); AND THE TARGET's DRIFT IS ITS OWN TREND HALF's TO 4.7e-7.** Probe `dd_twin/probes/pf_price_host_rate_probe.m` → `pf_price_host_rate_probe_report.txt` (run 2, 13:18; run 1 archived as `pf_price_host_rate_probe_report_RUN1.txt`). Register §1.-292. No battery (no model change); `diff_legs.py` 0 of 145 by construction (checked in the closing pass of part (b)).

| # | predicted | measured | |
|---|---|---|---|
| A-P1 | gObs 1.3509e-2, p 1.2718, gR 5.560e-3 | 1.35087e-2 / 1.27177 / 5.5602e-3 | ✅ the probe is on the battery's path |
| A-P2 | \|gObs − gTrend\| < 2.81e-3 and < 5e-4; AU_PQ_O spread < 0.10 | **4.657e-7**; spread **0.018** | ✅ the target's drift IS its trend half's, sustained |
| A-P3 | AU_N: gTrend = 3.81e-3 = gObs; PE* pinned 30–35 % above own | 3.8102e-3 / 3.8120e-3; **+45.9 %** | ✅ (T18's number reproduced exactly; my band was too low) |
| **A-P4** ⭐ | pin moved to gP / gR / 0 ⇒ \|Δ gObs\| < 1e-5 | **5.4e-17**; max \|Δ log AU_PQ_NM\| over Q1–100 < 7e-15; Q380–400 moves 1.3e-2 … 2.7e-2 | ✅ **the instrument owns 0.00 % of the drift** |
| A-P5 | backward path within 2.81e-3 of PF | backward **0.956 %/q** vs PF 1.351: Δ = **+3.95e-3** | ⛔ REFUTED — the transform carries **54 %** of the excess over gP |
| A-P6 | the nominal pair ≥ half the excess | hosts_real removes **7.7 %**; **'none' removes 83.0 %** | ⛔ REFUTED — it is the carried residuals AS A SET (the real side: u_gap −0.89 pp, i_gap +0.66 pp on the PF path), not the nominal pair |
| A-P7 | anchor loop removes 15–40 % | **19.3 %**, anchor exactly 0.6250 | ✅ (the 2026-08-30 28 % restated on the stable path) |
| A-P8 | res_W and anchor the two largest terms | **L1 (AR inertia) 7.57e-3, anchor 3.82e-3, res_W 1.83e-3, slack 1.63e-3**, ECM −0.49e-3 | ⛔ my ranking premise ignored the AR term; the SOURCE ranking is anchor > res_W > slack |

Controls A-C1..A-C6 all PASS on run 2. Two control PREMISES were mine and wrong on run 1, corrected in the probe with the correction commented at the site: A-C1 counted five GN terms from a grep that missed `pac_mining_pac_growth_neutrality_correction` (six, one per host); A-C6 asked 1e-4 at the first midpoint where the anchor's own AR still carries its launch value (0.6253 — exactly NBPF4's number).

**THE READING `[stated]`.** On the shipped no-shock baseline the twin under PF sustains, over Q100–200: VA-deflator inflation 1.351 %/q, CPI 1.078, anchor 0.760, inflation gap +0.32 pp, policy gap +0.66 pp, unemployment gap −0.89 pp, wage growth 1.52 %/q; the BACKWARD path on the same baseline: 0.956 / 0.669 / 0.638 / +0.03 / +0.46 / −0.72 / 1.12. The price target is markup over nominal ULC (`AU_PQ_O = log W(−1) − PROD_TR(−1)`, `au_pq_ulc = 1`), so its drift is wage growth minus trend productivity term for term. Shares of the excess over gP = 6.25e-3: instrument **0 %**; carried residuals as a set **83 %** (the nominal pair 7.7 % of it); the PF transform on that baseline **54 %**; the `omega_pibar` loop **19 %**; **17 % survives a residual-free path** (PF 0.749 %/q vs backward 0.599 %/q ≈ pi_ss). ⇒ §5's first branch: A-P4 and A-P2 hold ⇒ part (b) lands "derive g per host from its own target law"; the nominal side under PF is REFERRED UP as §8 R9 (rows 4b-M4 / 4d), and is NOT resolved by the instrument change.
