% probe_price_cluster.m -- find the COMMON CAUSE of the price/wage identity cluster.
%
% THE OBSERVATION (sd_gap_irf_decomp detail blocks, 2026-08-04, post Stages J+K). The four worst
% remaining non-agriculture shocks are all PRICE or WAGE shocks, and all four put their |sd_gap| peak
% at h=2..4 while their output response peaks at h=1..3:
%     eps_wnmk 48.1%  (over@pk +37.9%)   eps_pg 44.6%  (over@pk -0.5%, i.e. CLOSED at its own peak)
%     eps_w    23.6%  (over@pk -20.9%)   eps_pQ_nm 18.5% (over@pk -18.5%)
% eps_pg closing at its peak and failing at h=3 is a PHASE defect, not a level one -- GDP-E and
% GDP-P agree on how far, and disagree on when. That is a different failure from eps_ib_m's, which
% was a per-dollar content error visible at impact.
%
% THE HYPOTHESIS TO KILL. Imports respond to more than demand:
%     ln_m_ne_eq = beta_m_ne*ln_d_iad_ne + gamma_m_ne*RER + gamma_m_pne*(relative import price)
%     dln_m_ne   = b0_m_ne*m_ne_gap(-1) + b1_m_ne*dln_m_ne(-1) + iad + eps_m_ne
% Only the `iad` term has a VA-side mirror by construction. The EC term carries the PRICE legs, and
% Stage F (phi_msub) is what routes them -- it displaces domestic market VA one-for-one with
% (dln_m_ne - beta_m_ne*iad). A price shock is precisely the case where that term dominates, so if
% Stage F's one-for-one displacement is wrong in size or in TIMING, price shocks are where it shows.
% Stage F is already the confirmed cause of the eps_pdw regression (26.6 -> 18.1 with phi_msub=0).
%
% Every candidate is dialled parametrically off ONE compile. REGIME=0 is purely backward, so the
% transition is built from the dynamic Jacobian (T = -J0\Jm1) as gates/check_bk_var.m does; purely
% backward is ASSERTED each time.
%
% Run from repo root (SERIALIZE -- shares dynare/au_pac/):
%   /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch \
%     "addpath('../research/model_build/accounting_identities/gdp_identity_closure_2026-08-04'); probe_price_cluster"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
clear oo_ M_;
dynare au_pac.mod -DREGIME=0 nograph

outdir = fileparts(mfilename('fullpath'));
fid = fopen(fullfile(outdir,'price_cluster_probe2.txt'),'w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));
pn = M_.param_names; P0 = M_.params;
[~, so] = system('shasum -a 1 au_pac.mod');
pp('probe_price_cluster | %s | REGIME=0 | au_pac.mod sha1=%s', datestr(now,'yyyy-mm-dd HH:MM'), strtok(so));
pp(' ');

% Each row: {label, cell of {param,value} pairs}
CFG = { ...
 'baseline (landed J+K)',              {} ; ...
 'phi_msub = 0.25',                    {{'phi_msub',0.25}} ; ...
 'phi_msub = 0.50',                    {{'phi_msub',0.50}} ; ...
 'phi_msub = 0.60',                    {{'phi_msub',0.60}} ; ...
 'phi_msub = 0.70',                    {{'phi_msub',0.70}} ; ...
 'phi_msub = 0.75',                    {{'phi_msub',0.75}} ; ...
 'phi_msub = 0.85',                    {{'phi_msub',0.85}} ; ...
 'phi_msub = 0   (Stage F OFF)',       {{'phi_msub',0}} ; ...
 'gamma_m_ne = gamma_m_e = 0',         {{'gamma_m_ne',0},{'gamma_m_e',0}} ; ...
 'gamma_m_pne = gamma_m_pe = 0',       {{'gamma_m_pne',0},{'gamma_m_pe',0}} ; ...
 'ALL import PRICE legs = 0',          {{'gamma_m_ne',0},{'gamma_m_e',0},{'gamma_m_pne',0},{'gamma_m_pe',0}} ; ...
 'b0_m_ne = b0_m_e = 0 (no import EC)',{{'b0_m_ne',0},{'b0_m_e',0}} ; ...
 'b1_m_ne = b1_m_e = 0 (no import AR)',{{'b1_m_ne',0},{'b1_m_e',0}} ; ...
 'phi_cap_rec = 0 (Stage A OFF)',      {{'phi_cap_rec',0}} ; ...
 'phi_sup_rec = 0 (Stage E OFF)',      {{'phi_sup_rec',0}} ; ...
 'chi_csup = 0   (Stage H OFF)',       {{'chi_csup',0}} ; ...
 'chi_xsup = 0   (Stage G OFF)',       {{'chi_xsup',0}} ; ...
 'chi_xag  = 0   (Stage I OFF)',       {{'chi_xag',0}} ; ...
 'theta_E = 0.30 (faster E->P EC)',    {{'theta_E',0.30}} ; ...
 'theta_E = 0.02 (slower E->P EC)',    {{'theta_E',0.02}} ; ...
};

WATCH = {'eps_wnmk','eps_pg','eps_w','eps_pQ_nm','eps_pdw','eps_ph','eps_pih','eps_pib', ...
         'eps_pcom','eps_ig','eps_ib_m','eps_ih','eps_i','eps_c','eps_g','eps_x'};

RES = cell(size(CFG,1),1); NAMES = {};
for c = 1:size(CFG,1)
    restore(P0,pn);
    S = CFG{c,2};
    for k = 1:numel(S), set_param_value(S{k}{1}, S{k}{2}); end
    [v,nm,ok] = census();
    assert(ok, sprintf('config "%s" did not solve', CFG{c,1}));
    RES{c} = v; NAMES = nm;
end
restore(P0,pn);

pp('== census summary over the %d shocks that move output ==', numel(RES{1}));
pp('%-38s %7s %7s %6s %6s %6s %6s', 'configuration','mean','median','>50%','>20%','>10%','<1%');
for c = 1:size(CFG,1)
    v = RES{c};
    pp('%-38s %7.2f %7.2f %6d %6d %6d %6d', CFG{c,1}, mean(v), median(v), ...
       sum(v>50), sum(v>20), sum(v>10), sum(v<1));
end
pp(' ');
pp('== per-shock worst-horizon error (%%) ==');
hdr = sprintf('%-38s','configuration');
for k=1:numel(WATCH), hdr=[hdr sprintf(' %9s', strrep(WATCH{k},'eps_',''))]; end %#ok<AGROW>
pp('%s', hdr);
for c = 1:size(CFG,1)
    ln = sprintf('%-38s', CFG{c,1});
    for k=1:numel(WATCH)
        i = find(strcmp(NAMES,WATCH{k}),1);
        if isempty(i), ln=[ln sprintf(' %9s','-')]; else, ln=[ln sprintf(' %9.1f', RES{c}(i))]; end %#ok<AGROW>
    end
    pp('%s', ln);
end
fclose(fid);
fprintf('\nwrote price_cluster_probe.txt\n');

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

function restore(P0,pn)
    nms = {'phi_msub','gamma_m_ne','gamma_m_e','gamma_m_pne','gamma_m_pe','b0_m_ne','b0_m_e', ...
           'b1_m_ne','b1_m_e','phi_cap_rec','phi_sup_rec','chi_csup','chi_xsup','chi_xag','theta_E'};
    for i=1:numel(nms)
        j = find(strcmp(pn,nms{i}),1);
        if ~isempty(j), set_param_value(nms{i}, P0(j)); end
    end
end
