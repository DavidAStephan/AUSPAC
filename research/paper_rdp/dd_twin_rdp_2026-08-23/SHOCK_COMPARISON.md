# DETAILED SHOCK COMPARISON — twin-R0 against certified ll-R0, and why they are not identical

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: e74c964f62c3 | repo-head: 2a1429b3 (WORKING TREE DIRTY) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**The question this answers:** both sides are backward VAR solves in the same regime — *shouldn't
they be identical?* Sources: `dd_twin/parity/shock_battery_report.txt`,
`monetary_irf_report.txt`, `phase_probe_report.txt`, `pilot_gate_report.txt`, and the two
compiled model objects.

---

## §1 ⭑⭑⭑ THE EXPECTATION WAS NEAR-IDENTITY, AND ITS STATED REASON WAS FALSE

`research/model_build/dd_twin_port/dd_twin_scoping_2026-08-20/SCOPING_dd_twin.md` §6 set the parity wall in these words:

> twin-R0 vs ll-R0 **1e-2 relative on peak responses, sign and peak-quarter exact**
> *(both are backward VAR solves; **differences are pure form change**)*

`research/model_build/dd_twin_port/dd_twin_cutover_2026-08-23/DECISION_MEMO_walls.md` §1 repeats it as the wall's
justification: *"W-R0 because both sides are backward VAR solves and the difference is a pure form
change."*

⛔ **THAT PREMISE WAS NEVER TRUE, AND NOTHING IN THE RECORD SAYS SO.** The wall was demoted at
§1.-120 on the ground that the misses trace to *"belief-layer content measured absent and
permanent"* — which is a **consequence**. The **root** is that the twin is **not a re-encoding of
production**. Measured now, from the two compiled model objects:

| | production | twin |
|---|---:|---:|
| endogenous / exogenous / parameters | 430 / 92 / 735 | 129 / 47 / 240 |
| **parameter names shared with the other model** | **5** | **5** |
| of those 5, identical value | 3 | 3 |
| of those 5, differing | **2** — `a_c_i`, `a_c_pi`, and they differ by **exactly ×100**, a unit-class bridge | |

**Five shared names out of 735 and 240.** The twin's error-correction speeds, autoregressive lags,
target loadings and companion persistences are **all independently estimated on twin-constructed
targets** — which is the ruled doctrine (§1.-71: *"twin estimates are never tuned toward production
values"*), not an accident. Two models that share five parameter names cannot differ by "pure
form".

## §2 THE FORM ITSELF IS INNOCENT — WHICH IS THE POINT WORTH KEEPING

If the *form* were the problem, the dd encoding would fail to reproduce production's expectation
weights. It does not. `pilot_gate` **WALL 5/5b**, feeding each of production's six belief
companions through the dd machinery:

| companion | frozen literals matched | worst \|diff\| |
|---|---:|---:|
| consumption | 24 / 24 | 4.716e-17 |
| business investment | 23 / 23 | 6.939e-17 |
| housing investment | 21 / 21 | 4.667e-17 |
| employment | 22 / 22 | 4.705e-17 |

**Bit level.** Given production's companion, the dd form returns production's `h`-vectors. The
growth-neutrality scalar is separately confirmed companion-independent. **So the migration's
central question — does the difference form change the economics? — is answered NO, and that
answer is unaffected by everything below.**

## §3 WHAT ACTUALLY DIFFERS (1): THE ERROR-CORRECTION SPEEDS

The EC speed sets how fast a host closes to its target, hence its peak quarter. ⚠ **These are not
strictly the same object** — production's act on gap-space targets, the twin's on level targets,
and §1.-71 recorded the consumption pair as *"same order, different thing"*. They play the same
role, and the ratio is the right first-order diagnostic.

| block | twin | production | prod/twin | half-life, twin vs prod (q) |
|---|---:|---:|---:|---|
| consumption | 0.1293 | 0.2006 | 1.55 | 5.0 vs 3.1 |
| business investment | 0.0586 | 0.0960 | 1.64 | 11.5 vs 6.9 |
| government | 0.0284 | 0.0500 | 1.76 | 24.1 vs 13.5 |
| mining investment | 0.0347 | 0.1269 | 3.66 | 19.6 vs 5.1 |
| prices | 0.0491 | 0.2577 | 5.25 | 13.8 vs 2.3 |
| **dwelling** | 0.0790 | 0.5397 | **6.83** | **8.4 vs 0.9** |
| **employment** | 0.0717 | 0.5034 | **7.02** | **9.3 vs 1.0** |
| **exports** | 0.0476 | 0.3749 | **7.88** | **14.2 vs 1.5** |
| imports | 0.0639 | 0.0480 | 0.75 | 10.5 vs 14.1 |

**Eight of nine blocks error-correct more slowly in the twin, by up to 7.9×.** That is the
first-order explanation for 71 of 74 phase misses.

⚠⚠ **BUT IT IS NOT THE WHOLE STORY, AND §1.-125 ALREADY MEASURED THAT IT IS NOT.** *"The ratio does
NOT order the phase misses — dwelling has the LARGEST ratio, 6.83, and one of the SMALLEST misses,
4 quarters; consumption has the smallest ratio, 1.55, and a 20-quarter miss."* Two of the four
parity-1 legs are reachable at a speed inside the twin-to-production range (business investment at
≈0.0848, dwelling at ≈0.1827) and **two are not reachable at any speed in range.**

## §4 WHAT ACTUALLY DIFFERS (2): THE BELIEF COMPANION, AND (3) SCOPE

**The companion.** Production's is a **23–24-state gap-space VAR** whose off-diagonal entries let
one belief state forecast another. The twin's are **per-block and diagonal** — §1.-97 measured
**every cross-state entry of every minted `h`-vector in the twin as exactly zero**. The twin's
forward channel is a sum of independent one-state forecasts; production's is genuinely
multivariate. The dominant gap loading in production's consumption expectation — the household
income ratio, **54.6 %** of it — has no constructible twin counterpart at all.

Perceived persistences also differ and are the twin's own: `au_i_gap_ar_L1 = 0.9707` in the
consumption companion against production's belief rate law at `a1_i = 0.93`.

**Scope.** The twin carries 13 blocks and 10 PAC hosts. It does **not** carry the five-way industry
disaggregation, housing credit and leverage, the resource-fiscal satellite, public investment, tax
instruments, the bank-rate/WACC complex, or any forecast mode. **2 of 15 certified columns have no
twin counterpart at all** (public investment, the GDP deflator).

## §5 THE DETAILED COMPARISON — median |twin ÷ certified| by shock

Primary arms, decidable legs only (CERT-NEGLIGIBLE and object-mismatched legs excluded). **1.00 is
exact; 2.00 means the typical leg is twice too big *or* twice too small.**

| shock | all legs | REAL / quantity | NOMINAL / price | n |
|---|---:|---:|---:|---:|
| `eps_c` household consumption | **1.51** | 1.42 | 2.44 | 12 |
| `eps_ustar` NAIRU −1pp | **1.53** | 1.50 | 4.67 | 11 |
| `eps_pop_bar` population +1 % | **1.80** | 1.68 | 8.56 | 12 |
| `eps_wdr` world demand +1 % | **2.51** | 2.25 | 16.51 | 11 |
| `eps_s` 10 % appreciation | **3.25** | 3.25 | 4.83 | 13 |
| `eps_pibar_au` target +1pp | **3.50** | 3.50 | 3.37 | 13 |

And the monetary shock, which is **not** in the six above and is measured separately by parity 1
(twin as % of certified):

| leg | twin / certified |
|---|---:|
| term structure | **248 %** |
| consumption | 85 % |
| unemployment | 78 % |
| dwelling | 32 % |
| exchange rate | 24 % |
| **business investment** | **7 %** |

## §6 ⭑⭑ THE TWO CONCLUSIONS THAT MATTER

**(a) "81 of 83 comparators outside the band" reads far worse than the measurement says.** The band
is **1 % relative**. A leg 1.4× too large is 42× outside it. **The typical leg across the six new
shocks is off by a factor of 1.5–3.5, not by orders of magnitude** — the monetary shock's business
investment (7 %) and term structure (248 %) are the genuine outliers, and both are rate-channel
legs where the twin's thin belief layer bites hardest. Both statements are the same measurement;
the second is the one to quote.

**(b) THERE IS A CLEAN SPLIT BETWEEN REAL AND NOMINAL TRANSMISSION, AND IT MAPS ONTO A NAMED
DEBT.** On every shock except `eps_pibar_au`, the nominal/price legs are **2–7× worse** than the
real/quantity legs: 2.44 vs 1.42, 4.67 vs 1.50, 8.56 vs 1.68, 16.51 vs 2.25. That is **D3**, the
disclosed nominal-level near-unit-root — wages homogeneous in prices, prices in wages, nothing
pinning the nominal level, half-lives of 66–74 quarters, and `W3e` red because of it.

⭑ **The twin reproduces real/quantity transmission within a factor of ~1.5–2 and nominal/relative-
price transmission within a factor of 3–17.** The single best result is the long-run supply
multiplier — a permanent +1 % population gives **+0.862 %** long-run GDP against a certified
**+0.963 %**, a **10 %** miss.

## §7 SO: SHOULD THEY BE IDENTICAL?

**No, and the parity wall that assumed so was mis-derived rather than merely too tight.** Identity
would require the same equations, the same parameters and the same belief companion. The twin has
**5 of 735/240 parameter names in common with production**, a model **one-third the size**, and
**diagonal** companions where production's are multivariate. What identity *was* legitimately
expected of — the dd form's ability to reproduce production's expectation weights — **holds at
4.7e-17.**

⚠ **What this does NOT license.** The gap is now explained; it is not thereby acceptable. The twin
still ships with **no blocking test that its responses are the right size**, phase is **RED on all
four parity-1 legs**, and nothing here changes `PORT_COMPLETE.md` §6. **An explanation is not a
certificate.**
