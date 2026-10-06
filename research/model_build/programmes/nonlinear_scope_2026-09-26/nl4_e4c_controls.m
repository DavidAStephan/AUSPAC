% nl4_e4c_controls -- ROW NL4-E4c CONTROL C-NS (SPEC_NL4-E4c_AMENDMENT.md §3 item 6): the R0
% no-shock arm L. On the no-shock path, the PRE-ROW form (AU_IV_GAP*exp(AU_YSTAR_L)+AU_BUF_M,
% recomputed from the LIVE compiled AU_IV_GAP/AU_IV_STOCK/AU_YSTAR_L/AU_BUF_M paths) must differ
% from the LIVE compiled AU_IV_L by AT LEAST 1.386346e-02 $bn (half of T0's own no-shock reading,
% 2.772691e-02 $bn -- nl4_e4_t0.txt:49) -- the nl4_e4_t0.m E4c idiom, replayed as a standalone
% control so a build that silently left the OLD law compiled (in which case AU_IV_L IS the pre-row
% form and the gap would read ~0) is caught (P9: "0 = the old law is still compiled").
%
% ⚠ CWD CONTRACT: CWD = dd_twin/model, called BY NAME:
%   matlab -batch "addpath('<dynare>/matlab'); addpath('<this dir>'); nl4_e4c_controls"
% NEVER run(). dseries names checked with ismember(nm, s.name), never isfield.
%
% ⚠ MATLAB SCRIPT-FUNCTION RULE: every local function used below is defined in ONE block at the
% very END of this file. Local functions take EXPLICIT ARGS ONLY -- no closures over script vars.

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'nl4_e4c_controls: CWD must be dd_twin/model');
root = fileparts(pwd); repo = fileparts(root);
addpath(root); addpath(fullfile(root, 'parity'));
global M_ options_ %#ok<NUSED>
outdir = fileparts(mfilename('fullpath'));
out = fullfile(outdir, 'nl4_e4c_controls.txt');
fid = fopen(out, 'w');
frep = @(varargin) fprintf(fid, varargin{:});
frep('nl4_e4c_controls | %s | SPEC_NL4-E4c_AMENDMENT.md sec3 item 6 (C-NS) | CWD=%s\n', ...
     char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), pwd);

BAR_L_CNS = 1.386346e-02;   % half of T0's no-shock reading 2.772691e-02 $bn (nl4_e4_t0.txt:49)

dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
[~, sha] = system('git hash-object consumption_joint.mod'); frep('consumption_joint.mod %s\n', strtrim(sha));

REQNAMES = {'AU_IV_STOCK', 'AU_IV_GAP', 'AU_YSTAR_L', 'AU_BUF_M', 'AU_IV_L', 'AU_YER'};

okall = true;
for Th = [200 400]
    [initB, innov0B, exonB, lastB] = twin_baseline(Th); %#ok<ASGLU>
    s0 = simul_backward_model(initB, Th, innov0B);
    assert(all(ismember(REQNAMES, s0.name)), ...
        'nl4_e4c_controls: one of the required names missing from the R0 backward dseries at T=%d', Th);
    rs = (lastB + 1):(lastB + Th);

    % the SAME construction as nl4_e4_t0.m's e4_blocks E4c block (b.e4c.lin, b.e4c.wedge), replayed
    % here as a standalone control against whatever law is CURRENTLY compiled into AU_IV_L.
    IVS = s0.AU_IV_STOCK(rs(1) - 1:rs(end)).data; YS = s0.AU_YSTAR_L(rs(1) - 1:rs(end)).data;
    IVScur = IVS(2:end); IVSlag = IVS(1:end - 1); YScur = YS(2:end); YSlag = YS(1:end - 1);
    lin = (IVScur - IVSlag) .* exp(YScur) + s0.AU_BUF_M(rs).data;   % the PRE-ROW form, recomputed
    ivl = s0.AU_IV_L(rs).data;                                       % the LIVE compiled AU_IV_L
    armL = max(abs(ivl - lin));
    ok = armL >= BAR_L_CNS;
    okall = okall && ok;
    frep('  T=%d: C-NS arm L = max|AU_IV_L(compiled) - (AU_IV_GAP*exp(AU_YSTAR_L)+AU_BUF_M)| = %.6e $bn (bar %.6e) : %s\n', ...
         Th, armL, BAR_L_CNS, string(ok));
    if Th == 200
        armL200 = armL;
    end
end
frep('\nC-NS: %s\n', string(okall));
fclose(fid);
fprintf('nl4_e4c_controls: C-NS arm L (T=200) = %.6e $bn (bar %.6e) : %s\n', armL200, BAR_L_CNS, string(okall));
type(out);

% ================================================================================================
% C-LIVE (spec sec3 item 5), run here too because this script has ALSO forced a fresh
% dynare('consumption_joint', ...) compile above, regenerating model/consumption_joint.mod --
% research/model_build/programmes/nonlinear_scope_2026-09-26/nl4_e4c_controls.py's own c_live()/neg_lock() re-check the
% same joint text and the frozen pre-row dbase without needing a MATLAB session; this call is
% purely a convenience so a single `matlab -batch "nl4_e4c_controls"` also reports it.
% ================================================================================================
jm = fullfile(pwd, 'consumption_joint.mod');
jt = fileread(jm);
m = regexp(jt, "\[blockname='',name='AU_IV_L'\](.*?;)", 'tokens', 'once');
fidc = fopen(out, 'a');
if isempty(m)
    fprintf(fidc, '\nC-LIVE: [name=''AU_IV_L''] not found in the joint -- STOP\n');
else
    eqj = m{1};
    n_gap  = numel(regexp(eqj, 'AU_IV_GAP', 'match'));
    n_stl  = numel(regexp(eqj, 'AU_IV_STOCK\(-1\)', 'match'));
    n_ysl  = numel(regexp(eqj, 'AU_YSTAR_L\(-1\)', 'match'));
    n_st   = numel(regexp(eqj, 'AU_IV_STOCK', 'match'));
    n_exp  = numel(regexp(eqj, 'exp\(', 'match'));
    n_buf  = numel(regexp(eqj, 'AU_BUF_M', 'match'));
    okc = (n_gap == 0) && (n_stl == 1) && (n_ysl == 1) && (n_st == 2) && (n_exp == 2) && (n_buf == 1);
    fprintf(fidc, '\nC-LIVE (joint AU_IV_L line, order-independent): AU_IV_GAP %dx(0) AU_IV_STOCK(-1) %dx(1) AU_YSTAR_L(-1) %dx(1) AU_IV_STOCK %dx(2) exp( %dx(2) AU_BUF_M %dx(1) : %s\n', ...
        n_gap, n_stl, n_ysl, n_st, n_exp, n_buf, string(okc));
end
fclose(fidc);
