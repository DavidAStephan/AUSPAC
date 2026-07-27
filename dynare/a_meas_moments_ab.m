% a_meas_moments_ab.m -- isolates WHY check_moments_report.txt moves after the eps_u_meas fix.
% Runs check_moments' exact simulation TWICE off the SAME compiled model: (A) pre-fix emulation
% (ne=92: R(:,1:92), first 92 stderrs, randn(92,1) -- bit-exact reproduction of the old code path,
% since T and R(:,1:92) are proven identical) and (B) post-fix (ne=93). Both against the SAME
% current estimation_data.mat, so the data column is held fixed.
% Run: /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "a_meas_moments_ab"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
HERE='/Users/davidstephan/Documents/AUSPAC/dynare'; cd(HERE);
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall;
n=M_.endo_nbr; ne=M_.exo_nbr; ys=oo_.dr.ys;
g1=full(au_pac.dynamic_g1(repmat(ys,3,1), zeros(1,ne), M_.params, ys, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
J0=g1(:,n+1:2*n); T=-(J0\g1(:,1:n)); R=-(J0\g1(:,3*n+1:3*n+ne));
sd=sqrt(diag(M_.Sigma_e));
N=22000; burn=2000;
sim=@(Rx,sdx,nx) do_sim(T,Rx,sdx,nx,n,N,burn);
A=sim(R(:,1:ne-1), sd(1:ne-1), ne-1);   % pre-fix emulation
B=sim(R,           sd,         ne);     % post-fix
D=load('estimation_data.mat');
gv=@(v) find(strcmp(M_.endo_names,v),1);
rows={'yhat_au',100;'dln_c',100;'dln_ib',100;'pi_au',1;'pi_w',1;'i_au',1;'i_10y',1;'yhat_us',100;'s_gap',100;'u_meas_rep',1};
b={}; b{end+1}='=== check_moments A/B: pre-fix emulation (ne=92) vs post-fix (ne=93), same compiled T,R ===';
b{end+1}='T and R(:,1:92) are bit-identical across the fix, so ANY move below is the randn(ne,1) STREAM,';
b{end+1}='not a change in model dynamics -- except for u_meas_rep, which genuinely gains the new shock.';
b{end+1}=sprintf('%-12s %10s %10s %10s   %s','var','sim ne=92','sim ne=93','ratio','note');
for k=1:size(rows,1)
    r=gv(rows{k,1}); if isempty(r), continue; end
    a=std(A(r,:))*rows{k,2}; c=std(B(r,:))*rows{k,2};
    nt=''; if strcmp(rows{k,1},'u_meas_rep'), nt='<-- genuinely gains eps_u_meas'; end
    b{end+1}=sprintf('%-12s %10.4f %10.4f %10.4f   %s', rows{k,1}, a, c, c/max(a,1e-12), nt);
end
b{end+1}=sprintf('data sd(u_meas_rep) = %.4f pp (estimation_data.mat, ABS 6202 minus HP(1e5))', std(D.u_meas_rep));
fid=fopen('a_meas_moments_ab.txt','w'); fprintf(fid,'%s\n',b{:}); fclose(fid);
fprintf('%s\n',b{:});

function acc=do_sim(T,R,sd,nx,n,N,burn)
    rng(20260611,'twister'); S=diag(sd); Y=zeros(n,1); acc=zeros(n,N-burn);
    for tt=1:N
        Y=T*Y+R*(S*randn(nx,1));
        if tt>burn, acc(:,tt-burn)=Y; end
    end
end
