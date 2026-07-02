function plot_regime_chart()
% AU-PAC recreation of FR-BDF (wp736 p.3) 2-panel 'expectations' chart.
% Left: output-gap response; Right: VA-price inflation (annualized). Two AU-PAC
% expectation regimes (VAR-based vs MCE) to a 100bp cash-rate tightening. Reads
% regime_irf_*.csv (from extract_regime_irfs.m). Outputs
% auspac_expectations_chart.{png,pdf}. MATLAB port of plot_regime_chart.py.

    % regime -> (tag, label, color, linestyle, linewidth)
    % VAR vs MCE: the "MCE" line is AU-PAC's fullest model-consistent regime
    % (REGIME=2, MCE-PAC) -- the one that differs most from the VAR.
    REGIMES = {
        'VAR',    'VAR-based', [0.12157 0.46667 0.70588], ':', 2.8;  % #1f77b4 dotted
        'MCEPAC', 'MCE',       [0.17255 0.62745 0.17255], '-', 2.6;  % #2ca02c solid
    };

    nReg = size(REGIMES, 1);
    data = struct();
    for i = 1:nReg
        [q, yh, pq] = load_tag(REGIMES{i,1});
        data(i).q = q; data(i).yh = yh; data(i).pq = pq;
    end
    Q  = data(1).q;   % VAR quarters
    XT = [1 11 21 31 41 51 61 71 81];

    fig = figure('Visible', 'off', 'Units', 'inches', ...
                 'Position', [0 0 13.5 5.2], 'Color', 'w');

    axL = subplot(1, 2, 1);
    axR = subplot(1, 2, 2);

    panel(axL, 'yh', 'VAR', data, REGIMES, Q, XT, ...
          sprintf('Output gap\n(deviation from baseline, in %%)'), ...
          'Output gap (%)');
    panel(axR, 'pq', 'VAR', data, REGIMES, Q, XT, ...
          sprintf('VA price inflation\n(annualized, deviation from baseline, in pp)'), ...
          'VA price inflation (pp, annualized)');

    % shared legend at the bottom, FR-BDF style
    lg = legend(axL, REGIMES(:,2), 'Orientation', 'horizontal', ...
                'Box', 'off', 'FontSize', 12.5);
    lg.Units = 'normalized';
    lg.Position = [0.5 - lg.Position(3)/2, 0.005, lg.Position(3), lg.Position(4)];

    % suptitle
    annotation(fig, 'textbox', [0 0.95 1 0.05], 'String', ...
        'AU-PAC: Monetary policy responses under VAR-based vs model-consistent expectations', ...
        'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
        'FontSize', 15, 'FontWeight', 'bold', 'EdgeColor', 'none');

    annotation(fig, 'textbox', [0 0.905 1 0.04], 'String', ...
        '100 basis-point cash-rate tightening', ...
        'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
        'FontSize', 11, 'Color', [0.333 0.333 0.333], 'EdgeColor', 'none');

    footnote = [ ...
        'VAR-based: all expectations formed from the frozen VAR companion (the production regime). ' ...
        'MCE: AU-PAC''s fullest model-consistent regime (REGIME=2), in which' newline ...
        'the present-value objects and the PAC adjustment itself are model-consistent -- the direct analogue of ' ...
        'FR-BDF''s MCE, and the configuration that differs most from the VAR' newline ...
        '(with only the financial present values forward-looking, MCE is observationally close to the VAR). ' ...
        'AU-PAC analogue of Lemoine et al. (2019, BdF wp736), Fig. p.3.'];
    annotation(fig, 'textbox', [0.012 0.0 0.98 0.04], 'String', footnote, ...
        'HorizontalAlignment', 'left', 'VerticalAlignment', 'bottom', ...
        'FontSize', 8.2, 'Color', [0.333 0.333 0.333], 'EdgeColor', 'none');

    exportgraphics(fig, 'auspac_expectations_chart.png', 'Resolution', 200);
    exportgraphics(fig, 'auspac_expectations_chart.pdf', 'ContentType', 'vector');
    fprintf('WROTE auspac_expectations_chart.png / .pdf\n');
    close(fig);
end

function [q, yh, pq] = load_tag(tag)
    T  = readtable(sprintf('regime_irf_%s.csv', tag));
    q  = T.quarter;
    yh = T.yhat_au_pct;
    pq = T.piQ_ann_pp;
end

function panel(ax, field, ~, data, REGIMES, Q, XT, ttl, ylab)
    hold(ax, 'on');
    nReg = size(REGIMES, 1);
    for i = 1:nReg
        y = data(i).(field);
        plot(ax, Q, y, 'Color', REGIMES{i,3}, 'LineStyle', REGIMES{i,4}, ...
             'LineWidth', REGIMES{i,5}, 'DisplayName', REGIMES{i,2});
    end
    yline(ax, 0, 'Color', 'k', 'LineWidth', 0.8, 'HandleVisibility', 'off');
    title(ax, ttl, 'FontSize', 13, 'FontWeight', 'bold');
    xlabel(ax, 'Quarters', 'FontSize', 11);
    ylabel(ax, ylab, 'FontSize', 11);
    xlim(ax, [1 81]);
    xticks(ax, XT);
    grid(ax, 'on');
    ax.GridColor = [0.863 0.863 0.863];
    ax.GridAlpha = 1;
    ax.LineWidth = 0.8;
    ax.XColor = [0.267 0.267 0.267];
    ax.YColor = [0.267 0.267 0.267];
    ax.Box = 'off';
    ax.Layer = 'bottom';
    hold(ax, 'off');
end
