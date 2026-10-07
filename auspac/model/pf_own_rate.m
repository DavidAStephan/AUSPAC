function out = pf_own_rate(dT, dR, Tn, pss, GAPW, SPRW)
% pf_own_rate — CAN A PAC HOST's TERMINAL PE* BE PINNED TO ITS OWN TARGET LAW's RATE?
% Ladder row 4b-M5 (T18), register §1.-292/-293, PREREG_4BM5B_OWN_RATE_CLASSIFIER.md (2026-09-03).
% PURE FUNCTION: no globals, no files, no model — so it can be self-tested on synthetic
% inputs (§1.-56: a control that cannot be seen to FAIL proves nothing). pf_termpe calls it
% per host and THROWS on its verdict; nothing here throws.
%
%   out = pf_own_rate(dT, dR, Tn, pss)            % the live walls
%   out = pf_own_rate(dT, dR, Tn, pss, GAPW, SPRW) % explicit walls (controls only)
%   st  = pf_own_rate('--selftest')                % ⭐ the controls, which must FAIL on cue
%
% THE OBJECT. The PF terminal condition is PE* = ec*g/(1-(1-ec)*beta) with g the target's
% asymptotic drift. §1.-70's doctrine: pin to the MODEL's OWN SUSTAINED moments. Until row
% 4b-M5 the classifier compared the target's early-window drift gObs against two TYPED rates
% — gR (AU_ELS_L's trend) and gN = gR + au_pi_ss/100 — and refused when it sat near neither.
% §1.-292 measured that (i) the price target's drift on the shipped path is its TREND HALF's
% drift to 4.7e-7 (AU_PQ_O = markup over nominal ULC, sustained across four windows at spread
% 0.02), (ii) that drift is 1.35 %/q — above BOTH typed rates, because the joint model on the
% shipped baseline sustains inflation above pi_ss under PF (a MODEL property: 0 % of it moves
% when the terminal pin is moved), and (iii) the typed rates mis-pin PE* on two hosts even
% where they classify (AU_N +45.9 %, AU_PQ_NM -12.6 %). A typed rate is therefore not the
% model's own sustained moment; the trend half's drift IS.
%
% THE TEST, two walls, both PINNED and both printed every run (§1.-228's margin doctrine):
%   gObs  = mean target drift over the classifier's early window (25-50 % of the path)
%   gOwn  = mean drift of the target's TREND HALF over the same window — the half the host's
%           own growth-neutrality term names (build_joint_mce reads it off the compiled host)
%   (1) GAP WALL     |gObs - gOwn| < GAPW = 0.45*au_pi_ss/100   -- the gap half carries no drift.
%       ⚠ THE WIDTH IS THE OLD WALL's, UNCHANGED: 0.45*(gN - gR) = 0.45*au_pi_ss/100 = 2.8125e-3
%       at au_pi_ss = 0.625. What changed is the CENTRE (a per-host named rate, not a typed
%       one), which is what SYNTHESIS T18 and the session prompt of 2026-09-03 asked for. It is
%       NOT a wider wall (§1.-249's relaxed-guard move is forbidden and was not made).
%   (2) SPREAD WALL  spread(gOwn over windows 13-25 / 38-50 / 63-75 %) / |mean| < SPRW = 0.30
%       -- the trend half's drift is SUSTAINED, so a constant terminal condition exists at
%       all. This is the hazard the old typed-rate test was standing in for ("no asymptotic
%       drift to pin to", pf_phase2's four-window table). The fourth window (87-99 %) is
%       REPORTED, not walled: it lies inside the terminal condition's own reach on the
%       zero-terminal seed path the fixed point's first pass solves.
%       ⭐ 0.30 DERIVED, NOT TUNED (register §1.-292): trend-half spreads measured on the L23B
%       path are 0.00-0.03 across six hosts (0.02 for AU_PQ_O), 0.02-0.13 under the residual-
%       free baseline; the 2026-08-30 disinflation spiral measured 1.51 (1.08 with omega = 0)
%       on the same statistic (PREREG_PF_ANCHOR_OMEGA0.md). 0.30 sits 2.3x above the largest
%       passing value and 3.6x below the smallest spiral. Controls S4/S5 test both edges.
%
% OUT  .gObs .gOwn .gapdrift .dist (|gapdrift|/GAPW: < 1 accepts, ~1 too close to call)
%      .fourT .fourR (drifts over the four windows, target | trend half) .spread (windows 1-3
%      of the trend half) .spreadR4 (all four, reported) .late (75-95 %) .tail (last 20)
%      .ok_gap .ok_spread .ok .msg (the refusal text, '' when ok) .GAPW .SPRW

SPRW_PIN = 0.30;                       % PINNED — see the derivation above
if nargin >= 1 && (ischar(dT) || isstring(dT)) && strcmp(char(dT), '--selftest')
    out = selftest(SPRW_PIN); return;
end
if nargin < 5 || isempty(GAPW), GAPW = 0.45*pss/100; end
if nargin < 6 || isempty(SPRW), SPRW = SPRW_PIN; end
dT = reshape(dT, 1, []); dR = reshape(dR, 1, []);
assert(numel(dT) == numel(dR), 'pf_own_rate: target and trend-half drift vectors differ in length');
w    = round(0.25*Tn):round(0.50*Tn);  w = w(w >= 1 & w <= numel(dT));      % the classifier's window (unchanged)
wfr  = {[0.13 0.25],[0.38 0.50],[0.63 0.75],[0.87 0.99]};                     % pf_phase2's four windows
wins = cellfun(@(f) round(f(1)*Tn):round(f(2)*Tn), wfr, 'UniformOutput', false);
wins = cellfun(@(ww) ww(ww >= 1 & ww <= numel(dT)), wins, 'UniformOutput', false);
wl   = round(0.75*Tn):round(0.95*Tn); wl = wl(wl >= 1 & wl <= numel(dT));
out = struct();
out.GAPW = GAPW; out.SPRW = SPRW;
out.gObs = mean(dT(w)); out.gOwn = mean(dR(w));
out.gapdrift = out.gObs - out.gOwn;
out.dist = abs(out.gapdrift) / GAPW;
out.fourT = cellfun(@(ww) mean(dT(ww)), wins);
out.fourR = cellfun(@(ww) mean(dR(ww)), wins);
f3 = out.fourR(1:3);
out.spread   = (max(f3) - min(f3)) / max(abs(mean(f3)), eps);
out.spreadR4 = (max(out.fourR) - min(out.fourR)) / max(abs(mean(out.fourR)), eps);
out.late = mean(dT(wl)); out.tail = mean(dT(end-min(19, numel(dT)-1):end));
out.ok_gap    = abs(out.gapdrift) < GAPW;
out.ok_spread = out.spread < SPRW;
out.ok = out.ok_gap && out.ok_spread;
out.msg = '';
if ~out.ok_gap
    out.msg = sprintf(['GAP WALL: the target''s early-window drift (%.4e) is not its trend half''s (%.4e): the gap half ' ...
                       'carries %.4e/q of drift, %.3f of the %.4e wall. PE* must not be pinned to a rate the target law ' ...
                       'does not sustain.'], out.gObs, out.gOwn, out.gapdrift, out.dist, GAPW);
end
if ~out.ok_spread
    sep = ''; if ~isempty(out.msg), sep = newline; end
    out.msg = sprintf(['%s%sSPREAD WALL: the trend half''s drift is NOT SUSTAINED across windows 13-25 / 38-50 / 63-75 %% ' ...
                       '[%s] (spread/|mean| %.3f, wall %.2f) — no constant terminal condition exists; a transient the window ' ...
                       'has not outlived or a spiral.'], out.msg, sep, sprintf('%+.4e ', f3), out.spread, SPRW);
end
end

% ---- the controls, which must FAIL on cue -------------------------------------------
function st = selftest(SPRW)
    pss = 0.625;                 % au_pi_ss's compiled value, TYPED HERE ONLY because the inputs are synthetic
    GAPW = 0.45*pss/100;
    Tn = 400; n = Tn - 1;
    q = (1:n)/Tn;
    lines = {}; oks = [];
    % S1 the L22B refusal profile (archive_row22R_3b_L22B/pf_abort_message.txt): windows 10-25 / 25-50 /
    %    50-75 / 75-95 % at +1.4802e-2 / +1.5181e-2 / +1.5116e-2 / +1.4999e-2, tail +1.4466e-2 — a SUSTAINED
    %    drift the typed-rate classifier refused (near NEITHER 5.56e-3 nor 1.181e-2). With a stationary gap
    %    half it must CLASSIFY at its own rate.
    dR = zeros(1, n);
    dR(q < 0.25) = 1.4802e-2; dR(q >= 0.25 & q < 0.50) = 1.5181e-2; dR(q >= 0.50 & q < 0.75) = 1.5116e-2;
    dR(q >= 0.75 & q < 0.95) = 1.4999e-2; dR(q >= 0.95) = 1.4466e-2;
    gapnoise = 1e-4 * (-1).^(1:n);                       % a stationary gap half: mean ~0
    o = pf_own_rate(dR + gapnoise, dR, Tn, pss);
    oks(end+1) = o.ok && abs(o.gOwn - 1.5181e-2) < 1e-6;
    lines{end+1} = sprintf('S1  the L22B profile (typed classifier REFUSED it) with a stationary gap half -> CLASSIFIES at own rate %.4e, dist %.3f, spread %.3f : %s', o.gOwn, o.dist, o.spread, string(oks(end)));
    % S2 the same trend half with a DRIFTING gap half (5e-3/q, 1.8 walls) -> REFUSE on the gap wall
    o = pf_own_rate(dR + 5e-3, dR, Tn, pss);
    oks(end+1) = ~o.ok && ~o.ok_gap && o.ok_spread;
    lines{end+1} = sprintf('S2  the same with the gap half drifting 5e-3/q -> REFUSES on the GAP wall (dist %.3f), spread still ok : %s', o.dist, string(oks(end)));
    % S3 the 2026-08-30 disinflation spiral: the price target's four-window drift decayed 1.124e-2 -> 1.528e-3
    %    (PREREG_PF_ANCHOR_OMEGA0.md; spread 1.51). Sustained-drift test must REFUSE.
    dS = 1.124e-2 * exp(-log(1.124e-2/1.528e-3) * q);   % geometric decay hitting both measured ends
    o = pf_own_rate(dS, dS, Tn, pss);
    oks(end+1) = ~o.ok && ~o.ok_spread && o.ok_gap;
    lines{end+1} = sprintf('S3  the 2026-08-30 spiral profile (1.124e-2 -> 1.528e-3) -> REFUSES on the SPREAD wall (spread %.3f vs %.2f), gap wall ok : %s', o.spread, SPRW, string(oks(end)));
    % S4/S5 the spread wall's edges: a three-step trend half at spread 0.29 (classify) and 0.31 (refuse)
    for sp = [0.29 0.31]
        d3 = zeros(1, n); m = 1.0e-2; d3(:) = m;
        d3(q >= 0.30 & q < 0.55) = m*(1 + sp/2); d3(q >= 0.55) = m*(1 - sp/2);   % windows 1..3 at m, m(1+sp/2), m(1-sp/2)
        o = pf_own_rate(d3, d3, Tn, pss);
        want = sp < SPRW;
        oks(end+1) = (o.ok == want) && abs(o.spread - sp) < 1e-9;
        lines{end+1} = sprintf('S%d  spread wall edge: a trend half at spread %.2f -> %s (expected %s) : %s', 3 + find(sp == [0.29 0.31]), o.spread, tern(o.ok, 'CLASSIFIES', 'REFUSES'), tern(want, 'CLASSIFIES', 'REFUSES'), string(oks(end)));
    end
    % S6/S7 the gap wall's edges, at the shipped path's own numbers (constant 1.3509e-2): 0.95 and 1.05 walls
    for fac = [0.95 1.05]
        dc = 1.3509e-2 * ones(1, n);
        o = pf_own_rate(dc + fac*GAPW, dc, Tn, pss);
        want = fac < 1;
        oks(end+1) = (o.ok == want) && abs(o.dist - fac) < 1e-9;
        lines{end+1} = sprintf('S%d  gap wall edge: gap drift at %.2f of the wall -> %s (expected %s), dist %.3f : %s', 5 + find(fac == [0.95 1.05]), fac, tern(o.ok, 'CLASSIFIES', 'REFUSES'), tern(want, 'CLASSIFIES', 'REFUSES'), o.dist, string(oks(end)));
    end
    % S8 the walls are the pinned ones, not a caller's
    o = pf_own_rate(dR, dR, Tn, pss);
    oks(end+1) = abs(o.GAPW - 2.8125e-3) < 1e-12 && abs(o.SPRW - 0.30) < 1e-12;
    lines{end+1} = sprintf('S8  the LIVE walls are the pinned GAPW = 0.45*au_pi_ss/100 = %.4e and SPRW = %.2f : %s', o.GAPW, o.SPRW, string(oks(end)));
    st = struct('ok', all(oks), 'lines', {lines}, 'oks', oks, 'GAPW', GAPW, 'SPRW', SPRW);
end
function s = tern(c, a, b)
    if c, s = a; else, s = b; end
end
