% verify_unpinned_figures.m -- measure RDP figures that carry NO line in CURRENT_IRF_PINS.txt.
%
% WHY THIS EXISTS
%   archive/aux/check_paper_pins.py reports two classes of finding. A MISMATCH is a published
%   figure that disagrees with its pin. An ABSENT is worse in one respect: a published figure
%   with no pin at all, so nothing can ever detect it drifting. This script measures the
%   ABSENT ones directly off the default production build so they are at least verified once,
%   and prints the pin line each would need if it were promoted at the next repin cycle.
%
%   This is NOT a substitute for pinning them. It is the read-only step that tells you whether
%   the published number is right before you decide to pin it.
%
% Impulse construction copied from gates/check_bk_var.m:46-51, so these are commensurate with
% every other production-VAR pin.
%
% Run:  matlab -sd archive -batch "verify_unpinned_figures"
% Writes: diagnostics/verify_unpinned_figures.txt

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

H    = 200;
stdv = sqrt(diag(M_.Sigma_e));
ji   = find(strcmp(M_.exo_names, 'eps_i'), 1);
sc   = 0.25 / stdv(ji);
Y    = zeros(n, H);
Y(:,1) = R(:,ji) * stdv(ji) * sc;
for t = 2:H, Y(:,t) = T * Y(:,t-1); end
gv = @(v) Y(find(strcmp(M_.endo_names, v), 1), :);

% Each row: {model variable, x100?, RDP site, published value, published quarter}
% -- both flagged ABSENT by check_paper_pins.py under the 100bp eps_i shock.
cases = {
  'dln_ib', true,  'S11_properties.tex:214 (tab:monetary_peaks)', -0.265,  4
  'ph_gap', true,  'S11_properties.tex:309',                      -1.252,  7
};

fid = fopen('diagnostics/verify_unpinned_figures.txt', 'w');
pr  = @(varargin) fprintf(fid, varargin{:});

pr('UNPINNED RDP FIGURES -- 100bp monetary tightening, REGIME=0 production VAR\n');
pr('Impulse per gates/check_bk_var.m:46-51. Flagged ABSENT by aux/check_paper_pins.py\n');
pr('(published in the RDP, no line in pins/CURRENT_IRF_PINS.txt).\n\n');

% Control: reproduce a KNOWN pin, so a wrong impulse cannot pass unnoticed.
yq = gv('yhat_au') * 100;
[~, q] = max(abs(yq));
pr('CONTROL  yhat_au peak %+.4f %% @Q%d   (committed pin: -0.369 %% @Q8)\n', yq(q), q);
if abs(yq(q) - (-0.3694)) > 5e-4 || q ~= 8
    pr('  ** CONTROL FAILED -- impulse is not commensurate with the pins; ignore everything below.\n');
end
pr('\n');

for k = 1:size(cases, 1)
    v    = cases{k,1};
    path = gv(v) * (100 * cases{k,2} + 1 * ~cases{k,2});
    [~, q] = max(abs(path));
    pub_v = cases{k,4}; pub_q = cases{k,5};
    agree = abs(path(q) - pub_v) < 5e-4 && q == pub_q;
    pr('%-10s measured peak %+.4f %% @Q%d\n', v, path(q), q);
    pr('%-10s published     %+.4f %% @Q%d   [%s]\n', '', pub_v, pub_q, cases{k,3});
    pr('%-10s VERDICT: %s\n', '', ternary(agree, 'AGREES', '** DISAGREES -- correct the RDP **'));
    pr('%-10s value at the PUBLISHED quarter Q%d: %+.4f %%\n', '', pub_q, path(pub_q));
    pr('%-10s pin line if promoted: 100bp eps_i: %s peak %+.3f%% @Q%d\n\n', '', v, path(q), q);
end
fclose(fid);
type('diagnostics/verify_unpinned_figures.txt');

function out = ternary(c, a, b)
    if c, out = a; else, out = b; end
end
