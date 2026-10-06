function out = pf_spiral_present(p, PLO, PHI)
% pf_spiral_present — IS THE UNANCHORED DISINFLATION SPIRAL PRESENT FOR A HOST?
% The band test behind the PF phase-2 NEGATIVE CONTROL. Register §1.-248 (the principal's
% ruling, "implement B"). PURE FUNCTION: no globals, no files, no model — so it can be
% self-tested against synthetic inputs, which is the whole point (§1.-56: a control that
% cannot be seen to FAIL proves nothing).
%
%   out = pf_spiral_present(p)                 % the LIVE band
%   out = pf_spiral_present(p, PLO, PHI)       % an explicit band (controls only)
%   st  = pf_spiral_present('--selftest')      % ⭐ the controls, which must FAIL on cue
%
% THE OBJECT. On the trend-OFF no-shock path the twin runs an unanchored disinflation
% spiral: the mining capacity chain's mechanical drag feeds slack while the adaptive PIBAR
% follows realized inflation down, and a host's price-target drift ends up PARKED BETWEEN
% the twin's real BGP rate (gR, from AU_ELS_L) and its nominal one (gN = gR + au_pi_ss/100)
% instead of converging to either. That pathology is RULED AND KNOWN (§1.-225(3)) — it is
% why the trend-off terminal-PE derivation was retired — and this is the direct test of it.
%
%   p = (gObs - gR)/(gN - gR)      the drift's normalised position, real -> nominal
%   PRESENT  iff  p in [PLO, PHI]  ("near NEITHER rate")
%
% ⛔⛔ WHAT THIS IS NOT, AND IT IS THE MOST IMPORTANT LINE IN THE FILE. This is NOT
% pf_termpe's classifier and it does not replace, wrap or soften it. THAT classifier is
% a LIVE SAFETY ASSERT deciding whether PE* may be pinned for a host; it protects every
% forward number the twin reports. This is a SEPARATE negative control that had been using
% the classifier's EXCEPTION as a PROXY for a question the classifier was never asked.
% [superseded 2026-09-03, ladder row 4b-M5 (register §1.-293)] this paragraph read "pf_termpe's
% 0.45 classifier ... it is behaving correctly, and §1.-248(4) forbids touching it" — that was the
% boundary of §1.-248's OWN authorisation. Row 4b-M5 replaced the classifier's typed rates with
% each host's own trend-half drift (pf_own_rate), on the principal's instruction; p is still
% computed on the typed rates and this band instrument reads it unchanged, on a refused path too
% (pf_termpe('--last')).
%
% ⭐⭐ WHY THE PROXY HAD TO GO, MEASURED NOT ARGUED (trap 62). pf_termpe refuses exactly when
% min(|p|,|p-1|) >= 0.45, i.e. p in [0.45, 0.55]. AU_PQ's trend-off drift moved 2.8205e-03 ->
% 2.7981e-03 — 0.79 % — and p went 0.45128 -> 0.44770, crossing the edge by 0.0023, i.e.
% 0.23 % of the gap. The BINARY control flipped and narrated "the spiral healed silently",
% a causal claim its own numbers refute: on the SAME run the other five PAC hosts sat at
% p = 0.00000 / 0.00085 / 0.00634 / 0.03091 / 0.04135 while AU_PQ sat at 0.44771 — 10.8x the
% largest of them and dead centre between the two rates. Nothing healed.
%
% ⭐ AND THE NEW TEST IS A STRICT SUPERSET OF THE OLD ONE, WHICH IS A PROOF AND NOT A HOPE:
% [0.45, 0.55] SUBSET OF [0.15, 0.85], so EVERY configuration that made the old control fire
% still makes this one fire. The control cannot have become weaker. Controls C-B2 and C-B5
% test that numerically at both classifier edges.
%
% ⚠ THE BAND IS TYPED AND PINNED, NEVER RE-DERIVED FROM THE RUN IT JUDGES. A threshold
% re-derived each run from the thing it tests is defeated by a global drift and would never
% fire. What travels with the verdict instead is the MARGIN, printed every run, so the next
% marginal move is visible BEFORE it crosses (§1.-228's instrumentation doctrine — the only
% reason today's knife-edge was catchable at all).
%
% OUT   .p .PLO .PHI      inputs, echoed
%       .margin           min(p-PLO, PHI-p)  — SIGNED: >= 0 is PRESENT, |margin| is the
%                         distance to the nearest edge. One number, both facts.
%       .present          logical, elementwise
%       .verdict          'PRESENT' / 'ABSENT' per element (cellstr)

if nargin >= 1 && (ischar(p) || isstring(p)) && strcmp(char(p), '--selftest')
    out = local_selftest();
    return
end

% ⭐⭐⭐ THE BAND, FIXED IN ADVANCE WITH ITS DERIVATION (§1.-248(5); prereg
% research/model_build/dd_twin_port/spiral_control_2026-09-01/PREREG_B_SPIRAL_CONTROL.md §2).
% PLO = 0.15 IS DERIVED FROM THE FIVE CONVERGED HOSTS AND NOT FROM AU_PQ: on the trend-off
% path the five hosts that HAVE converged to a BGP rate sit at p <= 0.041355 (AU_HH_COR), and
% 0.15 is 3.6x the largest of them — comfortably above the observed "converged" scale, so a
% host must travel a long way toward a rate before this control calls the spiral gone.
% PHI = 0.85 is its mirror (1 - PLO): the test is TWO-SIDED, because a host converged to the
% NOMINAL rate is equally "not parked between". ⛔ AU_PQ's own p = 0.4477 played NO part in
% choosing either edge and would not have changed them — any PLO in (0.042, 0.447) is
% consistent with the same derivation. Choosing a threshold after seeing which one passes is
% the failure CLAUDE.md names, and it is why these two numbers were written down first.
if nargin < 2 || isempty(PLO), PLO = 0.15; end
if nargin < 3 || isempty(PHI), PHI = 0.85; end
assert(isscalar(PLO) && isscalar(PHI) && PLO < PHI, ...
       'pf_spiral_present: the band must satisfy PLO < PHI (got %g, %g)', PLO, PHI);
assert(isnumeric(p), 'pf_spiral_present: p must be numeric (or the ''--selftest'' switch)');

pp  = p(:).';
out = struct();
out.p      = pp;
out.PLO    = PLO;
out.PHI    = PHI;
out.margin = min(pp - PLO, PHI - pp);
% ⚠ a NaN p (tail mode, or a host whose classification never ran) is NOT present. NaN >= 0 is
% false in MATLAB, so this is already right — asserted here so it stays right.
out.present = out.margin >= 0;
out.verdict = repmat({'ABSENT'}, 1, numel(pp));
out.verdict(out.present) = {'PRESENT'};
end


% =====================================================================================
function s = local_selftest()
% ⭐ THE CONTROLS. §1.-56: a control that does not visibly FAIL proves nothing. C-B1 and C-B3
% MUST classify ABSENT — they are the ones that demonstrate this instrument can say no.
% ⚠ C-B4 is NOT here: it is a LIVE-DATA control (the stored p must agree with gObs/gR/gN read
% from the same termpe_tbl row) and it belongs where the table is, in pf_phase2_probe.
s = struct('ok', true, 'lines', {{}});
% the PINNED band travels WITH the self-test result, so a caller printing the band into a
% report cannot print one number while the instrument uses another.
bandEcho = pf_spiral_present(0.5);
s.PLO = bandEcho.PLO;
s.PHI = bandEcho.PHI;
    function rec(tag, pass, txt)
        s.ok = s.ok && pass;
        s.lines{end+1} = sprintf('%-5s %-62s : %s', tag, txt, string(pass));
    end

% C-B1  a CONVERGED host — the observed scale of the five non-AU_PQ hosts — must be ABSENT,
%       i.e. this control would FAIL. Without this the band could be [0,1] and prove nothing.
r = pf_spiral_present(0.02);
rec('C-B1', ~r.present && abs(r.margin - (0.02-0.15)) < 1e-12, ...
    'synthetic p = 0.02 (converged to REAL) -> ABSENT, control FAILS');

% C-B2  the classifier's LOWER edge must be PRESENT — half of the superset property.
r = pf_spiral_present(0.45);
rec('C-B2', r.present, 'synthetic p = 0.45 (pf_termpe''s lower edge) -> PRESENT');

% C-B3  ⭐ the UPPER edge of the band, which TODAY'S DATA NEVER EXERCISES. A host converged to
%       the NOMINAL rate is not parked either. This is where a sign or a (1-p) slip would hide.
r = pf_spiral_present(0.98);
rec('C-B3', ~r.present && abs(r.margin - (0.85-0.98)) < 1e-12, ...
    'synthetic p = 0.98 (converged to NOMINAL) -> ABSENT, control FAILS');

% C-B5  the classifier's UPPER edge must be PRESENT — the other half of the superset property,
%       [0.45,0.55] SUBSET [0.15,0.85], at the edge today's data cannot reach.
r = pf_spiral_present(0.55);
rec('C-B5', r.present, 'synthetic p = 0.55 (pf_termpe''s upper edge) -> PRESENT');

% C-B6  the instrument must be VECTOR-CORRECT and NaN-SAFE: a mixed vector must classify
%       elementwise, and a NaN (tail mode) must be ABSENT rather than silently present.
r = pf_spiral_present([0.02 0.4477 0.98 NaN]);
rec('C-B6', isequal(r.present, [false true false false]) && numel(r.verdict) == 4, ...
    'a mixed vector [0.02 0.4477 0.98 NaN] classifies elementwise, NaN ABSENT');

% C-B7  the band is the PINNED one. If a future edit moves PLO/PHI, this line changes and the
%       diff shows it — the band cannot drift silently the way the prose sweep list did.
r = pf_spiral_present(0.5);
rec('C-B7', r.PLO == 0.15 && r.PHI == 0.85, ...
    'the LIVE band is the pinned [0.15, 0.85], not a caller''s');

s.lines{end+1} = sprintf('%-5s %-62s : %s', '', 'BAND INSTRUMENT SELFTEST', ...
                         string(s.ok));
end
