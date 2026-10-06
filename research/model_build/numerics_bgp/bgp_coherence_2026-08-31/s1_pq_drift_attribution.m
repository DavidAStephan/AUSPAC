% s1_pq_drift_attribution — WHO MOVED AU_PQ_TARGET's DRIFT PAST pf_termpe's 0.45 WALL?
% (S1 adjudication instrument, PREREG_S1_WDR_SEAM.md; written AFTER the S1A battery's
% pf_termpe abort, BEFORE any disposition — the windows below are the classifier's own.)
%
% pf_termpe/pf_bgp_drift classifies each host target's drift on Q[0.25T..0.50T] of the
% Tn = 800 path against gR (AU_ELS_L drift, the real BGP rate) and gN = gR + au_pi_ss/100,
% wall 0.45*(gN-gR). The S1A run measured AU_PQ at 1.4639e-02 vs gN 1.1810e-02 —
% 2.83e-03 away against a 2.81e-03 wall. This instrument attributes: the SAME drift on
% the BACKWARD trend-ON path (terminal effects have 0.9-5.7q half-lives, §1.-218 — the
% backward path is the same no-shock baseline) under wdr_dedrift_mode 'bgp' (S1) and
% 'sample' (the pre-S1 baseline, bit-equivalent to the retired constant), plus the
% channel decomposition: PQ_TARGET = au_pq_ulc*(log W - PROD_TR), PROD_TR untouched by
% S1 (AU_YSTAR_L reads no WDR term — verified), so any Δ is the WAGE side via the gap.
% UNITS: all drifts are per-quarter log/level differences x100 => %/q.
% CWD CONTRACT: CWD = dd_twin/model/, compiled joint loaded, parity/ on path.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 's1_pq_attr: CWD must be dd_twin/model');
report = fullfile(fileparts(fileparts(pwd)), 'research', 'model_build/numerics_bgp/bgp_coherence_2026-08-31', ...
                  's1_pq_drift_attribution_report.txt');
fid  = fopen(report, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('S1 AU_PQ DRIFT ATTRIBUTION — backward trend-ON path, T = 800, the classifier''s own\n');
frep('window (Q200..Q400) and rates. run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

% ⚠ T = 800 does NOT solve backward (the iterative backward solver dies past ~Q400 —
% the coherence probe's own ladder caps at Q400; only the PF stacked Newton reaches 800).
% The classifier's window is Q[0.25·800 .. 0.50·800] = ABSOLUTE quarters 200..400, which a
% T = 400 backward solve covers exactly; the 75-95% profile tail is out of reach and is
% NOT reproduced here — this instrument measures the classification window only.
T    = 400;
WIN  = 200:400;
pss  = M_.params(strcmp(M_.param_names, 'au_pi_ss'));
MODES = {'bgp', 'sample'};
out  = struct();
for m = 1:2
    [init0, iv0, ~, last0, desc0] = twin_baseline(T, struct('res_carry','none', 'trend', true, ...
                                                  'wdr_dedrift_mode', MODES{m}));
    sim0 = simul_backward_model(init0, T, iv0);
    fet  = @(v) s1_fetch(v, sim0.name, sim0, iv0, last0, T);
    dT   = @(v) diff(fet(v));
    lwW  = @(x) 100*mean(x(WIN));
    prof = @(x) [100*mean(x(round(0.10*T):round(0.25*T))), 100*mean(x(WIN)), ...
                 100*mean(x(round(0.50*T):round(0.75*T))), 100*mean(x(round(0.75*T):round(0.95*T)))];
    gR   = mean(dT('AU_ELS_L'));  gN = gR + pss/100;
    r = struct();
    r.pq   = lwW(dT('AU_PQ_TARGET'));   r.pqp = prof(dT('AU_PQ_TARGET'));
    r.w    = lwW(diff(log(fet('AU_W'))));
    r.prod = lwW(dT('AU_PROD_TR'));
    r.gap  = lwW(dT('AU_YHAT_NM_DEM'));
    r.gaplvl = mean(fet('AU_YHAT_NM_DEM'))*100;
    r.gR = 100*gR; r.gN = 100*gN; r.mode = desc0.wdr_dedrift_mode;
    out.(MODES{m}) = r;
    frep('mode ''%s'' (resolved %s):\n', MODES{m}, r.mode);
    frep('  drift(AU_PQ_TARGET) Q200-400 = %+.4e %%/q   profile [10-25/25-50/50-75/75-95%%]: %+.4e %+.4e %+.4e %+.4e\n', ...
         r.pq/100, r.pqp(1)/100, r.pqp(2)/100, r.pqp(3)/100, r.pqp(4)/100);
    frep('  gR = %+.4e  gN = %+.4e  |obs-gN| = %.4e  (0.45 wall = %.4e) : %s\n', ...
         r.gR/100, r.gN/100, abs(r.pq-r.gN)/100, 0.45*(r.gN-r.gR)/100, ...
         string(abs(r.pq-r.gN)/100 < 0.45*(r.gN-r.gR)/100));
    frep('  channel: dlog(AU_W) %+.4f  d(AU_PROD_TR) %+.4f  d(AU_YHAT_NM_DEM) %+.4f %%/q  mean(gap) %+.4f%%\n\n', ...
         r.w, r.prod, r.gap, r.gaplvl);
end
frep('ATTRIBUTION: S1 moved drift(AU_PQ_TARGET) on the classifier window by %+.4e %%/q\n', ...
     (out.bgp.pq - out.sample.pq)/100);
frep('  (''sample'' distance to the 0.45 wall was %+.4e — negative = already outside)\n', ...
     (0.45*(out.sample.gN-out.sample.gR) - abs(out.sample.pq-out.sample.gN))/100);
frep('S1 PQ DRIFT ATTRIBUTION: MEASURED\n');
fclose(fid); type(report);

function x = s1_fetch(v, nms, sim0, iv0, last0, T)
    if ismember(v, nms), s = sim0.(v); else, s = iv0.(v); end
    x = s(last0:(last0+T)).data;
    assert(all(isfinite(x)), 's1_pq_attr: %s non-finite', v);
end
