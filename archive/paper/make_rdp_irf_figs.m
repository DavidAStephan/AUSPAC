% make_rdp_irf_figs.m  --  RDP F12-F18: one 3x4 IRF panel per shock,
%   40-quarter horizon, production-VAR baseline (REGIME=0).
%   Monetary figure (F12) additionally overlays HYBRID (REGIME=2) and
%   full-MCE (REGIME=1) with dashed/dotted lines, direct labels.
%
% Shocks:
%   F12  eps_i              100bp monetary tightening
%   F13  eps_tp             100bp term-premium shock
%   F14  eps_q_us           1pp foreign demand
%   F15  eps_g              1pp government spending
%   F16  eps_pcom           10% commodity price
%   F17  eps_pQ_nm          1pp cost-push (non-mining VA price)
%   F18  eps_lambdaN_LR     1% TFP (permanent Harrod-neutral)
%
% Panel set (12 per figure):
%   ln_Q, yhat_au, pi_au, dln_c, dln_ib, dln_ih,
%   s_gap, i_10y, piQ, pi_w, u_gap, dln_n
%   (u_gap replaces the duplicate pi_c)
%
% Run:  /Applications/MATLAB_R2026a.app/bin/matlab \
%         -sd /Users/davidstephan/Documents/AUSPAC/archive \
%         -batch "make_rdp_irf_figs"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');

FIG_DIR  = '../documentation/rdp/figures';
LOG_DIR  = '../documentation/rdp/_build_logs';
LOG_FILE = fullfile(LOG_DIR, 'make_rdp_irf_figs.log');
H_DISP = 40;   % display horizon (quarters)

flog = fopen(LOG_FILE, 'w');
fprintf(flog, 'make_rdp_irf_figs.m  started %s\n', datestr(now));
fprintf(flog, 'MATLAB %s   cwd: %s\n', version, pwd);
fprintf('make_rdp_irf_figs.m  started %s\n', datestr(now));

% ------------------------------------------------------------------
% Panel definitions (12 panels, 3x4 grid)
% u_gap replaces pi_c (duplicate CPI inflation proxy)
% ------------------------------------------------------------------
panel_vars  = {'ln_Q',  'yhat_au', 'pi_au', 'dln_c', ...
               'dln_ib','dln_ih',  's_gap', 'i_10y', ...
               'piQ',   'pi_w',    'u_gap', 'dln_n'};
panel_lbl   = {'ln Q (real GDP)',   'Output gap',     'CPI inflation',   '\Delta ln C', ...
               '\Delta ln I_B',     '\Delta ln I_H',  's gap (AUD)',     '10Y yield', ...
               '\pi_Q (VA price)',  '\pi_w (wages)',   'u gap',           '\Delta ln N'};
panel_yunit = {'%',     '%',        '%/q',  '%', ...
               '%',     '%',        '%',    '%/q', ...
               '%/q',   '%/q',      '%',    '%'};

% Shock catalogue:
%  col1 = shock exo name, col2 = file suffix, col3 = title label
%  col4 = policy-relevant target size (doctrine-honest, = regen_all_artifacts convention)
shock_names  = {'eps_i';    'eps_tp';    'eps_q_us';    'eps_g';    'eps_pcom'; 'eps_pQ_nm';    'eps_lambdaN_LR'};
shock_suffix = {'monetary'; 'term_prem'; 'for_demand'; 'govt';     'commodity';'cost_push';    'tfp'};
shock_title  = {'100bp monetary tightening (production VAR)'; ...
                '100bp term premium shock'; ...
                '1pp foreign demand shock'; ...
                '1pp government spending growth'; ...
                '10% commodity price shock'; ...
                '1pp cost-push (non-mining VA price)'; ...
                '1% TFP shock (permanent Harrod-neutral)'};
% targets: eps_i/tp 0.25 (percent-class); eps_q_us/g/lambdaN_LR 0.01 (fraction-class);
%          eps_pcom 10.0 (percent-class); eps_pQ_nm 1.0 (percent-class)
shock_target = [0.25; 0.25; 0.01; 0.01; 10.0; 1.0; 0.01];
N_shocks = length(shock_names);

% RBA colour palette and line styles
col_var = [0.13 0.47 0.71];   % blue  (VAR / production baseline)
col_hyb = [0.85 0.32 0.10];   % orange (HYBRID)
col_mce = [0.47 0.67 0.19];   % green  (full-MCE)
lw = 1.8;

% ------------------------------------------------------------------
% STEP 1: Run REGIME=0 (production VAR) -- used for ALL shocks
% ------------------------------------------------------------------
fprintf(flog, '\n--- REGIME=0 (production VAR) ---\n');
fprintf('\n--- REGIME=0 (production VAR) ---\n');
clear oo_ M_ options_;
eval('dynare au_pac.mod -DREGIME=0 nograph');
if ~exist('oo_','var') || ~isfield(oo_,'irfs')
    error('REGIME=0 dynare run did not produce oo_.irfs');
end
irfs_var = oo_.irfs;
M_var    = M_;
fprintf(flog, 'REGIME=0 done. Endogenous: %d, Exogenous: %d\n', M_var.endo_nbr, M_var.exo_nbr);
fprintf('REGIME=0 done.\n');

% ------------------------------------------------------------------
% STEP 2: Run REGIME=2 (HYBRID) for monetary overlay
% ------------------------------------------------------------------
fprintf(flog, '\n--- REGIME=2 (HYBRID) ---\n');
fprintf('\n--- REGIME=2 (HYBRID) ---\n');
clear oo_ M_ options_;
eval('dynare au_pac.mod -DREGIME=2 nograph');
if ~exist('oo_','var') || ~isfield(oo_,'irfs')
    error('REGIME=2 dynare run did not produce oo_.irfs');
end
irfs_hyb = oo_.irfs;
M_hyb    = M_;
fprintf(flog, 'REGIME=2 done.\n');
fprintf('REGIME=2 done.\n');

% ------------------------------------------------------------------
% STEP 3: Run REGIME=1 (full-MCE) for monetary overlay
% ------------------------------------------------------------------
fprintf(flog, '\n--- REGIME=1 (full-MCE) ---\n');
fprintf('\n--- REGIME=1 (full-MCE) ---\n');
clear oo_ M_ options_;
eval('dynare au_pac.mod -DREGIME=1 nograph');
if ~exist('oo_','var') || ~isfield(oo_,'irfs')
    error('REGIME=1 dynare run did not produce oo_.irfs');
end
irfs_mce = oo_.irfs;
M_mce    = M_;
fprintf(flog, 'REGIME=1 done.\n');
fprintf('REGIME=1 done.\n');

% ------------------------------------------------------------------
% Helper: get shock scale factor
% ------------------------------------------------------------------
function sc = get_scale(M_struct, sname, target)
    idx = find(strcmp(M_struct.exo_names, sname), 1);
    if isempty(idx)
        error('Shock %s not in model', sname);
    end
    sc = target / sqrt(M_struct.Sigma_e(idx,idx));
end

% ------------------------------------------------------------------
% Helper: extract scaled IRF for display (H_DISP quarters)
% isPercent: rate/inflation -> x1; quantity -> x100
% ------------------------------------------------------------------
function y = getx(irfs, vname, shock, sc, H)
    fn = [vname '_' shock];
    if isfield(irfs, fn)
        raw = irfs.(fn);
        n   = min(H, length(raw));
        y   = raw(1:n) * sc;
        % class-aware scaling
        if startsWith(vname, 'pi') || startsWith(vname, 'i_')
            % rate/inflation: already %/q, display x1
        else
            y = y * 100;   % fraction -> %
        end
    else
        y = zeros(1, H);
    end
end

% ------------------------------------------------------------------
% Helper: get full-horizon IRF for pin verification (H_FULL = irf=200)
% ------------------------------------------------------------------
function y = getfull(irfs, vname, shock, sc)
    fn = [vname '_' shock];
    if isfield(irfs, fn)
        raw = irfs.(fn);
        if startsWith(vname, 'pi') || startsWith(vname, 'i_')
            y = raw * sc;
        else
            y = raw * sc * 100;
        end
    else
        y = [];
    end
end

% Helper: read one pinned value (+ quarter) from a section of CURRENT_IRF_PINS.txt.
% Errors loudly if the section or pattern is missing, so a pin-file format change cannot
% silently revert this script to unverified figures.
function [v, q] = pin_read(txt, sechdr, pat)
    i0 = strfind(txt, sechdr);
    assert(~isempty(i0), 'pin_read: section not found: %s', sechdr);
    seg = txt(i0(1):end);
    nxt = regexp(seg(numel(sechdr)+1:end), '\n== ', 'once');
    if ~isempty(nxt), seg = seg(1:numel(sechdr)+nxt); end
    tok = regexp(seg, pat, 'tokens', 'once');
    assert(~isempty(tok), 'pin_read: pattern not found in section %s: %s', sechdr, pat);
    v = str2double(tok{1}); q = str2double(tok{2});
    assert(isfinite(v) && isfinite(q), 'pin_read: non-numeric parse in %s', sechdr);
end

% ------------------------------------------------------------------
% STEP 4: Loop over shocks and produce figures
% ------------------------------------------------------------------
qs = 0:H_DISP-1;

for s = 1:N_shocks
    sname     = shock_names{s};
    sfx       = shock_suffix{s};
    stitle    = shock_title{s};
    target    = shock_target(s);
    is_mon    = strcmp(sname, 'eps_i');

    sc_var = get_scale(M_var, sname, target);

    if is_mon
        sc_hyb = get_scale(M_hyb, sname, target);
        sc_mce = get_scale(M_mce, sname, target);
        fprintf(flog, '\n=== %s  sc_var=%.4f  sc_hyb=%.4f  sc_mce=%.4f ===\n', ...
                sname, sc_var, sc_hyb, sc_mce);
    else
        fprintf(flog, '\n=== %s  sc_var=%.4f ===\n', sname, sc_var);
    end
    fprintf('\n=== Shock: %s ===\n', sname);

    fh = figure('Visible', 'off', 'PaperUnits', 'centimeters', ...
                'PaperSize', [24 18], 'PaperPosition', [0.5 0.5 23 17]);
    set(fh, 'Units', 'centimeters', 'Position', [1 1 24 18]);

    for v = 1:12
        vname  = panel_vars{v};
        vlbl   = panel_lbl{v};
        yunit  = panel_yunit{v};

        ax = subplot(3, 4, v);
        hold(ax, 'on');

        % Baseline (VAR)
        y_var = getx(irfs_var, vname, sname, sc_var, H_DISP);
        hv = plot(ax, qs, y_var, '-', 'Color', col_var, 'LineWidth', lw);

        % Overlay regimes (monetary only)
        if is_mon
            y_hyb = getx(irfs_hyb, vname, sname, sc_hyb, H_DISP);
            y_mce = getx(irfs_mce, vname, sname, sc_mce, H_DISP);
            hh = plot(ax, qs, y_hyb, '--', 'Color', col_hyb, 'LineWidth', lw);
            hm = plot(ax, qs, y_mce, ':',  'Color', col_mce, 'LineWidth', lw + 0.4);

            % Log peak values
            [mn, qi] = min(y_var); [mx, qx] = max(y_var);
            if abs(mn) >= abs(mx)
                fprintf(flog, '  VAR   %-10s  trough %+.4f @Q%d\n', vname, mn, qi);
            else
                fprintf(flog, '  VAR   %-10s  peak   %+.4f @Q%d\n', vname, mx, qx);
            end
            [mn, qi] = min(y_hyb); [mx, qx] = max(y_hyb);
            if abs(mn) >= abs(mx)
                fprintf(flog, '  HYB   %-10s  trough %+.4f @Q%d\n', vname, mn, qi);
            else
                fprintf(flog, '  HYB   %-10s  peak   %+.4f @Q%d\n', vname, mx, qx);
            end
            [mn, qi] = min(y_mce); [mx, qx] = max(y_mce);
            if abs(mn) >= abs(mx)
                fprintf(flog, '  MCE   %-10s  trough %+.4f @Q%d\n', vname, mn, qi);
            else
                fprintf(flog, '  MCE   %-10s  peak   %+.4f @Q%d\n', vname, mx, qx);
            end

            % Direct labels on the ln_Q panel (panel 1) only
            if v == 1
                % Find a good label position (after 60% of horizon)
                pos = round(H_DISP * 0.67);
                text(ax, qs(pos), y_var(pos), ' VAR',    'Color', col_var, ...
                     'FontSize', 7, 'FontWeight', 'bold', 'Interpreter', 'none', ...
                     'VerticalAlignment', 'middle');
                text(ax, qs(pos), y_hyb(pos), ' HYBRID', 'Color', col_hyb, ...
                     'FontSize', 7, 'FontWeight', 'bold', 'Interpreter', 'none', ...
                     'VerticalAlignment', 'middle');
                text(ax, qs(pos), y_mce(pos), ' MCE',    'Color', col_mce, ...
                     'FontSize', 7, 'FontWeight', 'bold', 'Interpreter', 'none', ...
                     'VerticalAlignment', 'middle');
            end
        end

        % Zero line, grid, formatting
        yline(ax, 0, ':', 'Color', [0.4 0.4 0.4], 'LineWidth', 0.8);
        grid(ax, 'on');
        ax.GridAlpha = 0.2;
        ax.XLim = [0 H_DISP-1];
        ax.TickDir = 'out';
        ax.FontSize = 8;
        ax.Box = 'off';

        % Panel title: plain, top-left (RBA RDP §3 style)
        title(ax, vlbl, 'FontSize', 8, 'FontWeight', 'normal');

        % y-unit label (RBA style: top-left of axis, outside)
        ylabel(ax, yunit, 'FontSize', 7);

        % x-label "Quarters" only on bottom row (panels 9-12)
        if v >= 9
            xlabel(ax, 'Quarters', 'FontSize', 8);
        end
    end

    % Super-title (baked into figure for visual reference; caption set in LaTeX)
    sgtitle(stitle, 'FontSize', 9, 'FontWeight', 'bold');

    % Add regime key note for monetary figure
    if is_mon
        annotation(fh, 'textbox', [0 0.005 1 0.025], ...
                   'String', 'Solid = production VAR (REGIME=0)  |  Dashed = HYBRID (REGIME=2)  |  Dotted = full-MCE (REGIME=1)', ...
                   'HorizontalAlignment', 'center', 'FontSize', 7, ...
                   'EdgeColor', 'none', 'Interpreter', 'none');
    end

    % Export vector PDF
    out_pdf = fullfile(FIG_DIR, sprintf('irf_%s.pdf', sfx));
    exportgraphics(fh, out_pdf, 'ContentType', 'vector');
    fprintf(flog, 'Exported: %s\n', out_pdf);
    fprintf('Exported: %s\n', out_pdf);
    close(fh);
end

% ------------------------------------------------------------------
% STEP 5: VERIFICATION -- monetary IRF peaks vs CURRENT_IRF_PINS.txt
% ------------------------------------------------------------------
fprintf(flog, '\n=== VERIFICATION: monetary IRF peaks vs CURRENT_IRF_PINS.txt ===\n');
fprintf('\n=== VERIFICATION: monetary IRF peaks vs CURRENT_IRF_PINS.txt ===\n');

% Authoritative pins: PARSED FROM CURRENT_IRF_PINS.txt at run time (2026-08-18).
% This block previously HARDCODED six pin values and had silently decoupled from the pin
% file across multiple vintages (found reporting p_mce_yhat=-0.3783 against a live pin of
% -0.3223 -- the FOURTH instance of the hardcoded-baseline failure mode CLAUDE.md documents;
% the verification "failed" against its own stale copy while the figures were correct).
pintxt = fileread(fullfile(fileparts(mfilename('fullpath')), '..', 'pins', 'CURRENT_IRF_PINS.txt'));
% VAR (REGIME=0):
[p_var_yhat, p_var_yhat_q] = pin_read(pintxt, '== REGIME=0 (production VAR) ==', 'yhat_au peak ([+-]?[\d.]+)% @Q(\d+)');
[p_var_lnQ,  p_var_lnQ_q ] = pin_read(pintxt, '== REGIME=0 (production VAR) ==', 'ln_Q\s+peak ([+-]?[\d.]+)% @Q(\d+)');
% HYBRID (REGIME=2):
[p_hyb_lnQ,  p_hyb_lnQ_q ] = pin_read(pintxt, '== HYBRID (REGIME=2) monetary ==', 'ln_Q deep trough ([+-]?[\d.]+)% @Q(\d+)');
[p_hyb_yhat, p_hyb_yhat_q] = pin_read(pintxt, '== HYBRID (REGIME=2) monetary ==', 'yhat_au trough ([+-]?[\d.]+)% @Q(\d+)');
% MCE (REGIME=1):
[p_mce_lnQ,  p_mce_lnQ_q ] = pin_read(pintxt, '== full-MCE (REGIME=1) monetary ==', 'ln_Q deep trough ([+-]?[\d.]+)% @Q(\d+)');
[p_mce_yhat, p_mce_yhat_q] = pin_read(pintxt, '== full-MCE (REGIME=1) monetary ==', 'yhat_au trough ([+-]?[\d.]+)% @Q(\d+)');

tol = 0.005;   % 0.005pp tolerance on trough magnitude

sc_v = get_scale(M_var, 'eps_i', 0.25);
sc_h = get_scale(M_hyb, 'eps_i', 0.25);
sc_m = get_scale(M_mce, 'eps_i', 0.25);

% Use full-horizon IRFs (Dynare ran irf=200)
y = getfull(irfs_var, 'yhat_au', 'eps_i', sc_v);
[g_v_yhat, g_v_yhat_q] = min(y);
y = getfull(irfs_var, 'ln_Q',    'eps_i', sc_v);
[g_v_lnQ,  g_v_lnQ_q]  = min(y);

y = getfull(irfs_hyb, 'yhat_au', 'eps_i', sc_h);
[g_h_yhat, g_h_yhat_q] = min(y);
y = getfull(irfs_hyb, 'ln_Q',    'eps_i', sc_h);
[g_h_lnQ,  g_h_lnQ_q]  = min(y);

y = getfull(irfs_mce, 'yhat_au', 'eps_i', sc_m);
[g_m_yhat, g_m_yhat_q] = min(y);
y = getfull(irfs_mce, 'ln_Q',    'eps_i', sc_m);
[g_m_lnQ,  g_m_lnQ_q]  = min(y);

% Print verification table
checks = { ...
    'VAR   yhat_au trough', g_v_yhat, g_v_yhat_q, p_var_yhat, p_var_yhat_q; ...
    'VAR   ln_Q   trough',  g_v_lnQ,  g_v_lnQ_q,  p_var_lnQ,  p_var_lnQ_q;  ...
    'HYBRID ln_Q  trough',  g_h_lnQ,  g_h_lnQ_q,  p_hyb_lnQ,  p_hyb_lnQ_q; ...
    'HYBRID yhat  trough',  g_h_yhat, g_h_yhat_q, p_hyb_yhat, p_hyb_yhat_q; ...
    'MCE   ln_Q   trough',  g_m_lnQ,  g_m_lnQ_q,  p_mce_lnQ,  p_mce_lnQ_q;  ...
    'MCE   yhat   trough',  g_m_yhat, g_m_yhat_q, p_mce_yhat, p_mce_yhat_q;  ...
};

all_pass = true;
for k = 1:size(checks, 1)
    lbl  = checks{k,1};
    got  = checks{k,2};
    got_q = checks{k,3};
    pin  = checks{k,4};
    pin_q = checks{k,5};
    dv   = abs(got - pin);
    if dv <= tol
        st = 'PASS';
    else
        st = 'FAIL';
        all_pass = false;
    end
    line = sprintf('  %-26s  got %+.4f@Q%d  pin %+.4f@Q%d  |diff|=%.4f  [%s]\n', ...
                   lbl, got, got_q, pin, pin_q, dv, st);
    fprintf(flog, '%s', line);
    fprintf('%s', line);
end

if all_pass
    msg = 'ALL CHECKS PASS\n';
else
    msg = 'ONE OR MORE CHECKS FAILED\n';
end
fprintf(flog, '\n%s', msg);
fprintf('\n%s', msg);

fprintf(flog, '\nmake_rdp_irf_figs.m  finished %s\n', datestr(now));
fclose(flog);
fprintf('Log written to %s\n', LOG_FILE);
