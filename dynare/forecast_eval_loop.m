function [RM,RR,RA,CNT]=forecast_eval_loop(YP,UV,T,R,D2,oi,kv,t0set,covid,rho_af,Hset,Hmax,nv)
%FORECAST_EVAL_LOOP  Multi-horizon recursive pseudo-OOS evaluation loop. Promoted verbatim (D fix
% 2026-07-27) from forecast_backtest_mh.m's local function eval_loop, so the rho-sweep evidence
% script (d_rho_af_oos_sweep.m) provably uses the same recursion as the tracked CSV emitter. No
% logic edit -- body is character-for-character identical to the local function it replaces.
% rho_af is a per-call parameter (unchanged): callers pass forecast_cfg().rho_af for the production
% evaluation, 0 for the deliberate rho_af=0 sensitivity arm, and each grid point for the sweep.
    SEm=zeros(nv,Hmax,2); SEr=zeros(nv,Hmax,2); SEa=zeros(nv,Hmax,2); CNT=zeros(nv,Hmax,2);
    for o=t0set
        spl=[1, 2*(~ismember(o,covid))]; spl=spl(spl>0);
        aAR=zeros(nv,1); bAR=zeros(nv,1);
        for j=1:nv
            y=D2(kv(j),1:o).'; X=[ones(o-1,1) y(1:end-1)]; bb=X\y(2:end); aAR(j)=bb(1); bAR(j)=bb(2);
        end
        yf=YP(:,o); uvT=UV(:,o); far=D2(kv,o);
        for h=1:Hmax
            if o+h>size(D2,2), break; end
            yf=T*yf + R*(rho_af^h)*uvT;
            far=aAR + bAR.*far;
            for j=1:nv
                act=D2(kv(j),o+h); em=yf(oi(kv(j)))-act; er=D2(kv(j),o)-act; ea=far(j)-act;
                for s=spl
                    SEm(j,h,s)=SEm(j,h,s)+em^2; SEr(j,h,s)=SEr(j,h,s)+er^2;
                    SEa(j,h,s)=SEa(j,h,s)+ea^2; CNT(j,h,s)=CNT(j,h,s)+1;
                end
            end
        end
    end
    RM=sqrt(SEm./max(CNT,1)); RR=sqrt(SEr./max(CNT,1)); RA=sqrt(SEa./max(CNT,1));
end
