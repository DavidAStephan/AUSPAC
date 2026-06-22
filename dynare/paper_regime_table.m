% paper_regime_table.m -- regenerate Tables 7.3.1 / 7.3.2: 100bp monetary IRF peaks by regime.
% Loops the THREE expectation versions of the SAME au_pac.mod; quantities x100, pi x1.
% (Post-2026-06-14 taxonomy: VAR / full-MCE / HYBRID[financial-forward]. The old O2 and MCE-PAC(R2)
%  configs are retired -- PVMODE is now derived from REGIME, see au_pac.mod header.)
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
CFG = { 'VAR (production)',        '-DREGIME=0'; ...
        'Full MCE (all forward)',  '-DREGIME=1'; ...
        'HYBRID (financial fwd)',  '-DREGIME=2' };
VARS = {'yhat_au',100; 'dln_c',100; 'dln_ib',100; 'dln_ih',100; 'dln_n',100; 's_gap',100; 'pi_au',1; 'nfa_gdp',100};
OUT = {};
for c = 1:size(CFG,1)
    clear oo_ M_
    eval(['dynare au_pac.mod ' CFG{c,2} ' nograph']);
    n = M_.endo_nbr; ne = M_.exo_nbr;
    stdv = sqrt(diag(M_.Sigma_e));
    ji = find(strcmp(M_.exo_names,'eps_i'),1);
    sc = 0.25/stdv(ji);
    use_irfs = isfield(oo_,'irfs') && ~isempty(fieldnames(oo_.irfs));
    % GUARD (2026-06-22): T=-(J0\Jm1) DROPS the lead block (g1 cols 2n+1:3n) -> exact ONLY for a backward
    % model (maximum_lead==0). For a forward regime whose decision rule failed to solve (oo_.irfs empty /
    % ghx empty|NaN) this fallback silently zeroes the forward jumpers and emits a MYOPIC IRF posing as
    % model-consistent (the regime_irf_MCE.csv bug). Refuse it -- a paper table must never quote it.
    if M_.maximum_lead > 0 && ~use_irfs
        has_ghx = isfield(oo_,'dr') && isfield(oo_.dr,'ghx') && ~isempty(oo_.dr.ghx) && all(isfinite(oo_.dr.ghx(:)));
        error('%s: regime "%s" (maximum_lead=%d) has NO valid forward solution (oo_.irfs empty, ghx finite=%d). Refusing the lead-dropping backward T/R fallback. Run check_bk.m to diagnose BK/SS.', mfilename, CFG{c,1}, M_.maximum_lead, has_ghx);
    end
    if ~use_irfs
        ys = oo_.dr.ys;
        g1 = full(au_pac.dynamic_g1(repmat(ys,3,1), zeros(1,ne), M_.params, ys, ...
                M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
        J0 = g1(:,n+1:2*n); T = -(J0 \ g1(:,1:n)); R = -(J0 \ g1(:,3*n+1:3*n+ne));
        H = 200; Y = zeros(n,H); Y(:,1) = R(:,ji)*stdv(ji)*sc;
        for t = 2:H, Y(:,t) = T*Y(:,t-1); end
    end
    line = sprintf('%-18s |', CFG{c,1});
    for v = 1:size(VARS,1)
        if use_irfs
            fn = [VARS{v,1} '_eps_i'];
            if isfield(oo_.irfs, fn), s = oo_.irfs.(fn)*sc; else, s = []; end
        else
            r = find(strcmp(M_.endo_names, VARS{v,1}),1);
            if isempty(r), s = []; else, s = Y(r,:); end
        end
        if isempty(s), line = [line sprintf(' %18s','--')]; continue; end
        [~,q] = max(abs(s));
        line = [line sprintf(' %+10.4f@Q%-3d', s(q)*VARS{v,2}, q)]; %#ok<AGROW>
    end
    if isfield(oo_.dr,'eigval')
        ev = oo_.dr.eigval; ev = ev(isfinite(ev));
        line = [line sprintf('  nexp=%d maxeig=%.4f', sum(abs(ev)>1+1e-9), max(abs(ev)))]; %#ok<AGROW>
    else
        line = [line '  (backward)']; %#ok<AGROW>
    end
    OUT{end+1} = line; %#ok<AGROW>
end
fprintf('\n===== 100bp monetary IRF by regime (quantities x100 %%, pi x1 %%/q) =====\n');
fprintf('%-18s |', 'config');
for v = 1:size(VARS,1), fprintf(' %14s', VARS{v,1}); end
fprintf('\n');
for c = 1:numel(OUT), fprintf('%s\n', OUT{c}); end
fid = fopen('paper_regime_table.txt','w');
for c = 1:numel(OUT), fprintf(fid, '%s\n', OUT{c}); end
fclose(fid);
