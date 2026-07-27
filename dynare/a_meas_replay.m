function [UV,YP,y0] = a_meas_replay(T,R,oi,ci,D2,n,ne,Tn)
%A_MEAS_REPLAY  Bare residual-replay loop (same recursion as run_forecast.m:63-67).
    B=R(oi,ci); yp=zeros(n,1); UV=zeros(ne,Tn); YP=zeros(n,Tn);
    for t=1:Tn
        u=B\(D2(:,t)-T(oi,:)*yp); uv=zeros(ne,1); uv(ci)=u;
        yp=T*yp+R*uv; UV(:,t)=uv; YP(:,t)=yp;
    end
    y0=yp;
end
