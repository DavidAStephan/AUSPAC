#!/usr/bin/env python3
"""sp_close4_text.py -- SPMC2 hand acts (text): S11's comparison table, footnote and prose, DISCLOSURES 42 and the comparator README re-read off the
close's re-run (SUMMARY_peaks.md / auspac_ddform.csv, record dd9b5b935bc1, register §1.-993). Anchors asserted once."""
import pathlib
REPO = pathlib.Path(__file__).resolve().parents[5]
def rep(rel, pairs):
    p = REPO / rel; s = p.read_text(encoding='utf-8')
    for a, b in pairs:
        assert s.count(a) == 1, '%s anchor %dx: %r' % (rel, s.count(a), a[:80]); s = s.replace(a, b)
    p.write_text(s, encoding='utf-8'); print('edited', rel)
S = 'documentation/rdp/sections/S11_properties.tex'
rep(S, [
 ("(overlay run on 98161965063a at the close SPMC1, register §1.-976)", "(overlay run on dd9b5b935bc1 at the close SPMC2, register §1.-993)"),
 ("none empty or failed; register \\S1.-976).", "none empty or failed; register \\S1.-993)."),
 ("& backward $-0.68$; hybrid $-0.59$; full MCE $-0.37$ & $-0.28$ / $-0.35$ / $-0.32$ \\\\[0.2em]", "& backward $-0.68$; hybrid $-0.59$; full MCE $-0.37$ & $-0.28$ / $-0.36$ / $-0.34$ \\\\[0.2em]"),
 ("(ECB-BASE Fig D.3) & $-0.53$ & $-0.27$ (R0) \\\\[0.2em]", "(ECB-BASE Fig D.3) & $-0.53$ & $-0.28$ (R0) \\\\[0.2em]"),
 ("& VAR-based $-0.21$; hybrid $-0.34$; MCE $-0.28$ & $-0.28$ / $-0.35$ / $-0.32$ \\\\[0.2em]", "& VAR-based $-0.21$; hybrid $-0.34$; MCE $-0.28$ & $-0.28$ / $-0.36$ / $-0.34$ \\\\[0.2em]"),
 ("full MCE $+1.19$ & $+1.19$ / $+1.25$ / $+1.24$ \\\\[0.2em]", "full MCE $+1.19$ & $+1.19$ / $+1.25$ / $+1.26$ \\\\[0.2em]"),
 ("(FR-BDF 2019: $+1.15$) & $+1.14$ / $+1.14$ / $+1.15$ \\\\[0.2em]", "(FR-BDF 2019: $+1.15$) & $+1.15$ / $+1.15$ / $+1.16$ \\\\[0.2em]"),
 ("& $+1.24$ / $+1.24$ / $+1.28$ within two quarters \\\\[0.2em]", "& $+1.25$ / $+1.25$ / $+1.28$ within two quarters \\\\[0.2em]"),
 ("(ECB-BASE Fig D.8) & $+0.18$ & $+0.18$ / $+0.18$ / $+0.20$ \\\\[0.2em]", "(ECB-BASE Fig D.8) & $+0.18$ & $+0.18$ / $+0.18$ / $+0.18$ \\\\[0.2em]"),
 ("(FR-BDF 2026 Fig 4.2.1) & $-0.19$ & $-0.03$ / $-0.03$ / $-0.08$ \\\\[0.2em]", "(FR-BDF 2026 Fig 4.2.1) & $-0.19$ & $-0.03$ / $-0.03$ / $-0.09$ \\\\[0.2em]"),
 ("(ECB-MC Fig 10) & $-0.39$ to $-0.54$ & $-0.05$ / $-0.05$ / $-0.14$ \\\\[0.2em]", "(ECB-MC Fig 10) & $-0.39$ to $-0.54$ & $-0.05$ / $-0.05$ / $-0.16$ \\\\[0.2em]"),
 ("& $+0.81$ at quarter 40 & $+0.77$ / $+0.77$ / $+0.77$ \\\\[0.2em]", "& $+0.81$ at quarter 40 & $+0.77$ / $+0.77$ / $+0.79$ \\\\[0.2em]"),
 ("(FR-BDF 2019 Fig 5.2.6) & $-0.47$ & $-0.12$ / $-0.12$ / $-0.12$ \\\\", "(FR-BDF 2019 Fig 5.2.6) & $-0.47$ & $-0.17$ / $-0.17$ / $-0.17$ \\\\"),
 ("close (record 98161965063a, register \\S1.-976).", "close (record dd9b5b935bc1, register \\S1.-993)."),
 ("in every regime ($-0.28$ to $-0.35$\nagainst $-0.37$ to $-0.68$)", "in every regime ($-0.28$ to $-0.36$\nagainst $-0.37$ to $-0.68$)"),
 ("at $-0.09$ to $-0.12$ points on the record,", "at $-0.09$ to $-0.13$ points on the record,"),
 ("On permanent world demand the model now matches ECB-BASE's $+0.18$ in R0 and HY ($+0.20$ in MCE),", "On permanent world demand the model now matches ECB-BASE's $+0.18$ in every regime,"),
 ("The term-premium transmission is now well below the class: $-0.03$ to $-0.08$ against FR-BDF 2026's $-0.19$, and $-0.05$ to $-0.14$\n",
  "The term-premium transmission is now well below the class: $-0.03$ to $-0.09$ against FR-BDF 2026's $-0.19$, and $-0.05$ to $-0.16$\n"),
 ("reaches $+0.77$ at quarter 40 against FR-BDF 2019's $+0.81$.", "reaches $+0.77$ to $+0.79$ at quarter 40 against FR-BDF 2019's $+0.81$."),
 ("consumption in every regime, by $0.039$ per cent at quarter 10 in R0 and HY and $0.043$ per cent at quarter 10 in MCE,",
  "consumption in every regime, by $0.025$ per cent at quarter 9 in R0 and HY and $0.030$ per cent at quarter 10 in MCE,"),
])
rep('auspac/scenario/DISCLOSURES.txt', [
 ("the model gives -0.03 / -0.08 (R0 / MCE) against FR-BDF 2026's -0.19 and -0.05 / -0.14 against ECB-MC's -0.39 to -0.54 (close SPMC1, §1.-976;",
  "the model gives -0.03 / -0.09 (R0 / MCE) against FR-BDF 2026's -0.19 and -0.05 / -0.16 against ECB-MC's -0.39 to -0.54 (close SPMC2, §1.-993; at SPMC1 -0.03 / -0.08 and -0.05 / -0.14;"),
])
rep('research/comparators/comparator_overlays_2026-09-29/README.md', [
 ("**SP phase close SPMC1 (2026-10-23, register §1.-976): the overlays and `SUMMARY_peaks.md` are re-run on the record 98161965063a**",
  "**SP phase close SPMC2 (2026-10-24, register §1.-993): the overlays and `SUMMARY_peaks.md` are re-run on the record dd9b5b935bc1** "
  "(`sp_close4.sh`, 38 batches, 0 failed rows, 0 EMPTY, 192 cells). [superseded 2026-10-24] **SP phase close SPMC1 (2026-10-23, register §1.-976): the overlays and `SUMMARY_peaks.md` are re-run on the record 98161965063a**"),
])
