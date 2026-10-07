% ecb_shock_matrix.m -- like-for-like IRF matrix for the ECB-BASE / ECB-(RE)BASE comparison.
%
% WHY THIS EXISTS. dynare/pins/CURRENT_IRF_PINS.txt is the authoritative pin record, but it is
% not shaped for a cross-model comparison against ECB-BASE Figs D.3/D.7/D.8/D.9 and
% ECB-(RE)BASE Figs 2/3:
%   * the conditional-shock section reports dln_c / dln_ib / dln_x / dln_m -- QUARTERLY GROWTH
%     RATES -- while the ECB figures plot LEVEL deviations. Comparing them is a category error.
%   * inflation/rates are pinned in %/q; every ECB figure is ANNUALISED pp (x4).
%   * the pins carry eps_q_us (a transitory US output-GAP shock, AR 0.8057) as the "foreign
%     demand" line. ECB-BASE Fig D.8 is a PERMANENT +1% world-demand LEVEL shock. The AUSPAC
%     analogue of that is eps_wdr (ln_wdr is I(1), so a one-off 0.01 IS a permanent +1% level).
%     Both are emitted here.
%   * the pins only carry the conditional shocks for REGIME=0; the ordering question needs
%     REGIME=2 and REGIME=1 as well.
%
% Emits levels (x100 = per cent), annualised rates (x4 = pp), and year-ended inflation, for
% three regimes and seven shocks. REGIME=0 is exact from the backward state-space (T,R, all
% endogenous names available); REGIME=1/2 read stoch_simul oo_.irfs (restricted to the
% stoch_simul var list, hence X/M levels are cumulated from dln_x/dln_m, exact to first order).
%
% Leaves the build in REGIME=0 (production) state -- see CLAUDE.md's MCE-artefact hazard.
%
% RE-RUN 2026-09-02 (dd-auspac ECB-audit ladder row 0.3; D §5.1 / P15). The 2026-08-19 matrix and
% dynare/pins/CURRENT_IRF_PINS.txt disagreed on ln_IB and on NOTHING else (eps_i R0 -3.533 vs
% -2.157; eps_g +0.541 vs -0.418), the pins being authoritative. This run is at the pinned
% vintage (au_pac.mod hash 81152876...), so the two must now agree; if they do not, that is a
% finding about ln_IB_star, not a reason to prefer either file.
% ⭐ NEW ARM, same date: a SUSTAINED-G variant of eps_g. Production's eps_g is a one-off 1 pp
% growth impulse whose level error-correction (b0_g) reverses it -- the FR-BDF-comparable
% TRANSITORY shock. ECB-(RE)BASE Fig 12 holds G at +1 % of GDP for the whole horizon. The arm
% below SOLVES for the eps_g path that holds ln_G at exactly +1 % of GDP for H quarters
% (deconvolution of the model's own ln_G impulse response -- exact to first order, which is
% all the state-space is) and reports every variable on that path. The transitory arm is kept
% unchanged for FR-BDF. 'kind' column: 'impulse' (as before) or 'sustained'.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/dynare');
outdir = '/Users/davidstephan/Documents/AUSPAC/research/comparators/standard_shocks_2026-08-19';
fid = fopen(fullfile(outdir,'auspac_shock_matrix.txt'),'w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

H = 60;
% shock name, target size, label
SH = { 'eps_i',    0.25, '100bp monetary (eps_i)',                          'impulse'; ...
       'eps_tp',   0.25, '100bp term premium (eps_tp)',                      'impulse'; ...
       'eps_wdr',  0.01, 'PERMANENT +1% world demand (eps_wdr)',             'impulse'; ...
       'eps_q_us', 0.01, '+1pp US output gap (eps_q_us, AR 0.806)',          'impulse'; ...
       'eps_pQ_nm',1.00, '1pp cost-push (eps_pQ_nm)',                        'impulse'; ...
       'eps_g',    0.01, '1pp govt consumption growth (eps_g), TRANSITORY -- FR-BDF comparator', 'impulse'; ...
       'eps_g',    0.01, 'SUSTAINED G: ln_G held at +1% of GDP for H quarters (eps_g path by deconvolution) -- ECB-(RE)BASE Fig 12 comparator', 'sustained'; ...
       'eps_pcom', 10.0, '+10% commodity price (eps_pcom)',                  'impulse' };

% level-class (fraction, print x100 = %)
LV = {'ln_Q','yhat_au','ln_C','ln_IB','ln_IH','ln_N','ln_QN','s_gap','ln_G'};
% rate-class (%/q, print x4 = annualised pp)
RT = {'piQ','pi_c','pi_au','pi_w','i_au','i_10y'};

pp('AUSPAC like-for-like IRF matrix for the ECB-BASE / ECB-(RE)BASE comparison');
pp('generated %s by research/comparators/standard_shocks_2026-08-19/ecb_shock_matrix.m', datestr(now,'yyyy-mm-dd HH:MM')); %#ok<TNOW1,DATST>
pp('LEVELS in %% deviation (fraction-class x100); RATES annualised pp (%%/q x4).');
pp('reported: impact Q1, peak (max |.|) with its quarter, and Q4 / Q8 / Q20 / Q40.');
pp('X and M are export/import LEVELS, cumulated from dln_x / dln_m (first-order exact).');
pp('');

for reg = [0 2 1]
    eval(sprintf('dynare au_pac.mod -DREGIME=%d nograph nolog noclearall fast', reg));
    assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', sprintf('ecb_shock_matrix(R%d)', reg));
    rn = {'REGIME=0 backward VAR','REGIME=1 full MCE','REGIME=2 HYBRID (financial forward)'};
    pp('================================================================================');
    pp('== %s ==', rn{reg+1});
    pp('================================================================================');

    n = M_.endo_nbr; ne = M_.exo_nbr; ss = oo_.dr.ys;
    row = @(v) find(strcmp(M_.endo_names,v),1);
    col = @(s) find(strcmp(M_.exo_names,s),1);
    if reg == 0
        g1 = full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
                  M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
        Jm1 = g1(:,1:n); J0 = g1(:,n+1:2*n); Jexo = g1(:,3*n+1:3*n+ne);
        T = -(J0\Jm1); R = -(J0\Jexo);
        % steady-state expenditure shares, for the fiscal multiplier normalisation
        for nm = {'share_g_nom','share_c_nom','share_x_nom'}
            k = row(nm{1});
            if ~isempty(k), pp('  [SS] %-14s = %.4f', nm{1}, ss(k)); end
        end
    end

    for k = 1:size(SH,1)
        s = SH{k,1}; tgt = SH{k,2}; lab = SH{k,3}; kind = SH{k,4};
        if isempty(col(s)), pp('-- %s : SHOCK ABSENT -- skipped', lab); continue; end
        sig = sqrt(M_.Sigma_e(col(s),col(s)));
        pp('');
        pp('-- %s   [scale %.4f = target/sigma, sigma=%.6g] --', lab, tgt/sig, sig);
        u = [];
        if strcmp(kind, 'sustained')
            % the UNIT ln_G response, then the eps_g path u that holds ln_G at tgtG every quarter:
            % lower-triangular Toeplitz solve (exact to first order). share READ from the SS.
            if reg == 0, gu = pathTR(T,R,row('ln_G'),col(s),H);
            else, gu = oo_.irfs.(['ln_G_' s])(:)/sig; gu = gu(1:min(H,end)); end
            gu = gu(:); Hs = numel(gu);
            % share_g_nom is a DEVIATION (SS = 0), so the share is the PARAMETER w_gc, READ from M_.params.
            % (The 2026-09-02 22:31 run fell back to the literal 0.20 for exactly that reason; w_gc = 0.20, so
            % every number in that artefact stands; the source line just reads FALLBACK.)
            kW = find(strcmp(M_.param_names, 'w_gc'), 1); shareG = 0.20; shsrc = 'FALLBACK 0.20 (w_gc absent)';
            if ~isempty(kW) && isfinite(M_.params(kW)) && M_.params(kW) > 0, shareG = M_.params(kW); shsrc = 'READ from M_.params w_gc'; end
            tgtG = 0.01/shareG;
            if abs(gu(1)) < 1e-12, pp('   ⛔ ln_G does not respond at impact; a sustained path cannot be solved -- skipped'); continue; end
            Gm = toeplitz(gu, [gu(1), zeros(1,Hs-1)]);
            u  = Gm \ (tgtG*ones(Hs,1));
            ach = filter(gu, 1, u);
            pp('   CONTROL: ln_G held at %+.4f %% (1 %% of GDP at share %.4f, %s): max|dev| = %.1e over %d quarters', ...
               100*tgtG, shareG, shsrc, max(abs(ach - tgtG)), Hs);
            pp('   eps_g path (level units): Q1 %+.5f  Q2 %+.5f  Q4 %+.5f  Q8 %+.5f  Q20 %+.5f  Q40 %+.5f  (sum %+.4f)', ...
               u(1), u(min(2,end)), u(min(4,end)), u(min(8,end)), u(min(20,end)), u(min(40,end)), sum(u));
        end
        pp('   %-10s %9s %9s %6s %9s %9s %9s %9s', 'variable','Q1','peak','@Q','Q4','Q8','Q20','Q40');

        for v = [LV, {'ln_X','ln_M'}, RT]
            vn = v{1};
            y = [];
            if reg == 0
                if strcmp(vn,'ln_X'), y = cumsum(pathTR(T,R,row('dln_x'),col(s),H))*tgt;
                elseif strcmp(vn,'ln_M'), y = cumsum(pathTR(T,R,row('dln_m'),col(s),H))*tgt;
                elseif ~isempty(row(vn)), y = pathTR(T,R,row(vn),col(s),H)*tgt;
                end
            else
                sc = tgt/sig;
                if strcmp(vn,'ln_X') && isfield(oo_.irfs,['dln_x_' s]), y = cumsum(oo_.irfs.(['dln_x_' s])(:))*sc;
                elseif strcmp(vn,'ln_M') && isfield(oo_.irfs,['dln_m_' s]), y = cumsum(oo_.irfs.(['dln_m_' s])(:))*sc;
                elseif isfield(oo_.irfs,[vn '_' s]), y = oo_.irfs.([vn '_' s])(:)*sc;
                end
                if numel(y) > H, y = y(1:H); end
            end
            if isempty(y), continue; end
            if ~isempty(u), y = y(:)/tgt; y = filter(y(1:numel(u)), 1, u); end   % sustained: convolve the UNIT path with the eps_g path
            isrt = any(strcmp(vn, RT));
            f = 4.0; if ~isrt, f = 100.0; end
            y = y(:)*f;
            [~,q] = max(abs(y));
            q4 = y(min(4,end)); q8 = y(min(8,end)); q20 = y(min(20,end)); q40 = y(min(40,end));
            pp('   %-10s %+9.4f %+9.4f %6d %+9.4f %+9.4f %+9.4f %+9.4f', vn, y(1), y(q), q, q4, q8, q20, q40);
        end
        % year-ended CPI inflation (4q rolling sum of pi_c), like the ECB HICP panels
        yc = [];
        if reg == 0 && ~isempty(row('pi_c')), yc = pathTR(T,R,row('pi_c'),col(s),H)*tgt;
        elseif reg ~= 0 && isfield(oo_.irfs,['pi_c_' s]), yc = oo_.irfs.(['pi_c_' s])(:)*(tgt/sig);
        end
        if ~isempty(yc) && ~isempty(u), yc = yc(:)/tgt; yc = filter(yc(1:numel(u)), 1, u); end
        if ~isempty(yc)
            yc = yc(:); ye = yc(4:end)+yc(3:end-1)+yc(2:end-2)+yc(1:end-3);
            [~,qq] = max(abs(ye));
            pp('   %-10s %+9.4f %+9.4f %6d %+9.4f %+9.4f %+9.4f %+9.4f', 'pi_c[y/y]', ye(1), ye(qq), qq+3, ye(min(4,end)), ye(min(8,end)), ye(min(20,end)), ye(min(40,end)));
        end
    end
end

% restore the production build (REGIME=1/2 leave MCE artefacts in dynare/au_pac/)
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
pp('');
pp('build restored to REGIME=0.');
fclose(fid);
fprintf('\nwrote auspac_shock_matrix.txt\n');

function y = pathTR(T,R,rv,cs,H)
    y = zeros(H,1); x = R(:,cs); y(1) = x(rv);
    for h = 2:H, x = T*x; y(h) = x(rv); end
end
