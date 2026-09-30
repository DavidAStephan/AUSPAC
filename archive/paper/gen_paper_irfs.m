% gen_paper_irfs.m — IRF peak table for the paper, from the PRODUCTION (REGIME=0 / VAR-backward)
% baseline (same T = -J0\Jm1 construction as gen_var_irfs.m). FIXES (2026-06-19): -DREGIME=0 (was
% solving the default HYBRID regime); values ->percent (x100, fraction-unit model); rate shocks
% (eps_i, eps_tp) at 100bp (sc=0.25/stdv), others at 1 s.d. Writes paper_irf_peaks.txt.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph

n = M_.endo_nbr; ne = M_.exo_nbr; ss = zeros(n,1);
g1 = full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
T = -(g1(:,n+1:2*n) \ g1(:,1:n)); R = -(g1(:,n+1:2*n) \ g1(:,3*n+1:3*n+ne));
stdv = sqrt(diag(M_.Sigma_e)); H = 40;
gidx = @(v) find(strcmp(M_.endo_names, v), 1);

fid = fopen('paper/paper_irf_peaks.txt','w');
fprintf(fid, 'AU-PAC IRF peaks — REGIME=0 production (VAR-backward); rate shocks @100bp, others @1 s.d.; %% deviation.\n');
shocks = {'eps_i','eps_q_us','eps_pcom','eps_pQ_nm','eps_g','eps_tp'};
lbl    = {'100bp monetary','foreign demand (1sd)','commodity (1sd)','cost-push (1sd)','govt spending (1sd)','100bp term premium'};
mode   = {'100bp','1sd','1sd','1sd','1sd','100bp'};
vars = {'ln_Q','yhat_au','pi_au','dln_c','ln_C','dln_ib','ln_IB','dln_ih','ln_IH','dln_n','ln_N','s_gap','i_10y','piQ','pi_w','pi_c'};
% UNITS FIX 2026-06-22: the model is two-class. FRACTION-class activity/FX vars (ln_*, yhat_au, dln_*, s_gap)
% are x100 to read as %; PERCENT-class rate/inflation vars are ALREADY %/q and must NOT be x100 (the old uniform
% x100 reported pi_au/i_10y/piQ ~100x too large). piQ additionally annualised (x4) to the paper's "ann pp" convention.
PCT  = {'pi_au','pi_w','pi_c','i_10y'};   % percent class -> x1 (%/q)
PCTA = {'piQ'};                            % percent class, annualised -> x4 (ann pp)
for s = 1:numel(shocks)
    j = find(strcmp(M_.exo_names, shocks{s}),1); if isempty(j), continue; end
    sc = strcmp(mode{s},'100bp')*(0.25/stdv(j)) + strcmp(mode{s},'1sd')*1.0;
    Y = zeros(n,H); Y(:,1)=R(:,j)*stdv(j)*sc; for t=2:H, Y(:,t)=T*Y(:,t-1); end
    fprintf(fid, '\n=== %s ===\n', lbl{s});
    for k = 1:numel(vars)
        iv = gidx(vars{k}); if isempty(iv), continue; end
        scl = 100; unit = '%';
        if any(strcmp(vars{k}, PCT)),  scl = 1; unit = '%/q'; end
        if any(strcmp(vars{k}, PCTA)), scl = 4; unit = 'ann pp'; end
        x = Y(iv,:)*scl; [mn,qi]=min(x); [mx,qm]=max(x);
        if abs(mn)>=abs(mx), fprintf(fid,'  %-10s  %+.4f %-6s Q%d\n', vars{k}, mn, unit, qi);
        else,                fprintf(fid,'  %-10s  %+.4f %-6s Q%d\n', vars{k}, mx, unit, qm); end
    end
end
fclose(fid);
fprintf('wrote paper_irf_peaks.txt (REGIME=0 production)\n');
