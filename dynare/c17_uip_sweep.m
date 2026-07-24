% c17_uip_sweep.m -- C17 UIP sensitivity sweep for RDP §10.3.7 limitation 3.
%
% Sweeps alpha_s_uip x{1, 2, 4} under REGIME=1 (full-MCE) and REGIME=2 (HYBRID).
% REGIME=0 is left untouched (produces its own baseline from check_bk_var).
%
% Baseline (x1 = current calibration):
%   REGIME=0 VAR: yhat_au -0.3390% @Q7, ln_Q -0.3660% @Q8, s_gap -4.146% (pcom shock from pins)
%   REGIME=1 MCE: yhat_au -0.3783% @Q6, ln_Q -0.4333% @Q8, s_gap -0.5864%  (from check_bk_report_regime1.txt)
%   REGIME=2 HYBRID: yhat_au -0.3861% @Q7, ln_Q -0.4510% @Q18, s_gap -0.6115% (from check_bk_report.txt)
%
% Deliverable: does VAR<MCE<HYBRID ordering survive regime-consistent recalibration?
% At what coupling does it flip (if it does)?
%
% Run from dynare/ directory:
%   /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "c17_uip_sweep"
%
% Output: c17_uip_sweep_results.txt (in dynare/ dir)
%
% IMPORTANT: Does NOT modify au_pac.mod. Writes no committed files.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');

alpha_base = 0.0185;   % baseline alpha_s_uip from au_pac.mod line 1310
multipliers = [1, 2, 4];
regimes = [1, 2];
regime_labels = {'full-MCE', 'HYBRID'};

% IRF horizon (matches stoch_simul irf=200 in au_pac.mod)
H = 200;

% Store results: regime x multiplier
% Fields: yhat_trough, yhat_q, lnQ_trough, lnQ_q, pi_au_peak, pi_au_q, sgap_peak, sgap_q
% BK status: bk_ok (1=pass), n_exp, nfwd, maxeig
results = struct();

% =========================================================================
% BASELINE REFERENCE (REGIME=0, x1) from CURRENT_IRF_PINS.txt + check_bk_var_report.txt
% =========================================================================
% VAR REGIME=0 baseline (from pins, not re-run here to avoid interfering with forward regimes)
results.R0 = struct();
results.R0.yhat_trough = -0.3390; results.R0.yhat_q = 7;
results.R0.lnQ_trough  = -0.3660; results.R0.lnQ_q  = 8;
results.R0.sgap_peak   = -0.6115; % from check_bk_var_report (different scale from pcom)
% NOTE: the VAR s_gap peak from check_bk_var_report is for the MONETARY IRF (100bp eps_i)
% From check_bk_var_report.txt the s_gap monetary peak needs to be read from the file
% The CURRENT_IRF_PINS pcom s_gap -4.146% is for the COMMODITY shock, not monetary.
% From check_bk_report.txt (HYBRID monetary): s_gap peak -0.6115%
% We need the VAR monetary s_gap peak from check_bk_var_report.txt -- read it below.

% =========================================================================
% Read VAR baseline s_gap from check_bk_var_report.txt
% =========================================================================
var_sgap_base = NaN; var_yhat_base = NaN;
try
    fid_r = fopen('check_bk_var_report.txt','r');
    if fid_r >= 0
        txt_r = fread(fid_r, '*char')'; fclose(fid_r);
        tok = regexp(txt_r, 's_gap peak ([+-]\d+\.\d+)%', 'tokens', 'once');
        if ~isempty(tok), var_sgap_base = str2double(tok{1}); end
        tok2 = regexp(txt_r, 'yhat_au peak ([+-]\d+\.\d+)%', 'tokens', 'once');
        if ~isempty(tok2), var_yhat_base = str2double(tok2{1}); end
    end
catch
end

lines = {};
lines{end+1} = '========== C17 UIP SENSITIVITY SWEEP (REGIME=1,2 ; alpha_s_uip x1/x2/x4) ==========';
lines{end+1} = sprintf('Baseline alpha_s_uip = %.4f', alpha_base);
lines{end+1} = sprintf('REGIME=0 VAR baseline (from pins/report, NOT re-run): yhat_au trough %.4f%% @Q%d ; ln_Q trough %.4f%% @Q%d', ...
    -0.3390, 7, -0.3660, 8);
lines{end+1} = sprintf('  VAR s_gap monetary peak (from check_bk_var_report): %.4f%%', var_sgap_base);
lines{end+1} = '';

% =========================================================================
% SWEEP: regimes x multipliers
% =========================================================================
sweep_tbl = {};   % for summary table

for ri = 1:numel(regimes)
    rnum = regimes(ri);
    rlbl = regime_labels{ri};

    lines{end+1} = sprintf('---------- REGIME=%d (%s) ----------', rnum, rlbl);

    % Compile the model for this regime (once per regime)
    clear oo_ M_ options_;
    try
        eval(sprintf('dynare au_pac.mod -DREGIME=%d nograph', rnum));
    catch ME
        lines{end+1} = sprintf('  ERROR: dynare compile failed for REGIME=%d: %s', rnum, ME.message);
        continue;
    end

    if ~exist('M_','var') || ~isfield(oo_,'dr') || ~isfield(oo_.dr,'ghx') || isempty(oo_.dr.ghx)
        lines{end+1} = sprintf('  ERROR: REGIME=%d solve failed (no decision rule)', rnum);
        continue;
    end

    % Determine BK diagnostics
    ev = oo_.dr.eigval; ev = ev(isfinite(ev));
    n_exp_base = sum(abs(ev) > 1 + 1e-6);
    nfwd_base  = M_.nsfwrd;
    maxeig_base = max(abs(ev));

    lines{end+1} = sprintf('  Baseline BK: n_exp=%d nsfwrd=%d max|eig|=%.6f (BK=%d)', ...
        n_exp_base, nfwd_base, maxeig_base, n_exp_base==nfwd_base);

    options_.nograph = 1;
    options_.noprint = 1;
    options_.irf = H;

    % Get shock scaling
    ei = find(strcmp(M_.exo_names,'eps_i'),1);
    if isempty(ei)
        lines{end+1} = '  ERROR: eps_i shock not found';
        continue;
    end
    stdv_i = sqrt(M_.Sigma_e(ei,ei));
    sc = 0.25 / stdv_i;   % 100bp scaling (matches check_bk.m)

    % Variable list for stoch_simul
    vl_sweep = {'yhat_au','pi_au','s_gap','ln_Q','i_au'};
    vl_sweep = vl_sweep(ismember(vl_sweep, M_.endo_names));

    for mi = 1:numel(multipliers)
        mult = multipliers(mi);
        new_alpha = alpha_base * mult;

        % Set parameter
        set_param_value('alpha_s_uip', new_alpha);

        % Re-solve
        ok_solve = true;
        try
            [~, oo_, options_, M_] = stoch_simul(M_, options_, oo_, vl_sweep);
        catch ME2
            lines{end+1} = sprintf('  x%d: stoch_simul FAILED: %s', mult, ME2.message);
            ok_solve = false;
        end

        if ~ok_solve || ~isfield(oo_.irfs,'yhat_au_eps_i')
            lines{end+1} = sprintf('  x%d: IRF not available (solve failed)', mult);
            sweep_tbl{end+1} = sprintf('R%d %s x%d  SOLVE_FAIL', rnum, rlbl, mult);
            continue;
        end

        % Check BK after re-solve
        ev2 = oo_.dr.eigval; ev2 = ev2(isfinite(ev2));
        n_exp2 = sum(abs(ev2) > 1 + 1e-6);
        nfwd2  = M_.nsfwrd;
        maxeig2 = max(abs(ev2));
        bk_ok2 = (n_exp2 == nfwd2);

        % Determine eig_band (same logic as check_bk.m)
        disc = [0.92 0.97 0.95 0.98];
        try
            pn = M_.param_names; pv_ = M_.params;
            gp_ = @(s,d) local_getp(pn,pv_,s,d);
            disc = [gp_('beta_uip',0.92) gp_('kappa_10',0.97) gp_('beta_c',0.95) gp_('beta_w',0.98)];
        catch, end
        eig_band2 = max(1./disc)*(1+1e-3);
        if rnum == 1
            try
                b0s = [gp_('b0_c',0.20) gp_('b0_n',0.50) gp_('b0_pQ',0.26) gp_('b0_ib',0.10) gp_('b0_ih',0.30) gp_('b0_ibm',0.13)];
                eig_band2 = max(1./(gp_('beta_pac',0.98)*(1-b0s))) * (1 + 2e-3);
            catch
                eig_band2 = 2.06;
            end
        end
        eig_ok2 = (maxeig2 <= eig_band2);
        bk_full2 = bk_ok2 && eig_ok2;

        % Extract IRFs (scaled to 100bp)
        yv = oo_.irfs.yhat_au_eps_i(:) * sc * 100;
        [~, ytq] = min(yv);   % trough (most negative)
        yhat_trough = yv(ytq);

        if isfield(oo_.irfs,'ln_Q_eps_i')
            lqv = oo_.irfs.ln_Q_eps_i(:) * sc * 100;
            [~, lqtq] = min(lqv);
            lnQ_trough = lqv(lqtq);
        else
            lnQ_trough = NaN; lqtq = NaN;
        end

        sv = oo_.irfs.s_gap_eps_i(:) * sc * 100;
        [~, spq] = min(sv);   % s_gap peaks NEGATIVE (AUD appreciates on rate hike)
        sgap_peak = sv(spq);

        pv2 = oo_.irfs.pi_au_eps_i(:) * sc;   % pi_au is percent-class, no x100
        [~, ppq] = min(pv2);   % CPI also negative (disinflation)
        pi_au_peak = pv2(ppq);

        lines{end+1} = sprintf('  x%d (alpha=%.4f): BK=%d(%d==%d) eig=%.4f/%.4f | yhat_au %.4f%%@Q%d | ln_Q %.4f%%@Q%d | s_gap %.4f%%@Q%d | pi_au %.4f%%/q@Q%d', ...
            mult, new_alpha, bk_full2, n_exp2, nfwd2, maxeig2, eig_band2, ...
            yhat_trough, ytq, lnQ_trough, lqtq, sgap_peak, spq, pi_au_peak, ppq);

        if ~bk_full2
            lines{end+1} = sprintf('    *** BK GATE FAIL at x%d: n_exp=%d nfwd=%d max|eig|=%.6f band=%.6f ***', ...
                mult, n_exp2, nfwd2, maxeig2, eig_band2);
        end

        sweep_tbl{end+1} = sprintf('R%d|%s|x%d|%.4f|BK=%d|%.4f|%d|%.4f|%d|%.4f|%d|%.4f|%d', ...
            rnum, rlbl, mult, new_alpha, bk_full2, ...
            yhat_trough, ytq, lnQ_trough, lqtq, sgap_peak, spq, pi_au_peak, ppq);

        % Restore baseline for next iteration
        set_param_value('alpha_s_uip', alpha_base);
    end

    lines{end+1} = '';
end

% =========================================================================
% SUMMARY TABLE
% =========================================================================
lines{end+1} = '========== SUMMARY TABLE ==========';
lines{end+1} = 'Format: Regime | Label | Mult | alpha | BK | yhat_trough(%@Q) | lnQ_trough(%@Q) | s_gap_peak(%@Q) | pi_au_peak(%/q@Q)';
for k=1:numel(sweep_tbl), lines{end+1} = sweep_tbl{k}; end
lines{end+1} = '';
lines{end+1} = '========== END C17 SWEEP ==========';

txt = strjoin(lines, '\n');
fprintf('\n%s\n', txt);
fid = fopen('c17_uip_sweep_results.txt','w');
fprintf(fid,'%s\n', txt);
fclose(fid);

fprintf('\nc17_uip_sweep DONE. Results in c17_uip_sweep_results.txt\n');

function v = local_getp(pn, pv, s, d)
    ix = find(strcmp(pn, s), 1);
    if isempty(ix), v = d; else, v = pv(ix); end
end
