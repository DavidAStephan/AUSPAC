% derive_stage_jk_pins.m -- print the exact au_pac.mod literals for Stages J and K, with the
% Check H (a)/(b) closure ASSERTED at 1e-12 on the printed values.
%
% Stage J: mining capex routed as the average capital-goods bundle on both sides (chi_mcapex = 1).
% Stage K: dwelling investment given its own I-O content (IOIG 3001 residential building), on both
%          sides -- m_ih/n_ih from data/build_io_bridge.m's new carve, and mu_iad_ih solved to the
%          fixed point that delivers the resulting requirement 1 - m_ih - n_ih.
%
% Both raise the raw closure base, so the closure scalars s_m/s_n must be re-derived and every
% OTHER content falls. That is not a side effect to be minimised -- it is the removal of an
% error cancellation: the routing those two components were not getting was being carried by
% inflated contents everywhere else, exactly the structure au_pac.mod's phi_iad_ig note describes
% for the import side.
%
% Run from repo root:
%   /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch \
%     "addpath('../research/model_build/accounting_identities/gdp_identity_closure_2026-08-04'); derive_stage_jk_pins"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
clear oo_ M_;
dynare au_pac.mod -DREGIME=0 nograph

outdir = fileparts(mfilename('fullpath'));
fid = fopen(fullfile(outdir,'stage_jk_pins.txt'),'w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

pn = M_.param_names; P0 = M_.params;
g0 = @(s) P0(find(strcmp(pn,s),1));
[~, so] = system('shasum -a 1 au_pac.mod');
pp('derive_stage_jk_pins | %s | au_pac.mod sha1=%s', datestr(now,'yyyy-mm-dd HH:MM'), strtok(so));
pp(' ');

% ---- RAW io_bridge pins (nominal basic price), data/io_bridge_coefficients.csv ------------------
RAW = struct('m_c',0.535742, 'm_ib',0.670678, 'm_ih',0.758228, 'm_g',0.299821, 'm_x',0.343808, ...
             'm_cnr',0.644084, 'm_xres',0.163931, 'm_xag',0.310512, ...
             'o_cst_c',0.019554, 'o_cst_ib',0.242049, 'o_cst_g',0.022483, 'o_cst_x',0.023136, ...
             'o_gds_c',0.066981, 'o_gds_ib',0.080357, 'o_gds_g',0.028020, 'o_gds_x',0.058231, ...
             'n_c',0.081823, 'n_ib',0.013219, 'n_ih',0.014029, 'n_x',0.029501, ...
             'n_cnr',0.104142, 'n_xres',0.005433, 'n_xag',0.005620);
% The o_* raws are not in the CSV; recover them exactly from the compiled values and the OLD s_m,
% then re-scale. Same for anything else where the raw is not published -- this keeps the printed
% literals exactly consistent with what is compiled today rather than with a re-typed CSV row.
S_M_OLD = 0.985389220995;
S_N_OLD = 1.245147987969;
onames = {'o_cst_c','o_cst_ib','o_cst_g','o_cst_x','o_gds_c','o_gds_ib','o_gds_g','o_gds_x'};
for i = 1:numel(onames), RAW.(onames{i}) = g0(onames{i})/S_M_OLD; end
% falsifier: every published raw must reproduce the compiled literal through the OLD scalar
MCHK = {'m_c','m_ib','m_g','m_x','m_cnr','m_xres','m_xag'};
NCHK = {'n_c','n_ib','n_x','n_cnr','n_xres','n_xag'};
mx = 0;
for i=1:numel(MCHK), mx = max(mx, abs(RAW.(MCHK{i})*S_M_OLD - g0(MCHK{i}))); end
for i=1:numel(NCHK), mx = max(mx, abs(RAW.(NCHK{i})*S_N_OLD - g0(NCHK{i}))); end
mx = max(mx, abs(RAW.m_ib*S_M_OLD - g0('m_ih')));      % m_ih := m_ib today
mx = max(mx, abs(RAW.n_ib*S_N_OLD - g0('n_ih')));
pp('FALSIFIER: published raw x OLD scalar vs compiled literal, max|diff| = %.3e  [< 1e-9]', mx);
assert(mx < 1e-9, 'a raw io_bridge pin does not reproduce its compiled literal -- do not proceed');
pp(' ');

% ---- re-derive the closure scalars with BOTH stages on ------------------------------------------
% (a)  S = w_c*m_c + w_ib*m_ib*(1-w_ib_m) + w_ib*phi_mcapex_dom*w_ib_m + w_ih*m_ih + w_gc*m_g
%          + w_gi*m_ib + w_x*m_x   == w_qn_nm,  with phi_mcapex_dom = m_ib at chi_mcapex=1
%      => S = s_m * [ w_c*m_c_raw + w_ib*m_ib_raw + w_ih*m_ih_raw + w_gc*m_g_raw + w_gi*m_ib_raw
%                     + w_x*m_x_raw ]   (the two ib legs recombine exactly)
w_c=g0('w_c'); w_ib=g0('w_ib'); w_ih=g0('w_ih'); w_gc=g0('w_gc'); w_gi=g0('w_gi'); w_x=g0('w_x');
w_ib_m=g0('w_ib_m'); w_nm_g=g0('w_nm_g');
Bm = w_c*RAW.m_c + w_ib*RAW.m_ib + w_ih*RAW.m_ih + w_gc*RAW.m_g + w_gi*RAW.m_ib + w_x*RAW.m_x;
s_m = g0('w_qn_nm')/Bm;
% (b)  S_nmk = w_c*n_c + w_ib*n_ib (both legs recombine) + w_ih*n_ih + w_gc*w_nm_g + w_gi*n_ib
%              + w_x*n_x  == w_qn_nmk.  w_gc*w_nm_g is a RAW content and is never rescaled.
A  = w_gc*w_nm_g;
Bn = w_c*RAW.n_c + w_ib*RAW.n_ib + w_ih*RAW.n_ih + w_gi*RAW.n_ib + w_x*RAW.n_x;
s_n = (g0('w_qn_nmk') - A)/Bn;
pp('closure scalars:  s_m %.12f -> %.12f  (%.4f%%)', S_M_OLD, s_m, 100*(s_m/S_M_OLD-1));
pp('                  s_n %.12f -> %.12f  (%.4f%%)', S_N_OLD, s_n, 100*(s_n/S_N_OLD-1));
pp(' ');

V = struct();
mlist = {'m_c','m_ib','m_ih','m_g','m_x','m_cnr','m_xres','m_xag', onames{:}};
for i=1:numel(mlist), V.(mlist{i}) = RAW.(mlist{i})*s_m; end
nlist = {'n_c','n_ib','n_ih','n_x','n_cnr','n_xres','n_xag'};
for i=1:numel(nlist), V.(nlist{i}) = RAW.(nlist{i})*s_n; end

% ---- assert the closure on the PRINTED values (not on an intermediate) --------------------------
S  = w_c*V.m_c + w_ib*V.m_ib*(1-w_ib_m) + w_ib*V.m_ib*w_ib_m + w_ih*V.m_ih + w_gc*V.m_g + w_gi*V.m_ib + w_x*V.m_x;
Sn = w_c*V.n_c + w_ib*V.n_ib*(1-w_ib_m) + w_ib*V.n_ib*w_ib_m + w_ih*V.n_ih + A + w_gi*V.n_ib + w_x*V.n_x;
pp('CLOSURE ASSERT on the printed literals:');
pp('  (a) S     = %.12f  vs w_qn_nm  = %.12f   rel %.2e', S,  g0('w_qn_nm'),  abs(S/g0('w_qn_nm')-1));
pp('  (b) S_nmk = %.12f  vs w_qn_nmk = %.12f   rel %.2e', Sn, g0('w_qn_nmk'), abs(Sn/g0('w_qn_nmk')-1));
assert(abs(S/g0('w_qn_nm')-1) < 1e-12 && abs(Sn/g0('w_qn_nmk')-1) < 1e-12, 'printed literals break the closure');
pp(' ');

% ---- mu_iad_ih fixed point ----------------------------------------------------------------------
% Required import content of the ih leg once ih carries its own VA content: 1 - m_ih - n_ih.
% iad is self-normalising, so raising mu_iad_ih raises N and partly gives the weight back --
% solved as a fixed point, not a one-shot ratio (the chi_iad_x derivation records the same trap).
target = 1 - V.m_ih - V.n_ih;
mu0 = g0('mu_iad_ih'); e0 = g0('mu_iad_e_ih');
% N at chi_mcapex=1 (mining capex now carries mu_iad_ib / mu_iad_e_ib), phi_iad_ig at its live 0
mu_ib=g0('mu_iad_ib'); e_ib=g0('mu_iad_e_ib');
Nne1 = g0('mu_iad_c')*w_c + mu_ib*w_ib*(1-w_ib_m) + mu_ib*w_ib*w_ib_m + mu0*w_ih + g0('mu_iad_g')*w_gc + g0('mu_iad_x')*w_x;
Ne1  = g0('mu_iad_e_c')*w_c + e_ib*w_ib*(1-w_ib_m) + e_ib*w_ib*w_ib_m + e0*w_ih + g0('mu_iad_e_g')*w_gc + g0('mu_iad_e_x')*w_x;
w_m=g0('w_m'); w_m_ne=g0('w_m_ne'); w_m_e=g0('w_m_e');
d = @(s_) w_m*( w_m_ne*mu0*s_/(Nne1 + (s_-1)*mu0*w_ih) + w_m_e*e0*s_/(Ne1 + (s_-1)*e0*w_ih) );
lo=1e-3; hi=50;
assert((d(lo)-target)*(d(hi)-target) < 0, 'mu_iad_ih requirement not bracketed');
for it=1:300, mid=0.5*(lo+hi); if (d(lo)-target)*(d(mid)-target)<=0, hi=mid; else, lo=mid; end, end
chi_ih = 0.5*(lo+hi);
pp('mu_iad_ih fixed point:');
pp('  required ih import content 1 - m_ih - n_ih = %.12f', target);
pp('  delivered at the solution                  = %.12f  (residual %.2e)', d(chi_ih), d(chi_ih)-target);
pp('  chi_iad_ih (scale on BOTH twins)           = %.12f', chi_ih);
pp('  mu_iad_ih   %.12f -> %.12f', mu0, mu0*chi_ih);
pp('  mu_iad_e_ih %.12f -> %.12f', e0,  e0 *chi_ih);
pp(' ');

% ---- the literals ------------------------------------------------------------------------------
pp('== au_pac.mod literals (paste; every one is raw io_bridge pin x the re-derived scalar) ==');
pp('chi_mcapex = 1;');
pp('m_c  = %.12f;   // raw %.6f x s_m %.12f', V.m_c,  RAW.m_c,  s_m);
pp('m_ib = %.12f;   // raw %.6f x s_m', V.m_ib, RAW.m_ib);
pp('m_ih = %.12f;   // STAGE K: raw m_ih_io %.6f x s_m  (was := m_ib)', V.m_ih, RAW.m_ih);
pp('m_g  = %.12f;   // raw %.6f x s_m', V.m_g,  RAW.m_g);
pp('m_x  = %.12f;   // raw %.6f x s_m', V.m_x,  RAW.m_x);
pp('m_cnr   = %.12f;   // raw %.6f x s_m', V.m_cnr, RAW.m_cnr);
pp('m_xres = %.12f;   // raw %.6f x s_m', V.m_xres, RAW.m_xres);
pp('m_xag  = %.12f;   // raw %.6f x s_m', V.m_xag,  RAW.m_xag);
for i=1:4, pp('%-9s = %.12f;', onames{i}, V.(onames{i})); end
for i=5:8, pp('%-9s = %.12f;', onames{i}, V.(onames{i})); end
pp('n_c          = %.12f;   // raw %.6f x s_n %.12f', V.n_c,  RAW.n_c, s_n);
pp('n_ib         = %.12f;   // raw %.6f x s_n', V.n_ib, RAW.n_ib);
pp('n_ih         = %.12f;   // STAGE K: raw n_ih_io %.6f x s_n  (was := n_ib)', V.n_ih, RAW.n_ih);
pp('n_x          = %.12f;   // raw %.6f x s_n', V.n_x,  RAW.n_x);
pp('n_cnr   = %.12f;   // raw %.6f x s_n', V.n_cnr, RAW.n_cnr);
pp('n_xres = %.12f;   // raw %.6f x s_n', V.n_xres, RAW.n_xres);
pp('n_xag  = %.12f;   // raw %.6f x s_n', V.n_xag,  RAW.n_xag);
pp('chi_iad_ih = %.12f;', chi_ih);
pp(' ');
pp('unchanged by construction: w_nm_g (raw, never rescaled), the derived residuals');
pp('(m_crent, n_crent, m_xnr, n_xnr, m_xoth, n_xoth, o_svc_*), and s_div_*.');
fclose(fid);
fprintf('\nwrote stage_jk_pins.txt\n');
