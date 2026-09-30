% nominal_gdp_trough.m -- measure the 100bp monetary trough of the model's OWN nominal-GDP
% identity, and its exact real/deflator decomposition.
%
% WHY THIS EXISTS.  The RDP publishes a nominal-GDP trough of -0.626% at Q8
% (sections/S11_properties.tex, text + tab:monetary_peaks), decomposed as real -0.388 plus
% deflator -0.239.  The register's open item (h) recorded that the figure "does not
% reconstruct": a 2026-07-31 measurement read ln_QN (which is POTENTIAL output, not GDP) and
% raw pQ_level (a percent-class level index, read without the /100 bridge), and neither
% combines to -0.626.
%
% Those were the wrong objects.  au_pac.mod:3148 declares the model's nominal GDP directly:
%
%     ln_YEN = ln_Q + pQ_level/100;      // nominal GDP = real GDP x GDP deflator
%
% -- with the two-class units bridge (ln_Q fraction-class, pQ_level percent-class) already
% visible in the identity, exactly as the units doctrine requires.  So the quantity IS
% well-defined in the model and IS measurable.  This script reads it rather than
% reconstructing it, which is what the register asked for: the derivation, not a construction
% chosen to make the arithmetic close.
%
% Impulse construction is copied verbatim from gates/check_bk_var.m:46-51 so the numbers are
% commensurate with every other production-VAR pin.
%
% Run:  matlab -sd archive -batch "nominal_gdp_trough"
% Writes: diagnostics/nominal_gdp_trough.txt

% startup.m adds the archive/ subfolders but NOT Dynare itself; each gate adds it explicitly.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');

dynare au_pac.mod noclearall nolog nograph

% --- rebuild the backward state space exactly as gates/check_bk_var.m:30-42 does
%     (sparse Dynare 7.0 API; the model is exactly linear so the Jacobian is
%     point-independent, but evaluate at dr.ys for correctness) ---
n  = M_.endo_nbr;
ne = M_.exo_nbr;
ys = oo_.dr.ys;

yy0 = repmat(ys, 3, 1); x0 = zeros(1, ne);
g1  = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1  = g1(:,       1 :   n);
J0   = g1(:,   n + 1 : 2*n);
Jp1  = g1(:, 2*n + 1 : 3*n);
Jexo = g1(:, 3*n + 1 : 3*n + ne);

assert(max(abs(Jp1(:))) < 1e-10, 'not a backward build -- run at the REGIME=0 default');

T = -(J0 \ Jm1);
R = -(J0 \ Jexo);

% --- 100bp eps_i impulse, check_bk_var.m convention ---
T    = -(J0 \ Jm1);
R    = -(J0 \ Jexo);
H    = 200;
stdv = sqrt(diag(M_.Sigma_e));
ji   = find(strcmp(M_.exo_names, 'eps_i'), 1);
sc   = 0.25 / stdv(ji);
Y    = zeros(n, H);
Y(:,1) = R(:,ji) * stdv(ji) * sc;
for t = 2:H, Y(:,t) = T * Y(:,t-1); end
gv = @(v) Y(find(strcmp(M_.endo_names, v), 1), :);

% --- the three objects of the identity ---
ln_YEN   = gv('ln_YEN');       % nominal GDP, fraction-class
ln_Q     = gv('ln_Q');         % real GDP,    fraction-class
pQ_level = gv('pQ_level');     % GDP deflator level, PERCENT-class

nom  = ln_YEN   * 100;         % -> per cent
real = ln_Q     * 100;         % -> per cent
defl = pQ_level;               % already percent-class; /100 in the identity, x100 here

[~, qn] = max(abs(nom));
[~, qr] = max(abs(real));

resid = nom - (real + defl);   % must be machine zero if the identity holds

fid = fopen('diagnostics/nominal_gdp_trough.txt', 'w');
pr  = @(varargin) fprintf(fid, varargin{:});

pr('NOMINAL GDP TROUGH -- 100bp monetary tightening, REGIME=0 production VAR\n');
pr('Identity read from au_pac.mod:3148  ln_YEN = ln_Q + pQ_level/100\n');
pr('Impulse per gates/check_bk_var.m:46-51 (eps_i scaled to +0.25%%/q on impact)\n\n');

pr('ln_YEN  (nominal GDP) trough  %+.4f %% @Q%d\n', nom(qn),  qn);
pr('ln_Q    (real GDP)    trough  %+.4f %% @Q%d\n', real(qr), qr);
pr('  ...its value at the nominal trough quarter Q%d:  %+.4f %%\n', qn, real(qn));
pr('pQ_level(deflator)    at Q%d:  %+.4f %%\n', qn, defl(qn));
pr('\nDECOMPOSITION AT THE NOMINAL TROUGH Q%d:  %+.4f  =  %+.4f (real)  %+.4f (deflator)\n', ...
    qn, nom(qn), real(qn), defl(qn));
pr('identity residual max|ln_YEN - (ln_Q + pQ_level/100)| = %.3e\n', max(abs(resid)));

pr('\nAGAINST THE PUBLISHED FIGURE (S11 text + tab:monetary_peaks):\n');
pr('  published nominal trough  -0.626 %% @Q8   (as real -0.388 + deflator -0.239)\n');
pr('  measured  nominal trough  %+.4f %% @Q%d  (as real %+.4f + deflator %+.4f)\n', ...
    nom(qn), qn, real(qn), defl(qn));
pr('  gap on the headline: %+.4f pp\n', nom(qn) - (-0.626));

pr('\nfirst 16 quarters (nominal / real / deflator, per cent):\n');
for t = 1:16
    pr('  Q%-3d  %+8.4f  %+8.4f  %+8.4f\n', t, nom(t), real(t), defl(t));
end
fclose(fid);

type('diagnostics/nominal_gdp_trough.txt');
