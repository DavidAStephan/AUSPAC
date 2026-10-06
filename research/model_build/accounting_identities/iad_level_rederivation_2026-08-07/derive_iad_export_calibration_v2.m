% derive_iad_export_calibration_v2.m -- the ROUTED-VA-AWARE re-derivation of the export-leg
% iad LEVEL, owed since the 2026-08-07 two-basis adoption (register §1.-16; flagged at the
% chi_iad_xag assignment in au_pac.mod).
%
% WHY v1's NUMBERS CANNOT STAND (three independent reasons, each sufficient):
%   1. STALE BASIS. v1 (derive_iad_export_calibration.m, 2026-08-04 16:26) transcribed
%      leak_xnr = 0.265111 / mn_xnr = 0.054957 / dw_xnr = 0.018810 / ag_xnr = 0.072954.
%      The io_bridge BASIS REWRITE (same day, later -- the one that closed the Leontief
%      bridge, §1.-13) moved these to 0.183671 / 0.055508 / 0.019095 / 0.070605. The
%      adopted chi_iad_x = 0.744662 rests on the pre-rewrite rows.
%   2. TWO-WAY, AG-BLIND. v1 derived a two-way (res / non-res) need; Stages I/N + the
%      2026-08-07 chi_iad_xag adoption route FARM exports explicitly, so the correct
%      partition is three-way (res / ag / oth) with the ag leg's need PINNED by the
%      §1.-13 ruling at imp_xag = 0.1416 (imports only, NEVER leak_xag 0.164).
%   3. LEAK-vs-IMP. v1 charged the import block for leak_* = imports + NET PRODUCT TAXES.
%      §1.-13 established leak is not an import content, and the csv's own imp_* rows are
%      labelled "the like-for-like object for the iad calibration of that leg". This
%      derivation uses imp_* and DISCLOSES the tax slice as unabsorbed (printed below);
%      the leak-basis variant is also printed so the basis choice is visible, not buried.
%
% NEEDS (imports must absorb, per $ of each carved export leg), routed-VA-aware:
%   xres : imp_xres + dw_xres + ag_xres        (mining RESPONDS: Stage G export push +
%                                               capacity in ln_x_eq + Stage O/O-CAP doors;
%                                               dwellings/ag content of a res dollar has no door)
%   xag  : imp_xag                              (PINNED BY RULING §1.-13; ag responds via
%                                               Stage N; the mn_xag 0.0096 + tax_xag 0.0227
%                                               slices are DISCLOSED-UNABSORBED, not charged)
%   xoth : imp_xoth + mn_xoth + dw_xoth + ag_xoth  (none of the three satellite sectors
%                                               responds to generic export demand)
%
% Outputs the same evidence tables as v1 (census over all output-moving shocks; per-leg
% implied contents vs identity needs; per-shock deltas) so the two are comparable line by
% line. ⚠ ALSO MEASURES the q_iad_xag PRECISION DEFECT in the adopted .mod: the adopted
% formula divides imp_xag by (mu_iad_x + mu_iad_e_x), but the COMPILED content per export
% dollar is smaller by the N_iad self-normalisation wedge, so the farm leg actually charges
% ~0.131/$, not the ruled 0.1416/$. The fix (landed with this derivation) divides by the
% compiled content C_x = w_m*(w_m_ne*beta_m_ne*w_iad_ne_x + w_m_e*beta_m_e*w_iad_e_x)/w_x,
% which is expressible from parameters already assigned in the .mod.
%
% Run from repo root (SERIALIZE -- never concurrent with any other Dynare job):
%   /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch \
%     "addpath('../research/model_build/accounting_identities/iad_level_rederivation_2026-08-07'); derive_iad_export_calibration_v2"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
clear oo_ M_;
dynare au_pac.mod -DREGIME=0 nograph

outdir = fileparts(mfilename('fullpath'));
fid = fopen(fullfile(outdir,'iad_export_calibration_v2.txt'),'w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

pn = M_.param_names; P0 = M_.params;
g = @(s) P0(find(strcmp(pn,s),1));

% ---- I-O rows, transcribed from data/io_bridge_coefficients.csv (POST-basis-rewrite) ----
imp_xres = 0.076664;  tax_xres = 0.006258;  dw_xres = 0.000000;  ag_xres = 0.001224;  mn_xres = 0.735062;
imp_xag  = 0.141590;  tax_xag  = 0.022667;  mn_xag  = 0.009578;
imp_xoth = 0.171276;  tax_xoth = 0.014167;  mn_xoth = 0.059702;  dw_xoth = 0.020838;  ag_xoth = 0.032375;
leak_xres = 0.082921; leak_xoth = 0.185443;

w_res = g('w_x_res'); w_ag = g('w_x_ag_val'); w_oth = 1 - w_res - w_ag;

need_xres = imp_xres + dw_xres + ag_xres;
need_xag  = imp_xag;                                   % RULED (§1.-13): imports only
need_xoth = imp_xoth + mn_xoth + dw_xoth + ag_xoth;
SUM3      = w_res*need_xres + w_ag*need_xag + w_oth*need_xoth;
% leak-basis variant, printed for the record (NOT adopted):
SUM3_leak = w_res*(leak_xres+dw_xres+ag_xres) + w_ag*need_xag + w_oth*(leak_xoth+mn_xoth+dw_xoth+ag_xoth);

CUR_X = w_m_content_x();
pp('derive_iad_export_calibration_v2 | %s | REGIME=0', datestr(now,'yyyy-mm-dd HH:MM'));
pp(' ');
pp('== the three-way routed-VA-aware derivation (imp basis; taxes disclosed, not charged) ==');
pp('  need per $ RESOURCE export : %.6f  (imp %.4f + dw %.4f + ag %.4f; MINING responds)', need_xres, imp_xres, dw_xres, ag_xres);
pp('  need per $ FARM     export : %.6f  (imp_xag, PINNED BY RULING; mn %.4f + tax %.4f disclosed-unabsorbed)', need_xag, mn_xag, tax_xag);
pp('  need per $ OTHER    export : %.6f  (imp %.4f + mn %.4f + dw %.4f + ag %.4f; none responds)', need_xoth, imp_xoth, mn_xoth, dw_xoth, ag_xoth);
pp('  weights (res/ag/oth)       : %.6f / %.6f / %.6f', w_res, w_ag, w_oth);
pp('  REQUIRED average content   : %.6f    [leak-basis variant would be %.6f -- NOT adopted]', SUM3, SUM3_leak);
pp('  the model currently implies: %.6f    (the v1-adopted level, on the STALE pre-rewrite rows)', CUR_X);
pp('  unabsorbed-by-construction : taxes %.4f (avg) + mn_xag slice %.4f', ...
   w_res*tax_xres + w_ag*tax_xag + w_oth*tax_xoth, w_ag*mn_xag);
pp(' ');

% ---- fixed-point scale: the chi_iad_x that ACTUALLY delivers SUM3 as compiled content ----
lo = 0.2; hi = 1.2;
for it = 1:60
    mid = 0.5*(lo+hi);
    setiad(mid, g('phi_iad_ig'));
    if w_m_content_x() > SUM3, hi = mid; else, lo = mid; end
end
SCALE = 0.5*(lo+hi);
setiad(SCALE, g('phi_iad_ig')); ACHIEVED = w_m_content_x();
restore(P0,pn);

QXRES = need_xres/SUM3;  QXAG = need_xag/SUM3;  QXOTH = need_xoth/SUM3;
QXNR  = (1 - w_res*QXRES)/(1 - w_res);           % the .mod's two-way primitive that lands xres at QXRES
pp('== derived constants ==');
pp('  chi_iad_x (fixed point)    : %.6f   (v1 adopted 0.744662; one-shot ratio %.6f)', SCALE, SUM3/CUR_X*0.744662);
pp('     achieved content        : %.6f  vs target %.6f  [diff %.2e]', ACHIEVED, SUM3, ACHIEVED-SUM3);
pp('     mu_iad_x 0.337*chi      : %.6f', 0.337*SCALE);
pp('  q_iad_xnr (primitive)      : %.6f   => relative intensities res/ag/oth = %.4f / %.4f / %.4f', QXNR, QXRES, QXAG, QXOTH);
pp('     weighted-average check  : %.9f  (must be 1)', w_res*QXRES + w_ag*QXAG + w_oth*QXOTH);
pp(' ');
pp('== the q_iad_xag precision defect in the adopted .mod, measured ==');
mu_tot = g('mu_iad_x') + g('mu_iad_e_x');
pp('  adopted formula divides by mu_iad_x+mu_iad_e_x = %.6f, but compiled content = %.6f', mu_tot, CUR_X);
pp('  => farm leg actually charged %.6f/$, not the ruled 0.141590/$  (%.1f%% under)', ...
   CUR_X * imp_xag/mu_tot, 100*(1 - CUR_X/mu_tot));
pp('  FIX (landed with this derivation): q_iad_xag = imp_xag_io / C_x with', 0);
pp('  C_x = w_m*(w_m_ne*beta_m_ne*w_iad_ne_x + w_m_e*beta_m_e*w_iad_e_x)/w_x  (all assigned params).');
pp(' ');

% ---- census + per-leg contents, three configurations ----
CFG = { 'baseline (adopted 2026-08-07 model)',  NaN,   NaN ; ...
        'v2 derived (scale+q, imp basis)',      SCALE, QXNR ; ...
        'v2 leak-basis variant (comparison)',   NaN,   NaN };
% fill the leak-basis scale by its own fixed point
lo = 0.2; hi = 1.2;
for it = 1:60
    mid = 0.5*(lo+hi);
    setiad(mid, g('phi_iad_ig'));
    if w_m_content_x() > SUM3_leak, hi = mid; else, lo = mid; end
end
SCALE_LEAK = 0.5*(lo+hi); restore(P0,pn);
need_xres_l = leak_xres+dw_xres+ag_xres; need_xoth_l = leak_xoth+mn_xoth+dw_xoth+ag_xoth;
QXRES_L = need_xres_l/SUM3_leak; QXNR_L = (1 - w_res*QXRES_L)/(1 - w_res);
CFG{3,2} = SCALE_LEAK; CFG{3,3} = QXNR_L;

pp('== census over the output-moving shocks (sd_gap worst%% of |yhat_au| peak; lower = closer) ==');
pp('%-42s %7s %7s %6s %6s %6s', 'configuration','mean','median','>50%','>20%','>10%');
for c = 1:size(CFG,1)
    restore(P0,pn);
    if ~isnan(CFG{c,2})
        setiad(CFG{c,2}, g('phi_iad_ig'));
        setq3(CFG{c,3});
    end
    v = census();
    pp('%-42s %7.1f %7.1f %6d %6d %6d', CFG{c,1}, mean(v), median(v), sum(v>50), sum(v>20), sum(v>10));
end
restore(P0,pn);
pp(' ');

% per-shock detail, baseline -> v2
restore(P0,pn); [b,names] = census();
restore(P0,pn); setiad(SCALE, g('phi_iad_ig')); setq3(QXNR);
v = census(); restore(P0,pn);
pp('== per-shock: adopted baseline -> v2 derived (above 8%% in either) ==');
pp('%-16s %9s %9s %9s', 'shock','baseline','v2','delta');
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
fprintf('\nwrote iad_export_calibration_v2.txt\n');

% ================================ helpers ================================
function v = w_m_content_x()
    M_ = evalin('base','M_'); p = M_.params; pn = M_.param_names;
    g = @(s) p(find(strcmp(pn,s),1));
    v = g('w_m')*(g('w_m_ne')*g('beta_m_ne')*g('w_iad_ne_x') + g('w_m_e')*g('beta_m_e')*g('w_iad_e_x'))/g('w_x');
end

function [worst, names] = census()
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
end

function restore(P0, pn)
    nms = {'q_iad_xnr','q_iad_xres','q_iad_xag','q_iad_xoth','phi_iad_ig','mu_iad_x','mu_iad_e_x', ...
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
    w_ib_m=g('w_ib_m'); om=g('om_iad_ibm'); om_e=g('om_iad_e_ibm');
    mu_c=g('mu_iad_c'); mu_ib=g('mu_iad_ib'); mu_ih=g('mu_iad_ih'); mu_g=g('mu_iad_g');
    e_c=g('mu_iad_e_c'); e_ib=g('mu_iad_e_ib'); e_ih=g('mu_iad_e_ih'); e_g=g('mu_iad_e_g');
    mu_x = 0.337*scale;  e_x = 0.014*scale;
    Nne = mu_c*w_c + mu_ib*w_ib*(1-w_ib_m) + om*w_ib*w_ib_m + mu_ih*w_ih + mu_g*w_gc + mu_x*w_x + phi_ig*mu_ib*w_gi;
    Ne  = e_c*w_c + e_ib*w_ib*(1-w_ib_m) + om_e*w_ib*w_ib_m + e_ih*w_ih + e_g*w_gc + e_x*w_x + phi_ig*e_ib*w_gi;
    set_param_value('mu_iad_x',mu_x);  set_param_value('mu_iad_e_x',e_x);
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

function setq3(qxnr)
    % Mirror the .mod's derivation chain exactly: q_iad_xres two-way residual from qxnr;
    % q_iad_xag = imp_xag / COMPILED content (the precision fix); q_iad_xoth three-way blend.
    M_ = evalin('base','M_'); pn = M_.param_names; p = M_.params;
    g = @(s) p(find(strcmp(pn,s),1));
    w = g('w_x_res'); wag = g('w_x_ag_val');
    qres = (1 - (1-w)*qxnr)/w;
    Cx = g('w_m')*(g('w_m_ne')*g('beta_m_ne')*g('w_iad_ne_x') + g('w_m_e')*g('beta_m_e')*g('w_iad_e_x'))/g('w_x');
    qag = 0.141590 / Cx;
    qoth = (1 - w*qres - wag*qag)/(1 - w - wag);
    set_param_value('q_iad_xnr',qxnr); set_param_value('q_iad_xres',qres);
    set_param_value('q_iad_xag',qag);  set_param_value('q_iad_xoth',qoth);
end
