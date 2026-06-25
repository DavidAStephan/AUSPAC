% estimate_pcom_meanrev.m -- mean-reversion speed of the REAL world commodity price LEVEL
% -> lambda_pcom (the EC speed of pcom_level toward its trend pcom_bar). Uses RBA i02 US$ ICP (world price).
absdir = fullfile(fileparts(mfilename('fullpath')),'..','abs_rba');
Ti = readtable(fullfile(absdir,'rba_i02_commodity.xlsx'),'Sheet','Data','VariableNamingRule','preserve');
[d,pc] = coerce(Ti{:,1}, Ti{:,4});                 % col4 = US$/world (GRCPAIUSD)
[qd,qpc] = qavg(d,pc); x = log(qpc); n=numel(x);
fprintf('sample n=%d (%s .. %s)\n', n, datestr(qd(1),'yyyyQQ'), datestr(qd(end),'yyyyQQ'));
% (A) AR(1) on the log level demeaned (mean-reversion to sample mean)
xd = x - mean(x);
[bL,~,~,~] = ols(xd(2:end), [ones(n-1,1), xd(1:end-1)]);
phiL=bL(2); fprintf('\n(A) AR(1) on log-LEVEL (demeaned): phi=%.4f -> lambda=%.4f, half-life=%.1f q (%.1f yr)\n', phiL, 1-phiL, log(0.5)/log(phiL), log(0.5)/log(phiL)/4);
% (B) HP-detrended deviation (trend = slow-moving level), AR(1) of the deviation, for several HP lambdas
for lam=[1600 16000 160000]
  g = x - hp_trend(x,lam);
  [bg,~,~,~]=ols(g(2:end),[ones(n-1,1),g(1:end-1)]); phi=bg(2);
  fprintf('(B) HP(lam=%6d) deviation: phi=%.4f -> lambda=%.4f, half-life=%.1f q (%.1f yr)\n', lam, phi, 1-phi, log(0.5)/log(phi), log(0.5)/log(phi)/4);
end
fprintf('\nCurrent model EC speed (1-rho_pcomgap) = %.3f (half-life %.1f q) -- compare.\n', 1-0.745, log(0.5)/log(0.745));
function [d,v]=coerce(draw,vraw)
 n=numel(draw); d=NaT(n,1); v=nan(n,1);
 for i=1:n, x=draw(i); if iscell(x),x=x{1};end
  if isdatetime(x),d(i)=x; elseif isnumeric(x)&&~isnan(x),d(i)=datetime(x,'ConvertFrom','excel');
  elseif ischar(x)||isstring(x), dd=datetime(x,'InputFormat','dd-MMM-yyyy'); if isnat(dd),dd=datetime(x,'InputFormat','MMM-yyyy');end; if isnat(dd),try dd=datetime(x);catch,end;end; d(i)=dd; end
  y=vraw(i); if iscell(y),y=y{1};end; if isnumeric(y),v(i)=y; elseif ischar(y)||isstring(y),v(i)=str2double(y);end
 end
 m=~isnat(d)&~isnan(v); d=d(m); v=v(m);
end
function [qd,qv]=qavg(d,v), k=year(d)*4+quarter(d); [u,~,g]=unique(k); qv=accumarray(g,v,[],@mean); yy=floor((u-1)/4); qq=mod(u-1,4)+1; qd=datetime(yy,(qq-1)*3+1,1); end
function tr=hp_trend(y,lam), y=y(:); n=numel(y); I=speye(n); e=ones(n,1); D=spdiags([e -2*e e],0:2,n-2,n); tr=(I+lam*(D'*D))\y; end
function [b,t,r2,dw]=ols(y,X), b=(X'*X)\(X'*y); e=y-X*b; n=numel(y); k=size(X,2); s2=(e'*e)/(n-k); se=sqrt(diag(s2*inv(X'*X))); t=b./se; r2=1-(e'*e)/sum((y-mean(y)).^2); dw=sum(diff(e).^2)/(e'*e); end
