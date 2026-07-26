% Final-verifier scratch: is the K5 "rho=0.90" verdict driven by the impact response
% or by the h=6-9 secondary bump? Refit b_h = b0*rho^h on nested windows, same
% inverse-HAC-variance weights the estimator used. 1993Q2+ sub-sample, rho_hat variant.
b  = [0.1838 0.1928 0.0366 -0.0195 -0.0150 0.0300 0.0465 0.0926 0.0261 0.0796 0.0369 0.0068 0.0437];
se = [0.0835 0.0845 0.0760  0.1085  0.0992 0.0700 0.0545 0.0547 0.0419 0.0450 0.0473 0.0559 0.0646];
h  = 0:12;  w = 1./se.^2;
fitw = @(idx) deal_fit(b(idx), w(idx), h(idx));
for Hmax = [2 3 4 6 8 12]
    idx = h <= Hmax;
    [b0,rho,~] = deal_fit(b(idx), w(idx), h(idx));
    if rho>0.85, tag="  <-- K5 FIRES"; else, tag="  (K5 does not fire)"; end
    fprintf("window h=0..%-2d : b0=%.4f  rho_implied=%.4f%s\n", Hmax, b0, rho, tag);
end
function [b0,rho,ssr] = deal_fit(b,w,h)
    best=inf; b0=NaN; rho=NaN;
    for r = 0.01:0.005:0.99
        x = r.^h;  a = sum(w.*x.*b)/sum(w.*x.^2);   % weighted LS on scale
        s = sum(w.*(b - a*x).^2);
        if s < best, best=s; b0=a; rho=r; end
    end
    ssr=best;
end
