% extract_o2_table75.m -- UNITS-FIXED 1-std IRF peaks for the HYBRID-vs-VAR Table 7.5.1.
% (NB filename is legacy: "O2" = the retired selective-MCE; the forward config is now the
%  financial-forward HYBRID, -DREGIME=2. See au_pac.mod header for the 3-version taxonomy.)
% s_gap is a real-quantity gap (log-dev) -> x100 to read as %; pi_au is ALREADY a rate
% in %/q -> x1 (the old compare_irf.m multiplied EVERY row by 100, inflating the
% inflation column ~x100 -- that is the artifact this script fixes).
% Run once per config via DYN_FLAGS; writes a table to OUTFILE.
%   DYN_FLAGS="-DREGIME=0"   (VAR / production)
%   DYN_FLAGS="-DREGIME=2"   (HYBRID: financial markets forward)
%   DYN_FLAGS="-DREGIME=1"   (full-MCE benchmark)
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
flags = getenv('DYN_FLAGS'); if isempty(flags), flags = '-DREGIME=0'; end
outfile = getenv('OUTFILE'); if isempty(outfile), outfile = 'paper/o2_table75.txt'; end
eval(['dynare au_pac.mod ' flags ' nograph']);

n = M_.endo_nbr; ne = M_.exo_nbr;
SHOCKS = {'eps_g','eps_q','eps_wdr','eps_i'};
LABELS = {'Government spending','AU demand','World demand','Monetary'};
VARS   = {'s_gap','pi_au'};
SCALE  = [100, 1];   % s_gap (quantity) x100 -> %% ; pi_au (rate) x1 -> %%/q
H = 200;

use_irfs = isfield(oo_,'irfs') && ~isempty(fieldnames(oo_.irfs));
if ~use_irfs
    ss = zeros(n,1);
    g1 = full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
            M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jexo=g1(:,3*n+1:3*n+ne);
    T = -(J0\Jm1); R = -(J0\Jexo);
end
stdv = sqrt(diag(M_.Sigma_e));
vidx = @(v) find(strcmp(M_.endo_names,v),1);
sidx = @(s) find(strcmp(M_.exo_names,s),1);

fid = fopen(outfile,'w');
fprintf(fid, 'config: %s   (solution: %s)\n', flags, ternary(use_irfs,'forward oo_.irfs','backward T/R'));
fprintf(fid, '%-22s %16s %16s\n', 'shock', 's_gap(%) @Q', 'pi_au(%/q) @Q');
for si=1:numel(SHOCKS)
    sh = SHOCKS{si}; j = sidx(sh);
    if isempty(j), fprintf(fid,'%-22s  (shock not in model)\n', LABELS{si}); continue; end
    if ~use_irfs
        Y = zeros(n,H); Y(:,1)=R(:,j)*stdv(j); for t=2:H, Y(:,t)=T*Y(:,t-1); end
    end
    fprintf(fid, '%-22s', LABELS{si});
    for vi=1:numel(VARS)
        v = VARS{vi};
        if use_irfs
            fn = [v '_' sh];
            if isfield(oo_.irfs,fn), series = oo_.irfs.(fn); else, series = []; end
        else
            ii = vidx(v); if isempty(ii), series=[]; else, series = Y(ii,:); end
        end
        if isempty(series), fprintf(fid,'%16s','--');
        else, [~,q]=max(abs(series)); fprintf(fid,'%+12.5f@%3d', series(q)*SCALE(vi), q); end
    end
    fprintf(fid, '\n');
end
fclose(fid);
fprintf('WROTE %s\n', outfile);

function out = ternary(c,a,b), if c, out=a; else, out=b; end, end
