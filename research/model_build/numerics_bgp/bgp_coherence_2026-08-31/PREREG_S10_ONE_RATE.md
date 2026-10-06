# PRE-REGISTRATION — S10: THE ONE-RATE DEMAND IDENTITY (Stage 2; the principal's packet, ruled)

<!-- repo-head: 7a77744e | twin: endo 317 | exo 111 | param 681 | mod_sha1 6caf7d01fbcb |
     written: 2026-08-31, AFTER the driver §1 packet was presented in-session and the
     principal's ruling received, BEFORE any edit -->

**The ruling consumed (2026-08-31):** the principal, invoking the driver: *"read and
implement research/sessions_archive/NEW_SESSION_PROMPT.md: the objective is a production version of the twin
dd-form model; implement your recommendation to meet this objective as needed."* — the same
ruling form §1.-227 executed under ("implement your recommendation"). The driver §1 packet
is thereby ruled 'yes'; the recommendation is S10 (it finishes objective 3; §1's alternative
ordering S3-first has no dependency and follows after).

**The three weighings §1 required said, and their disposition:**
1. **The §1.-227(4) fence** — "the BGP2-style one-rate change (g_j 0.75 → g_y*) would make
   honest VA growth WORSE (0.497 → 0.460) while breaking production fidelity" — is lifted BY
   THE PRINCIPAL'S RULING, legitimately: its arithmetic premise is dead post-S1 (§1.-229(6):
   at dispersion ≈ 0 the change delivers VA ≡ g* by algebra, confirmed to 0.001 by the S2A
   desk arithmetic), and the fidelity half is answered by the S1/S2 rate-SERIES pattern —
   history carries production's 0.75 bit-identically; only the projection moves.
2. **The blast radius** — the mandatory pre-edit sweep of EVERY g_j reader is §2 below.
   Hosts' anchors stay constants (§1.-229's g(M) worked example: the M host's anchor stayed
   0.75 and g(M) still landed 0.5743 — an ECM's growth is set by its target's drift, not its
   anchor constant); the fiscal relative pairings (au_g_g − au_g_y) cancel at 0.75 and are
   NOT touched (the BGP2-prereg hazard honoured); only THE IDENTITY's de-drifts move.
3. **Ordering** — S10 before S3: S10 finishes objective 3 and plausibly moves the very
   gObs margins (AU_N 0.622, AU_PQ 0.361) that are S3 leads, so S3 reads fresher numbers after.

## §1 THE SCOPED MECHANISM — [stated] from code read this session

1. `AU_Q_NM_DEM_L` (`blocks/supply.mod:1001`, joint `consumption_joint.mod:2396`) de-drifts
   every demand leg at production's constants (`au_g_c…au_g_m`, all 0.75, READ from
   production's compiled model by `supply.m:78` and asserted to 1e-12) and re-adds
   `au_w_qn_nm*au_g_qnm/100`. Production's identity is homogeneous because it has ONE rate
   everywhere and DERIVES g_qnm from the adding-up identity (§1.-220(2)); the twin hardcodes
   it (§1.-220(7) named the lost guarantee).
2. On the projection every leg grows at g* ≈ 0.556 while the de-drifts subtract 0.75 and the
   READD adds back 0.75·w_qn_nm: drift(Q_NM_DEM_L) picks up (0.75−g*)·(w_qn_nm−Σw·m)/100
   with Σw·m = 0.4693 ≠ w_qn_nm = 0.5830 ⇒ +0.0379 %/q of spurious VA growth — the measured
   0.0386 wedge (S2A, desk-confirmed to 0.001). The same drift rides `AU_YHAT_NM_DEM`
   (PB-7's +0.0205), whose LEVEL feeds five live hosts (`au_n_ygap_sr`, `au_pq_ygap_sr`,
   `au_binv_ygap` on its diff, `chi_m_cyc_w`, `au_beta_nmk_c`/`au_beta_dw_c`).
3. The S1/S2 class exactly: one constant cannot serve a 0.75-history and a 0.556 projection.
   The repair is the third application of the ratified rate-series pattern.

## §2 THE BLAST-RADIUS SWEEP — every g_j reader in the joint model, classified

| reader (consumption_joint.mod) | constant(s) | class | S10 action |
|---|---|---|---|
| :2396 `AU_Q_NM_DEM_L` | g_c,g_ib,g_ih,g_g×2,g_x,g_m,g_qnm | **THE IDENTITY** — the triple's VA leg | **MOVE to `AU_G_QNM`** |
| :2114/:2132/:2141/:2150 X/M/G/IG hosts; :1922 `AU_IB_STAR_L` | g_x,g_m,g_g,g_ib | PAC-host growth anchors | STAY (weighing 2's worked example) |
| :2147/:2168 `AU_QN_G_TARGET`/`AU_QN_GC_TARGET` | (g_g−g_y) | fiscal RELATIVE pairings, cancel at 0.75 | STAY (the BGP2-prereg hazard) |
| :2153/:2156/:2162/:2318/:2372/:2462/:2465 capital accumulation; :2207/:2216 `exp(−(g_y+π))` discounting | g_y,g_ih,g_ib,g_g | dynamics constants (δ+g factors, discount) | STAY |
| :2192/:2195/:2198 `AU_B_F/G/H` fiscal balances; :2312 `AU_G_DEM_GAP`; :2264 `AU_MAPU_HAT`; :2129 `AU_XDD` | various | de-drifted flow-gaps OUTSIDE the triple | STAY — same disease class, but not this ruling's object; the fiscal drift is the S7 packet's (PB-7 gap-drift piece resolved here regardless) |
| :2423 `AU_YHAT_DOM`; :2474 `AU_Q_DIV_L`; :2477 `AU_Q_NMK_DEM_L` (readd `au_g_y·w_qn_nmk`); :2480-2486 `AU_TILT_*` | various | reporting/tilt identities OUTSIDE the triple | STAY — recorded as a LEAD (NMK carries the same READD non-homogeneity in miniature; nothing in the triple or a wall reads it) |

`au_g_qnm`'s reader set after the edit is EMPTY ⇒ retired (param 681 → 680). The other
`au_g_*` stay declared for the STAY rows. The probe `bgp_sector_seam_probe.m` reads
`pv('au_g_*')` in its leg decomposition and MUST be re-pointed to the `AU_G_QNM` path or its
own PB-1 identity kill fires spuriously.

## §3 THE DESIGN — the S1/S2 worked pattern, third application

**`AU_G_QNM`** — ONE new varexo, **%/q** (the 0.75 unit class; every reader keeps its
visible `/100` bridge — same class as `AU_G_WORLD`, NOT `AU_G_IAD`'s fraction class):
- `blocks/supply.mod`: every de-drift constant in `AU_Q_NM_DEM_L` AND the READD's `au_g_qnm`
  → `AU_G_QNM` (production's one-rate property restored LITERALLY: one rate everywhere in
  the identity); `au_g_qnm` retired from the parameter list; the other g_j stay (STAY rows).
- `blocks/supply.m`: `'g_qnm'` leaves `m5names`; the dbase series is seam-asserted against
  production's compiled `g_qnm` (1e-12), AND the one-rate PREMISE is asserted: production's
  {g_y,g_c,g_ib,g_ih,g_g,g_x,g_m,g_qnm} all equal to 1e-12 — if production ever splits its
  rates, the port fires instead of silently misporting.
- `data/build_dbase.m`: HISTORY `AU_G_QNM ≡ m5.g_qnm` (%/q, = the SAME production constant
  the QDEM history recursion at :1012-1026 uses, in the same scope — the paired treatment;
  history bit-identical). Registered in both exo lists.
- `parity/twin_baseline.m`: `opts.qnm_dedrift_mode`, **DEFAULT 'bgp'** (registered in Check
  U's mode table same edit): projection sets `AU_G_QNM = 100·(gder.AU_EFF_L+gder.AU_LSUP_L)`
  (%/q, the ×100 bridge visible — AU_G_WORLD's line class). `'sample'` holds terminal
  (0.75) — the pre-S10 behaviour, the failing control. INERT unless `opts.trend`.
- Probes: `bgp_sector_seam_probe.m` legs/structural read the `AU_G_QNM` path; adds the S10
  section + NC-S10 control. `bgp_coherence_probe.m` prose rows updated; walls re-armed on
  the hand-off (below).
- Dims: **endo 317 | exo 111 → 112 | param 681 → 680**; `S02_overview.tex` same edit.

## §4 PREDICTIONS — written before any edit ran. Battery tag `S10A`.

| # | prediction | band | kill clause |
|---|---|---|---|
| P1 | honest g(VA) 0.5967 → **0.5588 ± 0.010**; walled VA pair \|g(POT)−g(VA)\| **0.0386 → ≈ 0.001–0.004** | ≤ 0.013 (the economy wall's class — objective 3's acceptance) | > 0.013 ⇒ the attribution is wrong — **STOP and re-attribute**, never tune |
| P2 | transition pair \|g(VA)−g(QN_NM)\| 0.0351 → ≈ 0.003 | ≤ 0.013 | — (reported; armed on success, see hand-off) |
| P3 | PB-7 gap drift +0.0205 → \|.\| ≤ 0.005 (the gap's spurious drift was this object's shadow) | — | — |
| P4 | economy pair 0.0043 moves < 0.005 (small feedback through the five gap-reading hosts) | stays < 0.013 wall | wall FAIL ⇒ **REVERT** |
| P5 | history/trend-OFF bit-identical (exo history ≡ 0.75 ≡ every replaced constant); PILOT ALL PASS; both paired seam asserts in-log | — | bit-identity broken ⇒ **REVERT** |
| P6 | ratchets EXACT at pin (TOTALGAP 99, INSIDE 12, Z 36); the RBA1/S1/S2 leg class: value moves ~100–150, **0 sign flips, 0 verdict transitions** | — | flip/verdict move or pin-off ⇒ **STOP**; revert unless attributable |
| P7 | PF battery **0 aborts**, phase-2 PASS; gObs margins for AU_N (0.622) and AU_PQ (0.361) do NOT worsen materially — both hosts read the now-de-drifted gap LEVEL, so improvement is the predicted direction | — | a NEW abort ⇒ stop and attribute before anything else |
| P8 | dims endo 317 \| exo 112 \| param 680; guard sweep 12 PASS + A GREEN (U after the named prose sites move with the battery), X 2 by design, W standing (S3's) | — | — |

**Controls:** NC-S10 — the seam probe under `qnm_dedrift_mode='sample'` reproduces the
pre-S10 reads: g(VA) 0.5967 ± 0.02, wedge 0.0386 ± 0.015 — **the control FIRES**. C1 — the
paired seam asserts (dbase `AU_G_QNM` ≡ production `g_qnm`; the one-rate premise assert).
C2 — the seam probe's PB-1 identity still closes < 1e-9 with the varexo path in the legs.
C3 — dims exactly as §3.

**After (the hand-off, executed on success):** re-arm the sector wall TIGHTER at
new-measured×3 (predicted ≈ 0.01 ≪ 0.116 — tightening, session-executable with disclosure);
ARM the transition pair at new-measured×3 (P3's wall, blocked at §1.-226 only because the
wedge was unmoved — now moved; objective 3 fully walled); re-measure and disclose. Register
§1.-230, driver rewritten, workflow S10 row closed, S02 dims, prereg RESULTS scored.

## §5 NON-NEGOTIABLES CARRIED
`dynare/` READ-ONLY. `theta_dem` LOCKED (Check A). No ratchet pin moves (none authorized).
Wall re-arming tighter is session-executable with disclosure; widening is the principal's.
Kills recorded as fully as landings. Units: `AU_G_QNM` is %/q with visible /100 bridges —
NOT `AU_G_IAD`'s fraction class; every touched line states its class. The human commits.

---

# RESULTS — battery `S10A` (2026-08-31), scored against the table above

**Run 1 aborted at the pilot, recorded**: `cellfun(@pprod, …)` in the NEW one-rate premise
assert — `@pprod` names a function, not the script's anonymous handle (the R2B run-1
implementation-slip class; MATLAB: `Undefined function 'pprod' for input arguments of type
char`). Fixed to `cellfun(pprod, …)`; logs cleared; the rerun is the scored battery. The
dbase seam assert had already PASSED before the abort.

| # | predicted | measured | verdict |
|---|---|---|---|
| P1 | g(VA) 0.5588 ± 0.010; VA pair → 0.001–0.004, ≤ 0.013 | g(VA) **+0.5638** (in band, +0.0050 above centre — dispersion D rose +0.0017 → +0.0045 as every host re-settled on the de-drifted gap, attributed); VA pair **0.0386 → 0.0072** (≤ 0.013 ✓; above the point-guess range — same attribution) | **HELD** |
| P2 | transition ≤ 0.013 (≈ 0.003) | **0.0351 → 0.0066** | **HELD** |
| P3 | PB-7 gap drift → \|.\| ≤ 0.005 | **+0.0205 → +0.0038** | **HELD** |
| P4 | economy pair moves < 0.005, wall holds | **0.0043 → 0.0005** — an 8× IMPROVEMENT: the de-drifted gap level fed back through all five gap-reading hosts and the WHOLE component table compressed onto g* (M 0.5743→0.5597, IB_NM 0.5672→0.5581, POT 0.5581→0.5566; every component now within 0.004 of g_y*) | **HELD, bettered** |
| P5 | history bit-identical; PILOT ALL PASS | PILOT GATE: ALL PASS; both new seam asserts in-log (`AU_G_QNM history = 0.750000 %/q … one-rate premise held across 8 g_j`) | **HELD** |
| P6 | ratchets at pin; ~100–150 value moves, 0 flips, 0 verdict transitions | TOTALGAP **99** = pin (12+21+66), INSIDE **12** = pin, Z **36** standing, ESCALATED **7 = 7**; equivalence category line CHARACTER-IDENTICAL to S2A's; `diff_legs`: **114 value moves, 0 sign flips, 0 verdict transitions** | **HELD** |
| P7 | 0 aborts; AU_N/AU_PQ gObs margins do not worsen materially (improvement predicted) | **0 aborts**, PF PHASE-0/2 PASS, terminal relres 1.318e-15, all PF reports FRESH (mtimes 18:07–18:12, trap 43). ⚠ **The DIRECTION leg of the margin prediction partially MISSED**: AU_N unchanged (3.8120e-03, 0.622 of wall — its target drift never read the gap's drift, my transmission guess was wrong there) and **AU_PQ worsened 0.361 → 0.683 of wall** (PF drift 1.2826e-02 → 1.3732e-02): the price host reads the gap LEVEL at `au_pq_ygap_sr`, and the de-drifted (lower late-horizon) gap re-warmed the PF wage/price path. Still classified NOMINAL, inside the wall by 32 %; **no new abort — the kill did not fire**. Recorded as a sharpened S3 lead (the ULC-rate classifier-menu question, §1.-228(4)), not chased | **HELD except the margin direction — missed, measured, attributed** |
| P8 | dims endo 317 \| exo 112 \| param 680; sweep clean | dims EXACT (`mod_sha1 53eca10626e7`); sweep: 10 PASS + A GREEN + U PASS (after the three prose sites it named moved with the battery — README GDP −0.3618→−0.3613, parity-1 business inv 176.05→175.97, RDP pop multiplier 0.722→0.721, derived clause recomputed unchanged), X 2 by design, W FAIL standing (S3's), Z 36 standing; Check I PASS on the new dims | **HELD** |

**Controls:** NC-S10 **fired to the digit** (g(VA) +0.5967, wedge 0.0386 under 'sample').
C1 both asserts in-log. C2 PB-1 identity closes at **8.520e-11** with the varexo path in the
probe legs. C3 dims exact.

**The hand-off executed (pre-registered):** sector wall **0.116 → 0.022** (= 3× measured
0.0072, tightening, disclosed); transition pair **ARMED at 0.020** (= 3× measured 0.0066 —
§1.-226 P3's wall, unblocked by the moved wedge). Probe re-run:
`WALLS PASS (economy 0.013, sector 0.022, transition 0.020 %/q — ALL THREE pairs)`.
The economy wall stays 0.013 (now 26× measured 0.0005): tightening it was NOT
pre-registered here — recorded as an option for the principal, not taken.

**Disposition:** S10 **LANDED — OBJECTIVE 3 IS DONE.** The triple reads
**0.0005 / 0.0072 / 0.0066 %/q** (was 0.0043 / 0.0386 / 0.0351), every component within
0.004 of g_y* = 0.5560, all three pairs walled at 3× their measured values. Leads recorded,
not chased: the AU_PQ margin move (S3's classifier-menu question, sharpened); the NMK
identity's miniature READD non-homogeneity (`au_g_y·w_qn_nmk`, outside every wall — §2's
STAY row); the fiscal de-drift flow-gap class (S7's packet); the economy wall's optional
re-arm. The human commits.
