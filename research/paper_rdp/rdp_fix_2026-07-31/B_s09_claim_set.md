# B — S09 CLAIM SET: the commodity → exchange-rate story, rewritten as one story

**Role** S09 claim-set author (audit items **2, 3, 4, 5, 6, 7, 15**)
**Date** 2026-07-31 · **Base** HEAD `cf435f0` on `main`, tree clean on entry
**Scope** DOCUMENTATION ONLY. No model, estimation or parameter file was read for editing and none
was edited. `dynare/au_pac.mod` was read, never written. No `git` state-mutating command was run.
No Dynare run was launched (serialisation hazard respected; nothing here required one).
**I did not edit any `.tex` file.** The Text phase applies the blocks below.

**`alpha_s_nfa = 0.002` and `theta_nfa = 0.05` are NOT changed by anything here.** This pass
*discloses* that both are undecided and must be decided together. `COMFX` and `phi_pc` are named
nowhere in the new text.

---

## 0. Authorities used, and the discipline applied

Every number in the replacement text below was re-derived in this pass from one of:

| tag | source | what it is authoritative for |
|---|---|---|
| **P** | `dynare/CURRENT_IRF_PINS.txt` (header vintage *"2026-07-27 comment retractions + inert COMFX estimate"*) | every IRF figure |
| **M** | `dynare/au_pac.mod` at the cited line | parameter values, identification status, the term-by-term attribution |
| **F** | `dynare/m7_fixA_pins_out.txt` (tracked: confirmed in `git ls-files`) | the BASE horizon profile of the commodity→FX elasticity |
| **A** | `research/sessions_archive/session_2026-07-27/A_comfx_phaseA.md` (tracked) | the surviving *impact* comparator |
| **G** | `git log` | when the forward-regime commodity pins were created |
| **=** | arithmetic I performed and show, from **M** and **P** inputs | derived quantities |

No figure below was copied from `PAPER_CONSISTENCY_AUDIT.md`, from a prior deliverable's prose, or
from another section of the paper. §5 lists every number with its source and every arithmetic check.

**Two audit statements I could not reproduce and therefore did not carry forward** — see §4.

---

## 1. The story, stated once, so the loci below are consistent with each other

Under a 10 per cent commodity boom in the production VAR the AUD appreciates, `s_gap` troughing at
**−4.211 % at Q13** (**P**:25). What carries that appreciation, measured term by term on the
cumulative Q13 response (**M**:1410–1414):

| leg of eq. `s_gap` | share of cumulative Q13 appreciation |
|---|---|
| NFA/FEER competitiveness stabiliser (`−alpha_s_nfa*(nfa_gdp(-1)−nfa_bar(-1))`) | **63.3 %** |
| direct commodity-currency term (`−beta_s_tot*pcom_gap`) | 21.2 % |
| real-long-rate UIP leg | 10.1 % |
| relative-inflation / PPP leg | 3.3 % |
| forward UIP present-value leg (`−alpha_s_uip*pv_i_uip`) | **2.1 %, and exactly zero on impact** |

(shares sum to 100.0, **=**). The precise NFA/FEER figure is **63.31 %**, with **78.09 %** (Hybrid)
and **84.25 %** (full MCE) post-M6 (**M**:1443–1444, repeated **M**:3169).

Three consequences the paper currently contradicts:

1. **The UIP/monetary-reaction channel does not carry this.** It is 2.1 % of Q13 and zero at Q1.
2. **On impact the direct loading acts alone**, and the arithmetic closes exactly (**=**, §5.2):
   `beta_s_tot × 10 pp × 100 = 0.0003 × 10 × 100 = 0.300 pp` of appreciation, less the only other
   leg live at t = 1 — the PPP leg, `alpha_s_pi × pi_au(Q1) × 100 = 0.01 × 0.1116 × 100 = 0.1116 pp`
   of offsetting depreciation — **= 0.1884 pp**, which is the pinned Q1 value `s_gap Q1 −0.1884 pp`
   (**P**:29) to the printed digit. Every other leg is dated `t−1` or is `pv_i_uip` (**M**:3159).
3. **The coefficient is small and the channel is dominant**, and both are true because
   `alpha_s_nfa` multiplies a slow near-I(1) stock and is then accumulated at `rho_s = 0.775`:
   the long-run *level* gain is `0.002/(1−0.775) = 0.889` pp of RER per pp-of-GDP of NIIP in the
   production branch versus `0.200` pp/pp in the forward branch (**M**:3170, arithmetic re-checked
   **=**).

The open item is therefore **not** `beta_s_tot`. It is the pair (`alpha_s_nfa`, `theta_nfa`).

---

## 2. Decisions I made, and why

| # | question | decision | justification |
|---|---|---|---|
| **D1** | Item 5 — how much of the Q4 "78 % / 22 %" decomposition to keep | **Delete it entirely.** Replace with the measured horizon profile of the *total* elasticity (0.0188 / 0.1378 / 0.4153 / 0.8551 at Q1/Q4/Q8/Q13, **F**) plus the Q13 term-by-term shares. | (a) Its only cited source, `sweep_beta_sgap.m` (**M**:1409), **is not in the repository** — `git log --all -- '*sweep_beta_sgap*'` shows it removed at `c1ef051` and no output artefact survives, so the split is unreproducible from any tracked artefact. (b) Its label is false on its own terms: what remains when `beta_s_tot` is zeroed is not "the pure endogenous UIP/rate channel" — NFA/FEER, PPP and the real-long leg all remain live, and by **M**:1410–1414 the UIP present-value leg is 2.1 % of Q13 and 0 % of impact. Restating a figure whose method is unrecoverable and whose label is wrong would be a third-generation correction error. |
| **D2** | Item 4 — which comparator replaces `+0.062 (t = 3.10)` | **The impact comparator +0.22–0.27**, stated together with the fact that it makes the model look **worse**, and with the object mismatch stated. | The brief requires the unflattering comparison be stated. Model impact `+0.0188`; comparator tightest `+0.2206` ⇒ **11.7× undershoot** (**=**), against **3.3×** for the retracted `+0.062` (**=**). I also state the mismatch (nominal-TWI *level* elasticity vs real-*gap* response) so the ratio reads as indicative, not as a test — S09:468–470 already draws that distinction and the new text must not undo it. |
| **D3** | Item 2 — should S11 now report the pinned forward-regime commodity responses | **Yes**, in S11 §`other_shocks` (locus **L6**). | They are the single most decision-relevant fact about the over-response: the forward regimes peak at `−0.940` / `−0.880 pp` against the VAR's `−4.211 pp` (**P**:92, 102, 25) on essentially the same impact elasticity. Reporting them converts "the model over-appreciates" into the accurate "the *production VAR* over-appreciates at medium horizon, and the forward regimes do not" — which is what the reader needs, and what S11 currently withholds. |
| **D4** | Item 6 — how to reconcile "small" and "dominant" | **Say both, in `sec:nfa`, with the mechanism.** | The audit is right that both are true of different things. The mechanism (near-I(1) regressor × `1/(1−rho_s)` accumulation) is what makes it non-paradoxical, and it is derivable from **M**:3170. |
| **D5** | Item 15 — where the FEER disclosure lives | **S11 §`peer` (the existing limitations block), promoted from an aside to numbered limitation (1)**, with a forward pointer from S12 and from S09 §`sec:nfa`. | The brief says a reader currently believes `beta_s_tot` is the open item. Demoting `beta_s_tot` to limitation (2) and putting the parameter pair first is the minimum change that fixes that impression. I did **not** move it into S12's four-limitation list, because renumbering that list touches text outside this claim set; S12 gets a cross-reference instead. |
| **D6** | An extra false clause I found at S11:370–373, not in my assigned items | **Rewrite it** (locus **L6a**). | *"…is an honest consequence of the significant reduced-form commodity-currency elasticity"* — the reduced-form elasticity it invokes is the retracted `+0.0624`, and the appreciation is not a consequence of the commodity-currency loading at all (21.2 % of Q13). It is the same false story as item 3, on a different page. Leaving it would defeat the point of the pass. |
| **D7** | An additional unit error found inside the item-3 sentence | **Fixed silently inside L1.** | S09:804–805 currently calls `piQ +1.409` *"annualised pp"*. The pin file prints it **`+1.409 %/q`** (**P**:28) and declares percent-class variables printed as-is (**P**:6); S09:713–714 and S11:363 both call the same figure `%/quarter`. The replacement says `%/quarter`. |

---

## 3. THE REPLACEMENT BLOCKS

Line numbers are as of `cf435f0`, verified by first-hand read of each file in this pass. Old blocks
are byte-exact (checked for trailing whitespace: none present on any affected line).

---

### L1 — `sections/S09_trade.tex`, lines **802–816** — items **3**, **4**, **5**, **D7**

The commodity paragraph of §Signature Dynamics. This is the single worst sentence in the paper.

**OLD (lines 802–816):**

```latex
\textit{Ten per cent commodity boom.} The AUD appreciates strongly: $\gap{s}$ troughs at
$-4.211$~per~cent at Q13. The bulk of the appreciation arrives through the UIP/monetary-reaction
channel: the boom lifts CPI inflation by $+0.112$~\%/quarter at Q1 and VA-price inflation by
$+1.409$~annualised~pp at Q1; the RBA tightens; and the rate differential appreciates the
currency. The direct transitory commodity-currency loading $\beta_{s,tot} = 0.0003$ is small by
design (fix-fleet C16, 2026-07-23): at Q4 the total model-implied AUD/commodity-gap elasticity
is $+0.139$, of which 78\% ($+0.108$) is attributable to the accumulated direct $\beta_{s,tot}$
seed plus GE amplification, and 22\% ($+0.037$) to the pure endogenous UIP/rate channel
(setting $\beta_{s,tot}=0$). The Dutch-disease trend ($\theta_{rer,com}$) has no effect on
$\gap{s}$ for a transitory shock (counterfactual $\theta_{rer,com}=0$ is identical to BASE at
all horizons). Note the contemporaneous reduced-form AUD/commodity-gap elasticity is $+0.062$
($t=3.10$) while the model gives $+0.019$ at Q1 --- the endogenous channels redistribute the
response across horizons rather than reproducing the reduced form at impact.
The output gap climbs to $+0.246$~per~cent at Q39 after a small early dip of
$-0.083$~per~cent at Q10, consistent with the slow capacity--export cycle.
```

**NEW:**

```latex
\textit{Ten per cent commodity boom.} The AUD appreciates strongly: $\gap{s}$ troughs at
$-4.211$~per~cent at Q13. It is \emph{not} the UIP/monetary-reaction channel that carries this.
The boom is inflationary on impact (CPI inflation $+0.112$~\%/quarter at Q1; VA-price inflation
$+1.409$~\%/quarter at Q1) and the policy rate does respond, but a term-by-term attribution of the
cumulative Q13 appreciation in the production VAR (Section~\ref{sec:rer}) puts the endogenous
NFA/FEER competitiveness stabiliser at $63.3$~per~cent, the direct commodity-currency term at
$21.2$~per~cent, the real-long-rate UIP leg at $10.1$~per~cent, the relative-inflation (PPP) leg at
$3.3$~per~cent, and the forward UIP present-value leg at only $2.1$~per~cent --- exactly zero of it
on impact. On impact the direct loading acts alone, and the arithmetic closes exactly:
$\beta_{s,tot} = 0.0003$ against a $10$~pp commodity gap gives $0.30$~pp of appreciation, against
which the only other leg live at $t=1$ --- the PPP leg, $\alpha^{\pi}_s\,\tilde{\pi}^{au}_1
= 0.01 \times 0.1116$, i.e.\ $0.1116$~pp of offsetting depreciation --- leaves $0.1884$~pp, the
pinned Q1 value of $-0.1884$~pp. Every other leg of equation~\eqref{eq:s_gap} is dated $t-1$, or is
$pv^{uip}$, which contributes exactly zero at $t=1$.

The elasticity of the appreciation to the commodity gap therefore rises steeply with horizon:
$+0.0188$ at Q1, $+0.1378$ at Q4, $+0.4153$ at Q8 and $+0.8551$ at Q13, an accumulation profile
set by the FEER stabiliser and not by the direct loading. The small direct loading
$\beta_{s,tot} = 0.0003$ (fix-fleet C16, 2026-07-23) is the conditioning that holds the
\emph{total} appreciation inside its ratified band; it is not a hand-off to the policy-rate
channel, and it is not what sets the size of the response. The Dutch-disease trend
($\theta_{rer,com}$) has no effect on $\gap{s}$ for a transitory shock (the counterfactual
$\theta_{rer,com}=0$ is identical to BASE at all horizons). Against the surviving \emph{impact}
comparator --- the elasticity of the level of the log trade-weighted index to a $1$\,pp rise in
the log world commodity price, $+0.22$ to $+0.27$ (Section~\ref{sec:rer}) --- the model's Q1
figure of $+0.0188$ is an undershoot of roughly $12\times$. That is a \emph{larger} gap than the
retracted $+0.062$ static regression this document previously quoted here implied
($3.3\times$), and it is stated in that direction deliberately: the honest comparator is the less
flattering one. The two are different objects --- a nominal-TWI \emph{level} elasticity against a
real-\emph{gap} response --- so the ratio is indicative rather than a test, and the two comparators
must not be substituted for one another (Section~\ref{sec:rer}). The two ends of the horizon fail
in opposite directions: too flat on impact, and too steep at Q8--Q16 against the medium-horizon
gap comparator. That is a shape defect rather than a scale defect, and no single value of
$\beta_{s,tot}$ repairs both --- see Section~\ref{sec:properties:peer} for the two undecided
parameters that do set the medium-horizon response. The output gap climbs to $+0.246$~per~cent at
Q39 after a small early dip of $-0.083$~per~cent at Q10, consistent with the slow
capacity--export cycle.
```

---

### L2 — `sections/S09_trade.tex`, lines **351–356** — item **6** (and the item-15 pointer)

§The External Position. `sec:nfa` currently gives the reader "small" as the only characterisation.

*(Anchor note for the Text phase: the sentence starts mid-line. Line 350 reads
`produces no spurious permanent wedge in the stationary FEER-stabiliser deviation. The RER gap`
and is **not** part of the replacement. Match from `reads a small FEER competitiveness stabiliser`
at the start of line 351 through `in the consumption block.` on line 356. Verified in this pass:
this block occurs exactly once in `S09_trade.tex`.)*

**OLD — match this exactly (lines 351–356):**

```latex
reads a small FEER competitiveness stabiliser $-\alpha^{nfa}_s\,(nfa\_gdp_{t-1} -
\overline{nfa}_{t-1})$ with $\alpha^{nfa}_s = 0.002$ (Section~\ref{sec:rer}): an above-equilibrium
NIIP nudges the AUD to appreciate, providing a feedback loop that prevents unbounded NIIP
accumulation. The NFA-to-consumption link is switched off ($\kappa_{nfa} = 0$): it was
data-rejected and, because $nfa\_gdp$ shifts persistently under shocks, would break gap reversion
in the consumption block.
```

**NEW:**

```latex
reads a FEER competitiveness stabiliser $-\alpha^{nfa}_s\,(nfa\_gdp_{t-1} -
\overline{nfa}_{t-1})$ with $\alpha^{nfa}_s = 0.002$ (Section~\ref{sec:rer}): an above-equilibrium
NIIP nudges the AUD to appreciate, providing a feedback loop that prevents unbounded NIIP
accumulation. \emph{The coefficient is small; the channel is not}, and the two must not be
conflated. Because $nfa\_gdp$ is a slow, near-integrated stock, and because the production-VAR
branch of equation~\eqref{eq:s_gap} accumulates $\gap{s}$ at $\rho_s = 0.775$, the implied
long-run \emph{level} gain is $\alpha^{nfa}_s/(1-\rho_s) = 0.889$~pp of real exchange rate per
pp-of-GDP of NIIP deviation --- against $0.200$~pp/pp in the forward-expectations branch, which
carries no $\rho_s$ accumulation. Measured leg by leg, this stabiliser carries $63.3$~per~cent of
the cumulative Q13 real appreciation under a 10~per~cent commodity boom in the production VAR, and
$78.1$~per~cent (Hybrid) / $84.3$~per~cent (full MCE) in the forward regimes --- more than any
other term in equation~\eqref{eq:s_gap}, and more than all of its interest-rate legs combined.
Neither $\alpha^{nfa}_s = 0.002$ nor the reversion speed $\theta_{nfa} = 0.05$ that supplies the
gain $1/\theta_{nfa}$ multiplying it has been estimated or swept; both are open, they have to be
settled together, and Section~\ref{sec:properties:peer} sets out what is known about each. The
NFA-to-consumption link is switched off ($\kappa_{nfa} = 0$): it was
data-rejected and, because $nfa\_gdp$ shifts persistently under shocks, would break gap reversion
in the consumption block.
```

---

### L3 — `sections/S09_trade.tex`, lines **535–539** — item **2** (S09 half)

**OLD (from `No` at end of line 535 through line 539):**

```latex
bit-for-bit unaffected, because the fix touches only the \texttt{PVMODE\_iuip==1} branch. No
full-MCE or Hybrid commodity-shock response was pinned in \texttt{CURRENT\_IRF\_PINS.txt} before
or after this correction, so no previously published number in this document was wrong; the
defect was latent rather than visibly misreported. Full derivation, gate logs, and the complete
before/after IRF comparison are in \texttt{research/m6\_2026-07-26/M6\_diagnosis.md}.
```

**NEW:**

```latex
bit-for-bit unaffected, because the fix touches only the \texttt{PVMODE\_iuip==1} branch. No
full-MCE or Hybrid commodity-shock response was pinned in \texttt{CURRENT\_IRF\_PINS.txt} at any
time while the defect was live, so no previously published number in this document was wrong; the
defect was latent rather than visibly misreported. Forward-regime commodity pins were
\emph{created} by the same correction: since 2026-07-26 the pin file has carried four
\texttt{10\% eps\_pcom} lines for each forward regime --- $\gap{s}$ at Q1, Q2, Q4 and peak, the
impact elasticity, and $\gap{y}^{au}$ and $\ln Q$ at Q1 and peak --- and those responses are
reported in Section~\ref{sec:properties:other_shocks}. Full derivation, gate logs, and the complete
before/after IRF comparison are in \texttt{research/m6\_2026-07-26/M6\_diagnosis.md}.
```

---

### L4 — `sections/S12_conclusion.tex`, lines **77–83** — item **7**

*(Anchor note for the Text phase: only the sentence beginning `Fourth,` changes. It starts
mid-line on line 80, so the block below is anchored on the tail of line 80
(`cost of capital, not a model error.`), which is reproduced unchanged in the NEW block. Lines
77–79 and line 84 onward are untouched. Verified in this pass: this block occurs exactly once in
`S12_conclusion.tex`.)*

**OLD — match this exactly (lines 80–83):**

```latex
cost of capital, not a model error.  Fourth, the household commodity loading
($\alpha_{prop,com} = 0.01$) rests on a weak estimate, the commodity-currency loading is held at
a calibrated working value well below its reduced-form data point to avoid double-counting the UIP
appreciation, and the benchmark comparison with the Australian peers MARTIN, and PEER-A
```

**NEW:**

```latex
cost of capital, not a model error.  Fourth, the household commodity loading
($\alpha_{prop,com} = 0.01$) rests on a weak estimate; the commodity-currency loading
($\beta_{s,tot} = 0.0003$) is held at a calibrated working value well below every reduced-form
comparator, and the rationale previously given here --- that this avoids double-counting the UIP
appreciation --- is \textbf{withdrawn}: measured term by term, the forward UIP present-value leg
supplies only $2.1$ per cent of the cumulative Q13 commodity appreciation and exactly zero of it on
impact, so there is no material UIP appreciation to double-count (Section~\ref{sec:rer}).  The
small loading conditions the \emph{total} appreciation, which is dominated instead by the NFA/FEER
competitiveness stabiliser --- and that stabiliser rests on two parameters,
$\alpha^{nfa}_s = 0.002$ and $\theta_{nfa} = 0.05$, of which neither has been estimated or swept,
both are open, and the two have to be decided together (Section~\ref{sec:properties:peer}).  And
the benchmark comparison with the Australian peers MARTIN, and PEER-A
```

*(Note for the Text phase: the sentence's final clause continues on line 84 with
`\citep{cusbert2018martin,...} covers signs and structure`. `and the benchmark comparison` becomes
`And the benchmark comparison` because the preceding clause now ends in a full stop. Line 84 onward
is unchanged.)*

---

### L5 — `sections/S11_properties.tex`, lines **548–583** — item **15**, item **2** (S11 half), item **5**

The peer-comparison limitations block. This is where the FEER disclosure has to live.

**OLD (lines 548–583, ending at `are unaffected.)  And the deflator`):**

```latex
Two limitations bear on the peer comparison and are disclosed here.  The commodity
currency loading ($\beta_{s,tot} = 0.0003$) is held at a calibrated value rather than at a
reduced-form data point, so the live commodity-currency effect is smaller than the
reduced form.  The comparator previously printed here ($+0.0624$, $t = 3.10$, $N = 175$)
is \textbf{retracted}: it was a static gap-on-gap regression with no lag structure and a
Durbin--Watson statistic of $0.49$, so it is neither an impact elasticity nor a
horizon-$h$ object, and it inherits the cointegrating level channel that
$\theta^{com}_{rer} = 0.107$ already carries.  Two properly specified comparators replace
it, and they are \emph{different objects that must not be substituted for one another}:
(i) the \emph{impact} elasticity of the level of the log trade-weighted index to a $1$\,pp
rise in the log world commodity price is $+0.22$ to $+0.27$ across all nine
specification $\times$ sub-sample cells (tightest $+0.2206$, HAC s.e.\ $0.0739$,
$t = 2.99$, filter-free, 1993:Q2 onwards); and (ii) the medium-horizon
($h = 7\ldots15$) local-projection elasticity of the real-exchange-rate \emph{gap} to the
contemporaneous commodity \emph{gap} is construction-sensitive over $0.05$--$0.30$, of which
$+0.0673$ (full sample) / $+0.0513$ (1993:Q2 onwards) is the \textbf{lower bound, not the centre}
(RE-CORRECTED 2026-07-30, \texttt{research/session\_2026-07-30/}: the wording previously here ---
that (ii) alone ``is commensurate with the model's own medium-horizon gap response'' --- overstated
the case. (ii)'s numerator is a two-sided HP1600 gap of $\ln$ TWI and its denominator is a one-sided
AR($0.92$) accumulator of commodity growth: two differently-detrended objects, not a uniquely
commensurate one. Four independent in-repo anchors instead put this same commodity$\to$RER object
at $0.107$--$0.221$).  (i) is a nominal-TWI level object and is not a substitute for (ii) either
way.  Against (ii), the production-VAR model over-responds by \textbf{$2.5\times$--$15\times$}
depending on construction ($t \in [+2.6,+9.2]$) --- the previously-printed ``$11.4$--$15.0$'' factor
is \textbf{withdrawn} as a point estimate; it is a property of the one mismatched construction, not
of the object generally. This remains an open calibration question, not a ratified property of the
model.
(Until a 2026-07-26
wiring correction, this loading was present only in the production-VAR branch and
absent from the full-MCE/Hybrid branch, producing a wrong-signed forward-regime
commodity response at short horizons; the separate absence of the $\gap{s}$
persistence term from that branch is deliberate and remains in force; see
Section~\ref{sec:trade}'s commodity-currency-leg discussion for the fix and the
before/after Q1 elasticities.  Neither forward regime's commodity-shock IRF has ever
carried a pin in \texttt{CURRENT\_IRF\_PINS.txt}, so this section's peer-comparison
numbers, which are all production-VAR, are unaffected.)  And the deflator
```

**NEW:**

```latex
Three limitations bear on the peer comparison and are disclosed here.

\textbf{(1) The medium-horizon commodity appreciation is a production-VAR over-response, and the
two parameters that set it are both undecided.}  The AUD appreciation reported in
Section~\ref{sec:properties:other_shocks} --- $\gap{s}$ troughing at $-4.211\%$ at Q13 under a
10 per cent commodity boom --- is carried overwhelmingly by the NFA/FEER competitiveness
stabiliser of equation~\eqref{eq:s_gap}, not by the commodity-currency loading and not by the
policy-rate channel.  A term-by-term attribution of the cumulative Q13 response gives NFA/FEER
$63.3\%$, the direct $\beta_{s,tot}$ term $21.2\%$, the real-long-rate UIP leg $10.1\%$, the
relative-inflation (PPP) leg $3.3\%$, and the forward UIP present-value leg $2.1\%$ --- exactly
zero of it on impact.  The stabiliser's gain is a product of two numbers, and \emph{neither has
been estimated or swept}:
\begin{itemize}
  \item $\alpha^{nfa}_s = 0.002$ is declared calibrated-\emph{unidentified} in
    \texttt{dynare/au\_pac.mod} (the Australian NFA sample is too short to identify it) and has
    never been swept.  Its effective long-run level gain is not $0.002$ but
    $\alpha^{nfa}_s/(1-\rho_s) = 0.889$~pp of real exchange rate per pp-of-GDP of NIIP deviation
    in the production-VAR branch, against $0.200$~pp/pp in the forward-expectations branch, which
    carries no $\gap{s}$ persistence.  Nobody selected $0.889$: it is the quotient of two
    independently calibrated numbers, and the branch asymmetry is an open question rather than a
    design choice.
  \item $\theta_{nfa} = 0.05$, the NIIP/GDP reversion speed, multiplies the same chain by
    $1/\theta_{nfa} = 20$.  It is \textbf{closed by omission rather than by decision}: no
    identification claim has ever been made for it, and three independent Australian-data routes
    now place it \emph{below} the calibrated value --- an accounting-identity drag of $0.0141$
    (s.e.\ $0.0010$), a structural regression with the flow coefficients free at $0.0153$
    (s.e.\ $0.0060$, $5.8\sigma$ from $0.05$), and a model-consistent gap-NLS estimate of $0.0130$
    (s.e.\ $0.0011$, half-life $53.0$ quarters), with the residual sum of squares at $0.05$
    running $8.0$--$8.7\times$ the profile minimum.  Its \emph{behavioural} content is not
    identified at all: NIIP/GDP is a unit root on every augmented Dickey--Fuller specification
    tested ($t \in [-0.54,+0.42]$ against 5 per cent critical values of $-2.88$/$-3.43$), and a
    Bohn test finds no current-account response to the lagged NIIP ($t = +1.56$ / $-0.87$).
    Moving $\theta_{nfa}$ toward its measured value makes the over-response \emph{worse}: the
    long-run FEER level gain rises from $0.8116$ to $3.1214$ at $\theta_{nfa} = 0.0130$.
\end{itemize}
The two therefore have to be decided together --- $\theta_{nfa}$ cannot be moved toward its data
value without simultaneously re-setting $\alpha^{nfa}_s$ --- and both are open.  Neither is changed
in this version of the model, and the reader should treat the production-VAR medium-horizon
commodity appreciation as disclosed-open rather than ratified.

\textbf{(2) The commodity-currency loading is calibrated, and its comparators are
object-sensitive.}  $\beta_{s,tot} = 0.0003$ is held at a calibrated value rather than at a
reduced-form data point, so the live commodity-currency effect is smaller than the
reduced form.  The comparator previously printed here ($+0.0624$, $t = 3.10$, $N = 175$)
is \textbf{retracted}: it was a static gap-on-gap regression with no lag structure and a
Durbin--Watson statistic of $0.49$, so it is neither an impact elasticity nor a
horizon-$h$ object, and it inherits the cointegrating level channel that
$\theta^{com}_{rer} = 0.107$ already carries.  Two properly specified comparators replace
it, and they are \emph{different objects that must not be substituted for one another}:
(i) the \emph{impact} elasticity of the level of the log trade-weighted index to a $1$\,pp
rise in the log world commodity price is $+0.22$ to $+0.27$ across all nine
specification $\times$ sub-sample cells (tightest $+0.2206$, HAC s.e.\ $0.0739$,
$t = 2.99$, filter-free, 1993:Q2 onwards); and (ii) the medium-horizon
($h = 7\ldots15$) local-projection elasticity of the real-exchange-rate \emph{gap} to the
contemporaneous commodity \emph{gap} is construction-sensitive over $0.05$--$0.30$, of which
$+0.0673$ (full sample) / $+0.0513$ (1993:Q2 onwards) is the \textbf{lower bound, not the centre}
(RE-CORRECTED 2026-07-30, \texttt{research/session\_2026-07-30/}: the wording previously here ---
that (ii) alone ``is commensurate with the model's own medium-horizon gap response'' --- overstated
the case. (ii)'s numerator is a two-sided HP1600 gap of $\ln$ TWI and its denominator is a one-sided
AR($0.92$) accumulator of commodity growth: two differently-detrended objects, not a uniquely
commensurate one. Four independent in-repo anchors instead put this same commodity$\to$RER object
at $0.107$--$0.221$).  (i) is a nominal-TWI level object and is not a substitute for (ii) either
way.  Against (ii), the production-VAR model over-responds by \textbf{$2.5\times$--$15\times$}
depending on construction ($t \in [+2.6,+9.2]$) --- the previously-printed ``$11.4$--$15.0$'' factor
is \textbf{withdrawn} as a point estimate; it is a property of the one mismatched construction, not
of the object generally.  Against (i) the model errs in the \emph{opposite} direction: its impact
elasticity of $\gap{s}$ to the commodity gap is $+0.0188$ (production VAR), $+0.0195$ (Hybrid) and
$+0.0184$ (full MCE), roughly $12\times$ \emph{below} $+0.22$--$+0.27$, uniformly across regimes.
Too flat on impact and too steep at medium horizon is a shape defect rather than a scale defect,
and no single value of $\beta_{s,tot}$ repairs both --- which is one reason limitation~(1), not
this one, is where the open question sits.  This remains an open calibration question, not a
ratified property of the model.
(Until a 2026-07-26
wiring correction, this loading was present only in the production-VAR branch and
absent from the full-MCE/Hybrid branch, producing a wrong-signed forward-regime
commodity response at short horizons; the separate absence of the $\gap{s}$
persistence term from that branch is deliberate and remains in force; see
Section~\ref{sec:trade}'s commodity-currency-leg discussion for the fix and the
before/after Q1 elasticities.  No forward-regime commodity-shock IRF carried a pin in
\texttt{CURRENT\_IRF\_PINS.txt} at any time while that defect was live; forward-regime commodity
pins were created by the same 2026-07-26 correction and are reported in
Section~\ref{sec:properties:other_shocks}.  The peer-comparison figures in this subsection are
production-VAR throughout.)

\textbf{(3) The deflator long-run cointegrating weights are imposed.}  The deflator
```

*(Note for the Text phase: the OLD block ends with `are unaffected.)  And the deflator` and the
existing line 584 continues `long-run cointegrating weights are imposed at FR-BDF values where the
Australian`. The NEW block ends with `\textbf{(3) The deflator long-run cointegrating weights are
imposed.}  The deflator` so that line 584 onward reads on unchanged. Verify after applying that the
resulting sentence is `The deflator long-run cointegrating weights are imposed at FR-BDF values
where the Australian Engle--Granger ADF statistics are borderline...`.)*

---

### L6 — `sections/S11_properties.tex`, lines **370–373** — item **2** (report the forward-regime pins), **D6**

§Other Conditional Impulse Responses, the commodity paragraph. The current closing clause is the
same retracted story as item 3, on a different page.

**OLD (lines 370–373):**

```latex
pass-through only 0.143).  We disclose the large AUD appreciation as a deliberate
commodity-exporter feature rather than a defect; it is on the high side of external
comparators but is an honest consequence of the significant reduced-form
commodity-currency elasticity.
```

**NEW:**

```latex
pass-through only 0.143).  The large AUD appreciation is a genuine model property, but it is
neither a consequence of the commodity-currency loading nor ratified.  It is carried by the
NFA/FEER competitiveness stabiliser of equation~\eqref{eq:s_gap} --- $63.3\%$ of the cumulative
Q13 response, against $21.2\%$ for the direct loading and $2.1\%$ for the forward UIP
present-value leg --- and the two parameters that set that stabiliser's gain are both undecided
(Section~\ref{sec:properties:peer}).  It is also specific to the production VAR.  The forward
regimes, which have shared the same $\beta_{s,tot}$ since the 2026-07-26 wiring fix but carry no
$\gap{s}$ persistence, appreciate far less: $\gap{s}$ peaks at $-0.940\%$ at Q11 (Hybrid) and
$-0.880\%$ at Q11 (full MCE), roughly a fifth of the production VAR's $-4.211\%$, on an
essentially identical impact elasticity ($+0.0195$ and $+0.0184$ against the VAR's $+0.0188$,
quoted appreciation-positive).  Their activity responses are correspondingly milder: real GDP
peaks $+0.388\%$ at Q29 (Hybrid) and $+0.153\%$ at Q29 (full MCE), against $+0.599\%$ at Q43 in
the production VAR, from Q1 values of $+0.0108\%$ and $+0.0268\%$.  The regime spread on this
shock is far wider than on the monetary shock, and it is medium-horizon FEER accumulation, not
the shared loading, that produces it.
```

---

## 4. Two audit statements I did NOT carry forward, and why

| audit text | what I measured | disposition |
|---|---|---|
| Item 2: *"The pin file's `== HYBRID ==` and `== full-MCE ==` blocks each carry **six** `10% eps_pcom` lines … **Twelve now are** (six per forward regime)"* | Each forward-regime block carries **four** `10% eps_pcom` lines (`CURRENT_IRF_PINS.txt` lines 92–95 and 102–105), carrying **nine** pinned figures each: `s_gap` Q1/Q2/Q4/peak, the impact elasticity, and `yhat_au` and `ln_Q` at Q1 and peak. **Eight lines / eighteen figures in total, not twelve.** [stated, first-hand] | The replacement text (L3) says **"four … lines for each forward regime"** and enumerates them. The audit's "six/twelve" is not reproduced and is not published. |
| Item 5: the Q4 `78 % / 22 %` split | Unreproducible. Its cited source `sweep_beta_sgap.m` (`au_pac.mod:1409`) is not in the repository; `git log --all -- '*sweep_beta_sgap*'` shows it deleted at `c1ef051` and no output artefact survives. The residual is also mislabelled (see D1). | Deleted, not restated. Replaced by the reproducible horizon profile (**F**) and the Q13 shares (**M**). |

---

## 5. Number-by-number provenance and arithmetic checks

Every figure that appears in the NEW blocks above.

### 5.1 Read directly from a source

| figure in the new text | value | source |
|---|---|---|
| `s_gap` trough, 10 % `eps_pcom`, REGIME=0 | −4.211 % @ Q13 | **P** line 25 |
| `s_gap` Q1, REGIME=0 | −0.1884 pp | **P** line 29 |
| impact elasticity, REGIME=0 | −0.018837 pp/pp (model sign) ⇒ **+0.0188** appreciation-positive | **P** line 30 |
| impact elasticity, HYBRID | −0.019518 ⇒ **+0.0195** | **P** line 93 |
| impact elasticity, full MCE | −0.018437 ⇒ **+0.0184** | **P** line 103 |
| `s_gap` peak, HYBRID | −0.940 pp @ Q11 | **P** line 92 |
| `s_gap` peak, full MCE | −0.880 pp @ Q11 | **P** line 102 |
| `ln_Q` Q1 / peak, HYBRID | +0.0108 % / +0.388 % @ Q29 | **P** line 95 |
| `ln_Q` Q1 / peak, full MCE | +0.0268 % / +0.153 % @ Q29 | **P** line 105 |
| `ln_Q` peak, REGIME=0 | +0.599 % @ Q43 | **P** line 21 |
| `yhat_au` peak / early dip, REGIME=0 | +0.246 % @ Q39 / −0.083 % @ Q10 | **P** line 20 |
| `pi_au` Q1 | +0.112 %/q | **P** line 27 |
| `piQ` Q1 (**%/quarter, NOT annualised pp** — D7) | +1.409 %/q | **P** line 28, class rule **P** line 6 |
| Q13 attribution shares, REGIME=0 | 63.3 / 21.2 / 10.1 / 3.3 / 2.1 %, UIP-PV zero on impact | **M** lines 1410–1414 |
| NFA/FEER Q13 share, exact | 63.31 % | **M** line 1443 |
| NFA/FEER Q13 share, forward regimes | 78.09 % Hybrid / 84.25 % full MCE | **M** lines 1443–1444; repeated **M** line 3169 |
| `beta_s_tot` | 0.0003 | **M** line 1405 |
| `alpha_s_pi` | 0.01 | **M** line 1402 |
| `alpha_s_uip` | 0.0185 | **M** line 1401 |
| `rho_s` | 0.775 | **M** line 1399 |
| `alpha_s_nfa`, and "calibrated small (unidentified on AU)" | 0.002 | **M** lines 1473–1475 |
| "`alpha_s_nfa=0.002` was never swept"; branch level gains 0.889 vs 0.200 pp/pp | — | **M** line 3170 |
| `theta_nfa` | 0.05 | **M** line 1452 |
| `theta_nfa` CLOSED-BY-OMISSION, three routes 0.0141 (0.0010) / 0.0153 (0.0060, +5.8σ) / 0.0130 (0.0011, hl 53.0q); SSR 8.0–8.7× | — | **M** lines 1456–1466 |
| ADF t ∈ [−0.54,+0.42] vs −2.88 / −3.43; Bohn t = +1.56 / −0.87 | — | **M** lines 1466–1468 |
| `G_FEER` 0.8116 → 3.1214 at `theta_nfa = 0.0130` | — | **M** lines 1468–1470 |
| commodity→FX elasticity profile Q1/Q4/Q8/Q13, BASE (committed) | 0.0188 / 0.1378 / 0.4153 / 0.8551 | **F**, row `BASE 0.002 (committed)` |
| `pi_au` Q1 to 4 d.p. (used in the impact arithmetic) | +0.1116 | **F**, line `eps_pcom pi_au +0.1116@1` |
| impact comparator +0.22–0.27; tightest +0.2206, HAC s.e. 0.0739, t = 2.99, filter-free, 1993:Q2+, nine spec × sub-sample cells | — | **A** lines 43, 192, 246–247, 337 (already published verbatim at S09:469–472 and S11:557–560) |
| forward-regime commodity pins created 2026-07-26 | — | **G**: `git log -S "10% eps_pcom: s_gap Q1 -0.1952" -- dynare/CURRENT_IRF_PINS.txt` ⇒ `4e3d4db  2026-07-26  fix(pins): emit per-regime commodity pins …` |

### 5.2 Derived — arithmetic shown

| derived figure | computation | result | used in |
|---|---|---|---|
| direct-leg impact contribution | `beta_s_tot × 10 pp × 100` = `0.0003 × 10 × 100` | **0.300 pp** | L1 |
| PPP-leg impact offset | `alpha_s_pi × pi_au(Q1) × 100` = `0.01 × 0.1116 × 100` | **0.1116 pp** | L1 |
| **closure check** | `0.300 − 0.1116` | **0.1884 pp = the pinned `s_gap Q1 −0.1884`** ✔ | L1 |
| why no other leg is live at t = 1 | `rho_s*s_gap(-1)`, `alpha_s_rlong*Δr_long(t-1)` and `alpha_s_nfa*(nfa_gdp(-1)−nfa_bar(-1))` all read `t−1` (zero at t = 1); `pv_i_uip` contributes exactly zero on impact | structural | L1 |
| branch level gain, production VAR | `0.002/(1−0.775)×100` | **0.8889 → 0.889 pp/pp** ✔ matches **M**:3170 | L2, L5 |
| branch level gain, forward branch | `0.002×100` | **0.200 pp/pp** ✔ matches **M**:3170 | L2, L5 |
| FEER chain gain multiplier | `1/theta_nfa = 1/0.05` | **20** | L5 |
| impact undershoot vs tightest comparator | `0.2206 / 0.018837` | **11.71× ⇒ "roughly 12×"** | L1, L5 |
| … vs comparator range | `0.22/0.018837 = 11.68`; `0.27/0.018837 = 14.33` | 11.7–14.3×, "roughly 12×" is the tightest-cell figure and the conservative statement | L1, L5 |
| undershoot implied by the **retracted** comparator | `0.062 / 0.018837` | **3.29× ⇒ "3.3×"** — so substituting the honest comparator moves the model **further** from the data, as required | L1 |
| undershoot, forward regimes | `0.2206/0.019518 = 11.30`; `0.2206/0.018437 = 11.97` | ⇒ "roughly 12×, uniformly across regimes" ✔ | L5 |
| forward-regime appreciation vs VAR | `0.940/4.211 = 0.223`; `0.880/4.211 = 0.209` | ⇒ "roughly a fifth" | L6 |
| attribution shares sum | `63.3+21.2+10.1+3.3+2.1` | **100.0** ✔ | sanity |
| interest-rate legs vs FEER | `2.1 + 10.1 = 12.2 < 63.3` | supports "more than all of its interest-rate legs combined" | L2 |

### 5.3 Cross-references used in the new text — all verified to exist

`sec:rer` (S09:360) · `sec:nfa` (S09:310) · `sec:trade` (S09:8) · `eq:s_gap` (S09:395) ·
`sec:properties:other_shocks` (S11:350) · `sec:properties:peer` (S11:500).
**Note:** the label is `sec:properties:peer`, singular — not `:peers`.

### 5.4 Macros used — all already in use in the same files

`\gap{s}`, `\gap{y}^{au}`, `\trend{}`, `\secm`, `\secnm`, `\eqref`, `\textbf`, `\emph`,
`\texttt`, `\citep`, `itemize`. The only environment newly introduced is `itemize` inside
S11 §`peer`; `itemize` is used elsewhere in the RDP, and the block sits inside ordinary body text,
not inside a float.

---

## 6. What this claim set does NOT do

- It does not change `alpha_s_nfa`, `theta_nfa`, `beta_s_tot`, or any other parameter, equation or
  stderr. No `.mod` edit is proposed or implied.
- It does not resolve the (`alpha_s_nfa`, `theta_nfa`) question. It discloses it, names both
  parameters, states that they are undecided and coupled, and states which of them the evidence
  bears on.
- It does not touch items 1, 8–14, 16–31 of the audit.
- It leaves S11:383's stale `(2026-07-25 vintage)` provenance label alone (audit item 25, LOW,
  another author's locus) even though L6 edits the paragraph 13 lines above it. Flagging, not
  fixing: the figures under that label were re-verified as correct in this pass
  (`+0.599` / `−0.083` / `−4.211`, **P** lines 20–21, 25) but relabelling a provenance line without
  sweeping every cell under it is the wrong direction.
- It does not rebuild the PDF.

## 7. One thing the orchestrator should route elsewhere

`S09_trade.tex:711` sources the commodity-diagnosis figures to *"CURRENT\_IRF\_PINS.txt, production
VAR, REGIME=0, **2026-07-25 vintage**"*. The pin file header now reads *"2026-07-27 comment
retractions + inert COMFX estimate"* (**P** line 1). The figures at that site
(`+0.599 @Q43`, `+0.246 @Q39`, `−4.211 @Q13`, `−0.083 @Q10`, `+0.112`, `+1.409`) are all correct
against the current pin file — only the vintage label is stale. Same class as audit item 25;
not fixed here.
