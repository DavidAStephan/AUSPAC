function [Am, V] = forecast_fan_var(T, R, ci, sd, rho, H)
%FORECAST_FAN_VAR  Analytic loadings and variance of the fan's deviation from the baseline.
% Persistent add-factor on the CONTROLLED block only (uncontrolled shocks have uT=0 identically,
% so they are genuine i.i.d. innovations). rho=0 collapses to the i.i.d. form T^m*R*diag(sd).
%   Am{m+1} = loading of d_s on Z_{s-m};  V{s} = Var(d_s) = sum_{m=0}^{s-1} Am{m+1}*Am{m+1}'.
    n = size(T,1); ne = size(R,2);
    Rc = zeros(n,ne); Rc(:,ci) = R(:,ci);      % controlled columns
    Rx = R; Rx(:,ci) = 0;                      % uncontrolled columns
    S  = diag(sd);
    Am = cell(H,1);
    Am{1} = Rc*S + Rx*S;                       % == R*S : the two forms share A_0 (h=1 identity)
    for m = 1:H-1
        Am{m+1} = T*Am{m} + (rho^m)*(Rc*S);
    end
    V = cell(H,1); acc = zeros(n,n);
    for s = 1:H
        acc = acc + Am{s}*Am{s}.';
        V{s} = acc;
    end
end
