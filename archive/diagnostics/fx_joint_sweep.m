% fx_joint_sweep.m -- joint calibration sweep for the s_gap (FX) block, REGIME=0.
%
% READ-ONLY w.r.t. au_pac.mod: it never edits the .mod. It compiles ONCE and then varies
% M_.params in memory. Output -> fx_joint_sweep_out.txt (gitignored) or $FX_SWEEP_OUT.
%
% WHY THIS EXISTS. research/blocks/trade_fx/sgap_wedge_2026-08-11/FX_BLOCK_REDERIVATION_SPEC.md 5(2): the FX block
% has FIVE calibrated coefficients and at least four properties that must hold at once. Every past
% attempt (M6, M7 FIX-A, R1, V1, V2a, V2b) moved ONE coefficient and read ONE number. Two
% predictions about this block were wrong inside a single session, so the rule is now: sweep and
% measure, do not reason and land.
%
% ---------------------------------------------------------------------------------------------
% THE TRICK THAT MAKES THIS CHEAP. For REGIME=0 the model is purely backward and the gate's own
% stability object is T = -(J0\Jm1), built from au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...).
% Every FX coefficient here multiplies an object that is ZERO AT STEADY STATE (pv_i_uip, the pi
% gaps, pcom_gap, the rlong composite and nfa_gdp-nfa_bar are all deviation-form; s_bar reads
% pcom_bar = 0 at SS). So changing them leaves ys UNCHANGED, and a candidate costs one g1
% evaluation + one linear solve -- milliseconds, not a 40s Dynare recompile.
%
% ⚠ THAT INVARIANT IS ASSERTED, NOT ASSUMED: every candidate re-checks the static residual at ys
% and errors if it moves. If a future coefficient is added that is NOT SS-neutral, this fires
% rather than silently sweeping against a stale steady state.
%
% ---------------------------------------------------------------------------------------------
% METRICS (the four targets in SPEC 3, all REGIME=0, gate conventions):
%   phase   : |hump|/|trough| on eps_i @0.25   [check_bk_var FX_PHASE_PIN = 0.449341, tol 0.02]
%   trough  : monetary impact appreciation, must stay NEGATIVE (fx_ok)
%   comm    : eps_pcom @10% s_gap peak         [pin file: -1.525% @Q13]
%   wedge   : eps_tot_perm @10% s_gap terminal [MUST BE 0 -- it is a gap; register 1.-35]
%   lvl     : LEVEL ELASTICITY, %% of RER per 100bp permanent real-rate differential.
%             ECB-BASE eq.37-38 target: alpha = 1/(1-theta_k) = 4.2 %/100bp (beta3 = -0.042 with
%             rates in PERCENT -- established rigorously: alpha = 1/(1-theta_k) >= 1 for any
%             theta_k in [0,1), so -0.042 cannot be alpha without the /100 bridge).
%             AUSPAC analytic equivalent: alpha_s_rlong * 0.25 / (1 - rho_s) * 100.
%   maxeig  : stability. Must stay <= 1 + 1e-6.
%
% ⚠ THE PHASE RATIO HAS NO EMPIRICAL TARGET (deep dive 1: the AU sample cannot resolve ratio
% differences below ~1.6 against a model spread of 0.86). The only honest criterion is the one
% FIX-A used: REGIME=0 should sit INSIDE the forward-regime range [0.1423, 0.6232]. Do not treat
% the pin as a target -- it is a ratchet.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');

outfile = getenv('FX_SWEEP_OUT');
if isempty(outfile), outfile = 'diagnostics/fx_joint_sweep_out.txt'; end

dynare au_pac.mod -DREGIME=0 nograph nolog

n = M_.endo_nbr; ne = M_.exo_nbr;
ys = oo_.dr.ys;
yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
p0  = M_.params;                                  % baseline parameter vector

PID = @(nm) local_prow(M_.param_names, nm);
RID = @(nm) local_row(M_.endo_names, nm);
XID = @(nm) local_row(M_.exo_names, nm);

i_rho   = PID('rho_s');       i_uip  = PID('alpha_s_uip');   i_pi  = PID('alpha_s_pi');
i_tot   = PID('beta_s_tot');  i_rl   = PID('alpha_s_rlong'); i_nfa = PID('alpha_s_nfa');
r_sgap  = RID('s_gap');       r_yhat = RID('yhat_au');
x_i     = XID('eps_i');       x_pcom = XID('eps_pcom');      x_tot = XID('eps_tot_perm');

% baseline static residual, to assert SS-neutrality per candidate
res0 = max(abs(au_pac.static_resid(ys, x0, p0)));

% ---- candidate grid ------------------------------------------------------------------------
% Swept jointly, NOT one-at-a-time -- that is the whole point. Baseline is included as row 1 so
% the harness reproduces the gate's own numbers and can be checked against them.
base = [p0(i_rho) p0(i_uip) p0(i_pi) p0(i_tot) p0(i_rl) p0(i_nfa)];
C = base;                                        % row 1 = baseline (verification row)
lbl = {'BASELINE (HEAD)'};

% PASS 3 (2026-08-11): STRUCTURAL STRIP-BACK variants -- "simplify toward ECB-BASE" -- rather than a
% coefficient grid. Set FX_SWEEP_MODE=structural to use these instead of the pass-2 grid.
% Order of legs in a row: [rho_s alpha_s_uip alpha_s_pi beta_s_tot alpha_s_rlong alpha_s_nfa].
if strcmp(getenv('FX_SWEEP_MODE'),'structural')
    b = base;
    S = {}; SL = {};
    S{end+1}=b;                                             SL{end+1}='0 BASELINE (HEAD)';
    q=b; q(4)=0;                          S{end+1}=q;       SL{end+1}='1 no commodity GAP leg';
    q=b; q(4)=0; q(3)=0;                  S{end+1}=q;       SL{end+1}='2 no commodity + no PPP';
    q=b; q(4)=0; q(6)=0;                  S{end+1}=q;       SL{end+1}='3 no commodity + no FEER';
    q=b; q(4)=0; q(3)=0; q(6)=0;          S{end+1}=q;       SL{end+1}='4 uip+rlong only';
    q=b; q(2)=0; q(3)=0; q(4)=0; q(6)=0;  S{end+1}=q;       SL{end+1}='5 ECB-BASE strip (rlong only)';
    q=b; q(4)=0; q(5)=0; q(6)=0;          S{end+1}=q;       SL{end+1}='6 FR-BDF strip (uip+pi only)';
    q=b; q(2)=0; q(3)=0; q(4)=0; q(5)=0;  S{end+1}=q;       SL{end+1}='7 FEER only (control)';
    C = vertcat(S{:}); lbl = SL;
    L0 = 'MODE: structural strip-back. theta_rer_com UNTOUCHED -- it lives in s_bar (the TREND), not';
    L1 = 'in s_gap, so it cannot enter the phase ratio; and removing it would leave a permanent ToT';
    L2 = 'appreciation with nowhere to live, which is the whole point of 1.-35.';
else
% PASS 2 (2026-08-11): the 4.2 %/100bp ECB-BASE level-elasticity target is ABANDONED as unreachable
% in REGIME=0 -- see FX_BLOCK_REDERIVATION_SPEC.md. Ruling: resolving 1.-36 (teaching the companion
% a permanent policy-rate level) is LESS reference-aligned, not more -- FR-BDF's PV_nd converges only
% because the policy rate mean-reverts to ibar (eq.96), and its permanent-level channel runs through
% the NEUTRAL rate (Table 3.7.19: i-ibar loads 1.97, ibar-ibar_LR loads 31.3), which AUSPAC's pv_i
% already replicates with its 1.0*ibar(-1) anchor. So the grid now searches DOWNWARD on alpha_s_rlong
% (which the pass-1 sweep showed is the phase offender) and UPWARD on alpha_s_uip (which improves
% phase), targeting the only surviving criterion: phase INSIDE the forward range [0.1423, 0.6232].
rl_grid  = [0.000 0.005 0.010 0.015 0.020];
uip_grid = [0.0185 0.0500 0.0800 0.1200];
for a = rl_grid
    for b = uip_grid
        C(end+1,:) = [p0(i_rho) b p0(i_pi) p0(i_tot) a p0(i_nfa)];
        lbl{end+1} = sprintf('rl=%.4f uip=%.4f', a, b);
    end
end
end

L = {};
L{end+1} = sprintf('===== fx_joint_sweep  (%s) =====', datestr(now,31));
L{end+1} = sprintf('REGIME=0, no recompile per candidate. baseline static resid %.3e', res0);
L{end+1} = 'lvl = %% RER per 100bp permanent real-rate differential (ECB-BASE eq.37-38 target 4.2)';
L{end+1} = 'phase target: INSIDE the forward-regime range [0.1423, 0.6232]. Pin 0.449341 is a RATCHET, not a target.';
L{end+1} = '';
L{end+1} = sprintf('%-22s %7s %7s %8s %9s %9s %9s %9s %9s', ...
    'candidate','rho_s','a_rl','a_uip','trough','phase','comm','wedge','lvl');

H = 400;
for k = 1:size(C,1)
    pk = p0;
    pk(i_rho)=C(k,1); pk(i_uip)=C(k,2); pk(i_pi)=C(k,3);
    pk(i_tot)=C(k,4); pk(i_rl) =C(k,5); pk(i_nfa)=C(k,6);

    % ⚠ SS-neutrality assertion (see header)
    rk = max(abs(au_pac.static_resid(ys, x0, pk)));
    if abs(rk - res0) > 1e-10
        error('fx_joint_sweep:ssMoved', ...
              'candidate %d moved the static residual (%.3e vs %.3e): a swept coefficient is NOT SS-neutral', k, rk, res0);
    end

    g1 = full(au_pac.dynamic_g1(yy0, x0, pk, ys, ...
            M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    Jm1 = g1(:, 1:n); J0 = g1(:, n+1:2*n); Jexo = g1(:, 3*n+1:3*n+ne);
    T = -(J0 \ Jm1); R = -(J0 \ Jexo);
    me = max(abs(eig(T)));

    pth = @(jx, scl) local_path(T, R, jx, scl, H);

    Yi = pth(x_i, 0.25);
    s_i = Yi(r_sgap,:)*100;
    [tr, tq] = min(s_i(1:12));
    seg = s_i(tq:end); [hp, ~] = max(seg);
    phase = max(hp,0)/max(abs(tr), eps);

    Yc = pth(x_pcom, 10.0); s_c = Yc(r_sgap,:)*100; [cpk,~] = min(s_c);
    Yt = pth(x_tot, 10.0);  s_t = Yt(r_sgap,:)*100; wedge = s_t(end);

    lvl = C(k,5) * 0.25 / (1 - C(k,1)) * 100;    % analytic long-run gain, %/100bp

    flag = '';
    if me > 1+1e-6,        flag = [flag ' EIG!']; end
    if tr >= 0,            flag = [flag ' SIGN!']; end
    if phase > 0.6232,     flag = [flag ' phase>fwd']; end
    if abs(wedge) > 0.010, flag = [flag ' WEDGE!']; end

    L{end+1} = sprintf('%-22s %7.4f %7.4f %8.4f %9.4f %9.4f %9.4f %9.4f %9.3f%s', ...
        lbl{k}, C(k,1), C(k,5), C(k,2), tr, phase, cpk, wedge, lvl, flag);
end

L{end+1} = '';
L{end+1} = 'FLAGS: EIG! unstable | SIGN! no monetary appreciation (fx_ok fails) |';
L{end+1} = '       phase>fwd = above the forward-regime range | WEDGE! permanent-ToT residual in the GAP';
L{end+1} = 'Row 1 must reproduce check_bk_var: trough -0.6286, phase 0.4493, comm -1.525, wedge +0.0868.';
L{end+1} = 'If it does not, the harness is wrong and NOTHING below it is evidence.';

txt = strjoin(L, newline);
fid = fopen(outfile,'w'); fprintf(fid,'%s\n',txt); fclose(fid);
disp(txt);

% ---------------------------------------------------------------------------
function Y = local_path(T, R, jx, scl, H)
    n = size(T,1); Y = zeros(n,H); Y(:,1) = R(:,jx)*scl;
    for t = 2:H, Y(:,t) = T*Y(:,t-1); end
end
function r = local_row(names, nm)
    r = find(strcmp(names, nm), 1);
    if isempty(r), error('fx_joint_sweep:missing','name %s not found', nm); end
end
function r = local_prow(names, nm)
    r = find(strcmp(names, nm), 1);
    if isempty(r), error('fx_joint_sweep:missingparam','parameter %s not found', nm); end
end
