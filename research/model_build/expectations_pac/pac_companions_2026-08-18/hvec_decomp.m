function hvec_decomp(regime)
% hvec_decomp(regime) -- decompose the frozen h-vector PAC expectations into
% per-state contributions h_k * state_k(t-lag) on a 100bp monetary shock.
%
% WHY. The §1.-54 audit found the consumption and employment h-vector expectations
% diverging from REGIME=1's exact forward solution (employment 2.1x too large, peaking
% 7 quarters late) and named three candidate causes. A peak-vs-peak comparison cannot
% say WHICH state carries the divergence. This does: the expectation is an exact linear
% form in lagged companion states, so contribution_k(t) = h_k * state_k(t-lag) is an
% exact additive decomposition that sums back to the expectation.
%
% It also prints, for each state, whether the monetary shock moves it at all -- which is
% what decides whether a divergent companion PARAMETER on that state can possibly explain
% a monetary-shock gap (rho_pop cannot: eps_i never moves dln_pop_bar).
%
%   matlab -sd dynare -batch "addpath('../research/model_build/expectations_pac/pac_companions_2026-08-18'); hvec_decomp(0)"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
evalin('base', sprintf('dynare au_pac.mod -DREGIME=%d nograph nolog noclearall', regime));
M_ = evalin('base','M_'); oo_ = evalin('base','oo_');

H = 40; TI = 0.25;                      % 100bp annualised = 0.25 %/q
dr = oo_.dr; iv = dr.order_var;
if isfield(dr,'nstatic'), ns=dr.nstatic; np=dr.npred; nb=dr.nboth;
else, ns=M_.nstatic; np=M_.npred; nb=M_.nboth; end
sidx = iv(ns+(1:(np+nb)));
u = zeros(M_.exo_nbr,1); u(strcmp(cellstr(M_.exo_names),'eps_i')) = TI;
Y = zeros(M_.endo_nbr,H); Y(iv,1) = dr.ghu*u;
for t = 2:H, Y(iv,t) = dr.ghx*Y(sidx,t-1); end
en = cellstr(M_.endo_names); pn = cellstr(M_.param_names);
gv = @(v) Y(find(strcmp(en,v),1),:).';
hasv = @(v) ~isempty(find(strcmp(en,v),1));
pval = @(p) M_.params(find(strcmp(pn,p),1));

% ---- parse the h-vector equations straight out of au_pac.mod (no hardcoded state maps)
txt = fileread('au_pac.mod');
lines = strsplit(txt, newline);

BLK = {'pac_c','CONSUMPTION','c_hat'; 'pac_n_nm','EMPLOYMENT nm','n_hat'};

OUTD = fileparts(mfilename('fullpath'));
fid = fopen(fullfile(OUTD, sprintf('results_hvec_decomp_R%d.txt',regime)),'w');
pr = @(varargin) fprintf(fid, varargin{:});
pr('hvec_decomp -- REGIME=%d, 100bp eps_i (TI=%.2f %%/q). H=%d.\n', regime, TI, H);
pr('Exact additive decomposition of the frozen h-vector expectation:\n');
pr('   pac_expectation = h_constant + SUM_k h_k * state_k(t-lag_k)\n');
pr('All contributions scaled x100 (fraction class), same convention as pac_expectation_audit.\n');

for b = 1:size(BLK,1)
    pac = BLK{b,1}; label = BLK{b,2}; tgt = BLK{b,3};
    peq = ['pac_expectation_' pac];

    % find the h-vector assignment line for this block
    pat = ['pac_expectation_' pac '\s*=\s*h_' pac '_constant'];
    li = find(~cellfun(@isempty, regexp(lines, pat, 'once')), 1);
    if isempty(li)
        pat = ['pac_expectation_' pac '\s*=\s*h_pac' pac(4:end) '_constant'];
        li = find(~cellfun(@isempty, regexp(lines, pat, 'once')), 1);
    end
    if isempty(li), pr('\n[%s] h-vector line not found -- skipped\n', label); continue; end
    L = lines{li};

    % terms look like:  h_pac_c_var_<state>_lag_1*<state>(-1)   /  ..._lag_lag_1*<state>(-2)
    tok = regexp(L, '(h_\w+)\s*\*\s*([A-Za-z_0-9]+)\(-(\d)\)', 'tokens');

    pr('\n');
    pr('================================================================================\n');
    pr('  %s   (block %s)\n', label, pac);
    pr('================================================================================\n');

    npar = numel(tok);
    contrib = zeros(H, npar); nm = cell(npar,1); hh = zeros(npar,1); mv = zeros(npar,1);
    for k = 1:npar
        hname = tok{k}{1}; vname = tok{k}{2}; lag = str2double(tok{k}{3});
        hk = pval(hname); hh(k) = hk;
        nm{k} = sprintf('%s(-%d)', vname, lag);
        if ~hasv(vname), continue; end
        x = gv(vname);
        xl = [zeros(lag,1); x(1:end-lag)];      % state_k(t-lag)
        contrib(:,k) = 100 * hk * xl;
        mv(k) = max(abs(100*x));                 % does eps_i move this state at all?
    end

    tot = sum(contrib,2);
    if hasv(peq)
        act = 100*gv(peq);
        pr('  reconstruction check: max|sum(contrib) - pac_expectation| = %.3e\n', max(abs(tot-act)));
    end
    [~,qp] = max(abs(tot));
    pr('  expectation peak %+.4f @Q%d\n\n', tot(qp), qp);

    % rank states by peak |contribution|
    pk = max(abs(contrib),[],1);
    [~,ord] = sort(pk,'descend');
    pr('  %-28s %12s %14s %12s %10s %10s\n','state','h_k','peak contrib','@Q','|state|max','share%%');
    for j = 1:min(npar,12)
        k = ord(j);
        [~,q] = max(abs(contrib(:,k)));
        pr('  %-28s %12.6f %+14.5f %12d %10.4f %9.1f\n', nm{k}, hh(k), contrib(q,k), q, mv(k), 100*pk(k)/max(pk));
    end
    nz = sum(mv < 1e-12);
    pr('\n  states the monetary shock NEVER moves (|state|max < 1e-12): %d of %d\n', nz, npar);
    for k = 1:npar
        if mv(k) < 1e-12, pr('      %-28s  h_k = %12.6f   -> contributes EXACTLY 0 to this IRF\n', nm{k}, hh(k)); end
    end

    if hasv(tgt)
        t2 = 100*gv(tgt); [~,qt] = max(abs(t2));
        pr('\n  target %s peak %+.4f @Q%d\n', tgt, t2(qt), qt);
    end
end

fclose(fid);
type(fullfile(OUTD, sprintf('results_hvec_decomp_R%d.txt',regime)));
end
