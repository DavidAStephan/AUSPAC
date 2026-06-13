% rho_ynm_experiment.m -- does restoring rho_ynm 0.30 -> 0.6959 (its design value =
% belief lambda_q) un-mute the monetary output gap WITHOUT re-breaking the non-monetary
% shocks? Replicates check_bk_var.m's gate (bounded transition + monetary-IRF band +
% NONMON non-monetary coverage) at both rho_ynm values, via param-override + re-solve
% (the SS is 0 for any rho_ynm in the gap law, so no recompile/regen is needed).
% Run: matlab -sd dynare -batch "rho_ynm_experiment"
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph

n = M_.endo_nbr; ne = M_.exo_nbr;
ys = oo_.dr.ys;
pidx = find(strcmp(M_.param_names,'rho_ynm'),1);
vix  = @(v) find(strcmp(M_.endo_names,v),1);
six  = @(s) find(strcmp(M_.exo_names,s),1);
stdv = sqrt(diag(M_.Sigma_e));
ji   = six('eps_i'); sc = 0.25/stdv(ji);
% non-monetary shocks at economic scale (exact check_bk_var.m S2.0 set)
NM = {'eps_g',0.01; 'eps_pcom',10.0; 'eps_q',0.01; 'eps_q_us',0.01; 'eps_wdr',0.01};
yhat_band = 2.0; sgap_band = 6.0; frev = 0.10;

fid = fopen('rho_ynm_experiment_report.txt','w');
P = @(varargin) fprintf(fid, varargin{:});
P('================ rho_ynm EXPERIMENT (REGIME=0 gate at two rho_ynm values) ================\n');
P('belief lambda_q = %.4f ; baseline realized rho_ynm = %.4f\n\n', M_.params(find(strcmp(M_.param_names,'lambda_q'),1)), M_.params(pidx));

for rho = [0.30, 0.6959]
    pp = M_.params; pp(pidx) = rho;
    g1 = full(au_pac.dynamic_g1(repmat(ys,3,1), zeros(1,ne), pp, ys, ...
            M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    Jm1=g1(:,1:n); J0=g1(:,n+1:2*n); Jp1=g1(:,2*n+1:3*n); Jexo=g1(:,3*n+1:3*n+ne);
    T=-(J0\Jm1); R=-(J0\Jexo);
    maxeig = max(abs(eig(T)));
    back_ok = max(abs(Jp1(:))) < 1e-10;
    eig_ok  = maxeig <= 1 + 1e-6;

    % --- monetary 100bp ---
    H=200; Y=zeros(n,H); Y(:,1)=R(:,ji)*stdv(ji)*sc; for t=2:H, Y(:,t)=T*Y(:,t-1); end
    yhat=Y(vix('yhat_au'),:)*100; lnQ=Y(vix('ln_Q'),:)*100; sgap=Y(vix('s_gap'),:)*100;
    [yp,yq]=max(abs(yhat)); [lp,lq]=max(abs(lnQ)); [sp,sq]=max(abs(sgap));
    yhat_pk=yhat(yq); lnQ_pk=lnQ(lq); sgap_pk=sgap(sq);
    Wrev=40; yp_early=max(abs(yhat(1:Wrev)));
    mon_rev = abs(yhat(end)) < frev*yp_early;
    mon_irf_ok = abs(yhat_pk)<2.0 && abs(sgap_pk)<5.0;

    % --- non-monetary at economic scale ---
    Hn=400; nonmon_ok=true; nmlines={};
    for k=1:size(NM,1)
        jk=six(NM{k,1}); tgt=NM{k,2};
        Yk=zeros(n,Hn); Yk(:,1)=R(:,jk)*tgt; for t=2:Hn, Yk(:,t)=T*Yk(:,t-1); end
        for g={'yhat_au','s_gap'}
            band = sgap_band; if strcmp(g{1},'yhat_au'), band=yhat_band; end
            s=Yk(vix(g{1}),:)*100; [pk,pq]=max(abs(s)); endv=s(end);
            mag_ok = pk<band; rev=(pk<1e-9)||(abs(endv)<frev*pk); ok=mag_ok&&rev;
            nonmon_ok = nonmon_ok && ok;
            nmlines{end+1}=sprintf('     %-9s(x%5.2f)->%-7s peak %+9.3f%% @Q%-3d end %+8.3f%%  mag<%.0f=%d rev=%d', ...
                NM{k,1}, tgt, g{1}, s(pq), pq, endv, band, mag_ok, rev);
        end
    end
    gate = back_ok && eig_ok && mon_irf_ok && mon_rev && nonmon_ok;

    P('====== rho_ynm = %.4f ======\n', rho);
    P('  max|eig(T)| = %.6f   [bounded <=1: %d]\n', maxeig, eig_ok);
    P('  MONETARY 100bp: yhat_au peak %+.4f%% @Q%d ; ln_Q peak %+.4f%% @Q%d ; s_gap peak %+.4f%% @Q%d ; revert=%d ; irf_band=%d\n', ...
        yhat_pk, yq, lnQ_pk, lq, sgap_pk, sq, mon_rev, mon_irf_ok);
    P('  NON-MONETARY (economic scale, bands yhat<2%%, s_gap<6%%):\n');
    for ii=1:numel(nmlines), P('%s\n', nmlines{ii}); end
    P('  nonmon_ok=%d\n', nonmon_ok);
    P('  >>> GATE: %s  (backward=%d eig=%d mon_irf=%d mon_rev=%d nonmon=%d)\n\n', ...
        ternary(gate,'PASS','FAIL'), back_ok, eig_ok, mon_irf_ok, mon_rev, nonmon_ok);
end
fclose(fid);
type('rho_ynm_experiment_report.txt');
function out=ternary(c,a,b), if c, out=a; else, out=b; end, end
