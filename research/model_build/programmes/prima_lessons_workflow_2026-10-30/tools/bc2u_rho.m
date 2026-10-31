function bc2u_rho(out)
% bc2u_rho -- row BC2.U Tier 0: the real rent level's own reversion speed (AR(2) on the de-trended level, dominant root), and the R393 law re-estimated with the
% anchor reading the reverting rent state L(t) = r*L(t-1) + dlog real rent, 1-lag and 3-lag. Data only, no model change. Token 'BC2U RHO: DONE'.
R = '/Users/davidstephan/Documents/AUSPAC/auspac'; addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; addpath(R); cd(fullfile(R,'blocks'));
fid = fopen(out,'w'); c = onCleanup(@() fclose(fid)); p = @(varargin) fprintf(fid, varargin{:});
db = dseries(fullfile('..','data','dbase_updated.mat')); N = numel(db.AU_PQ.data); d1 = db.dates(1);
T = auspac_cut(readtable(fullfile('..','..','data','house_price_q.csv')),'house_price_q.csv');
hq = year(datetime(T.date))*4 + floor((month(datetime(T.date))-1)/3); hv = log(T.ph_spliced(:));
tk = sscanf(char(d1),'%dQ%d'); t0 = tk(1)*4+tk(2)-1; pa = nan(N,1); for t=1:N, j=find(hq==t0+t-1,1); if ~isempty(j), pa(t)=hv(j); end, end
lpq = log(db.AU_PQ.data); ph = pa-lpq; rent = db.AU_PI_AU_RENT.data; f = find(isfinite(rent),1); lr = nan(N,1); lr(f)=0; for t=f+1:N, lr(t)=lr(t-1)+rent(t)/100; end
rl = lr-lpq; ix=(1:N)'; ok=isfinite(rl); bR=[ones(sum(ok),1) ix(ok)]\rl(ok); g=4*bR(2); rg = rl-[ones(N,1) ix]*bR;
uc = 4*(db.AU_I_LH.data-db.AU_PIBAR.data)/100 + 4*0.00718 - g; luc = log(uc); st = db.AU_TAU_STAMP_GAP.data; lz = find(isfinite(ph)&isfinite(rl)&isfinite(uc),1,'last');
alld = d1:(d1+N-1); yq = string(alld.strings); yq = yq(:); K1 = find(yq=="1995Q1",1); K = (K1:lz)'; yr = str2double(extractBefore(yq(K),'Q'));
function [b,tn,bic] = nw(Y,X), n=numel(Y); b=X\Y; e=Y-X*b; Q=inv(X'*X); S=(X.*e)'*(X.*e); for l=1:4, G=(X(l+1:end,:).*e(l+1:end))'*(X(1:end-l,:).*e(1:end-l)); S=S+(1-l/5)*(G+G'); end; tn=b./sqrt(diag(Q*S*Q*n/(n-size(X,2)))); bic=n*log(e'*e/n)+size(X,2)*log(n); end
for sp = 1:2, m = true(size(K)); if sp==2, m = ~(yr==2020|yr==2021); end; Km = K(m);
  [b,tn] = nw(rg(Km), [ones(numel(Km),1) rg(Km-1) rg(Km-2)]); rt = roots([1 -b(2) -b(3)]);
  p('real rent level AR(2), %s: a1 %+.4f (t %.2f) a2 %+.4f (t %.2f) | roots %s | sum %.4f | ADF-style t(sum-1) n/a\n', string(ternary(sp==1,'full','exCV')), b(2), tn(2), b(3), tn(3), mat2str(rt.',4), b(2)+b(3));
end
[b,tn] = nw(rg(K)-rg(K-1), [ones(numel(K),1) rg(K-1) rg(K-1)-rg(K-2)]); p('ECM form: level %+.4f (t %.2f), dlag %+.4f (t %.2f) | speed/(1-dlag) %.4f\n', b(2), tn(2), b(3), tn(3), -b(2)/(1-b(3)));
dr = [NaN; diff(rl)]; rr = (db.AU_I_GAP.data-db.AU_PI_GAP.data)/100; hd = db.AU_HD_GAP.data; dl = db.AU_DLN_PH.data;
pit = db.AU_PITAR_EFF.data; p('AU_PITAR_EFF over the sample: min %+.4f max %+.4f\n', min(pit(K)), max(pit(K)));
for u = 1:2
  if u == 1, ucx = uc; lab = 'U1 pie = PIBAR'; else, ucx = 4*(db.AU_I_LH.data - 0.625 - pit)/100 + 4*0.00718 - g; lab = 'U4 pie = the target (the model''s own mortgage gap)'; end
  lx = log(ucx); p('--- %s: uc %% min %.2f max %.2f launch %.2f\n', lab, 100*min(ucx(K)), 100*max(ucx(K)), 100*ucx(lz));
  r = 0.9718; L = nan(N,1); L(f) = 0; for t=f+1:N, L(t) = r*L(t-1)+(rl(t)-rl(t-1)); end
  z = ph - L + lx + 2*st; m0 = true(size(K));
  for nl = [1 3]
    for sp = 1:2, m = m0; if sp==2, m = ~(yr==2020|yr==2021); end; Km=K(m);
      X = ones(numel(Km),1); for l=1:nl, X=[X dl(Km-l)]; end %#ok<AGROW>
      X=[X rr(Km-1) hd(Km-1) z(Km-1)]; [b,tn,bic]=nw(dl(Km),X); j=nl+4;
      rho = b(2:nl+1); lam=b(j); a = zeros(1,nl+1); a(1) = 1+rho(1)+lam; for l=2:nl, a(l)=rho(l)-rho(l-1); end; a(nl+1)=-rho(nl);
      p('  %d lag %-5s lambda %+.4f t %.2f | rho %s | rr %+.3f (t %.2f) | HD %+.3f (t %.2f) | BIC %.2f | dominant %.4f half %.1f q\n', nl, char(string(ternary(sp==1,'full','exCV'))), lam, tn(j), mat2str(rho',3), b(nl+2), tn(nl+2), b(nl+3), tn(nl+3), bic, max(abs(roots([1 -a]))), log(.5)/log(max(abs(roots([1 -a])))));
    end
  end
end
p('BC2U RHO: DONE\n');
end
function o = ternary(c,a,b), if c, o=a; else, o=b; end, end
