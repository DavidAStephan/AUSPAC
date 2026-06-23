% diag_termstruct.m -- per-regime monetary (100bp eps_i) IRF PATHS for the
% rate / term-structure / FX / nominal block, to test whether the term structure
% (i_10y) and FX are realistic in each regime. Backward (VAR) -> T/R; forward -> oo_.irfs.
% Also: backward-regime stochastic std of i_10y / i_au / s_gap (term-structure realism).
% Run: DYN_FLAGS=-DREGIME=N /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch diag_termstruct
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
flags = getenv('DYN_FLAGS'); if isempty(flags), flags='-DREGIME=0'; end
eval(['dynare au_pac.mod ' flags ' nograph nolog']);

n=M_.endo_nbr; ne=M_.exo_nbr; H=80;
stdv=sqrt(diag(M_.Sigma_e));
j=find(strcmp(M_.exo_names,'eps_i'),1);
sc=0.25/stdv(j);                       % 1-std -> 100bp
use_irfs = isfield(oo_,'irfs') && ~isempty(fieldnames(oo_.irfs));

% backward state space (also used for std sim)
ss=oo_.dr.ys;
g1=full(au_pac.dynamic_g1(repmat(ss,3,1), zeros(1,ne), M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jp1=g1(:,2*n+1:3*n); Jexo=g1(:,3*n+1:3*n+ne);
is_backward = max(abs(Jp1(:)))<1e-10;

Y=[];
if ~use_irfs
    T=-(J0\Jm1); R=-(J0\Jexo);
    Y=zeros(n,H); Y(:,1)=R(:,j)*stdv(j); for t=2:H, Y(:,t)=T*Y(:,t-1); end
end

% per-var IRF, scaled to 100bp. rates/inflation are percent-class (no x100); annualize inflation x4.
gp = @(name) getpath(name, use_irfs, oo_, Y, M_, H);
vars = {'i_au',1,1; 'i_10y',1,1; 's_gap',100,1; 'pi_au',1,4; 'pi_w',1,4; 'yhat_au',100,1; ...
        'piQ',1,4; 'u_gap',100,1; 'b_i_gap',1,1};
fprintf('\n===== REGIME flags=%s  use_irfs=%d backward=%d =====\n', flags, use_irfs, is_backward);
fprintf('100bp eps_i IRF paths (scaled x%.4f). rates/infl percent-class; infl annualized x4.\n', sc);
fprintf('%-9s %9s %9s %9s %9s %9s %9s %9s\n','var','impact','Q2','Q4','Q8','Q12','Q20','peak');
for v=1:size(vars,1)
    nm=vars{v,1}; cls=vars{v,2}; ann=vars{v,3};
    ii=find(strcmp(M_.endo_names,nm),1);
    if isempty(ii), fprintf('%-9s  (absent)\n',nm); continue; end
    s = gp(nm)*cls*ann*sc;
    [~,pk]=max(abs(s));
    fprintf('%-9s %9.4f %9.4f %9.4f %9.4f %9.4f %9.4f %9.4f\n', nm, s(1),s(2),s(4),s(8),s(12),s(20), s(pk));
end

% --- term-structure realism: ratio of i_10y impact to i_au impact (a persistent shock -> big long rate) ---
i_au_p = gp('i_au')*sc; i_10y_p = gp('i_10y')*sc;
fprintf('\nTERM-STRUCTURE: i_au impact=%.4f  i_10y impact=%.4f  ratio i_10y/i_au=%.3f (realistic: persistent rate -> sizable long rate)\n', ...
    i_au_p(1), i_10y_p(1), i_10y_p(1)/i_au_p(1));

% --- backward-regime stochastic std (term-structure realism vs data) ---
if is_backward
    T=-(J0\Jm1); R=-(J0\Jexo);
    rng_state = 12345; randn('seed',rng_state);
    Tsim=40000; Ysim=zeros(n,Tsim);
    E=zeros(ne,Tsim); for kk=1:ne, E(kk,:)=randn(1,Tsim)*stdv(kk); end
    for t=2:Tsim, Ysim(:,t)=T*Ysim(:,t-1)+R*E(:,t); end
    burn=2000;
    sd=@(nm) std(Ysim(find(strcmp(M_.endo_names,nm),1),burn:end));
    fprintf('\nBACKWARD STOCH STD (sim): i_au=%.4f  i_10y=%.4f  s_gap(x100)=%.4f  pi_au=%.4f  pi_w=%.4f\n', ...
        sd('i_au'), sd('i_10y'), sd('s_gap')*100, sd('pi_au'), sd('pi_w'));
    fprintf('  i_10y/i_au std ratio = %.3f (data i_10y/i_au ~ 0.8-1.0; VAR tame ~0.26 noted in check_moments)\n', sd('i_10y')/sd('i_au'));
end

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
