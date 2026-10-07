% derive_iad_export_calibration.m -- DERIVE the export-leg iad calibration from the identity,
% then measure it; and report what it does to EVERY other leg, not just the one being calibrated.
%
% THE DERIVATION (no simulation; parameters and the I-O partition only).
% For final-demand component j moving alone, GDP-E gains w_j*(1 - content_j) where content_j is
% the implied import content per dollar (= w_m*w_iad_j/w_j), and GDP-P gains w_j*routed_j plus
% whatever the UNROUTED sectors (mining, dwellings, agriculture) do. With the unrouted sectors
% inert for that component, the identity needs
%       content_j = 1 - routed_j
% and where a sector DOES respond behaviourally (mining, since Stage G) its content comes off the
% requirement instead. Per export leg:
%   resource     : mining VA now responds via the Stage G push, market+pubserv are routed at
%                  m_xres/n_xres, so imports need absorb only leak_xres          = 0.0798
%   non-resource : market+pubserv routed at m_xnr/n_xnr; mining/dwellings/ag content of a
%                  non-resource dollar is NOT routed, so imports must absorb
%                  leak_xnr + mn_xnr + dw_xnr + ag_xnr                            = 0.4119
% q_iad_xnr is AVERAGE-PRESERVING by construction, so it can only reallocate; the pair the
% identity wants sums to w_x_res*0.280 + (1-w_x_res)*1.445 = 0.847 against a required 1. That
% shortfall IS the level error: the export leg's total import weight is ~1/0.847 too high.
% So the derived calibration is  mu_iad_x scaled by that sum, and q's renormalised by it.
%
% NOT A RE-BASING TO AU I-O. The w_iad audit blocks that on three stated grounds (mu_ih
% unobtainable in-repo, single-year 2021-22 nominal frame vs 1993-2026 chain-volume shares, no
% tracked artefact). None of them is engaged here: this calibrates ONE leg so the model's own
% accounting closes, and is disclosed as a calibration, not as a measurement of AU import content.
% The auspac rule IS respected -- mu_iad_x and mu_iad_e_x scale by the same factor.
%
% Run from repo root (SERIALIZE):
%   /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch \
%     "addpath('../research/model_build/accounting_identities/gdp_identity_closure_2026-08-04'); derive_iad_export_calibration"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
clear oo_ M_;
dynare au_pac.mod -DREGIME=0 nograph

outdir = fileparts(mfilename('fullpath'));
fid = fopen(fullfile(outdir,'iad_export_calibration.txt'),'w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

pn = M_.param_names; P0 = M_.params;
g = @(s) P0(find(strcmp(pn,s),1));

% ---- I-O rows, transcribed from data/io_bridge_coefficients.csv ----
leak_xres = 0.079755;  leak_xnr = 0.265111;
mn_xnr    = 0.054957;  dw_xnr   = 0.018810;  ag_xnr = 0.072954;
w_x_res   = g('w_x_res');

need_xres = leak_xres;                                  % mining VA responds (Stage G)
need_xnr  = leak_xnr + mn_xnr + dw_xnr + ag_xnr;        % those three do NOT respond for xnr
SUM       = w_x_res*need_xres + (1-w_x_res)*need_xnr;   % the export leg's REQUIRED average content
% ⚠ CORRECTED 2026-08-04: a first version set SCALE = SUM directly. That is a units error -- SUM is
% a CONTENT (imports per export dollar), and mu_iad_x's scale factor is the RATIO of the required
% content to the one the model currently implies. Setting SCALE = SUM = 0.2415 reported the leg as
% "314% too high" (visibly absurd) and drove the calibrated export content to 0.0955, a 4x
% undershoot -- which the census then scored at mean 19.9 vs a 16.7 baseline. The q's are ratios of
% the two needs, so the level error cancelled out of them, which is why q reproduced the grid's
% choice while the scale did not. CUR_X is read from the compiled weights, never typed.
CUR_X     = w_m_content_x();                            % w_m*(auspac-weighted w_iad_x)/w_x, compiled
% The one-shot ratio SUM/CUR_X UNDERSHOOTS, because iad is self-normalising: lowering mu_iad_x also
% lowers N, which partly restores the export weight. Solve the fixed point instead -- the scale that
% ACTUALLY delivers the target content. Bisection, and the achieved content is printed so the claim
% is checkable rather than asserted.
SCALE1    = SUM / CUR_X;
lo = 0.2; hi = 1.0;
for it = 1:60
    mid = 0.5*(lo+hi);
    setiad(mid, g('phi_iad_ig'));
    if w_m_content_x() > SUM, hi = mid; else, lo = mid; end
end
SCALE = 0.5*(lo+hi);
setiad(SCALE, g('phi_iad_ig')); ACHIEVED = w_m_content_x();
restore(P0,pn);
QXNR      = need_xnr / SUM;                             % renormalised so the average is exactly 1
QXRES     = need_xres / SUM;

pp('derive_iad_export_calibration | %s | REGIME=0', datestr(now,'yyyy-mm-dd HH:MM'));
pp(' ');
pp('== the derivation ==');
pp('  imports must absorb, per $ of RESOURCE     export : %.6f  (leak_xres; mining VA responds)', need_xres);
pp('  imports must absorb, per $ of NON-RESOURCE export : %.6f  (leak_xnr + mining %.4f + dwellings %.4f + ag %.4f, all unrouted)', ...
   need_xnr, mn_xnr, dw_xnr, ag_xnr);
pp('  w_x_res-weighted REQUIRED average content        : %.6f', SUM);
pp('  the model currently implies                       : %.6f', CUR_X);
pp('  => LEVEL correction on mu_iad_x (both twins)     : x %.6f   (one-shot ratio would be %.6f)', SCALE, SCALE1);
pp('     achieved export content at that scale             : %.6f   vs target %.6f  [diff %.2e]', ACHIEVED, SUM, ACHIEVED-SUM);
pp('     mu_iad_x %.4f -> %.4f. For scale: the AU I-O value the w_iad audit derived is 0.1396', 0.337, 0.337*SCALE);
pp('     (0.1611 with re-exports), so this is a MODEST identity-motivated trim, well short of a');
pp('     re-basing -- which is the point: it makes no claim about AU import content.');
pp('  => q_iad_xnr                                     : %.6f', QXNR);
pp('  => q_iad_xres (derived residual, check)          : %.6f  vs need/SUM %.6f', ...
   (1-(1-w_x_res)*QXNR)/w_x_res, QXRES);
pp(' ');
pp('  For comparison, the grid search in iad_export_level_sweep.txt independently picked');
pp('  q = 1.70 as its best column. The derivation says %.4f. Those agree; the grid''s SCALE', QXNR);
pp('  corner (0.70) does NOT, and is a fit -- the derived %.3f is what is adopted.', SCALE);
pp(' ');

ETA_ID = 1.2235;
CFG = { 'baseline (landed model)',                      1.0,   1.0,   g('eta_xm') ; ...
        'eta_xm only',                                  1.0,   1.0,   ETA_ID ; ...
        'DERIVED calibration (scale+q+eta)',            SCALE, QXNR,  ETA_ID ; ...
        'derived q, NO level correction',               1.0,   QXNR,  ETA_ID ; ...
        'grid corner (0.70, 1.70) for comparison',      0.70,  1.70,  ETA_ID };

pp('== census over the 76 shocks that move output ==');
pp('%-42s %7s %7s %6s %6s %6s', 'configuration','mean','median','>50%','>20%','>10%');
V = cell(size(CFG,1),1);
for c = 1:size(CFG,1)
    restore(P0,pn);
    set_param_value('eta_xm', CFG{c,4});
    setiad(CFG{c,2}, g('phi_iad_ig'));
    setq(CFG{c,3});
    [v, names, contents] = census();
    V{c} = v;
    pp('%-42s %7.1f %7.1f %6d %6d %6d', CFG{c,1}, mean(v), median(v), sum(v>50), sum(v>20), sum(v>10));
end
pp(' ');

% ---- what the calibration does to EVERY leg, not just exports ----
% implied import content per $ of j = w_m*w_iad_j/w_j (both twins combined at their own weights).
% The identity REQUIREMENT for j is 1 - routed_j - (unrouted sector content of j that responds).
restore(P0,pn); [~,~,c_base] = census();
restore(P0,pn); set_param_value('eta_xm',ETA_ID); setiad(SCALE,g('phi_iad_ig')); setq(QXNR);
[~,~,c_cal] = census();
restore(P0,pn);

% identity requirement per component, with the unrouted sectors inert
w_m = g('w_m');
comp   = {'c (non-rent)','ib','ih','gc','gi','x (total)'};
routed = [g('m_cnr')+g('n_cnr'), g('m_ib')+g('n_ib'), g('m_ih')+g('n_ih'), ...
          g('m_g')+g('w_nm_g'),  g('m_ib')+g('n_ib'), g('m_x')+g('n_x')];
pp('== implied import content per $, by component: does the calibration help or hurt each leg? ==');
pp('%-14s %10s %10s %12s %10s %10s', 'component','baseline','calibrated','identity need','err base','err cal');
for i = 1:numel(comp)
    need_i = 1 - routed(i);
    pp('%-14s %10.4f %10.4f %12.4f %10.4f %10.4f', comp{i}, c_base(i), c_cal(i), need_i, ...
       c_base(i)-need_i, c_cal(i)-need_i);
end
pp('  [identity need = 1 - routed VA content, i.e. what imports must absorb if the unrouted');
pp('   sectors do nothing for that component. It is an UPPER bound where a sector does respond.]');
pp('  ⚠ These cannot all be met at once: sum_j w_j*content_j == w_m EXACTLY by self-normalisation,');
pp('  while sum_j w_j*(1-routed_j) is larger. The residual is the unrouted GVA weight, and only');
pp('  mining/dwellings/ag actually responding can close it. Re-weighting iad REALLOCATES the');
pp('  error between components; it cannot remove it.');
pp(' ');

% per-shock detail
restore(P0,pn); [b,names] = census();
restore(P0,pn); set_param_value('eta_xm',ETA_ID); setiad(SCALE,g('phi_iad_ig')); setq(QXNR);
v = census(); restore(P0,pn);
pp('== per-shock: baseline -> derived calibration (above 8%% in either) ==');
pp('%-16s %9s %9s %9s', 'shock','baseline','derived','delta');
[~,ord] = sort(max(b,v),'descend');
for i = ord'
    if max(b(i),v(i)) < 8, continue; end
    pp('%-16s %8.1f%% %8.1f%% %+8.1f', names{i}, b(i), v(i), v(i)-b(i));
end
worse = names(v > b + 0.2);
pp(' ');
pp('shocks made WORSE by more than 0.2pp: %d', numel(worse));
for i = 1:numel(worse)
    k = find(strcmp(names,worse{i}),1);
    pp('   %-16s %.1f%% -> %.1f%%  (%+.1f)', worse{i}, b(k), v(k), v(k)-b(k));
end
fclose(fid);
fprintf('\nwrote iad_export_calibration.txt\n');

% ================================ helpers ================================
function v = w_m_content_x()
    % implied import content per $ of exports at the COMPILED weights: w_m*(auspac-weighted w_iad_x)/w_x
    M_ = evalin('base','M_'); p = M_.params; pn = M_.param_names;
    g = @(s) p(find(strcmp(pn,s),1));
    v = g('w_m')*(g('w_m_ne')*g('beta_m_ne')*g('w_iad_ne_x') + g('w_m_e')*g('beta_m_e')*g('w_iad_e_x'))/g('w_x');
end

function [worst, names, contents] = census()
    M_ = evalin('base','M_'); oo_ = evalin('base','oo_');
    n = M_.endo_nbr; ne = M_.exo_nbr;
    ys = oo_.dr.ys; yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
    g1 = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
            M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    Jm1 = g1(:,1:n); J0 = g1(:,n+1:2*n); Jp1 = g1(:,2*n+1:3*n); Jexo = g1(:,3*n+1:3*n+ne);
    assert(max(abs(Jp1(:))) < 1e-10, 'census: REGIME=0 is not purely backward');
    T = -(J0\Jm1); R = -(J0\Jexo);
    isd = find(strcmp(M_.endo_names,'sd_gap'),1);
    iya = find(strcmp(M_.endo_names,'yhat_au'),1);
    stdv = sqrt(diag(M_.Sigma_e)); H = 201;
    worst = []; names = {};
    for j = 1:ne
        if stdv(j) == 0, continue; end
        y = R(:,j)*stdv(j);
        msd = abs(y(isd)); mya = abs(y(iya));
        for t = 3:H
            y = T*y; msd = max(msd,abs(y(isd))); mya = max(mya,abs(y(iya)));
        end
        if mya < 1e-12, continue; end
        worst(end+1,1) = 100*msd/mya; %#ok<AGROW>
        names{end+1,1} = M_.exo_names{j}; %#ok<AGROW>
    end
    % implied import content per $ of each component: w_m*(w_iad_ne_j*b_ne + w_iad_e_j*b_e)/w_j,
    % where the two twins enter dln_m at w_m_ne/w_m_e with unit demand elasticities.
    p = M_.params; pn = M_.param_names; gg = @(s) p(find(strcmp(pn,s),1));
    wm = gg('w_m'); wne = gg('w_m_ne'); we = gg('w_m_e');
    bne = gg('beta_m_ne'); be = gg('beta_m_e');
    comb = @(ne_,e_) wm*(wne*bne*gg(ne_) + we*be*gg(e_));
    contents = [ comb('w_iad_ne_c','w_iad_e_c')/gg('w_c') * gg('q_iad_cnr'), ...
                 comb('w_iad_ne_ib','w_iad_e_ib')/gg('w_ib'), ...
                 comb('w_iad_ne_ih','w_iad_e_ih')/gg('w_ih'), ...
                 comb('w_iad_ne_g','w_iad_e_g')/gg('w_gc'), ...
                 comb('w_iad_ne_ig','w_iad_e_ig')/gg('w_gi'), ...
                 comb('w_iad_ne_x','w_iad_e_x')/gg('w_x') ];
end

function restore(P0, pn)
    nms = {'q_iad_xnr','q_iad_xres','phi_iad_ig','eta_xm','mu_iad_x','mu_iad_e_x', ...
           'N_iad_ne','w_iad_ne_c','w_iad_ne_ib','w_iad_ne_ih','w_iad_ne_g','w_iad_ne_x', ...
           'w_iad_ne_ig','s_iad_ne_ibm','N_iad_e','w_iad_e_c','w_iad_e_ib','w_iad_e_ih', ...
           'w_iad_e_g','w_iad_e_x','w_iad_e_ig'};
    for i = 1:numel(nms)
        j = find(strcmp(pn,nms{i}),1);
        if ~isempty(j), set_param_value(nms{i}, P0(j)); end
    end
end

function setiad(scale, phi_ig)
    M_ = evalin('base','M_'); pn = M_.param_names; p = M_.params;
    g = @(s) p(find(strcmp(pn,s),1));
    w_c=g('w_c'); w_ib=g('w_ib'); w_ih=g('w_ih'); w_gc=g('w_gc'); w_gi=g('w_gi'); w_x=g('w_x');
    w_ib_m=g('w_ib_m'); om=g('omega_m_imp');
    mu_c=g('mu_iad_c'); mu_ib=g('mu_iad_ib'); mu_ih=g('mu_iad_ih'); mu_g=g('mu_iad_g');
    e_c=g('mu_iad_e_c'); e_ib=g('mu_iad_e_ib'); e_ih=g('mu_iad_e_ih'); e_g=g('mu_iad_e_g');
    mu_x = 0.337*scale;  e_x = 0.014*scale;
    Nne = mu_c*w_c + mu_ib*w_ib*(1-w_ib_m) + om*w_ib*w_ib_m + mu_ih*w_ih + mu_g*w_gc + mu_x*w_x + phi_ig*mu_ib*w_gi;
    Ne  = e_c*w_c + e_ib*w_ib*(1-w_ib_m) + e_ih*w_ih + e_g*w_gc + e_x*w_x + phi_ig*e_ib*w_gi;
    set_param_value('mu_iad_x',mu_x);  set_param_value('mu_iad_e_x',e_x);
    set_param_value('phi_iad_ig',phi_ig);
    set_param_value('N_iad_ne',Nne);   set_param_value('N_iad_e',Ne);
    set_param_value('w_iad_ne_c',  mu_c *w_c /Nne);  set_param_value('w_iad_e_c',  e_c *w_c /Ne);
    set_param_value('w_iad_ne_ib', mu_ib*w_ib/Nne);  set_param_value('w_iad_e_ib', e_ib*w_ib/Ne);
    set_param_value('w_iad_ne_ih', mu_ih*w_ih/Nne);  set_param_value('w_iad_e_ih', e_ih*w_ih/Ne);
    set_param_value('w_iad_ne_g',  mu_g *w_gc/Nne);  set_param_value('w_iad_e_g',  e_g *w_gc/Ne);
    set_param_value('w_iad_ne_x',  mu_x *w_x /Nne);  set_param_value('w_iad_e_x',  e_x *w_x /Ne);
    set_param_value('w_iad_ne_ig', phi_ig*mu_ib*w_gi/Nne);
    set_param_value('w_iad_e_ig',  phi_ig*e_ib *w_gi/Ne);
    set_param_value('s_iad_ne_ibm', om*w_ib/Nne);
end

function setq(q)
    M_ = evalin('base','M_'); pn = M_.param_names; p = M_.params;
    w = p(find(strcmp(pn,'w_x_res'),1));
    qr = (1 - (1-w)*q)/w;
    set_param_value('q_iad_xnr',q); set_param_value('q_iad_xres',qr);
end
