% diag_phase3_spectral.m -- Phase 3 load-bearing check (ECB-MC rebuild).
% In the REGIME=0 backward transition T = -J0\Jm1, separate the genuine I(1) TREND unit roots
% (potential/level accumulators -> |eig|=1 BY DESIGN) from any BEHAVIOURAL GAP mode sitting at/near 1
% (a relocated resonance the max|eig(T)|<=1 gate alone CANNOT see). Reports, for every |eig|>=0.995,
% the dominant variable loadings of its eigenvector, classified TREND vs GAP.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph
n=M_.endo_nbr; ne=M_.exo_nbr; ss=zeros(n,1);
g1=full(au_pac.dynamic_g1(repmat(ss,3,1),zeros(1,ne),M_.params,ss,...
   M_.dynamic_g1_sparse_rowval,M_.dynamic_g1_sparse_colval,M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n);
T=-(J0\Jm1);
[V,D]=eig(T); lam=diag(D); al=abs(lam);
nm=M_.endo_names;
% classify a variable name as TREND (I(1) level/accumulator) or GAP (behavioural/stationary)
isTrend=@(s) ~isempty(regexp(s,'^(ln_|p_|pcm_|e_level|de_level)','once')) ...
            || ~isempty(regexp(s,'(_level|_star|nfa_gdp|ln_Q_div|ln_QN|ln_K)$','once')) ...
            || any(strcmp(s,{'nfa_gdp','ln_G','ln_P','ln_N','ln_K','e_level','de_level'}));
fprintf('\n max|eig(T)| = %.6f ; modes with |eig|>=0.995:\n', max(al));
[~,ord]=sort(al,'descend');
nGapAt1=0; maxGap=0; maxGapName='';
fprintf(' %8s | %-58s | class\n','|eig|','top-3 variable loadings (|eigvec component|)');
for ii=ord'
  if al(ii) < 0.995, break; end
  v=abs(V(:,ii)); [vs,vi]=sort(v,'descend');
  top = arrayfun(@(k) sprintf('%s(%.2f)', nm{vi(k)}, vs(k)/vs(1)), 1:3, 'uni',0);
  topname=nm{vi(1)};
  cls = 'TREND'; if ~isTrend(topname), cls='*** GAP ***'; end
  % a mode is "behavioural at 1" if its top loading is a gap and |eig|~1
  if strcmp(cls,'*** GAP ***')
    if al(ii) > maxGap, maxGap=al(ii); maxGapName=topname; end
    if al(ii) >= 0.999, nGapAt1=nGapAt1+1; end
  end
  fprintf(' %8.5f | %-58s | %s\n', al(ii), strjoin(top,' '), cls);
end
fprintf('\n VERDICT: #behavioural-GAP modes at |eig|>=0.999 = %d (want 0)\n', nGapAt1);
fprintf('          largest GAP-led |eig| = %.5f (%s) -- the behavioural spectral radius\n', maxGap, maxGapName);
fprintf('          (if largest GAP-led |eig| < 1 strictly, the relocated resonance is bounded -> Phase 3 OK)\n');
fprintf('===============================================================================\n');
