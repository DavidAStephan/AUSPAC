% check_bk_var.m -- gate for the VAR-based (REGIME=0) AUSPAC, the ECB-BASE rebuild default.
%
% REGIME=0 is PURELY BACKWARD (maximum_lead=0): no forward jumpers, so Dynare's
% Blanchard-Kahn / decision-rule machinery (check_bk.m, edim==5) does NOT apply. The
% correct stability object is the linearised backward transition T = -J0\Jm1:
%   - max|eig(T)| <= 1 (unit roots for the I(1) levels; everything else stationary; no
%     eigenvalue > 1 => no explosive/diverging mode), AND
%   - the monetary IRF is SANE in MAGNITUDE (this is the load-bearing addition the design
%     workflow flagged: max|eig(T)|<=1 ALONE passes the broken pure-VAR -95% model, because
%     the I(1) accumulators sit at |eig|=1 and coexist with a catastrophic transient). So we
%     ALSO bound the 100bp eps_i IRF peaks and require mean-reversion.
%
% Run:  /Applications/MATLAB_R2026a.app/bin/matlab -sd archive -batch "check_bk_var"
% PASS = "check_bk_var GATE PASSED." exit 0.
% Rationale, pin history and superseded notes for this script: research/AU_PAC_MODEL_RATIONALE.md

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph

n  = M_.endo_nbr; ne = M_.exo_nbr;

ys = oo_.dr.ys;
maxres = assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'check_bk_var', 'assert', false);
ss_ok = maxres < 1e-6;

% --- linearised dynamic Jacobian at the true SS (sparse 7.0 API; for an exactly linear
% model the Jacobian is point-independent, but evaluate at dr.ys for correctness) ---
yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
g1  = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1  = g1(:,        1 :   n);
J0   = g1(:,    n + 1 : 2*n);
Jp1  = g1(:,  2*n + 1 : 3*n);
Jexo = g1(:,  3*n + 1 : 3*n + ne);

backward = max(abs(Jp1(:))) < 1e-10;     % REGIME=0 must be purely backward
T = -(J0 \ Jm1);
R = -(J0 \ Jexo);
maxeig = max(abs(eig(T)));

% --- 100bp eps_i monetary IRF over 200q ---
H = 200; stdv = sqrt(diag(M_.Sigma_e));
ji = find(strcmp(M_.exo_names,'eps_i'),1);
sc = 0.25 / stdv(ji);
Y = zeros(n,H); Y(:,1) = R(:,ji)*stdv(ji)*sc; for t=2:H, Y(:,t)=T*Y(:,t-1); end
gv = @(v) Y(find(strcmp(M_.endo_names,v),1),:);
yhat = gv('yhat_au')*100; sgap = gv('s_gap')*100;
[yp,yq] = max(abs(yhat)); [sp,sq] = max(abs(sgap));
yhat_peak = yhat(yq); sgap_peak = sgap(sq);
yhat_end  = yhat(end);
pi_au_v = gv('pi_au'); [~,pq]=max(abs(pi_au_v)); pi_au_peak = pi_au_v(pq);
pi_w_v  = gv('pi_w');  [~,wq]=max(abs(pi_w_v));  pi_w_peak  = pi_w_v(wq);

NONMON = str2double(getenv('NONMON')); if isnan(NONMON), NONMON = 1; end
nonmon_ok = true; nm_lines = {};                     % vacuously PASS when OFF -> bit-identical
if NONMON
    Hn = 400; frev = 0.10;
    yhat_band = 2.0; sgap_band = 6.0;                % ECONOMIC gap-target peak bands (S2.0)
    gap_targets = {'yhat_au','s_gap'};
    nm_shocks = {'eps_g',0.01,{};  'eps_pcom',10.0,{};  'eps_q',0.01,{};  'eps_q_us',0.01,{};  'eps_wdr',0.01,{};  'eps_tot_perm',10.0,{}};   % doctrine-honest (2026-06-11): eps_g/eps_wdr fraction-class => 1pp = 0.01 (were 100x impulses)
    NM_REV_EXEMPT  = {'eps_tot_perm','yhat_au'};   % {shock,gap-target} pair: reversion advisory, magnitude binding
    NM_REV_EXEMPT_S = {'',''};      % RETIRED; rationale in AU_PAC_MODEL_RATIONALE.md
    NM_SGAP_END_PIN     = 0.0868;   % DEAD with the exemption above; kept only so the
                                    % initialisation stays readable.
    %   (historical) pinned |end| in %, eps_tot_perm -> s_gap, 10% impulse
    NM_SGAP_END_PIN_TOL = 0.010;    % ABSOLUTE, pp of the gap. Never widen this to fit a change;
    NM_REV_PIN     = 0.1239;                       % pinned |end|/|peak|. RE-PINNED 2026-08-19 (register 1.-61, kappa_pac_n promotion):
                                                   %   the employment expectation moved from the frozen h_pac_n_nm literal to the
                                                   %   analytical kappa form, which changes the permanent-ToT distribution slightly --
                                                   %   |end|/|peak| 0.1499 -> 0.1239 (STRONGER reversion, the benign direction) with
                                                   %   |end| 0.0194% still inside NM_END_PIN tol (end_ok=1). Intended spec change,
                                                   %   tripwire fired as designed. Prior: RE-PINNED 2026-08-18 (b2_c CLOSED NEGATIVE, family-conformance
                                                   %   re-spec): |peak| unchanged 0.121% @Q9; |end| 0.0249 -> 0.0182% -- the parked
                                                   %   path-dependent residual (§1.-47 mechanism) SHRINKS toward zero because the
                                                   %   consumption rate leg no longer drags along the ToT transition; Dutch-disease net
                                                   %   loss smaller, same sign. Third instance of the same one-sided adjudication
                                                   %   (§1.-49, §1.-51 below); deliberate parameter ruling, both pins moved together.
                                                   % PREVIOUS re-pin 2026-08-14 THIRD TIME (register §1.-51, rho_yh_aux
                                                   %   0.93 -> 0.7837): the less-persistent belief income law shallows the transitory
                                                   %   ToT trough (|peak| 0.139 -> 0.122 @Q9, was @Q24) and the parked residual moves
                                                   %   0.018 -> 0.025 -- still well below the 0.042 historical level, same sign;
                                                   %   deliberate parameter ruling, pins moved in the adopting commit.
                                                   % PREVIOUS same-day re-pin (register §1.-49
                                                   %   remedy (a), b2_c -0.71 -> -0.1812). ADJUDICATION: |end| 0.0417% -> 0.0182%, |peak|
                                                   %   0.125% @Q9 -> 0.140% @Q24. The end value is the parked path-dependent residual
                                                   %   (§1.-47 mechanism); a 4x-smaller consumption rate leg drags less along the ToT
                                                   %   transition, so the parked residual SHRINKS toward zero -- the Dutch-disease net
                                                   %   loss is smaller, same sign. Deliberate parameter ruling, not drift; both pins
                                                   %   moved in the same commit as the b2_c transcription.
                                                   % PREVIOUS re-pin 2026-08-14 (F1b, register §1.-43), adjudication kept for the record:
                                                   %   ADJUDICATION -- the ratchet fired, so it was asked WHY before being moved (the
                                                   %   discipline §1.-43 records was missed on 2026-08-13, when NM_END_PIN was moved
                                                   %   0.042 -> 0.098 and the move was read as the fix working when it WAS the defect):
                                                   %     |end|  0.0417% -> 0.0417%   UNCHANGED -- NM_END_PIN below did NOT fire
                                                   %     |peak| 0.213%  -> 0.125%    @Q8 -> @Q9, a 41% SHALLOWER trough
                                                   %     ratio  0.1959  -> 0.3335    moved because the DENOMINATOR improved
                                                   %   The numerator is the long-run level effect and it is untouched; the denominator is
                                                   %   the transitory trough, and the wrong-signed 6-quarter mining-capex dip that made it
                                                   %   deep is exactly what F1b removes. Moving this pin records an improvement in the
                                                   %   transitory path, NOT a drift in the long run.
                                                   %   The two pins cleanly DISCRIMINATE the good fix from the bad one: the reverted F1
                                                   %   moved |end| (end pin fired = long-run doubling); F1b moves only the ratio.
    NM_REV_PIN_TOL = 0.010;                        % ABSOLUTE ratio tolerance. Deliberately tight.
    NM_END_PIN     = 0.0182;                       % pinned |end| in %, eps_tot_perm -> yhat_au (RE-PINNED 2026-08-18 b2_c closed
                                                   %   negative -- see the NM_REV_PIN adjudication above; prior re-pin 2026-08-14 §1.-51 -- see the
                                                   %   NM_REV_PIN adjudication above; prior same-day re-pin was §1.-49
                                                   %   remedy (a) -- see the NM_REV_PIN adjudication above; was 0.0417, re-pinned
                                                   %   2026-08-11 W6 when the permanent-Dutch-disease channel XM-T2/T3 opened)
    NM_END_PIN_TOL = 0.006;                        % ABSOLUTE, in percentage points of the gap
    nm_rev_pin_ok  = true; nm_rev_measured = NaN;
    nm_sgap_ok     = true; nm_sgap_end     = NaN;   % second exempt pair (eps_tot_perm, s_gap)

    for k = 1:size(nm_shocks,1)
        jk = find(strcmp(M_.exo_names, nm_shocks{k,1}),1); tgt = nm_shocks{k,2};
        if isempty(jk), nm_lines{end+1} = sprintf('  %-9s : (shock absent)', nm_shocks{k,1}); continue; end
        Yk = zeros(n,Hn); Yk(:,1) = R(:,jk)*tgt; for t=2:Hn, Yk(:,t)=T*Yk(:,t-1); end   % ECONOMIC impulse
        gts = gap_targets; if size(nm_shocks,2) >= 3 && ~isempty(nm_shocks{k,3}), gts = nm_shocks{k,3}; end
        for g = 1:numel(gts)
            row = find(strcmp(M_.endo_names, gts{g}),1);
            if isempty(row), continue; end
            band = sgap_band; if strcmp(gts{g},'yhat_au'), band = yhat_band; end
            s = Yk(row,:)*100; [pk,pq] = max(abs(s)); endv = s(end);
            mag_ok = pk < band;
            revert = (pk < 1e-9) || (abs(endv) < frev*pk);
            % NM_REV_EXEMPT (see the rationale .md): for the one PERMANENT shock the reversion leg is
            % advisory, but the RATIO is pinned, so the tail is ratcheted rather than unwatched.
            exempt = strcmp(nm_shocks{k,1}, NM_REV_EXEMPT{1}) && strcmp(gts{g}, NM_REV_EXEMPT{2});
            exempt_s = strcmp(nm_shocks{k,1}, NM_REV_EXEMPT_S{1}) && strcmp(gts{g}, NM_REV_EXEMPT_S{2});
            tagx = '';
            if exempt_s
                % second exempt pair: magnitude binding, reversion advisory, ABSOLUTE tail pinned
                nm_sgap_end     = abs(endv);
                nm_sgap_pin_ok  = abs(nm_sgap_end - NM_SGAP_END_PIN) <= NM_SGAP_END_PIN_TOL;
                nm_sgap_ok      = nm_sgap_pin_ok;
                ok = mag_ok && nm_sgap_pin_ok;
                tagx = sprintf('  [PERMANENT shock: rev advisory; |end|=%.4f%% vs pin %.4f%% (tol %.3f) => end_ok=%d ; UNMASKED wedge, see NM_REV_EXEMPT_S]', ...
                               nm_sgap_end, NM_SGAP_END_PIN, NM_SGAP_END_PIN_TOL, nm_sgap_pin_ok);
            elseif exempt
                nm_rev_measured = abs(endv)/max(pk, eps);
                nm_rev_pin_ok   = abs(nm_rev_measured - NM_REV_PIN) <= NM_REV_PIN_TOL;
                nm_end_measured = abs(endv);
                nm_end_pin_ok   = abs(nm_end_measured - NM_END_PIN) <= NM_END_PIN_TOL;
                ok = mag_ok && nm_rev_pin_ok && nm_end_pin_ok;
                tagx = sprintf('  [PERMANENT shock: rev advisory; |end|/|peak|=%.4f vs pin %.4f (tol %.3f) => pin_ok=%d ; |end|=%.4f%% vs pin %.3f%% (tol %.3f) => end_ok=%d]', ...
                               nm_rev_measured, NM_REV_PIN, NM_REV_PIN_TOL, nm_rev_pin_ok, ...
                               nm_end_measured, NM_END_PIN, NM_END_PIN_TOL, nm_end_pin_ok);
            else
                ok = mag_ok && revert;
            end
            nonmon_ok = nonmon_ok && ok;
            nm_lines{end+1} = sprintf('  %-9s(x%4.1f) -> %-7s peak %+9.3f%% @Q%-3d end %+8.3f%%  mag<%.0f=%d rev=%d%s', ...
                nm_shocks{k,1}, tgt, gts{g}, s(pq), pq, endv, band, mag_ok, revert, tagx);
        end
    end
end

% --- gate predicates ---
back_ok = backward;
eig_ok  = maxeig <= 1 + 1e-6;                 % bounded transition (unit roots OK, none > 1)
irf_ok  = abs(yhat_peak) < 2.0 && abs(sgap_peak) < 5.0;   % SANE magnitude (catches the -9%/-95% blow-up)
% NOMINAL-block plausibility bounds (peer-grounded, see check_bk.m / MONETARY_PRICE_IRF_COMPARISON):
% deepest peer CPI ~0.45 pp p.a. = ~0.11 %/q; >0.15 %/q CPI or >0.5 %/q wage per 100bp is implausibly
% deep. Catches the D6 backward-regime nominal over-amplification the real/FX bounds are blind to.
CPI_BOUND = 0.15; WAGE_BOUND = 0.50;   % %/quarter
nom_ok  = abs(pi_au_peak) < CPI_BOUND && abs(pi_w_peak) < WAGE_BOUND;
% reversion: the old test compared |end| to the abs-max of the SAME vector, which holds
% identically (a diverging IRF passes). Real test: peak over an EARLY window, end must
% come back inside frev*peak (current model: |end|/|peak| ~ 0.003, 30x headroom).
Wrev = 40; frev = 0.10;
yp_early = max(abs(yhat(1:min(Wrev,numel(yhat)))));
rev_ok  = (yp_early > 1e-9) && (abs(yhat_end) < frev * yp_early);

FX_WIN       = 12;               % quarters. Transmission horizon: every regime's trough is inside
                                 % it (Q3/Q4/Q7, and Q7 historically) and every hump is outside it.
FX_PHASE_PIN = 0.929477;         % |hump|/|trough|, REGIME=0.
FX_PHASE_TOL = 0.02;             % ABSOLUTE on the ratio. Deliberately tighter than the kappa_pi
sgap_w  = sgap(1:min(FX_WIN, numel(sgap)));
[fx_trough, fx_tq] = min(sgap);  [fx_hump, fx_hq] = max(sgap);
fx_ratio = max(fx_hump, 0) / max(abs(fx_trough), eps);
fx_ok = (min(sgap_w) < 0) && (mean(sgap_w) < 0) && (fx_tq <= FX_WIN);
fx_phase_ok = (fx_ratio <= FX_PHASE_PIN + FX_PHASE_TOL);
if ~fx_ok
    warning('check_bk_var:fxSign', ['MONETARY FX SIGN WRONG: over the first %dq a 100bp tightening ' ...
        'gives s_gap min %+.4f%%, mean %+.4f%%, trough @Q%d. Expected a clear appreciation phase ' ...
        '(s_gap < 0) inside the transmission horizon. Check pv_i_uip -- if a belief state''s ' ...
        'loading has grown large enough to flip the sign of the expected policy path, that is the ' ...
        'cause. See register §1.-33.'], FX_WIN, min(sgap_w), mean(sgap_w), fx_tq);
end
if ~fx_phase_ok
    warning('check_bk_var:fxPhase', ['MONETARY FX PHASE BALANCE MOVED: |hump|/|trough| = %.6f ' ...
        '(hump %+.4f%% @Q%d vs trough %+.4f%% @Q%d) against pin %.6f (+%.2f). ADJUDICATE AND ' ...
        'RE-PIN -- do not widen the tolerance. Above 1.0 the published monetary FX peak becomes a ' ...
        'DEPRECIATION even though the appreciation phase is intact. The FEER leg owns most of the ' ...
        'hump; see register M7 before attributing this to whatever you just changed.'], ...
        fx_ratio, fx_hump, fx_hq, fx_trough, fx_tq, FX_PHASE_PIN, FX_PHASE_TOL);
end

gate_ok = back_ok && ss_ok && eig_ok && irf_ok && nom_ok && rev_ok && fx_ok && fx_phase_ok && (~NONMON || nonmon_ok);
gs = 'FAIL'; if gate_ok, gs='PASS'; end

lines = {};
lines{end+1} = sprintf('========== au_pac REGIME=0 (VAR) gate ==========');
lines{end+1} = sprintf('backward (max|Jp1|<1e-10): %d', back_ok);
lines{end+1} = sprintf('max|eig(T)| = %.6f   [<= 1+1e-6: bounded, unit roots OK]', maxeig);
lines{end+1} = sprintf('max|static resid @ dr.ys| = %.3e  [< 1e-6]   max|ys| = %.3f', maxres, max(abs(ys)));
lines{end+1} = sprintf('100bp eps_i IRF: yhat_au peak %+.4f%% @Q%d (end %+.4f%%) ; s_gap peak %+.4f%% @Q%d', yhat_peak, yq, yhat_end, sgap_peak, sq);
lines{end+1} = sprintf('  [SANE band: |yhat_au|<2.0%%, |s_gap|<5.0%% ; revert: |end| < %.2f x early-window(Q1-%d) peak]', frev, Wrev);
if fx_ok, fxs = 'SIGN OK: AUD appreciates on a tightening'; else, fxs = 'SIGN WRONG: no appreciation phase in the transmission horizon'; end
lines{end+1} = sprintf('  [FX SIGN over Q1-%d: min %+.4f%% mean %+.4f%% trough %+.4f%% @Q%d => %s]  (s_gap<0 = appreciation; fx_ok=%d)', ...
    FX_WIN, min(sgap_w), mean(sgap_w), fx_trough, fx_tq, fxs, fx_ok);
lines{end+1} = sprintf('  [FX PHASE: hump %+.4f%% @Q%d / trough %+.4f%% @Q%d => ratio %.6f vs pin %.6f (+%.2f)  fx_phase_ok=%d]', ...
    fx_hump, fx_hq, fx_trough, fx_tq, fx_ratio, FX_PHASE_PIN, FX_PHASE_TOL, fx_phase_ok);
lines{end+1} = sprintf('NOMINAL block: pi_au peak %+.4f%%/q [<%.2f] ; pi_w peak %+.4f%%/q [<%.2f]  => nom_ok=%d', pi_au_peak, CPI_BOUND, pi_w_peak, WAGE_BOUND, nom_ok);
if NONMON
    lines{end+1} = sprintf('--- NON-MONETARY shock coverage (NONMON=1; gap-targets revert to <%.0f%%*peak by Q400) ---', 10);
    for ii=1:numel(nm_lines), lines{end+1} = nm_lines{ii}; end
    lines{end+1} = sprintf('  nonmon_ok (all gap-targets revert): %d', nonmon_ok);
end
lines{end+1} = sprintf('VAR GATE: backward=%d ss=%d eig=%d irf=%d nom=%d revert=%d fx=%d fxphase=%d nonmon=%d(flag=%d)  => %s', back_ok, ss_ok, eig_ok, irf_ok, nom_ok, rev_ok, fx_ok, fx_phase_ok, nonmon_ok, NONMON, gs);
lines{end+1} = sprintf('================================================');
txt = strjoin(lines,'\n');
fprintf('\n%s\n', txt);
fid=fopen('gates/check_bk_var_report.txt','w'); fprintf(fid,'%s\n',txt); fclose(fid);

assert(gate_ok, ['check_bk_var GATE FAILED: backward=%d ss=%d eig=%d irf=%d nom=%d revert=%d fx=%d fxphase=%d nonmon=%d(flag=%d) ' ...
    '(max|eig(T)|=%.6f, yhat_au peak=%+.4f%%, s_gap peak=%+.4f%%, FX ratio=%.6f vs pin %.6f, pi_au=%+.4f%%/q, pi_w=%+.4f%%/q)' ...
    '\n  NB fx=0 means there is NO APPRECIATION PHASE in the first %dq -- the monetary FX sign is wrong, not that the model is unstable.' ...
    '\n     fxphase=0 is different and weaker: the appreciation phase is intact but the late DEPRECIATION hump has grown past the pin.' ...
    '\n     Adjudicate and re-pin FX_PHASE_PIN; do NOT widen FX_PHASE_TOL. Most of that hump is the FEER leg (register M7).'], ...
    back_ok, ss_ok, eig_ok, irf_ok, nom_ok, rev_ok, fx_ok, fx_phase_ok, nonmon_ok, NONMON, maxeig, yhat_peak, sgap_peak, fx_ratio, FX_PHASE_PIN, pi_au_peak, pi_w_peak, FX_WIN);
fprintf('check_bk_var GATE PASSED.\n');
