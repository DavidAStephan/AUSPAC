% probe_xsplit_mechanism.m -- WHICH half of the export split moves the beta_uip jumper root?
%
% WHY THIS EXISTS. SPEC.md §4c and the au_pac.mod note both recorded the mechanism as:
%   "the split makes dln_x_res live, and dln_x_res == eta_xm*(dln_Q_m - g_qm), so yhat_nm_dem
%    acquires a NEW read of MINING OUTPUT, which propagates into the UIP jumper."
% That was an INFERENCE from co-occurrence, never tested. It predicts that re-driving the
% correction off mining CAPACITY (ln_QN_m, which carries no q_m_gap) should be much cheaper.
% Measured 2026-08-04: it is not cheaper at all -- max|eig| = 1.089225 either way, identical to
% six decimal places. So the recorded mechanism is FALSE and the real one is untested.
%
% THE COMPETING HYPOTHESIS. The split changes TWO things at once, and only one was looked at:
%   (i) it adds the correction term  w_x*w_x_res*(m_xres-m_xnr)*dln_x_res_cap  -- a new read; and
%  (ii) it raises the coefficient on the EXISTING read of dln_x from m_x = 0.3388 to
%       m_xnr = (m_x - w_x_res*m_xres)/(1-w_x_res) = 0.5255, a +55% loading, because m_xnr is a
%       DERIVED residual and moving m_xres necessarily moves it.
% dln_x is already deeply coupled to the loop (s_gap -> dln_x -> yhat_nm_dem -> pQ/n/ib -> UIP).
%
% THE DISCRIMINATING TEST. Set eta_xm = 0 and b_xres = 0. Then dln_x_res_cap == 0 identically, so
% leg (i) vanishes while leg (ii) is untouched. If the displacement survives, (ii) is the
% mechanism and (i) is irrelevant. This is a clean exclusion, not a decomposition by assumption.
%
% Run from repo root (SERIALIZE -- shared dynare/au_pac/):
%   /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch \
%     "addpath('../research/model_build/accounting_identities/gdp_identity_closure_2026-08-04'); probe_xsplit_mechanism"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=2 nograph

outdir = fileparts(mfilename('fullpath'));
fid = fopen(fullfile(outdir,'xsplit_mechanism_probe.txt'),'w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

pn = M_.param_names; P0 = M_.params;
gv = @(s) P0(find(strcmp(pn,s),1));
m_x = gv('m_x'); n_x = gv('n_x'); w = gv('w_x_res');
ETA0 = gv('eta_xm'); BX0 = gv('b_xres');
LIVE_MXRES = 0.161535840387; LIVE_NXRES = 0.006764889019;

    % NB local functions in a MATLAB script do NOT see the script workspace, so the closure
    % constants are passed in explicitly rather than captured (this cost one run to find).
    function setx(mxres, nxres, m_x, n_x, w)
        set_param_value('m_xres', mxres);
        set_param_value('m_xnr', (m_x - w*mxres)/(1-w));
        set_param_value('n_xres', nxres);
        set_param_value('n_xnr', (n_x - w*nxres)/(1-w));
    end
    function [mx, nexp, nfwd] = eigdiag()
        mx = NaN; nexp = NaN;
        MM = evalin('base','M_'); oo = evalin('base','oo_'); op = evalin('base','options_');
        [dr, info] = resol(0, MM, op, oo.dr, oo.steady_state, oo.exo_steady_state, oo.exo_det_steady_state);
        if info(1) == 0
            oo.dr = dr; assignin('base','oo_',oo);
            ev = dr.eigval; ev = ev(isfinite(ev));
            nexp = sum(abs(ev) > 1 + 1e-6); mx = max(abs(ev));
        end
        nfwd = MM.nsfwrd;
    end

pp('xsplit_mechanism_probe | %s | REGIME=2 | object = oo_.dr.eigval', datestr(now,'yyyy-mm-dd HH:MM'));
pp('m_x = %.9f  ->  m_xnr(live) = %.9f  (+%.1f%% loading on the EXISTING dln_x read)', ...
   m_x, (m_x - w*LIVE_MXRES)/(1-w), 100*(((m_x - w*LIVE_MXRES)/(1-w))/m_x - 1));
pp(' ');
pp('%-52s %-15s %-14s %-7s', 'configuration','max|eig|','disp vs OFF','n_exp');

rows = { ...
 'OFF: m_xres=m_x (disable switch), eta_xm live',      LIVE_MXRES*0+m_x, n_x, ETA0, BX0; ...
 'ON : split live, eta_xm live (the committed form)',  LIVE_MXRES,       LIVE_NXRES, ETA0, BX0; ...
 'ON : split live, eta_xm=0 => correction term DEAD',  LIVE_MXRES,       LIVE_NXRES, 0,    0; ...
 'OFF: m_xres=m_x AND eta_xm=0 (both legs dead)',      m_x,              n_x,        0,    0; ...
};
base = NaN;
for r = 1:size(rows,1)
    setx(rows{r,2}, rows{r,3}, m_x, n_x, w);
    set_param_value('eta_xm', rows{r,4});
    set_param_value('b_xres', rows{r,5});
    [mx, nx, ~] = eigdiag();
    if r == 1, base = mx; end
    pp('%-52s %-15.9f %-14.9f %-7d', rows{r,1}, mx, mx-base, nx);
end

setx(m_x, n_x, m_x, n_x, w); set_param_value('eta_xm', ETA0); set_param_value('b_xres', BX0);
pp(' ');
pp('READING: if rows 2 and 3 agree, the correction TERM contributes nothing and the whole');
pp('displacement is the m_xnr re-loading of the EXISTING dln_x read. If row 3 collapses to');
pp('row 1, the correction term is the mechanism and the recorded story was right after all.');
pp(' ');

% ---- SECOND STAGE: WHY is re-loading dln_x so much dearer than re-loading dln_c? ----
% The consumption VA split raised the dln_c loading by +20% (m_c 0.5279 -> m_cnr 0.6347) for
% +0.0057%, on a leg with more than TWICE the expenditure weight (w_c = 0.55 vs w_x = 0.25).
% The export split raised the dln_x loading by +55% for +0.0532% -- roughly 9x the cost at less
% than half the weight. So the difference is not the size of the leg and not the size of the
% reweight; it is the LOOP the read sits in. dln_x is driven by b3_x*s_gap, and s_gap is the UIP
% jumper's OWN state, so raising the dln_x loading raises the gain of the closed loop
%     s_gap -> dln_x -> yhat_nm_dem -> pQ/n/ib -> i_10y/UIP -> s_gap.
% dln_c has no such direct exchange-rate leg.
% TEST: set b3_x = 0, severing s_gap -> dln_x, and re-measure the split's displacement. If the
% cost largely collapses, the loop is identified. Note b3_x=0 is NOT a candidate model -- it is
% an instrument for attributing the displacement.
b3x0 = gv('b3_x');
pp('== stage 2: is the s_gap -> dln_x leg the carrier? (b3_x = %.6f live) ==', b3x0);
pp('%-52s %-15s %-14s %-7s', 'configuration','max|eig|','disp vs its OFF','n_exp');
for b3 = [b3x0 0]
    set_param_value('b3_x', b3);
    setx(m_x, n_x, m_x, n_x, w);
    [off, ~, ~] = eigdiag();
    setx(LIVE_MXRES, LIVE_NXRES, m_x, n_x, w);
    [on, nx, ~] = eigdiag();
    pp('%-52s %-15.9f %-14.9f %-7d', sprintf('b3_x=%.4f, split OFF', b3), off, 0, nx);
    pp('%-52s %-15.9f %-14.9f %-7d', sprintf('b3_x=%.4f, split ON', b3), on, on-off, nx);
end
set_param_value('b3_x', b3x0);
setx(m_x, n_x, m_x, n_x, w);
fclose(fid);
fprintf('\nwrote xsplit_mechanism_probe.txt\n');
