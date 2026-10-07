% sweep_stage_j.m -- measure Stage J (mining-capex routing), Task 2 (phi_iad_ig re-measure) and
% Task 3 (mu_iad_ih) on the identity census, all from ONE compile.
%
% METRIC (the only one; see NEXT_SESSION_PROMPT.md's scope note): scale-free
%   worst_j = max_h |sd_gap_j(h)| / max_h |yhat_au_j(h)|, in %, per shock.
%
% THE TWO RE-DERIVATIONS THIS SCRIPT EXISTS TO GET RIGHT
% ------------------------------------------------------
% (1) iad weights. N_iad_ne/N_iad_e/w_iad_*/s_iad_*_ibm are DERIVED in the .mod parameter block, so
%     set_param_value on an upstream mu re-derives NOTHING. setiad() re-derives the whole vector and
%     self-checks against the compiled values at 1e-12. (This is the trap that invalidated
%     sweep_identity_levers.m's phi_iad_ig row.)
% (2) VA closure. Check H (a)/(b) pin  Sum_j w_j*m_j == w_qn_nm  and the n mirror == w_qn_nmk, and
%     the C4 mining-capex leg is INSIDE sum (a). So raising phi_mcapex_dom breaks the closure unless
%     the closure scalars s_m/s_n are re-derived. setva() does that WITHOUT needing the raw io_bridge
%     pins: both sums are linear-homogeneous in the m's (resp. affine in the n's, since w_gc*w_nm_g
%     is a raw value that is NOT rescaled), so the required rescale is just a ratio of the two sums.
%     It self-checks the baseline reproduction at 1e-12 and asserts the post-rescale closure at 1e-12.
%
% REGIME=0 is purely backward, so resol() cannot re-solve after set_param_value. The transition is
% built from the dynamic Jacobian, T = -J0\Jm1, as gates/check_bk_var.m:33-43 does; dynamic_g1 reads
% M_.params so it picks up swept values with no recompile. Purely-backward is ASSERTED each time.
%
% Run from repo root (SERIALIZE -- shares dynare/au_pac/):
%   /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch \
%     "addpath('../research/model_build/accounting_identities/gdp_identity_closure_2026-08-04'); sweep_stage_j"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
clear oo_ M_;
dynare au_pac.mod -DREGIME=0 nograph

outdir = fileparts(mfilename('fullpath'));
fid = fopen(fullfile(outdir,'stage_j_sweep.txt'),'w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

pn = M_.param_names; P0 = M_.params;
gv0 = @(s) P0(find(strcmp(pn,s),1));
[st, so] = system('shasum -a 1 au_pac.mod');
pp('sweep_stage_j | %s | REGIME=0 | au_pac.mod sha1=%s', datestr(now,'yyyy-mm-dd HH:MM'), strtok(so));
pp(' ');

% ---------------- self-checks: both re-derivations must reproduce the compiled model -----------
setiad(struct());                       % identity call: everything at its compiled value
chk = {'N_iad_ne','w_iad_ne_c','w_iad_ne_ib','w_iad_ne_ih','w_iad_ne_g','w_iad_ne_x','w_iad_ne_ig', ...
       's_iad_ne_ibm','N_iad_e','w_iad_e_c','w_iad_e_ib','w_iad_e_ih','w_iad_e_g','w_iad_e_x', ...
       'w_iad_e_ig','s_iad_e_ibm','om_iad_ibm','om_iad_e_ibm','mu_iad_x','mu_iad_e_x','mu_iad_ih','mu_iad_e_ih'};
mx = 0; for i=1:numel(chk), j=find(strcmp(pn,chk{i}),1); mx=max(mx,abs(M_.params(j)-P0(j))); end
pp('SELF-CHECK iad : re-derived weight vector vs compiled, max|diff| = %.3e  [< 1e-12]', mx);
assert(mx < 1e-12, 'setiad() does not reproduce the .mod arithmetic');

setva(0,0);                             % identity call: chi_mcapex = 0, chi_ih = 0
vachk = [MLIST(), NLIST(), {'phi_mcapex_dom','phi_mcapex_nmk'}];
mx = 0; for i=1:numel(vachk), j=find(strcmp(pn,vachk{i}),1); mx=max(mx,abs(M_.params(j)-P0(j))); end
pp('SELF-CHECK VA  : re-derived content vector vs compiled, max|diff| = %.3e  [< 1e-12]', mx);
assert(mx < 1e-12, 'setva(0) does not reproduce the .mod values');
[Sa, Sb] = closure();
pp('SELF-CHECK closure at baseline: S = %.12f vs w_qn_nm = %.12f  (rel %.2e)', Sa, gv0('w_qn_nm'), abs(Sa/gv0('w_qn_nm')-1));
pp('                               S_nmk = %.12f vs w_qn_nmk = %.12f  (rel %.2e)', Sb, gv0('w_qn_nmk'), abs(Sb/gv0('w_qn_nmk')-1));
assert(abs(Sa/gv0('w_qn_nm')-1) < 1e-9 && abs(Sb/gv0('w_qn_nmk')-1) < 1e-9, 'closure() transcription is wrong');
restore(P0,pn);
pp(' ');

% ---------------- the per-dollar content table this whole exercise is about --------------------
pp('== per-$ routing of a MINING-CAPEX dollar vs an ordinary business-investment dollar ==');
pp('   (import content delivered = w_m*(w_m_ne*slot_ne/N_ne + w_m_e*slot_e/N_e), i.e. what the');
pp('    self-normalised iad actually hands to dln_m, not the nominal mu)');
report_mcapex(pp, P0, pn, 0);
setva(1,0); setiad(struct('chi_mcapex',1));
report_mcapex(pp, M_.params, pn, 1);
restore(P0,pn);
pp(' ');

% ---------------- per-leg implied-vs-required import content ------------------------------------
% The evidence that a change is a CALIBRATION and not a fit: it should move EVERY leg toward its own
% requirement, not just the one being dialled (the chi_iad_x note's test, applied here).
pp('== per-leg import content: model-implied vs what the identity requires (1 - routed VA) ==');
report_legs(pp, 'baseline');
setva(1,1); setiad(struct('chi_mcapex',1,'ih_scale',ihfix(),'phi_ig',1));
report_legs(pp, 'J + K + phi_iad_ig');
restore(P0,pn);
pp(' ');

% ---------------- configurations ---------------------------------------------------------------
% Stage K is the Task 3 finding: dwelling investment DOES have an in-repo I-O content. The audit's
% "unobtainable" objection is about the INSTITUTIONAL axis (Table 2's three GFCF columns are
% private / public-corp / general-government), and that is true. The PRODUCT axis is not blocked:
% IOIG 3001 is "Residential building construction", a single row, carved by the same
% zero-the-other-rows construction as the export legs. data/build_io_bridge.m now emits it.
CFG = { ...
 'baseline (landed model)',                  @() [] ; ...
 'J-va   : mining capex VA side only',       @() setva(1,0) ; ...
 'J-imp  : mining capex import side only',   @() setiad(struct('chi_mcapex',1)) ; ...
 'J      : Stage J, both sides',             @() bothf(@() setva(1,0), @() setiad(struct('chi_mcapex',1))) ; ...
 'phi_iad_ig = 1  (Task 2, re-derived)',     @() setiad(struct('phi_ig',1)) ; ...
 'K-va   : ih own I-O VA content only',      @() setva(0,1) ; ...
 'K      : ih own content, BOTH sides',      @() bothf(@() setva(0,1), @() setiad(struct('ih_scale',ihfix()))) ; ...
 'J + K',                                    @() bothf(@() setva(1,1), @() setiad(struct('chi_mcapex',1,'ih_scale',ihfix()))) ; ...
 'J + K + phi_iad_ig   (FULL PACKAGE)',      @() bothf(@() setva(1,1), @() setiad(struct('chi_mcapex',1,'ih_scale',ihfix(),'phi_ig',1))) ; ...
 'K + phi_iad_ig (no J)',                    @() bothf(@() setva(0,1), @() setiad(struct('ih_scale',ihfix(),'phi_ig',1))) ; ...
 'J + phi_iad_ig (no K)',                    @() bothf(@() setva(1,0), @() setiad(struct('chi_mcapex',1,'phi_ig',1))) ; ...
};

RES = cell(size(CFG,1),1); NAMES = {};
for c = 1:size(CFG,1)
    restore(P0, pn);
    f = CFG{c,2}; f();
    [worst, names, ok] = census();
    assert(ok, sprintf('config "%s" did not solve', CFG{c,1}));
    RES{c} = worst; NAMES = names;
end
restore(P0, pn);

base = RES{1};
pp('== census summary over the %d shocks that move output ==', numel(base));
pp('%-42s %7s %7s %6s %6s %6s %6s %6s', 'configuration','mean','median','>50%','>20%','>10%','>5%','<1%');
for c = 1:size(CFG,1)
    v = RES{c};
    pp('%-42s %7.2f %7.2f %6d %6d %6d %6d %6d', CFG{c,1}, mean(v), median(v), ...
       sum(v>50), sum(v>20), sum(v>10), sum(v>5), sum(v<1));
end
pp(' ');

WATCH = {'eps_ib_m','eps_ig','eps_ih','eps_pih','eps_wnmk','eps_pg','eps_pdw','eps_ph','eps_w', ...
         'eps_pcom','eps_cn','eps_q_us','eps_ag','eps_y_ag','eps_q_dw','eps_q_m','eps_ib_nm', ...
         'eps_c','eps_i','eps_g','eps_x','eps_s'};
pp('== per-shock worst-horizon error (%%), by configuration ==');
hdr = sprintf('%-14s','shock'); for c=1:size(CFG,1), hdr=[hdr sprintf(' %6s',sprintf('c%d',c))]; end %#ok<AGROW>
pp('%s', hdr);
for k = 1:numel(WATCH)
    i = find(strcmp(NAMES, WATCH{k}), 1); if isempty(i), continue; end
    ln = sprintf('%-14s', WATCH{k});
    for c = 1:size(CFG,1), ln = [ln sprintf(' %6.1f', RES{c}(i))]; end %#ok<AGROW>
    pp('%s', ln);
end
pp(' ');
for c = 1:size(CFG,1), pp('  c%d = %s', c, CFG{c,1}); end
pp(' ');

% ---------------- TASK 4: eps_pdw attribution across the live switches --------------------------
% The prompt's hypothesis is Stage H (chi_csup). Test it by turning each switch off in isolation
% and reading eps_pdw. A switch that is not the cause leaves it where it is.
pp('== TASK 4: eps_pdw (and neighbours) with each live switch turned OFF in isolation ==');
SW = {'chi_csup',0; 'chi_xag',0; 'phi_msub',0; 'chi_xsup',0; 'phi_cap_rec',0; 'phi_sup_rec',0; ...
      'chi_iad_x',1; 'q_iad_xnr',1; 'eta_xm',1};
PDW = {'eps_pdw','eps_ph','eps_q_dw','eps_ib_nm','eps_pib','eps_ih'};
hdr = sprintf('%-24s','switch (disable value)'); for k=1:numel(PDW), hdr=[hdr sprintf(' %9s',PDW{k})]; end %#ok<AGROW>
pp('%s', hdr);
ln = sprintf('%-24s','(live model)');
for k=1:numel(PDW), i=find(strcmp(NAMES,PDW{k}),1); ln=[ln sprintf(' %9.1f', base(i))]; end %#ok<AGROW>
pp('%s', ln);
for s = 1:size(SW,1)
    restore(P0,pn);
    if strcmp(SW{s,1},'q_iad_xnr'), setq(1.0); else, set_param_value(SW{s,1}, SW{s,2}); end
    [v,nm,ok] = census(); assert(ok,'switch config did not solve');
    ln = sprintf('%-24s', sprintf('%s = %g', SW{s,1}, SW{s,2}));
    for k=1:numel(PDW), i=find(strcmp(nm,PDW{k}),1); ln=[ln sprintf(' %9.1f', v(i))]; end %#ok<AGROW>
    pp('%s', ln);
end
restore(P0,pn);
fclose(fid);
fprintf('\nwrote stage_j_sweep.txt\n');

% ================================ helpers ================================
function L = MLIST()
% every m-class content the MODEL EQUATIONS read, plus the division-satellite rows. All are either
% raw io_bridge pins x s_m or exact linear residuals of such, so all scale linearly with s_m.
L = {'m_c','m_ib','m_ih','m_g','m_x','m_cnr','m_crent','m_xres','m_xnr','m_xoth','m_xag', ...
     'o_cst_c','o_cst_ib','o_cst_g','o_cst_x','o_gds_c','o_gds_ib','o_gds_g','o_gds_x', ...
     'o_svc_c','o_svc_ib','o_svc_g','o_svc_x'};
end
function L = NLIST()
% n-class mirror. NB w_nm_g is NOT here: it is a raw content used directly as the govt leg of the
% nmk closure and is not rescaled by s_n (au_pac.mod:1958).
L = {'n_c','n_ib','n_ih','n_x','n_cnr','n_crent','n_xres','n_xnr','n_xoth','n_xag'};
end

function [S, S_nmk] = closure()
% Check H (a)/(b) transcribed from dynare/aux/check_weight_closure.py, PLUS the Stage J
% phi_mcapex_nmk leg (which is exactly 0 at chi_mcapex = 0, so this is the same test there).
    M_ = evalin('base','M_'); pn = M_.param_names; p = M_.params;
    g = @(s) p(find(strcmp(pn,s),1));
    S = g('w_c')*g('m_c') + g('w_ib')*g('m_ib')*(1-g('w_ib_m')) ...
      + g('w_ib')*g('phi_mcapex_dom')*g('w_ib_m') + g('w_ih')*g('m_ih') ...
      + g('w_gc')*g('m_g') + g('w_gi')*g('m_ib') + g('w_x')*g('m_x');
    S_nmk = g('w_c')*g('n_c') + g('w_ib')*g('n_ib')*(1-g('w_ib_m')) ...
      + g('w_ib')*g('phi_mcapex_nmk')*g('w_ib_m') + g('w_ih')*g('n_ih') ...
      + g('w_gc')*g('w_nm_g') + g('w_gi')*g('n_ib') + g('w_x')*g('n_x');
end

function [rm, rn] = IHRAW()
% Stage K ratios: the residential-building content over the economy-wide capital-goods content,
% both on the RAW io_bridge (nominal basic price) basis, so the ratio is basis-free and survives
% the s_m/s_n closure rescale. Source: data/io_bridge_coefficients.csv, rows m_ih_io/n_ih_io
% (0.758228 / 0.014029) against m_ib/n_ib (0.670678 / 0.013219), emitted by build_io_bridge.m's
% dwelling-investment carve. Applying the RATIO to the compiled (already-rescaled) m_ih/n_ih is
% exactly equivalent to re-typing raw x s_m, and needs no raw literal here.
rm = 0.758228/0.670678;
rn = 0.014029/0.013219;
end

function s = ihfix()
% Solve for the mu_iad_ih scale whose DELIVERED import content equals what the identity requires of
% the ih leg, 1 - m_ih - n_ih, at the CURRENT (post-setva) contents. A fixed point, not a one-shot
% ratio: iad is self-normalising, so raising mu_iad_ih also raises N and partly gives the weight
% back -- the same trap the chi_iad_x derivation records (au_pac.mod, the chi_iad_x note).
    M_ = evalin('base','M_'); pn = M_.param_names; p = M_.params;
    g = @(s_) p(find(strcmp(pn,s_),1));
    target = 1 - g('m_ih') - g('n_ih');
    mu0 = g('mu_iad_ih'); e0 = g('mu_iad_e_ih'); w_ih = g('w_ih');
    Nne0 = g('N_iad_ne'); Ne0 = g('N_iad_e');
    w_m = g('w_m'); w_m_ne = g('w_m_ne'); w_m_e = g('w_m_e');
    d = @(s_) w_m*( w_m_ne*mu0*s_/(Nne0 + (s_-1)*mu0*w_ih) + w_m_e*e0*s_/(Ne0 + (s_-1)*e0*w_ih) );
    lo = 1e-3; hi = 50;
    assert((d(lo)-target)*(d(hi)-target) < 0, 'ihfix: requirement not bracketed');
    for it = 1:200
        mid = 0.5*(lo+hi);
        if (d(lo)-target)*(d(mid)-target) <= 0, hi = mid; else, lo = mid; end
    end
    s = 0.5*(lo+hi);
    assert(abs(d(s)-target) < 1e-12, 'ihfix: did not converge');
end

function setva(chi, chi_ih)
% Set the VA side of Stage J (chi) and Stage K (chi_ih) and RE-DERIVE the closure scalars so
% Check H (a)/(b) still hold.
%
% (a) is linear-homogeneous in the m's once phi_mcapex_dom is written as a multiple of them, so if
% S(chi) is the sum evaluated at the CURRENT m's with the new phi, the required rescale is simply
% r_m = w_qn_nm/S(chi). (b) is AFFINE, not homogeneous -- the w_gc*w_nm_g leg is a raw content that
% is never rescaled -- so r_n solves A + r_n*C = w_qn_nmk with A that fixed leg and C the rest.
% Neither needs the raw io_bridge pins, which is what makes this exact rather than a re-transcription.
    M_ = evalin('base','M_'); pn = M_.param_names; p = M_.params;
    g = @(s) p(find(strcmp(pn,s),1));
    if chi_ih                       % Stage K: give ih its own I-O content BEFORE the rescale
        [rm, rn] = IHRAW();
        set_param_value('m_ih', g('m_ih')*rm);
        set_param_value('n_ih', g('n_ih')*rn);
        M_ = evalin('base','M_'); p = M_.params; g = @(s) p(find(strcmp(pn,s),1));
    end
    m_ib = g('m_ib'); n_ib = g('n_ib');
    phi_d = (1-chi)*(1-g('omega_m_imp'))*m_ib + chi*m_ib;
    phi_n = chi*n_ib;
    set_param_value('chi_mcapex', chi);
    set_param_value('phi_mcapex_dom', phi_d);
    set_param_value('phi_mcapex_nmk', phi_n);
    [S, ~] = closure();
    r_m = g('w_qn_nm')/S;
    A = g('w_gc')*g('w_nm_g');
    [~, Sn] = closure();
    C = Sn - A;
    r_n = (g('w_qn_nmk') - A)/C;
    L = MLIST(); for i=1:numel(L), set_param_value(L{i}, g(L{i})*r_m); end
    L = NLIST(); for i=1:numel(L), set_param_value(L{i}, g(L{i})*r_n); end
    % phi_* are multiples of the (now rescaled) m_ib/n_ib -- re-set them from the new values
    M_ = evalin('base','M_'); p = M_.params; g = @(s) p(find(strcmp(pn,s),1));
    set_param_value('phi_mcapex_dom', (1-chi)*(1-g('omega_m_imp'))*g('m_ib') + chi*g('m_ib'));
    set_param_value('phi_mcapex_nmk', chi*g('n_ib'));
    [S, Sn] = closure();
    assert(abs(S/g('w_qn_nm')-1) < 1e-12, sprintf('setva: market closure broken, rel %.2e', abs(S/g('w_qn_nm')-1)));
    assert(abs(Sn/g('w_qn_nmk')-1) < 1e-12, sprintf('setva: nmk closure broken, rel %.2e', abs(Sn/g('w_qn_nmk')-1)));
end

function setiad(o)
% Re-derive the ENTIRE iad weight vector from the mu's, transcribed from the au_pac.mod parameter
% block. Options (all optional; omitted => compiled value): chi_mcapex, phi_ig, x_scale, ih_scale.
% Both twins' scaled contents move by the SAME factor (the w_iad audit's auspac rule).
    if ~isfield(o,'chi_mcapex'), o.chi_mcapex = []; end
    if ~isfield(o,'phi_ig'),     o.phi_ig = [];     end
    if ~isfield(o,'x_scale'),    o.x_scale = 1;     end
    if ~isfield(o,'ih_scale'),   o.ih_scale = 1;    end
    M_ = evalin('base','M_'); pn = M_.param_names; p = M_.params;
    g = @(s) p(find(strcmp(pn,s),1));
    if isempty(o.chi_mcapex), chi = g('chi_mcapex'); else, chi = o.chi_mcapex; end
    if isempty(o.phi_ig),     phi_ig = g('phi_iad_ig'); else, phi_ig = o.phi_ig; end
    w_c=g('w_c'); w_ib=g('w_ib'); w_ih=g('w_ih'); w_gc=g('w_gc'); w_gi=g('w_gi'); w_x=g('w_x');
    w_ib_m=g('w_ib_m'); om=g('omega_m_imp');
    mu_c=g('mu_iad_c'); mu_ib=g('mu_iad_ib'); mu_g=g('mu_iad_g');
    mu_ih = g('mu_iad_ih')*o.ih_scale;
    mu_x  = g('mu_iad_x') *o.x_scale;
    e_c=g('mu_iad_e_c'); e_ib=g('mu_iad_e_ib'); e_g=g('mu_iad_e_g');
    e_ih = g('mu_iad_e_ih')*o.ih_scale;        % SAME factor as the non-energy counterpart
    e_x  = g('mu_iad_e_x') *o.x_scale;
    om_ne = (1-chi)*om + chi*mu_ib;            % au_pac.mod om_iad_ibm
    om_e  = chi*e_ib;                          % au_pac.mod om_iad_e_ibm
    Nne = mu_c*w_c + mu_ib*w_ib*(1-w_ib_m) + om_ne*w_ib*w_ib_m + mu_ih*w_ih + mu_g*w_gc + mu_x*w_x + phi_ig*mu_ib*w_gi;
    Ne  = e_c *w_c + e_ib *w_ib*(1-w_ib_m) + om_e *w_ib*w_ib_m + e_ih *w_ih + e_g *w_gc + e_x *w_x + phi_ig*e_ib *w_gi;
    set_param_value('mu_iad_ih',mu_ih);  set_param_value('mu_iad_e_ih',e_ih);
    set_param_value('mu_iad_x', mu_x);   set_param_value('mu_iad_e_x', e_x);
    set_param_value('phi_iad_ig',phi_ig);
    set_param_value('om_iad_ibm',om_ne); set_param_value('om_iad_e_ibm',om_e);
    set_param_value('N_iad_ne',Nne);     set_param_value('N_iad_e',Ne);
    set_param_value('w_iad_ne_c',  mu_c *w_c /Nne);  set_param_value('w_iad_e_c',  e_c *w_c /Ne);
    set_param_value('w_iad_ne_ib', mu_ib*w_ib/Nne);  set_param_value('w_iad_e_ib', e_ib*w_ib/Ne);
    set_param_value('w_iad_ne_ih', mu_ih*w_ih/Nne);  set_param_value('w_iad_e_ih', e_ih*w_ih/Ne);
    set_param_value('w_iad_ne_g',  mu_g *w_gc/Nne);  set_param_value('w_iad_e_g',  e_g *w_gc/Ne);
    set_param_value('w_iad_ne_x',  mu_x *w_x /Nne);  set_param_value('w_iad_e_x',  e_x *w_x /Ne);
    set_param_value('w_iad_ne_ig', phi_ig*mu_ib*w_gi/Nne);
    set_param_value('w_iad_e_ig',  phi_ig*e_ib *w_gi/Ne);
    set_param_value('s_iad_ne_ibm', om_ne*w_ib/Nne);
    set_param_value('s_iad_e_ibm',  om_e *w_ib/Ne);
end

function report_mcapex(pp, p, pn, chi)
    g = @(s) p(find(strcmp(pn,s),1));
    w_m=g('w_m'); w_m_ne=g('w_m_ne'); w_m_e=g('w_m_e');
    imp_ibm = w_m*(w_m_ne*g('s_iad_ne_ibm') + w_m_e*g('s_iad_e_ibm'))/g('w_ib');
    imp_ib  = w_m*(w_m_ne*g('w_iad_ne_ib')  + w_m_e*g('w_iad_e_ib')) /g('w_ib');
    va_ibm  = g('phi_mcapex_dom') + g('phi_mcapex_nmk');
    va_ib   = g('m_ib') + g('n_ib');
    pp('   chi_mcapex = %d', chi);
    pp('     mining capex : market %.6f + non-market %.6f + imports %.6f = %.6f  => LEAK %.6f', ...
       g('phi_mcapex_dom'), g('phi_mcapex_nmk'), imp_ibm, va_ibm+imp_ibm, 1-va_ibm-imp_ibm);
    pp('     other capex  : market %.6f + non-market %.6f + imports %.6f = %.6f  => LEAK %.6f', ...
       g('m_ib'), g('n_ib'), imp_ib, va_ib+imp_ib, 1-va_ib-imp_ib);
end

function report_legs(pp, label)
% implied import content per $ of each expenditure leg, against 1 - (routed VA content).
    M_ = evalin('base','M_'); pn = M_.param_names; p = M_.params;
    g = @(s) p(find(strcmp(pn,s),1));
    w_m=g('w_m'); w_m_ne=g('w_m_ne'); w_m_e=g('w_m_e');
    imp = @(wne,we,wj) w_m*(w_m_ne*wne + w_m_e*we)/wj;
    legs = { ...
      'c (non-rent)', imp(g('w_iad_ne_c')*g('q_iad_cnr'), g('w_iad_e_c')*g('q_iad_cnr'), g('w_c')), 1-g('m_cnr')-g('n_cnr'); ...
      'ib (non-min)', imp(g('w_iad_ne_ib'), g('w_iad_e_ib'), g('w_ib')),                            1-g('m_ib')-g('n_ib'); ...
      'ib_m (mining capex)', w_m*(w_m_ne*g('s_iad_ne_ibm')+w_m_e*g('s_iad_e_ibm'))/g('w_ib'),       1-g('phi_mcapex_dom')-g('phi_mcapex_nmk'); ...
      'ih',          imp(g('w_iad_ne_ih'), g('w_iad_e_ih'), g('w_ih')),                             1-g('m_ih')-g('n_ih'); ...
      'gc',          imp(g('w_iad_ne_g'),  g('w_iad_e_g'),  g('w_gc')),                             1-g('m_g')-g('w_nm_g'); ...
      'gi',          imp(g('w_iad_ne_ig'), g('w_iad_e_ig'), g('w_gi')),                             1-g('m_ib')-g('n_ib'); ...
      'x  (total)',  imp(g('w_iad_ne_x'),  g('w_iad_e_x'),  g('w_x')),                              1-g('m_x')-g('n_x'); ...
    };
    pp('  --- %s ---', label);
    pp('  %-20s %10s %10s %10s', 'leg', 'implied', 'required', 'error');
    tot = 0;
    for k = 1:size(legs,1)
        e = legs{k,2}-legs{k,3}; tot = tot + abs(e);
        pp('  %-20s %10.4f %10.4f %+10.4f', legs{k,1}, legs{k,2}, legs{k,3}, e);
    end
    pp('  %-20s %32.4f', 'sum |error|', tot);
end

function [worst, names, ok] = census()
    M_ = evalin('base','M_'); oo_ = evalin('base','oo_');
    n = M_.endo_nbr; ne = M_.exo_nbr;
    ys = oo_.dr.ys; yy0 = repmat(ys,3,1); x0 = zeros(1,ne);
    g1 = full(au_pac.dynamic_g1(yy0, x0, M_.params, ys, ...
            M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
    Jm1 = g1(:,1:n); J0 = g1(:,n+1:2*n); Jp1 = g1(:,2*n+1:3*n); Jexo = g1(:,3*n+1:3*n+ne);
    assert(max(abs(Jp1(:))) < 1e-10, 'census: REGIME=0 is not purely backward');
    T = -(J0\Jm1); R = -(J0\Jexo);
    ok = all(isfinite(T(:))) && all(isfinite(R(:)));
    isd = find(strcmp(M_.endo_names,'sd_gap'),1);
    iya = find(strcmp(M_.endo_names,'yhat_au'),1);
    stdv = sqrt(diag(M_.Sigma_e)); H = 201;
    worst = []; names = {};
    for j = 1:ne
        if stdv(j) == 0, continue; end
        y = R(:,j)*stdv(j);
        msd = abs(y(isd)); mya = abs(y(iya));
        for t = 3:H
            y = T*y; msd = max(msd,abs(y(isd))); mya = max(mya,abs(y(iya)));
        end
        if mya < 1e-12, continue; end
        worst(end+1,1) = 100*msd/mya; %#ok<AGROW>
        names{end+1,1} = M_.exo_names{j}; %#ok<AGROW>
    end
end

function restore(P0, pn)
    nms = [MLIST(), NLIST(), {'chi_mcapex','phi_mcapex_dom','phi_mcapex_nmk','om_iad_ibm', ...
           'om_iad_e_ibm','s_iad_ne_ibm','s_iad_e_ibm','N_iad_ne','N_iad_e','mu_iad_x','mu_iad_e_x', ...
           'mu_iad_ih','mu_iad_e_ih','phi_iad_ig','w_iad_ne_c','w_iad_ne_ib','w_iad_ne_ih', ...
           'w_iad_ne_g','w_iad_ne_x','w_iad_ne_ig','w_iad_e_c','w_iad_e_ib','w_iad_e_ih', ...
           'w_iad_e_g','w_iad_e_x','w_iad_e_ig','q_iad_xnr','q_iad_xres','eta_xm','chi_csup', ...
           'chi_xag','phi_msub','chi_xsup','phi_cap_rec','phi_sup_rec','chi_iad_x'}];
    for i = 1:numel(nms)
        j = find(strcmp(pn,nms{i}),1);
        if ~isempty(j), set_param_value(nms{i}, P0(j)); end
    end
end

function setq(q)
    M_ = evalin('base','M_'); pn = M_.param_names; p = M_.params;
    w = p(find(strcmp(pn,'w_x_res'),1));
    qr = (1 - (1-w)*q)/w;
    assert(abs(w*qr + (1-w)*q - 1) < 1e-12, 'setq: unit-average closure broken');
    set_param_value('q_iad_xnr',q); set_param_value('q_iad_xres',qr);
end

function bothf(f,g), f(); g(); end
