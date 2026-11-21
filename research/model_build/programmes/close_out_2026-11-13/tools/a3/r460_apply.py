#!/usr/bin/env python3
"""r460_apply.py -- RULING R460 (the principal, 2026-11-21: "confirm all three"; register 1.-1196): R456, R458 and R459 confirmed, the
world-efficiency real wage accepted. Writes the register entry and the CURRENT STATE header, and turns the "agent-provisional" clause of
the long-run pin's owner texts written at HHF2 into the confirmation (the form of R454's edit). Run once, after the landing tail: it
stops if an anchor is missing or the entry is already there. Disclosure lines 85, 87 and 88 keep their text until the next landing tail
(the eight EXAMPLE reports carry them as written; the precedent of line 83 under R454)."""
import os
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..', '..', '..'))
reg = os.path.join(ROOT, 'research', 'open project issues.md'); pin = os.path.join(ROOT, 'auspac', 'aux', 'lr_pin.txt')
s = open(reg, encoding='utf-8').read(); assert '### 1.-1196 ' not in s
entry = (
"### 1.-1196 ⚖⭐⭐⭐ 2026-11-21: [dd-form production] ⚖ **RULING R460 (the principal, 2026-11-21: \"confirm all three\"): R456 (row FQ, §1.-1192), R458 (row HH3, §1.-1194) AND R459 (the full battery HHF2's long-run pin and FIX 1, §1.-1195) ARE CONFIRMED; rows FQ and HH3 are LANDED, no longer provisional. The world-efficiency real wage at 1.07 is ACCEPTED (\"1.07 vs 1.04 seems ok unless you are worried by that change\"). The principal: \"commit\".**\n"
"<!-- model-sha1: d64eafbd88678a6df826c7f41dec1db429285810 | repo-head: 0f8cc97 | flags:  | written: 2026-11-21 -->\n"
"- **What was put to the principal** (the morning report on HHF2, then a table of the three rulings). R456: the equilibrium real exchange rate reads a mining-capacity step at 0.186, calibrated by the rule that long-run net foreign assets do not move. R458: the consumption target on non-property income with three household balance-sheet stocks at 0.0095, landed provisionally on a light battery; the full battery has now run and broke no wall. R459: the row stays landed after the full battery, its 45 added long-run rows pinned open, FIX 1 in the launch-path builder. The recommendation was to confirm all three. The reply: \"confirm all three\".\n"
"- **The real wage.** Asked whether +1.07 after a 1 % world-efficiency rise (required 1.00, tolerance 0.05) is acceptable, the principal replied: \"1.07 vs 1.04 seems ok unless you are worried by that change\". The agent's answer, given before the confirmation: not worried enough to hold the row; the comparison is 1.046 to 1.050 before the row (1.040 is the income switch off alone), so the row adds about 0.02; it is a permanent level effect in all three regimes, the mechanism is NOT traced, and the family has deepened twice (row DW, then row HH3). Accepted as it stands; the rows stay pinned open with their owners. A trace of the underlying gap is not ordered.\n"
"- **Acts.** The \"agent-provisional\" clause of the 45 owner texts written at HHF2 in `auspac/aux/lr_pin.txt` now reads as confirmed under R460 (`research/model_build/programmes/close_out_2026-11-13/tools/a3/r460_apply.py`); the CURRENT STATE header; the rulings index. Disclosure lines 85, 87 and 88 keep their text (\"PROVISIONAL\", \"AGENT-PROVISIONAL\") until the next landing tail, because the eight EXAMPLE reports carry them as written (the precedent of line 83 under R454): read them with this entry.\n"
"- **Still open, not ruled here.** Why row IOC2's share path still trends at quarter 400 (§1.-1195); the appreciation-consumption route of §1.-1194; R444, R438, R436, R429 PROVISIONAL; the owners of the six long-run rows of §1.-1179.\n\n")
anc = '### 1.-1195 ✅⚖⭐⭐⭐ 2026-11-21:'; assert s.count(anc) == 1; s = s.replace(anc, entry + anc)
h0 = '> ⭑⭑⭑ **CURRENT STATE (2026-11-21 morning, §1.-1138..-1195).'; assert s.count(h0) == 1
i = s.index(h0); j = s.index('\n', i); oldh = s[i:j]; newh = oldh
rep = [('CURRENT STATE (2026-11-21 morning, §1.-1138..-1195)', 'CURRENT STATE (2026-11-21 midday, §1.-1138..-1196)'),
       ("RULING R459 (AGENT-PROVISIONAL, the principal's to confirm or reverse): row HH3 stays landed and its 45 added long-run rows are pinned open.",
        "RULING R460 (the principal, 2026-11-21: \"confirm all three\"; §1.-1196) CONFIRMS R456, R458 and R459: rows FQ and HH3 are LANDED, no longer provisional, and row HH3's 45 added long-run rows are pinned open; the world-efficiency real wage at 1.07 is accepted."),
       ('ROW HH3 (R458, the principal: "Land the passing design provisionally"; PROVISIONAL):', 'ROW HH3 (R458, confirmed R460):'),
       ("ROW FQ (§1.-1192; R456 AGENT-PROVISIONAL, the principal's to confirm or reverse) stands.", 'ROW FQ (§1.-1192; R456, confirmed R460) stands.'),
       ('plus 45 under R459);', 'plus 45 under R459, confirmed R460);')]
for a, b in rep:
    assert newh.count(a) == 1, a[:70]; newh = newh.replace(a, b)
oldmark = oldh.replace('> ⭑⭑⭑ **CURRENT STATE', '> ⚪ **[superseded 2026-11-21, §1.-1196]** ⭑⭑⭑ **CURRENT STATE', 1)
s = s[:i] + newh + '\n' + oldmark + s[j:]
t = open(pin, encoding='utf-8').read(); a = "R459 agent-provisional, the principal's to confirm or reverse"; b = 'R459, confirmed by the principal under R460, register §1.-1196'
n = t.count(a); assert n == 45, n
open(pin, 'w', encoding='utf-8').write(t.replace(a, b)); open(reg, 'w', encoding='utf-8').write(s); print('R460: register entry and header written; %d owner texts confirmed' % n)
