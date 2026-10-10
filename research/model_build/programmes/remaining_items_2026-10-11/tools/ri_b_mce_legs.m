% ri_b_mce_legs -- ROW RI.B (diagnosis, MCE, after R0): the RER's late path under W2's own experiment (the transitory +100 bp
% monetary shock, pf_gates_auspac.m:97-125 machinery: ramp no-shock path, shocked solve seeded from it, T = 200) decomposed:
%   S_GAP legs through the AR(rho) filter, as ri_b_rer_legs.m (uip / tot / pi / nfa / res);
%   the forward UIP PV split: PV_t = sum_k b^k (1-b) [diff_{t+k} - anchor_{t+k}] + b^(T+1-t) PV_{T+1}  (b = 0.92), so
%     PVd = the rate-differential part, PVa = the anchor part (AU_PV_ANCHOR_UIP, rho 0.995), PVt = the terminal part;
%   the NFA legs through (1-theta_nfa) as in R0;  W2's ratio (mean |dev| Q186-190 / peak) printed for RER, S_GAP, NFA, the anchor.
% ENV RIB_SET 'name=value,...' (knock-outs on the compiled MCE model's M_.params; DIAGNOSIS ONLY), RIB_TAG.
% Touches no model file. CWD = auspac/model; called BY NAME with this folder and auspac/gates on the path.
assert(isfile(fullfile(pwd,'consumption_joint.mod')), 'ri_b_mce_legs: CWD must be auspac/model');
root = fileparts(pwd); addpath(root); addpath(fullfile(root,'parity')); addpath(fullfile(root,'probes')); addpath(fullfile(root,'gates'));
here = fileparts(mfilename('fullpath')); evd = fullfile(fileparts(here), 'evidence', 'ri_b'); if ~isfolder(evd), mkdir(evd); end
tag = getenv('RIB_TAG'); if isempty(tag), tag = 'mce_eps_i'; end
out = fullfile(evd, ['ri_b_mce_legs_' tag '.txt']);
T = 200; t0 = tic;
S = pf_exhibit_setup(T);
global M_
st = getenv('RIB_SET'); setlog = '';
if ~isempty(st)
    kv = strsplit(st, ',');
    for i = 1:numel(kv)
        p = strsplit(kv{i}, '='); ip = find(strcmp(M_.param_names, strtrim(p{1})), 1); assert(~isempty(ip), 'RIB_SET: %s not a parameter', p{1});
        setlog = [setlog sprintf('  SET %s : %.8g -> %s (DIAGNOSIS)\n', p{1}, M_.params(ip), p{2})]; M_.params(ip) = str2double(p{2}); %#ok<AGROW>
    end
end
[ooC, dC] = pf_solve_ramp(T, S.a, S.fullb);
bs = S.fullb; bs.shock = true; bs.guess = ooC.endo_simul;
[ooS, dS] = pf_solve_auspac(T, S.a, bs);
fid = fopen(out,'w'); c = onCleanup(@() fclose(fid));
fprintf(fid,'ri_b_mce_legs | %s | MCE (pf_exhibit_setup), T=%d | no-shock relres %.2e, shocked relres %.2e | %.0f s\n%s', ...
        char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), T, dC.relres, dS.relres, toc(t0), setlog);
if ~(dC.relres < 1e-10 && dS.relres < 1e-10), fprintf(fid,'⛔ A SOLVE DID NOT REACH relres 1e-10 -- the numbers below are NOT a measurement.\n'); end
iv = @(n) find(strcmp(M_.endo_names, n), 1);
cols = S.mlP + (1:T);
d  = @(n) (ooS.endo_simul(iv(n), cols) - ooC.endo_simul(iv(n), cols))';
dl = @(n) (ooS.endo_simul(iv(n), cols-1) - ooC.endo_simul(iv(n), cols-1))';
dT1 = @(n) ooS.endo_simul(iv(n), S.mlP+T+1) - ooC.endo_simul(iv(n), S.mlP+T+1);
pv = @(n) M_.params(strcmp(M_.param_names, n));
rho = pv('au_s_rho'); uip = pv('au_s_uip'); tot = pv('au_s_tot'); spi = pv('au_s_pi'); snfa = pv('au_s_nfa'); thn = pv('au_theta_nfa'); rev = pv('au_nfa_reval');
Sg = d('AU_S_GAP'); B = d('AU_S_BAR'); RER = Sg + B;
L.uip = -uip*100*d('AU_PV_I_UIP'); L.tot = -tot*(d('AU_PCOM_L') - d('AU_PCOM_BAR')); L.pi = spi*(d('AU_PI_GAP') - d('AU_PI_US_GAP'));
L.nfa = -snfa*100*(dl('AU_NFA_GDP') - dl('AU_NFA_BAR'));
s0 = ooS.endo_simul(iv('AU_S_GAP'), S.mlP) - ooC.endo_simul(iv('AU_S_GAP'), S.mlP);   % initial deviation (0: history)
fn = fieldnames(L); C = struct(); for j = 1:numel(fn), C.(fn{j}) = filter(1, [1 -rho], L.(fn{j})); end
C.init = rho.^(1:T)'*s0; C.res = Sg - (C.uip + C.tot + C.pi + C.nfa + C.init);   % the remaining part = the premium residual (shock only enters res_AU_I_GAP)
% UIP PV split (b = 0.92 read from the generated equation's form: (1-b)*(diff - anchor) + b*PV(+1))
b = 0.92;
diffu = d('AU_I_GAP') - (d('AU_I_US') - d('AU_IBAR_US')); anc = d('AU_PV_ANCHOR_UIP');
PVd = zeros(T,1); PVa = zeros(T,1); PVt = zeros(T,1); nxt_d = 0; nxt_a = 0; nxt_t = dT1('AU_PV_I_UIP');
for t = T:-1:1
    PVd(t) = (1-b)*diffu(t) + b*nxt_d; PVa(t) = -(1-b)*anc(t) + b*nxt_a; PVt(t) = b*nxt_t;
    nxt_d = PVd(t); nxt_a = PVa(t); nxt_t = PVt(t);
end
pvres = d('AU_PV_I_UIP') - (PVd + PVa + PVt);
Cd = filter(1, [1 -rho], -uip*100*PVd); Ca = filter(1, [1 -rho], -uip*100*PVa); Ct = filter(1, [1 -rho], -uip*100*PVt);
nf = d('AU_NFA_GDP'); N.tb = d('AU_TB_GAP'); N.inc = -d('AU_INC_OUT_GAP'); N.rev = rev*[Sg(1)-s0; diff(Sg)];
nfn = fieldnames(N); NC = struct(); for j = 1:numel(nfn), NC.(nfn{j}) = filter(1, [1 -(1-thn)], N.(nfn{j})); end
nf0 = ooS.endo_simul(iv('AU_NFA_GDP'), S.mlP) - ooC.endo_simul(iv('AU_NFA_GDP'), S.mlP); NC.init = (1-thn).^(1:T)'*nf0;
NC.res = nf - (NC.tb + NC.inc + NC.rev + NC.init);
Q = [1 2 4 8 12 20 40 60 80 100 120 160 186 190 200];
qlab = arrayfun(@(q) sprintf('Q%d', q), Q, 'UniformOutput', false); fprintf(fid,'%-34s', 'quarter'); fprintf(fid,'%11s', qlab{:}); fprintf(fid,'\n');
row = @(lab, x) fprintf(fid,'%-34s%s\n', lab, sprintf('%+11.5f', x(Q)));
row('RER = S_GAP + S_BAR (%)', RER); row('  S_GAP', Sg); row('  S_BAR', B);
row('  C(uip) total', C.uip); row('    C(uip) <- rate-differential PV', Cd); row('    C(uip) <- ANCHOR (rho 0.995)', Ca); row('    C(uip) <- terminal PV(T+1)', Ct);
row('  C(tot)', C.tot); row('  C(pi)', C.pi); row('  C(nfa)', C.nfa); row('  C(init)', C.init); row('  C(res) premium/residual', C.res);
row('PV_I_UIP', d('AU_PV_I_UIP')); row('  PVd rate part', PVd); row('  PVa anchor part', PVa); row('  PVt terminal part', PVt); row('  PV split residual', pvres);
row('AU_PV_ANCHOR_UIP', anc); row('rate differential (I_GAP-I_US+IBAR_US)', diffu); row('AU_I_GAP', d('AU_I_GAP'));
row('NFA_GDP (%GDP)', nf); row('  NC(tb)', NC.tb); row('  NC(inc)', NC.inc); row('  NC(rev)', NC.rev); row('  NC(init)', NC.init); row('  NC(res)', NC.res);
row('PI_GAP', d('AU_PI_GAP'));
w2r = @(x) mean(abs(x(186:190))) / max(abs(x));
fprintf(fid,'\nW2 ratio (mean |dev| Q186-190 / peak |dev|), wall 1e-2 on PE states:\n');
fprintf(fid,'  RER %.3e | S_GAP %.3e | NFA %.3e | anchor %.3e | PV_I_UIP %.3e | I_GAP %.3e\n', w2r(RER), w2r(Sg), w2r(nf), w2r(anc), w2r(d('AU_PV_I_UIP')), w2r(d('AU_I_GAP')));
for q = [100 120 160 186 190]
    fprintf(fid,'  share of RER @Q%-4d: rate-PV %+6.2f anchor %+6.2f terminal %+6.2f tot %+6.2f pi %+6.2f nfa %+6.2f init %+6.2f res %+6.2f S_BAR %+6.2f (RER %+.5f)\n', ...
        q, Cd(q)/RER(q), Ca(q)/RER(q), Ct(q)/RER(q), C.tot(q)/RER(q), C.pi(q)/RER(q), C.nfa(q)/RER(q), C.init(q)/RER(q), C.res(q)/RER(q), B(q)/RER(q), RER(q));
end
fprintf(fid,'\nRI_B MCE LEGS: DONE\n'); fprintf('ri_b_mce_legs -> %s\n', out);
