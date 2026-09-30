% extract_regime_irfs.m -- monetary (eps_i, 100bp tightening) IRF PATHS for the
% FR-BDF-style 2-panel "expectations" chart. Extracts ln_Q (output), yhat_au (output
% gap) and piQ (VA-price inflation) over H quarters for the regime in DYN_FLAGS.
% Units: ln_Q / yhat_au x100 (%, level/gap deviation); piQ x4 (annualized pp; piQ is
% already %/q -- NO x100). All scaled to a 100bp tightening (x 0.25/std_eps_i ~= 2.262,
% the manifest convention). Backward (VAR) -> manual T/R; forward (O2/MCE/MCE-PAC) -> oo_.irfs.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
flags   = getenv('DYN_FLAGS'); if isempty(flags),   flags='-DREGIME=0'; end
outfile = getenv('OUTFILE');   if isempty(outfile), outfile='paper/regime_irf.csv'; end
eval(['dynare au_pac.mod ' flags ' nograph']);

n=M_.endo_nbr; ne=M_.exo_nbr; H=81;
stdv=sqrt(diag(M_.Sigma_e));
j=find(strcmp(M_.exo_names,'eps_i'),1);
sc=0.25/stdv(j);                       % 1-std -> 100bp
use_irfs = isfield(oo_,'irfs') && ~isempty(fieldnames(oo_.irfs));
% GUARD (2026-06-22): T=-(J0\Jm1) DROPS the lead block (g1 cols 2n+1:3n) -> exact ONLY for a backward
% model (maximum_lead==0). For a forward regime whose decision rule failed to solve (oo_.irfs empty /
% ghx empty|NaN) this fallback silently zeroes the forward jumpers and emits a MYOPIC IRF posing as
% model-consistent (the regime_irf_MCE.csv bug). Refuse it -- run check_bk.m to diagnose BK/SS.
if M_.maximum_lead > 0 && ~use_irfs
    has_ghx = isfield(oo_,'dr') && isfield(oo_.dr,'ghx') && ~isempty(oo_.dr.ghx) && all(isfinite(oo_.dr.ghx(:)));
    error('%s: forward regime (maximum_lead=%d) has NO valid forward solution (oo_.irfs empty, ghx finite=%d). Refusing the lead-dropping backward T/R fallback. Run check_bk.m to diagnose BK/SS.', mfilename, M_.maximum_lead, has_ghx);
end
Y=[];
if ~use_irfs
    ss=zeros(n,1);
    g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
            M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
    T=-(J0\Jm1); R=-(J0\Jexo);
    Y=zeros(n,H); Y(:,1)=R(:,j)*stdv(j); for t=2:H, Y(:,t)=T*Y(:,t-1); end
end

lnQ = getpath('ln_Q',   use_irfs, oo_, Y, M_, H) * 100 * sc;
yh  = getpath('yhat_au',use_irfs, oo_, Y, M_, H) * 100 * sc;
piQ = getpath('piQ',    use_irfs, oo_, Y, M_, H) * 4   * sc;   % annualized pp

fid=fopen(outfile,'w');
fprintf(fid,'quarter,lnQ_pct,yhat_au_pct,piQ_ann_pp\n');
for t=1:H, fprintf(fid,'%d,%.6f,%.6f,%.6f\n', t, lnQ(t), yh(t), piQ(t)); end
fclose(fid);
if use_irfs, soln='forward oo_.irfs'; else, soln='backward T/R'; end
fprintf('WROTE %s  (%s; solution=%s; sc=%.4f)\n', outfile, flags, soln, sc);

function s = getpath(name, use_irfs, oo_, Y, M_, H)
    if use_irfs
        fn=[name '_eps_i'];
        if isfield(oo_.irfs,fn), s=oo_.irfs.(fn)(:).'; else, s=zeros(1,H); end
        if numel(s)<H, s(end+1:H)=s(end); end
        s=s(1:H);
    else
        ii=find(strcmp(M_.endo_names,name),1);
        if isempty(ii), s=zeros(1,H); else, s=Y(ii,1:H); end
    end
end
