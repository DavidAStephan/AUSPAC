# FINDINGS C — D1 step 4: the no-shock policy-gap drift is the SLACK leg — and the baseline it sits on is a **permanent +6 % output-gap boom that nothing in the twin ever measured**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 7ea7f757 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-22 -->

Register §1.-103. Rule `DECISION_RULE_C.md` (this folder), pre-registered, not edited after.
Probe `dd_twin/probes/policy_drift_probe.m`, report `probes/policy_drift_report.txt`
(tracked). Backward model only; no harness or block changed. Production untouched; nothing
committed by the delegate.

**Verdict by the rule's letter: `VOID`** — P-C3 (the trend-OFF control sits near `i_gap` = 0)
is **REFUTED**, and a control whose premise is false cannot adjudicate (§1.-74/-76/-79 class;
recorded, not restated). **What the run measured is the session's finding, and it is larger
than the question asked.**

## §1 — The carrier (P-C1 CONFIRMED, P-C2 confirmed)

Q181-200, trend-ON: sustained `AU_I_GAP` **+3.79 %/q**; the rule's inflation leg contributes
+0.61, the slack leg **+2.94** (share 0.172 / 0.828; the adding-up control passes in the
settled window, fails in the transient windows on the rule's own lag — as pre-stated).
**The drift that killed R-B3(a) is the SLACK leg of the Taylor rule: D1, not D3.**

## §2 — ⚠⚠⚠ What the control found instead: the baseline LEVEL

| | `I_GAP` %/q | `PI_GAP` %/q | `U_GAP` pp | `Y_GAP` | `PIBAR` | inflation %/q |
|---|---|---|---|---|---|---|
| launch (2025Q4, history) | −0.18 | −0.10 | **+0.03** | **−0.009** | 0.69 | — |
| Q1-20 | +0.35 | +0.31 | −3.64 | +0.070 | 0.70 | 1.01 |
| Q21-40 | +2.95 | +0.93 | **−9.87** | **+0.137** | 0.83 | 1.77 |
| Q181-200 | +3.79 | +0.57 | −4.94 | +0.060 | 0.88 | 1.45 |
| Q381-400 | +3.26 | +0.52 | −4.62 | +0.059 | 0.84 | 1.36 |
| trend-OFF Q381-400 | +3.68 | +0.60 | −5.30 | +0.068 | 0.88 | 1.48 |

The twin launches from a closed gap and, **with every residual at zero**, runs a boom: the
output gap peaks near **+14 %** inside ten years and **parks at +6 %**, unemployment **5 pp
below the NAIRU**, the cash-rate gap **+3.3–3.8 %/q (≈ 13–15 %/yr above neutral)**,
inflation ~1.4 %/q (5.5 %/yr) against an anchor of 0.84 — and the rule cannot close any of
it. **Trend-OFF is the same picture.** The §1.-82 "stationary point" is stationary; it is
not a closed gap.

`[stated]` from the arithmetic already on file, in pieces nobody added up: §1.-83 measured
d(Y_GAP) +0.118 %/q; §1.-84 made the DRIFT ~0 (+0.00019) and every subsequent wall read
drifts, deviations or shares. A drift of +0.1 %/q over the first fifty quarters IS a level
of +6 %; the drift was repaired after the level had accumulated, and no wall ever read the
level. `pilot_gate`'s mean-zero wall reads HISTORY (+0.000029); `tot_parking` reads shares;
LEG C reads deviations. **The projection's output-gap LEVEL has no guard.**

## §3 — ⚠⚠ A correction to §1.-93, the §1.-100 class (a right conclusion, a wrong reason)

§1.-93's probe A read, under the ported state AND a +10 % commodity shock, *"a LARGE but
BOUNDED permanent boom (a +6 % output gap and −4.8 pp slack from a +10 % commodity level — an
order of magnitude larger than the unported twin's)"*. Its terminal state (`Y_GAP` +0.05798,
`U_GAP` −4.54, `I_GAP` +3.34, `PIBAR` +0.849) is, to two figures, **the no-shock baseline
measured here** (+0.059 / −4.6 / +3.3 / +0.845). The boom is not the shock's and not the
port's; it is the twin's own projection. The conclusion that mattered there — the kill was
the absolute-tolerance class, not economics — stands on its own evidence (D = 347 at 1e-8)
and is unaffected; the attribution sentence is superseded by this measurement.

## §4 — Why it matters for the things already ruled

* **D1's pay design** cannot be "re-anchor the NAIRU": closing a −5 pp slack gap by moving
  `AU_UBAR` is accepting a 5 pp lower NAIRU. The gap is real on the demand side: output
  outruns a structural potential by 6 % and a 15 %/yr rate gap does not pull it back —
  because the rate channels are weak (**D2**, measured at §1.-97: 13.6 % of the investment
  peak) and the Phillips slack leg is flat (`au_w_slack` = −0.0022). **D1 and D2 are one
  debt seen from two sides**, and the stage-5 memo adjudicated them separately.
* **Every PF terminal condition** (PESTAR, the R-B3(a) lead continuation) is derived on this
  path; §1.-101's kill is this boom's policy gap meeting a constant continuation.
* **Every parity IRF is a deviation from this baseline.** Linear-ish dynamics make the signs
  and magnitudes survive (the §6.2/§6.3 exhibits are deviations), which is exactly why nothing
  fired. The baseline itself is not a state an RBA reader would accept as "no shock".

## §5 — ⛔ FOR THE PRINCIPAL, presented and NOT taken

**Recommended next delegated step (cheap, decisive, no design)**: the §1.-84 identity-anchored
decomposition applied to the LEVEL — which demand block(s) carry the +6 % at Q200 relative to
potential (consumption, the two investments, trade, government, the remainder) — and whether
potential or demand moved off launch. That names the object before any design is chosen.

Then the design options, none taken:
* **A** — a new wall on the projection output-gap LEVEL (e.g. |mean Y_GAP| over Q41-200 < 1 %),
  with the §1.-82-style re-injection control; a wall redesign, the principal's.
* **B** — pay D1+D2 jointly: give the demand side a level anchor to potential (the O-targets
  keyed to `AU_ELS_L`/potential must LAND on potential, not merely grow with it) and/or
  strengthen the rate channels to production's; a design decision with parity consequences.
* **C** — disclose: the twin's no-shock projection is a +6 % boom; every exhibit is a
  deviation from it. Cheapest, and it leaves the §1.-101 kill permanent.

## RULING (recorded after the STOP; principal-directed 2026-08-22 — "write a next session prompt with implementation of your recommendations then keep implementing next steps")

The recommended order is ruled: **(1) the level decomposition → (2) option A, the projection
output-gap LEVEL wall → (3) option B, pay D1+D2 as one debt, staged and gated**; option C is the
recorded fallback if (3) kills. Driver: `research/sessions_archive/NEXT_SESSION_dd_twin_level_boom.md`.
