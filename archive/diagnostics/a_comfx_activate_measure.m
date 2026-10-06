%% a_comfx_activate_measure.m -- COMFX activation measurement, ALL THREE REGIMES, 2026-07-26
%
% Register 4.3 Phase-A re-adjudication (research/sessions_archive/session_2026-07-27/A_comfx_phaseA.md).
% Runs the model with -DCOMFX=1 in REGIME=0/1/2 and, for each of a small menu of
% (beta_s_news, rho_rp_com) pairs, reports:
%   - max|eig| and the BK count against the committed band (K1)
%   - the 10% eps_pcom s_gap IMPACT elasticity (Q1) and the Q2/Q4 elasticities (K3)
%   - the pi_au Q1 response (K6)
%   - yhat_au peak
% NOTHING IS WRITTEN TO au_pac.mod. Parameter variation is via set_param_value + re-solve, so the
% committed calibration is untouched.
%
% Menu:
%   (a) beta_s_news = 0        -> MUST reproduce the committed COMFX=0 pins exactly (gating/inertness
%                                 check: with beta=0 the wedge is a zero-forced state, so the only
%                                 spectrum change is the appended root rho_rp_com)
%   (b) 0.0395 / 0.35          -> the COMMITTED activation values (C1 S4.2 residual moment-match to
%                                 the register's 0.0624 RF comparator)
%   (c) 0.2163 / 0.36          -> the values implied by the Phase-A DECAY TEST
%                                 (estimate_comfx_decay_test.m, spec D, 1993Q2+, L=8:
%                                  beta_0 = 0.2574 -> beta_s_news = (0.2574-0.0188)/1.1035 = 0.2163;
%                                  rho_rp_com = impact-window root 0.36)
%   (d) 0.2163 / 0.90          -> the same magnitude at the K5-firing decay, to price the K3 cost of
%                                 the persistent reading
%   (e) 0.0395 / 0.90          -> committed magnitude at the K5-firing decay (isolates the rho effect)
%
% REGIME=0 uses the EXACT backward state-space (T,R rebuilt from dynamic_g1 at the current params),
% byte-compatible with repin_irf.m's REGIME=0 leg, so its numbers are directly comparable to
% CURRENT_IRF_PINS. REGIME=1/2 use stoch_simul, as repin_irf does.
%
% Sign: this script prints the s_gap elasticity in MODEL sign (s_gap<0 = AUD appreciation), matching
% CURRENT_IRF_PINS.txt. Negate for the appreciation-positive convention used in the deliverable.
%
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -sd archive -batch "a_comfx_activate_measure"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
H  = 200;
TC = 10.0;      % 10% eps_pcom, the pinned convention

MENU = [ 0.0000 0.35 ;
         0.0395 0.35 ;
         0.2163 0.36 ;
         0.2163 0.90 ;
         0.0395 0.90 ];
MLBL = {'(a) beta=0        [inertness check]', ...
        '(b) 0.0395 / 0.35 [COMMITTED]', ...
        '(c) 0.2163 / 0.36 [DECAY-TEST estimated]', ...
        '(d) 0.2163 / 0.90 [estimated mag, K5 decay]', ...
        '(e) 0.0395 / 0.90 [committed mag, K5 decay]'};

% committed COMFX=0 gate values and bands (register S3 battery)
GATE = struct('reg',{0,1,2}, 'lbl',{'VAR (REGIME=0)','full-MCE (REGIME=1)','HYBRID (REGIME=2)'}, ...
              'committed',{1.000000, 2.216785, 1.087599}, 'band',{1.000001, 2.221267, 1.088043});
% committed COMFX=0 per-regime commodity pins (CURRENT_IRF_PINS.txt, MODEL sign)
PIN = struct('reg',{0,1,2}, 'q1el',{-0.018837, -0.018437, -0.019518});

L = {};
L{end+1} = sprintf('a_comfx_activate_measure.m -- run %s', datestr(now,31));
L{end+1} = 'COMFX=1 activation measurement, three regimes. s_gap elasticity in MODEL sign (<0 = appreciation).';
L{end+1} = 'K3 threshold: |Q4 elasticity| > 0.17 -> ABANDON.  K6: pi_au Q1 <= 0 -> re-calibrate/abandon.';
L{end+1} = '';

for gi = 1:numel(GATE)
    rnum = GATE(gi).reg;
    L{end+1} = sprintf('================ REGIME=%d  %s ================', rnum, GATE(gi).lbl);
    L{end+1} = sprintf('committed COMFX=0: max|eig| = %.6f ; band <= %.6f ; s_gap Q1 elast = %+.6f', ...
        GATE(gi).committed, GATE(gi).band, PIN(gi).q1el);
    clear oo_ M_ options_;
    okc = true;
    try
        eval(sprintf('dynare au_pac.mod -DREGIME=%d -DCOMFX=1 nograph nolog noclearall', rnum));
    catch ME
        L{end+1} = sprintf('  DYNARE FAILED: %s', ME.message); okc = false;
    end
    if ~okc, L{end+1}=''; continue; end
    if ~any(strcmp(M_.endo_names,'rp_com'))
        L{end+1} = '  !! rp_com NOT in endo_names -- COMFX gate did not activate. ABORT this regime.';
        L{end+1} = ''; continue;
    end
    L{end+1} = sprintf('  COMFX gate ACTIVE: rp_com present ; endo_nbr=%d ; params=%d', M_.endo_nbr, numel(M_.params));

    ne = M_.exo_nbr; nn = M_.endo_nbr;
    cpc = find(strcmp(M_.exo_names,'eps_pcom'),1);
    sig_pcom = sqrt(M_.Sigma_e(cpc,cpc));
    rw = @(v) find(strcmp(M_.endo_names,v),1);
    options_.nograph = 1; options_.noprint = 1; options_.irf = H;
    vl = {'yhat_au','pi_au','s_gap','ln_Q'};
    vl = vl(ismember(vl, M_.endo_names));

    L{end+1} = sprintf('  %-42s %9s %6s %6s %11s %11s %11s %10s %10s', ...
        'menu', 'max|eig|','n_exp','nfwd','Q1 elast','Q2 elast','Q4 elast','pi_au Q1','yhat pk');

    for mi = 1:size(MENU,1)
        set_param_value('beta_s_news', MENU(mi,1));
        set_param_value('rho_rp_com',  MENU(mi,2));

        maxeig=NaN; n_exp=NaN; nfwd=NaN; e1=NaN; e2=NaN; e4=NaN; p1=NaN; ypk=NaN;
        if rnum == 0
            % exact backward state-space, identical construction to repin_irf.m's REGIME=0 leg
            ss = oo_.dr.ys;
            g1 = full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
                 M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
            Jm1 = g1(:,1:nn); J0 = g1(:,nn+1:2*nn); Jexo = g1(:,3*nn+1:3*nn+ne);
            T = -(J0\Jm1); R = -(J0\Jexo);
            maxeig = max(abs(eig(T))); n_exp = sum(abs(eig(T)) > 1+1e-6); nfwd = 0;
            pth = @(v) TC*irfpath(T,R,rw(v),cpc,H);
            sg = 100*pth('s_gap');
            e1 = sg(1)/TC; e2 = sg(2)/TC; e4 = sg(4)/TC;
            pa = pth('pi_au'); p1 = pa(1);
            yy = 100*pth('yhat_au'); [~,yq] = max(abs(yy)); ypk = yy(yq);
        else
            try
                [~, oo_, options_, M_] = stoch_simul(M_, options_, oo_, vl);
            catch ME2
                L{end+1} = sprintf('  %-42s stoch_simul FAILED: %s', MLBL{mi}, ME2.message);
                continue;
            end
            ev = oo_.dr.eigval; ev = ev(isfinite(ev));
            maxeig = max(abs(ev)); n_exp = sum(abs(ev) > 1+1e-6); nfwd = M_.nsfwrd;
            sc = TC/sig_pcom;
            if isfield(oo_.irfs,'s_gap_eps_pcom')
                sg = 100*sc*oo_.irfs.s_gap_eps_pcom(:);
                e1 = sg(1)/TC; e2 = sg(2)/TC; e4 = sg(4)/TC;
            end
            if isfield(oo_.irfs,'pi_au_eps_pcom'), p1 = sc*oo_.irfs.pi_au_eps_pcom(1); end
            if isfield(oo_.irfs,'yhat_au_eps_pcom')
                yy = 100*sc*oo_.irfs.yhat_au_eps_pcom(:); [~,yq]=max(abs(yy)); ypk = yy(yq);
            end
        end
        L{end+1} = sprintf('  %-42s %9.6f %6d %6d %+11.6f %+11.6f %+11.6f %+10.4f %+10.4f', ...
            MLBL{mi}, maxeig, n_exp, nfwd, e1, e2, e4, p1, ypk);
    end

    % restore committed values before leaving the regime
    set_param_value('beta_s_news', 0.0395);
    set_param_value('rho_rp_com',  0.35);
    L{end+1} = '';
end

L{end+1} = 'NOTE on K3/K6 readings: K3 fires if |Q4 elasticity| exceeds 0.17 (base 0.1378, MODEL sign';
L{end+1} = '  -0.1378). K6 fires if pi_au Q1 turns <= 0 (base +0.1116 %/q in REGIME=0).';
L{end+1} = 'NOTE: menu row (a) beta_s_news=0 should reproduce the committed COMFX=0 elasticity to ~1e-6';
L{end+1} = '  in every regime; the only spectrum difference is the appended root rho_rp_com=0.35.';

txt = strjoin(L, newline);
fprintf('%s\n', txt);
fid = fopen(fullfile(fileparts(mfilename('fullpath')),'a_comfx_activate_measure.txt'),'w');
fprintf(fid,'%s\n',txt); fclose(fid);

function y = irfpath(T,R,rv,cs,H)
    y = zeros(H,1); x = R(:,cs); y(1) = x(rv);
    for h = 2:H, x = T*x; y(h) = x(rv); end
end
