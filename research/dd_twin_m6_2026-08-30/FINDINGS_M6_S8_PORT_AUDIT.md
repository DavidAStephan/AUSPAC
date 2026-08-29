# FINDINGS — M6 STAGE 8 STEP 1: **THE 28 UNARGUED `PORT` CLAIMS. EIGHT WERE FALSE.**

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1 81c2819b66fc (UNCHANGED) | repo-head 24d00c63 | flags REGIME=0 COMFX=0 OPS=0 | written 2026-08-30 -->

Pre-registration: `PREREG_M6_S8_PORT_AUDIT.md`. **Every numbered prediction hit exactly.**

## §1 RESULT — **COVERAGE 112 -> 104 (29.7 % -> 27.6 %). A DOWNGRADE IS A RESULT.**

| class | before | after | |
|---|---|---|---|
| **PORT (= COVERAGE)** | 112 | **104** | **-8** |
| SUBST | 24 | **29** | +5 |
| PARTIAL | 57 | **59** | +2 |
| DDFORM | 13 | **14** | +1 |
| MINT / MINT-PARTIAL | 11 / 1 | 11 / 1 | — |
| UNADJUDICATED | 159 | **159** | unchanged |
| pin relation rows | 219 | **219** | unchanged |

**20 of the 28 stand and are now verified rather than asserted.** Check C **PASS**; S3's ratchets
(`COVERAGE >= 26`, `UNADJUDICATED <= 324`) hold and were **not re-pinned in either direction** (G7).
No `.mod` or `.m` file was touched, so no battery was run (rule 10) and `mod_sha1` is unchanged at
`81c2819b66fc`; the full guard sweep is bit-identical to the session start.

## §2 ⭐⭐⭐ THE FILE WAS CONTRADICTING ITSELF, AND A STRUCTURAL CONTROL FOUND IT

The single most useful thing built this step was the negative control, **NC-A: no one twin equation
may carry both a `PORT` and a `SUBST` verdict.** A `PORT` says the twin reproduces production's
equation; a `SUBST` says that same twin equation is a *different object*. Both cannot be true.

⭐ **It fired on exactly two equations across the whole file — `AU_RW_L` and `AU_ELS_L` — and both
were genuine defects that I had independently reached by reading the equations.** Two instruments,
no shared input, same answer.

⛔ **The broad form of the control is WRONG and would have caused damage.** Run as "`PORT` + any
non-`PORT`" it fires on **13** equations, and **11 of those are legitimate**:
- **`PORT`+`DDFORM`** is the pin's *documented fusion pattern* — production splits a growth law and a
  level accumulation across two equations; the twin fuses them into one, so one half is `PORT` and
  the other `DDFORM` **against the same twin equation**.
- **`PORT`+`MINT`** is the **belief namespace**, a different model the joint model never sees.

⇒ **the generalisable lesson: a contradiction detector must be narrowed to the pairs that are
actually contradictory, and the way to find out which those are is to run it broad first and read
every hit.** Narrowing it by guessing would have missed that 11 of 13 were by design.

## §3 THE EIGHT — each with the evidence that killed it

### 3.1 ⭐⭐⭐ `ln_QN_nm_cyc | AU_QNM_CYC | PORT` — **THE WRONG PRODUCTION EQUATION ENTIRELY**

The worst of the eight, because it was not an overstatement but a **mis-identification**. The note
read, in full, `mining-capital -> non-mining capacity spillover`. Production carries **both**
`ln_QN_m_cyc` (:2464, MINING) and `ln_QN_nm_cyc` (:2486, NON-MINING), one word apart — **trap 27**.

Three independent proofs that `AU_QNM_CYC` is the **mining** one:

1. **PARAMETERS.** It carries `au_kappa_qk_m = kappa_qk_m = 0.51` and `au_w_ttb4..au_w_ttb16` — the
   time-to-build weights of production's `ln_QN_m` (:2457). `ln_QN_nm_cyc` contains **none** of them.
2. **THE READER GRAPH, ON BOTH SIDES.** All five twin readers match a production reader of
   `ln_QN_m_cyc` and **not one** matches a reader of `ln_QN_nm_cyc`:
   `AU_HH_YPOT`↔`c_hat`'s income term (:2140), `AU_IV_M`↔`iv_m` (:3119), `AU_QNM_ABS`↔`qn_m_abs`
   (:3154), `AU_X_O`/`AU_X_RES_USE`↔the export-capacity legs.
3. **THE SHARE.** `AU_HH_YPOT` scales it by `phi_fo_w_qn_m = phi_fo*w_qn_m = 0.7 x 0.118`, the
   **mining** VA share. Non-mining is `w_qn_nm = 0.583`.

⭐⭐ **AND THE PIN ALREADY SAID SO.** The `ln_QN_cyc` row, written three steps ago at STEP L3, states
*"`AU_YSTAR_L` / `AU_QNM_CYC` stand in for `ln_QN_cyc` / `ln_QN_m_cyc`"*. So the file carried **three
incompatible claims about one object**: this row, that row, and a STAGE-2 comment block listing
`ln_QN_m_cyc` among equations that *"accumulate objects the twin DOES NOT HAVE AT ALL"*.

**All three are now reconciled.** `ln_QN_m_cyc | AU_QNM_CYC | PARTIAL` was added (the `kappa_qk_m`
capital leg is exact on all fourteen parameters; the `(1-kappa_qk_m) = 0.49` effective-labour and
potential-trend legs are absent). `ln_QN_nm_cyc` is now **UNADJUDICATED and deliberately not
re-mapped** — `AU_QN_NM_L` is the plausible candidate but that adjudication has not been argued, and
this file's own rule is to leave what you cannot defend.

⚠ **This is trap 43 at full size.** Correcting the row is not enough when the false claim has copies:
the STAGE-2 comment was corrected in place, and the reason is recorded there.

### 3.2 The other seven

| row | -> | the decisive evidence |
|---|---|---|
| `ln_rw_level \| AU_RW_L` | **SUBST** | The pin already carries `rw_gap \| AU_RW_L \| SUBST` (argued: the twin's deflator is a **CPI**, production's is the **VA deflator**). `ln_rw_level` is `rw_gap` accumulated onto **the same twin equation**. |
| `ln_Leff_cyc \| AU_ELS_L` | **SUBST** | The pin already carries `ln_N_eff \| AU_ELS_L \| SUBST`, under a comment ruling on `AU_ELS_L` **by name**. `ln_Leff_cyc` is the **further** of the two from the twin's object — it carries `dln_lambdaN`, itself pinned SUBST because the twin has no labour-augmenting productivity object (`rho_lambdaN`: zero occurrences). |
| `ln_QN_g_target \| AU_QN_G_TARGET` | **SUBST** | Accumulates `dln_y_star`, pinned SUBST (five-way VA potential vs the twin's two-way). Identical shape to `ln_QN_cyc`. ⭐ The drift term is *not* the issue and is exact: `g_g = g_y = 0.75`, so `(g_g - g_y) = 0` on both sides. |
| `rKB_hat \| AU_RKB_GAP` | **SUBST** | Production: AR(**0.162**) on the **user-cost gap** at `a_rKB_uc = 33.87`. Twin: AR(**0.2328**) on the **10-year gap + a Fisher term**. **Neither production parameter exists in the twin at any name or any value** — checked against all 650 compiled twin parameters. |
| `ln_K \| AU_K` | **SUBST** | Production's `dln_k` is declared at `:81` as **BUSINESS**-capital growth and `ln_K` has **ZERO readers** ("reporting-only"); the twin's `AU_K = AU_KB + AU_KH` **includes dwellings** and **feeds the CES**. Production's CES reads `ln_K_nm` ↔ `AU_KB_NM`. |
| `pi_w \| AU_W` | **PARTIAL** | Five legs exact — but the **`kappa_spill*share_n_m` mining-wage spillover is absent with LIVE coefficients** (0.3908 x 0.02; both names occur **0** times in the twin while both inputs, `AU_IB_M` and `AU_DLN_KM`, are live), and `kappa_w*pv_u_gap` is replaced by a one-lag slack term. |
| `ln_ib_level \| AU_IB` | **DDFORM** | Production is a share-weighted **log** composite at 0.79/0.21; the twin is an exact **levels** sum carrying **neither** weight. The QUANTITY is reproduced, the EQUATION is not. |

## §4 ⭐⭐ WHY "THE PARAMETER NAME IS ABSENT" IS **NOT** A DISPROOF — a correction to trap 42's method

Trap 42 offers *"grep the joint model for production's PARAMETER"* as the cheapest disproof, and it
settled `ln_lambdaN` (`rho_lambdaN`: zero occurrences). ⛔ **Applied mechanically it would have
produced six FALSE downgrades this step.** The twin systematically **renames** and **pre-multiplies**:

| production | occurrences in the twin | what the twin actually carries |
|---|---|---|
| `lambda_i = 0.9576` | **0** | `au_taylor_rho = 0.9576` — exact |
| `alpha_i_live`, `beta_u` | **0** | `au_taylor_pi_r = 0.01272424 = (1-lambda_i)*alpha_i_live` — **exact to 8 dp** |
| `b5_n = -0.0231` | **0** | `au_n_ygap_sr = -0.03962264150943396 = b5_n / w_qn_nm` — exact |
| `b3_ib = 0.69` | **0** | `au_binv_ygap = 1.183533447684391 = b3_ib / w_qn_nm` — exact |

⇒ **the test must be run on VALUES, against the compiled twin parameter set, not on names.** The
audit tool matches every production parameter in an equation against all 650 twin parameter values,
which is what separated `i_gap` (a real port whose parameters all read "absent") from `rKB_hat`
(a real substitution). **The name test proves absence only when no twin parameter holds the value
either** — that is the form in which it killed `rKB_hat` and `ln_lambdaN`.

## §5 ⚠ RECORDED, NOT ACTED ON — two live findings that need their own step

1. ⭐⭐ **`AU_Q_GAP` READS THE WRONG CAPITAL STOCK.** `business_inv.mod:349` is
   `AU_Q_GAP = AU_ELS_L - au_theta_kq*AU_RKB_GAP/au_uc_k_ss - log(AU_KB) - au_q_gap_launch`, where
   `AU_KB` is **total** business capital. Production's accelerator (:2230) reads **`ln_K_nm`**,
   non-mining capital — and **the twin already carries it exactly, as `AU_KB_NM`**
   (`supply.mod:423`). A one-symbol fidelity gain in a live channel. ⛔ **IRF-moving: needs its own
   step and battery**, like the consumption rent leg (driver §6.4). Not done inside an audit step.
2. ⭐ **THE MINING-WAGE SPILLOVER IS PORTABLE AND ABSENT** (§3.2, `pi_w`). `kappa_spill = 0.3908`,
   `share_n_m = 0.02`, both live; both inputs already live in the twin. Also IRF-moving.

⛔ Neither was implemented here, deliberately: **trap 32** — a re-classification or a live change
raised off an audit is a different piece of work from the audit, and mixing them makes both
unfalsifiable.

## §6 WHAT THIS STEP COST AND WHAT IT BOUGHT

It **cost 8 coverage points, 2.1 percentage points of the programme's headline number**, and it was
worth it: *"a coverage number nobody has argued is worth less than a smaller one that is true."*
Of the 8, **four were refuted by the pin's own already-argued rows** — the file knew, in writing,
and the bare notes outvoted it. **20 of 28 now carry an argument instead of a phrase.**
