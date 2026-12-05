<!-- model-sha1: f6c35d675e6fd0d808635965351f474a02b0323e | repo-head: f5ca2c6 | flags:  | written: 2026-12-05 -->
# Programme RW Stage 3: the skeleton, and the guards that move at landing

## The skeleton
- **Location:** `documentation/rdp/sections_rw/` (W01 to W08; W05 and W06 are shells over W05a/W05b and W06a/W06b) and
  `documentation/rdp/main_rw.tex`. They are written by `tools/make_skeleton.py`.
- **Builds:** `tectonic main_rw.tex`, exit 0. None of the new generated tables is overfull.
- **Undefined references:** 26. These are labels that the appendices cite and that still live in the old sections. The drafters carry
  each label with its content.
- **The current paper is untouched.** `main.tex` and `sections/` still build and are still what the guards read until landing.

## Guarded content: the drafters keep it intact and the landing commit re-points the guard
| guard | reads today | what it reads | new home |
|---|---|---|---|
| Check U `auspac/aux/check_auspac_irf.py` | `sections/S02_overview.tex` (and S11) | the endo / declared / aux / exo dimension claims (regex on their sentence) | §2.7, `W02_glance.tex` |
| Check I `auspac/aux/check_paper_dims.py` | `sections/S02_overview.tex` | dimension claims scoped by the word "auspac" or "the dd model" | §2.7, `W02_glance.tex` |
| Check SB `auspac/aux/check_paper_scoreboard.py` | `sections/S11_properties.tex` | `tab:properties_dd_scoreboard`, the D rows | §7.3, `W07_properties.tex` |
| Check S10T `auspac/aux/check_paper_response_tables.py` | `sections/S10_fiscal_monetary.tex`, `sections/S11_properties.tex` | `tab:dd_fiscal_monetary_responses`, `tab:properties_dd_monetary` | §7.2 and §7.3, `W07_properties.tex` |
| Check P `auspac/aux/check_paper_irf.py` | `sections/S11_properties.tex` | its claim registry | §7, `W07_properties.tex` |
| Check TT | `tables/tab_s11_auspac_three_regime.tex` | generated; `\input` in §7.3 | unchanged |

**Rule for the drafters:**
- keep these tables, with their labels, cell layout and regex-matched sentences, byte-compatible;
- move them, and change numbers only by regenerating them;
- never retype a guarded cell.

**At landing (Stage 6):**
- `sections_rw/` replaces `sections/` and `main_rw.tex` replaces `main.tex`;
- each guard's path is re-pointed in the same commit, and each guard is run before the commit.
