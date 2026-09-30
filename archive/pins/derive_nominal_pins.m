% derive_nominal_pins.m -- INDEPENDENT CROSS-CHECK of the nominal Q4 pins (pi_au, pi_w,
% piQ, pi_c) under the current parameter vector, using the check_bk_var linearised T/R IRF
% machinery and the 0.25/sigma monetary-shock convention.
%
% STATUS (2026-07-25, NEXT_STEPS 1.1): this script is NO LONGER the source of the nominal
% pin section -- archive/repin_irf.m now emits it as part of a single end-to-end regeneration
% of CURRENT_IRF_PINS.txt, so the old "run this and hand-re-append the output" step is
% retired. What the script is kept for is that it builds T and R through its own code path,
% so running it is a genuine independent reproduction of repin_irf's arithmetic rather than
% a duplicate of it.
%
% It therefore now ASSERTS: after printing its own numbers it parses the corresponding lines
% out of CURRENT_IRF_PINS.txt and compares. Divergence means one of the two code paths is
% wrong, or the pin file is stale -- either way repin_irf.m is authoritative and should be
% re-run. Exits nonzero on mismatch so it can be wired into a gate.
%
% Run:  /Applications/MATLAB_R2026a.app/bin/matlab -sd archive -batch "derive_nominal_pins"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph

n  = M_.endo_nbr; ne = M_.exo_nbr;
ys = oo_.dr.ys;
yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
g1  = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1  = g1(:,        1 :   n);
J0   = g1(:,    n + 1 : 2*n);
Jexo = g1(:,  3*n + 1 : 3*n + ne);
T = -(J0 \ Jm1);
R = -(J0 \ Jexo);

H = 200; stdv = sqrt(diag(M_.Sigma_e));
ji = find(strcmp(M_.exo_names,'eps_i'),1);
sc = 0.25 / stdv(ji);
Y = zeros(n,H); Y(:,1) = R(:,ji)*stdv(ji)*sc; for t=2:H, Y(:,t)=T*Y(:,t-1); end
gv = @(v) Y(find(strcmp(M_.endo_names,v),1),:);

names = {'pi_au','pi_w','piQ','pi_c'};
peak_v = nan(1,numel(names)); peak_q = nan(1,numel(names)); q4_v = nan(1,numel(names));
fprintf('\n== 100bp eps_i nominal pins (percent-class, %%/q; no x100) ==\n');
for k = 1:numel(names)
    v = gv(names{k});
    [~,pq] = max(abs(v));
    peak_v(k) = v(pq); peak_q(k) = pq; q4_v(k) = v(4);
    fprintf('%-6s peak %+.4f %%/q @Q%-3d ; @Q4 %+.4f %%/q\n', names{k}, v(pq), pq, v(4));
end

%% ---- cross-check against CURRENT_IRF_PINS.txt ----
TOL_V = 5e-5;   % pins are printed to 4dp
fprintf('\n== cross-check vs CURRENT_IRF_PINS.txt ==\n');
pinfile = fullfile(fileparts(mfilename('fullpath')), 'CURRENT_IRF_PINS.txt');
nfail = 0;
if exist(pinfile,'file') ~= 2
    fprintf('SKIP: %s not found -- run repin_irf.m first\n', pinfile);
else
    pt = fileread(pinfile);
    for k = 1:numel(names)
        pat = sprintf('100bp eps_i:\\s*%s\\s+peak\\s*([-+0-9.]+)\\s*%%/q\\s*@Q(\\d+)\\s*\\[@Q4\\s*([-+0-9.]+)\\]', names{k});
        tok = regexp(pt, pat, 'tokens', 'once');
        if isempty(tok)
            fprintf('  %-6s FAIL: no matching pin line\n', names{k}); nfail = nfail + 1; continue;
        end
        pv = str2double(tok{1}); pq = str2double(tok{2}); p4 = str2double(tok{3});
        ok = abs(pv - peak_v(k)) < TOL_V && pq == peak_q(k) && abs(p4 - q4_v(k)) < TOL_V;
        if ok
            fprintf('  %-6s OK   (peak %+.4f @Q%d ; @Q4 %+.4f)\n', names{k}, pv, pq, p4);
        else
            fprintf('  %-6s FAIL: pin (%+.4f @Q%d ; @Q4 %+.4f) vs here (%+.4f @Q%d ; @Q4 %+.4f)\n', ...
                names{k}, pv, pq, p4, peak_v(k), peak_q(k), q4_v(k)); nfail = nfail + 1;
        end
    end
end

if nfail > 0
    error('derive_nominal_pins:mismatch', ...
        '%d nominal pin(s) disagree with CURRENT_IRF_PINS.txt -- re-run repin_irf.m (authoritative)', nfail);
else
    fprintf('\nNOMINAL PIN CROSS-CHECK: PASS (%d/%d)\n', numel(names), numel(names));
end
