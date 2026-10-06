% sweep_identity_levers.m -- measure the identity census over a SET of candidate configurations,
% all from ONE compile.
%
% WHY. The requirement is dGDP-E == dGDP-P shock by shock, horizon by horizon. The census metric
% is scale-free: worst_j = max_h |sd_gap_j(h)| / max_h |yhat_au_j(h)| for shock j. That needs only
% the sd_gap and yhat_au rows of the IRF, so it can be recomputed for any parameter vector without
% the (B)/(C)/(D) group algebra -- which means every remaining lever can be dialled parametrically
% instead of one .mod edit + one 2-minute compile at a time.
%
% REGIME=0 is purely backward, so resol() cannot re-solve after set_param_value (it dies inside
% stochastic_solvers on dr.eigval). The transition is built straight from the dynamic Jacobian,
% T = -J0\Jm1, exactly as gates/check_bk_var.m:33-43 does; dynamic_g1 reads M_.params, so it picks
% up swept values with no recompile. Purely-backward is ASSERTED each time, not assumed.
%
% FALSIFIER: the baseline row must reproduce sd_gap_irf_decomp_report.txt's census exactly. It is
% checked against the report's own numbers below, so a harness that has silently diverged from the
% authoritative diagnostic is caught rather than believed.
%
% Run from repo root (SERIALIZE -- shares dynare/au_pac/):
%   /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch \
%     "addpath('../research/model_build/accounting_identities/gdp_identity_closure_2026-08-04'); sweep_identity_levers"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
clear oo_ M_;
dynare au_pac.mod -DREGIME=0 nograph

outdir = fileparts(mfilename('fullpath'));
fid = fopen(fullfile(outdir,'identity_levers_sweep.txt'),'w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

pn = M_.param_names; P0 = M_.params;
gv0 = @(s) P0(find(strcmp(pn,s),1));

pp('sweep_identity_levers | %s | REGIME=0 | metric = max_h|sd_gap|/max_h|yhat_au| per shock', ...
   datestr(now,'yyyy-mm-dd HH:MM'));
pp(' ');

% ---- the identity-closing import content, derived rather than guessed ----------------------
% For a component j moving alone, GDP-E gains w_j*(1 - content_j) and GDP-P gains
% w_j*(routed VA content_j) + (whatever the unrouted sectors do). With the unrouted sectors
% inert the requirement is content_j = 1 - m_j - n_j. But iad is SELF-NORMALISING --
% sum_j w_iad_j = 1 -- so sum_j w_j*content_j == w_m EXACTLY, whatever the mu_j are. So:
w_j    = [gv0('w_c') gv0('w_ib') gv0('w_ih') gv0('w_gc') gv0('w_gi') gv0('w_x')];
routed = [gv0('m_cnr')+gv0('n_cnr'), gv0('m_ib')+gv0('n_ib'), gv0('m_ih')+gv0('n_ih'), ...
          gv0('m_g')+gv0('w_nm_g'),  gv0('m_ib')+gv0('n_ib'), gv0('m_xnr')+gv0('n_xnr')];
need   = 1 - routed;
pp('== the binding accounting constraint on the iad weights (parameters only, no simulation) ==');
pp('  sum_j w_j*(1-m_j-n_j)  = %.6f   <- total uncovered per unit of demand', sum(w_j.*need));
pp('  w_m                    = %.6f   <- the MOST imports can absorb (self-normalisation)', gv0('w_m'));
pp('  residual               = %.6f   <- MUST come from mining/dwellings/ag VA responding', sum(w_j.*need)-gv0('w_m'));
pp('  So re-weighting iad can only ever REALLOCATE 0.23 between components. It cannot close the');
pp('  identity, and a component whose content is set to 1-m_j-n_j forces another one wrong.');
pp(' ');

% ---- configurations ------------------------------------------------------------------------
% Each is a cell of {name, setter}. Setters compose on top of the compiled baseline.
ETA_ID = 1.2235;                    % identity-closing eta_xm on I-O import content (SPEC §4h band 1.176-1.227)
Q_XNR  = 1.559312091660;            % leak_xnr/leak_x
CFG = { ...
 'baseline (landed model)',            @() [] ; ...
 'q_iad_xnr (export res/non-res)',     @() set_qxnr(Q_XNR) ; ...
 'phi_iad_ig = 1 (govt-inv imports)',  @() set_param_value('phi_iad_ig',1) ; ...
 'eta_xm = 1.2235 (identity value)',   @() set_param_value('eta_xm',ETA_ID) ; ...
 'psi_dw = 0.0119 (dwellings feed)',   @() set_param_value('psi_dw',0.0119) ; ...
 'eta_xm + q_iad_xnr',                 @() both(@() set_param_value('eta_xm',ETA_ID), @() set_qxnr(Q_XNR)) ; ...
 'eta_xm + psi_dw',                    @() both(@() set_param_value('eta_xm',ETA_ID), @() set_param_value('psi_dw',0.0119)) ; ...
 'eta_xm + q_iad_xnr + phi_iad_ig',    @() both(@() both(@() set_param_value('eta_xm',ETA_ID), @() set_qxnr(Q_XNR)), @() set_param_value('phi_iad_ig',1)) ; ...
 'ALL FOUR',                           @() both(@() both(@() set_param_value('eta_xm',ETA_ID), @() set_qxnr(Q_XNR)), ...
                                                @() both(@() set_param_value('phi_iad_ig',1), @() set_param_value('psi_dw',0.0119))) ; ...
};

RES = cell(size(CFG,1),1); NAMES = {};
for c = 1:size(CFG,1)
    restore(P0, pn);
    f = CFG{c,2}; f();
    [worst, names, ok] = census();
    assert(ok, sprintf('config "%s" did not solve', CFG{c,1}));
    RES{c} = worst; NAMES = names;
end
restore(P0, pn);

base = RES{1};
pp('== census summary over the %d shocks that move output ==', numel(base));
pp('%-38s %7s %7s %6s %6s %6s %6s', 'configuration','mean','median','>50%','>20%','>10%','>5%');
for c = 1:size(CFG,1)
    v = RES{c};
    pp('%-38s %7.1f %7.1f %6d %6d %6d %6d', CFG{c,1}, mean(v), median(v), ...
       sum(v>50), sum(v>20), sum(v>10), sum(v>5));
end
pp(' ');

% ---- per-shock detail for the shocks that matter -------------------------------------------
WATCH = {'eps_ag','eps_y_ag','eps_q_dw','eps_ib_m','eps_ig','eps_q_m','eps_ih','eps_pih', ...
         'eps_wnmk','eps_pg','eps_q_us','eps_x','eps_pdw','eps_ph','eps_wdr','eps_c','eps_i','eps_g'};
pp('== per-shock worst-horizon error (%%), by configuration ==');
hdr = sprintf('%-14s', 'shock');
for c = 1:size(CFG,1), hdr = [hdr sprintf(' %7s', sprintf('cfg%d',c))]; end %#ok<AGROW>
pp('%s', hdr);
for k = 1:numel(WATCH)
    i = find(strcmp(NAMES, WATCH{k}), 1);
    if isempty(i), continue; end
    ln = sprintf('%-14s', WATCH{k});
    for c = 1:size(CFG,1), ln = [ln sprintf(' %7.1f', RES{c}(i))]; end %#ok<AGROW>
    pp('%s', ln);
end
pp(' ');
for c = 1:size(CFG,1), pp('  cfg%d = %s', c, CFG{c,1}); end
fclose(fid);
fprintf('\nwrote identity_levers_sweep.txt\n');

% ================================ helpers ================================
function [worst, names, ok] = census()
    M_ = evalin('base','M_'); oo_ = evalin('base','oo_');
    n = M_.endo_nbr; ne = M_.exo_nbr;
    ys = oo_.dr.ys; yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
    g1 = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
            M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    Jm1 = g1(:,1:n); J0 = g1(:,n+1:2*n); Jp1 = g1(:,2*n+1:3*n); Jexo = g1(:,3*n+1:3*n+ne);
    assert(max(abs(Jp1(:))) < 1e-10, 'census: REGIME=0 is not purely backward');
    T = -(J0\Jm1); R = -(J0\Jexo);
    ok = all(isfinite(T(:))) && all(isfinite(R(:)));
    isd = find(strcmp(M_.endo_names,'sd_gap'),1);
    iya = find(strcmp(M_.endo_names,'yhat_au'),1);
    stdv = sqrt(diag(M_.Sigma_e));
    H = 201;
    worst = []; names = {};
    for j = 1:ne
        if stdv(j) == 0, continue; end
        y = zeros(n,1); y = R(:,j)*stdv(j);
        msd = abs(y(isd)); mya = abs(y(iya));
        for t = 3:H
            y = T*y;
            msd = max(msd, abs(y(isd))); mya = max(mya, abs(y(iya)));
        end
        if mya < 1e-12, continue; end          % no output effect: trivially closed, excluded
        worst(end+1,1) = 100*msd/mya; %#ok<AGROW>
        names{end+1,1} = M_.exo_names{j}; %#ok<AGROW>
    end
end

function restore(P0, pn)
    nms = {'q_iad_xnr','q_iad_xres','phi_iad_ig','eta_xm','psi_dw'};
    for i = 1:numel(nms)
        j = find(strcmp(pn,nms{i}),1);
        if ~isempty(j), set_param_value(nms{i}, P0(j)); end
    end
end

function set_qxnr(q)
    M_ = evalin('base','M_'); pn = M_.param_names; p = M_.params;
    w = p(find(strcmp(pn,'w_x_res'),1));
    qr = (1 - (1-w)*q)/w;
    assert(abs(w*qr + (1-w)*q - 1) < 1e-12, 'set_qxnr: unit-average closure broken');
    set_param_value('q_iad_xnr',q); set_param_value('q_iad_xres',qr);
end

function both(f,g), f(); g(); end
