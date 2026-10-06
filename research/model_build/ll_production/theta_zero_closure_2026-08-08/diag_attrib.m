% diag_attrib.m -- theta=0 closure, PASS 6 (2026-08-08): WHICH device eats the ray margin?
% One HYBRID compile; each closure device toggled SOLO (others at committed/off), thetas=0
% throughout; the m_xres determinacy ray probed at lambda={64,256,512} per point.
% Run: matlab -sd dynare -batch "addpath('../research/model_build/ll_production/theta_zero_closure_2026-08-08'); diag_attrib"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
outdir = fileparts(mfilename('fullpath'));
clear oo_ M_;
dynare au_pac.mod -DREGIME=2 nograph
n = M_.endo_nbr;
if ~isfield(options_,'qz_criterium') || isempty(options_.qz_criterium), options_.qz_criterium = 1.000001; end
P = @(nm) M_.params(strcmp(M_.param_names,nm));
m_x=P('m_x'); n_x=P('n_x'); w_x_res=P('w_x_res'); w_x_ag_val=P('w_x_ag_val'); chi_xag=P('chi_xag');
m_xres_live=P('m_xres'); n_xres_live=P('n_xres'); m_xag_p=P('m_xag'); n_xag_p=P('n_xag');

% committed-value slots for the devices (as of this candidate tree they are ON; define OFF values)
OFF = struct('kappa_xq',0.1125,'chi_wdrcap',0,'rho_wdrcap',0.90,'theta_rer_com',0.107, ...
             'chi_i10y_u',0,'chi_i10y_pv',0,'chi_m_cyc',0);
ONv = struct('kappa_xq',0.24,'chi_wdrcap',1,'rho_wdrcap',0.90,'theta_rer_com',0.214, ...
             'chi_i10y_u',0.35,'chi_i10y_pv',1.00,'chi_m_cyc',0.50);
CASES = { ...
  'none (bare theta=0)', {}; ...
  'kappa_xq+wdrcap',     {'kappa_xq','chi_wdrcap'}; ...
  'theta_rer_com',       {'theta_rer_com'}; ...
  'chi_m_cyc',           {'chi_m_cyc'}; ...
  'chi_i10y_u',          {'chi_i10y_u'}; ...
  'chi_i10y_pv',         {'chi_i10y_pv'}; ...
  'ALL (candidate)',     {'kappa_xq','chi_wdrcap','theta_rer_com','chi_m_cyc','chi_i10y_u','chi_i10y_pv'}};
lam = [64 256 512];
L = {}; L{end+1} = '===== RAY-MARGIN ATTRIBUTION (HYBRID, theta=0, devices solo) =====';
fn = fieldnames(OFF);
for c = 1:size(CASES,1)
    set_param_value('theta_dem',0); set_param_value('theta_dem_nmk',0);
    for f = 1:numel(fn), set_param_value(fn{f}, OFF.(fn{f})); end
    on = CASES{c,2};
    for f = 1:numel(on), set_param_value(on{f}, ONv.(on{f})); end
    out = sprintf('%-20s :', CASES{c,1});
    for a = 1:numel(lam)
        mxr = m_x + lam(a)*(m_xres_live - m_x);
        nxr = n_x + lam(a)*(n_xres_live - n_x);
        set_param_value('m_xres', mxr); set_param_value('n_xres', nxr);
        set_param_value('m_xnr', (m_x - w_x_res*mxr)/(1 - w_x_res));
        set_param_value('n_xnr', (n_x - w_x_res*nxr)/(1 - w_x_res));
        set_param_value('m_xoth', (m_x - w_x_res*mxr - chi_xag*w_x_ag_val*m_xag_p)/(1 - w_x_res - chi_xag*w_x_ag_val));
        set_param_value('n_xoth', (n_x - w_x_res*nxr - chi_xag*w_x_ag_val*n_xag_p)/(1 - w_x_res - chi_xag*w_x_ag_val));
        [dr2,info2] = resol(0, M_, options_, oo_.dr, oo_.steady_state, oo_.exo_steady_state, oo_.exo_det_steady_state);
        if info2(1)~=0
            out = [out sprintf('  lam%-3d **FAIL(info=%d)**', lam(a), info2(1))];
        else
            ev2 = dr2.eigval; ev2 = ev2(isfinite(ev2));
            nexp2 = sum(abs(ev2) > 1+1e-6);
            out = [out sprintf('  lam%-3d %s(%.4f)', lam(a), tern(nexp2==M_.nsfwrd,'holds','**INDET**'), max(abs(ev2)))];
        end
    end
    % restore ray params
    set_param_value('m_xres', m_xres_live); set_param_value('n_xres', n_xres_live);
    set_param_value('m_xnr', (m_x - w_x_res*m_xres_live)/(1 - w_x_res));
    set_param_value('n_xnr', (n_x - w_x_res*n_xres_live)/(1 - w_x_res));
    set_param_value('m_xoth', (m_x - w_x_res*m_xres_live - chi_xag*w_x_ag_val*m_xag_p)/(1 - w_x_res - chi_xag*w_x_ag_val));
    set_param_value('n_xoth', (n_x - w_x_res*n_xres_live - chi_xag*w_x_ag_val*n_xag_p)/(1 - w_x_res - chi_xag*w_x_ag_val));
    L{end+1} = out; %#ok<AGROW>
end
outfile = fullfile(outdir,'DIAG_ATTRIB.txt');
fprintf('%s\n', strjoin(L,'\n'));
fid = fopen(outfile,'w'); fprintf(fid,'%s\n', strjoin(L,'\n')); fclose(fid);
fprintf('diag_attrib: done\n');
function s = tern(c,a,b), if c, s = a; else, s = b; end, end
