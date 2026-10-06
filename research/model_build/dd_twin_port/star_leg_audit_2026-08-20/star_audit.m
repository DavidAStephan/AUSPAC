function star_audit()
% Audit every _star accumulator in au_pac.mod against its stated contract:
% "trending I(1) (bit-identical via +g_* offset on each _star accumulator)".
%
% TEST 1 (inertness): a TREND accumulator must be EXACTLY INERT to a purely
%   cyclical shock (eps_i). Any response means it carries a cycle.
% TEST 2 (mirror):   the trending level must be the running sum of the flow
%   the rest of the model reads:  Delta X == dln_x.
% TEST 3 (trend live): under a genuinely PERMANENT shock the star must shift
%   permanently -- otherwise it is not carrying a trend at all.
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
evalin('base','dynare au_pac.mod -DREGIME=0 nograph noclearall');
M_ = evalin('base','M_'); oo_ = evalin('base','oo_');
T=400; dr=oo_.dr; iv=dr.order_var;
if isfield(dr,'nstatic'), ns=dr.nstatic; np=dr.npred; nb=dr.nboth;
else, ns=M_.nstatic; np=M_.npred; nb=M_.nboth; end
sidx=iv(ns+(1:(np+nb)));
endo=cellstr(M_.endo_names); exo=cellstr(M_.exo_names);
gi=@(n) find(strcmp(endo,n));

fp=fullfile(fileparts(mfilename('fullpath')),'star_audit.txt');
fid=fopen(fp,'w'); p=@(varargin) fprintf(fid,varargin{:});

    function Y = irf(shk, tgt, val)
        j=find(strcmp(exo,shk));
        Y=zeros(M_.endo_nbr,T); u=zeros(M_.exo_nbr,1); u(j)=1;
        Y(iv,1)=dr.ghu*u;
        for t=2:T, Y(iv,t)=dr.ghx*Y(sidx,t-1); end
        if ~isempty(tgt), Y=Y*(val/Y(gi(tgt),1)); end
    end

Yi = irf('eps_i','i_au',0.25);
p('=== TEST 1: star response to a PURELY CYCLICAL shock (100bp eps_i) ===\n');
p('A trend accumulator must be EXACTLY INERT. Values x100 (%%).\n\n');
p('%-14s %10s %10s %10s %10s   %s\n','star','peak','@Q','Q10','Q40','verdict');
STARS = {'ln_C_star','ln_IB_star','ln_IH_star','ln_N_star','ln_P_star'};
for k=1:numel(STARS)
    v = 100*Yi(gi(STARS{k}),:); [~,q]=max(abs(v(1:200)));
    if max(abs(v(1:200))) < 1e-12, vd='INERT  -- contract held';
    else, vd='MOVES  -- carries a cycle'; end
    p('%-14s %10.4f %10d %10.4f %10.4f   %s\n', STARS{k}, v(q), q, v(10), v(40), vd);
end

p('\n=== TEST 2: mirror,  max |Delta X_t - flow_t| over Q2-Q200, eps_i ===\n');
PAIR = {'ln_C','dln_c'; 'ln_IB','dln_ib'; 'ln_IH','dln_ih'; 'ln_N','dln_n'; ...
        'ln_G','dln_g'; 'ln_IG','dln_ig'; 'ln_x_level','dln_x'; 'ln_m_level','dln_m'; ...
        'ln_ib_m_level','dln_ib_m'};
p('%-16s %-12s %14s   %s\n','level','flow','max|resid|','construction');
for k=1:size(PAIR,1)
    d = Yi(gi(PAIR{k,1}),:); d = d(2:200)-d(1:199);
    f = Yi(gi(PAIR{k,2}),2:200);
    r = max(abs(d-f));
    if r < 1e-14, c='running sum of own flow  [exact]';
    else,         c='star + cyclical          [DRIFTS]'; end
    p('%-16s %-12s %14.3e   %s\n', PAIR{k,1}, PAIR{k,2}, r, c);
end

p('\n=== TEST 3: does the star carry a real trend?  (+1%% PERMANENT population, eps_pop_bar) ===\n');
Yp = irf('eps_pop_bar','',1);
sc = 0.01/Yp(gi('ln_Leff_cyc'),399); Yp = Yp*sc;
p('%-14s %10s %10s %10s   %s\n','star','Q10','Q200','Q399','reads');
for k=1:numel(STARS)
    v = 100*Yp(gi(STARS{k}),:);
    if abs(v(399)) > 1e-8, rd='PERMANENT shift -- genuine trend';
    else,                  rd='no permanent shift'; end
    p('%-14s %10.4f %10.4f %10.4f   %s\n', STARS{k}, v(10), v(200), v(399), rd);
end
fclose(fid); disp(fileread(fp));
end
