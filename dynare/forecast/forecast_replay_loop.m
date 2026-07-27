function [YP,UV]=forecast_replay_loop(T,R,B,oi,ci,D2,ne,Tn)
%FORECAST_REPLAY_LOOP  Residual-replay state/shock reconstruction. Promoted verbatim (D fix
% 2026-07-27) from forecast_backtest_mh.m's local function replay_loop, so the rho-sweep evidence
% script (d_rho_af_oos_sweep.m) provably uses the same recursion as the tracked CSV emitter. No
% logic edit -- body is character-for-character identical to the local function it replaces.
    n=size(T,1); YP=zeros(n,Tn); UV=zeros(ne,Tn); yp=zeros(n,1);
    for t=1:Tn
        u=B\(D2(:,t)-T(oi,:)*yp); uv=zeros(ne,1); uv(ci)=u;
        yp=T*yp+R*uv; YP(:,t)=yp; UV(:,t)=uv;
    end
end
