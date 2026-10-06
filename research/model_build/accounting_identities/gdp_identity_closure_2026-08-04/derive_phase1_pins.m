% derive_phase1_pins.m -- print the exact au_pac.mod literals for the PHASE 1 basis rewrite,
% with the Check H (a)/(b) closure ASSERTED at 1e-12 on the printed values.
%
% PHASE 1 (SPEC.md sec 4x) = two fixes landed together:
%   (1) BASIS. data/build_io_bridge.m rebuilt onto Table 5 (industry x industry, direct
%       allocation) for the numerator and Table 5 + Table 3 for the denominator. It now closes
%       to 6e-09 product-by-product and self-asserts. Every raw m_*/n_*/leak_* moved.
%   (2) LEG CARVE. m_ib was the content of ALL GFCF and au_pac.mod applied it to w_ib AND to
%       w_gi while routing w_ih separately at m_ih_io -- the residential and general-government
%       dollars were valued twice. m_ib now takes the BUSINESS-GFCF content (io_bridge m_ibx),
%       and the gi legs get their OWN parameters m_gi / n_gi (io_bridge m_gi_io / n_gi_io).
%       {ibx, ih, gi} partition GFCF exactly, which is what makes the closure an identity.
%
% ⚠ THIS SCRIPT READS THE CSV, IT DOES NOT CARRY HARDCODED RAWS. derive_stage_jk_pins.m carried a
% RAW struct typed from the CSV, which was correct then but is exactly the pattern that goes
% stale silently. Here the raws come from data/io_bridge_coefficients.csv at run time, so a
% re-run of build_io_bridge.m propagates automatically and a mismatch is impossible.
%
% Run from repo root:
%   /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch \
%     "addpath('../research/model_build/accounting_identities/gdp_identity_closure_2026-08-04'); derive_phase1_pins"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
clear oo_ M_;
dynare au_pac.mod -DREGIME=0 nograph

outdir = fileparts(mfilename('fullpath'));
fid = fopen(fullfile(outdir,'phase1_pins.txt'),'w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

pn = M_.param_names; P0 = M_.params;
g0 = @(s) P0(find(strcmp(pn,s),1));
[~, so] = system('shasum -a 1 au_pac.mod');
pp('derive_phase1_pins | %s | au_pac.mod sha1=%s', datestr(now,'yyyy-mm-dd HH:MM'), strtok(so));
pp(' ');

% ---- RAW io_bridge pins, READ FROM THE CSV ------------------------------------------------
% CWD is dynare/ by the -sd convention, so the repo root is its parent.
CSV = fullfile(fileparts(pwd), 'data', 'io_bridge_coefficients.csv');
assert(isfile(CSV), sprintf('derive_phase1_pins: cannot find %s', CSV));
% parsed by hand, NOT readtable: the description column contains commas and readtable would
% silently mis-column the file
raw = containers.Map('KeyType','char','ValueType','double');
lines = strsplit(fileread(CSV), newline);
for i = 2:numel(lines)
    ln = strtrim(lines{i});
    if isempty(ln), continue; end
    tk = strsplit(ln, ',');
    if numel(tk) < 2, continue; end
    val = str2double(tk{2});
    if ~isnan(val), raw(strtrim(tk{1})) = val; end
end
R = @(k) raw(k);
assert(raw.Count > 60, 'derive_phase1_pins: parsed too few CSV rows -- check the file format');
pp('raw source: %s', CSV);
pp('bridge self-check rows: leontief_va_ratio %.6f  x_ratio %.6f  resid %.6f', ...
   R('leontief_va_ratio'), R('leontief_x_ratio'), R('leontief_resid_share'));
assert(abs(R('leontief_va_ratio')-1) < 1e-5 && abs(R('leontief_x_ratio')-1) < 1e-5 && ...
       R('leontief_resid_share') < 1e-5, ...
       'derive_phase1_pins: the CSV is from a NON-CLOSING bridge -- re-run data/build_io_bridge.m');
pp(' ');

% ---- model weights ---------------------------------------------------------------------------
w_c=g0('w_c'); w_ib=g0('w_ib'); w_ih=g0('w_ih'); w_gc=g0('w_gc'); w_gi=g0('w_gi'); w_x=g0('w_x');
w_ib_m=g0('w_ib_m');
w_nm_g_new = R('w_nm_g');       % RAW, never rescaled -- it IS the govt own-production routing share
pp('w_nm_g: %.6f -> %.6f  (raw io_bridge, never closure-rescaled)', g0('w_nm_g'), w_nm_g_new);

% ---- closure scalars on the NEW leg structure ------------------------------------------------
% (a) S = w_c*m_c + w_ib*m_ib*(1-w_ib_m) + w_ib*phi_mcapex_dom*w_ib_m + w_ih*m_ih + w_gc*m_g
%         + w_gi*m_gi + w_x*m_x  == w_qn_nm,  with phi_mcapex_dom = m_ib at chi_mcapex=1 so the
%     two ib legs recombine exactly to w_ib*m_ib.
%     m_ib now carries the BUSINESS-GFCF content and gi has its own m_gi -- that is the fix.
Bm = w_c*R('m_c') + w_ib*R('m_ibx') + w_ih*R('m_ih_io') + w_gc*R('m_g') + w_gi*R('m_gi_io') + w_x*R('m_x');
s_m = g0('w_qn_nm')/Bm;
% (b) S_nmk = w_c*n_c + w_ib*n_ib + w_ih*n_ih + w_gc*w_nm_g + w_gi*n_gi + w_x*n_x == w_qn_nmk
A  = w_gc*w_nm_g_new;
Bn = w_c*R('n_c') + w_ib*R('n_ibx') + w_ih*R('n_ih_io') + w_gi*R('n_gi_io') + w_x*R('n_x');
s_n = (g0('w_qn_nmk') - A)/Bn;
pp('closure scalars:  s_m %.12f -> %.12f  (%+.4f%%)', 0.985389220995, s_m, 100*(s_m/0.985389220995-1));
pp('                  s_n %.12f -> %.12f  (%+.4f%%)', 1.245147987969, s_n, 100*(s_n/1.245147987969-1));
pp(' ');
pp('READ: the raw closure base Bm = %.6f against the chain-volume target w_qn_nm = %.6f.', Bm, g0('w_qn_nm'));
pp('      The I-O NOMINAL market-ex-ag VA share is %.6f, so the residual s_m carries is the', R('w_qn_nm_exag'));
pp('      NOMINAL-vs-CHAIN-VOLUME basis of the target itself (%+.2f%%), not a content fudge.', ...
   100*(R('w_qn_nm_exag')/g0('w_qn_nm')-1));
pp(' ');

% ---- the rescaled values ---------------------------------------------------------------------
V = struct();
V.m_c    = R('m_c')     *s_m;   V.m_ib  = R('m_ibx')  *s_m;
V.m_ih   = R('m_ih_io') *s_m;   V.m_g   = R('m_g')    *s_m;
V.m_gi   = R('m_gi_io') *s_m;   V.m_x   = R('m_x')    *s_m;
V.m_cnr  = R('m_cnr')   *s_m;   V.m_xres= R('m_xres') *s_m;   V.m_xag = R('m_xag')*s_m;
V.n_c    = R('n_c')     *s_n;   V.n_ib  = R('n_ibx')  *s_n;
V.n_ih   = R('n_ih_io') *s_n;   V.n_gi  = R('n_gi_io')*s_n;   V.n_x   = R('n_x')  *s_n;
V.n_cnr  = R('n_cnr')   *s_n;   V.n_xres= R('n_xres') *s_n;   V.n_xag = R('n_xag')*s_n;

% ---- division rows ---------------------------------------------------------------------------
% o_cst_k / o_gds_k are a DIVISION-SATELLITE split of m_k (o_svc_k is the exact residual), so they
% must move with m_k or check (c) breaks. Their composition is not re-derivable here -- the
% satellite carve lives in build_io_division_rows.m, not in the io_bridge -- so they are scaled to
% PRESERVE THEIR SHARE OF m_k. Exact for c/g/x, where only the scalar moved. ⚠ APPROXIMATE for ib:
% the bundle itself changed (all GFCF -> business GFCF ex-residential ex-govt), so the construction
% and goods shares of the ib column are now applied to a slightly different basket. Disclosed
% rather than hidden; re-deriving them needs a division carve of the same three GFCF slices.
onames = {'o_cst_c','o_cst_ib','o_cst_g','o_cst_x','o_gds_c','o_gds_ib','o_gds_g','o_gds_x'};
mfor   = {'m_c','m_ib','m_g','m_x','m_c','m_ib','m_g','m_x'};
oldm = struct('m_c',g0('m_c'),'m_ib',g0('m_ib'),'m_g',g0('m_g'),'m_x',g0('m_x'));
for i = 1:numel(onames)
    V.(onames{i}) = g0(onames{i}) * V.(mfor{i}) / oldm.(mfor{i});
end

% ---- assert the closure on the PRINTED values ------------------------------------------------
S  = w_c*V.m_c + w_ib*V.m_ib*(1-w_ib_m) + w_ib*V.m_ib*w_ib_m + w_ih*V.m_ih + w_gc*V.m_g + w_gi*V.m_gi + w_x*V.m_x;
Sn = w_c*V.n_c + w_ib*V.n_ib*(1-w_ib_m) + w_ib*V.n_ib*w_ib_m + w_ih*V.n_ih + A + w_gi*V.n_gi + w_x*V.n_x;
pp('CLOSURE ASSERT on the printed literals:');
pp('  (a) S     = %.12f  vs w_qn_nm  = %.12f   rel %.2e', S,  g0('w_qn_nm'),  abs(S/g0('w_qn_nm')-1));
pp('  (b) S_nmk = %.12f  vs w_qn_nmk = %.12f   rel %.2e', Sn, g0('w_qn_nmk'), abs(Sn/g0('w_qn_nmk')-1));
assert(abs(S/g0('w_qn_nm')-1) < 1e-12 && abs(Sn/g0('w_qn_nmk')-1) < 1e-12, 'printed literals break the closure');
pp(' ');

% ---- mu_iad_ih fixed point (Stage K, re-solved for the new 1 - m_ih - n_ih) -------------------
target = 1 - V.m_ih - V.n_ih;
mu0_base = g0('mu_iad_ih')/g0('chi_iad_ih');    % un-scale the live chi to recover the base literal
e0_base  = g0('mu_iad_e_ih')/g0('chi_iad_ih');
mu_ib=g0('mu_iad_ib'); e_ib=g0('mu_iad_e_ib');
Nne1 = g0('mu_iad_c')*w_c + mu_ib*w_ib + mu0_base*w_ih + g0('mu_iad_g')*w_gc + g0('mu_iad_x')*w_x;
Ne1  = g0('mu_iad_e_c')*w_c + e_ib*w_ib + e0_base*w_ih + g0('mu_iad_e_g')*w_gc + g0('mu_iad_e_x')*w_x;
w_m=g0('w_m'); w_m_ne=g0('w_m_ne'); w_m_e=g0('w_m_e');
d = @(s_) w_m*( w_m_ne*mu0_base*s_/(Nne1 + (s_-1)*mu0_base*w_ih) + w_m_e*e0_base*s_/(Ne1 + (s_-1)*e0_base*w_ih) );
lo=1e-3; hi=200;
if (d(lo)-target)*(d(hi)-target) < 0
    for it=1:400, mid=0.5*(lo+hi); if (d(lo)-target)*(d(mid)-target)<=0, hi=mid; else, lo=mid; end, end
    chi_ih = 0.5*(lo+hi);
    pp('mu_iad_ih fixed point (Stage K, re-solved on the Phase 1 contents):');
    pp('  required ih import content 1 - m_ih - n_ih = %.12f', target);
    pp('  delivered at the solution                  = %.12f  (residual %.2e)', d(chi_ih), d(chi_ih)-target);
    pp('  chi_iad_ih  %.12f -> %.12f', g0('chi_iad_ih'), chi_ih);
else
    chi_ih = g0('chi_iad_ih');
    pp('⚠ mu_iad_ih requirement NOT bracketed on [%.3f, %.1f] (target %.6f, d(lo)=%.6f, d(hi)=%.6f)', ...
       lo, hi, target, d(lo), d(hi));
    pp('  chi_iad_ih LEFT AT %.12f -- adjudicate before landing', chi_ih);
end
pp(' ');

% ---- the literals ----------------------------------------------------------------------------
pp('== au_pac.mod literals (paste; every one is a CSV raw x the re-derived scalar) ==');
pp('w_nm_g      = %.6f;   // raw io_bridge (Phase 1 basis), never closure-rescaled', w_nm_g_new);
pp('m_c  = %.12f;   // raw %.6f x s_m %.12f', V.m_c,  R('m_c'),  s_m);
pp('m_ib = %.12f;   // raw m_ibx %.6f x s_m   [WAS the all-GFCF m_ib]', V.m_ib, R('m_ibx'));
pp('m_ih = %.12f;   // raw m_ih_io %.6f x s_m', V.m_ih, R('m_ih_io'));
pp('m_g  = %.12f;   // raw %.6f x s_m', V.m_g,  R('m_g'));
pp('m_gi = %.12f;   // NEW: raw m_gi_io %.6f x s_m   [gi used to borrow m_ib]', V.m_gi, R('m_gi_io'));
pp('m_x  = %.12f;   // raw %.6f x s_m', V.m_x,  R('m_x'));
pp('m_cnr   = %.12f;   // raw %.6f x s_m', V.m_cnr, R('m_cnr'));
pp('m_xres = %.12f;   // raw %.6f x s_m', V.m_xres, R('m_xres'));
pp('m_xag  = %.12f;   // raw %.6f x s_m', V.m_xag,  R('m_xag'));
pp('m_xnr  = %.6f;   // RAW reporting pin (not rescaled)', R('m_xnr'));
for i=1:4, pp('%-9s = %.12f;', onames{i}, V.(onames{i})); end
for i=5:8, pp('%-9s = %.12f;', onames{i}, V.(onames{i})); end
pp('n_c          = %.12f;   // raw %.6f x s_n %.12f', V.n_c,  R('n_c'), s_n);
pp('n_ib         = %.12f;   // raw n_ibx %.6f x s_n   [WAS the all-GFCF n_ib]', V.n_ib, R('n_ibx'));
pp('n_ih         = %.12f;   // raw n_ih_io %.6f x s_n', V.n_ih, R('n_ih_io'));
pp('n_gi         = %.12f;   // NEW: raw n_gi_io %.6f x s_n   [gi used to borrow n_ib]', V.n_gi, R('n_gi_io'));
pp('n_x          = %.12f;   // raw %.6f x s_n', V.n_x,  R('n_x'));
pp('n_cnr   = %.12f;   // raw %.6f x s_n', V.n_cnr, R('n_cnr'));
pp('n_xres = %.12f;   // raw %.6f x s_n', V.n_xres, R('n_xres'));
pp('n_xag  = %.12f;   // raw %.6f x s_n', V.n_xag,  R('n_xag'));
pp('chi_iad_ih = %.12f;', chi_ih);
pp(' ');
pp('other CSV rows that moved and are pinned in the .mod:');
pp('  w_x_res    %.12f -> %.6f', g0('w_x_res'),  R('w_x_res'));
pp('  s_xres_val %.12f -> %.6f', g0('w_x_res'),  R('s_xres_val'));
pp('  w_x_ag_val %.12f -> %.6f', g0('w_x_ag_val'), R('s_xag_val'));
pp('  s_crent    %.12f -> %.6f', g0('s_crent'), R('s_crent_val'));
pp('  eta_xm     %.12f -> %.6f  (identity value; the .mod pins its own)', g0('eta_xm'), R('eta_xm'));
pp(' ');
pp('IMPORT-CONTENT REQUIREMENTS the iad block must reproduce (1 - m_k - n_k at the NEW contents):');
pp('  c   %.6f   (io_bridge leak_c    %.6f)', 1-V.m_c -V.n_c , R('leak_c'));
pp('  ib  %.6f   (io_bridge leak_ibx  %.6f)', 1-V.m_ib-V.n_ib, R('leak_ibx'));
pp('  ih  %.6f   (io_bridge leak_ih_io %.6f)', 1-V.m_ih-V.n_ih, R('leak_ih_io'));
pp('  gc  %.6f', 1-V.m_g-w_nm_g_new);
pp('  gi  %.6f   (io_bridge leak_gi_io %.6f)', 1-V.m_gi-V.n_gi, R('leak_gi_io'));
pp('  x   %.6f', 1-V.m_x-V.n_x);
pp(' ');
pp('unchanged by construction: the derived residuals (m_crent, n_crent, m_xnr, n_xnr, m_xoth,');
pp('n_xoth, o_svc_*), s_div_*, and theta_g_nmk (= w_nm_g*w_gc/w_qn_nmk, moves with w_nm_g).');
fclose(fid);
fprintf('\nwrote phase1_pins.txt\n');
