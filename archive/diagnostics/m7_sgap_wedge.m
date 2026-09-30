% m7_sgap_wedge.m -- register 1.-35: attribute the permanent-ToT s_gap wedge leg by leg.
%
% READ-ONLY. Does not edit au_pac.mod, does not write any committed artefact. Output goes to
% m7_sgap_wedge_out.txt (gitignored) or to the file named in the M7_WEDGE_OUT env var.
%
% WHAT IT MEASURES. Under eps_tot_perm x10 the production regime leaves a permanent s_gap of
% ~+0.0868% (check_bk_var NM_SGAP_END_PIN). s_gap is the GAP; the permanent ToT appreciation is
% supposed to live in s_bar = -theta_rer_com*pcom_bar. In a linear model the terminal value is
% EXACTLY additive over the equation's own legs:
%
%     s_gap(inf) * (1 - rho_s) = SUM_k c_k * driver_k(inf)          [REGIME=0 branch]
%     s_gap(inf)               = SUM_k c_k * driver_k(inf)          [forward branch, no rho_s]
%
% so the wedge can be attributed with ONE solve per regime and no recompiles.
%
% SECTION 1 (=Step A) the three-regime terminal wedge -- the premise test. The forward regimes'
%   branch carries no rho_s accumulation. If they leave ~0, the wedge is a REGIME=0 artefact as
%   1.-35 assumes; if they leave a comparable wedge, the 1/(1-rho_s) framing is wrong.
% SECTION 2 (=Step B) leg-by-leg decomposition of s_gap, with the IDENTITY RESIDUAL printed. The
%   residual is the proof the extraction is right -- a decomposition that does not close to
%   machine precision is not evidence. This is ACCOUNTING, not causal: the drivers are themselves
%   endogenous to s_gap. Step D (counterfactuals) is what separates the two.
% SECTION 3 (=Step C) REGIME=0 only: decompose pv_i_uip's own terminal across the 16 frozen
%   belief-VAR literal terms, to see whether the FX residual is INHERITED from a permanent real
%   gap (b_yhat_nm loads +2.618, b_u_gap -10.290) rather than produced in the FX block.
% SECTION 4 context: terminal values of the real-side gaps under the same shock.
%
% H = 400 to match check_bk_var's Hn (the harness m7_feer_ecform uses H=200; the pin is a Q400
% quantity, so a shorter horizon can read a slowly-converging path as a permanent wedge).

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');

outfile = getenv('M7_WEDGE_OUT');
if isempty(outfile), outfile = 'diagnostics/m7_sgap_wedge_out.txt'; end

H     = 400;
TOT   = 10.0;    % 10 per cent permanent ToT impulse, check_bk_var convention
HSHOW = [1 4 8 20 40 100 200 400];

L = {};
L{end+1} = sprintf('===== m7_sgap_wedge  (%s) =====', datestr(now,31));
L{end+1} = sprintf('register 1.-35 : permanent-ToT s_gap wedge, leg by leg.  eps_tot_perm x%.0f%%, H=%d', TOT, H);
L{end+1} = '';

wedge_end = nan(1,3); rlabel = cell(1,3); ri = 0;

for rnum = [0 2 1]
    ri = ri + 1;
    clear oo_ M_ options_;
    evalc(sprintf('dynare au_pac.mod -DREGIME=%d nograph nolog', rnum));
    switch rnum
        case 0, rname = 'REGIME=0 VAR (production)';
        case 1, rname = 'REGIME=1 full-MCE';
        case 2, rname = 'REGIME=2 HYBRID';
    end
    rlabel{ri} = rname;

    % ---- full state transition on the DR ordering (same construction as m7_feer_ecform) ----
    nstatic = M_.nstatic; npred = M_.npred; nboth = M_.nboth;
    iv = oo_.dr.order_var; n = M_.endo_nbr;
    Tf = zeros(n,n); Rf = zeros(n, M_.exo_nbr);
    ipred = oo_.dr.order_var(nstatic+1 : nstatic+npred+nboth);
    Tf(iv, ipred) = oo_.dr.ghx; Rf(iv, :) = oo_.dr.ghu;
    me = max(abs(eig(Tf)));

    % ---- impulse path, ECONOMIC impulse convention (R(:,j)*TOT), matching check_bk_var ----
    j = find(strcmp(M_.exo_names,'eps_tot_perm'),1);
    Y = zeros(n,H); Y(:,1) = Rf(:,j)*TOT;
    for t = 2:H, Y(:,t) = Tf*Y(:,t-1); end

    ROW = @(nm) local_row(M_.endo_names, nm);
    v   = @(nm) Y(ROW(nm), :);                  % contemporaneous path, native units
    vl  = @(nm) [0, Y(ROW(nm), 1:end-1)];       % one-quarter lag, zero pre-shock
    p   = @(nm) M_.params(local_prow(M_.param_names, nm));

    rho_s = p('rho_s');
    fwd   = (rnum ~= 0);                        % PVMODE_iuip==1 in REGIME 1 and 2 (mod :42-61)

    % ---- the s_gap equation's own legs, transcribed literally from au_pac.mod :3383 / :3419 ----
    % Steady-state constants (i_ss, tp_ss, pi_ss_*, i_ss_us) drop out of an IRF deviation path.
    leg = struct('name',{},'path',{});
    leg(end+1) = struct('name','alpha_s_uip  * pv_i_uip',        'path', -p('alpha_s_uip') * v('pv_i_uip'));
    leg(end+1) = struct('name','alpha_s_pi   * (pi_au-pi_us)gap','path',  p('alpha_s_pi')  * (v('pi_au_gap') - v('pi_us_gap')));
    leg(end+1) = struct('name','beta_s_tot   * pcom_gap',        'path', -p('beta_s_tot')  * v('pcom_gap'));
    % ⚠ TRANSCRIPTION MUST TRACK au_pac.mod. This is hardcoded, and R1 (2026-08-11) proved the
    % hazard is live: adding -cp_gap(-1) to the .mod without updating this line pushed the identity
    % residual from 1e-16 to 2.4e-04 and VOIDED the whole leg table. That is what the residual is
    % for -- never read the attribution without reading the residual first.
    rlong = (vl('i_10y_eh') - vl('cp_gap') - vl('pi_c')) - (vl('ibar_us') + vl('ustp_gap') - vl('pi_us'));
    leg(end+1) = struct('name','alpha_s_rlong* real long diff',  'path', -p('alpha_s_rlong') * rlong);
    nfa_g = vl('nfa_gdp') - vl('nfa_bar');
    if fwd
        leg(end+1) = struct('name','alpha_s_nfa  * FEER gap',        'path', -p('alpha_s_nfa') * nfa_g);
    else
        leg(end+1) = struct('name','(1-rho_s)*alpha_s_nfa * FEER',   'path', -(1-rho_s)*p('alpha_s_nfa') * nfa_g);
    end

    tot = zeros(1,H); for k = 1:numel(leg), tot = tot + leg(k).path; end
    sg  = v('s_gap'); sbar = v('s_bar'); pvu = v('pv_i_uip');
    if fwd, lhs = sg; else, lhs = sg - rho_s*[0, sg(1:end-1)]; end
    resid = lhs - tot;                                   % must be ~0 at every horizon

    wedge_end(ri) = sg(end)*100;

    % ---------------- SECTION 1 + 2 ----------------
    L{end+1} = sprintf('--------------------------------------------------------------------------------');
    L{end+1} = sprintf('%s   max|eig| %.9f   %s branch', rname, me, tern(fwd,'FORWARD (no rho_s)','PVMODE_iuip==0 (rho_s=0.775)'));
    L{end+1} = sprintf('   s_gap : end %+8.4f%%  peak %+8.4f%% @Q%d      s_bar end %+8.4f%%', ...
        sg(end)*100, maxabs(sg)*100, imaxabs(sg), sbar(end)*100);
    L{end+1} = sprintf('   IDENTITY RESIDUAL  max|lhs-sum(legs)| = %.3e   (end %+.3e)  <-- must be ~0 or SECTION 2 IS VOID', ...
        max(abs(resid)), resid(end));
    L{end+1} = '';
    L{end+1} = sprintf('   LEG CONTRIBUTIONS to s_gap, in %% of the gap (x100), at horizons:');
    hdr = ''; for hh = HSHOW, hdr = [hdr sprintf('%10s', sprintf('Q%d',hh))]; end
    L{end+1} = sprintf('   %-30s %s', 'leg', hdr);
    for k = 1:numel(leg)
        L{end+1} = sprintf('   %-30s %s', leg(k).name, sprintf('%10.5f', leg(k).path(HSHOW)*100));
    end
    L{end+1} = sprintf('   %-30s %s', 'SUM (= driver injection)', sprintf('%10.5f', tot(HSHOW)*100));
    if ~fwd
        L{end+1} = sprintf('   %-30s %s', 'SUM/(1-rho_s) = s_gap level', sprintf('%10.5f', tot(HSHOW)/(1-rho_s)*100));
    end
    L{end+1} = sprintf('   %-30s %s', 's_gap (actual)', sprintf('%10.5f', sg(HSHOW)*100));
    L{end+1} = '';
    L{end+1} = sprintf('   TERMINAL ATTRIBUTION (Q%d), share of the wedge:', H);
    denom = tot(end);
    for k = 1:numel(leg)
        c = leg(k).path(end);
        if fwd, lvl = c; else, lvl = c/(1-rho_s); end
        L{end+1} = sprintf('     %-30s  %+9.5f%% of s_gap   (%6.1f%% of total)', leg(k).name, lvl*100, 100*c/sign0(denom));
    end
    L{end+1} = '';

    % ---------------- SECTION 3 : pv_i_uip literal, REGIME=0 only ----------------
    if ~fwd
        % Frozen belief-VAR PV literal, au_pac.mod :3371. Hardcoded, but SELF-ASSERTING: the
        % reconstruction residual below fires if the literal is ever re-estimated or re-ordered.
        pvc = { ...
            -0.080000000000, 'i_us MINUS ibar_us (contemp)', v('i_us') - v('ibar_us'); ...
            +0.326346145410, 'b_g_gap(-1)',          vl('b_g_gap'); ...
            +0.011843365356, 'b_s_gap(-1)',          vl('b_s_gap'); ...
            -0.042488073213, 'b_s_gap_lag(-1)',      vl('b_s_gap_lag'); ...
            +2.618193772855, 'b_yhat_nm(-1)',        vl('b_yhat_nm'); ...
            +0.063946009601, 'b_q_m_gap(-1)',        vl('b_q_m_gap'); ...
            +0.081677795806, 'b_yhat_nmk_gap(-1)',   vl('b_yhat_nmk_gap'); ...
            +0.125994423119, 'b_yhat_dw_gap(-1)',    vl('b_yhat_dw_gap'); ...
            +0.241239372572, 'b_i_gap(-1)',          vl('b_i_gap'); ...
            +0.037656629319, 'b_pi_au_gap(-1)',      vl('b_pi_au_gap'); ...
            -10.28961822453, 'b_u_gap(-1)',          vl('b_u_gap'); ...
            -0.003022959338, 'b_yhat_us(-1)',        vl('b_yhat_us'); ...
            -0.060167279357, 'pi_us_gap(-1)',        vl('pi_us_gap'); ...
            -0.000031783577, 'piQ(-1)',              vl('piQ'); ...
            +0.000841214723, 'pi_m(-1)',             vl('pi_m'); ...
            +0.000257094295, 'dln_pcom(-1)',         vl('dln_pcom') };
        pvsum = zeros(1,H);
        for k = 1:size(pvc,1), pvsum = pvsum + pvc{k,1}*pvc{k,3}; end
        pvres = pvu - pvsum;
        L{end+1} = sprintf('   ---- SECTION 3 : pv_i_uip terminal, across the frozen belief-VAR literal ----');
        L{end+1} = sprintf('   RECONSTRUCTION RESIDUAL max %.3e (end %+.3e)  <-- fires if the literal moved', ...
            max(abs(pvres)), pvres(end));
        L{end+1} = sprintf('   pv_i_uip end = %+.6f ; the alpha_s_uip leg it feeds = %+.5f%% of s_gap', ...
            pvu(end), -p('alpha_s_uip')*pvu(end)/(1-rho_s)*100);
        pvends = zeros(1,size(pvc,1));
        for k = 1:size(pvc,1), tmpk = pvc{k,3}; pvends(k) = pvc{k,1}*tmpk(end); end
        [~, ord] = sort(abs(pvends), 'descend');
        L{end+1} = sprintf('     %-24s %12s %12s %12s', 'belief state', 'coef', 'state end', 'contrib end');
        for k = ord
            tmpk = pvc{k,3};
            L{end+1} = sprintf('     %-24s %12.6f %12.6f %12.6f', pvc{k,2}, pvc{k,1}, tmpk(end), pvends(k));
        end
        L{end+1} = '';
    end

    % ---------------- SECTION 4 : real-side context ----------------
    ctx = {'i_10y_eh','pv_i','tp','cp_gap','i_au','ibar','pi_c', ...
           'yhat_au','yhat_nm','u_gap','nfa_gdp','nfa_bar','pcom_gap','pcom_bar','pcom_level'};
    L{end+1} = sprintf('   ---- SECTION 4 : real-side terminals under the same shock ----');
    for k = 1:numel(ctx)
        if isempty(local_row_soft(M_.endo_names, ctx{k})), continue; end
        pth = v(ctx{k});
        L{end+1} = sprintf('     %-12s end %+10.6f   peak %+10.6f @Q%d', ctx{k}, pth(end), maxabs(pth), imaxabs(pth));
    end
    L{end+1} = '';
end

L{end+1} = '================================================================================';
L{end+1} = 'SECTION 1 SUMMARY -- the premise test (terminal eps_tot_perm -> s_gap, per cent):';
for k = 1:3
    L{end+1} = sprintf('   %-28s %+8.4f%%', rlabel{k}, wedge_end(k));
end
L{end+1} = 'If the two FORWARD regimes leave ~0 the wedge is a REGIME=0 branch artefact (1.-35 as framed).';
L{end+1} = 'If they leave a comparable wedge, the 1/(1-rho_s) framing is wrong and the seam is elsewhere.';

txt = strjoin(L, newline);
fid = fopen(outfile,'w'); fprintf(fid,'%s\n',txt); fclose(fid);
disp(txt);

% ---------------------------------------------------------------------------
function r = local_row(names, nm)
    r = find(strcmp(names, nm), 1);
    if isempty(r), error('m7_sgap_wedge:missing', 'endogenous variable %s not found', nm); end
end
function r = local_row_soft(names, nm)
    r = find(strcmp(names, nm), 1);
end
function r = local_prow(names, nm)
    r = find(strcmp(names, nm), 1);
    if isempty(r), error('m7_sgap_wedge:missingparam', 'parameter %s not found', nm); end
end
function y = maxabs(x)
    [~,i] = max(abs(x)); y = x(i);
end
function i = imaxabs(x)
    [~,i] = max(abs(x));
end
function y = sign0(x)
    y = x; if abs(x) < 1e-14, y = NaN; end
end
function s = tern(c,a,b)
    if c, s = a; else, s = b; end
end
