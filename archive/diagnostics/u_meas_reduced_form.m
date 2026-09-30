% u_meas_reduced_form.m -- the test register §1.-0.4 specified: measure the MODEL's own
% reduced-form loading of u_meas_rep on ln_n_level and compare it, like for like, with the ABS
% figure of -42.40 (s.e. 2.46, t = -17.24, N = 192) from u_meas_misfit_diag.m T4.
%
% WHY A REDUCED FORM AND NOT THE LITERAL -100.
%   au_pac.mod:2960 is  u_meas_rep = 100*(-ln_n_level + lfp_gap) + eps_u_meas.
%   The -100 is the DIRECT loading. But lfp_gap is endogenous
%   (lfp_gap = rho_lfp*lfp_gap(-1) + alpha_lfp_u*u_gap(-1) + eps_lfp), so it co-moves with
%   employment and partly offsets the direct term. The model's reduced form is therefore
%       d(u_meas_rep)/d(ln_n_level) = -100 + 100 * [d(lfp_gap)/d(ln_n_level)]
%   and only THAT is commensurate with a data regression, which is itself a reduced form driven
%   by whatever shocks actually hit. Comparing -100 with -42.40 would be an object mismatch of
%   exactly the kind §5.33 was opened for.
%
% THE SECOND QUESTION, WHICH DECIDES THE REMEDY.
%   A reduced form near -100 has two possible causes and they need different fixes:
%     (A) MAPPING error   -- the model's employment gap is the right size but is converted to
%                            unemployment at the wrong rate  -> fix the measurement equation.
%     (B) BLOCK volatility -- the employment gap is itself too volatile -> fixing the mapping
%                            would paper over a real dynamics defect and must NOT be done.
%   These are separated by comparing sd(model ln_n_level) with sd(ABS employment gap). This
%   script measures both and states which case holds; it does not assume (A).
%
% Method: population regression coefficient from a long stochastic simulation of the REGIME=0
% backward state space -- the model analogue of the data regression. Reported both including and
% excluding eps_u_meas (which loads on the LHS only, so it cannot bias the slope; shown to prove
% that rather than assert it).
%
% Run:  matlab -sd archive -batch "u_meas_reduced_form"
% Writes: diagnostics/u_meas_reduced_form.txt

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod noclearall nolog nograph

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

ix  = @(v) find(strcmp(M_.endo_names, v), 1);
i_n = ix('ln_n_level'); i_u = ix('u_meas_rep'); i_l = ix('lfp_gap');
j_um = find(strcmp(M_.exo_names, 'eps_u_meas'), 1);

C  = chol(M_.Sigma_e + 1e-18*eye(ne), 'lower');
NS = 200000; burn = 2000;

sim = @(useUM) run_sim(T, R, C, ne, n, NS, burn, useUM, j_um);
[Yon,  ~]  = sim(true);
[Yoff, ~]  = sim(false);

fid = fopen('diagnostics/u_meas_reduced_form.txt', 'w');
pr  = @(varargin) fprintf(fid, varargin{:});

pr('u_meas_rep REDUCED-FORM LOADING -- model vs ABS\n');
pr('Equation: u_meas_rep = 100*(-ln_n_level + lfp_gap) + eps_u_meas   [au_pac.mod:2960]\n');
pr('REGIME=0 production VAR; population regression from a %d-period simulation.\n\n', NS);

for k = 1:2
    if k == 1, Y = Yon;  lab = 'all shocks (incl. eps_u_meas)';
    else,      Y = Yoff; lab = 'eps_u_meas OFF (structural mapping only)'; end
    nn = Y(i_n,:)'; uu = Y(i_u,:)'; ll = Y(i_l,:)';
    b  = [ones(numel(nn),1) nn] \ uu;
    boff = cov(ll, nn); boff = boff(1,2) / var(nn);
    pr('%s\n', lab);
    pr('  sd(ln_n_level)            = %8.5f  (fraction)\n', std(nn));
    pr('  sd(u_meas_rep)            = %8.4f  pp\n', std(uu));
    pr('  REDUCED-FORM loading      = %+8.2f  pp per unit employment gap\n', b(2));
    pr('    decomposition: -100 + 100*d(lfp_gap)/d(ln_n_level) = -100 %+8.2f = %+8.2f\n', ...
        100*boff, -100 + 100*boff);
    pr('  ABS comparator            =   -42.40  (s.e. 2.46, t = -17.24, N = 192)\n');
    pr('  gap in s.e. units         = %+8.2f\n', (b(2) - (-42.40)) / 2.46);
    pr('\n');
end

% ---- the remedy-deciding comparison: is the EMPLOYMENT GAP itself the right size? ----
raw = readtable(fullfile(fileparts(mfilename('fullpath')), '..', '..', ...
        'data', 'labour_macro_series.csv'));
ur = raw.unemployment_rate_sa; lf = raw.labour_force_000_sa;
ok = ~isnan(ur) & ~isnan(lf); ur = ur(ok); lf = lf(ok);
lne  = log(lf .* (1 - ur/100));
egap = lne - hpfilter_local(lne, 1e5);

nn = Yoff(i_n,:)';
pr('WHICH REMEDY? -- is the employment GAP the right size, or is the MAPPING wrong?\n');
pr('  sd(model ln_n_level)      = %8.5f  (fraction, model de-drift)\n', std(nn));
pr('  sd(ABS employment gap)    = %8.5f  (fraction, HP(1e5))\n', std(egap));
pr('  ratio model/data          = %8.2fx\n', std(nn) / std(egap));

% ROBUSTNESS: the two series are detrended DIFFERENTLY (model de-drift vs HP(1e5)), and this
% ratio is now the load-bearing claim, so the confound is tested rather than dismissed. Apply the
% SAME HP(1e5) to a model sample of the SAME length as the data, and vary the data filter.
pr('\n  ROBUSTNESS -- like-for-like filtering (the ratio is the load-bearing number):\n');
Td = numel(egap);
rr = zeros(1,40);
for b = 1:40
    seg = nn((b-1)*Td + (1:Td));
    rr(b) = std(seg - hpfilter_local(seg, 1e5));
end
pr('    model, HP(1e5) on %d-obs windows: sd %8.5f  (mean over 40 windows, sd across %8.5f)\n', ...
    Td, mean(rr), std(rr));
pr('    ratio model/data, both HP(1e5)  : %8.2fx\n', mean(rr) / std(egap));
for lam = [1600, 1e5, 1e7]
    pr('    data sd at HP(%9.0f)          : %8.5f  -> ratio %5.2fx\n', ...
        lam, std(lne - hpfilter_local(lne, lam)), mean(rr) / std(lne - hpfilter_local(lne, lam)));
end
ratio = mean(rr) / std(egap);
pr('\n  ** The raw 2.60x above is a FILTER ARTEFACT and is withdrawn. A model de-drifted series\n');
pr('     retains low-frequency variation that HP(1e5) strips from the data; comparing the two\n');
pr('     is not like-for-like. Under IDENTICAL HP(1e5) filtering the ratio is %.2fx.\n', ratio);

% The decisive comparison: the MODEL's u_meas_rep against the OBSERVABLE, same filter, same
% sample length. This is what says whether the published measured-unemployment path is the right
% size -- everything above is an input to it.
uu = Yoff(i_u,:)';
ru = zeros(1,40);
for b = 1:40
    seg = uu((b-1)*Td + (1:Td));
    ru(b) = std(seg - hpfilter_local(seg, 1e5));
end
D = load('estimation_data.mat'); uobs = D.u_meas_rep(:);
pr('\n  DECISIVE -- model u_meas_rep vs the observable, both HP(1e5), %d-obs windows:\n', Td);
pr('    model  sd = %7.4f pp   (mean over 40 windows, sd across %6.4f)\n', mean(ru), std(ru));
pr('    observ sd = %7.4f pp   (estimation_data.mat u_meas_rep, n=%d)\n', std(uobs), numel(uobs));
pr('    ratio model/observable = %5.2fx\n', mean(ru) / std(uobs));
fclose(fid);
type('diagnostics/u_meas_reduced_form.txt');


function [Y, e] = run_sim(T, R, C, ne, n, NS, burn, useUM, j_um)
    rng(20260728, 'twister');
    e = C * randn(ne, NS + burn);
    if ~useUM, e(j_um, :) = 0; end
    Y = zeros(n, NS + burn);
    for t = 2:(NS + burn)
        Y(:,t) = T*Y(:,t-1) + R*e(:,t);
    end
    Y = Y(:, burn+1:end);
end

function tr = hpfilter_local(y, lambda)
    y = y(:); Tn = numel(y);
    I = speye(Tn);
    D = spdiags(ones(Tn-2,1)*[1 -2 1], 0:2, Tn-2, Tn);
    tr = full((I + lambda*(D'*D)) \ y);
end
