% diag_cashrate_ar.m -- estimate AR(1)/AR(2) on the AU cash-rate gap to test whether
% a reversing (complex-root) belief rate is DATA-supported.
D=load('estimation_data.mat'); fn=fieldnames(D);
x=[]; nm='';
for k=1:numel(fn)
  if contains(lower(fn{k}),'i_au'), v=D.(fn{k}); if isnumeric(v)&&isvector(v), x=v(:); nm=fn{k}; break; end; end
end
if isempty(x), disp('i_au not found; fields:'); disp(fn'); return; end
x=x(~isnan(x)); x=x-mean(x);
fprintf('Using %s, n=%d, std=%.3f\n', nm, numel(x), std(x));
y=x(2:end); X1=x(1:end-1); b1=X1\y; fprintf('AR(1): rho=%.4f\n', b1);
y=x(3:end); X2=[x(2:end-1) x(1:end-2)]; b2=X2\y;
r=roots([1 -b2(1) -b2(2)]);
fprintf('AR(2): a1=%.4f a2=%.4f  modulus=%.3f complex=%d\n', b2(1), b2(2), max(abs(r)), any(abs(imag(r))>1e-9));
H=40; ig=zeros(H,1); ig(1)=1; ig(2)=b2(1);
for t=3:H, ig(t)=b2(1)*ig(t-1)+b2(2)*ig(t-2); end
rev='monotone'; if min(ig)<-1e-3, rev='REVERSES'; end
fprintf('AR(2) IRF: Q4=%.3f Q8=%.3f Q12=%.3f Q20=%.3f min=%.4f -> %s\n', ig(4),ig(8),ig(12),ig(20),min(ig), rev);
% AR(4) to check richer dynamics
p=4; Y=x(p+1:end); XX=zeros(numel(Y),p); for j=1:p, XX(:,j)=x(p+1-j:end-j); end
bp=XX\Y; rp=roots([1; -bp]); fprintf('AR(%d): modulus=%.3f complex=%d\n', p, max(abs(rp)), any(abs(imag(rp))>1e-9));
igp=zeros(H,1); igp(1)=1; for t=2:H, acc=0; for j=1:p, if t-j>=1, acc=acc+bp(j)*igp(t-j); end; end; igp(t)=acc; end
rev4='monotone'; if min(igp)<-1e-3, rev4='REVERSES'; end
fprintf('AR(%d) IRF: Q4=%.3f Q8=%.3f Q12=%.3f min=%.4f -> %s\n', p, igp(4),igp(8),igp(12),min(igp), rev4);
