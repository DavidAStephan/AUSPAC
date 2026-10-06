% probe_yhat_volatility.m -- WHY did unconditional std(yhat_au) move when the export content
% split and the Stage F import-substitution channel landed?
%
% sd_gap_decomp.m's M1 control reported std(yhat_au) 2.4717 -> 3.5424 (+43%) across the two
% changes, alongside the intended std(sd_gap) 1.2100 -> 0.4549. The sd_gap move is the point of
% the programme; the yhat_au move is NOT, and a 43% rise in unconditional output-gap volatility
% is a first-order model property, so it is measured here rather than reported as a side effect.
%
% Method: analytic unconditional variance (discrete Lyapunov on the REGIME=0 transition), then
% the same decomposed shock by shock -- exact, no simulation noise, and it attributes the move.
% Both edges carry exact disable switches, so all four configurations come off ONE compile.
%
% Run from repo root (SERIALIZE -- shares dynare/au_pac/):
%   /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch \
%     "addpath('../research/model_build/accounting_identities/gdp_identity_closure_2026-08-04'); probe_yhat_volatility"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
clear oo_ M_;
dynare au_pac.mod -DREGIME=0 nograph

outdir = fileparts(mfilename('fullpath'));
fid = fopen(fullfile(outdir,'yhat_volatility_probe.txt'),'w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

pn = M_.param_names; P0 = M_.params;
n = M_.endo_nbr; ne = M_.exo_nbr;

pp('probe_yhat_volatility | %s | REGIME=0 (production) | analytic Lyapunov, not simulated', ...
   datestr(now,'yyyy-mm-dd HH:MM'));
pp(' ');

cfg = { 'OFF / OFF  (pre-2026-08-04-PM)',   0, 0; ...
        'export split ON  / msub OFF',      1, 0; ...
        'export split OFF / msub ON',       0, 1; ...
        'export split ON  / msub ON (live)',1, 1 };

TARGETS = {'yhat_au','yhat_E','sd_gap','yhat_nm_dem','dln_m'};
SD  = nan(size(cfg,1), numel(TARGETS));
CON = cell(size(cfg,1),1);
for c = 1:size(cfg,1)
    restore_all(P0, pn);
    set_xsplit(cfg{c,2});
    set_param_value('phi_msub', cfg{c,3});
    [sd, con, exon] = lyapsd(TARGETS);
    SD(c,:) = sd; CON{c} = con;
end
restore_all(P0, pn); set_param_value('phi_msub', 0);

pp('== unconditional std, x100 (pp) ==');
pp('%-36s %s', 'configuration', sprintf('%12s', TARGETS{:}));
for c = 1:size(cfg,1)
    pp('%-36s %s', cfg{c,1}, sprintf('%12.4f', 100*SD(c,:)));
end
pp(' ');
pp('  ratio std(sd_gap)/std(yhat_au):');
for c = 1:size(cfg,1)
    pp('    %-36s %.4f', cfg{c,1}, SD(c,3)/SD(c,1));
end
pp(' ');

% ---- which SHOCKS drive the std(yhat_au) move? ----
iy = 1;   % yhat_au
c0 = CON{1}(:,iy); c1 = CON{4}(:,iy);      % variance contributions, OFF/OFF vs live
[~, ord] = sort(abs(c1-c0), 'descend');
pp('== per-shock contribution to VAR(yhat_au): OFF/OFF vs live (top 15 movers) ==');
pp('%-16s %14s %14s %14s %9s', 'shock','var OFF','var LIVE','delta','%% of tot');
tot0 = sum(c0); tot1 = sum(c1);
for k = ord(1:min(15,numel(ord)))'
    pp('%-16s %14.6e %14.6e %+14.6e %8.1f%%', exon{k}, c0(k), c1(k), c1(k)-c0(k), 100*c1(k)/tot1);
end
pp('%-16s %14.6e %14.6e %+14.6e', 'TOTAL VAR', tot0, tot1, tot1-tot0);
pp('  std: %.4f -> %.4f  (x100 pp)', 100*sqrt(tot0), 100*sqrt(tot1));
fclose(fid);
fprintf('\nwrote yhat_volatility_probe.txt\n');

% ================================ helpers ================================
function [sdv, contrib, exon] = lyapsd(targets)
    % Analytic unconditional std of each target, plus its per-shock variance decomposition.
    % Shocks are mutually uncorrelated (diagonal Sigma_e), so VAR decomposes additively and
    % each shock's contribution is its own Lyapunov solution -- exact, not an approximation.
    % REGIME=0 is PURELY BACKWARD, so resol() cannot be used to re-solve after a
    % set_param_value (it dies inside stochastic_solvers on an empty dr.eigval). The correct
    % object is the linearised backward transition T = -J0\Jm1 built straight from the dynamic
    % Jacobian, exactly as gates/check_bk_var.m:33-43 does -- and dynamic_g1 reads M_.params, so
    % it picks up the swept values with no recompile. Purely-backward is ASSERTED, not assumed.
    M_ = evalin('base','M_'); oo_ = evalin('base','oo_');
    n = M_.endo_nbr; ne = M_.exo_nbr;
    ys = oo_.dr.ys; yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
    g1 = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
            M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    Jm1 = g1(:, 1:n); J0 = g1(:, n+1:2*n); Jp1 = g1(:, 2*n+1:3*n); Jexo = g1(:, 3*n+1:3*n+ne);
    assert(max(abs(Jp1(:))) < 1e-10, 'lyapsd: REGIME=0 is not purely backward');
    T = -(J0 \ Jm1);
    R = -(J0 \ Jexo);
    exon = M_.exo_names(:);
    rows = zeros(1,numel(targets));
    for i = 1:numel(targets), rows(i) = find(strcmp(M_.endo_names,targets{i}),1); end
    % The model carries unit roots (ln_Q_div, cap_rec_E, ...), so a full-state Lyapunov solve
    % does not converge. Every TARGET here is stationary, so accumulate the MA representation
    % on the target rows only and truncate where the increment is numerically dead. Checked
    % against the increment falling below 1e-14 of the running total.
    HMA = 4000;
    contrib = zeros(ne, numel(targets));
    Sig = diag(M_.Sigma_e);
    Cur = R;                                   % impact
    for h = 1:HMA
        blk = Cur(rows,:).^2 .* repmat(Sig(:)', numel(rows), 1);
        contrib = contrib + blk';
        Cur = T*Cur;
        if h > 50 && max(abs(blk(:))) < 1e-18*max(max(contrib(:)),eps), break; end
    end
    sdv = sqrt(sum(contrib,1));
end

function restore_all(P0, pn)
    nms = {'phi_msub','m_xres','m_xnr','n_xres','n_xnr'};
    for i = 1:numel(nms)
        j = find(strcmp(pn,nms{i}),1);
        if ~isempty(j), set_param_value(nms{i}, P0(j)); end
    end
end

function set_xsplit(l)
    M_ = evalin('base','M_'); pn = M_.param_names; p = M_.params;
    g = @(s) p(find(strcmp(pn,s),1));
    m_x = g('m_x'); n_x = g('n_x'); w = g('w_x_res');
    LIVE_MXRES = 0.161535840387; LIVE_NXRES = 0.006764889019;
    mxres = m_x + l*(LIVE_MXRES - m_x);  nxres = n_x + l*(LIVE_NXRES - n_x);
    mxnr  = (m_x - w*mxres)/(1-w);       nxnr  = (n_x - w*nxres)/(1-w);
    set_param_value('m_xres',mxres); set_param_value('m_xnr',mxnr);
    set_param_value('n_xres',nxres); set_param_value('n_xnr',nxnr);
end
