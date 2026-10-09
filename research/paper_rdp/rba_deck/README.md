> ⛔ **WITHDRAWN 2026-10-09 (row DB6.2, register §1.-777).** This July 2026 deck describes the levels model (AU-PAC), now the frozen
> feature reference, not the model of record (the dd model, `auspac/`). Its equations, dimensions and impulse responses are the
> reference's. Do not present it as AUSPAC. The current description is the RDP (`documentation/rdp/`, Sections 2-12) and
> `auspac/KNOWN_LIMITATIONS.md`; a deck for the model of record would be rebuilt from Sections 2 and 11.

# AU-PAC — RBA briefing deck

A 31-slide technical briefing on the AU-PAC model for RBA colleagues:
model design & the PAC engine → the five-way industry split → key equations → IRFs / model properties.

## Files

| File | Use |
|---|---|
| **`AUSPAC_RBA_briefing.pdf`** | **Primary.** 31 pages, one per slide. Equations typeset with MathJax then printed — portable, offline, renders identically everywhere. Send this. |
| `AUSPAC_RBA_briefing.html` | Self-contained reveal.js deck for **presenting live** (arrow keys, `F` = fullscreen, `S` = speaker notes). Images are embedded; MathJax loads from CDN, so it needs internet to typeset the equations. |
| `AUSPAC_RBA_briefing.pptx` | **Editable** PowerPoint. Equations are native Office math (OMML) — they render in **Microsoft PowerPoint** but *not* in LibreOffice/Impress. Fixed-size slides don't auto-shrink, so re-check the densest slides after any edit. |
| `AUSPAC_RBA_briefing.md` | Pandoc-Markdown **source of truth** for all three outputs. |
| `deck_style.html` | CSS/JS injected into the reveal.js build (compact typography, one-slide-per-page). |
| `make_charts.py` | Regenerates the three figures in `assets/` from the pinned IRF CSVs. |
| `assets/` | `irf_regime_monetary.png`, `irf_shock_gallery.png`, `industry_shares.png`. |

## Provenance of the numbers

- **Equations & parameters** — extracted from `documentation/AUSPAC_WORKING_PAPER.tex` (§§2–16). Values are the *live/deployed* ones (e.g. Taylor β_u = 64.4 ≡ 0.64 %/q per pp; UIP α = 0.0185; wage slack ≈ 0.34 %/q per pp).
- **IRF charts** — only paper-pinned, unit-verified series were used:
  - regime comparison ← `dynare/regime_irf_{VAR,HYBRID,MCE}.csv` (reproduce the pinned monetary peaks);
  - shock gallery / commodity table ← `dynare/paper_irf_peaks.txt` (REGIME=0 production).
  - The full-variable `irf_monetary_*.csv` files were **deliberately not used** — their internal scaling is inconsistent and could misstate magnitudes.

## Regenerate

```bash
cd research/paper_rdp/rba_deck
python3 make_charts.py                       # figures

# reveal.js HTML (self-contained; math via CDN)
pandoc AUSPAC_RBA_briefing.md -t revealjs -s --slide-level=2 --mathjax \
  -V theme=white -V revealjs-url=https://unpkg.com/reveal.js@4.6.1 \
  -V width=1060 -V height=740 -V margin=0.045 \
  --include-in-header=deck_style.html --embed-resources \
  -o AUSPAC_RBA_briefing.html

# PDF (needs Google Chrome; MathJax executes, then print)
"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
  --headless=new --disable-gpu --no-pdf-header-footer \
  --virtual-time-budget=25000 --run-all-compositor-stages-before-draw \
  --print-to-pdf=AUSPAC_RBA_briefing.pdf \
  "file://$PWD/AUSPAC_RBA_briefing.html?print-pdf"
# then drop the trailing blank page (reveal emits one)

# editable PowerPoint
pandoc AUSPAC_RBA_briefing.md -t pptx --slide-level=2 -o AUSPAC_RBA_briefing.pptx
```
