% measure_det_boundary.m -- register §1.-7 / 2026-08-07: RE-MEASURE the determinacy boundary
% that check_bk.m's "DETERMINACY MARGIN" line divides by, and give it a TRACKED home.
%
% PROVENANCE PROBLEM BEING FIXED (check_bk.m:98-110): the figure 1.1183 (a) lives solely in
% research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/ROOT_DISPLACEMENT_RULING.md, which is UNTRACKED and
% unrecoverable from git; (b) has not been re-measured since 2026-08-04, across which the model
% gained Stages J/K/M/N/O/P/R, A2, nominal P-x-Q and the b1_m_e sign fix; and (c) was never a
% measured BOUNDARY at all -- the 2026-08-04 sweep stopped at lambda=64 with determinacy still
% HOLDING, so 1.1183 is a lower bound on the ceiling, not the ceiling.
%
% METHOD (identical machinery to sweep_reader_rootdisp.m PART 4, re-anchored): compile once at
% REGIME=2, then dial the export content split parametrically and re-solve (resol) at each
% lambda. RE-ANCHORING vs the 2026-08-04 script: the export split has since gone LIVE
% (m_xres = 0.176130 in the committed .mod), so lambda is defined on the ray
%     m_xres(lambda) = m_x + lambda*(m_xres_live - m_x),
% with m_xres_live READ FROM THE COMPILED PARAMS (never retyped): lambda=1 IS the committed
% model, bitwise. The residual contents are recomputed exactly as the .mod derives them --
% the two-way m_xnr/n_xnr AND the Stage-I three-way m_xoth/n_xoth (chi_xag live) -- each
% asserted back against its closure to 1e-12. The grid extends past the old lambda=64 stop
% until determinacy BREAKS (n_exp != nsfwrd) or the solve fails, so the output is an actual
% boundary bracket, not a "held as far as pushed".
%
% OUTPUT: dynare/gates/determinacy_boundary_report.txt  (TRACKED -- gates/*_report.txt are in
% git; that is the point) + a console copy. check_bk.m's DET_BOUNDARY constant should follow
% this report; see the note added there.
%
% Run from repo root (SERIALIZE -- never concurrent with any other Dynare job):
%   /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch \
%     "addpath('../research/model_build/expectations_pac/determinacy_boundary_2026-08-07'); measure_det_boundary"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=2 nograph

% .mod provenance stamp: raw-file sha1 of au_pac.mod (matches the wedge reports' convention;
% NOTE this is a RAW sha1, NOT git hash-object's blob sha1 -- do not compare across tools).
fidm = fopen('au_pac.mod','r'); raw = fread(fidm,inf,'*uint8'); fclose(fidm);
sha = lower(reshape(dec2hex(typecast(java.security.MessageDigest.getInstance('SHA-1').digest(raw),'uint8'))',1,[]));

fid = fopen('gates/determinacy_boundary_report.txt','w');   % WRITE: gates/ prefix (CWD=dynare/)
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

pn = M_.param_names; P0 = M_.params;
gv = @(s) P0(find(strcmp(pn,s),1));

pp('========== DETERMINACY BOUNDARY (REGIME=2 / HYBRID) ==========');
pp('timestamp=%s   au_pac.mod sha1=%s', datestr(now,'yyyy-mm-dd HH:MM:SS'), sha);
pp('object = oo_.dr.eigval (byte-for-byte gates/check_bk.m''s gate object); determinacy = (n_exp == M_.nsfwrd)');
pp('dial   = export content split m_xres/n_xres, ray anchored so lambda=1 == the COMMITTED model');
pp('         (m_xres_live=%.12f n_xres_live=%.12f read from compiled params, never retyped)', gv('m_xres'), gv('n_xres'));
pp('supersedes: the untracked 2026-08-04 figure 1.1183, which was a lambda=64 HOLDS point, not a boundary.');
pp(' ');

[b_max, b_nexp, b_nfwd, b_ok] = eigdiag();
pp('BASELINE (lambda=1, committed): max|eig| = %.9f  n_exp=%d nsfwrd=%d solved=%d', b_max, b_nexp, b_nfwd, b_ok);
assert(b_ok, 'baseline did not solve -- do not trust anything below');
pp(' ');

m_x = gv('m_x'); n_x = gv('n_x'); w = gv('w_x_res');
wag = gv('w_x_ag_val'); chix = gv('chi_xag'); mxag = gv('m_xag'); nxag = gv('n_xag');
MXL = gv('m_xres'); NXL = gv('n_xres');

pp('%-10s %-15s %-11s %-7s %-7s %s', 'lambda','max|eig|','%ofLevel','n_exp','nsfwrd','determinacy');
lastholds = NaN; firstbreak = NaN; mx_at_lasthold = NaN;
for l = [1 2 4 8 16 32 64 96 128 192 256 384 512]
    % the ray, with residuals recomputed exactly as the .mod derives them
    mxres = m_x + l*(MXL - m_x);   nxres = n_x + l*(NXL - n_x);
    mxnr  = (m_x - w*mxres)/(1-w); nxnr  = (n_x - w*nxres)/(1-w);
    mxoth = (m_x - w*mxres - chix*wag*mxag)/(1 - w - chix*wag);
    nxoth = (n_x - w*nxres - chix*wag*nxag)/(1 - w - chix*wag);
    assert(abs(w*mxres + (1-w)*mxnr - m_x) < 1e-12, 'm_x two-way closure broken');
    assert(abs(w*mxres + chix*wag*mxag + (1-w-chix*wag)*mxoth - m_x) < 1e-12, 'm_x three-way closure broken');
    set_param_value('m_xres',mxres); set_param_value('m_xnr',mxnr); set_param_value('m_xoth',mxoth);
    set_param_value('n_xres',nxres); set_param_value('n_xnr',nxnr); set_param_value('n_xoth',nxoth);
    [mx,nx,nf,okk] = eigdiag();
    det_ok = okk && (nx == nf);
    if det_ok, lastholds = l; mx_at_lasthold = mx; else, firstbreak = l; end
    pp('%-10.0f %-15.9f %-11.4f %-7s %-7d %s', l, mx, 100*(mx-b_max)/max(mx,eps), ...
       tern(isnan(nx),'NaN',sprintf('%d',nx)), nf, tern(det_ok,'HOLDS',tern(okk,'**BROKEN**','**UNSOLVED**')));
    if ~det_ok, break; end
end
pp(' ');
if isnan(firstbreak)
    pp('RESULT: determinacy held over the whole grid (to lambda=512, max|eig| %.6f).', mx_at_lasthold);
    pp('The boundary is BEYOND %.6f; treat that as the verified-determinate point.', mx_at_lasthold);
else
    pp('RESULT: determinacy holds at lambda=%g (max|eig| %.6f) and fails at lambda=%g.', lastholds, mx_at_lasthold, firstbreak);
    pp('VERIFIED-DETERMINATE POINT (use as DET_BOUNDARY in check_bk.m): %.6f', mx_at_lasthold);
end
pp('Current committed root %.6f => %.1f%% of the verified margin consumed.', b_max, 100*(b_max-1)/max(mx_at_lasthold-1,eps));
pp('⚠ This is a ONE-RAY probe (the same ray as 2026-08-04). It verifies determinacy AT these');
pp('  points; a different perturbation direction could in principle break earlier. bk_ok remains');
pp('  the gate; this number is advisory context for the margin line check_bk prints.');
fclose(fid);
disp('measure_det_boundary: done');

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

function s = tern(c,a,b), if c, s = a; else, s = b; end, end
