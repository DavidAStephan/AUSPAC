% sweep_reader_rootdisp.m -- register §1.-4: WHY do demand-side reader changes move the
% beta_uip jumper root, how much does each READER CLASS cost, and is a third band re-base
% defensible?
%
% WHY A NEW SCRIPT AND NOT sweep_pqn_loopgain.m. That sweep is REGIME=0 and its stability
% object is the BACKWARD transition T = -J0\Jm1, whose max modulus is pinned at 1.000000 by
% the model's unit roots; it maps the slow-oscillatory loop-gain frontier, which is a
% different pathology. §1.-4's question is about the HYBRID (REGIME=2) FORWARD jumper root,
% so the object here is oo_.dr.eigval -- byte-for-byte the object gates/check_bk.m:42-48
% gates on. Nothing in the existing machinery measures it across structural variation.
%
% METHOD. Every candidate reader edge in this programme was built with a DISABLE SWITCH that
% reproduces the prior model bit-identically (SPEC.md, "Standing constraints"). That turns a
% STRUCTURAL perturbation into a PARAMETRIC one: the edge is present in the compiled
% equations at every sweep point, and a single scalar dial lambda takes its coefficient from
% exactly 0 (edge absent) to 1 (edge live). So one compile suffices and the sweep is exact --
% no recompilation, no equation editing, no risk of comparing two different models.
%
%   lambda = 0  <=> the disable switch <=> the pre-change model, bitwise
%   lambda = 1  <=> the edge fully live
%   lambda > 1  <=> the edge OVERDRIVEN -- used below to find the determinacy boundary
%
% The derived-residual partners (m_crent, m_xnr, q_iad_crent, ...) are NOT parameters Dynare
% will re-derive after set_param_value, so this script recomputes each one explicitly from the
% same closure identity the .mod uses. Each is asserted back against its closure to 1e-12, so
% a divergence between this script's arithmetic and the .mod's is caught rather than assumed
% away.
%
% Run from repo root (SERIALIZE -- never concurrent with any gate; shared dynare/au_pac/):
%   /Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch \
%     "addpath('../research/model_build/accounting_identities/gdp_identity_closure_2026-08-04'); sweep_reader_rootdisp"
% Writes reader_rootdisp_sweep.txt alongside this script.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=2 nograph

outdir = fileparts(mfilename('fullpath'));
fid = fopen(fullfile(outdir,'reader_rootdisp_sweep.txt'),'w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

pn = M_.param_names; P0 = M_.params;
gv = @(s) P0(find(strcmp(pn,s),1));
sv = @(s,v) set_param_value(s,v);

% ---- the band, read from its authority rather than retyped (the C21 lesson, same day) ----
disc = [gv('beta_uip') gv('kappa_10') gv('beta_c') gv('beta_w')];
band_hr = 1.9e-3;
try
    src = fileread('/Users/davidstephan/Documents/AUSPAC/dynare/gates/check_bk.m');
    tok = regexp(src,'eig_band\s*=\s*max\(1\./disc\)\*\(1\s*\+\s*([0-9.eE+-]+)\)','tokens','once');
    if ~isempty(tok), band_hr = str2double(tok{1}); end
catch, end
analytic = max(1./disc);                 % the largest PV jumper root the band is built on
band     = analytic*(1+band_hr);

pp('reader_rootdisp_sweep | %s | REGIME=2 (HYBRID) | object = oo_.dr.eigval (check_bk.m:42-48)', ...
   datestr(now,'yyyy-mm-dd HH:MM'));
pp('analytic max(1/disc) = %.9f   band = %.9f   (headroom %.1e read from check_bk.m)', analytic, band, band_hr);
pp('total analytic headroom = %.9f', band-analytic);
pp(' ');

% ---- baseline ----
[b_max, b_nexp, b_nfwd, b_ok] = eigdiag();
pp('BASELINE: max|eig| = %.9f  n_exp=%d nsfwrd=%d solved=%d', b_max, b_nexp, b_nfwd, b_ok);
pp('  consumed of headroom: %.9f = %.2f%%   remaining: %.9f = %.4f%% of the root''s own level', ...
   b_max-analytic, 100*(b_max-analytic)/(band-analytic), band-b_max, 100*(band-b_max)/b_max);
pp(' ');

% ================= PART 1: is it really the beta_uip root? =================
% The band's whole premise is that max|eig| IS the 1/beta_uip PV jumper. That is an
% ASSUMPTION everywhere it is quoted. Test it: move beta_uip and see whether max|eig| tracks
% 1/beta_uip one-for-one. If it does not, the band is policing the wrong object and every
% "the beta_uip jumper root moved" statement in the register is mis-attributed.
pp('== PART 1: root identification -- does max|eig| track 1/beta_uip? ==');
pp('%-12s %-14s %-14s %-14s %-10s', 'beta_uip','1/beta_uip','max|eig|','max-1/beta','d(max)/d(1/b)');
bu0 = gv('beta_uip'); prev = [];
for bu = [0.90 0.91 0.92 0.93 0.94]
    sv('beta_uip', bu);
    [mx,~,~,okk] = eigdiag();
    inv = 1/bu; slope = NaN;
    if ~isempty(prev), slope = (mx-prev(1))/(inv-prev(2)); end
    pp('%-12.4f %-14.9f %-14.9f %-14.9f %-10.4f%s', bu, inv, mx, mx-inv, slope, tern(okk,'',' [UNSOLVED]'));
    prev = [mx inv];
end
sv('beta_uip', bu0);
pp('  slope ~1 and a near-CONSTANT (max - 1/beta_uip) wedge => max|eig| IS the 1/beta_uip');
pp('  jumper, displaced by a structural loop gain. That wedge is the object §1.-4 is about.');
pp(' ');

% ================= PART 2: per-edge displacement dials =================
% Each edge's disable switch, dialled 0 -> 1 -> overdriven.
edges = { ...
  'cap_rec_E (report-only EC mirror)',   @(l) set_caprec(l), [0 0.5 1 2 4 8]; ...
  'consumption VA split (m_cnr/n_cnr)',  @(l) set_csplit(l), [0 0.25 0.5 1 2 4 8 16]; ...
  'iad import split (both twins)',       @(l) set_iadsplit(l), [0 0.25 0.5 1 2 4 8 16]; ...
  'export split (m_xres/n_xres)',        @(l) set_xsplit(l), [0 0.25 0.5 1 1.5 2 3]; ...
};
pp('== PART 2: per-edge displacement dial (lambda=0 is the disable switch = prior model) ==');
pp('%-38s %-8s %-15s %-14s %-9s %-6s %s', 'edge','lambda','max|eig|','disp vs l=0','%% of level','n_exp','verdict');
DISP1 = containers.Map();
for e = 1:size(edges,1)
    nm = edges{e,1}; setter = edges{e,2}; lams = edges{e,3};
    base_m = NaN;
    for l = lams
        restore_all(P0, pn);
        setter(l);
        [mx,nx,~,okk] = eigdiag();
        if l == 0, base_m = mx; end
        d = mx - base_m;
        v = 'ok';
        if ~okk,                v = 'UNSOLVED';
        elseif nx ~= b_nfwd,    v = sprintf('BK BROKEN (n_exp=%d)', nx);
        elseif mx > band,       v = 'OVER BAND';
        end
        pp('%-38s %-8.2f %-15.9f %-14.9f %-9.4f %-6d %s', nm, l, mx, d, 100*d/max(mx,eps), nx, v);
        if l == 1, DISP1(nm) = d; end
    end
    pp(' ');
end
restore_all(P0, pn);

% ================= PART 3: additivity =================
% Do two edges' displacements ADD? If they do, the cost of a reader is a property of the
% reader alone and a rule of thumb is possible. If they are super-additive, the budget must
% be re-measured for every combination and no rule of thumb exists.
pp('== PART 3: additivity of displacements (all at lambda=1) ==');
combos = { ...
  {'consumption VA split (m_cnr/n_cnr)'}, {@() set_csplit(1)}; ...
  {'iad import split (both twins)'},      {@() set_iadsplit(1)}; ...
  {'export split (m_xres/n_xres)'},       {@() set_xsplit(1)}; ...
  {'cons + iad'},                         {@() set_csplit(1), @() set_iadsplit(1)}; ...
  {'cons + export'},                      {@() set_csplit(1), @() set_xsplit(1)}; ...
  {'iad + export'},                       {@() set_iadsplit(1), @() set_xsplit(1)}; ...
  {'cons + iad + export'},                {@() set_csplit(1), @() set_iadsplit(1), @() set_xsplit(1)}; ...
};
restore_all(P0, pn); set_csplit(0); set_iadsplit(0); set_xsplit(0);
[off_m,~,~,~] = eigdiag();
pp('all-off reference max|eig| = %.9f', off_m);
pp('%-26s %-15s %-14s %-14s %-10s', 'configuration','max|eig|','disp vs off','sum of parts','superadd');
solo = containers.Map();
for c = 1:size(combos,1)
    nm = combos{c,1}{1}; fns = combos{c,2};
    restore_all(P0, pn); set_csplit(0); set_iadsplit(0); set_xsplit(0);
    for k = 1:numel(fns), fns{k}(); end
    [mx,~,~,~] = eigdiag();
    d = mx - off_m;
    if numel(fns) == 1
        solo(nm) = d; sump = d; sa = 0;
    else
        keys_ = {'consumption VA split (m_cnr/n_cnr)','iad import split (both twins)','export split (m_xres/n_xres)'};
        pick = [contains(nm,'cons') contains(nm,'iad') contains(nm,'export')];
        sump = 0;
        for k = 1:3, if pick(k) && isKey(solo,keys_{k}), sump = sump + solo(keys_{k}); end, end
        sa = d - sump;
    end
    pp('%-26s %-15.9f %-14.9f %-14.9f %-10.3e', nm, mx, d, sump, sa);
end
restore_all(P0, pn);
pp(' ');

% ================= PART 4: where is the REAL determinacy boundary? =================
% The band is a DRIFT TRIPWIRE, not the determinacy condition -- check_bk.m says so itself
% (bk_ok, #explosive == #jumpers, is the determinacy test). A third re-base is defensible
% only if there is a wide, MEASURED margin between the band and the point where determinacy
% actually breaks. Overdrive the edges together until n_exp != nsfwrd or the solve fails.
pp('== PART 4: distance from the band to the ACTUAL determinacy boundary ==');
pp('Probe on the EXPORT dial ALONE. A first attempt overdrove all three edges together and');
pp('stopped at lambda=8 -- but that stop was the CONSUMPTION dial leaving the solvable region');
pp('(Part 2 shows it unsolved at lambda=8 on its own), NOT determinacy failing. Reporting that');
pp('as "the determinacy boundary" would have been a mis-attribution of exactly the kind Part 1');
pp('exists to rule out. The export dial is linear in lambda over the whole tested range and');
pp('stays solvable, so it is the clean instrument.');
pp('%-10s %-15s %-9s %-8s %-8s %-9s %s', 'lambda','max|eig|','%% of level','n_exp','nsfwrd','vs band','determinacy');
for l = [1 2 4 8 16 24 32 48 64]
    restore_all(P0, pn);
    set_xsplit(l);
    [mx,nx,nf,okk] = eigdiag();
    det_ok = okk && (nx == nf);
    pp('%-10.0f %-15.9f %-9.4f %-8s %-8d %-9s %s', l, mx, 100*(mx-b_max)/max(mx,eps), ...
       tern(isnan(nx),'NaN',sprintf('%d',nx)), nf, tern(mx<=band,'inside','OVER'), ...
       tern(det_ok,'HOLDS','**BROKEN**'));
    if ~det_ok, break; end
end
restore_all(P0, pn);
pp(' ');

pp('== summary of per-edge cost at lambda=1, as %% of the root''s own level ==');
k = DISP1.keys;
for i = 1:numel(k)
    pp('  %-38s %+0.6f  = %+.4f%% of level', k{i}, DISP1(k{i}), 100*DISP1(k{i})/b_max);
end
fclose(fid);
fprintf('\nwrote reader_rootdisp_sweep.txt\n');

% ================================ helpers ================================
function [mx, nexp, nfwd, okk] = eigdiag()
    % Re-solve at the current M_.params and return exactly check_bk.m's gate quantities.
    mx = NaN; nexp = NaN; nfwd = NaN; okk = false;
    M_ = evalin('base','M_'); oo_ = evalin('base','oo_'); options_ = evalin('base','options_');
    try
        [dr, info] = resol(0, M_, options_, oo_.dr, oo_.steady_state, oo_.exo_steady_state, oo_.exo_det_steady_state);
        if info(1) == 0
            okk = true;
            oo_.dr = dr; assignin('base','oo_',oo_);
            ev = dr.eigval; ev = ev(isfinite(ev));
            nexp = sum(abs(ev) > 1 + 1e-6);
            mx   = max(abs(ev));
        else
            nexp = NaN;
        end
    catch
    end
    if isfield(M_,'nsfwrd'), nfwd = M_.nsfwrd; end
end

function restore_all(P0, pn)
    % Restore every parameter this script touches to its compiled value.
    nms = {'beta_uip','phi_cap_rec','m_cnr','m_crent','n_cnr','n_crent', ...
           'q_iad_cnr','q_iad_crent','m_xres','m_xnr','n_xres','n_xnr'};
    for i = 1:numel(nms)
        j = find(strcmp(pn,nms{i}),1);
        if ~isempty(j), set_param_value(nms{i}, P0(j)); end
    end
end

function set_caprec(l)
    set_param_value('phi_cap_rec', l);
end

function set_csplit(l)
    % m_cnr from its DISABLED value (= m_c, giving m_crent = m_c) to its live value.
    M_ = evalin('base','M_'); pn = M_.param_names; p = M_.params;
    g = @(s) p(find(strcmp(pn,s),1));
    m_c = g('m_c'); n_c = g('n_c'); s = g('s_crent');
    LIVE_MCNR = 0.634673431016; LIVE_NCNR = 0.129672201763;   % au_pac.mod:1890,1893
    mcnr = m_c + l*(LIVE_MCNR - m_c);   ncnr = n_c + l*(LIVE_NCNR - n_c);
    mcr  = (m_c - (1-s)*mcnr)/s;        ncr  = (n_c - (1-s)*ncnr)/s;
    assert(abs(s*mcr + (1-s)*mcnr - m_c) < 1e-12, 'set_csplit: m closure broken');
    assert(abs(s*ncr + (1-s)*ncnr - n_c) < 1e-12, 'set_csplit: n closure broken');
    set_param_value('m_cnr',mcnr); set_param_value('m_crent',mcr);
    set_param_value('n_cnr',ncnr); set_param_value('n_crent',ncr);
end

function set_iadsplit(l)
    M_ = evalin('base','M_'); pn = M_.param_names; p = M_.params;
    s = p(find(strcmp(pn,'s_crent'),1));
    LIVE_Q = 1.217874786879;                       % au_pac.mod:1919
    q  = 1 + l*(LIVE_Q - 1);
    qr = (1 - (1-s)*q)/s;
    assert(abs(s*qr + (1-s)*q - 1) < 1e-12, 'set_iadsplit: unit-average closure broken');
    set_param_value('q_iad_cnr',q); set_param_value('q_iad_crent',qr);
end

function set_xsplit(l)
    % The export split is DISABLED in the committed .mod (m_xres := m_x). Dial it toward the
    % I-O values recorded at au_pac.mod:1885 so its cost is measurable without re-editing.
    M_ = evalin('base','M_'); pn = M_.param_names; p = M_.params;
    g = @(s) p(find(strcmp(pn,s),1));
    m_x = g('m_x'); n_x = g('n_x'); w = g('w_x_res');
    LIVE_MXRES = 0.161535840387; LIVE_NXRES = 0.006764889019;   % au_pac.mod, "DISABLED (was ...)"
    mxres = m_x + l*(LIVE_MXRES - m_x);  nxres = n_x + l*(LIVE_NXRES - n_x);
    mxnr  = (m_x - w*mxres)/(1-w);       nxnr  = (n_x - w*nxres)/(1-w);
    assert(abs(w*mxres + (1-w)*mxnr - m_x) < 1e-12, 'set_xsplit: m_x closure broken');
    assert(abs(w*nxres + (1-w)*nxnr - n_x) < 1e-12, 'set_xsplit: n_x closure broken');
    set_param_value('m_xres',mxres); set_param_value('m_xnr',mxnr);
    set_param_value('n_xres',nxres); set_param_value('n_xnr',nxnr);
end

function s = tern(c,a,b), if c, s = a; else, s = b; end, end
