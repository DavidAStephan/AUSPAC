% sweep_iad_export_level.m -- 2-D search over the EXPORT leg of the iad index: its LEVEL
% (mu_iad_x, both twins) and its resource/non-resource COMPOSITION (q_iad_xnr), at the
% identity-closing eta_xm.
%
% WHY A LEVEL SEARCH AT ALL, given the w_iad audit blocks re-basing mu_j to AU I-O.
% It does, for three stated reasons: mu_ih is unobtainable in-repo, the frame is a single 2021-22
% nominal I-O against 1993-2026 chain-volume shares, and there is no tracked artefact. All three
% are about claiming the mu_j ARE the AU I-O contents. This sweep claims nothing of the kind: it
% calibrates ONE leg to close the MODEL'S OWN accounting identity, which is a different object
% with a different justification and is disclosed as a calibration. The audit's auspac rule is
% respected -- mu_iad_x and mu_iad_e_x are scaled by the SAME factor, so no composition shifts
% between the twins.
%
% WHY THE LEVEL IS THE RIGHT SECOND DIAL. q_iad_xnr is average-preserving by construction
% (w_x_res*q_xres + (1-w_x_res)*q_xnr == 1), so it can only REALLOCATE the export leg's import
% weight between resource and non-resource. Working out what each leg needs for the identity to
% close with the unrouted sectors inert:
%   resource     : imports absorb leak_xres = 0.0798            -> q_xres ~ 0.280
%   non-resource : imports absorb leak_xnr + the unrouted mining/dwellings/ag content of a
%                  non-resource dollar (0.0550+0.0188+0.0730) = 0.2651+0.1468 = 0.4119
%                                                                -> q_xnr  ~ 1.445
% but w_x_res*0.280 + (1-w_x_res)*1.445 = 0.847, NOT 1. The required pair VIOLATES the
% average-preserving constraint by a factor 1/0.847, which says the export leg's TOTAL weight is
% ~18% too high for the identity given current routing. That is a level statement, and no setting
% of q_iad_xnr alone can deliver it -- which is exactly why q_iad_xnr on its own fixed eps_q_m and
% broke eps_pg / eps_wnmk.
%
% ⚠ HARNESS DEFECT FIXED HERE, and it invalidated a row of sweep_identity_levers.m.
% N_iad_ne / N_iad_e / w_iad_ne_* / w_iad_e_* / s_iad_ne_ibm are DERIVED parameters computed in
% the .mod parameter block. set_param_value on an upstream mu (or on phi_iad_ig) does NOT
% re-derive them, so that sweep's "phi_iad_ig = 1" row measured a model in which the leg had been
% switched on in the EQUATION but every weight still had its old value -- i.e. nothing. It is
% reported as INVALID there rather than as "no effect". This script re-derives the whole weight
% vector from the mu's exactly as the .mod does, and ASSERTS the reproduction against the compiled
% values at the baseline, so a divergence between this arithmetic and the .mod's is caught.
%
% Run from repo root (SERIALIZE -- shares dynare/au_pac/):
%   /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch \
%     "addpath('../research/model_build/accounting_identities/gdp_identity_closure_2026-08-04'); sweep_iad_export_level"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
clear oo_ M_;
dynare au_pac.mod -DREGIME=0 nograph

outdir = fileparts(mfilename('fullpath'));
fid = fopen(fullfile(outdir,'iad_export_level_sweep.txt'),'w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

pn = M_.param_names; P0 = M_.params;
pp('sweep_iad_export_level | %s | REGIME=0 | metric = max_h|sd_gap|/max_h|yhat_au| per shock', ...
   datestr(now,'yyyy-mm-dd HH:MM'));
pp(' ');

% ---- self-check: re-derive the compiled weights and assert we reproduce them ----
setiad(1.0, 0);                       % scale 1, phi_iad_ig at its compiled value 0
chk = {'N_iad_ne','w_iad_ne_c','w_iad_ne_ib','w_iad_ne_ih','w_iad_ne_g','w_iad_ne_x','s_iad_ne_ibm', ...
       'N_iad_e','w_iad_e_c','w_iad_e_ib','w_iad_e_ih','w_iad_e_g','w_iad_e_x'};
mx = 0;
for i = 1:numel(chk)
    j = find(strcmp(pn,chk{i}),1);
    mx = max(mx, abs(M_.params(j) - P0(j)));
end
pp('SELF-CHECK: re-derived iad weight vector vs compiled, max|diff| = %.3e  [< 1e-12 required]', mx);
assert(mx < 1e-12, 'setiad() does not reproduce the .mod arithmetic');
pp(' ');

ETA_ID = 1.2235;
SCALES = [1.00 0.95 0.90 0.85 0.80 0.75 0.70];
QXNR   = [1.00 1.20 1.40 1.5593 1.70];

% baseline (everything at compiled values) for reference
restore(P0,pn); [b,names] = census();
pp('baseline (landed model): mean %.1f  median %.1f  >50%% %d  >20%% %d  >10%% %d', ...
   mean(b), median(b), sum(b>50), sum(b>20), sum(b>10));
pp(' ');

pp('== grid at eta_xm = %.4f : mean census error (%%) ==', ETA_ID);
hdr = sprintf('%-14s','mu_iad_x x'); for q = QXNR, hdr=[hdr sprintf('  q=%6.3f',q)]; end %#ok<AGROW>
pp('%s', hdr);
MEAN = nan(numel(SCALES),numel(QXNR)); MED = MEAN; N50 = MEAN; N20 = MEAN; N10 = MEAN;
BEST = struct('score',inf);
for a = 1:numel(SCALES)
    ln = sprintf('%-14.2f', SCALES(a));
    for k = 1:numel(QXNR)
        restore(P0,pn);
        set_param_value('eta_xm', ETA_ID);
        setiad(SCALES(a), P0(find(strcmp(pn,'phi_iad_ig'),1)));
        setq(QXNR(k));
        v = census();
        MEAN(a,k)=mean(v); MED(a,k)=median(v); N50(a,k)=sum(v>50); N20(a,k)=sum(v>20); N10(a,k)=sum(v>10);
        ln = [ln sprintf('  %8.1f', MEAN(a,k))]; %#ok<AGROW>
        if mean(v) < BEST.score, BEST = struct('score',mean(v),'a',a,'k',k,'v',{v}); end
    end
    pp('%s', ln);
end
pp(' ');
pp('== same grid: number of shocks above 20%% ==');
pp('%s', hdr);
for a = 1:numel(SCALES)
    ln = sprintf('%-14.2f', SCALES(a));
    for k = 1:numel(QXNR), ln = [ln sprintf('  %8d', N20(a,k))]; end %#ok<AGROW>
    pp('%s', ln);
end
pp(' ');
pp('== same grid: number of shocks above 50%% ==');
pp('%s', hdr);
for a = 1:numel(SCALES)
    ln = sprintf('%-14.2f', SCALES(a));
    for k = 1:numel(QXNR), ln = [ln sprintf('  %8d', N50(a,k))]; end %#ok<AGROW>
    pp('%s', ln);
end
pp(' ');

pp('BEST on mean: mu_iad_x x %.2f, q_iad_xnr = %.4f  -> mean %.1f  median %.1f  >50%% %d  >20%% %d  >10%% %d', ...
   SCALES(BEST.a), QXNR(BEST.k), mean(BEST.v), median(BEST.v), sum(BEST.v>50), sum(BEST.v>20), sum(BEST.v>10));
pp(' ');

% ---- per-shock detail at baseline vs best ----
restore(P0,pn); [b,names] = census();
restore(P0,pn); set_param_value('eta_xm',ETA_ID);
setiad(SCALES(BEST.a), P0(find(strcmp(pn,'phi_iad_ig'),1))); setq(QXNR(BEST.k));
v = census();
restore(P0,pn);
pp('== per-shock: baseline -> best (shocks above 10%% in either) ==');
pp('%-16s %9s %9s %9s', 'shock','baseline','best','delta');
[~,ord] = sort(max(b,v),'descend');
for i = ord'
    if max(b(i),v(i)) < 10, continue; end
    pp('%-16s %8.1f%% %8.1f%% %+8.1f', names{i}, b(i), v(i), v(i)-b(i));
end
fclose(fid);
fprintf('\nwrote iad_export_level_sweep.txt\n');

% ================================ helpers ================================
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
    nms = {'q_iad_xnr','q_iad_xres','phi_iad_ig','eta_xm','psi_dw','mu_iad_x','mu_iad_e_x', ...
           'N_iad_ne','w_iad_ne_c','w_iad_ne_ib','w_iad_ne_ih','w_iad_ne_g','w_iad_ne_x', ...
           'w_iad_ne_ig','s_iad_ne_ibm','N_iad_e','w_iad_e_c','w_iad_e_ib','w_iad_e_ih', ...
           'w_iad_e_g','w_iad_e_x','w_iad_e_ig'};
    for i = 1:numel(nms)
        j = find(strcmp(pn,nms{i}),1);
        if ~isempty(j), set_param_value(nms{i}, P0(j)); end
    end
end

function setiad(scale, phi_ig)
    % Re-derive the ENTIRE iad weight vector from the mu's, transcribed from au_pac.mod:2275-2313.
    % Both twins' export contents are scaled by the SAME factor (the w_iad audit's auspac rule).
    M_ = evalin('base','M_'); pn = M_.param_names; p = M_.params;
    g = @(s) p(find(strcmp(pn,s),1));
    w_c=g('w_c'); w_ib=g('w_ib'); w_ih=g('w_ih'); w_gc=g('w_gc'); w_gi=g('w_gi'); w_x=g('w_x');
    w_ib_m=g('w_ib_m'); om=g('omega_m_imp');
    mu_c=g('mu_iad_c'); mu_ib=g('mu_iad_ib'); mu_ih=g('mu_iad_ih'); mu_g=g('mu_iad_g');
    mu_x = 0.337*scale;                                   % compiled literal x scale
    e_c=g('mu_iad_e_c'); e_ib=g('mu_iad_e_ib'); e_ih=g('mu_iad_e_ih'); e_g=g('mu_iad_e_g');
    e_x = 0.014*scale;                                    % compiled literal x the SAME scale
    Nne = mu_c*w_c + mu_ib*w_ib*(1-w_ib_m) + om*w_ib*w_ib_m + mu_ih*w_ih + mu_g*w_gc + mu_x*w_x + phi_ig*mu_ib*w_gi;
    Ne  = e_c*w_c + e_ib*w_ib*(1-w_ib_m) + e_ih*w_ih + e_g*w_gc + e_x*w_x + phi_ig*e_ib*w_gi;
    set_param_value('mu_iad_x',mu_x);       set_param_value('mu_iad_e_x',e_x);
    set_param_value('phi_iad_ig',phi_ig);
    set_param_value('N_iad_ne',Nne);        set_param_value('N_iad_e',Ne);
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
    assert(abs(w*qr + (1-w)*q - 1) < 1e-12, 'setq: unit-average closure broken');
    set_param_value('q_iad_xnr',q); set_param_value('q_iad_xres',qr);
end
