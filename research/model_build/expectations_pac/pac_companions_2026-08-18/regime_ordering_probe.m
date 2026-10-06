function regime_ordering_probe(regime)
% regime_ordering_probe(regime) -- the §11.1 re-adjudication measurement.
%
% WHY. repin_irf's ordering guard asserts §11.1 as re-adjudicated at register §1.-48
% (2026-08-14): "ordering MCE DEEPEST". The model no longer delivers that -- ln_Q troughs are
% VAR -0.3619 / MCE -0.3535 / HYBRID -0.3757, i.e. MCE is now the SHALLOWEST and HYBRID the
% deepest. Proven pre-existing at §1.-55: the COMMITTED gate reports already carried that
% ordering, and nothing caught it because repin_irf had not been re-run since §1.-48.
%
% WHAT DECIDES IT. §1.-48 is explicit that MCE-shallowest is only a defect if it is bought by a
% component working in reverse. Its words: the ruling was forced because REGIME=1 business
% investment was WRONG-SIGNED (+1.05% @Q11 on a 100bp tightening), driven by the i_10y
% counter-cyclical premium making the MCE 10y RALLY -0.58pp -- far outside the AU event-study
% band of +20..40bp per +100bp. It also records that FR-BDF gets MCE-SHALLOWEST *legitimately*
% (wp736 Fig 6.2.2/A.2: all MCE components fall; the damping runs through consumption/PAC
% expectations). So the test is not the ordering itself, it is:
%
%     (1) do ALL MCE components fall on a tightening?     (2) is the MCE 10y inside evidence?
%
% If yes to both, MCE-shallowest is the FR-BDF outcome and §11.1 should be re-adjudicated to the
% measured ordering. If no, the ordering flip is a symptom and the model needs the fix instead.
%
% Note chi_i10y_pv was cut 4.00 -> 1.00 at §1.-50(b) (2026-08-14), i.e. AFTER §1.-48 re-adjudicated
% the ordering at chi=4.00. That is the prime suspect for the flip, and this measures its result.
%
%   matlab -sd dynare -batch "addpath('../research/model_build/expectations_pac/pac_companions_2026-08-18'); regime_ordering_probe(0)"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
evalin('base', sprintf('dynare au_pac.mod -DREGIME=%d nograph nolog noclearall', regime));
M_ = evalin('base','M_'); oo_ = evalin('base','oo_');

H = 60; TI = 0.25;                        % 100bp annualised = 0.25 %/q
dr = oo_.dr; iv = dr.order_var;
if isfield(dr,'nstatic'), ns=dr.nstatic; np=dr.npred; nb=dr.nboth;
else, ns=M_.nstatic; np=M_.npred; nb=M_.nboth; end
sidx = iv(ns+(1:(np+nb)));
u = zeros(M_.exo_nbr,1); u(strcmp(cellstr(M_.exo_names),'eps_i')) = TI;
Y = zeros(M_.endo_nbr,H); Y(iv,1) = dr.ghu*u;
for t = 2:H, Y(iv,t) = dr.ghx*Y(sidx,t-1); end
en = cellstr(M_.endo_names);
has = @(v) ~isempty(find(strcmp(en,v),1));
g   = @(v) Y(find(strcmp(en,v),1),:).';

regname = {'VAR (REGIME=0)','full-MCE (REGIME=1)','HYBRID (REGIME=2)'};
OUTD = fileparts(mfilename('fullpath'));
fid = fopen(fullfile(OUTD, sprintf('results_regime_ordering_R%d.txt',regime)),'w');
pr = @(varargin) fprintf(fid, varargin{:});
pr('regime_ordering_probe -- %s, 100bp eps_i.\n', regname{regime+1});
pr('chi_i10y_pv = %.4f  (was 4.00 until §1.-50(b), 2026-08-14)\n\n', ...
   M_.params(find(strcmp(cellstr(M_.param_names),'chi_i10y_pv'),1)));

% --- headline aggregates (fraction class, x100) ---
pr('AGGREGATES (%% deviation)\n');
for v = {'ln_Q','yhat_au','ln_C','ln_IB','ln_IH','ln_N'}
    if ~has(v{1}), pr('  %-12s [absent]\n', v{1}); continue; end
    x = 100*g(v{1}); [~,q] = max(abs(x));
    pr('  %-12s trough/peak %+9.4f @Q%-3d   (Q40 %+8.4f)\n', v{1}, x(q), q, x(min(40,H)));
end

% --- the §1.-48 defect channel: the long rate and its premium ---
pr('\nLONG RATE (percent class, %%/q as printed by the model; x4 = annualised pp)\n');
for v = {'i_10y','i_au','pv_u_gap'}
    if ~has(v{1}), pr('  %-12s [absent]\n', v{1}); continue; end
    x = g(v{1}); [~,q] = max(abs(x));
    pr('  %-12s peak %+10.6f @Q%-3d', v{1}, x(q), q);
    if strcmp(v{1},'i_10y') || strcmp(v{1},'i_au')
        pr('   => %+7.4f pp annualised', 4*x(q));
    end
    pr('\n');
end

% --- the sign test that decides the adjudication ---
pr('\nSIGN TEST (§1.-48: the ruling was forced by a WRONG-SIGNED component)\n');
allfall = true;
for v = {'ln_C','ln_IB','ln_IH','ln_Q'}
    if ~has(v{1}), continue; end
    x = 100*g(v{1}); [~,q] = max(abs(x));
    ok = x(q) < 0;
    allfall = allfall && ok;
    pr('  %-8s %+9.4f @Q%-3d   %s\n', v{1}, x(q), q, ternary(ok,'FALLS  (correct sign on a tightening)','RISES  *** WRONG SIGN ***'));
end
if has('i_10y')
    x = 4*g('i_10y'); [~,q] = max(abs(x));
    inband = x(q) > 0;
    pr('  i_10y    %+9.4f pp annualised @Q%-3d   %s\n', x(q), q, ...
       ternary(inband,'RISES  (AU event studies: +20..40bp per +100bp)','RALLIES *** outside evidence ***'));
end
pr('\n  VERDICT: %s\n', ternary(allfall, ...
    'all demand components FALL -- a shallow regime here is the FR-BDF outcome, not a defect', ...
    'a component is wrong-signed -- a shallow regime here IS a defect'));
fclose(fid);
type(fullfile(OUTD, sprintf('results_regime_ordering_R%d.txt',regime)));

function s = ternary(c,a,b), if c, s=a; else, s=b; end, end
end
