% probe_combined_displacement.m -- TASK 1 + TASK 2 joint root displacement.
%
% NEXT_SESSION_PROMPT.md: "Tasks 1 and 2 are NOT additive to assume: measure the combined
% displacement. reader_rootdisp_sweep.m Part 3 found cross-terms of ~3% for other pairs, but that
% was measured at the pre-Stage-E model and with these two both live it should be re-measured,
% not extrapolated."
%
% Both edges carry disable switches that reproduce the prior model bit-identically, so this is a
% PARAMETRIC sweep on ONE compile (the sweep_reader_rootdisp.m method): the edges are present in
% the compiled Jacobian at every point and one scalar dial takes each coefficient 0 -> 1.
%
% Object = oo_.dr.eigval, byte-for-byte what gates/check_bk.m:42-48 gates on. REGIME=2 (HYBRID),
% the only regime where either edge moved anything.
%
% Run from repo root (SERIALIZE -- shares dynare/au_pac/ with every gate):
%   /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch \
%     "addpath('../research/model_build/accounting_identities/gdp_identity_closure_2026-08-04'); probe_combined_displacement"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=2 nograph

outdir = fileparts(mfilename('fullpath'));
fid = fopen(fullfile(outdir,'combined_displacement_probe.txt'),'w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

pn = M_.param_names; P0 = M_.params;

pp('probe_combined_displacement | %s | REGIME=2 (HYBRID) | object = oo_.dr.eigval', ...
   datestr(now,'yyyy-mm-dd HH:MM'));
pp('EIG_PIN.R2 in force at run time = 1.088646 (gates/check_bk.m)');
pp(' ');
pp('%-34s %-15s %-14s %-11s %-7s %s', 'configuration','max|eig|','disp vs OFF','%% of level','n_exp','nsfwrd');

cfg = { 'OFF / OFF  (committed model)',        0, 0; ...
        'export split ON  / msub OFF',         1, 0; ...
        'export split OFF / msub ON',          0, 1; ...
        'export split ON  / msub ON  (TARGET)',1, 1 };

res = nan(size(cfg,1),1);
for c = 1:size(cfg,1)
    restore_all(P0, pn);
    set_xsplit(cfg{c,2});
    set_param_value('phi_msub', cfg{c,3});
    [mx,nx,nf,okk] = eigdiag();
    res(c) = mx;
    d = mx - res(1);
    pp('%-34s %-15.9f %-14.9f %-11.4f %-7s %d%s', cfg{c,1}, mx, d, 100*d/max(mx,eps), ...
       tern(isnan(nx),'NaN',sprintf('%d',nx)), nf, tern(okk,'',' [UNSOLVED]'));
end
restore_all(P0, pn); set_param_value('phi_msub', 0);

dx  = res(2)-res(1);
dm  = res(3)-res(1);
dxm = res(4)-res(1);
pp(' ');
pp('== additivity ==');
pp('  export split alone     %+0.9f  (%+.4f%% of level)', dx,  100*dx /res(1));
pp('  import subst alone     %+0.9f  (%+.4f%% of level)', dm,  100*dm /res(1));
pp('  sum of parts           %+0.9f  (%+.4f%% of level)', dx+dm, 100*(dx+dm)/res(1));
pp('  MEASURED combined      %+0.9f  (%+.4f%% of level)', dxm, 100*dxm/res(1));
pp('  cross-term             %+0.9f  = %+.2f%% of the sum', dxm-(dx+dm), 100*(dxm-(dx+dm))/max(abs(dx+dm),eps));
pp(' ');
pp('NEW PIN CANDIDATE for EIG_PIN.R2 (both edges live): %.9f  -> paste as %.6f', res(4), res(4));
pp('  (check_bk.m prints 9 dp; the pin literal is quoted to 6 dp and EIG_DRIFT_TOL=1e-5 relative');
pp('   is ~1.1e-5 absolute at this level, so 6 dp is inside tolerance by design.)');
fclose(fid);
fprintf('\nwrote combined_displacement_probe.txt\n');

% ================================ helpers ================================
function [mx, nexp, nfwd, okk] = eigdiag()
    mx = NaN; nexp = NaN; nfwd = NaN; okk = false;
    M_ = evalin('base','M_'); oo_ = evalin('base','oo_'); options_ = evalin('base','options_');
    try
        [dr, info] = resol(0, M_, options_, oo_.dr, oo_.steady_state, oo_.exo_steady_state, oo_.exo_det_steady_state);
        if info(1) == 0
            okk = true;
            oo_.dr = dr; assignin('base','oo_',oo_);
            ev = dr.eigval; ev = ev(isfinite(ev));
            nexp = sum(abs(ev) > 1 + 1e-6);
            mx   = max(abs(ev));
        end
    catch
    end
    if isfield(M_,'nsfwrd'), nfwd = M_.nsfwrd; end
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
    assert(abs(w*mxres + (1-w)*mxnr - m_x) < 1e-12, 'set_xsplit: m_x closure broken');
    assert(abs(w*nxres + (1-w)*nxnr - n_x) < 1e-12, 'set_xsplit: n_x closure broken');
    set_param_value('m_xres',mxres); set_param_value('m_xnr',mxnr);
    set_param_value('n_xres',nxres); set_param_value('n_xnr',nxnr);
end

function s = tern(c,a,b), if c, s = a; else, s = b; end, end
