function [pq, pl, res] = h2b_dwelling_overlay(pq, pl, pw, rho, phi, d0, d1, dbase, mk)
% ⭐ ROW R426 (ruling R426, register §1.-1157): the law is relative to the market VA price, AU_PI_Q_DW = m + rho*(AU_PI_Q_DW(-1) - m(-1)) + phi*AU_PIW_GAP + res, with
% m = diff(AU_PQ_NM_CYC) on history, passed in by the caller (pdw_market.m; pprod is the pilot's workspace handle, so the caller builds it). [superseded 2026-11-08, R426] res = data - (rho*pq(t-1) + phi*pw(t)).
% h2b_dwelling_overlay -- ROW SP.H2b (register §1.-926, PREREG_SP_H2b.md): the dwellings VA deflator's DATA overlay, shared by dwelling_deflator.m
% (pilot 7a) and dwelling.m (its rebuild), so control 2.3b-C2 still compares two builds with their own coefficient reads. On history
% dAU_P_STAR_L + dAU_PTREND_L = AU_PIBAR + AU_PITAR_DEV (ROW DV: AU_P_STAR_L reaches AU_VN_DW through AU_PADJ_DW on history only), so the dwellings VA inflation is AU_PI_Q_DW + AU_PIBAR (+ AU_PITAR_DEV, zero on history):
% AU_PI_Q_DW = 100*dlog defl_dwellings - AU_PIBAR - AU_PITAR_DEV, the level re-accumulates, res = data minus the law on data lags.
T = auspac_cut(readtable(fullfile(fileparts(mfilename('fullpath')), '..', '..', 'data', 'au_industry_deflators_q.csv'), 'TextType', 'string'), ...
               'au_industry_deflators_q.csv');
k = str2double(extractBefore(T.date, 'Q'))*4 + str2double(extractAfter(T.date, 'Q')) - 1;
q1 = sscanf(char(dbase.dates(1)), '%dQ%d'); kr = q1(1)*4 + q1(2) - 1 + (0:dbase.nobs-1)';
lv = arrayfun(@(kk) h2a_pick(T.defl_dwellings, k, kk), kr);
dat = [NaN; 100*diff(log(lv))] - dbase.AU_PIBAR.data - dbase.AU_PITAR_DEV.data;
res = zeros(size(pq)); mkl = mk; mkl(~isfinite(mkl)) = 0;   % the lag before the market series starts is the zero seed, as pq's
for t = max(d0, 2):d1
    assert(isfinite(dat(t)), 'h2b_dwelling_overlay: the dwellings VA deflator (or AU_PIBAR) is missing at %s, inside the law''s range', char(dbase.dates(t)));
    assert(isfinite(mk(t)), 'h2b_dwelling_overlay ROW R426: the market VA inflation is missing at %s, inside the law''s range', char(dbase.dates(t)));
    res(t) = dat(t) - (mk(t) + rho*(pq(t-1) - mkl(t-1)) + phi*pw(t));
    pq(t) = dat(t); pl(t) = pl(t-1) + pq(t);
end
end
